import 'dart:convert';

import 'package:color/utils/logical_day.dart';

/// How a todo item repeats: daily items belong to a logical day, weekly items
/// belong to a weekday (anchored on their start date) and recur once per week
/// when [TodoItem.longTerm] is true.
enum TodoKind { daily, weekly }

/// Reminder rule attached to a todo item or a long-term goal.
enum TodoReminderMode { none, atDue, daily, weekly, interval }

enum TodoGoalStatus { active, achieved, archived }

/// Reminder configuration. `atDue` is used by single-occurrence
/// ([TodoItem.longTerm] false) items and fires at their start date + [hour]:
/// [minute]; recurring todos/goals use daily / weekly / interval.
class TodoReminder {
  const TodoReminder({
    this.mode = TodoReminderMode.none,
    this.hour = 9,
    this.minute = 0,
    this.weekdays = const <int>[DateTime.monday],
    this.intervalMinutes = 60,
    this.activeWindowStart = 8 * 60,
    this.activeWindowEnd = 23 * 60,
  });

  static const TodoReminder disabled = TodoReminder();

  final TodoReminderMode mode;
  final int hour;
  final int minute;

  /// ISO weekdays (1 = Monday … 7 = Sunday) for [TodoReminderMode.weekly].
  final List<int> weekdays;
  final int intervalMinutes;

  /// Active window for interval reminders, in minutes after midnight.
  final int activeWindowStart;
  final int activeWindowEnd;

  bool get enabled => mode != TodoReminderMode.none;
  bool get isInterval => mode == TodoReminderMode.interval;

  TodoReminder copyWith({
    TodoReminderMode? mode,
    int? hour,
    int? minute,
    List<int>? weekdays,
    int? intervalMinutes,
    int? activeWindowStart,
    int? activeWindowEnd,
  }) {
    return TodoReminder(
      mode: mode ?? this.mode,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      weekdays: weekdays ?? this.weekdays,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      activeWindowStart: activeWindowStart ?? this.activeWindowStart,
      activeWindowEnd: activeWindowEnd ?? this.activeWindowEnd,
    );
  }

