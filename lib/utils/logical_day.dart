import 'package:color/utils/date_util.dart';
import 'package:color/utils/durations.dart';

/// Logical-day helpers shared by timeline, summaries, hourly stats and todos.
///
/// A logical day starts at [startMinutes] after local midnight (default
/// 01:00). For example, with the default 01:00 boundary, 00:30 still belongs
/// to the previous logical day and the new day begins at 01:00.
///
/// This file is pure Dart so domain models and services can use it without
/// importing Flutter. The persisted setting is loaded by `DayBoundary` during
/// app startup (and in tests when a non-default boundary is needed).
abstract final class LogicalDay {
  static const int defaultStartMinutes = 60;
  static const int minutesPerDay = 1440;

  static int _startMinutes = defaultStartMinutes;

  /// Minutes after midnight at which a new logical day begins.
  static int get startMinutes => _startMinutes;

  /// Applies a new start-of-day offset. Values are clamped to 00:00–23:59.
  static void configure(int startMinutes) {
    _startMinutes = startMinutes.clamp(0, minutesPerDay - 1);
  }

  /// Restores the 01:00 default (used by tests between cases).
  static void resetToDefault() => _startMinutes = defaultStartMinutes;

  /// The logical calendar date (midnight wall clock) that [instant] belongs to.
  static DateTime dateOf(DateTime instant) {
    final shifted = instant.subtract(Duration(minutes: _startMinutes));
    return DateTime(shifted.year, shifted.month, shifted.day);
  }

  /// Alias for [dateOf] used in date-only comparisons.
  static DateTime logicalDate(DateTime instant) => dateOf(instant);

  /// `yyyy-MM-dd` key of the logical day that [instant] belongs to.
  static String dateKeyOf(DateTime instant) => dateKey(dateOf(instant));

  /// Physical local time at which the logical day [logicalDate] begins.
  static DateTime physicalStart(DateTime logicalDate) => DateTime(
        logicalDate.year,
        logicalDate.month,
        logicalDate.day,
        0,
        _startMinutes,
      );

  /// Last millisecond of the logical day [logicalDate].
  static DateTime physicalEnd(DateTime logicalDate) => DateTime(
        logicalDate.year,
        logicalDate.month,
        logicalDate.day + 1,
        0,
        _startMinutes,
      ).subtract(AppDurations.ms1);

  /// Pure date arithmetic that stays on midnight wall clock.
  static DateTime addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  /// Monday-based start date of the logical week containing [instant].
  static DateTime weekStartOf(DateTime instant) {
    final day = dateOf(instant);
    return DateTime(day.year, day.month, day.day - (day.weekday - 1));
  }

  /// Monday-based start date of the logical week containing [logicalDate].
  static DateTime weekStartDate(DateTime logicalDate) =>
      DateTime(logicalDate.year, logicalDate.month,
          logicalDate.day - (logicalDate.weekday - 1));

  /// `yyyy-MM-dd` key of the Monday that starts the logical week of [instant].
  static String weekKeyOf(DateTime instant) => dateKey(weekStartOf(instant));

  /// Parses a `yyyy-MM-dd` key back to a local midnight date.
  static DateTime parseKey(String key) => parseDateKey(key);

  /// Formats minutes-after-midnight as `HH:mm` (24-hour clock).
  static String formatMinutes(int minutes) {
    final clamped = minutes.clamp(0, minutesPerDay - 1);
    final hour = clamped ~/ 60;
    final minute = clamped % 60;
    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }
}
