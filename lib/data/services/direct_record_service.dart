import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:logging/logging.dart';
import 'package:color/agent/skills/manage_pkm/pkm_skill.dart';
import 'package:color/agent/super_agent/subagent/super_agent_child.dart';
import 'package:color/domain/models/system_event.dart';
import 'package:color/data/services/agent_image_attachment.dart';
import 'package:color/data/services/global_event_bus.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/local_task_executor.dart';
import 'package:color/data/services/quick_note_enrich_service.dart';
import 'package:color/data/services/quick_note_template_mapper.dart';
import 'package:color/data/services/memory_sync_service.dart';
import 'package:color/data/services/timeline_card_event_publisher.dart';
import 'package:color/data/repositories/get_tags.dart';
import 'package:color/data/repositories/card.dart'
    show updateCardContentEndpoint;
import 'package:color/domain/models/agent_definitions.dart';
import 'package:color/domain/models/card_model.dart';
import 'package:color/domain/models/llm_config.dart';
import 'package:color/domain/models/tag_model.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/user_storage.dart';

/// Saves a user's raw entry immediately as a plain card, then runs the usual
/// background PKM classification. The raw card is written first so a missing
/// model configuration or a failed AI run never loses the user's input.
class DirectRecordService {
  DirectRecordService._();

  static final DirectRecordService instance = DirectRecordService._();

  static const String organizeTaskType = 'direct_record_organize_task';

  final Logger _logger = getLogger('DirectRecordService');

  Future<String> saveRawCard({
    required String message,
    List<XFile> images = const [],
    Map<String, String> imageOriginalFilenames = const {},
    List<XFile> videos = const [],
    Map<String, String> videoOriginalFilenames = const {},
    String? richContent,
    List<String> tags = const [],
    bool organizeWithAi = true,
    DateTime? recordedAt,
    String templateId = QuickNoteTemplateMapper.classicTemplateId,
    bool enqueueTemplateEnrich = false,
  }) async {
    final userId = await UserStorage.getUserId();
    if (userId == null || userId.isEmpty) {
      throw StateError('User not logged in');
    }
    if (!QuickNoteTemplateMapper.supportsManual(templateId)) {
      throw ArgumentError('Unsupported quick note template: $templateId');
    }
    final trimmed = message
        .trim()
        .replaceAllMapped(RegExp(r'\\([#＃][^\s#＃])'), (m) => m.group(1)!);
    if (trimmed.isEmpty && images.isEmpty && videos.isEmpty) {
      throw ArgumentError('Empty record');
    }
    final cardTags = normalizeTagList([
      ...tags,
      ...extractHashtagsFromText(trimmed),
    ]);
    if (cardTags.isNotEmpty) {
      await ensureUserTagsExist(userId, cardTags);
    }

    final fs = FileSystemService.instance;
    final factId = await fs.allocateCardFactId(userId);
    final now = DateTime.now();
    // Back-filled record time: any past moment is accepted, a future time
    // falls back to now so a note never lands ahead of the clock.
    final effectiveTime = recordedAt != null && recordedAt.isBefore(now)
        ? recordedAt
        : now;
    final ts = effectiveTime.millisecondsSinceEpoch ~/ 1000;

    final savedImages = <AgentImageAttachment>[];
    final mediaFsUris = <String, String>{};
    for (final image in images) {
      final attachment = await prepareChatImageAttachment(
        userId: userId,
        sourcePath: image.path,
        originalName: imageOriginalFilenames[image.path] ?? image.name,
      );
      savedImages.add(attachment);
      mediaFsUris[image.path] = attachment.fsUri;
    }
    final imageUris = savedImages.map((image) => image.fsUri).toList();
    final assetRefs = imageUris.map((uri) => '![image]($uri)').toList();
    final savedVideos =
        <({String fsUri, String relativePath, String? originalName})>[];
    for (final video in videos) {
      final (fsFilename, relativePath) = await fs.saveAssetFromFile(
        userId: userId,
        sourcePath: video.path,
        assetType: 'video',
      );
      savedVideos.add((
        fsUri: 'fs://$fsFilename',
        relativePath: relativePath,
        originalName: videoOriginalFilenames[video.path] ?? video.name,
      ));
      mediaFsUris[video.path] = 'fs://$fsFilename';
    }
    final videoUris = savedVideos.map((video) => video.fsUri).toList();
    final allAssetRefs = [
      ...assetRefs,
      ...videoUris.map((uri) => '[video]($uri)'),
    ];
    final title =
        _deriveTitle(trimmed, savedImages.length + savedVideos.length);

    String? rewrittenRichContent;
    if (richContent != null && richContent.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(richContent);
        rewrittenRichContent = jsonEncode(
          _replaceMediaPaths(decoded, mediaFsUris),
        );
      } catch (e) {
        _logger.warning('Failed to rewrite rich content media paths: $e');
        rewrittenRichContent = richContent;
      }
    }

