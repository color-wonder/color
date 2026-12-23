import 'package:flutter_test/flutter_test.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/todo_schedule.dart';

void main() {
  setUp(LogicalDay.resetToDefault);
  tearDown(LogicalDay.resetToDefault);

  test('period keys follow the logical day and Monday week', () {
    final early = DateTime(2026, 12, 19, 0, 30);
    expect(todoPeriodKey(TodoKind.daily, early), '2026-12-18');
    expect(todoPeriodKey(TodoKind.weekly, early), 'W:2026-12-14');
    expect(todoPeriodKeyForDate(TodoKind.daily, DateTime(2026, 12, 19)),
        '2026-12-19');
    expect(todoPeriodKeyForDate(TodoKind.weekly, DateTime(2026, 12, 20)),
        'W:2026-12-14');
  });

  test('daily reminders skip completed logical days', () {
    const reminder = TodoReminder(
      mode: TodoReminderMode.daily,
      hour: 8,
      minute: 30,
    );
    final now = DateTime(2026, 12, 19, 7);
    final times = upcomingReminderTimes(
      reminder: reminder,
      kind: TodoKind.daily,
      now: now,
      isPeriodCompleted: (key) => key == '2026-12-19',
      maxOccurrences: 3,
    );
    expect(times, [
      DateTime(2026, 12, 20, 8, 30),
      DateTime(2026, 12, 21, 8, 30),
      DateTime(2026, 12, 22, 8, 30),
    ]);
  });

  test('weekly reminders respect selected weekdays and weekly completion', () {
    const reminder = TodoReminder(
      mode: TodoReminderMode.weekly,
      hour: 9,
      minute: 0,
      weekdays: [DateTime.monday, DateTime.wednesday, DateTime.friday],
    );
    // Tuesday Dec 22, 2026; this week's Monday already passed.
    final now = DateTime(2026, 12, 22, 10);
    final times = upcomingReminderTimes(
      reminder: reminder,
      kind: TodoKind.weekly,
      now: now,
      isPeriodCompleted: (key) => key == 'W:2026-12-21',
      maxOccurrences: 4,
    );
    // Current week is completed, so the first reminder is next Monday.
    expect(times, [
      DateTime(2026, 12, 28, 9),
      DateTime(2026, 12, 30, 9),
      DateTime(2027, 1, 1, 9),
      DateTime(2027, 1, 4, 9),
    ]);
  });


  test('weekly repeating starts pick the first valid day per weekday', () {
    const reminder = TodoReminder(
      mode: TodoReminderMode.weekly,
      hour: 9,
      minute: 0,
      weekdays: [DateTime.monday, DateTime.wednesday],
    );
    // Monday Dec 21 08:00, current week not completed: both this week's slots.
    final fresh = firstWeeklyStartsPerWeekday(
      reminder: reminder,
      kind: TodoKind.weekly,
      now: DateTime(2026, 12, 21, 8),
    );
    expect(fresh, [DateTime(2026, 12, 21, 9), DateTime(2026, 12, 23, 9)]);

    // If this week is already done, both weekdays move to next week.
    final done = firstWeeklyStartsPerWeekday(
      reminder: reminder,
      kind: TodoKind.weekly,
      now: DateTime(2026, 12, 22, 10),
      isPeriodCompleted: (key) => key == 'W:2026-12-21',
    );
    expect(done, [DateTime(2026, 12, 28, 9), DateTime(2026, 12, 30, 9)]);

    // Already past Wednesday's slot this week: next Wednesday.
    final afterWednesday = firstWeeklyStartsPerWeekday(
      reminder: reminder,
      kind: TodoKind.weekly,
      now: DateTime(2026, 12, 23, 10),
    );
    expect(
      afterWednesday,
      [DateTime(2026, 12, 28, 9), DateTime(2026, 12, 30, 9)],
    );
  });

  test('interval reminders stay inside the active window and stop when done',
      () {
    const reminder = TodoReminder(
      mode: TodoReminderMode.interval,
      intervalMinutes: 60,
      activeWindowStart: 8 * 60,
      activeWindowEnd: 10 * 60,
    );
    final times = upcomingReminderTimes(
      reminder: reminder,
      kind: TodoKind.daily,
      now: DateTime(2026, 12, 19, 8, 30),
      maxOccurrences: 4,
    );
    expect(times, [
      DateTime(2026, 12, 19, 9),
      DateTime(2026, 12, 19, 10),
      DateTime(2026, 12, 20, 8),
      DateTime(2026, 12, 20, 9),
    ]);
  });

  test('snooze prepends one-off time and suppresses earlier regular slots', () {
    const reminder = TodoReminder(
      mode: TodoReminderMode.interval,
      intervalMinutes: 60,
      activeWindowStart: 8 * 60,
      activeWindowEnd: 12 * 60,
    );
    final now = DateTime(2026, 12, 19, 9, 5);
    final snooze = DateTime(2026, 12, 19, 9, 15);
    final times = upcomingReminderTimes(
      reminder: reminder,
      kind: TodoKind.daily,
      now: now,
      snoozedUntil: snooze,
      maxOccurrences: 3,
    );
    expect(times, [snooze, DateTime(2026, 12, 19, 10), DateTime(2026, 12, 19, 11)]);
  });

  test('goals repeat regardless of completion callback', () {
    const reminder = TodoReminder(
      mode: TodoReminderMode.daily,
      hour: 20,
      minute: 0,
    );
    final times = upcomingReminderTimes(
      reminder: reminder,
      kind: null,
      now: DateTime(2026, 12, 19, 21),
      isPeriodCompleted: (_) => true,
      maxOccurrences: 2,
    );
    expect(times, [DateTime(2026, 12, 20, 20), DateTime(2026, 12, 21, 20)]);
  });

  test('single-occurrence reminder uses due time or active snooze', () {
    final due = DateTime(2026, 12, 20, 9);
    const reminder = TodoReminder(mode: TodoReminderMode.atDue);
    expect(
      upcomingAtDueTimes(
        reminder: reminder,
        due: due,
        now: DateTime(2026, 12, 19, 12),
      ),
      [due],
    );
    expect(
      upcomingAtDueTimes(
        reminder: reminder,
        due: due,
        now: DateTime(2026, 12, 19, 12),
        completed: true,
      ),
      isEmpty,
    );
    final snooze = DateTime(2026, 12, 19, 12, 10);
    expect(
      upcomingAtDueTimes(
        reminder: reminder,
        due: due,
        now: DateTime(2026, 12, 19, 12),
        snoozedUntil: snooze,
      ),
      [snooze],
    );
  });

  test('long-term reminders never fire before the start date', () {
    const dueReminder = TodoReminder(
      mode: TodoReminderMode.daily,
      hour: 9,
      minute: 0,
    );
    final daily = upcomingReminderTimes(
      reminder: dueReminder,
      kind: TodoKind.daily,
      now: DateTime(2026, 12, 19, 8),
      startDateKey: '2026-12-22',
      maxOccurrences: 2,
    );
    expect(daily, [
      DateTime(2026, 12, 22, 9),
      DateTime(2026, 12, 23, 9),
    ]);

    const weeklyReminder = TodoReminder(
      mode: TodoReminderMode.weekly,
      hour: 9,
      minute: 0,
      weekdays: [DateTime.tuesday],
    );
    final weekly = upcomingReminderTimes(
      reminder: weeklyReminder,
      kind: TodoKind.weekly,
      now: DateTime(2026, 12, 19, 8),
      startDateKey: '2026-12-22',
      maxOccurrences: 2,
    );
    expect(weekly, [
      DateTime(2026, 12, 22, 9),
      DateTime(2026, 12, 29, 9),
    ]);
  });

  test('weekly default reminder follows the anchor weekday', () {
    final tuesday = DateTime(2026, 12, 22);
    final reminder = defaultRecurringReminder(
      TodoKind.weekly,
      DateTime(2026, 12, 19, 10),
      anchorDate: tuesday,
    );
    expect(reminder.mode, TodoReminderMode.weekly);
    expect(reminder.weekdays, [DateTime.tuesday]);
  });

  test('wall-clock occurrences respect the logical-day boundary', () {
    expect(
      todoOccurrencePhysical('2026-12-19', 9, 0),
      DateTime(2026, 12, 19, 9),
    );
    // 00:30 on logical day Dec 19 happens after midnight on calendar Dec 20.
    expect(
      todoOccurrencePhysical('2026-12-19', 0, 30),
      DateTime(2026, 12, 20, 0, 30),
    );
  });
}
