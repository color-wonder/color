import 'dart:async';
import 'dart:convert';

import 'package:dart_agent_core/dart_agent_core.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/db/app_database.dart';
import 'package:color/data/services/memory_sync_service.dart';
import 'package:color/data/services/summary_migration_service.dart';
import 'package:color/data/services/summary_store.dart';
import 'package:color/data/services/summary_context_builder.dart';
import 'package:color/domain/models/agent_definitions.dart';
import 'package:color/domain/models/card_model.dart';
import 'package:color/domain/models/llm_config.dart';
import 'package:color/domain/models/scheduled_summary_config.dart';
import 'package:color/domain/models/summary_record.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/agent/prompt_registry.dart';
import 'package:color/agent/prompt_catalog.dart';
import 'package:path/path.dart' as p;
import 'package:workmanager/workmanager.dart';
import 'package:color/utils/formatters.dart';
import 'package:color/utils/durations.dart';

/// Result of one scheduled rule check.
enum ScheduledSummaryRunStatus { generated, noRecords, skipped, error }

class ScheduledSummaryRunResult {
  const ScheduledSummaryRunResult({
    required this.ruleId,
    required this.status,
    this.factId,
    this.message,
  });

  final String ruleId;
  final ScheduledSummaryRunStatus status;
  final String? factId;
  final String? message;

  @override
  String toString() => 'ScheduledSummaryRunResult($ruleId, $status, $message)';
}

/// Injectable storage/generation boundary so orchestration can be unit tested
/// without a real LLM or workspace.
abstract class ScheduledSummaryBackend {
  Future<List<CardData>> loadCards(
    String userId,
    DateTime start,
    DateTime end,
  );

  Future<String> generateSummary({
    required String userId,
    required ScheduledSummaryRule rule,
    required DateTime occurrence,
    required DateTime rangeStart,
    required DateTime rangeEnd,
    required List<CardData> cards,
  });

  Future<String> saveSummaryCard({
    required String userId,
    required ScheduledSummaryRule rule,
    required DateTime occurrence,
    required String content,
    required DateTime generatedAt,
  });
}

/// Default backend: reads workspace cards, calls the chat agent's configured
/// LLM, and stores the result as a standalone summary record.
class DefaultScheduledSummaryBackend implements ScheduledSummaryBackend {
  final Logger _logger = getLogger('ScheduledSummaryBackend');

  static const int maxCardChars = 900;
  static const int maxDigestChars = 12000;
  static const int maxSummaryChars = 6000;

