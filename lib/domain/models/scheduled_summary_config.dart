import 'package:color/utils/logical_day.dart';

/// User-facing configuration for scheduled AI summaries.
///
/// Pure domain model: no Flutter or storage dependencies. A rule describes a
/// recurring local-time schedule (daily / weekly / monthly / custom interval).
/// The built-in rules are always present in the settings list; users may add
/// their own rules with a custom name and period.
enum SummaryScheduleUnit { day, week, month }

class ScheduledSummaryRule {
  const ScheduledSummaryRule({
    required this.id,
    required this.name,
    required this.enabled,
    required this.hour,
    required this.minute,
    required this.unit,
    this.interval = 1,
    this.weekday = DateTime.sunday,
    this.dayOfMonth = 0,
  });

  /// Built-in rule ids. Custom rules get an id starting with `custom_`.
  static const String dailyId = 'daily';
  static const String weeklyId = 'weekly';
  static const String monthlyId = 'monthly';

  static const Set<String> builtInIds = {
    dailyId,
    weeklyId,
    monthlyId,
  };

  /// Whether this is one of the three built-in summaries.
  bool get isBuiltIn => builtInIds.contains(id);

  /// Stable id used for persistence and run markers.
  final String id;

  /// Display name, also used as the tag for custom rules.
  final String name;

  /// Whether this rule is active.
  final bool enabled;

  /// Local hour 0-23.
  final int hour;

  /// Local minute 0-59.
  final int minute;

  /// Recurrence unit.
  final SummaryScheduleUnit unit;

  /// Repeat every [interval] units (>= 1).
  final int interval;

  /// Weekday 1 (Monday) .. 7 (Sunday), used when [unit] is week.
  final int weekday;

  /// Day 1-31, or 0 for the last day of the month, used when [unit] is month.
  final int dayOfMonth;

  /// Default three summaries. All disabled until the user opts in.
  static List<ScheduledSummaryRule> defaults() => const [
        ScheduledSummaryRule(
          id: dailyId,
          name: '每日总结',
          enabled: false,
          hour: 22,
          minute: 0,
          unit: SummaryScheduleUnit.day,
        ),
        ScheduledSummaryRule(
          id: weeklyId,
          name: '每周总结',
          enabled: false,
          hour: 22,
          minute: 0,
          unit: SummaryScheduleUnit.week,
          weekday: DateTime.sunday,
        ),
        ScheduledSummaryRule(
          id: monthlyId,
          name: '每月总结',
          enabled: false,
          hour: 22,
          minute: 0,
          unit: SummaryScheduleUnit.month,
          dayOfMonth: 0,
        ),
      ];

  /// Display name, falling back to a unit-based name for blank custom rules.
  String get displayName {
    final trimmed = name.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return switch (unit) {
      SummaryScheduleUnit.day => '每日总结',
      SummaryScheduleUnit.week => '每周总结',
      SummaryScheduleUnit.month => '每月总结',
    };
  }

  /// Tag written on the generated card. Leading `#` and spaces are removed so
  /// the tag is a valid single tag name.
  String get tagName {
    final raw = isBuiltIn ? displayName : name.trim();
    return normalizeRuleTag(raw.isEmpty ? displayName : raw);
  }

  static String normalizeRuleTag(String raw) {
    var value = raw.trim();
    while (value.startsWith('#')) {
      value = value.substring(1).trim();
    }
    value = value.replaceAll(RegExp(r'\s+'), '-');
    // Keep the persisted/displayed tag reasonably short.
    if (value.length > 24) value = value.substring(0, 24);
    return value;
  }

  /// Tag icon used when registering the tag.
  String get tagIcon {
    if (isBuiltIn) {
      return switch (id) {
        dailyId => '📅',
        weeklyId => '🗓',
        monthlyId => '📆',
        _ => '📝',
      };
    }
    return '📝';
  }

