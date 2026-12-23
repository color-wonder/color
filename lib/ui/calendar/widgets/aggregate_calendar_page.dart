import 'dart:async';

import 'package:flutter/material.dart';

import 'package:color/domain/models/calendar_model.dart';
import 'package:color/domain/models/mood_models.dart';
import 'package:color/domain/models/summary_record.dart';
import 'package:color/ui/calendar/view_models/aggregate_calendar_viewmodel.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_month_calendar.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/core/widgets/back_button.dart';
import 'package:color/ui/summary/summary_detail_page.dart';
import 'package:color/ui/summary/summary_rule_name.dart';
import 'package:color/ui/timeline/widgets/timeline_card_detail_screen.dart';
import 'package:color/utils/day_boundary.dart';
import 'package:color/utils/user_storage.dart';

/// Full-screen aggregate calendar that merges cards, todos, mood diary entries
/// and summaries. Opened from the timeline side panel.
class AggregateCalendarPage extends StatefulWidget {
  const AggregateCalendarPage({
    super.key,
    this.viewModel,
    this.onOpenTodoDay,
    this.onOpenMoodDay,
  });

  final AggregateCalendarViewModel? viewModel;
  final void Function(DateTime day)? onOpenTodoDay;
  final void Function(String dayKey)? onOpenMoodDay;

  @override
  State<AggregateCalendarPage> createState() => _AggregateCalendarPageState();
}

