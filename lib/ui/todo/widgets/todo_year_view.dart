import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/user_storage.dart';

/// Minimum and maximum year offered by the calendar jump panel / year view.
const int todoCalendarMinYear = 2000;
const int todoCalendarMaxYear = 2100;

/// Result picked from the year overview: either a specific day or a month.
class TodoYearViewResult {
  const TodoYearViewResult.date(this.date) : month = null;
  const TodoYearViewResult.month(this.month) : date = null;

  final DateTime? date;
  final DateTime? month;
}

/// Full-year overview with twelve mini month grids and activity markers.
///
/// Tapping a day returns it to the caller (selecting that day); tapping a
/// month title jumps to that month without changing the selected day.
class TodoYearView extends StatefulWidget {
  const TodoYearView({
    super.key,
    required this.initialYear,
    required this.today,
    required this.selectedDate,
    required this.dayMarkersOn,
  });

  final int initialYear;
  final DateTime today;
  final DateTime selectedDate;
  final ({bool hasPending, bool hasCompleted}) Function(DateTime day)
      dayMarkersOn;

  @override
  State<TodoYearView> createState() => _TodoYearViewState();
}

class _TodoYearViewState extends State<TodoYearView> {
  late int _year;

  @override
  void initState() {
    super.initState();
    _year = widget.initialYear.clamp(
      todoCalendarMinYear,
      todoCalendarMaxYear,
    );
  }

  void _changeYear(int delta) {
    final next = (_year + delta).clamp(
      todoCalendarMinYear,
      todoCalendarMaxYear,
    );
    if (next == _year) return;
    setState(() => _year = next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final locale = l10n.localeName;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s8,
                AppSpacing.s4,
                AppSpacing.s12,
                AppSpacing.s4,
              ),
              child: Row(
                children: [
                  IconButton(
                    key: const ValueKey<String>('todo_year_view_back'),
                    tooltip: l10n.todoCalendarBackToMonth,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.arrow_back,
                      size: AppControlSizes.iconMd,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          key: const ValueKey<String>('todo_year_prev'),
                          tooltip: l10n.todoCalendarPrevYear,
                          onPressed: _year > todoCalendarMinYear
                              ? () => _changeYear(-1)
                              : null,
                          icon: Icon(
                            Icons.chevron_left,
                            size: AppControlSizes.iconMd,
                            color: _year > todoCalendarMinYear
                                ? AppColors.textSecondary
                                : AppColors.textTertiary,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s4,
                          ),
                          child: Text(
                            DateFormat.y(locale).format(DateTime(_year)),
                            key: const ValueKey<String>('todo_year_title'),
                            style: AppTextStyles.size16.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          key: const ValueKey<String>('todo_year_next'),
                          tooltip: l10n.todoCalendarNextYear,
                          onPressed: _year < todoCalendarMaxYear
                              ? () => _changeYear(1)
                              : null,
                          icon: Icon(
                            Icons.chevron_right,
                            size: AppControlSizes.iconMd,
                            color: _year < todoCalendarMaxYear
                                ? AppColors.textSecondary
                                : AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    key: const ValueKey<String>('todo_year_today'),
                    onPressed: () => Navigator.of(context).pop(
                      TodoYearViewResult.date(widget.today),
                    ),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, AppControlSizes.s32),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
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
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                key: const ValueKey<String>('todo_year_grid'),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s12,
                  AppSpacing.s4,
                  AppSpacing.s12,
                  AppSpacing.s24,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  mainAxisExtent: 198,
                ),
                itemCount: 12,
                itemBuilder: (context, index) {
                  final month = index + 1;
                  return _MiniMonthCard(
                    year: _year,
                    month: month,
                    today: widget.today,
                    selectedDate: widget.selectedDate,
                    dayMarkersOn: widget.dayMarkersOn,
                    onTapMonth: () => Navigator.of(context).pop(
                      TodoYearViewResult.month(DateTime(_year, month)),
                    ),
                    onTapDay: (date) => Navigator.of(context).pop(
                      TodoYearViewResult.date(date),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniMonthCard extends StatelessWidget {
  const _MiniMonthCard({
    required this.year,
    required this.month,
    required this.today,
    required this.selectedDate,
    required this.dayMarkersOn,
    required this.onTapMonth,
    required this.onTapDay,
  });

  final int year;
  final int month;
  final DateTime today;
  final DateTime selectedDate;
  final ({bool hasPending, bool hasCompleted}) Function(DateTime day)
      dayMarkersOn;
  final VoidCallback onTapMonth;
  final ValueChanged<DateTime> onTapDay;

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
    final firstWeekday = DateTime(year, month, 1).weekday;
    final firstOffset = firstWeekday - 1;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    return AppSurface(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s6,
        AppSpacing.s6,
        AppSpacing.s6,
        AppSpacing.s4,
      ),
      radius: AppRadius.lgAll,
      color: AppColors.cardBackground,
      border: Border.all(color: AppColors.border),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            key: ValueKey<String>('todo_year_month_$month'),
            behavior: HitTestBehavior.opaque,
            onTap: onTapMonth,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
              child: Text(
                DateFormat.MMM(locale).format(DateTime(year, month)),
                style: AppTextStyles.size13.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final label in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      label,
                      style: AppTextStyles.size9.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          for (var week = 0; week < 6; week++)
            Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: _buildCell(
                      week * 7 + col - firstOffset + 1,
                      daysInMonth,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildCell(int day, int daysInMonth) {
    if (day < 1 || day > daysInMonth) {
      return const SizedBox(height: AppSpacing.s22);
    }
    final date = DateTime(year, month, day);
    final key = dateKey(date);
    final selected = dateKey(selectedDate) == key;
    final isToday = dateKey(today) == key;
    final markers = dayMarkersOn(date);
    return GestureDetector(
      key: ValueKey<String>('todo_year_day_$key'),
      behavior: HitTestBehavior.opaque,
      onTap: () => onTapDay(date),
      child: SizedBox(
        height: AppSpacing.s22,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSurface(
              width: AppControlSizes.s18,
              height: AppControlSizes.s17,
              padding: EdgeInsets.zero,
              radius: AppRadius.pillAll,
              color: selected
                  ? AppColors.primary
                  : (isToday ? AppColors.iconBgLight : Colors.transparent),
              child: Center(
                child: Text(
                  '$day',
                  style: AppTextStyles.size10.copyWith(
                    color: selected
                        ? AppColors.onPrimary
                        : (isToday
                            ? AppColors.primary
                            : AppColors.textSecondary),
                    fontWeight:
                        selected || isToday ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
            SizedBox(
              height: AppControlSizes.s4,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (markers.hasPending)
                    Icon(
                      Icons.circle,
                      size: AppControlSizes.s4,
                      color: AppColors.primary,
                    ),
                  if (markers.hasCompleted)
                    Icon(
                      Icons.circle,
                      size: AppControlSizes.s4,
                      color: AppColors.success,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
