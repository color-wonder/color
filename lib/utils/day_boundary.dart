import 'package:flutter/foundation.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/user_storage.dart';

/// App-level owner of the persisted "day starts at" setting.
///
/// Keeps [LogicalDay] in sync with SharedPreferences and notifies listeners
/// (main shell, todo screen, etc.) so "today" can be refreshed immediately.
abstract final class DayBoundary {
  /// Fires with the new start-of-day offset after [load] or [setStartMinutes].
  static final ValueNotifier<int> notifier =
      ValueNotifier<int>(LogicalDay.startMinutes);

  /// Loads the saved offset (defaults to 01:00) during startup.
  static Future<void> load() async {
    final minutes = await UserStorage.getDayStartMinutes();
    LogicalDay.configure(minutes);
    notifier.value = LogicalDay.startMinutes;
  }

  /// Persists and applies [minutes]; listeners are notified synchronously.
  static Future<void> setStartMinutes(int minutes) async {
    final clamped = minutes.clamp(0, LogicalDay.minutesPerDay - 1);
    await UserStorage.setDayStartMinutes(clamped);
    LogicalDay.configure(clamped);
    notifier.value = LogicalDay.startMinutes;
  }

  static int get startMinutes => LogicalDay.startMinutes;

  /// Current logical date (`DateTime(y, m, d)`).
  static DateTime get today => LogicalDay.dateOf(DateTime.now());

  /// Current logical date key (`yyyy-MM-dd`).
  static String get todayKey => LogicalDay.dateKeyOf(DateTime.now());
}
