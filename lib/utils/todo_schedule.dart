import 'package:color/domain/models/todo_models.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/logical_day.dart';

/// Whether a daily todo applies on [day]: long-term items every day from
/// their start date, single-occurrence items only on the start date.
bool todoDailyAppliesOn(TodoItem item, DateTime day) {
  if (item.kind != TodoKind.daily) return false;
  final key = dateKey(day);
  if (key.compareTo(item.startDateKey) < 0) return false;
  return item.longTerm || key == item.startDateKey;
}

/// Whether a weekly todo is due on [day].
bool todoWeeklyDueOn(TodoItem item, DateTime day) {
  if (item.kind != TodoKind.weekly) return false;
  final key = dateKey(day);
  if (key.compareTo(item.startDateKey) < 0) return false;
  if (day.weekday != item.startWeekday) return false;
  return item.longTerm || key == item.startDateKey;
}

/// Period key for the current daily / weekly cycle of a todo.
String todoPeriodKey(TodoKind kind, DateTime instant) {
  switch (kind) {
    case TodoKind.daily:
      return LogicalDay.dateKeyOf(instant);
    case TodoKind.weekly:
      return 'W:${LogicalDay.weekKeyOf(instant)}';
  }
}

/// Human-readable period key for a specific logical day (used by the UI and
/// calendar history).
String todoPeriodKeyForDate(TodoKind kind, DateTime logicalDate) {
  switch (kind) {
    case TodoKind.daily:
      return dateKey(logicalDate);
    case TodoKind.weekly:
      final weekStart = LogicalDay.weekStartDate(logicalDate);
      return 'W:${dateKey(weekStart)}';
  }
}

/// The Monday that starts the week containing [logicalDate].
DateTime todoWeekStart(DateTime logicalDate) =>
    LogicalDay.weekStartDate(logicalDate);

/// Physical local time of a wall-clock time ([hour]:[minute]) inside the
/// logical day [logicalDateKey].
///
/// Logical days start at [LogicalDay.startMinutes] (default 01:00), so 00:30
/// on logical day Dec 19 actually happens on calendar Dec 20 at 00:30.
DateTime todoOccurrencePhysical(String logicalDateKey, int hour, int minute) {
  final date = LogicalDay.parseKey(logicalDateKey);
  final dayStart = LogicalDay.physicalStart(date);
  final raw = hour * 60 + minute - LogicalDay.startMinutes;
  final delta = ((raw % LogicalDay.minutesPerDay) + LogicalDay.minutesPerDay) %
      LogicalDay.minutesPerDay;
  return dayStart.add(Duration(minutes: delta));
}

/// Computes upcoming local notification times for a recurring reminder rule.
///
/// [kind] is `null` for a long-term goal (never suppressed by completions).
/// For todo items, [isPeriodCompleted] receives the period key of each
/// candidate occurrence and skips reminders for already-completed periods.
/// [startDateKey] is the logical day a long-term todo starts on; reminders
/// never fire before it.
/// [snoozedUntil] adds a one-off follow-up reminder before regular occurrences
/// and suppresses regular occurrences before it.
///
/// The returned list is chronological, has no duplicates and is capped at
/// [maxOccurrences].
List<DateTime> upcomingReminderTimes({
  required TodoReminder reminder,
  required TodoKind? kind,
  required DateTime now,
  bool Function(String periodKey)? isPeriodCompleted,
  DateTime? snoozedUntil,
  String? startDateKey,
  int maxOccurrences = 24,
}) {
  final clean = reminder.sanitized();
  if (clean.mode == TodoReminderMode.none || maxOccurrences <= 0) {
    return const <DateTime>[];
  }

  final snooze = snoozedUntil != null && snoozedUntil.isAfter(now)
      ? snoozedUntil
      : null;

  if (clean.mode == TodoReminderMode.atDue) {
    if (snooze != null) return <DateTime>[snooze];
    return const <DateTime>[];
  }

  final after = snooze ?? now;
  final completed = isPeriodCompleted ?? (_) => false;
  final startDate =
      startDateKey == null ? null : LogicalDay.parseKey(startDateKey);
  bool isSuppressed(DateTime logicalDay) {
    if (kind == null) return false;
    return completed(todoPeriodKeyForDate(kind, logicalDay));
  }

  final regular = <DateTime>[];
  switch (clean.mode) {
    case TodoReminderMode.daily:
      var day = LogicalDay.dateOf(after);
      if (startDate != null && day.isBefore(startDate)) day = startDate;
      final maxDays = maxOccurrences * 2 + 14;
      for (var i = 0; i <= maxDays && regular.length < maxOccurrences; i++) {
        final candidate =
            todoOccurrencePhysical(dateKey(day), clean.hour, clean.minute);
        if (candidate.isAfter(after) && !isSuppressed(day)) {
          regular.add(candidate);
        }
        day = LogicalDay.addDays(day, 1);
      }
      break;
    case TodoReminderMode.weekly:
      var day = LogicalDay.dateOf(after);
      if (startDate != null && day.isBefore(startDate)) day = startDate;
      final maxDays = maxOccurrences * 14 + 21;
      for (var i = 0; i <= maxDays && regular.length < maxOccurrences; i++) {
        if (clean.weekdays.contains(day.weekday)) {
          final candidate =
              todoOccurrencePhysical(dateKey(day), clean.hour, clean.minute);
          if (candidate.isAfter(after) && !isSuppressed(day)) {
            regular.add(candidate);
          }
        }
        day = LogicalDay.addDays(day, 1);
      }
      break;
    case TodoReminderMode.interval:
      final interval = clean.intervalMinutes.clamp(1, 1440);
      var day = LogicalDay.dateOf(after);
      if (startDate != null && day.isBefore(startDate)) day = startDate;
      final maxDays = 62;
      for (var d = 0; d <= maxDays && regular.length < maxOccurrences; d++) {
        final windowStart = clean.activeWindowStart.clamp(0, 1439);
        final windowEnd = clean.activeWindowEnd.clamp(windowStart, 1439);
        final startPhysical = DateTime(
          day.year,
          day.month,
          day.day,
          windowStart ~/ 60,
          windowStart % 60,
        );
        final endPhysical = DateTime(
          day.year,
          day.month,
          day.day,
          windowEnd ~/ 60,
          windowEnd % 60,
        );
        for (var index = 0; regular.length < maxOccurrences; index++) {
          final offset = index * interval;
          final candidate = startPhysical.add(Duration(minutes: offset));
          if (candidate.isAfter(endPhysical)) break;
          if (!candidate.isAfter(after)) continue;
          if (kind != null &&
              completed(todoPeriodKey(kind, candidate))) {
            continue;
          }
          regular.add(candidate);
        }
        day = LogicalDay.addDays(day, 1);
      }
      break;
    case TodoReminderMode.none:
    case TodoReminderMode.atDue:
      break;
  }

  if (snooze != null) {
    return <DateTime>[snooze, ...regular].take(maxOccurrences).toList();
  }
  return regular;
}

