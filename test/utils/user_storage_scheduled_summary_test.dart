import 'package:flutter_test/flutter_test.dart';
import 'package:color/domain/models/scheduled_summary_config.dart';
import 'package:color/utils/user_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    UserStorage.resetPrefsCache();
    SharedPreferences.setMockInitialValues({});
  });

  test('returns default rules when nothing is stored', () async {
    final rules = await UserStorage.getScheduledSummaryRules();

    expect(rules.length, 3);
    expect(rules.every((rule) => rule.isBuiltIn), isTrue);
    expect(rules.every((rule) => !rule.enabled), isTrue);
  });

  test('persists sanitized custom rules and restores missing built-ins',
      () async {
    const custom = ScheduledSummaryRule(
      id: 'custom_1',
      name: ' 季度回顾 ',
      enabled: true,
      hour: 99,
      minute: -5,
      unit: SummaryScheduleUnit.week,
      interval: 0,
      weekday: 9,
      dayOfMonth: 40,
    );

    final ok = await UserStorage.saveScheduledSummaryRules([custom]);
    final loaded = await UserStorage.getScheduledSummaryRules();

    expect(ok, isTrue);
    final saved = loaded.firstWhere((rule) => rule.id == 'custom_1');
    expect(saved.name, '季度回顾');
    expect(saved.hour, 23);
    expect(saved.minute, 0);
    expect(saved.interval, 1);
    expect(saved.weekday, 7);
    expect(saved.dayOfMonth, 31);
    expect(loaded.where((rule) => rule.isBuiltIn).length, 3);
  });

  test('malformed stored rules fall back to defaults', () async {
    SharedPreferences.setMockInitialValues({
      'scheduled_summary_rules_v1': 'not-json',
    });

    final rules = await UserStorage.getScheduledSummaryRules();

    expect(rules.map((rule) => rule.id), [
      ScheduledSummaryRule.dailyId,
      ScheduledSummaryRule.weeklyId,
      ScheduledSummaryRule.monthlyId,
    ]);
  });

  test('saving last occurrence clears the retry attempt marker', () async {
    final attempt = DateTime(2026, 12, 15, 22, 5);
    final occurrence = DateTime(2026, 12, 15, 22, 0);

    await UserStorage.setSummaryLastAttempt('daily', attempt);
    expect(await UserStorage.getSummaryLastAttempt('daily'), attempt);

    await UserStorage.setSummaryLastOccurrence('daily', occurrence);
    expect(await UserStorage.getSummaryLastOccurrence('daily'), occurrence);
    expect(await UserStorage.getSummaryLastAttempt('daily'), isNull);
  });

  test('summary tag seed flag persists', () async {
    expect(await UserStorage.isScheduledSummaryTagsSeeded(), isFalse);

    await UserStorage.markScheduledSummaryTagsSeeded();

    expect(await UserStorage.isScheduledSummaryTagsSeeded(), isTrue);
  });
}
