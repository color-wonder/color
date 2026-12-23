/// User-facing configuration for the hourly check-in reminder.
///
/// Pure domain model: no Flutter, repository, or service dependencies.
///
/// The reminder asks "what did you just do?" on every full hour inside the
/// active window, and fires a separate daily review prompt at [reviewHour]:00.
/// Hours outside [startHour]..[endHour] stay silent so classes and sleep are
/// never interrupted. When [endNextDay] is on, the window crosses midnight and
/// ends at [endHour]:00 on the next calendar day (at most 06:00).
class HourlyCheckInConfig {
  const HourlyCheckInConfig({
    required this.enabled,
    required this.startHour,
    required this.endHour,
    required this.reviewHour,
    required this.reviewMinute,
    required this.reviewEnabled,
    this.intervalHours = 1,
    this.endNextDay = false,
  });

  /// Disabled default: the user must opt in explicitly.
  static const HourlyCheckInConfig disabled = HourlyCheckInConfig(
    enabled: false,
    startHour: 8,
    endHour: 22,
    reviewHour: 22,
    reviewMinute: 30,
    reviewEnabled: false,
    intervalHours: 1,
  );

  /// Latest next-day hour the active window may end on.
  static const int nextDayMaxHour = 6;

  /// Whether hourly check-in notifications are scheduled at all.
  final bool enabled;

  /// First full hour (inclusive) that triggers a check-in, 0-23.
  final int startHour;

  /// Last full hour (inclusive) that triggers a check-in: 0-23 on the same
  /// day, or 0-[nextDayMaxHour] on the next day when [endNextDay] is true.
  final int endHour;

  /// Whether [endHour] belongs to the next calendar day (window crosses
  /// midnight, e.g. 20:00 → next day 06:00). Only valid when [startHour] is
  /// after [nextDayMaxHour].
  final bool endNextDay;

  /// Hour of the daily review prompt, 0-23.
  final int reviewHour;

  /// Minute of the daily review prompt, 0-59.
  final int reviewMinute;

  /// Whether the daily review prompt is scheduled.
  final bool reviewEnabled;

  /// How many hours between two check-in reminders (1-12, default 1).
  ///
  /// Added for the "#每时统计" customization: the user can choose to be
  /// reminded every 1, 2, 3, 4 or 6 hours instead of every hour.
  final int intervalHours;

  /// Active reminder slots in window order, flagging slots that fall on the
  /// next calendar day.
  List<({int hour, bool nextDay})> get activeHourEntries {
    if (startHour < 0 || startHour > 23 || endHour < 0 || endHour > 23) {
      return const [];
    }
    final step = intervalHours.clamp(1, 12);
    if (endNextDay) {
      if (startHour <= nextDayMaxHour || endHour > nextDayMaxHour) {
        return const [];
      }
      final lastOffset = 24 + endHour;
      return [
        for (var offset = startHour; offset <= lastOffset; offset += step)
          (hour: offset % 24, nextDay: offset >= 24),
      ];
    }
    if (startHour > endHour) return const [];
    return [
      for (var h = startHour; h <= endHour; h += step)
        (hour: h, nextDay: false),
    ];
  }

  /// Full hours (of day, ascending) inside the active window, spaced by
  /// [intervalHours]. Returns an empty list when the window is invalid so
  /// callers never schedule outside 0-23.
  List<int> get activeHours =>
      activeHourEntries.map((entry) => entry.hour).toList(growable: false);

  /// Whether [hour] falls inside the active window on an interval boundary.
  bool coversHour(int hour) => activeHours.contains(hour);

  HourlyCheckInConfig copyWith({
    bool? enabled,
    int? startHour,
    int? endHour,
    bool? endNextDay,
    int? reviewHour,
    int? reviewMinute,
    bool? reviewEnabled,
    int? intervalHours,
  }) {
    return HourlyCheckInConfig(
      enabled: enabled ?? this.enabled,
      startHour: startHour ?? this.startHour,
      endHour: endHour ?? this.endHour,
      endNextDay: endNextDay ?? this.endNextDay,
      reviewHour: reviewHour ?? this.reviewHour,
      reviewMinute: reviewMinute ?? this.reviewMinute,
      reviewEnabled: reviewEnabled ?? this.reviewEnabled,
      intervalHours: intervalHours ?? this.intervalHours,
    );
  }

  /// Clamps every field into its valid range.
  ///
  /// Used when loading persisted values that may have been written by an
  /// older build or edited by hand.
  HourlyCheckInConfig sanitized() {
    final start = startHour.clamp(0, 23);
    final end = endHour.clamp(0, 23);
    final nextDay =
        endNextDay && start > nextDayMaxHour && end <= nextDayMaxHour;
    if (nextDay) {
      return HourlyCheckInConfig(
        enabled: enabled,
        startHour: start,
        endHour: end,
        endNextDay: true,
        reviewHour: reviewHour.clamp(0, 23),
        reviewMinute: reviewMinute.clamp(0, 59),
        reviewEnabled: reviewEnabled,
        intervalHours: intervalHours.clamp(1, 12),
      );
    }
    return HourlyCheckInConfig(
      enabled: enabled,
      startHour: start <= end ? start : end,
      endHour: start <= end ? end : start,
      reviewHour: reviewHour.clamp(0, 23),
      reviewMinute: reviewMinute.clamp(0, 59),
      reviewEnabled: reviewEnabled,
      intervalHours: intervalHours.clamp(1, 12),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HourlyCheckInConfig &&
          other.enabled == enabled &&
          other.startHour == startHour &&
          other.endHour == endHour &&
          other.endNextDay == endNextDay &&
          other.reviewHour == reviewHour &&
          other.reviewMinute == reviewMinute &&
          other.reviewEnabled == reviewEnabled &&
          other.intervalHours == intervalHours;

  @override
  int get hashCode => Object.hash(
        enabled,
        startHour,
        endHour,
        endNextDay,
        reviewHour,
        reviewMinute,
        reviewEnabled,
        intervalHours,
      );

  @override
  String toString() =>
      'HourlyCheckInConfig(enabled: $enabled, window: $startHour-'
      '${endNextDay ? '+1d ' : ''}$endHour, '
      'review: $reviewHour:${reviewMinute.toString().padLeft(2, '0')}, '
      'reviewEnabled: $reviewEnabled, interval: $intervalHours)';
}
