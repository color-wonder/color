import 'package:dart_agent_core/dart_agent_core.dart';
import 'package:color/agent/skills/todo_goals/todo_goals_skill.dart';
import 'package:color/data/services/mood_diary_service.dart';
import 'package:color/data/services/summary_store.dart';
import 'package:color/domain/models/mood_models.dart';
import 'package:color/domain/models/summary_record.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/text_truncate.dart';
import 'package:color/utils/user_storage.dart';

/// Read-only skill for the mood diary and saved summaries.
///
/// Lets the SuperAgent answer questions like "how have I been feeling this
/// week?" or "what did my last weekly summary say?" without touching files.
class ReviewMoodSummariesSkill extends Skill {
  ReviewMoodSummariesSkill({super.forceActivate})
      : super(
          name: 'review_mood_and_summaries',
          description:
              "Reads the user's C.O.L.O.R. mood diary (emotion entries with "
              'notes) and saved AI summaries. Use when the user asks about '
              'their mood, emotional trends, or wants to recall past '
              'summaries.',
          systemPrompt: _systemPrompt,
          tools: _buildTools(),
        );

  static const String _systemPrompt = '''
## 读取情绪日记与历史总结

当用户问起心情/情绪状态、最近的感受变化，或想回顾之前生成的总结时使用本技能：

- `get_mood_summary`：按日期区间统计情绪日记（心情次数分布、每天的记录、带文字的备注摘录）。用户没指定日期时默认看最近 14 天；用户说“这周/上周/这个月”时先用当前时间换算成自然日 `YYYY-MM-DD` 再传 `start_date` / `end_date`。
- `list_summaries`：列出已保存的总结（标题、规则、时间范围、更新时间、正文摘要）。用户问“最近有什么总结/上次周报写了什么”时先调用它，再按需用 `read_summary` 读全文。
- `read_summary`：按 `summary_id` 读取一篇总结的完整正文。
- 这些工具只读。回答时基于工具返回的真实记录，不要编造情绪数据或总结内容；数据为空就如实说明。
- 不要用文件工具直接读取情绪日记或总结的存储文件。
''';

  static List<Tool> _buildTools() {
    return [
      Tool(
        name: 'get_mood_summary',
        description:
            'Summarize mood diary entries within an inclusive natural-day '
            'range: mood distribution, per-day entries and notes excerpts. '
            'Defaults to the last 14 days.',
        parameterMode: ToolParameterMode.object,
        parameters: {
          'type': 'object',
          'properties': {
            'start_date': {
              'type': 'string',
              'description': 'First natural day in YYYY-MM-DD.',
            },
            'end_date': {
              'type': 'string',
              'description': 'Last natural day in YYYY-MM-DD. Defaults to today.',
            },
          },
        },
        executable: (Map<String, dynamic> args) async {
          final startKey = TodoGoalsTools.parseDateKey(
            args['start_date']?.toString(),
            field: 'start_date',
          );
          final endKey = TodoGoalsTools.parseDateKey(
            args['end_date']?.toString(),
            field: 'end_date',
          );
          return MoodSummaryTools.getMoodSummary(
            startKey: startKey,
            endKey: endKey,
          );
        },
      ),
      Tool(
        name: 'list_summaries',
        description:
            'List saved summaries with title, rule, period, updated time and '
            'a short content snippet.',
        parameterMode: ToolParameterMode.object,
        parameters: {
          'type': 'object',
          'properties': {
            'limit': {
              'type': 'integer',
              'description':
                  'Maximum number of summaries to list, 1-30. Defaults to 10.',
            },
          },
        },
        executable: (Map<String, dynamic> args) async {
          final raw = args['limit'];
          final limit = raw is num
              ? raw.toInt().clamp(1, 30)
              : (int.tryParse(raw?.toString() ?? '') ?? 10).clamp(1, 30);
          return MoodSummaryTools.listSummaries(limit: limit);
        },
      ),
      Tool(
        name: 'read_summary',
        description: 'Read the full content of one saved summary by its id.',
        parameterMode: ToolParameterMode.object,
        parameters: {
          'type': 'object',
          'properties': {
            'summary_id': {
              'type': 'string',
              'description':
                  'Summary id returned by list_summaries (for example '
                  'daily_2026-12-21).',
            },
          },
          'required': ['summary_id'],
        },
        executable: (Map<String, dynamic> args) async {
          final summaryId = TodoGoalsTools.requiredText(args, 'summary_id');
          return MoodSummaryTools.readSummary(summaryId);
        },
      ),
    ];
  }
}