  @override
  Future<List<CardData>> loadCards(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    final fs = FileSystemService.instance;
    final startDay = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);
    final files = await fs.getCardFilesInDateRange(userId, startDay, endDay);
    var goalCardIds = const <String>{};
    try {
      if (AppDatabase.isInitialized) {
        goalCardIds =
            (await TodoRepository.instance.listAllGoalCardIds()).toSet();
      }
    } catch (_) {
      // Goal cards are excluded from summaries when the todo store is ready.
    }
    final cards = <CardData>[];
    for (final file in files) {
      final parts = p.split(file);
      if (parts.length < 3) continue;
      final year = parts[parts.length - 3];
      final month = parts[parts.length - 2];
      final name = parts[parts.length - 1].replaceAll('.yaml', '');
      final separator = name.indexOf('_');
      if (separator <= 0) continue;
      final day = name.substring(0, separator);
      final tsPart = name.substring(separator + 1);
      final factId = '$year/$month/$day.md#$tsPart';
      if (goalCardIds.contains(factId)) continue;
      final card = await fs.readCardFile(userId, factId);
      if (card == null) continue;
      if (card.deleted == true) continue;
      if (card.status == 'processing') continue;
      cards.add(card);
    }
    cards.sort((a, b) {
      final at = a.createdAt ?? a.timestamp;
      final bt = b.createdAt ?? b.timestamp;
      return at.compareTo(bt);
    });
    return cards;
  }

  @override
  Future<String> generateSummary({
    required String userId,
    required ScheduledSummaryRule rule,
    required DateTime occurrence,
    required DateTime rangeStart,
    required DateTime rangeEnd,
    required List<CardData> cards,
  }) async {
    final config = await UserStorage.getAgentLLMConfig(
      AgentDefinitions.chatAgent,
      defaultClientKey: LLMConfig.defaultClientKey,
    );
    if (!config.isValid) {
      throw StateError('AI 模型尚未配置，无法生成总结');
    }
    final resources = await UserStorage.buildLLMResources(config);
    final digest = buildDigest(cards);
    final rangeText =
        '${formatDateTimeMinute(rangeStart)} ~ ${formatDateTimeMinute(rangeEnd)}';
    final contextDigest = await SummaryContextBuilder.load(
      userId: userId,
      rangeStart: rangeStart,
      rangeEnd: rangeEnd,
    );
    final rawTemplate =
        PromptRegistry.instance.overrideFor('scheduled_summary_user') ??
            scheduledSummaryUserTemplate;
    var prompt = PromptRegistry.instance.resolve(
      'scheduled_summary_user',
      scheduledSummaryUserTemplate,
      variables: {
        'ruleName': rule.displayName,
        'rangeText': rangeText,
        'count': cards.length.toString(),
        'digest': digest,
        'moodDigest': contextDigest.moodDigest,
        'todoDigest': contextDigest.todoDigest,
      },
    );
    // Older user-edited templates may not include the mood / todo slots yet;
    // append the context so the summary still benefits from it.
    if (!rawTemplate.contains('{{moodDigest}}')) {
      prompt = '$prompt\n\n情绪日记摘要：\n${contextDigest.moodDigest}';
    }
    if (!rawTemplate.contains('{{todoDigest}}')) {
      prompt = '$prompt\n\n待办与目标进展：\n${contextDigest.todoDigest}';
    }
    final response = await resources.client.generate(
      [
        SystemMessage(
          PromptRegistry.instance.resolve(
            'scheduled_summary_system',
            scheduledSummarySystemPrompt,
          ),
        ),
        UserMessage([TextPart(prompt)]),
      ],
      modelConfig: resources.modelConfig,
    ).timeout(AppDurations.sec90);
    final text = sanitizeSummaryText(response.textOutput ?? '');
    if (text.isEmpty) {
      throw StateError('AI 返回了空的总结');
    }
    return text;
  }

  @override
  Future<String> saveSummaryCard({
    required String userId,
    required ScheduledSummaryRule rule,
    required DateTime occurrence,
    required String content,
    required DateTime generatedAt,
  }) async {
    final range = rule.recordRange(occurrence);
    final summaryId = SummaryStore.newSummaryId(rule.id, occurrence);
    final store = SummaryStore.instance;
    final existing = await store.readSummary(userId, summaryId);
    final record = SummaryRecord(
      id: summaryId,
      ruleId: rule.id,
      ruleName: rule.displayName,
      title: existing?.title ?? _summaryTitle(rule, occurrence),
      content: content,
      periodStart: range.start,
      periodEnd: range.end,
      occurrence: occurrence,
      generatedAt: existing?.generatedAt ?? generatedAt,
      updatedAt: generatedAt,
      sourceCount: existing?.sourceCount ?? 0,
      sourceCardIds: existing?.sourceCardIds ?? const [],
    );
    await store.saveSummary(userId, record);
    try {
      await MemorySyncService.instance.enqueueSummary(userId, summaryId);
    } catch (e) {
      _logger
          .warning('Failed to enqueue memory sync for summary $summaryId: $e');
    }
    return summaryId;
  }

  static String _summaryTitle(
    ScheduledSummaryRule rule,
    DateTime occurrence,
  ) {
    final label = '${rule.displayName} · ${rule.rangeLabel(occurrence)}';
    return label.length <= 60 ? label : '${label.substring(0, 59)}…';
  }

  /// Builds the compact record digest sent to the model.
  static String buildDigest(
    List<CardData> cards, {
    int maxChars = maxDigestChars,
  }) {
    final buffer = StringBuffer();
    for (final card in cards) {
      final text = _extractCardText(card);
      if (text.isEmpty) continue;
      final ts = card.createdAt ?? card.timestamp;
      final when = ts > 0
          ? formatDateTimeMinute(
              DateTime.fromMillisecondsSinceEpoch(ts * 1000),
            )
          : '未知时间';
      final title = (card.title ?? '').trim();
      final entry = StringBuffer()
        ..writeln('--- [$when]${title.isEmpty ? '' : ' $title'}');
      final trimmed = text.length <= maxCardChars
          ? text
          : '${text.substring(0, maxCardChars)}…';
      entry.writeln(trimmed);
      if (card.tags.isNotEmpty) {
        entry.writeln('标签：${card.tags.map((tag) => '#$tag').join(' ')}');
      }
      final candidate = entry.toString();
      if (buffer.length + candidate.length > maxChars) {
        final remaining = maxChars - buffer.length;
        if (remaining > 80) {
          buffer.write(candidate.substring(0, remaining));
        }
        buffer.writeln('\n（记录较多，已截断）');
        break;
      }
      buffer.write(candidate);
    }
    return buffer.toString().trim();
  }

  static String _extractCardText(CardData card) {
    final fact = (card.fact ?? '').trim();
    if (fact.isNotEmpty) return fact;
    for (final ui in card.uiConfigs) {
      if (ui.templateId == 'classic_card') {
        final content = ui.data['content']?.toString().trim() ?? '';
        if (content.isNotEmpty) return content;
      }
    }
    for (final ui in card.uiConfigs) {
      final content = ui.data['content']?.toString().trim() ?? '';
      if (content.isNotEmpty) return content;
    }
    return '';
  }

  /// Removes a surrounding Markdown code fence and trims whitespace.
  static String sanitizeSummaryText(String raw) {
    var text = raw.trim();
    if (text.startsWith('```')) {
      final firstNewline = text.indexOf('\n');
      if (firstNewline != -1) {
        text = text.substring(firstNewline + 1);
      }
    }
    if (text.endsWith('```')) {
      text = text.substring(0, text.length - 3);
    }
    text = text.trim();
    if (text.length > maxSummaryChars) {
      text = '${text.substring(0, maxSummaryChars)}…';
    }
    return text;
  }

}

