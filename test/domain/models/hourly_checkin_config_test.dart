import 'package:flutter_test/flutter_test.dart';
import 'package:color/domain/models/hourly_checkin_config.dart';

void main() {
  group('activeHours', () {
    test('returns every full hour inside the window, inclusive', () {
      const config = HourlyCheckInConfig(
        enabled: true,
        startHour: 9,
        endHour: 12,
        reviewHour: 23,
        reviewMinute: 0,
        reviewEnabled: true,
      );

      expect(config.activeHours, [9, 10, 11, 12]);
    });

    test('returns a single hour when the window is one hour wide', () {
      const config = HourlyCheckInConfig(
        enabled: true,
        startHour: 14,
        endHour: 14,
        reviewHour: 23,
        reviewMinute: 0,
        reviewEnabled: false,
      );

      expect(config.activeHours, [14]);
    });

    test('returns empty for an inverted window', () {
      const config = HourlyCheckInConfig(
        enabled: true,
        startHour: 22,
        endHour: 9,
        reviewHour: 23,
        reviewMinute: 0,
        reviewEnabled: false,
      );

      expect(config.activeHours, isEmpty);
    });

    test('returns empty when the window falls outside 0-23', () {
      const config = HourlyCheckInConfig(
        enabled: true,
        startHour: -1,
        endHour: 25,
        reviewHour: 23,
        reviewMinute: 0,
        reviewEnabled: false,
      );

      expect(config.activeHours, isEmpty);
    });
  });

  group('coversHour', () {
    const config = HourlyCheckInConfig(
      enabled: true,
      startHour: 9,
      endHour: 17,
      reviewHour: 23,
      reviewMinute: 0,
      reviewEnabled: false,
    );

    test('includes the boundary hours', () {
      expect(config.coversHour(9), isTrue);
      expect(config.coversHour(17), isTrue);
    });

    test('excludes hours outside the window', () {
      expect(config.coversHour(8), isFalse);
      expect(config.coversHour(18), isFalse);
    });
  });

  group('sanitized', () {
    test('clamps out-of-range hours and minutes', () {
      const config = HourlyCheckInConfig(
        enabled: true,
        startHour: -5,
        endHour: 40,
        reviewHour: 99,
        reviewMinute: 99,
        reviewEnabled: true,
      );

      final sanitized = config.sanitized();

      expect(sanitized.startHour, 0);
      expect(sanitized.endHour, 23);
      expect(sanitized.reviewHour, 23);
      expect(sanitized.reviewMinute, 59);
    });

    test('swaps an inverted window so the result is schedulable', () {
      const config = HourlyCheckInConfig(
        enabled: true,
        startHour: 22,
        endHour: 9,
        reviewHour: 23,
        reviewMinute: 0,
        reviewEnabled: true,
      );

      final sanitized = config.sanitized();

      expect(sanitized.startHour, 9);
      expect(sanitized.endHour, 22);
      expect(sanitized.activeHours, isNotEmpty);
    });

    test('preserves flags and an already valid window', () {
      const config = HourlyCheckInConfig(
        enabled: true,
        startHour: 9,
        endHour: 23,
        reviewHour: 23,
        reviewMinute: 30,
        reviewEnabled: true,
      );

      final sanitized = config.sanitized();

      expect(sanitized, config);
      expect(sanitized.enabled, isTrue);
      expect(sanitized.reviewEnabled, isTrue);
    });

    test('is idempotent', () {
      const config = HourlyCheckInConfig(
        enabled: true,
        startHour: 30,
        endHour: -2,
        reviewHour: 99,
        reviewMinute: -3,
        reviewEnabled: false,
      );

      expect(config.sanitized().sanitized(), config.sanitized());
    });
  });

  group('copyWith', () {
    test('replaces only the given fields', () {
      const config = HourlyCheckInConfig(
        enabled: false,
        startHour: 9,
        endHour: 23,
        reviewHour: 23,
        reviewMinute: 0,
        reviewEnabled: false,
      );

      final updated = config.copyWith(enabled: true, reviewEnabled: true);

      expect(updated.enabled, isTrue);
      expect(updated.reviewEnabled, isTrue);
      expect(updated.startHour, 9);
      expect(updated.endHour, 23);
      expect(updated.reviewHour, 23);
      expect(updated.reviewMinute, 0);
    });
  });

  group('equality', () {
    test('equal configs share a hashCode', () {
      const a = HourlyCheckInConfig(
        enabled: true,
        startHour: 9,
        endHour: 23,
        reviewHour: 23,
        reviewMinute: 0,
        reviewEnabled: true,
      );
      const b = HourlyCheckInConfig(
        enabled: true,
        startHour: 9,
        endHour: 23,
        reviewHour: 23,
        reviewMinute: 0,
        reviewEnabled: true,
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('different configs are not equal', () {
      const a = HourlyCheckInConfig(
        enabled: true,
        startHour: 9,
        endHour: 23,
        reviewHour: 23,
        reviewMinute: 0,
        reviewEnabled: true,
      );
      final b = a.copyWith(endHour: 20);

      expect(a, isNot(b));
    });
  });

  group('cross-midnight window', () {
    test('marks next-day slots and keeps window order', () {
      const config = HourlyCheckInConfig(
        enabled: true,
        startHour: 20,
        endHour: 6,
        endNextDay: true,
        reviewHour: 22,
        reviewMinute: 30,
        reviewEnabled: true,
        intervalHours: 2,
      );

      expect(config.activeHours, [20, 22, 0, 2, 4, 6]);
      expect(config.activeHourEntries.last, (hour: 6, nextDay: true));
      expect(config.activeHourEntries[1], (hour: 22, nextDay: false));
      expect(config.coversHour(0), isTrue);
      expect(config.coversHour(6), isTrue);
      expect(config.coversHour(7), isFalse);
      expect(config.coversHour(19), isFalse);
    });

    test('sanitized keeps a valid next-day window and rejects >06:00', () {
      const valid = HourlyCheckInConfig(
        enabled: true,
        startHour: 20,
        endHour: 6,
        endNextDay: true,
        reviewHour: 22,
        reviewMinute: 30,
        reviewEnabled: false,
        intervalHours: 1,
      );
      expect(valid.sanitized().endNextDay, isTrue);
      expect(valid.sanitized().activeHours, hasLength(11));

      const tooLate = HourlyCheckInConfig(
        enabled: true,
        startHour: 20,
        endHour: 7,
        endNextDay: true,
        reviewHour: 22,
        reviewMinute: 30,
        reviewEnabled: false,
      );
      final fixed = tooLate.sanitized();
      expect(fixed.endNextDay, isFalse);
      expect(fixed.startHour, 7);
      expect(fixed.endHour, 20);

      const earlyStart = HourlyCheckInConfig(
        enabled: true,
        startHour: 5,
        endHour: 6,
        endNextDay: true,
        reviewHour: 22,
        reviewMinute: 30,
        reviewEnabled: false,
      );
      final earlyFixed = earlyStart.sanitized();
      expect(earlyFixed.endNextDay, isFalse);
      expect(earlyFixed.startHour, 5);
      expect(earlyFixed.endHour, 6);
    });
  });

  test('disabled default schedules nothing', () {
    expect(HourlyCheckInConfig.disabled.enabled, isFalse);
    expect(HourlyCheckInConfig.disabled.reviewEnabled, isFalse);
  });
}
