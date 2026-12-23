import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/todo/widgets/todo_year_view.dart';
import 'package:color/utils/user_storage.dart';

/// Result picked from the calendar jump panel.
class TodoCalendarJumpResult {
  const TodoCalendarJumpResult.month(DateTime value)
      : month = value,
        date = null,
        goToday = false;

  const TodoCalendarJumpResult.date(DateTime value)
      : date = value,
        month = null,
        goToday = false;

  const TodoCalendarJumpResult.today()
      : month = null,
        date = null,
        goToday = true;

  final DateTime? month;
  final DateTime? date;
  final bool goToday;
}

/// Opens the "jump to year & month" bottom sheet.
///
/// Picking a month switches the visible month without changing the selected
/// day; the year view can also jump directly to a day or month.
Future<TodoCalendarJumpResult?> showTodoCalendarJumpSheet(
  BuildContext context, {
  required DateTime initialMonth,
  required DateTime today,
  required DateTime selectedDate,
  required ({bool hasPending, bool hasCompleted}) Function(DateTime day)
      dayMarkersOn,
}) {
  return showAppSheet<TodoCalendarJumpResult>(
    context: context,
    showDragHandle: true,
    builder: (_) => TodoCalendarJumpSheet(
      initialMonth: initialMonth,
      today: today,
      selectedDate: selectedDate,
      dayMarkersOn: dayMarkersOn,
    ),
  );
}

class TodoCalendarJumpSheet extends StatefulWidget {
  const TodoCalendarJumpSheet({
    super.key,
    required this.initialMonth,
    required this.today,
    required this.selectedDate,
    required this.dayMarkersOn,
  });

  final DateTime initialMonth;
  final DateTime today;
  final DateTime selectedDate;
  final ({bool hasPending, bool hasCompleted}) Function(DateTime day)
      dayMarkersOn;

  @override
  State<TodoCalendarJumpSheet> createState() => _TodoCalendarJumpSheetState();
}

class _TodoCalendarJumpSheetState extends State<TodoCalendarJumpSheet> {
  late int _year;
  late final FixedExtentScrollController _yearController;

  @override
  void initState() {
    super.initState();
    _year = widget.initialMonth.year.clamp(
      todoCalendarMinYear,
      todoCalendarMaxYear,
    );
    _yearController = FixedExtentScrollController(
      initialItem: _year - todoCalendarMinYear,
    );
  }

  @override
  void dispose() {
    _yearController.dispose();
    super.dispose();
  }

  Future<void> _openYearView() async {
    final result = await Navigator.of(context).push<TodoYearViewResult>(
      MaterialPageRoute<TodoYearViewResult>(
        builder: (_) => TodoYearView(
          initialYear: _year,
          today: widget.today,
          selectedDate: widget.selectedDate,
          dayMarkersOn: widget.dayMarkersOn,
        ),
      ),
    );
    if (!mounted || result == null) return;
    if (result.date != null) {
      Navigator.of(context).pop(TodoCalendarJumpResult.date(result.date!));
    } else if (result.month != null) {
      Navigator.of(context).pop(TodoCalendarJumpResult.month(result.month!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final locale = l10n.localeName;
    return Padding(
      key: const ValueKey<String>('todo_calendar_jump_sheet'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s4,
        AppSpacing.s20,
        AppSpacing.s20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.todoCalendarPickTitle,
                  style: AppTextStyles.title,
                ),
              ),
              TextButton(
                key: const ValueKey<String>('todo_calendar_jump_today'),
                onPressed: () =>
                    Navigator.of(context).pop(const TodoCalendarJumpResult.today()),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, AppControlSizes.s32),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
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
          const SizedBox(height: AppSpacing.s12),
          SizedBox(
            height: AppSpacing.s220,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: AppControlSizes.s64,
                  child: ListWheelScrollView.useDelegate(
                    key: const ValueKey<String>('todo_calendar_year_wheel'),
                    controller: _yearController,
                    itemExtent: AppControlSizes.s36,
                    physics: const FixedExtentScrollPhysics(),
                    diameterRatio: 1.6,
                    onSelectedItemChanged: (index) {
                      setState(() {
                        _year = todoCalendarMinYear + index;
                      });
                    },
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: todoCalendarMaxYear - todoCalendarMinYear + 1,
                      builder: (context, index) {
                        final year = todoCalendarMinYear + index;
                        final selected = year == _year;
                        return Center(
                          child: Text(
                            '$year',
                            style: AppTextStyles.size16.copyWith(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: GridView.builder(
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: AppSpacing.s8,
                      crossAxisSpacing: AppSpacing.s8,
                      mainAxisExtent: AppSpacing.s44,
                    ),
                    itemCount: 12,
                    itemBuilder: (context, index) {
                      final month = index + 1;
                      return _MonthOption(
                        key: ValueKey<String>(
                          'todo_calendar_jump_month_$month',
                        ),
                        label: DateFormat.MMM(locale)
                            .format(DateTime(2000, month)),
                        selected: _year == widget.initialMonth.year &&
                            month == widget.initialMonth.month,
                        isCurrentMonth: _year == widget.today.year &&
                            month == widget.today.month,
                        onTap: () => Navigator.of(context).pop(
                          TodoCalendarJumpResult.month(
                            DateTime(_year, month),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          TextButton.icon(
            key: const ValueKey<String>('todo_calendar_year_view_button'),
            onPressed: _openYearView,
            icon: Icon(
              Icons.grid_view_rounded,
              size: AppControlSizes.iconSm,
              color: AppColors.primary,
            ),
            label: Text(
              l10n.todoCalendarYearView,
              style: AppTextStyles.size14.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthOption extends StatelessWidget {
  const _MonthOption({
    super.key,
    required this.label,
    required this.selected,
    required this.isCurrentMonth,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isCurrentMonth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      onTap: onTap,
      padding: EdgeInsets.zero,
      radius: AppRadius.mdAll,
      color: selected ? AppColors.primary : AppColors.iconBgLight,
      border: isCurrentMonth && !selected
          ? Border.all(color: AppColors.primary)
          : null,
      alignment: Alignment.center,
      child: Text(
        label,
        style: AppTextStyles.size13.copyWith(
          color: selected ? AppColors.onPrimary : AppColors.primary,
          fontWeight: selected || isCurrentMonth
              ? FontWeight.w600
              : FontWeight.w500,
        ),
      ),
    );
  }
}