/// Schedules and runs periodic AI summaries.
///
/// The service is intentionally additive: a broken schedule, missing model
/// configuration or offline network never affects recording or app startup.
class ScheduledSummaryService {
  ScheduledSummaryService({
    ScheduledSummaryBackend? backend,
    this.enableBackgroundScheduler = true,
  }) : _backend = backend ?? DefaultScheduledSummaryBackend();

  static final ScheduledSummaryService instance = ScheduledSummaryService();

  static const String taskName = 'scheduledSummaryTask';
  static const String uniqueName = 'scheduled_summary_next';
  static const String taskTag = 'scheduled_summary';
  static const Duration retryDelay = Duration(minutes: 30);
  static const Duration foregroundInterval = AppDurations.sec45;

  final ScheduledSummaryBackend _backend;
  final bool enableBackgroundScheduler;
  final Logger _logger = getLogger('ScheduledSummaryService');

  bool _running = false;
  Timer? _foregroundTimer;

  /// Ensures enabled rules have a run marker and catches up on a missed run.
  Future<void> bootstrap() async {
    try {
      final rules = await UserStorage.getScheduledSummaryRules();
      await _ensureBaselineForEnabled(rules, DateTime.now());
      // Startup runs before ColorRouter initializes the workspace filesystem.
      // Leave an immediate catch-up to the foreground tick or background job
      // in that case instead of failing and marking a retry attempt.
      if (FileSystemService.isInitialized) {
        final userId = await UserStorage.getUserId();
        if (userId != null) {
          try {
            await SummaryMigrationService.instance.migrateLegacyCards(userId);
          } catch (e, st) {
            _logger.warning('Legacy summary migration failed: $e', e, st);
          }
        }
        await runDueSummaries();
      } else {
        _logger.info(
          'Filesystem not ready; scheduled summary catch-up deferred.',
        );
      }
      await scheduleNext();
      startForegroundWatcher();
    } catch (e, st) {
      _logger.warning('Scheduled summary bootstrap failed: $e', e, st);
    }
  }

  /// Starts the in-app periodic check. Only the first call has an effect.
  void startForegroundWatcher() {
    if (_foregroundTimer != null) return;
    _foregroundTimer = Timer.periodic(foregroundInterval, (_) {
      unawaited(_foregroundTick());
    });
  }

  void stopForegroundWatcher() {
    _foregroundTimer?.cancel();
    _foregroundTimer = null;
  }

  Future<void> _foregroundTick() async {
    if (_running) return;
    if (!FileSystemService.isInitialized) return;
    try {
      final results = await runDueSummaries();
      if (results.any((result) =>
          result.status == ScheduledSummaryRunStatus.generated ||
          result.status == ScheduledSummaryRunStatus.noRecords ||
          result.status == ScheduledSummaryRunStatus.error)) {
        await scheduleNext();
      }
    } catch (e, st) {
      _logger.warning('Scheduled summary foreground check failed: $e', e, st);
    }
  }