/// Reminder time for a single-occurrence (non-long-term) todo at [due], or an
/// active snooze when the user tapped "snooze".
List<DateTime> upcomingAtDueTimes({
  required TodoReminder reminder,
  required DateTime? due,
  required DateTime now,
  bool completed = false,
  DateTime? snoozedUntil,
  int maxOccurrences = 4,
}) {
  if (completed || reminder.mode == TodoReminderMode.none || due == null) {
    return const <DateTime>[];
  }
  if (snoozedUntil != null && snoozedUntil.isAfter(now)) {
    return <DateTime>[snoozedUntil];
  }
  if (!due.isAfter(now)) return const <DateTime>[];
  return <DateTime>[due].take(maxOccurrences).toList();
}

/// Default reminder used when the user enables reminders on a new item/goal.
///
/// Daily todos default to 09:00 every day, weekly todos to 09:00 on the
/// weekday of [anchorDate] (their start date, defaulting to today), and goals
/// to Sunday 20:00.
TodoReminder defaultRecurringReminder(
  TodoKind? kind,
  DateTime now, {
  DateTime? anchorDate,
}) {
  final logical = anchorDate ?? LogicalDay.dateOf(now);
  if (kind == TodoKind.daily) {
    return const TodoReminder(
      mode: TodoReminderMode.daily,
      hour: 9,
      minute: 0,
    );
  }
  if (kind == TodoKind.weekly) {
    return TodoReminder(
      mode: TodoReminderMode.weekly,
      hour: 9,
      minute: 0,
      weekdays: <int>[logical.weekday],
    );
  }
  return const TodoReminder(
    mode: TodoReminderMode.weekly,
    hour: 20,
    minute: 0,
    weekdays: <int>[DateTime.sunday],
  );
}

/// First future occurrence for each selected weekday of a weekly reminder.
///
/// Used to schedule one repeating weekly notification per weekday instead of
/// dozens of explicit one-shot alarms. Completed periods are skipped, so a
/// weekly todo finished this week starts its repeating alarms next week.
List<DateTime> firstWeeklyStartsPerWeekday({
  required TodoReminder reminder,
  required TodoKind? kind,
  required DateTime now,
  bool Function(String periodKey)? isPeriodCompleted,
  DateTime? snoozedUntil,
  String? startDateKey,
}) {
  final clean = reminder.sanitized();
  if (clean.mode != TodoReminderMode.weekly) return const <DateTime>[];
  final after = snoozedUntil != null && snoozedUntil.isAfter(now)
      ? snoozedUntil
      : now;
  final completed = isPeriodCompleted ?? (_) => false;
  final startDate =
      startDateKey == null ? null : LogicalDay.parseKey(startDateKey);
  bool suppressed(DateTime logicalDay) {
    if (kind == null) return false;
    return completed(todoPeriodKeyForDate(kind, logicalDay));
  }

  final starts = <DateTime>[];
  for (final weekday in clean.weekdays) {
    var day = LogicalDay.dateOf(after);
    if (startDate != null && day.isBefore(startDate)) day = startDate;
    for (var i = 0; i < 21; i++) {
      if (day.weekday == weekday) {
        final candidate =
            todoOccurrencePhysical(dateKey(day), clean.hour, clean.minute);
        if (candidate.isAfter(after) && !suppressed(day)) {
          starts.add(candidate);
          break;
        }
      }
      day = LogicalDay.addDays(day, 1);
    }
  }
  starts.sort();
  return starts;
}
