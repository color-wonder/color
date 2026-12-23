import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/user_storage.dart';

/// Returns the first day of the month shifted by [delta] months.
DateTime shiftCalendarMonth(DateTime month, int delta) =>
    DateTime(month.year, month.month + delta);

/// Reusable month calendar grid (Monday first) used by the timeline/summary
/// dropdown filters and the aggregate calendar page.
///
/// [dayMarkersBuilder] can return a list of small widgets (for example colored
/// dots) rendered under a day number.
class AppMonthCalendar extends StatelessWidget {
  const AppMonthCalendar({
    super.key,
    required this.month,
    required this.selectedDay,
    required this.today,
    required this.onSelectDay,
    this.onPreviousMonth,
    this.onNextMonth,
    this.onToday,
    this.dayMarkersBuilder,
    this.dayKeyPrefix = 'app_calendar_day',
    this.showTodayButton = false,
  });

  /// First day of the visible month.
  final DateTime month;
  final DateTime? selectedDay;
  final DateTime today;
  final ValueChanged<DateTime> onSelectDay;
  final VoidCallback? onPreviousMonth;
  final VoidCallback? onNextMonth;
  final VoidCallback? onToday;
  final List<Widget> Function(DateTime day)? dayMarkersBuilder;
  final String dayKeyPrefix;
  final bool showTodayButton;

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
    final firstDay = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = firstDay.weekday - 1;
    final totalCells = ((leading + daysInMonth + 6) ~/ 7) * 7;
    final monthLabel = DateFormat.yM(locale).format(firstDay);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (onPreviousMonth != null)
              IconButton(
                key: ValueKey('${dayKeyPrefix}_prev'),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: AppSpacing.s36,
                  height: AppSpacing.s36,
                ),
                icon: Icon(
                  Icons.chevron_left_rounded,
                  size: AppControlSizes.s22,
                  color: AppColors.textSecondary,
                ),
                onPressed: onPreviousMonth,
              ),
            Expanded(
              child: Center(
                child: Text(
                  monthLabel,
                  style: AppTextStyles.size15.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            if (onNextMonth != null)
              IconButton(
                key: ValueKey('${dayKeyPrefix}_next'),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: AppSpacing.s36,
                  height: AppSpacing.s36,
                ),
                icon: Icon(
                  Icons.chevron_right_rounded,
                  size: AppControlSizes.s22,
                  color: AppColors.textSecondary,
                ),
                onPressed: onNextMonth,
              ),
            if (showTodayButton && onToday != null)
              TextButton(
                key: ValueKey('${dayKeyPrefix}_today'),
                onPressed: onToday,
                child: Text(l10n.today),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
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
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: AppSpacing.s4,
            crossAxisSpacing: AppSpacing.s4,
            childAspectRatio: 0.92,
          ),
          itemCount: totalCells,
          itemBuilder: (context, index) {
            final dayNumber = index - leading + 1;
            if (dayNumber < 1 || dayNumber > daysInMonth) {
              return const SizedBox.shrink();
            }
            final day = DateTime(month.year, month.month, dayNumber);
            final dayKey = dateKey(day);
            final isToday = dayKey == dateKey(today);
            final isSelected = selectedDay != null &&
                dateKey(selectedDay!) == dayKey;
            final markers = dayMarkersBuilder?.call(day) ?? const <Widget>[];
            return AppSurface(
              key: ValueKey('${dayKeyPrefix}_$dayKey'),
              padding: EdgeInsets.zero,
              radius: AppRadius.smAll,
              color: isSelected
                  ? AppColors.primary
                  : isToday
                      ? AppColors.iconBgLight
                      : Colors.transparent,
              onTap: () => onSelectDay(day),
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$dayNumber',
                    style: AppTextStyles.size12.copyWith(
                      color: isSelected
                          ? AppColors.onPrimary
                          : isToday
                              ? AppColors.primary
                              : AppColors.textPrimary,
                      fontWeight:
                          isSelected || isToday ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  if (markers.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: markers,
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Small colored dot used as a day marker in [AppMonthCalendar].
class AppCalendarDot extends StatelessWidget {
  const AppCalendarDot({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppControlSizes.s4,
      height: AppControlSizes.s4,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s1),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
