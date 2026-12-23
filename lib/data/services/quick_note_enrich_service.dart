import 'dart:async';
import 'dart:convert';

import 'package:dart_agent_core/dart_agent_core.dart';
import 'package:logging/logging.dart';
import 'package:color/agent/prompt_registry.dart';
import 'package:color/agent/skills/manage_timeline_card/timeline_templates.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/local_task_executor.dart';
import 'package:color/domain/models/agent_definitions.dart';
import 'package:color/domain/models/card_model.dart';
import 'package:color/domain/models/llm_config.dart';
import 'package:color/utils/durations.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/user_storage.dart';

const String quickNoteEnrichDefaultPrompt = '''你是卡片模板整理助手。用户刚写下一条随手记，
请从「可用模板」中挑选最贴合的一条模板，并把原文中的信息填进该模板的 data 字段。

要求：
1. 只能使用下面列出的 template_id，不要编造新模板。
2. 只输出一个 JSON 对象，不要输出代码块或解释，格式：
   {"template_id": "模板 id", "data": { ... }}
3. data 必须满足该模板的字段要求；原文没有的信息不要编造。
4. 如果原文没有合适的模板，或信息不足以填写必填字段，输出：
   {"template_id": "classic_card", "data": {}}
5. 不要改写或摘要原文，只做结构化提取。

可用模板：
''';

/// Background task behind the quick-note "AI 自动丰富卡片模板" switch.
///
/// Reads the saved raw card, asks the model to pick one native template and
/// fill its fields, validates the result against the shared template schema,
/// then rewrites the card's `uiConfigs`. The original text (`fact`, plus the
/// `content` copy kept in data) is never rewritten; any failure leaves the
/// card exactly as saved.
class QuickNoteEnrichService {
  QuickNoteEnrichService._();

  static final QuickNoteEnrichService instance = QuickNoteEnrichService._();

  static const String taskType = 'quick_note_enrich_template_task';

  final Logger _logger = getLogger('QuickNoteEnrichService');

  /// Builds the enrichment prompt listing every native template with its
  /// fields, so the model works from the same catalog the validators use.
  static String buildPrompt({List<String>? tags}) {
    final buffer = StringBuffer(quickNoteEnrichDefaultPrompt);
    for (final template in timelineTemplates) {
      buffer.writeln('### ${template['template_id']}');
      buffer.writeln('用途：${template['use_case']}');
      buffer.writeln(template['data_structure']);
      buffer.writeln();
    }
    if (tags != null && tags.isNotEmpty) {
      buffer.writeln('原文的标签：${tags.join('、')}');
    }
    return buffer.toString();
  }

  /// Parses the model output into a validated `(templateId, data)` pair.
  /// Returns null when the output is unparseable or fails schema validation.
  static ({String templateId, Map<String, dynamic> data})? parseResponse(
    String output,
  ) {
    var text = output.trim();
    final fenced = RegExp(r'```(?:json)?\s*([\s\S]*?)```').firstMatch(text);
    if (fenced != null) text = fenced.group(1)!.trim();
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start < 0 || end <= start) return null;
    Object? decoded;
    try {
      decoded = jsonDecode(text.substring(start, end + 1));
    } catch (_) {
      return null;
    }
    if (decoded is! Map) return null;
    final templateId = decoded['template_id']?.toString().trim() ?? '';
    if (templateId.isEmpty || !allowedTemplateIds.contains(templateId)) {
      return null;
    }
    final rawData = decoded['data'];
    final data = rawData is Map
        ? Map<String, dynamic>.from(rawData)
        : <String, dynamic>{};
    try {
      validateTemplateData(templateId, data);
    } on ArgumentError {
      return null;
    }
    return (templateId: templateId, data: data);
  }

  /// Rewrites the card's `uiConfigs` with the enriched template while keeping
  /// the raw note untouched. Returns false when the card is missing or the
  /// template does not validate.
  static Future<bool> applyEnrichment({
    required String userId,
    required String cardId,
    required String templateId,
    required Map<String, dynamic> data,
  }) async {
    if (!allowedTemplateIds.contains(templateId)) return false;
    final fs = FileSystemService.instance;
    final card = await fs.readCardFile(userId, cardId);
    if (card == null) return false;
    try {
      validateTemplateData(templateId, data);
    } on ArgumentError {
      return false;
    }
    final rawText = card.fact ?? '';
    final previous = card.uiConfigs.isEmpty ? null : card.uiConfigs.first;
    final merged = <String, dynamic>{
      'content': rawText,
      if (previous != null) ...previous.data,
      ...data,
      'tags': card.tags,
      'card_id': cardId,
      'status': card.status,
    };
    // Raw original text always wins over whatever the model returned.
    merged['content'] = rawText;
    final updated = await fs.updateCardFile(
      userId,
      cardId,
      (current) => current.copyWith(
        uiConfigs: [
          UiConfig(templateId: templateId, data: merged),
        ],
      ),
    );
    return updated != null;
  }

  Future<void> handleTask(
    String userId,
    Map<String, dynamic> payload,
    TaskContext context,
  ) async {
    final cardId = payload['card_id']?.toString() ?? '';
    if (cardId.isEmpty) return;
    final card = await FileSystemService.instance.readCardFile(userId, cardId);
    final rawText = (card?.fact ?? payload['raw_text']?.toString() ?? '')
        .trim();
    if (rawText.isEmpty) return;

    LLMConfig config;
    try {
      config = await UserStorage.getAgentLLMConfig(
        AgentDefinitions.chatAgent,
        defaultClientKey: LLMConfig.defaultClientKey,
      );
    } catch (e) {
      _logger.info('Skip quick note enrichment (no model config): $e');
      return;
    }
    if (!config.isValid) {
      _logger.info('Skip quick note enrichment (invalid model config).');
      return;
    }

    final resources = await UserStorage.buildLLMResources(config);
    final response = await resources.client.generate(
      [
        SystemMessage(
          PromptRegistry.instance.resolve(
            'quick_note_enrich_template',
            buildPrompt(tags: card?.tags),
          ),
        ),
        UserMessage([TextPart(rawText)]),
      ],
      modelConfig: resources.modelConfig,
    ).timeout(AppDurations.sec60);
    final text = response.textOutput?.trim() ?? '';
    final parsed = parseResponse(text);
    if (parsed == null) {
      _logger.warning(
        'Quick note enrichment returned unusable output for $cardId',
      );
      return;
    }
    if (parsed.templateId == 'classic_card' && parsed.data.isEmpty) {
      _logger.fine('Quick note enrichment kept classic template for $cardId');
      return;
    }
    await applyEnrichment(
      userId: userId,
      cardId: cardId,
      templateId: parsed.templateId,
      data: parsed.data,
    );
    _logger.info(
      'Quick note $cardId enriched as ${parsed.templateId}',
    );
  }
}
