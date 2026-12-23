import 'package:flutter_test/flutter_test.dart';
import 'package:color/utils/formatters.dart';

void main() {
  group('formatBytes', () {
    test('spaced default style stops at GB', () {
      expect(formatBytes(0), '0 B');
      expect(formatBytes(1536), '1.5 KB');
      expect(formatBytes(5 * 1024 * 1024), '5.0 MB');
      expect(formatBytes(2 * 1024 * 1024 * 1024), '2.0 GB');
      expect(formatBytes(-5), '0 B');
    });

    test('compact style caps at MB', () {
      expect(formatBytes(512, compact: true), '512B');
      expect(formatBytes(1536, compact: true), '1.5KB');
      expect(formatBytes(3 * 1024 * 1024, compact: true), '3.0MB');
    });
  });

  group('formatDuration', () {
    test('mm:ss under one hour', () {
      expect(formatDuration(const Duration(minutes: 2, seconds: 5)), '02:05');
      expect(formatDuration(const Duration(seconds: 59)), '00:59');
    });

    test('HH:mm:ss from one hour', () {
      expect(
        formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '01:02:03',
      );
    });

    test('clamps negative durations to zero', () {
      expect(formatDuration(const Duration(seconds: -3)), '00:00');
    });
  });

  group('date time formatters', () {
    test('formatDateTimeMinute pads month/day/hour/minute', () {
      expect(
        formatDateTimeMinute(DateTime(2026, 3, 5, 9, 7)),
        '2026-03-05 09:07',
      );
    });

    test('formatDateTimeIso returns local ISO timestamp', () {
      final dt = DateTime(2026, 3, 5, 9, 7);
      expect(formatDateTimeIso(dt), dt.toIso8601String());
    });
  });
}