  /// Human-readable schedule description for settings and logs.
  String describeSchedule() {
    final time = '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
    final step = interval.clamp(1, 365);
    switch (unit) {
      case SummaryScheduleUnit.day:
        return step == 1 ? '每天 $time' : '每 $step 天 $time';
      case SummaryScheduleUnit.week:
        final day = weekdayLabel(weekday);
        return step == 1 ? '每周$day $time' : '每 $step 周的周$day $time';
      case SummaryScheduleUnit.month:
        final dayLabel = dayOfMonth == 0 ? '最后一天' : '每月 $dayOfMonth 日';
        return step == 1 ? '$dayLabel $time' : '每 $step 个月的 $dayLabel $time';
    }
  }

  static String weekdayLabel(int weekday) {
    const labels = ['一', '二', '三', '四', '五', '六', '日'];
    return labels[(weekday.clamp(1, 7) - 1)];
  }

  ScheduledSummaryRule copyWith({
    String? id,
    String? name,
    bool? enabled,
    int? hour,
    int? minute,
    SummaryScheduleUnit? unit,
    int? interval,
    int? weekday,
    int? dayOfMonth,
  }) {
    return ScheduledSummaryRule(
      id: id ?? this.id,
      name: name ?? this.name,
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      unit: unit ?? this.unit,
      interval: interval ?? this.interval,
      weekday: weekday ?? this.weekday,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
    );
  }

  /// Clamps every field into a safe range.
  ScheduledSummaryRule sanitized() {
    var cleanName = name.trim();
    if (cleanName.length > 24) cleanName = cleanName.substring(0, 24);
    return ScheduledSummaryRule(
      id: id,
      name: isBuiltIn
          ? displayName
          : (cleanName.isEmpty ? displayName : cleanName),
      enabled: enabled,
      hour: hour.clamp(0, 23),
      minute: minute.clamp(0, 59),
      unit: unit,
      interval: interval.clamp(1, 365),
      weekday: weekday.clamp(1, 7),
      dayOfMonth: dayOfMonth.clamp(0, 31),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'enabled': enabled,
        'hour': hour,
        'minute': minute,
        'unit': unit.name,
        'interval': interval,
        'weekday': weekday,
        'dayOfMonth': dayOfMonth,
      };

  static ScheduledSummaryRule? fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    if (id.isEmpty) return null;
    final unitName = json['unit']?.toString() ?? 'day';
    final unit = SummaryScheduleUnit.values.firstWhere(
      (value) => value.name == unitName,
      orElse: () => SummaryScheduleUnit.day,
    );
    return ScheduledSummaryRule(
      id: id,
      name: json['name']?.toString() ?? '',
      enabled: json['enabled'] == true,
      hour: (json['hour'] as num?)?.toInt() ?? 22,
      minute: (json['minute'] as num?)?.toInt() ?? 0,
      unit: unit,
      interval: (json['interval'] as num?)?.toInt() ?? 1,
      weekday: (json['weekday'] as num?)?.toInt() ?? DateTime.sunday,
      dayOfMonth: (json['dayOfMonth'] as num?)?.toInt() ?? 0,
    ).sanitized();
  }

  /// Whether [date] matches this rule's recurrence (ignoring time of day).
  bool matchesDate(DateTime date) {
    final utcDay = DateTime.utc(date.year, date.month, date.day);
    final step = interval.clamp(1, 365);
    switch (unit) {
      case SummaryScheduleUnit.day:
        final anchor = DateTime.utc(1970, 1, 1);
        final days = utcDay.difference(anchor).inDays;
        return days >= 0 && days % step == 0;
      case SummaryScheduleUnit.week:
        if (date.weekday != weekday.clamp(1, 7)) return false;
        final anchorMonday = DateTime.utc(1970, 1, 5);
        final days = utcDay.difference(anchorMonday).inDays;
        if (days < 0) return false;
        final weeks = days ~/ 7;
        return weeks % step == 0;
      case SummaryScheduleUnit.month:
        final lastDay = _lastDayOfMonth(date.year, date.month);
        final wanted = dayOfMonth == 0 ? lastDay : dayOfMonth.clamp(1, lastDay);
        if (date.day != wanted) return false;
        final months = (date.year - 1970) * 12 + (date.month - 1);
        return months >= 0 && months % step == 0;
    }
  }