  /// Applies saved settings. Newly enabled or changed rules start from the
  /// current occurrence so enabling a rule never immediately generates a
  /// retroactive card.
  Future<void> applyConfig(
    List<ScheduledSummaryRule> rules, {
    List<ScheduledSummaryRule>? previousRules,
  }) async {
    final now = DateTime.now();
    for (final rule in rules) {
      if (!rule.enabled) continue;
      final previous = _findRule(previousRules, rule.id);
      final scheduleChanged = previous == null ||
          !previous.enabled ||
          !_sameSchedule(previous, rule);
      final last = await UserStorage.getSummaryLastOccurrence(rule.id);
      if (scheduleChanged || last == null) {
        final latest = rule.previousOccurrence(now);
        if (latest != null) {
          await UserStorage.setSummaryLastOccurrence(rule.id, latest);
        }
      }
    }
    await scheduleNext();
    startForegroundWatcher();
  }

  Future<void> _ensureBaselineForEnabled(
    List<ScheduledSummaryRule> rules,
    DateTime now,
  ) async {
    for (final rule in rules) {
      if (!rule.enabled) continue;
      final last = await UserStorage.getSummaryLastOccurrence(rule.id);
      if (last != null) continue;
      final latest = rule.previousOccurrence(now);
      if (latest != null) {
        await UserStorage.setSummaryLastOccurrence(rule.id, latest);
      }
    }
  }

  /// Generates one card for every enabled rule whose latest occurrence has not
  /// been handled yet. Errors are isolated per rule.
  Future<List<ScheduledSummaryRunResult>> runDueSummaries({
    String? userId,
    DateTime? now,
  }) async {
    if (_running) return const [];
    _running = true;
    final results = <ScheduledSummaryRunResult>[];
    try {
      final resolvedUserId = userId ?? await UserStorage.getUserId();
      if (resolvedUserId == null || resolvedUserId.isEmpty) {
        _logger.info('Skip scheduled summaries: no active user.');
        return results;
      }
      final rules = await UserStorage.getScheduledSummaryRules();
      if (rules.isEmpty) return results;
      final nowDt = now ?? DateTime.now();
      final summaryTags = _summaryTags(rules);

      for (final rule in rules) {
        if (!rule.enabled) continue;
        final latest = rule.previousOccurrence(nowDt);
        if (latest == null) continue;
        final last = await UserStorage.getSummaryLastOccurrence(rule.id);
        if (last != null && !latest.isAfter(last)) continue;

        final attempt = await UserStorage.getSummaryLastAttempt(rule.id);
        if (attempt != null &&
            (last == null || attempt.isAfter(last)) &&
            nowDt.difference(attempt) < retryDelay) {
          results.add(ScheduledSummaryRunResult(
            ruleId: rule.id,
            status: ScheduledSummaryRunStatus.skipped,
            message: '等待重试',
          ));
          continue;
        }

        await UserStorage.setSummaryLastAttempt(rule.id, nowDt);
        final range = rule.recordRange(latest);
        try {
          final loaded = await _backend.loadCards(
            resolvedUserId,
            range.start,
            range.end,
          );
          final cards = loaded
              .where((card) => !_isSummaryCard(card, summaryTags))
              .toList();
          if (cards.isEmpty) {
            await UserStorage.setSummaryLastOccurrence(rule.id, latest);
            results.add(ScheduledSummaryRunResult(
              ruleId: rule.id,
              status: ScheduledSummaryRunStatus.noRecords,
              message: '这段时间没有记录',
            ));
            continue;
          }
          final content = await _backend.generateSummary(
            userId: resolvedUserId,
            rule: rule,
            occurrence: latest,
            rangeStart: range.start,
            rangeEnd: range.end,
            cards: cards,
          );
          final factId = await _backend.saveSummaryCard(
            userId: resolvedUserId,
            rule: rule,
            occurrence: latest,
            content: content,
            generatedAt: nowDt,
          );
          await UserStorage.setSummaryLastOccurrence(rule.id, latest);
          results.add(ScheduledSummaryRunResult(
            ruleId: rule.id,
            status: ScheduledSummaryRunStatus.generated,
            factId: factId,
          ));
          _logger.info(
            'Generated ${rule.displayName} summary $factId '
            'for ${rule.rangeLabel(latest)} (${cards.length} records)',
          );
        } catch (e, st) {
          _logger.warning(
            'Failed to generate ${rule.displayName} summary: $e',
            e,
            st,
          );
          results.add(ScheduledSummaryRunResult(
            ruleId: rule.id,
            status: ScheduledSummaryRunStatus.error,
            message: e.toString(),
          ));
        }
      }
      return results;
    } finally {
      _running = false;
    }
  }

