import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/data/services/todo_action_service.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/l10n/app_localizations_ext.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_button.dart';
import 'package:color/ui/core/widgets/app_feedback.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/settings/widgets/day_start_settings_tile.dart';
import 'package:color/ui/todo/goal_detail_page.dart';
import 'package:color/ui/todo/todo_formatters.dart';
import 'package:color/ui/todo/todo_viewmodel.dart';
import 'package:color/ui/todo/widgets/todo_calendar.dart';
import 'package:color/ui/todo/widgets/todo_calendar_jump_sheet.dart';
import 'package:color/ui/todo/widgets/todo_editor_sheet.dart';
import 'package:color/ui/todo/widgets/todo_goal_tile.dart';
import 'package:color/ui/todo/widgets/todo_item_tile.dart';
import 'package:color/utils/day_boundary.dart';
import 'package:color/utils/durations.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';

/// Main "待办" tab: calendar, daily/weekly checklists and long-term goals.
class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key, required this.viewModel});

  final TodoViewModel viewModel;

  @override
  State<TodoScreen> createState() => TodoScreenState();
}

enum _TodoStatusFilter { all, pending, done }

class TodoScreenState extends State<TodoScreen> {
  bool _calendarExpanded = true;
  bool _showArchived = false;
  _TodoStatusFilter _statusFilter = _TodoStatusFilter.all;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  TodoViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    DayBoundary.notifier.addListener(_handleDayBoundaryChanged);
  }

  @override
  void dispose() {
    DayBoundary.notifier.removeListener(_handleDayBoundaryChanged);
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilter =>
      _query.trim().isNotEmpty || _statusFilter != _TodoStatusFilter.all;

  bool _matchesQuery(TodoItem item) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return true;
    return item.title.toLowerCase().contains(query) ||
        item.description.toLowerCase().contains(query) ||
        item.note.toLowerCase().contains(query);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  void _handleDayBoundaryChanged() {
    if (!mounted) return;
    _vm.goToToday();
  }

  /// Handles taps and action buttons from todo/goal notifications routed by
  /// the main shell (see [TodoActionService]).
  Future<void> handleIntent(TodoNotificationIntent intent) async {    if (!mounted) return;
    final l10n = UserStorage.l10n;
    final repo = TodoRepository.instance;
    if (intent.kind == TodoNotificationTargetKind.item) {
      final item = await repo.getItem(intent.id);
      if (item == null) {
        if (mounted) ToastHelper.showInfo(context, l10n.todoOpenItemFailed);
        return;
      }
      if (intent.action == TodoNotificationAction.snooze) {
        await repo.snoozeItem(
          item.id,
          DateTime.now().add(AppDurations.min10),
        );
        return;
      }
      if (intent.action == TodoNotificationAction.complete) {
        await repo.setItemCompleted(item.id, true);
        _focusItem(item);
        if (!mounted) return;
        ToastHelper.showSuccess(context, l10n.todoItemDoneToast(item.title));
        return;
      }
      _focusItem(item);
      if (!mounted) return;
      await showTodoItemEditor(context, item: item, initialKind: item.kind);
      return;
    }

    final goal = await repo.getGoal(intent.id);
    if (goal == null) {
      if (mounted) ToastHelper.showInfo(context, l10n.todoOpenGoalFailed);
      return;
    }
    if (intent.action == TodoNotificationAction.snooze) {
      await repo.snoozeGoal(goal.id, DateTime.now().add(AppDurations.min10));
      return;
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GoalDetailPage(goalId: goal.id),
      ),
    );
  }

  void _focusItem(TodoItem item) {
    _vm.setSegment(
      item.kind == TodoKind.weekly ? TodoSegment.weekly : TodoSegment.daily,
    );
    if (!item.longTerm) {
      _vm.selectDate(item.startDate);
    } else {
      _vm.goToToday();
    }
  }

  /// Selects [date] in the daily / weekly list (used from the aggregate
  /// calendar).
  void showDate(DateTime date) {
    if (_vm.segment == TodoSegment.goals) {
      _vm.setSegment(TodoSegment.daily);
    }
    _vm.selectDate(date);
  }

  Future<void> _addPressed() async {
    if (_vm.segment == TodoSegment.goals) {
      await showTodoGoalEditor(context);
      return;
    }
    final kind = _vm.segment == TodoSegment.weekly
        ? TodoKind.weekly
        : TodoKind.daily;
    await showTodoItemEditor(
      context,
      initialKind: kind,
      initialDate: _vm.selectedDate,
    );
  }

  Future<void> _openCalendarJump() async {
    final result = await showTodoCalendarJumpSheet(
      context,
      initialMonth: _vm.focusedMonth,
      today: _vm.today,
      selectedDate: _vm.selectedDate,
      dayMarkersOn: _vm.dayMarkersOn,
    );
    if (result == null || !mounted) return;
    if (result.goToday) {
      _vm.goToToday();
    } else if (result.month != null) {
      _vm.setFocusedMonth(result.month!);
    } else if (result.date != null) {
      _vm.selectDate(result.date!);
    }
  }

  Future<void> _editItem(TodoItem item) async {
    await showTodoItemEditor(context, item: item, initialKind: item.kind);
  }

  Future<void> _toggleItem(TodoItem item, bool done) async {
    await _vm.toggleItemDone(item, completed: !done);
  }

  Future<void> _openGoal(TodoGoal goal) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GoalDetailPage(goalId: goal.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final l10n = UserStorage.l10n;
          if (_vm.loading && _vm.items.isEmpty && _vm.goals.isEmpty) {
            return Column(
              children: [
                _buildHeader(context, l10n),
                _buildSegments(l10n),
                const Expanded(
                  child: Center(child: AppLoading()),
                ),
              ],
            );
          }
          final showArchiveView =
              _showArchived && _vm.segment != TodoSegment.goals;
          return Column(
            children: [
              _buildHeader(context, l10n),
              _buildSegments(l10n),
              if (_vm.segment != TodoSegment.goals)
                _buildFilterBar(l10n, showArchiveView: showArchiveView),
              Expanded(
                child: ListView(
                  key: const PageStorageKey<String>('todo_list'),
                  padding: const EdgeInsets.only(
                    top: AppSpacing.s4,
                    bottom: AppSpacing.s160,
                  ),
                  children: showArchiveView
                      ? _buildArchivedContent(l10n)
                      : _buildContent(context, l10n),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizationsExt l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s12,
        AppSpacing.s12,
        AppSpacing.s4,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.bottomNavTodo,
                  style: AppTextStyles.size24.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                ValueListenableBuilder<int>(
                  valueListenable: DayBoundary.notifier,
                  builder: (context, minutes, _) {
                    return Text(
                      '${l10n.dayStartSettingTitle} '
                      '${LogicalDay.formatMinutes(minutes)}',
                      key: const ValueKey<String>('todo_day_start_label'),
                      style: AppTextStyles.size12.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          IconButton(
            key: const ValueKey<String>('todo_open_day_start'),
            tooltip: l10n.dayStartSettingTitle,
            onPressed: () => openDayStartPicker(context),
            icon: Icon(
              Icons.schedule_outlined,
              size: AppControlSizes.iconMd,
              color: AppColors.textSecondary,
            ),
          ),
          IconButton(
            key: const ValueKey<String>('todo_header_add'),
            tooltip: _vm.segment == TodoSegment.goals
                ? l10n.todoAddGoal
                : l10n.todoAddItem,
            onPressed: _addPressed,
            icon: Icon(
              Icons.add,
              size: AppControlSizes.iconLg,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegments(AppLocalizationsExt l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s4,
        AppSpacing.s20,
        AppSpacing.s4,
      ),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          AppChip(
            key: const ValueKey<String>('todo_segment_daily'),
            label: l10n.todoSegmentDaily,
            selected: _vm.segment == TodoSegment.daily,
            onSelected: (_) => _vm.setSegment(TodoSegment.daily),
          ),
          AppChip(
            key: const ValueKey<String>('todo_segment_weekly'),
            label: l10n.todoSegmentWeekly,
            selected: _vm.segment == TodoSegment.weekly,
            onSelected: (_) => _vm.setSegment(TodoSegment.weekly),
          ),
          AppChip(
            key: const ValueKey<String>('todo_segment_goals'),
            label: l10n.todoSegmentGoals,
            selected: _vm.segment == TodoSegment.goals,
            onSelected: (_) => _vm.setSegment(TodoSegment.goals),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(
    AppLocalizationsExt l10n, {
    required bool showArchiveView,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s2,
        AppSpacing.s20,
        AppSpacing.s4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!showArchiveView) ...[
            TextField(
              key: const ValueKey<String>('todo_search_field'),
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              style: AppTextStyles.size14
                  .copyWith(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: l10n.todoSearchHint,
                hintStyle:
                    AppTextStyles.size14.copyWith(color: AppColors.textTertiary),
                prefixIcon: Icon(
                  Icons.search,
                  size: AppControlSizes.iconMd,
                  color: AppColors.textTertiary,
                ),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        key: const ValueKey<String>('todo_search_clear'),
                        icon: Icon(
                          Icons.close_rounded,
                          size: AppControlSizes.s18,
                          color: AppColors.textTertiary,
                        ),
                        onPressed: _clearSearch,
                      ),
                filled: true,
                fillColor: AppColors.cardBackground,
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: AppSpacing.s10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.s14),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.s14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s6),
          ],
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (!showArchiveView) ...[
                AppChip(
                  key: const ValueKey<String>('todo_filter_all'),
                  label: l10n.todoFilterAll,
                  selected: _statusFilter == _TodoStatusFilter.all,
                  onSelected: (_) =>
                      setState(() => _statusFilter = _TodoStatusFilter.all),
                ),
                AppChip(
                  key: const ValueKey<String>('todo_filter_pending'),
                  label: l10n.todoFilterPending,
                  selected: _statusFilter == _TodoStatusFilter.pending,
                  onSelected: (_) =>
                      setState(() => _statusFilter = _TodoStatusFilter.pending),
                ),
                AppChip(
                  key: const ValueKey<String>('todo_filter_done'),
                  label: l10n.todoFilterDone,
                  selected: _statusFilter == _TodoStatusFilter.done,
                  onSelected: (_) =>
                      setState(() => _statusFilter = _TodoStatusFilter.done),
                ),
              ],
              AppChip(
                key: const ValueKey<String>('todo_archive_toggle'),
                label: l10n.todoArchiveView,
                selected: _showArchived,
                onSelected: (_) =>
                    setState(() => _showArchived = !_showArchived),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<TodoItem> _applyFilter(List<TodoItem> items, {required bool done}) {
    if (_statusFilter == _TodoStatusFilter.done && !done) {
      return const <TodoItem>[];
    }
    if (_statusFilter == _TodoStatusFilter.pending && done) {
      return const <TodoItem>[];
    }
    if (_query.trim().isEmpty) return items;
    return items.where(_matchesQuery).toList();
  }

  List<Widget> _buildContent(
    BuildContext context,
    AppLocalizationsExt l10n,
  ) {
    switch (_vm.segment) {
      case TodoSegment.daily:
        return _buildDailyContent(context, l10n);
      case TodoSegment.weekly:
        return _buildWeeklyContent(context, l10n);
      case TodoSegment.goals:
        return _buildGoalsContent(l10n);
    }
  }

  Widget _buildCalendar(AppLocalizationsExt l10n) {
    return TodoCalendar(
      key: const ValueKey<String>('todo_calendar'),
      focusedMonth: _vm.focusedMonth,
      selectedDate: _vm.selectedDate,
      today: _vm.today,
      expanded: _calendarExpanded,
      onToggleExpanded: () =>
          setState(() => _calendarExpanded = !_calendarExpanded),
      onPreviousMonth: () => _vm.setFocusedMonth(
        DateTime(_vm.focusedMonth.year, _vm.focusedMonth.month - 1),
      ),
      onNextMonth: () => _vm.setFocusedMonth(
        DateTime(_vm.focusedMonth.year, _vm.focusedMonth.month + 1),
      ),
      onSelectDate: _vm.selectDate,
      onBackToToday: _vm.goToToday,
      onMonthLabelTap: _openCalendarJump,
      dayMarkersOn: _vm.dayMarkersOn,
    );
  }

  List<Widget> _buildDailyContent(
    BuildContext context,
    AppLocalizationsExt l10n,
  ) {
    final locale = l10n.localeName;
    final children = <Widget>[_buildCalendar(l10n)];
    if (!_vm.isSelectedToday) {
      final date = DateFormat.MMMEd(locale).format(_vm.selectedDate);
      final isFuture = _vm.isSelectedFuture;
      children.add(
        _ReadOnlyNotice(
          text: isFuture ? '$date · ${l10n.todoFutureNoComplete}' : date,
          icon: isFuture ? Icons.lock_outline : Icons.event_outlined,
        ),
      );
    }
    final sections = _vm.dailySections();
    final pending = _applyFilter(sections.pending, done: false);
    final completed = _applyFilter(sections.completed, done: true);
    if (pending.isNotEmpty) {
      if (_hasActiveFilter) {
        for (final item in pending) {
          children.add(_buildItemTile(item, l10n, locale, done: false));
        }
      } else {
        children.add(
          _buildReorderablePending(pending, l10n, locale),
        );
      }
    }
    if (completed.isNotEmpty) {
      children.add(_SectionLabel(text: l10n.todoCompletedSection));
      for (final item in completed) {
        children.add(_buildItemTile(item, l10n, locale, done: true));
      }
    }
    if (pending.isEmpty && completed.isEmpty) {
      final hasAny =
          sections.pending.isNotEmpty || sections.completed.isNotEmpty;
      children.add(
        _emptyState(
          message: hasAny ? l10n.todoSearchEmpty : l10n.todoEmptyDaily,
          icon: Icons.checklist_outlined,
        ),
      );
    }
    children.add(
      _buildListAddButton(
        label: l10n.todoListAddForDay,
        key: const ValueKey<String>('todo_list_add_button'),
      ),
    );
    return children;
  }

  List<Widget> _buildWeeklyContent(
    BuildContext context,
    AppLocalizationsExt l10n,
  ) {
    final locale = l10n.localeName;
    final children = <Widget>[_buildCalendar(l10n)];
    final weekStart = _vm.selectedWeekStart;
    final weekEnd = LogicalDay.addDays(weekStart, 6);
    final range = '${DateFormat.MMMd(locale).format(weekStart)} – '
        '${DateFormat.MMMd(locale).format(weekEnd)}';
    if (_vm.isSelectedWeekCurrent) {
      children.add(_ReadOnlyNotice(text: '${l10n.todoThisWeek} · $range'));
    } else if (_vm.isSelectedWeekFuture) {
      children.add(
        _ReadOnlyNotice(
          text: '$range · ${l10n.todoFutureNoComplete}',
          icon: Icons.lock_outline,
        ),
      );
    } else {
      children.add(
        _ReadOnlyNotice(text: range, icon: Icons.event_outlined),
      );
    }
    final sections = _vm.weeklySections();
    final pending = _applyFilter(sections.pending, done: false);
    final completed = _applyFilter(sections.completed, done: true);
    if (pending.isNotEmpty) {
      if (_hasActiveFilter) {
        for (final item in pending) {
          children.add(_buildItemTile(item, l10n, locale, done: false));
        }
      } else {
        children.add(
          _buildReorderablePending(pending, l10n, locale),
        );
      }
    }
    if (completed.isNotEmpty) {
      children.add(_SectionLabel(text: l10n.todoCompletedSection));
      for (final item in completed) {
        children.add(_buildItemTile(item, l10n, locale, done: true));
      }
    }
    if (pending.isEmpty && completed.isEmpty) {
      final hasAny =
          sections.pending.isNotEmpty || sections.completed.isNotEmpty;
      children.add(
        _emptyState(
          message: hasAny ? l10n.todoSearchEmpty : l10n.todoEmptyWeekly,
          icon: Icons.event_repeat_outlined,
        ),
      );
    }
    children.add(
      _buildListAddButton(
        label: l10n.todoListAddForWeek,
        key: const ValueKey<String>('todo_list_add_button'),
      ),
    );
    return children;
  }


  /// Pending items of the selected day/week: long-press to drag-sort, order
  /// is persisted through [TodoViewModel.reorderPending].
  Widget _buildReorderablePending(
    List<TodoItem> pending,
    AppLocalizationsExt l10n,
    String locale,
  ) {
    return ReorderableListView.builder(
      key: const ValueKey<String>('todo_pending_reorderable'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: pending.length,
      onReorder: (oldIndex, newIndex) {
        if (newIndex > oldIndex) newIndex -= 1;
        if (oldIndex == newIndex) return;
        final reordered = List<TodoItem>.from(pending);
        final moved = reordered.removeAt(oldIndex);
        reordered.insert(newIndex, moved);
        _vm.reorderPending(reordered);
      },
      itemBuilder: (context, index) {
        final item = pending[index];
        return ReorderableDelayedDragStartListener(
          key: ValueKey<String>('todo_reorder_${item.id}'),
          index: index,
          child: _buildItemTile(item, l10n, locale, done: false),
        );
      },
    );
  }

  List<Widget> _buildArchivedContent(AppLocalizationsExt l10n) {
    final archived = _vm.archivedItems;
    if (archived.isEmpty) {
      return [
        _emptyState(
          message: l10n.todoArchiveEmpty,
          icon: Icons.archive_outlined,
        ),
        _buildListAddButton(
          label: l10n.todoListAddForDay,
          key: const ValueKey<String>('todo_list_add_button'),
        ),
      ];
    }
    final visible = archived.where(_matchesQuery).toList();
    if (visible.isEmpty) {
      return [
        _emptyState(
          message: l10n.todoSearchEmpty,
          icon: Icons.archive_outlined,
        ),
        _buildListAddButton(
          label: l10n.todoListAddForDay,
          key: const ValueKey<String>('todo_list_add_button'),
        ),
      ];
    }
    final locale = l10n.localeName;
    return [
      for (final item in visible)
        _buildItemTile(item, l10n, locale, done: false),
      _buildListAddButton(
        label: l10n.todoListAddForDay,
        key: const ValueKey<String>('todo_list_add_button'),
      ),
    ];
  }

  List<Widget> _buildGoalsContent(AppLocalizationsExt l10n) {
    final children = <Widget>[];
    final active = _vm.activeGoals;
    final inactive = _vm.inactiveGoals;
    for (final goal in active) {
      children.add(_buildGoalTile(goal));
    }
    for (final goal in inactive) {
      children.add(_buildGoalTile(goal));
    }
    if (active.isEmpty && inactive.isEmpty) {
      children.add(
        _emptyState(
          message: l10n.todoEmptyGoals,
          icon: Icons.flag_outlined,
          actionLabel: l10n.todoAddGoal,
          onAction: _addPressed,
        ),
      );
    }
    return children;
  }

  Widget _buildItemTile(
    TodoItem item,
    AppLocalizationsExt l10n,
    String locale, {
    required bool done,
  }) {
    return TodoItemTile(
      key: ValueKey<String>('todo_item_${item.id}'),
      item: item,
      done: done,
      canToggle: _vm.canToggleSelected,
      description: item.description.trim(),
      subtitle: _itemSubtitle(item, l10n, locale),
      onTap: () => _editItem(item),
      onToggle: () => _toggleItem(item, done),
    );
  }

  Widget _buildGoalTile(TodoGoal goal) {
    return TodoGoalTile(
      key: ValueKey<String>('todo_goal_${goal.id}'),
      goal: goal,
      onTap: () => _openGoal(goal),
    );
  }

  String _itemSubtitle(
    TodoItem item,
    AppLocalizationsExt l10n,
    String locale,
  ) {
    final parts = <String>[];
    if (item.kind == TodoKind.weekly && item.longTerm) {
      parts.add(
        l10n.todoWeeklyEveryLabel(
          todoWeekdayShortLabel(l10n, item.startWeekday),
        ),
      );
    }
    if (item.note.trim().isNotEmpty) parts.add(item.note.trim());
    if (item.reminder.enabled) {
      parts.add(formatTodoReminderSummary(item.reminder, l10n));
    }
    return parts.join(' · ');
  }

  Widget _buildListAddButton({
    required String label,
    required Key key,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s4,
        AppSpacing.s16,
        AppSpacing.s16,
      ),
      child: AppSurface(
        key: key,
        onTap: _addPressed,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
        radius: AppRadius.lgAll,
        color: AppColors.iconBgLight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add,
              size: AppControlSizes.iconSm,
              color: AppColors.primary,
            ),
            const SizedBox(width: AppSpacing.s6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextStyles.size14.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState({
    required String message,
    required IconData icon,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return AppEmptyState(
      message: message,
      icon: icon,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s24,
        vertical: AppSpacing.s32,
      ),
      action: actionLabel == null || onAction == null
          ? null
          : AppButton(
              label: actionLabel,
              icon: Icons.add,
              variant: AppButtonVariant.outline,
              onPressed: onAction,
            ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s8,
        AppSpacing.s20,
        AppSpacing.s6,
      ),
      child: Text(
        text,
        style: AppTextStyles.size13.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _ReadOnlyNotice extends StatelessWidget {
  const _ReadOnlyNotice({
    required this.text,
    this.icon = Icons.lock_outline,
  });

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s2,
        AppSpacing.s20,
        AppSpacing.s8,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: AppControlSizes.s14,
            color: AppColors.textTertiary,
          ),
          const SizedBox(width: AppSpacing.s6),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.size12.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