  /// Latest occurrence at or before [now], or null if none is found within
  /// the search window.
  DateTime? previousOccurrence(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final maxDays = _searchWindowDays();
    for (var i = 0; i <= maxDays; i++) {
      final date = DateTime(today.year, today.month, today.day - i);
      if (!matchesDate(date)) continue;
      final candidate = DateTime(date.year, date.month, date.day, hour, minute);
      if (!candidate.isAfter(now)) return candidate;
    }
    return null;
  }

  /// Next occurrence strictly after [now], or null if none is found.
  DateTime? nextOccurrence(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final maxDays = _searchWindowDays();
    for (var i = 0; i <= maxDays; i++) {
      final date = DateTime(today.year, today.month, today.day + i);
      if (!matchesDate(date)) continue;
      final candidate = DateTime(date.year, date.month, date.day, hour, minute);
      if (candidate.isAfter(now)) return candidate;
    }
    return null;
  }

  int _searchWindowDays() {
    final step = interval.clamp(1, 365);
    return switch (unit) {
      SummaryScheduleUnit.day => (step * 2 + 2).clamp(3, 3700),
      SummaryScheduleUnit.week => (step * 7 * 2 + 14).clamp(14, 3700),
      SummaryScheduleUnit.month => (step * 31 * 2 + 62).clamp(62, 3700),
    };
  }

  static int _lastDayOfMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  /// Record range covered by the summary generated at [occurrence].
  ///
  /// The range ends at the end of the occurrence day (so late entries written
  /// after the scheduled minute are still captured when the app was closed),
  /// and spans [interval] units backwards.
  ({DateTime start, DateTime end}) recordRange(DateTime occurrence) {
    // The summary closes the logical day containing [occurrence]; with the
    // default 01:00 boundary the window ends at 00:59:59.999 the next day.
    final logicalDate = LogicalDay.dateOf(occurrence);
    final dayEnd = LogicalDay.physicalEnd(logicalDate);
    final step = interval.clamp(1, 365);
    switch (unit) {
      case SummaryScheduleUnit.day:
        return (
          start: LogicalDay.physicalStart(
            LogicalDay.addDays(logicalDate, -(step - 1)),
          ),
          end: dayEnd,
        );
      case SummaryScheduleUnit.week:
        return (
          start: LogicalDay.physicalStart(
            LogicalDay.addDays(logicalDate, -(step * 7 - 1)),
          ),
          end: dayEnd,
        );
      case SummaryScheduleUnit.month:
        return (
          start: LogicalDay.physicalStart(
            DateTime(logicalDate.year, logicalDate.month - (step - 1), 1),
          ),
          end: dayEnd,
        );
    }
  }

  /// A compact range label for the generated card title.
  String rangeLabel(DateTime occurrence) {
    final range = recordRange(occurrence);
    String ymd(DateTime d) {
      return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
    }

    if (unit == SummaryScheduleUnit.month &&
        range.start.day == 1 &&
        interval == 1) {
      return '${occurrence.year}-${occurrence.month.toString().padLeft(2, '0')}';
    }
    if (range.start.year == range.end.year &&
        range.start.month == range.end.month &&
        range.start.day == range.end.day) {
      return ymd(range.start);
    }
    return '${ymd(range.start)} ~ ${ymd(range.end)}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScheduledSummaryRule &&
          id == other.id &&
          name == other.name &&
          enabled == other.enabled &&
          hour == other.hour &&
          minute == other.minute &&
          unit == other.unit &&
          interval == other.interval &&
          weekday == other.weekday &&
          dayOfMonth == other.dayOfMonth;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        enabled,
        hour,
        minute,
        unit,
        interval,
        weekday,
        dayOfMonth,
      );

  @override
  String toString() => 'ScheduledSummaryRule($id, $name, enabled: $enabled, '
      '${describeSchedule()})';
}