  /// Generates a summary for an existing rule and occurrence on user demand
  /// (e.g. Regenerate on the summary detail page). Does not move the schedule
  /// watermark so the normal background schedule stays intact.
  Future<String> generateForRule({
    required ScheduledSummaryRule rule,
    required DateTime occurrence,
    String? userId,
    DateTime? now,
  }) async {
    if (_running) {
      throw StateError('当前已有总结任务在运行，请稍后再试');
    }
    _running = true;
    try {
      final resolvedUserId = userId ?? await UserStorage.getUserId();
      if (resolvedUserId == null || resolvedUserId.isEmpty) {
        throw StateError('尚未登录，无法生成总结');
      }
      final rules = await UserStorage.getScheduledSummaryRules();
      final summaryTags = _summaryTags(rules);
      final range = rule.recordRange(occurrence);
      final loaded = await _backend.loadCards(
        resolvedUserId,
        range.start,
        range.end,
      );
      final cards =
          loaded.where((card) => !_isSummaryCard(card, summaryTags)).toList();
      if (cards.isEmpty) {
        throw StateError('这段时间没有可总结的记录');
      }
      final content = await _backend.generateSummary(
        userId: resolvedUserId,
        rule: rule,
        occurrence: occurrence,
        rangeStart: range.start,
        rangeEnd: range.end,
        cards: cards,
      );
      return _backend.saveSummaryCard(
        userId: resolvedUserId,
        rule: rule,
        occurrence: occurrence,
        content: content,
        generatedAt: now ?? DateTime.now(),
      );
    } finally {
      _running = false;
    }
  }

  /// Generates a one-off summary for an explicit [start]..[end] range. Does
  /// not touch any scheduled rule or its watermark, so manual summaries never
  /// interfere with the background schedule.
  Future<String> generateForRange({
    required DateTime start,
    required DateTime end,
    required String ruleName,
    String? userId,
    DateTime? now,
  }) async {
    if (_running) {
      throw StateError('当前已有总结任务在运行，请稍后再试');
    }
    _running = true;
    try {
      final resolvedUserId = userId ?? await UserStorage.getUserId();
      if (resolvedUserId == null || resolvedUserId.isEmpty) {
        throw StateError('尚未登录，无法生成总结');
      }
      if (!end.isAfter(start)) {
        throw StateError('结束时间需晚于开始时间');
      }
      final rules = await UserStorage.getScheduledSummaryRules();
      final summaryTags = _summaryTags(rules);
      final loaded = await _backend.loadCards(resolvedUserId, start, end);
      final cards =
          loaded.where((card) => !_isSummaryCard(card, summaryTags)).toList();
      if (cards.isEmpty) {
        throw StateError('这段时间没有可总结的记录');
      }
      final generatedAt = now ?? DateTime.now();
      final syntheticRule = ScheduledSummaryRule(
        id: 'manual',
        name: ruleName,
        enabled: false,
        hour: generatedAt.hour,
        minute: generatedAt.minute,
        unit: SummaryScheduleUnit.day,
      );
      final content = await _backend.generateSummary(
        userId: resolvedUserId,
        rule: syntheticRule,
        occurrence: end,
        rangeStart: start,
        rangeEnd: end,
        cards: cards,
      );
      final summaryId = 'summary_manual_'
          '${start.millisecondsSinceEpoch}_${end.millisecondsSinceEpoch}';
      final record = SummaryRecord(
        id: summaryId,
        ruleId: 'manual',
        ruleName: ruleName,
        title: '$ruleName · ${_formatYmdRange(start, end)}',
        content: content,
        periodStart: start,
        periodEnd: end,
        occurrence: end,
        generatedAt: generatedAt,
        updatedAt: generatedAt,
        sourceCount: cards.length,
        sourceCardIds: const [],
      );
      await SummaryStore.instance.saveSummary(resolvedUserId, record);
      try {
        await MemorySyncService.instance
            .enqueueSummary(resolvedUserId, summaryId);
      } catch (e) {
        _logger
            .warning('Failed to enqueue memory sync for summary $summaryId: $e');
      }
      return summaryId;
    } finally {
      _running = false;
    }
  }