  TodoReminder sanitized() {
    var cleanWeekdays = weekdays
        .where((day) => day >= DateTime.monday && day <= DateTime.sunday)
        .toSet()
        .toList()
      ..sort();
    if (cleanWeekdays.isEmpty) cleanWeekdays = const <int>[DateTime.monday];
    final start = activeWindowStart.clamp(0, LogicalDay.minutesPerDay - 1);
    var end = activeWindowEnd.clamp(0, LogicalDay.minutesPerDay - 1);
    if (end < start) end = start;
    final interval = intervalMinutes.clamp(1, LogicalDay.minutesPerDay);
    return TodoReminder(
      mode: mode,
      hour: hour.clamp(0, 23),
      minute: minute.clamp(0, 59),
      weekdays: cleanWeekdays,
      intervalMinutes: interval,
      activeWindowStart: start,
      activeWindowEnd: end,
    );
  }

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'hour': hour,
        'minute': minute,
        'weekdays': weekdays,
        'intervalMinutes': intervalMinutes,
        'activeWindowStart': activeWindowStart,
        'activeWindowEnd': activeWindowEnd,
      };

  static TodoReminder fromJson(Map<String, dynamic> json) {
    final modeName = json['mode']?.toString() ?? 'none';
    final mode = TodoReminderMode.values.firstWhere(
      (value) => value.name == modeName,
      orElse: () => TodoReminderMode.none,
    );
    final rawDays = json['weekdays'];
    final days = rawDays is List
        ? rawDays
            .whereType<num>()
            .map((value) => value.toInt())
            .toList(growable: false)
        : const <int>[];
    return TodoReminder(
      mode: mode,
      hour: (json['hour'] as num?)?.toInt() ?? 9,
      minute: (json['minute'] as num?)?.toInt() ?? 0,
      weekdays: days.isEmpty ? const <int>[DateTime.monday] : days,
      intervalMinutes: (json['intervalMinutes'] as num?)?.toInt() ?? 60,
      activeWindowStart:
          (json['activeWindowStart'] as num?)?.toInt() ?? 8 * 60,
      activeWindowEnd: (json['activeWindowEnd'] as num?)?.toInt() ?? 23 * 60,
    ).sanitized();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TodoReminder &&
          mode == other.mode &&
          hour == other.hour &&
          minute == other.minute &&
          _sameDays(weekdays, other.weekdays) &&
          intervalMinutes == other.intervalMinutes &&
          activeWindowStart == other.activeWindowStart &&
          activeWindowEnd == other.activeWindowEnd;

  @override
  int get hashCode => Object.hash(
        mode,
        hour,
        minute,
        Object.hashAll(weekdays),
        intervalMinutes,
        activeWindowStart,
        activeWindowEnd,
      );

  static bool _sameDays(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// A daily or weekly todo. Non-long-term items appear only on
/// [startDateKey] (or its week); long-term items repeat from [startDateKey].
class TodoItem {
  const TodoItem({
    this.id = 0,
    required this.title,
    this.description = '',
    this.note = '',
    required this.kind,
    required this.startDateKey,
    this.longTerm = false,
    this.reminder = TodoReminder.disabled,
    this.snoozedUntil,
    this.archived = false,
    required this.createdAt,
    required this.updatedAt,
    this.sortOrder = 0,
  });

  final int id;
  final String title;
  final String description;
  final String note;
  final TodoKind kind;

  /// Logical date (`yyyy-MM-dd`) the item belongs to. Weekly items anchor
  /// their weekday on this date and long-term items start here.
  final String startDateKey;

  /// Whether the item repeats every cycle (daily) / every week (weekly).
  final bool longTerm;
  final TodoReminder reminder;
  final int? snoozedUntil;
  final bool archived;
  final int createdAt;
  final int updatedAt;
  final int sortOrder;

  DateTime get startDate => LogicalDay.parseKey(startDateKey);
  int get startWeekday => startDate.weekday;

  TodoItem copyWith({
    int? id,
    String? title,
    String? description,
    String? note,
    TodoKind? kind,
    String? startDateKey,
    bool? longTerm,
    TodoReminder? reminder,
    int? snoozedUntil,
    bool clearSnoozedUntil = false,
    bool? archived,
    int? createdAt,
    int? updatedAt,
    int? sortOrder,
  }) {
    return TodoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      note: note ?? this.note,
      kind: kind ?? this.kind,
      startDateKey: startDateKey ?? this.startDateKey,
      longTerm: longTerm ?? this.longTerm,
      reminder: reminder ?? this.reminder,
      snoozedUntil: clearSnoozedUntil ? null : (snoozedUntil ?? this.snoozedUntil),
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

/// One completed period of a todo item. [periodKey] identifies the daily /
/// weekly cycle; [logicalDate] is the logical day it was checked off.
class TodoCompletion {
  const TodoCompletion({
    this.id = 0,
    required this.itemId,
    required this.periodKey,
    required this.logicalDate,
    required this.completedAt,
  });

  final int id;
  final int itemId;
  final String periodKey;
  final String logicalDate;
  final int completedAt;
}

/// One milestone of a long-term goal (stored as JSON on the goal row).
class GoalMilestone {
  const GoalMilestone({
    required this.id,
    required this.title,
    this.done = false,
  });

  final String id;
  final String title;
  final bool done;

  GoalMilestone copyWith({String? title, bool? done}) => GoalMilestone(
        id: id,
        title: title ?? this.title,
        done: done ?? this.done,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'done': done,
      };

  static GoalMilestone? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id']?.toString() ?? '';
    final title = raw['title']?.toString().trim() ?? '';
    if (id.isEmpty || title.isEmpty) return null;
    return GoalMilestone(id: id, title: title, done: raw['done'] == true);
  }

  static String encodeList(List<GoalMilestone> milestones) =>
      jsonEncode(milestones.map((m) => m.toJson()).toList());

  static List<GoalMilestone> decodeList(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final result = <GoalMilestone>[];
      for (final item in decoded) {
        final milestone = GoalMilestone.fromJson(item);
        if (milestone != null) result.add(milestone);
      }
      return result;
    } catch (_) {
      return const [];
    }
  }
}

/// A lightweight long-term goal with follow-up cards.
class TodoGoal {
  const TodoGoal({
    this.id = 0,
    required this.title,
    this.description = '',
    this.targetDateKey,
    this.status = TodoGoalStatus.active,
    this.reminder = TodoReminder.disabled,
    this.snoozedUntil,
    required this.createdAt,
    required this.updatedAt,
    this.sortOrder = 0,
    this.manualProgress,
    this.milestones = const [],
  });

  final int id;
  final String title;
  final String description;

  /// Snooze expiry for goal reminders, epoch milliseconds.
  final int? snoozedUntil;

  /// Optional target date (`yyyy-MM-dd`).
  final String? targetDateKey;
  final TodoGoalStatus status;
  final TodoReminder reminder;
  final int createdAt;
  final int updatedAt;
  final int sortOrder;

  /// Manual progress percentage (0-100); null falls back to elapsed time.
  final int? manualProgress;

  /// User-defined milestones, stored as JSON in the goal row.
  final List<GoalMilestone> milestones;

  bool get isActive => status == TodoGoalStatus.active;

  TodoGoal copyWith({
    int? id,
    String? title,
    String? description,
    String? targetDateKey,
    bool clearTargetDate = false,
    TodoGoalStatus? status,
    TodoReminder? reminder,
    int? snoozedUntil,
    bool clearSnoozedUntil = false,
    int? createdAt,
    int? updatedAt,
    int? sortOrder,
    int? manualProgress,
    bool clearManualProgress = false,
    List<GoalMilestone>? milestones,
  }) {
    return TodoGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      targetDateKey:
          clearTargetDate ? null : (targetDateKey ?? this.targetDateKey),
      status: status ?? this.status,
      reminder: reminder ?? this.reminder,
      snoozedUntil: clearSnoozedUntil ? null : (snoozedUntil ?? this.snoozedUntil),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sortOrder: sortOrder ?? this.sortOrder,
      manualProgress: clearManualProgress
          ? null
          : (manualProgress ?? this.manualProgress),
      milestones: milestones ?? this.milestones,
    );
  }
}

/// Links a follow-up card (stored in the normal card workspace) to a goal.
class GoalCardLink {
  const GoalCardLink({
    required this.goalId,
    required this.cardId,
    required this.createdAt,
  });

  final int goalId;
  final String cardId;
  final int createdAt;
}
