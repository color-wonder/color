import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/user_storage.dart';

/// Collapsible month calendar shown at the top of the todo tab.
///
/// Completion dots use logical-day completion history; hollow dots mark days
/// that have daily / one-off todos. [today] and [selectedDate] are logical
/// dates supplied by the ViewModel.
class TodoCalendar extends StatelessWidget {
  const TodoCalendar({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.today,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSelectDate,
    required this.onBackToToday,
    required this.onMonthLabelTap,
    required this.dayMarkersOn,
    required this.expanded,
    required this.onToggleExpanded,
  });

  final DateTime focusedMonth;
  final DateTime selectedDate;
  final DateTime today;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onSelectDate;
  final VoidCallback onBackToToday;
  final VoidCallback onMonthLabelTap;
  final ({bool hasPending, bool hasCompleted}) Function(DateTime day)
      dayMarkersOn;
  final bool expanded;
  final VoidCallback onToggleExpanded;

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final locale = l10n.localeName;
    final weekdays = [
      l10n.calendarShortMon,
      l10n.calendarShortTue,
      l10n.calendarShortWed,
      l10n.calendarShortThu,
      l10n.calendarShortFri,
      l10n.calendarShortSat,
      l10n.calendarShortSun,
    ];
    final canGoToday = !_sameDate(selectedDate, today) ||
        !_sameMonth(focusedMonth, today);

    return AppSurface(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s4,
        AppSpacing.s16,
        AppSpacing.s8,
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s12,
        AppSpacing.s8,
        AppSpacing.s12,
        AppSpacing.s12,
      ),
      radius: AppRadius.xlAll,
      color: AppColors.cardBackground,
      border: Border.all(color: AppColors.border),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: GestureDetector(
                    key: const ValueKey<String>('todo_calendar_month_label'),
                    behavior: HitTestBehavior.opaque,
                    onTap: onMonthLabelTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.s6,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              DateFormat.yMMM(locale).format(focusedMonth),
                              style: AppTextStyles.size15.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            Icon(
                              Icons.arrow_drop_down,
                              size: AppControlSizes.iconMd,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (canGoToday)
                TextButton(
                  key: const ValueKey<String>('todo_calendar_today_button'),
                  onPressed: onBackToToday,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    minimumSize: const Size(0, AppControlSizes.s32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    l10n.today,
                    style: AppTextStyles.size13.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              _CalendarIconButton(
                key: const ValueKey<String>('todo_calendar_prev_month'),
                icon: Icons.chevron_left,
                tooltip: l10n.todoCalendarPrevMonth,
                onPressed: onPreviousMonth,
              ),
              _CalendarIconButton(
                key: const ValueKey<String>('todo_calendar_next_month'),
                icon: Icons.chevron_right,
                tooltip: l10n.todoCalendarNextMonth,
                onPressed: onNextMonth,
              ),
              _CalendarIconButton(
                key: const ValueKey<String>('todo_calendar_toggle'),
                icon: expanded
                    ? Icons.expand_less
                    : Icons.expand_more,
                tooltip: l10n.calendar,
                onPressed: onToggleExpanded,
              ),
            ],
          ),
          if (expanded) ...[
            const SizedBox(height: AppSpacing.s4),
            GestureDetector(
              key: const ValueKey<String>('todo_calendar_month_body'),
              behavior: HitTestBehavior.opaque,
              onHorizontalDragEnd: (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity < -200) {
                  onNextMonth();
                } else if (velocity > 200) {
                  onPreviousMonth();
                }
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      for (final label in weekdays)
                        Expanded(
                          child: Center(
                            child: Text(
                              label,
                              style: AppTextStyles.size11.copyWith(
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  GridView.builder(
                    shrinkWrap: true,
                    primary: false,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      childAspectRatio: 0.9,
                    ),
                    itemCount: _cellCount(focusedMonth),
                    itemBuilder: (context, index) {
                      final firstOffset =
                          DateTime(focusedMonth.year, focusedMonth.month, 1)
                                      .weekday -
                                  1;
                      final day = index - firstOffset + 1;
                      final daysInMonth = DateTime(
                        focusedMonth.year,
                        focusedMonth.month + 1,
                        0,
                      ).day;
                      if (day < 1 || day > daysInMonth) {
                        return const SizedBox.shrink();
                      }
                      final date = DateTime(
                        focusedMonth.year,
                        focusedMonth.month,
                        day,
                      );
                      final markers = dayMarkersOn(date);
                      return _DayCell(
                        date: date,
                        selected: _sameDate(date, selectedDate),
                        today: _sameDate(date, today),
                        hasPending: markers.hasPending,
                        hasCompleted: markers.hasCompleted,
                        onTap: () => onSelectDate(date),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static int _cellCount(DateTime month) {
    final firstWeekday = DateTime(month.year, month.month, 1).weekday;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final total = (firstWeekday - 1) + days;
    return ((total + 6) ~/ 7) * 7;
  }

  static bool _sameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool _sameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;
}

class _CalendarIconButton extends StatelessWidget {
  const _CalendarIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: AppControlSizes.iconMd),
      color: AppColors.textSecondary,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(
        minWidth: AppControlSizes.s32,
        minHeight: AppControlSizes.s32,
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.selected,
    required this.today,
    required this.hasPending,
    required this.hasCompleted,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool today;
  final bool hasPending;
  final bool hasCompleted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isWeekend =
        date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
    final textColor = selected
        ? AppColors.onPrimary
        : today
            ? AppColors.primary
            : isWeekend
                ? AppColors.textTertiary
                : AppColors.textPrimary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppSurface(
            width: AppControlSizes.s32,
            height: AppControlSizes.s32,
            padding: EdgeInsets.zero,
            radius: AppRadius.pillAll,
            color: selected
                ? AppColors.primary
                : (today ? AppColors.iconBgLight : Colors.transparent),
            border: today && !selected
                ? Border.all(color: AppColors.primary)
                : null,
            child: Center(
              child: Text(
                '${date.day}',
                style: AppTextStyles.size13.copyWith(
                  color: textColor,
                  fontWeight:
                      selected || today ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          SizedBox(
            height: AppControlSizes.s10,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (hasCompleted)
                  Icon(
                    Icons.check_circle,
                    size: AppControlSizes.s10,
                    color: AppColors.success,
                  ),
                if (hasCompleted && hasPending)
                  const SizedBox(width: AppSpacing.s2),
                if (hasPending)
                  Icon(
                    Icons.circle,
                    size: AppControlSizes.s6,
                    color: AppColors.primary,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