  static String _formatYmdRange(DateTime start, DateTime end) {
    String ymd(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    final startLabel = ymd(start);
    final endLabel = ymd(end);
    return startLabel == endLabel ? startLabel : '$startLabel ~ $endLabel';
  }

  Set<String> _summaryTags(List<ScheduledSummaryRule> rules) => {
        ...ScheduledSummaryRule.defaults().map((rule) => rule.tagName),
        ...rules.map((rule) => rule.tagName),
      };

  bool _isSummaryCard(CardData card, Set<String> summaryTags) =>
      card.deleted == true ||
      card.tags.any(summaryTags.contains) ||
      card.uiConfigs.any((ui) => ui.data['summary_rule_id'] != null);

  /// Delay until the next due or scheduled rule check, or null when idle.
  Future<Duration?> nextWakeDelay(DateTime now) async {
    final rules = await UserStorage.getScheduledSummaryRules();
    Duration? earliest;
    var hasEnabled = false;
    for (final rule in rules) {
      if (!rule.enabled) continue;
      hasEnabled = true;
      final latest = rule.previousOccurrence(now);
      final last = await UserStorage.getSummaryLastOccurrence(rule.id);
      final due = latest != null && (last == null || latest.isAfter(last));
      Duration delay;
      if (due) {
        final attempt = await UserStorage.getSummaryLastAttempt(rule.id);
        if (attempt != null &&
            (last == null || attempt.isAfter(last)) &&
            now.difference(attempt) < retryDelay) {
          delay = retryDelay - now.difference(attempt);
        } else {
          delay = AppDurations.sec1;
        }
      } else {
        final next = rule.nextOccurrence(now);
        if (next == null) continue;
        delay = next.difference(now);
      }
      if (earliest == null || delay < earliest) earliest = delay;
    }
    if (!hasEnabled) return null;
    return earliest;
  }

  /// Registers the next one-off WorkManager check. Android only; other
  /// platforms rely on the foreground watcher and startup catch-up.
  Future<void> scheduleNext({
    DateTime? now,
    bool fromBackground = false,
  }) async {
    if (!enableBackgroundScheduler) return;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final delay = await nextWakeDelay(now ?? DateTime.now());
      if (!fromBackground) {
        await Workmanager().cancelByUniqueName(uniqueName);
      }
      if (delay == null) return;
      final safeDelay = delay < const Duration(minutes: 1)
          ? const Duration(minutes: 1)
          : delay;
      await Workmanager().registerOneOffTask(
        uniqueName,
        taskName,
        inputData: const {'source': 'scheduled_summary'},
        initialDelay: safeDelay,
        constraints: Constraints(
          networkType: NetworkType.connected,
          requiresBatteryNotLow: false,
          requiresCharging: false,
          requiresDeviceIdle: false,
          requiresStorageNotLow: false,
        ),
        // The current background worker owns the unique work chain. Appending
        // the next check lets this worker finish instead of cancelling itself
        // (which would also tear down its Flutter isolate mid-run).
        existingWorkPolicy: fromBackground
            ? ExistingWorkPolicy.append
            : ExistingWorkPolicy.replace,
        tag: taskTag,
        // Do not pass outOfQuotaPolicy here: the workmanager plugin maps any
        // non-null value to setExpedited(), and Android rejects expedited
        // one-off work that also has an initial delay.
      );
      _logger.info(
        'Scheduled next summary check in ${safeDelay.inMinutes} min '
        '(raw ${delay.inSeconds}s)',
      );
    } catch (e, st) {
      _logger.warning('Failed to schedule summary check: $e', e, st);
    }
  }

  Future<void> cancelScheduling() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await Workmanager().cancelByUniqueName(uniqueName);
    } catch (e) {
      _logger.warning('Failed to cancel summary schedule: $e');
    }
  }

  ScheduledSummaryRule? _findRule(
    List<ScheduledSummaryRule>? rules,
    String id,
  ) {
    if (rules == null) return null;
    for (final rule in rules) {
      if (rule.id == id) return rule;
    }
    return null;
  }

  bool _sameSchedule(
    ScheduledSummaryRule a,
    ScheduledSummaryRule b,
  ) {
    return a.hour == b.hour &&
        a.minute == b.minute &&
        a.unit == b.unit &&
        a.interval == b.interval &&
        a.weekday == b.weekday &&
        a.dayOfMonth == b.dayOfMonth;
  }
}

/// Test helper: encode/decode a rule list for settings persistence tests.
String encodeScheduledSummaryRules(List<ScheduledSummaryRule> rules) {
  return jsonEncode(rules.map((rule) => rule.toJson()).toList());
}
