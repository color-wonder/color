import 'package:flutter_test/flutter_test.dart';
import 'package:color/utils/logical_day.dart';

void main() {
  setUp(LogicalDay.resetToDefault);
  tearDown(LogicalDay.resetToDefault);

  test('defaults to a 01:00 start and maps 00:30 to the previous day', () {
    expect(LogicalDay.startMinutes, 60);
    expect(
      LogicalDay.dateOf(DateTime(2026, 12, 19, 0, 30)),
      DateTime(2026, 12, 18),
    );
    expect(
      LogicalDay.dateKeyOf(DateTime(2026, 12, 19, 0, 59, 59)),
      '2026-12-18',
    );
    expect(
      LogicalDay.dateKeyOf(DateTime(2026, 12, 19, 1, 0)),
      '2026-12-19',
    );
  });

  test('configure clamps and reset restores the default', () {
    LogicalDay.configure(0);
    expect(LogicalDay.startMinutes, 0);
    expect(
      LogicalDay.dateOf(DateTime(2026, 12, 19, 0, 0)),
      DateTime(2026, 12, 19),
    );
    LogicalDay.configure(-5);
    expect(LogicalDay.startMinutes, 0);
    LogicalDay.configure(5000);
    expect(LogicalDay.startMinutes, 1439);
    LogicalDay.resetToDefault();
    expect(LogicalDay.startMinutes, 60);
  });

  test('physical day boundaries follow the configured start', () {
    expect(
      LogicalDay.physicalStart(DateTime(2026, 12, 19)),
      DateTime(2026, 12, 19, 1),
    );
    expect(
      LogicalDay.physicalEnd(DateTime(2026, 12, 19)),
      DateTime(2026, 12, 20, 0, 59, 59, 999),
    );
    LogicalDay.configure(4 * 60 + 30);
    expect(
      LogicalDay.physicalStart(DateTime(2026, 12, 19)),
      DateTime(2026, 12, 19, 4, 30),
    );
    expect(
      LogicalDay.physicalEnd(DateTime(2026, 12, 19)),
      DateTime(2026, 12, 20, 4, 29, 59, 999),
    );
  });

  test('week keys start on Monday in logical time', () {
    // Sunday 2026-12-20 00:30 is still Saturday in the logical day.
    expect(
      LogicalDay.weekKeyOf(DateTime(2026, 12, 20, 0, 30)),
      '2026-12-14',
    );
    expect(
      LogicalDay.weekKeyOf(DateTime(2026, 12, 20, 1, 0)),
      '2026-12-14',
    );
    expect(
      LogicalDay.weekKeyOf(DateTime(2026, 12, 21, 0, 30)),
      '2026-12-14',
    );
    expect(
      LogicalDay.weekKeyOf(DateTime(2026, 12, 21, 1, 0)),
      '2026-12-21',
    );
    expect(
      LogicalDay.weekStartDate(DateTime(2026, 12, 21)),
      DateTime(2026, 12, 21),
    );
  });

  test('key parsing and minute formatting are stable', () {
    expect(LogicalDay.parseKey('2026-12-19'), DateTime(2026, 12, 19));
    expect(LogicalDay.formatMinutes(0), '00:00');
    expect(LogicalDay.formatMinutes(90), '01:30');
    expect(LogicalDay.formatMinutes(1439), '23:59');
    expect(LogicalDay.formatMinutes(2000), '23:59');
    expect(
      () => LogicalDay.parseKey('bad-key'),
      throwsA(isA<FormatException>()),
    );
  });
}
