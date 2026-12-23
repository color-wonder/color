import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/calendar/view_models/calendar_viewmodel.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/domain/models/tag_model.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/ui/core/widgets/back_button.dart';
import 'package:color/ui/timeline/widgets/timeline_card_detail_screen.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

/// Calendar screen. Receives [viewModel] from parent (Compass-style).
class CalendarScreen extends StatefulWidget {
  final DateTime initialDate;
  final CalendarViewModel viewModel;

  const CalendarScreen({
    super.key,
    required this.initialDate,
    required this.viewModel,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 1000);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(
              DateFormat.yMMM(UserStorage.l10n.localeName)
                  .format(vm.focusedMonth),
              style: AppTextStyles.weightBold
                  .copyWith(color: AppColors.textPrimary),
            ),
            backgroundColor: AppColors.background,
            surfaceTintColor: AppColors.background,
            elevation: 0,
            leading: const AppBackButton(),
            centerTitle: true,
          ),
          body: Column(
            children: [
              _buildCalendarHeader(),
              SizedBox(
                height: AppSpacing.s300,
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (int pageIndex) {
                    const initialPage = 1000;
                    final monthDiff = pageIndex - initialPage;
                    final newMonth = DateTime(widget.initialDate.year,
                        widget.initialDate.month + monthDiff);
                    vm.setFocusedMonth(newMonth);
                    vm.fetchMonthData(newMonth);
                  },
                  itemBuilder: (context, index) {
                    const initialPage = 1000;
                    final monthDiff = index - initialPage;
                    final month = DateTime(widget.initialDate.year,
                        widget.initialDate.month + monthDiff);
                    return _buildMonthGrid(context, vm, month);
                  },
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: _buildDayList(context, vm),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCalendarHeader() {
    final days = [
      UserStorage.l10n.calendarShortSun,
      UserStorage.l10n.calendarShortMon,
      UserStorage.l10n.calendarShortTue,
      UserStorage.l10n.calendarShortWed,
      UserStorage.l10n.calendarShortThu,
      UserStorage.l10n.calendarShortFri,
      UserStorage.l10n.calendarShortSat,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16, vertical: AppSpacing.s8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: days
            .map((e) => Text(
                  e,
                  style: AppTextStyles.size13
                      .copyWith(color: AppColors.textTertiary),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildMonthGrid(
      BuildContext context, CalendarViewModel vm, DateTime month) {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final firstDayWeekday = DateTime(month.year, month.month, 1).weekday;
    final firstDayIndex = firstDayWeekday == 7 ? 0 : firstDayWeekday;
    final totalSlots = daysInMonth + firstDayIndex;

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 0.85,
      ),
      itemCount: totalSlots,
      itemBuilder: (context, index) {
        if (index < firstDayIndex) {
          return const SizedBox.shrink();
        }
        final day = index - firstDayIndex + 1;
        final date = DateTime(month.year, month.month, day);
        return _buildDayCell(vm, date);
      },
    );
  }

  Widget _buildDayCell(CalendarViewModel vm, DateTime date) {
    final isSelected = date.year == vm.selectedDate.year &&
        date.month == vm.selectedDate.month &&
        date.day == vm.selectedDate.day;
    final logicalToday = LogicalDay.dateOf(DateTime.now());
    final isToday = date.year == logicalToday.year &&
        date.month == logicalToday.month &&
        date.day == logicalToday.day;
    final count = vm.getCardCountForDay(date);
    final hasData = count > 0;

    return GestureDetector(
      onTap: () => vm.setSelectedDate(date),
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.s4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : (hasData
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : null),
                  shape: BoxShape.circle,
                  border: isToday && !isSelected
                      ? Border.all(color: AppColors.primary)
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${date.day}',
                  style: AppTextStyles.plain.copyWith(
                    color: isSelected
                        ? AppColors.onPrimary
                        : (hasData
                            ? AppColors.primary
                            : (date.weekday >= 6
                                ? AppColors.textTertiary
                                : AppColors.textPrimary)),
                    fontWeight: isSelected || isToday || hasData
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
              if (hasData)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: AppControlSizes.s10,
                        color:
                            isSelected ? AppColors.primary : AppColors.success,
                      ),
                      const SizedBox(width: AppSpacing.s2),
                      Text(
                        '$count',
                        style: AppTextStyles.size9.copyWith(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                )
              else
                const SizedBox(height: AppSpacing.s12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDayList(BuildContext context, CalendarViewModel vm) {
    final cards = vm.getSelectedDayCards();

    if (vm.isLoading) {
      return Center(child: AgentLogoLoading());
    }

    if (cards.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today_outlined,
                size: AppControlSizes.s48, color: AppColors.textTertiary),
            const SizedBox(height: AppSpacing.s16),
            Text(
              UserStorage.l10n.noRecordsOnDate(
                DateFormat.MMMd(UserStorage.l10n.localeName)
                    .format(vm.selectedDate),
              ),
              style:
                  AppTextStyles.plain.copyWith(color: AppColors.textTertiary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.s16),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        final card = cards[index];
        final time = DateTime.fromMillisecondsSinceEpoch(card.timestamp * 1000)
            .toLocal();
        return Card(
          margin: const EdgeInsets.only(bottom: AppSpacing.s12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.s12),
          ),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      TimelineCardDetailScreen(cardId: card.id),
                ),
              );
            },
            borderRadius: BorderRadius.circular(AppRadius.s12),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        DateFormat('HH:mm').format(time),
                        style: AppTextStyles.size12.copyWith(
                            color: AppColors.textTertiary,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      ...card.tags.map((tag) => AppSurface(
                        margin: const EdgeInsets.only(right: AppSpacing.s6),
                        padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s6,
                                vertical: AppSpacing.s2),
                        color: AppColors.background,
                        radius: BorderRadius.circular(AppRadius.s4),
                        child: Text(
                              displayTagName(tag),
                              style: AppTextStyles.size10
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                      )),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    card.title,
                    style: AppTextStyles.size16
                        .copyWith(fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (card.location.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s8),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: AppControlSizes.s14, color: AppColors.textTertiary),
                        const SizedBox(width: AppSpacing.s4),
                        Expanded(
                          child: Text(
                            card.location,
                            style: AppTextStyles.size12
                                .copyWith(color: AppColors.textTertiary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