    final updated = await fs.updateCardFile(
      userId,
      factId,
      (card) => card.copyWith(
        status: 'completed',
        createdAt: ts,
        timestamp: ts,
        title: title,
        address: '',
        tags: cardTags,
        fact: trimmed,
        assets: allAssetRefs,
        uiConfigs: [
          UiConfig(
            templateId: templateId,
            data: QuickNoteTemplateMapper.buildData(
              templateId: templateId,
              text: trimmed,
              title: title,
              tags: cardTags,
              imageUris: imageUris,
              videoUris: videoUris,
              richContent: rewrittenRichContent,
              cardId: factId,
            ),
          ),
        ],
        clearFailureReason: true,
      ),
      createIfNotExists: true,
    );
    if (updated == null) {
      throw StateError('Failed to save card $factId');
    }

    await emitTimelineCardAdded(
      userId: userId,
      cardId: factId,
      cardData: updated,
    );

    if (organizeWithAi) {
      await _publishAndOrganize(
        userId: userId,
        factId: factId,
        trimmed: trimmed,
        allAssetRefs: allAssetRefs,
        savedImages: savedImages,
        savedVideos: savedVideos,
        ts: ts,
      );
    }
    if (enqueueTemplateEnrich) {
      await _enqueueTemplateEnrich(userId, factId, trimmed, ts);
    }
    return factId;
  }

  /// Queues the optional background "AI enriches the card template" task.
  /// Failures never affect the already-saved card.
  Future<void> _enqueueTemplateEnrich(
    String userId,
    String factId,
    String rawText,
    int ts,
  ) async {
    try {
      await LocalTaskExecutor.instance.enqueueTask(
        userId: userId,
        taskType: QuickNoteEnrichService.taskType,
        payload: {
          'card_id': factId,
          'raw_text': rawText,
          'created_at_ts': ts,
        },
      );
    } catch (e) {
      _logger.warning('Failed to enqueue quick note template enrichment: $e');
    }
  }

  /// Updates a previously saved raw card in place and re-runs the same AI
  /// organization pipeline, without adding a second timeline card.
  ///
  /// Used by the home-screen note widget: the first save creates the card via
  /// [saveRawCard]; later edits keep the same card id and only replace the
  /// text. An empty [message] clears the card content and skips organizing.
  Future<void> updateRawCard({
    required String cardId,
    required String message,
    bool organizeWithAi = true,
  }) async {
    final userId = await UserStorage.getUserId();
    if (userId == null || userId.isEmpty) {
      throw StateError('User not logged in');
    }
    final trimmed = message
        .trim()
        .replaceAllMapped(RegExp(r'\\([#＃][^\s#＃])'), (m) => m.group(1)!);
    final fs = FileSystemService.instance;
    final existing = await fs.readCardFile(userId, cardId);
    if (existing == null) {
      throw StateError('Card not found: $cardId');
    }

    final title = trimmed.isEmpty ? '' : _deriveTitle(trimmed, 0);
    // Keep hashtag tags in sync with the edited text while preserving tags
    // that were added elsewhere (for example by AI organization).
    final oldHashtags = normalizeTagList(
      extractHashtagsFromText(existing.fact ?? ''),
    );
    final newHashtags = normalizeTagList(extractHashtagsFromText(trimmed));
    if (newHashtags.isNotEmpty) {
      await ensureUserTagsExist(userId, newHashtags);
    }
    final nextTags = normalizeTagList([
      ...normalizeTagList(existing.tags).where(
        (tag) => !oldHashtags.any(
          (old) => old.toLowerCase() == tag.toLowerCase(),
        ),
      ),
      ...newHashtags,
    ]);
    final error = await updateCardContentEndpoint(
      cardId,
      title: title,
      fact: trimmed,
      tags: nextTags,
    );
    if (error != null) {
      throw StateError(error);
    }
    if (!organizeWithAi || trimmed.isEmpty) return;

    final ts = existing.timestamp != 0
        ? existing.timestamp
        : DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await _publishAndOrganize(
      userId: userId,
      factId: cardId,
      trimmed: trimmed,
      allAssetRefs: existing.assets,
      savedImages: const [],
      savedVideos: const [],
      ts: ts,
    );
  }

  /// Shared tail of direct-record saves: notify the timeline, sync memory and
  /// enqueue the PKM organization task. Saving the card itself already
  /// succeeded, so each side effect is logged and swallowed on failure.
  Future<void> _publishAndOrganize({
    required String userId,
    required String factId,
    required String trimmed,
    required List<String> allAssetRefs,
    required List<AgentImageAttachment> savedImages,
    required List<({String fsUri, String relativePath, String? originalName})>
        savedVideos,
    required int ts,
  }) async {
    try {
      await GlobalEventBus.instance.publish(
        userId: userId,
        event: SystemEvent(
          type: SystemEventTypes.userInputSubmitted,
          source: 'direct_record_service.save_raw_card',
          payload: UserInputSubmittedPayload(
            factId: factId,
            assetPaths: allAssetRefs,
            combinedText: trimmed,
            markdownEntry: '',
            createdAtTs: ts,
            pkmCreatedAtTs: ts.toDouble(),
          ),
        ),
      );
    } catch (e) {
      _logger.warning('Failed to publish userInputSubmitted for $factId: $e');
    }
    try {
      await MemorySyncService.instance.enqueueFact(userId, factId);
    } catch (e) {
      _logger.warning('Failed to enqueue memory sync for $factId: $e');
    }

    try {
      await LocalTaskExecutor.instance.enqueueTask(
        userId: userId,
        taskType: organizeTaskType,
        payload: {
          'fact_id': factId,
          'raw_text': trimmed,
          'asset_refs': allAssetRefs,
          'image_attachments': savedImages.map((e) => e.toTaskJson()).toList(),
          'video_attachments': savedVideos
              .map((e) => {
                    'fs_uri': e.fsUri,
                    'relative_path': e.relativePath,
                    if (e.originalName != null) 'original_name': e.originalName,
                  })
              .toList(),
          'created_at_ts': ts,
        },
      );
    } catch (e) {
      // Saving the card already succeeded; classification can be retried later.
      _logger.warning('Failed to enqueue direct-record organization: $e');
    }
  }

  dynamic _replaceMediaPaths(dynamic value, Map<String, String> replacements) {
    if (value is String) {
      return replacements[value] ?? value;
    }
    if (value is List) {
      return value.map((item) => _replaceMediaPaths(item, replacements)).toList();
    }
    if (value is Map) {
      return value.map(
        (key, item) => MapEntry(key, _replaceMediaPaths(item, replacements)),
      );
    }
    return value;
  }

  Future<void> handleOrganizeTask(
    String userId,
    Map<String, dynamic> payload,
    TaskContext context,
  ) async {
    final factId = payload['fact_id']?.toString() ?? '';
    final rawText = payload['raw_text']?.toString() ?? '';
    if (factId.isEmpty) return;

    LLMConfig config;
    try {
      config = await UserStorage.getAgentLLMConfig(
        AgentDefinitions.chatAgent,
        defaultClientKey: LLMConfig.defaultClientKey,
      );
    } catch (e) {
      _logger.info('Skip direct-record organization (no model config): $e');
      return;
    }
    if (!config.isValid) {
      _logger.info('Skip direct-record organization (invalid model config).');
      return;
    }

    final clientResources = await UserStorage.buildLLMResources(config);
    String overview;
    try {
      overview = await buildPkmOverviewForUser(userId);
    } catch (e) {
      overview = '';
      _logger.warning('Failed to build PKM overview for $factId: $e');
    }

    final imageAttachments = <ChildImageAttachment>[];
    final rawImages = payload['image_attachments'];
    if (rawImages is List) {
      for (final raw in rawImages) {
        if (raw is! Map) continue;
        final image = AgentImageAttachment.fromTaskJson(raw);
        if (image == null) continue;
        final absolutePath =
            FileSystemService.instance.toAbsolutePath(image.relativePath);
        final inline = await inlineImageForLlm(
          absolutePath: absolutePath,
          fallbackMimeType: image.mimeType,
          logLabel: image.relativePath,
        );
        imageAttachments
            .add(ChildImageAttachment(image: image, inline: inline));
      }
    }

    final result = await runSuperAgentChild(
      config: SuperAgentChildConfig(
        childName: 'direct_record_pkm_child',
        taskBrief:
            'Organize this newly saved record into the P.A.R.A knowledge base. '
            'The raw card is already saved and must not be rewritten. '
            'Classify the content and save/update the appropriate PKM files; '
            'skip organization only if the content has no recordable value.',
        skills: [
          PkmSkill(
            forceActivate: true,
            workingDirectory: '/PKM',
            enableFinishSummary: true,
          ),
        ],
        toolProfile: ChildToolProfile.full,
        readRootPaths: const ['/PKM'],
        writeRootPaths: const ['/PKM'],
        contextPacket: {
          if (overview.trim().isNotEmpty) 'pkm_overview': overview,
          'fact_id': factId,
          'raw_text': rawText,
          'asset_refs': payload['asset_refs'] ?? const [],
          'created_at_ts': payload['created_at_ts'] ?? 0,
        },
        imageAttachments: imageAttachments,
      ),
      client: clientResources.client,
      modelConfig: clientResources.modelConfig,
      userId: userId,
    );

    if (result.status == SuperAgentChildStatus.failed ||
        result.status == SuperAgentChildStatus.needsParentInput) {
      throw StateError(result.error ?? result.summary);
    }
  }

  String _deriveTitle(String text, int imageCount) {
    final firstLine = text
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .firstWhere((line) => line.isNotEmpty, orElse: () => '');
    if (firstLine.isNotEmpty) {
      return firstLine.length <= 30
          ? firstLine
          : '${firstLine.substring(0, 30)}…';
    }
    return imageCount > 0
        ? UserStorage.l10n.recordImageTitle
        : UserStorage.l10n.recordDefaultTitle;
  }
}
