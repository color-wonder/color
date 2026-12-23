import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/services/scheduled_summary_service.dart';
import 'package:color/domain/models/card_model.dart';
import 'package:color/domain/models/scheduled_summary_config.dart';
import 'package:color/utils/user_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _dailyRule = ScheduledSummaryRule(
  id: ScheduledSummaryRule.dailyId,
  name: '每日总结',
  enabled: true,
  hour: 22,
  minute: 0,
  unit: SummaryScheduleUnit.day,
);

const _weeklyRule = ScheduledSummaryRule(
  id: ScheduledSummaryRule.weeklyId,
  name: '每周总结',
  enabled: true,
  hour: 22,
  minute: 0,
  unit: SummaryScheduleUnit.week,
  weekday: DateTime.sunday,
);

class _FakeSummaryBackend implements ScheduledSummaryBackend {
  _FakeSummaryBackend({this.cards = const []});

  List<CardData> cards;
  String? failRuleId;
  int loadCalls = 0;
  int generateCalls = 0;
  int saveCalls = 0;
  DateTime? lastStart;
  DateTime? lastEnd;
  List<CardData>? lastCards;

  @override
  Future<List<CardData>> loadCards(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    loadCalls++;
    lastStart = start;
    lastEnd = end;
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
    generateCalls++;
    lastCards = cards;
    lastStart = rangeStart;
    lastEnd = rangeEnd;
    if (failRuleId == rule.id) {
      throw StateError('fake LLM failure');
    }
    return '${rule.displayName}的总结';
  }

  @override
  Future<String> saveSummaryCard({
    required String userId,
    required ScheduledSummaryRule rule,
    required DateTime occurrence,
    required String content,
    required DateTime generatedAt,
  }) async {
    saveCalls++;
    return '2026/12/15.md#ts_${saveCalls + 10}';
  }
}