class _AggregateCalendarPageState extends State<AggregateCalendarPage> {
  late final AggregateCalendarViewModel _vm;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _vm = widget.viewModel ?? AggregateCalendarViewModel();
    DayBoundary.notifier.addListener(_handleDayBoundaryChanged);
    unawaited(_vm.reload());
  }

  @override
  void dispose() {
    DayBoundary.notifier.removeListener(_handleDayBoundaryChanged);
    if (_ownsViewModel) _vm.dispose();
    super.dispose();
  }

  void _handleDayBoundaryChanged() {
    unawaited(_vm.reload());
  }

  Future<void> _reloadAfterReturning(Future<void> route) async {
    await route;
    if (mounted) unawaited(_vm.reload());
  }

  List<Widget> _dayMarkers(AggregateCalendarViewModel vm, DateTime day) {
    final dots = <Widget>[];
    if (vm.cardsOn(day).isNotEmpty) {
      dots.add(AppCalendarDot(color: AppColors.primary));
    }
    if (vm.hasTodoOn(day)) {
      dots.add(AppCalendarDot(color: AppColors.warning));
    }
    if (vm.moodsOn(day).isNotEmpty) {
      dots.add(AppCalendarDot(color: AppColors.success));
    }
    if (vm.summariesOn(day).isNotEmpty) {
      dots.add(AppCalendarDot(color: AppColors.accentPurple));
    }
    return dots;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          l10n.calendar,
          style: AppTextStyles.weightBold
              .copyWith(color: AppColors.textPrimary),
        ),
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        elevation: 0,
        leading: const AppBackButton(),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final vm = _vm;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  AppSpacing.s4,
                  AppSpacing.s16,
                  AppSpacing.s8,
                ),
                child: AppSurface(
                  padding: const EdgeInsets.all(AppSpacing.s12),
                  radius: AppRadius.xlAll,
                  color: AppColors.cardBackground,
                  border: Border.all(color: AppColors.border),
                  child: Column(
                    children: [
                      AppMonthCalendar(
                        month: vm.focusedMonth,
                        selectedDay: vm.selectedDay,
                        today: vm.today,
                        onSelectDay: vm.selectDay,
                        onPreviousMonth: vm.previousMonth,
                        onNextMonth: vm.nextMonth,
                        onToday: vm.goToday,
                        showTodayButton: true,
                        dayKeyPrefix: 'aggregate_calendar_day',
                        dayMarkersBuilder: (day) => _dayMarkers(vm, day),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Wrap(
                        spacing: AppSpacing.s12,
                        runSpacing: AppSpacing.s4,
                        alignment: WrapAlignment.center,
                        children: [
                          _LegendItem(
                            color: AppColors.primary,
                            label: l10n.sidePanelAllCards,
                          ),
                          _LegendItem(
                            color: AppColors.warning,
                            label: l10n.bottomNavTodo,
                          ),
                          _LegendItem(
                            color: AppColors.success,
                            label: l10n.moodDiary,
                          ),
                          _LegendItem(
                            color: AppColors.accentPurple,
                            label: l10n.bottomNavSummary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(child: _buildDayList(vm)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDayList(AggregateCalendarViewModel vm) {
    final l10n = UserStorage.l10n;
    final day = vm.selectedDay;
    final cards = vm.cardsOn(day);
    final todos = vm.todosOn(day);
    final moods = vm.moodsOn(day);
    final summaries = vm.summariesOn(day);
    final hasAnything = cards.isNotEmpty ||
        todos.isNotEmpty ||
        moods.isNotEmpty ||
        summaries.isNotEmpty;
    if (!hasAnything) {
      return Center(
        child: Text(
          l10n.calendarNoRecords,
          style: AppTextStyles.size14.copyWith(color: AppColors.textSecondary),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s4,
        AppSpacing.s16,
        AppSpacing.s24,
      ),
      children: [
        if (cards.isNotEmpty)
          ..._section(
            l10n.sidePanelAllCards,
            AppColors.primary,
            [for (final card in cards) _buildCardTile(card)],
          ),
        if (todos.isNotEmpty)
          ..._section(
            l10n.bottomNavTodo,
            AppColors.warning,
            [
              for (final entry in todos)
                _buildTodoTile(entry, day),
            ],
          ),
        if (moods.isNotEmpty)
          ..._section(
            l10n.moodDiary,
            AppColors.success,
            [for (final record in moods) _buildMoodTile(record)],
          ),
        if (summaries.isNotEmpty)
          ..._section(
            l10n.bottomNavSummary,
            AppColors.accentPurple,
            [for (final record in summaries) _buildSummaryTile(record)],
          ),
      ],
    );
  }

  List<Widget> _section(String label, Color color, List<Widget> tiles) {
    return [
      Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.s8,
          bottom: AppSpacing.s6,
        ),
        child: Row(
          children: [
            Container(
              width: AppSpacing.s8,
              height: AppSpacing.s8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.s6),
            Text(
              label,
              style: AppTextStyles.size13.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
      for (final tile in tiles)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s8),
          child: tile,
        ),
    ];
  }

  Widget _buildCardTile(CalendarCard card) {
    final title =
        card.title.isEmpty ? UserStorage.l10n.untitledCard : card.title;
    return AppSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s10,
      ),
      radius: AppRadius.lgAll,
      color: AppColors.cardBackground,
      border: Border.all(color: AppColors.border),
      onTap: () {
        unawaited(
          _reloadAfterReturning(
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => TimelineCardDetailScreen(cardId: card.id),
              ),
            ),
          ),
        );
      },
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.size14.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right,
            size: AppControlSizes.s18,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    );
  }

  Widget _buildTodoTile(AggregateTodoEntry entry, DateTime day) {
    return AppSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s10,
      ),
      radius: AppRadius.lgAll,
      color: AppColors.cardBackground,
      border: Border.all(color: AppColors.border),
      onTap: () {
        Navigator.of(context).pop();
        widget.onOpenTodoDay?.call(day);
      },
      child: Row(
        children: [
          Icon(
            entry.completed
                ? Icons.check_circle_outline_rounded
                : Icons.radio_button_unchecked_rounded,
            size: AppControlSizes.s18,
            color: entry.completed
                ? AppColors.success
                : AppColors.textTertiary,
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(
              entry.item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.size14.copyWith(
                color: AppColors.textPrimary,
                decoration:
                    entry.completed ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodTile(MoodRecord record) {
    final content = record.content.trim();
    return AppSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s10,
      ),
      radius: AppRadius.lgAll,
      color: AppColors.cardBackground,
      border: Border.all(color: AppColors.border),
      onTap: () {
        Navigator.of(context).pop();
        widget.onOpenMoodDay?.call(record.dayKey);
      },
      child: Row(
        children: [
          Text(record.emoji, style: AppTextStyles.size18),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.size14.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (content.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.size12.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryTile(SummaryRecord record) {
    final l = UserStorage.l10n;
    final ruleName =
        localizedSummaryRuleName(l, record.ruleId, record.ruleName);
    final title = record.title.isEmpty ? ruleName : record.title;
    return AppSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s10,
      ),
      radius: AppRadius.lgAll,
      color: AppColors.cardBackground,
      border: Border.all(color: AppColors.border),
      onTap: () {
        unawaited(
          _reloadAfterReturning(
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SummaryDetailPage(record: record),
              ),
            ),
          ),
        );
      },
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.size14.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  ruleName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.size12.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            size: AppControlSizes.s18,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppCalendarDot(color: color),
        const SizedBox(width: AppSpacing.s2),
        Text(
          label,
          style: AppTextStyles.size11.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
