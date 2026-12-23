import 'package:flutter_test/flutter_test.dart';
import 'package:color/domain/models/scheduled_summary_config.dart';

void main() {
  group('ScheduledSummaryRule', () {
    test('defaults contain disabled daily, weekly and monthly rules', () {
      final rules = ScheduledSummaryRule.defaults();

      expect(rules.map((rule) => rule.id), [
        ScheduledSummaryRule.dailyId,
        ScheduledSummaryRule.weeklyId,
        ScheduledSummaryRule.monthlyId,
      ]);
      expect(rules.every((rule) => !rule.enabled), isTrue);
      expect(
          rules.every((rule) => rule.hour == 22 && rule.minute == 0), isTrue);
      expect(rules.first.tagName, '每日总结');
      expect(rules.last.dayOfMonth, 0);
    });

    test('daily previous and next occurrences respect the scheduled time', () {
      const rule = ScheduledSummaryRule(
        id: ScheduledSummaryRule.dailyId,
        name: '每日总结',
        enabled: true,
        hour: 22,
        minute: 0,
        unit: SummaryScheduleUnit.day,
      );

      expect(
        rule.previousOccurrence(DateTime(2026, 12, 15, 21, 59)),
        DateTime(2026, 12, 14, 22, 0),
      );
      expect(
        rule.previousOccurrence(DateTime(2026, 12, 15, 22, 0)),
        DateTime(2026, 12, 15, 22, 0),
      );
      expect(
        rule.nextOccurrence(DateTime(2026, 12, 15, 22, 0)),
        DateTime(2026, 12, 16, 22, 0),
      );
      expect(
        rule.nextOccurrence(DateTime(2026, 12, 15, 21, 59)),
        DateTime(2026, 12, 15, 22, 0),
      );
    });

    test('weekly schedule lands on the configured weekday', () {
      const rule = ScheduledSummaryRule(
        id: 'custom_weekly',
        name: '周一复盘',
        enabled: true,
        hour: 9,
        minute: 30,
        unit: SummaryScheduleUnit.week,
        weekday: DateTime.monday,
      );
      final now = DateTime(2026, 12, 16, 12, 0);
      final previous = rule.previousOccurrence(now)!;
      final next = rule.nextOccurrence(now)!;

      expect(previous.weekday, DateTime.monday);
      expect(previous.isBefore(now), isTrue);
      expect(previous.hour, 9);
      expect(previous.minute, 30);
      expect(next.weekday, DateTime.monday);
      expect(next.isAfter(now), isTrue);
      expect(next.difference(previous).inDays, 7);
    });

    test('monthly last-day rule handles variable month lengths', () {
      const rule = ScheduledSummaryRule(
        id: ScheduledSummaryRule.monthlyId,
        name: '每月总结',
        enabled: true,
        hour: 8,
        minute: 30,
        unit: SummaryScheduleUnit.month,
        dayOfMonth: 0,
      );

      expect(rule.matchesDate(DateTime(2026, 2, 28)), isTrue);
      expect(rule.matchesDate(DateTime(2026, 2, 27)), isFalse);
      expect(
        rule.previousOccurrence(DateTime(2026, 3, 1, 9, 0)),
        DateTime(2026, 2, 28, 8, 30),
      );
      expect(
        rule.previousOccurrence(DateTime(2028, 3, 1, 9, 0)),
        DateTime(2028, 2, 29, 8, 30),
      );
    });

    test('custom interval ranges cover the requested period', () {
      const daily = ScheduledSummaryRule(
        id: 'custom_daily',
        name: '每三天',
        enabled: true,
        hour: 22,
        minute: 0,
        unit: SummaryScheduleUnit.day,
        interval: 3,
      );
      final dailyRange = daily.recordRange(DateTime(2026, 12, 15, 22, 0));
      expect(dailyRange.start, DateTime(2026, 12, 13, 1));
      expect(dailyRange.end, DateTime(2026, 12, 16, 0, 59, 59, 999));

      const weekly = ScheduledSummaryRule(
        id: 'custom_weekly',
        name: '双周',
        enabled: true,
        hour: 22,
        minute: 0,
        unit: SummaryScheduleUnit.week,
        interval: 2,
        weekday: DateTime.sunday,
      );
      final weeklyRange = weekly.recordRange(DateTime(2026, 12, 20, 22, 0));
      expect(weeklyRange.start, DateTime(2026, 12, 7, 1));
      expect(weeklyRange.end, DateTime(2026, 12, 21, 0, 59, 59, 999));

      const monthly = ScheduledSummaryRule(
        id: ScheduledSummaryRule.monthlyId,
        name: '每月总结',
        enabled: true,
        hour: 22,
        minute: 0,
        unit: SummaryScheduleUnit.month,
      );
      final monthlyRange = monthly.recordRange(DateTime(2026, 3, 31, 22, 0));
      expect(monthlyRange.start, DateTime(2026, 3, 1, 1));
      expect(monthlyRange.end, DateTime(2026, 4, 1, 0, 59, 59, 999));
      expect(monthly.rangeLabel(DateTime(2026, 3, 31, 22, 0)), '2026-03');
    });

    test('json round trip preserves fields and sanitizes ranges', () {
      const rule = ScheduledSummaryRule(
        id: 'custom_quarter',
        name: '  季度回顾  ',
        enabled: true,
        hour: 99,
        minute: -1,
        unit: SummaryScheduleUnit.month,
        interval: 0,
        weekday: 9,
        dayOfMonth: 40,
      );

      final restored = ScheduledSummaryRule.fromJson(rule.toJson())!;
      expect(restored.id, 'custom_quarter');
      expect(restored.name, '季度回顾');
      expect(restored.hour, 23);
      expect(restored.minute, 0);
      expect(restored.interval, 1);
      expect(restored.weekday, 7);
      expect(restored.dayOfMonth, 31);
      expect(restored.unit, SummaryScheduleUnit.month);
    });

    test('tag normalization removes leading hashes and whitespace', () {
      expect(
        ScheduledSummaryRule.normalizeRuleTag('  #我的  周报 '),
        '我的-周报',
      );
      expect(
        ScheduledSummaryRule(
          id: 'custom_empty',
          name: '   ',
          enabled: false,
          hour: 22,
          minute: 0,
          unit: SummaryScheduleUnit.day,
        ).tagName,
        '每日总结',
      );
    });
  });
}
