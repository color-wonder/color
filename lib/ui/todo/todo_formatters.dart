import 'package:flutter/material.dart' show Color, TimeOfDay;
import 'package:color/domain/models/todo_models.dart';
import 'package:color/l10n/app_localizations_ext.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/todo_schedule.dart';
import 'package:color/ui/core/widgets/app_time_picker.dart';

List<String> _weekdayShortLabels(AppLocalizationsExt l10n) => [
      l10n.calendarShortMon,
      l10n.calendarShortTue,
      l10n.calendarShortWed,
      l10n.calendarShortThu,
      l10n.calendarShortFri,
      l10n.calendarShortSat,
      l10n.calendarShortSun,
    ];

/// Short localized label for ISO weekday [weekday] (1 = Monday).
String todoWeekdayShortLabel(AppLocalizationsExt l10n, int weekday) {
  final labels = _weekdayShortLabels(l10n);
  return labels[(weekday - 1).clamp(0, 6)];
}

/// One-line reminder summary used on todo/goal cards.
String formatTodoReminderSummary(
  TodoReminder reminder,
  AppLocalizationsExt l10n,
) {
  switch (reminder.mode) {
    case TodoReminderMode.none:
      return l10n.todoNoReminder;
    case TodoReminderMode.atDue:
      return l10n.todoReminderAtDue;
    case TodoReminderMode.daily:
      return l10n.todoReminderSummaryDaily(
        formatAppTime24(TimeOfDay(hour: reminder.hour, minute: reminder.minute)),
      );
    case TodoReminderMode.weekly:
      final labels = _weekdayShortLabels(l10n);
      final days = (reminder.weekdays.toList()..sort())
          .map((day) => labels[(day - 1).clamp(0, 6)])
          .join(' ');
      return l10n.todoReminderSummaryWeekly(
        days,
        formatAppTime24(TimeOfDay(hour: reminder.hour, minute: reminder.minute)),
      );
    case TodoReminderMode.interval:
      final start = LogicalDay.formatMinutes(reminder.activeWindowStart);
      final end = LogicalDay.formatMinutes(reminder.activeWindowEnd);
      if (reminder.intervalMinutes >= 60 && reminder.intervalMinutes % 60 == 0) {
        return l10n.todoReminderSummaryIntervalHours(
          reminder.intervalMinutes ~/ 60,
          start,
          end,
        );
      }
      return l10n.todoReminderSummaryIntervalMinutes(
        reminder.intervalMinutes,
        start,
        end,
      );
  }
}

/// Reminder summary for a one-off item (uses its enabled state).
String formatTodoOnceReminderSummary(
  TodoItem item,
  AppLocalizationsExt l10n,
) {
  if (!item.reminder.enabled) return l10n.todoNoReminder;
  return l10n.todoReminderAtDue;
}

/// Period key label helper for debugging / keys.
String todoWeekPeriodKey(DateTime logicalDate) =>
    todoPeriodKeyForDate(TodoKind.weekly, logicalDate);

/// Localized label for a goal status.
String goalStatusLabel(AppLocalizationsExt l10n, TodoGoalStatus status) {
  switch (status) {
    case TodoGoalStatus.active:
      return l10n.todoGoalStatusActive;
    case TodoGoalStatus.achieved:
      return l10n.todoGoalStatusAchieved;
    case TodoGoalStatus.archived:
      return l10n.todoGoalStatusArchived;
  }
}

/// Background / foreground pair for a goal status pill.
({Color background, Color foreground}) goalStatusColors(TodoGoalStatus status) {
  switch (status) {
    case TodoGoalStatus.active:
      return (background: AppColors.iconBgLight, foreground: AppColors.primary);
    case TodoGoalStatus.achieved:
      return (
        background: AppColors.successContainer,
        foreground: AppColors.successOnContainer,
      );
    case TodoGoalStatus.archived:
      return (
        background: AppColors.surfaceMuted,
        foreground: AppColors.textSecondary,
      );
  }
}
