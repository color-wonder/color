import 'package:logging/logging.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/memory_sync_service.dart';
import 'package:color/data/services/summary_store.dart';
import 'package:color/data/services/timeline_card_event_publisher.dart';
import 'package:color/domain/models/card_model.dart';
import 'package:color/domain/models/scheduled_summary_config.dart';
import 'package:color/domain/models/summary_record.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/user_storage.dart';

/// One-time migration: legacy summary cards (tagged or carrying
/// `summary_rule_id`) become standalone [SummaryRecord] files and the old
/// cards are removed from the timeline.
class SummaryMigrationService {
  SummaryMigrationService({
    FileSystemService? fileSystem,
    SummaryStore? store,
  })  : _fileSystem = fileSystem ?? FileSystemService.instance,
        _store = store ?? SummaryStore.instance;

  static final SummaryMigrationService instance = SummaryMigrationService();

  final FileSystemService _fileSystem;
  final SummaryStore _store;
  final Logger _logger = getLogger('SummaryMigrationService');

  Future<int> migrateLegacyCards(String userId) async {
    if (await UserStorage.isSummariesMigrated(userId)) return 0;
    if (!FileSystemService.isInitialized) return 0;
    final rules = await UserStorage.getScheduledSummaryRules();
    final ruleById = <String, ScheduledSummaryRule>{
      for (final rule in rules) rule.id: rule,
      for (final rule in ScheduledSummaryRule.defaults()) rule.id: rule,
    };
    final ruleByTag = <String, ScheduledSummaryRule>{
      for (final rule in ScheduledSummaryRule.defaults())
        rule.tagName.toLowerCase(): rule,
      for (final rule in rules) rule.tagName.toLowerCase(): rule,
    };

    final files = await _fileSystem.listAllCardFiles(userId);
    var migrated = 0;
    var hadFailure = false;
    for (final file in files) {
      final factId = _fileSystem.factIdFromCardPath(file);
      if (factId == null) continue;
      try {
        final card = await _fileSystem.readCardFile(userId, factId);
        if (card == null || card.deleted == true) continue;
        final match = _resolveSummaryMatch(card, ruleById, ruleByTag);
        if (match == null) continue;

        final rule = match.rule;
        final occurrence = _occurrenceFor(card, factId, match.periodHint);
        final content = _extractContent(card);
        if (content.isEmpty) {
          _logger.warning('Skip legacy summary card without content: $factId');
          continue;
        }
        final range = rule?.recordRange(occurrence) ??
            (
              start: DateTime(
                occurrence.year,
                occurrence.month,
                occurrence.day,
              ),
              end: DateTime(
                occurrence.year,
                occurrence.month,
                occurrence.day,
                23,
                59,
                59,
                999,
              ),
            );
        final ruleName = rule?.displayName ?? match.fallbackName;
        final title = (card.title ?? '').trim().isNotEmpty
            ? card.title!.trim()
            : '$ruleName · ${rule?.rangeLabel(occurrence) ?? _ymd(occurrence)}';
        final summaryId = rule != null
            ? SummaryStore.newSummaryId(rule.id, occurrence)
            : SummaryStore.legacySummaryId(factId);
        final existing = await _store.readSummary(userId, summaryId);
        if (existing == null) {
          final generatedAt = _dateFromCard(card) ?? occurrence;
          final record = SummaryRecord(
            id: summaryId,
            ruleId: rule?.id ?? match.fallbackRuleId,
            ruleName: ruleName,
            title: title,
            content: content,
            periodStart: range.start,
            periodEnd: range.end,
            occurrence: occurrence,
            generatedAt: generatedAt,
            updatedAt: generatedAt,
            sourceCount: 1,
            sourceCardIds: [factId],
          );
          await _store.saveSummary(userId, record);
          try {
            await MemorySyncService.instance.enqueueSummary(userId, summaryId);
          } catch (e) {
            _logger.warning(
              'Failed to enqueue migrated summary $summaryId for memory: $e',
            );
          }
        }
        final deleted = await _fileSystem.deleteCard(userId, factId);
        if (!deleted) {
          hadFailure = true;
          _logger.warning('Failed to delete migrated summary card $factId');
          continue;
        }
        emitTimelineCardRemoved(cardId: factId);
        migrated++;
      } catch (e, st) {
        hadFailure = true;
        _logger.warning('Failed to migrate summary card $factId: $e', e, st);
      }
    }
    if (!hadFailure) {
      await UserStorage.markSummariesMigrated(userId);
    }
    if (migrated > 0) {
      _logger.info('Migrated $migrated legacy summary cards for $userId');
    }
    return migrated;
  }

  _SummaryMatch? _resolveSummaryMatch(
    CardData card,
    Map<String, ScheduledSummaryRule> ruleById,
    Map<String, ScheduledSummaryRule> ruleByTag,
  ) {
    String? ruleId;
    String? periodHint;
    for (final ui in card.uiConfigs) {
      final rawId = ui.data['summary_rule_id'];
      if (rawId is String && rawId.trim().isNotEmpty) {
        ruleId = rawId.trim();
        final rawPeriod = ui.data['summary_period_start'];
        if (rawPeriod is String) periodHint = rawPeriod;
        break;
      }
    }
    if (ruleId != null) {
      return _SummaryMatch(
        rule: ruleById[ruleId],
        fallbackRuleId: ruleId,
        fallbackName: ruleById[ruleId]?.displayName ?? '总结',
        periodHint: periodHint,
      );
    }
    for (final tag in card.tags) {
      final normalized = tag.trim().replaceFirst(RegExp(r'^#'), '');
      final rule = ruleByTag[normalized.toLowerCase()];
      if (rule != null) {
        return _SummaryMatch(
          rule: rule,
          fallbackRuleId: rule.id,
          fallbackName: rule.displayName,
        );
      }
    }
    return null;
  }

  DateTime _occurrenceFor(CardData card, String factId, String? periodHint) {
    if (periodHint != null) {
      final parsed = DateTime.tryParse(periodHint);
      if (parsed != null) return parsed;
    }
    return _dateFromCard(card) ?? _fileSystem.parseFactIdDate(factId);
  }

  DateTime? _dateFromCard(CardData card) {
    final ts = card.createdAt ?? card.timestamp;
    if (ts > 0) {
      return DateTime.fromMillisecondsSinceEpoch(ts * 1000);
    }
    return null;
  }

  String _extractContent(CardData card) {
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

  String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

class _SummaryMatch {
  const _SummaryMatch({
    required this.rule,
    required this.fallbackRuleId,
    required this.fallbackName,
    this.periodHint,
  });

  final ScheduledSummaryRule? rule;
  final String fallbackRuleId;
  final String fallbackName;
  final String? periodHint;
}