/// Shared mood / summary helpers so the tool layer and tests exercise the
/// same formatting behaviour.
abstract final class MoodSummaryTools {
  static Future<String> getMoodSummary({
    String? userId,
    String? startKey,
    String? endKey,
    DateTime? now,
  }) async {
    final resolvedUser = userId ?? await resolveUserId();
    final current = now ?? DateTime.now();
    final naturalToday = DateTime(current.year, current.month, current.day);
    final endDate =
        endKey == null ? naturalToday : LogicalDay.parseKey(endKey);
    final startDate = startKey == null
        ? DateTime(endDate.year, endDate.month, endDate.day - 13)
        : LogicalDay.parseKey(startKey);
    if (startDate.isAfter(endDate)) {
      throw ArgumentError('start_date 不能晚于 end_date。');
    }
    final start = dateKey(startDate);
    final end = dateKey(endDate);

    final data = await MoodDiaryService.instance.load(resolvedUser);
    final records = data.records
        .where(
          (record) =>
              record.dayKey.compareTo(start) >= 0 &&
              record.dayKey.compareTo(end) <= 0,
        )
        .toList()
      ..sort((a, b) => a.timestampMs.compareTo(b.timestampMs));
    if (records.isEmpty) {
      return '情绪日记（$start 至 $end）：这段时间没有情绪日记记录。';
    }

    final moodCounts = <String, int>{};
    final byDay = <String, List<MoodRecord>>{};
    for (final record in records) {
      final label = record.displayLabel;
      moodCounts[label] = (moodCounts[label] ?? 0) + 1;
      byDay.putIfAbsent(record.dayKey, () => <MoodRecord>[]).add(record);
    }
    final sortedMoods = moodCounts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        if (byCount != 0) return byCount;
        return a.key.compareTo(b.key);
      });

    final buffer = StringBuffer()
      ..writeln(
        '情绪日记（$start 至 $end，共 ${records.length} 条，记录 ${byDay.length} 天）：',
      )
      ..writeln(
        '情绪分布：${sortedMoods.map((e) => '${e.key} ×${e.value}').join('；')}',
      )
      ..writeln('按天记录：');
    final days = byDay.keys.toList()..sort();
    for (final day in days) {
      final dayCounts = <String, int>{};
      for (final record in byDay[day]!) {
        final label = record.displayLabel;
        dayCounts[label] = (dayCounts[label] ?? 0) + 1;
      }
      final summary = dayCounts.entries
          .map((e) => e.value > 1 ? '${e.key} ×${e.value}' : e.key)
          .join('、');
      buffer.writeln('- $day：$summary');
    }

    final notes = records
        .where((record) => record.content.trim().isNotEmpty)
        .toList()
        .reversed
        .take(10)
        .toList();
    if (notes.isNotEmpty) {
      buffer.writeln('备注摘录：');
      for (final record in notes) {
        final text = record.content.trim().replaceAll(RegExp(r'\s+'), ' ');
        buffer.writeln(
          '- ${record.dayKey} ${record.displayLabel}：${truncateText(text, 80)}',
        );
      }
    }
    return truncateText(buffer.toString().trimRight(), 2400);
  }

  static Future<String> listSummaries({
    String? userId,
    int limit = 10,
  }) async {
    final resolvedUser = userId ?? await resolveUserId();
    final all = await SummaryStore.instance.listSummaries(resolvedUser);
    if (all.isEmpty) {
      return '还没有保存的总结。';
    }
    final effectiveLimit = limit.clamp(1, 30);
    final shown = all.take(effectiveLimit).toList();
    final buffer = StringBuffer()
      ..writeln('已保存的总结（共 ${all.length} 篇，显示前 ${shown.length} 篇）：');
    for (final record in shown) {
      buffer.writeln(
        '- 《${record.title}》（规则：${record.ruleName}；区间：${record.periodLabel}；更新于 ${record.updatedAtLabel}）id=${record.id}',
      );
      final snippet = _plainSnippet(record.content, 140);
      if (snippet.isNotEmpty) {
        buffer.writeln('  摘要：$snippet');
      }
    }
    return truncateText(buffer.toString().trimRight(), 3000);
  }

  static Future<String> readSummary(
    String summaryId, {
    String? userId,
  }) async {
    final resolvedUser = userId ?? await resolveUserId();
    final record = await SummaryStore.instance.readSummary(
      resolvedUser,
      summaryId.trim(),
    );
    if (record == null) {
      return '没有找到 id=$summaryId 的总结。';
    }
    return _formatSummary(record);
  }

  static String _formatSummary(SummaryRecord record) {
    final content = record.content.trim();
    final clipped = content.length > 4000
        ? '${content.substring(0, 4000)}…（内容较长，已截断）'
        : content;
    return '《${record.title}》\n'
        '规则：${record.ruleName}\n'
        '区间：${record.periodLabel}\n'
        '更新于：${record.updatedAtLabel}\n\n'
        '$clipped';
  }

  static String _plainSnippet(String markdown, int maxChars) {
    final plain = markdown
        .replaceAll(RegExp(r'```[\s\S]*?```'), ' ')
        .replaceAll(RegExp(r'[#>*`_-]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return truncateText(plain, maxChars);
  }

  /// Resolves the current account from the running agent context, falling
  /// back to the stored user id.
  static Future<String> resolveUserId() async {
    final contextUserId =
        AgentCallToolContext.current?.state.metadata['userId']?.toString();
    if (contextUserId != null && contextUserId.trim().isNotEmpty) {
      return contextUserId.trim();
    }
    final userId = await UserStorage.getUserId();
    if (userId == null || userId.trim().isEmpty) {
      throw StateError('用户尚未登录，无法读取情绪或总结数据。');
    }
    return userId.trim();
  }
}