CardData _card(
  String factId, {
  String? fact = '写了一条记录',
  String? title = '测试记录',
  List<String> tags = const ['日常'],
  List<UiConfig> uiConfigs = const [],
  bool? deleted,
}) {
  return CardData(
    factId: factId,
    createdAt: 1765800000,
    timestamp: 1765800000,
    status: 'completed',
    tags: tags,
    uiConfigs: uiConfigs,
    title: title,
    fact: fact,
    deleted: deleted,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    UserStorage.resetPrefsCache();
    SharedPreferences.setMockInitialValues({
      'user_id': 'test-user',
      'language': 'en',
    });
  });

  group('ScheduledSummaryService', () {
    test('generates one card for a due rule and marks the occurrence',
        () async {
      await UserStorage.saveScheduledSummaryRules([_dailyRule]);
      final backend = _FakeSummaryBackend(
        cards: [_card('2026/12/15.md#ts_1')],
      );
      final service = ScheduledSummaryService(
        backend: backend,
        enableBackgroundScheduler: false,
      );

      final results = await service.runDueSummaries(
        userId: 'test-user',
        now: DateTime(2026, 12, 15, 22, 5),
      );

      expect(results.single.status, ScheduledSummaryRunStatus.generated);
      expect(results.single.factId, '2026/12/15.md#ts_11');
      expect(backend.loadCalls, 1);
      expect(backend.generateCalls, 1);
      expect(backend.saveCalls, 1);
      expect(backend.lastStart, DateTime(2026, 12, 15, 1));
      expect(backend.lastEnd, DateTime(2026, 12, 16, 0, 59, 59, 999));
      expect(
        await UserStorage.getSummaryLastOccurrence('daily'),
        DateTime(2026, 12, 15, 22, 0),
      );

      final second = await service.runDueSummaries(
        userId: 'test-user',
        now: DateTime(2026, 12, 15, 22, 10),
      );
      expect(second, isEmpty);
      expect(backend.generateCalls, 1);
    });

    test(
        'read-only summary cards, deleted cards and pending cards are '
        'excluded from the digest input', () async {
      await UserStorage.saveScheduledSummaryRules([_dailyRule]);
      final backend = _FakeSummaryBackend(
        cards: [
          _card('normal'),
          _card('tagged-summary', tags: const ['每日总结']),
          _card(
            'ui-summary',
            uiConfigs: const [
              UiConfig(
                templateId: 'classic_card',
                data: {'summary_rule_id': 'daily'},
              ),
            ],
          ),
          _card('deleted', deleted: true),
        ],
      );
      final service = ScheduledSummaryService(
        backend: backend,
        enableBackgroundScheduler: false,
      );

      final results = await service.runDueSummaries(
        userId: 'test-user',
        now: DateTime(2026, 12, 15, 22, 5),
      );

      expect(results.single.status, ScheduledSummaryRunStatus.generated);
      expect(backend.lastCards!.map((card) => card.factId), ['normal']);
    });

    test('marks a due rule handled when there are no records', () async {
      await UserStorage.saveScheduledSummaryRules([_dailyRule]);
      final backend = _FakeSummaryBackend();
      final service = ScheduledSummaryService(
        backend: backend,
        enableBackgroundScheduler: false,
      );

      final results = await service.runDueSummaries(
        userId: 'test-user',
        now: DateTime(2026, 12, 15, 22, 5),
      );

      expect(results.single.status, ScheduledSummaryRunStatus.noRecords);
      expect(backend.generateCalls, 0);
      expect(backend.saveCalls, 0);
      expect(
        await UserStorage.getSummaryLastOccurrence('daily'),
        DateTime(2026, 12, 15, 22, 0),
      );
    });

    test('throttles retries after a failure and succeeds after the delay',
        () async {
      await UserStorage.saveScheduledSummaryRules([_dailyRule]);
      final backend = _FakeSummaryBackend(
        cards: [_card('2026/12/15.md#ts_1')],
      )..failRuleId = 'daily';
      final service = ScheduledSummaryService(
        backend: backend,
        enableBackgroundScheduler: false,
      );
      final firstAttempt = DateTime(2026, 12, 15, 22, 5);

      final first = await service.runDueSummaries(
        userId: 'test-user',
        now: firstAttempt,
      );
      expect(first.single.status, ScheduledSummaryRunStatus.error);
      expect(backend.generateCalls, 1);
      expect(await UserStorage.getSummaryLastAttempt('daily'), firstAttempt);

      final throttled = await service.runDueSummaries(
        userId: 'test-user',
        now: firstAttempt.add(const Duration(minutes: 5)),
      );
      expect(throttled.single.status, ScheduledSummaryRunStatus.skipped);
      expect(backend.generateCalls, 1);

      backend.failRuleId = null;
      final retried = await service.runDueSummaries(
        userId: 'test-user',
        now: firstAttempt.add(const Duration(minutes: 31)),
      );
      expect(retried.single.status, ScheduledSummaryRunStatus.generated);
      expect(backend.generateCalls, 2);
      expect(await UserStorage.getSummaryLastAttempt('daily'), isNull);
    });

    test('one failing rule does not block another enabled rule', () async {
      await UserStorage.saveScheduledSummaryRules([_dailyRule, _weeklyRule]);
      final backend = _FakeSummaryBackend(
        cards: [_card('2026/12/20.md#ts_1')],
      )..failRuleId = 'daily';
      final service = ScheduledSummaryService(
        backend: backend,
        enableBackgroundScheduler: false,
      );

      final results = await service.runDueSummaries(
        userId: 'test-user',
        now: DateTime(2026, 12, 20, 22, 5),
      );

      expect(results.map((result) => result.ruleId), ['daily', 'weekly']);
      expect(results[0].status, ScheduledSummaryRunStatus.error);
      expect(results[1].status, ScheduledSummaryRunStatus.generated);
    });

    test('nextWakeDelay reports idle, due and scheduled delays', () async {
      final disabledService = ScheduledSummaryService(
        backend: _FakeSummaryBackend(),
        enableBackgroundScheduler: false,
      );
      expect(
        await disabledService.nextWakeDelay(DateTime(2026, 12, 15, 12)),
        isNull,
      );

      await UserStorage.saveScheduledSummaryRules([_dailyRule]);
      final service = ScheduledSummaryService(
        backend: _FakeSummaryBackend(),
        enableBackgroundScheduler: false,
      );
      await UserStorage.setSummaryLastOccurrence(
        'daily',
        DateTime(2026, 12, 15, 22, 0),
      );

      expect(
        await service.nextWakeDelay(DateTime(2026, 12, 15, 12)),
        const Duration(hours: 10),
      );

      await UserStorage.setSummaryLastOccurrence(
        'daily',
        DateTime(2026, 12, 14, 22, 0),
      );
      expect(
        await service.nextWakeDelay(DateTime(2026, 12, 15, 22, 5)),
        const Duration(seconds: 1),
      );
    });
  });

  group('DefaultScheduledSummaryBackend helpers', () {
    test('buildDigest includes title, fact and tags', () {
      final digest = DefaultScheduledSummaryBackend.buildDigest([
        _card(
          '2026/12/15.md#ts_1',
          title: '日报',
          fact: '完成了总结功能',
          tags: const ['工作'],
        ),
      ]);

      expect(digest, contains('日报'));
      expect(digest, contains('完成了总结功能'));
      expect(digest, contains('#工作'));
    });

    test('sanitizeSummaryText strips markdown fences and caps length', () {
      expect(
        DefaultScheduledSummaryBackend.sanitizeSummaryText(
          '```markdown\n总结内容\n```',
        ),
        '总结内容',
      );
      final longText =
          'a' * (DefaultScheduledSummaryBackend.maxSummaryChars + 5);
      final sanitized =
          DefaultScheduledSummaryBackend.sanitizeSummaryText(longText);
      expect(
        sanitized.length,
        DefaultScheduledSummaryBackend.maxSummaryChars + 1,
      );
      expect(sanitized.endsWith('…'), isTrue);
    });
  });
}
