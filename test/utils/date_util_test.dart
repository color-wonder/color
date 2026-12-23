import 'package:flutter_test/flutter_test.dart';
import 'package:color/utils/date_util.dart';

void main() {
  group('parseLocalDateTime', () {
    test('keeps offset timestamps as the same local instant', () {
      final parsed = parseLocalDateTime('2026-05-15T15:00:00+08:00');

      expect(parsed, DateTime.parse('2026-05-15T15:00:00+08:00').toLocal());
      expect(parsed?.toUtc(), DateTime.utc(2026, 5, 15, 7));
    });

    test('keeps timezone-less timestamps in local time', () {
      final parsed = parseLocalDateTime('2026-05-15 15:00:00');

      expect(parsed, DateTime(2026, 5, 15, 15));
    });

    test('parses unix seconds and milliseconds as UTC instants', () {
      final instant = DateTime.utc(2026, 5, 15, 7);

      expect(
        parseLocalDateTime(instant.millisecondsSinceEpoch)?.toUtc(),
        instant,
      );
      expect(
        parseLocalDateTime(instant.millisecondsSinceEpoch ~/ 1000)?.toUtc(),
        instant,
      );
    });

    test('returns null for blank or invalid values', () {
      expect(parseLocalDateTime(' '), isNull);
      expect(parseLocalDateTime('not a date'), isNull);
      expect(parseLocalDateTime(null), isNull);
    });
  });

  group('dateKey and parseDateKey', () {
    test('formats and parses natural local calendar days', () {
      expect(dateKey(DateTime(2026, 12, 20, 0, 0)), '2026-12-20');
      expect(dateKey(DateTime(2026, 12, 20, 0, 30)), '2026-12-20');
      expect(dateKey(DateTime(2026, 12, 20, 23, 59, 59)), '2026-12-20');
      expect(parseDateKey('2026-12-20'), DateTime(2026, 12, 20));
      expect(
        () => parseDateKey('invalid-key'),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
