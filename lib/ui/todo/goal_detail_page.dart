import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:color/data/services/goal_follow_up_service.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/l10n/app_localizations_ext.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_button.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/widgets/app_feedback.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/core/widgets/back_button.dart';
import 'package:color/ui/quick_note/quick_note_editor_page.dart';
import 'package:color/ui/timeline/widgets/timeline_card_detail_screen.dart';
import 'package:color/ui/todo/goal_detail_viewmodel.dart';
import 'package:color/ui/todo/todo_formatters.dart';
import 'package:color/ui/todo/widgets/goal_progress_sheet.dart';
import 'package:color/ui/todo/widgets/todo_editor_sheet.dart';
import 'package:color/utils/goal_progress.dart';
import 'package:color/utils/formatters.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';

/// Full-screen detail for one long-term goal and its follow-up card stream.
class GoalDetailPage extends StatefulWidget {
  const GoalDetailPage({super.key, required this.goalId});

  final int goalId;

  @override
  State<GoalDetailPage> createState() => _GoalDetailPageState();
}

class _GoalDetailPageState extends State<GoalDetailPage> {
  late final GoalDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GoalDetailViewModel(goalId: widget.goalId);
    _viewModel.load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openEditor() async {
    final goal = _viewModel.goal;
    if (goal == null) return;
    await showTodoGoalEditor(context, goal: goal);
    if (mounted) await _viewModel.load();
  }

  Future<void> _openComposer() async {
    final l10n = UserStorage.l10n;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * 0.92,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.s24),
            ),
            child: QuickNoteEditorPage(
              titleOverride: l10n.todoGoalLogProgress,
              hintTextOverride: l10n.todoGoalFollowUpHint,
              onSubmit: (submission) async {
                await GoalFollowUpService.instance.saveFollowUp(
                  goalId: widget.goalId,
                  markdown: submission.markdown,
                  richJson: submission.richJson,
                  images: submission.images,
                  imageOriginalFilenames: submission.imageOriginalFilenames,
                  videos: submission.videos,
                  videoOriginalFilenames: submission.videoOriginalFilenames,
                );
              },
            ),
          ),
        );
      },
    );
    if (saved == true && mounted) {
      await _viewModel.load();
      if (mounted) {
        ToastHelper.showSuccess(context, l10n.todoGoalFollowUpSaved);
      }
    }
  }

  Future<void> _openFollowUp(GoalFollowUpEntry entry) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TimelineCardDetailScreen(cardId: entry.card.factId),
      ),
    );
    if (mounted) await _viewModel.load();
  }

  Future<void> _deleteFollowUp(GoalFollowUpEntry entry) async {
    final l10n = UserStorage.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.todoDeleteFollowUpTitle,
      message: l10n.todoDeleteFollowUpMessage,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    try {
      await _viewModel.deleteFollowUp(entry.card.factId);
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(context, l10n.operationFailed('$e'));
      }
    }
  }

  Future<void> _deleteGoal() async {
    final l10n = UserStorage.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.todoDeleteGoalTitle,
      message: l10n.todoDeleteGoalMessage,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    try {
      await _viewModel.deleteGoal();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(context, l10n.operationFailed('$e'));
      }
    }
  }

  Future<void> _setStatus(TodoGoalStatus status) async {
    try {
      await _viewModel.setStatus(status);
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.operationFailed('$e'),
        );
      }
    }
  }

  Future<void> _editProgress() async {
    final goal = _viewModel.goal;
    if (goal == null) return;
    final update = await showGoalProgressSheet(context, goal: goal);
    if (update == null || !mounted) return;
    try {
      await _viewModel.setManualProgress(update.progress);
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.operationFailed('$e'),
        );
      }
    }
  }

  Future<void> _addMilestone() async {
    final title = await showGoalMilestoneSheet(context);
    final goal = _viewModel.goal;
    if (title == null || title.isEmpty || goal == null || !mounted) return;
    final milestone = GoalMilestone(
      id: 'm${DateTime.now().microsecondsSinceEpoch}',
      title: title,
    );
    try {
      await _viewModel.saveMilestones([...goal.milestones, milestone]);
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.operationFailed('$e'),
        );
      }
    }
  }

  Future<void> _toggleMilestone(GoalMilestone milestone, bool done) async {
    final goal = _viewModel.goal;
    if (goal == null) return;
    try {
      await _viewModel.saveMilestones([
        for (final item in goal.milestones)
          item.id == milestone.id ? item.copyWith(done: done) : item,
      ]);
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.operationFailed('$e'),
        );
      }
    }
  }

  Future<void> _deleteMilestone(GoalMilestone milestone) async {
    final goal = _viewModel.goal;
    if (goal == null) return;
    try {
      await _viewModel.saveMilestones([
        for (final item in goal.milestones)
          if (item.id != milestone.id) item,
      ]);
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.operationFailed('$e'),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final goal = _viewModel.goal;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            surfaceTintColor: AppColors.background,
            elevation: 0,
            leading: const AppBackButton(),
            title: Text(l10n.todoGoalDetailTitle),
            actions: [
              IconButton(
                key: const ValueKey<String>('goal_detail_edit'),
                tooltip: l10n.todoEditGoal,
                onPressed: goal == null ? null : _openEditor,
                icon: Icon(
                  Icons.edit_outlined,
                  size: AppControlSizes.iconMd,
                  color: AppColors.textPrimary,
                ),
              ),
              IconButton(
                key: const ValueKey<String>('goal_detail_delete'),
                tooltip: l10n.delete,
                onPressed: goal == null ? null : _deleteGoal,
                icon: Icon(
                  Icons.delete_outline,
                  size: AppControlSizes.iconMd,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
          body: goal == null
              ? (_viewModel.loading
                  ? const Center(child: AppLoading())
                  : AppEmptyState(
                      message: l10n.todoOpenGoalFailed,
                      icon: Icons.flag_outlined,
                    ))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    AppSpacing.s8,
                    AppSpacing.s16,
                    AppSpacing.s32,
                  ),
                  children: [
                    _GoalHeaderCard(
                      goal: goal,
                      onSetStatus: _setStatus,
                      onEditProgress: _editProgress,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _GoalMilestonesCard(
                      goal: goal,
                      onAdd: _addMilestone,
                      onToggle: _toggleMilestone,
                      onDelete: _deleteMilestone,
                    ),
                    const SizedBox(height: AppSpacing.s20),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.todoFollowUpSection,
                            style: AppTextStyles.sectionTitle,
                          ),
                        ),
                        Text(
                          l10n.todoGoalFollowUpsCount(
                            _viewModel.entries.length,
                          ),
                          style: AppTextStyles.size12.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s10),
                    if (_viewModel.loading && _viewModel.entries.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.s32),
                        child: Center(child: AppLoading()),
                      )
                    else if (_viewModel.entries.isEmpty)
                      AppEmptyState(
                        message: l10n.todoGoalFollowUpEmpty,
                        icon: Icons.article_outlined,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.s32,
                        ),
                      )
                    else
                      for (final entry in _viewModel.entries)
                        _FollowUpCard(
                          entry: entry,
                          onTap: () => _openFollowUp(entry),
                          onDelete: () => _deleteFollowUp(entry),
                        ),
                  ],
                ),
          bottomNavigationBar: goal == null
              ? null
              : SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s20,
                      AppSpacing.s8,
                      AppSpacing.s20,
                      AppSpacing.s16,
                    ),
                    child: AppButton(
                      key: const ValueKey<String>('goal_log_progress'),
                      label: l10n.todoGoalLogProgress,
                      icon: Icons.add,
                      expand: true,
                      onPressed: _openComposer,
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _GoalHeaderCard extends StatelessWidget {
  const _GoalHeaderCard({
    required this.goal,
    required this.onSetStatus,
    required this.onEditProgress,
  });

  final TodoGoal goal;
  final ValueChanged<TodoGoalStatus> onSetStatus;
  final VoidCallback onEditProgress;

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final locale = l10n.localeName;
    final colors = goalStatusColors(goal.status);
    String targetLabel = l10n.todoGoalTargetNone;
    if (goal.targetDateKey != null) {
      try {
        targetLabel =
            DateFormat.yMMMd(locale).format(LogicalDay.parseKey(goal.targetDateKey!));
      } catch (_) {
        targetLabel = goal.targetDateKey!;
      }
    }
    final reminder = goal.reminder.enabled
        ? formatTodoReminderSummary(goal.reminder, l10n)
        : l10n.todoNoReminder;
    final fraction = goalProgressFraction(goal, DateTime.now());
    final percent = fraction == null ? 0 : (fraction * 100).round();
    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.s16),
      radius: AppRadius.xlAll,
      color: AppColors.cardBackground,
      border: Border.all(color: AppColors.border),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  goal.title,
                  style: AppTextStyles.size20.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              AppSurface(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s8,
                  vertical: AppSpacing.s2,
                ),
                radius: AppRadius.pillAll,
                color: colors.background,
                child: Text(
                  goalStatusLabel(l10n, goal.status),
                  style: AppTextStyles.size11.copyWith(
                    color: colors.foreground,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          if (goal.description.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s10),
            Text(
              goal.description.trim(),
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s14),
          Row(
            children: [
              Expanded(
                child: Text(
                  goal.manualProgress == null
                      ? '${l10n.goalProgressTitle} · ${l10n.goalProgressAuto}'
                      : l10n.goalProgressTitle,
                  style: AppTextStyles.size13.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Text(
                l10n.goalProgressLabel(percent),
                style: AppTextStyles.size13.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                key: const ValueKey<String>('goal_progress_edit'),
                tooltip: l10n.goalProgressEdit,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: AppSpacing.s36,
                  height: AppSpacing.s36,
                ),
                icon: Icon(
                  Icons.tune_rounded,
                  size: AppControlSizes.iconSm,
                  color: AppColors.textSecondary,
                ),
                onPressed: onEditProgress,
              ),
            ],
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: fraction ?? 0,
              minHeight: AppSpacing.s6,
              backgroundColor: AppColors.border,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              Icon(
                Icons.flag_outlined,
                size: AppControlSizes.iconSm,
                color: AppColors.textTertiary,
              ),
              const SizedBox(width: AppSpacing.s6),
              Expanded(
                child: Text(
                  '${l10n.todoGoalTarget} · $targetLabel',
                  style: AppTextStyles.size13.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s6),
          Row(
            children: [
              Icon(
                Icons.notifications_none,
                size: AppControlSizes.iconSm,
                color: AppColors.textTertiary,
              ),
              const SizedBox(width: AppSpacing.s6),
              Expanded(
                child: Text(
                  reminder,
                  style: AppTextStyles.size13.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: _buildStatusActions(l10n),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildStatusActions(AppLocalizationsExt l10n) {
    switch (goal.status) {
      case TodoGoalStatus.active:
        return [
          _GoalActionChip(
            keyValue: 'goal_mark_achieved',
            label: l10n.todoGoalMarkAchieved,
            icon: Icons.check_circle_outline,
            highlighted: true,
            onTap: () => onSetStatus(TodoGoalStatus.achieved),
          ),
          _GoalActionChip(
            keyValue: 'goal_archive',
            label: l10n.todoGoalArchive,
            icon: Icons.archive_outlined,
            onTap: () => onSetStatus(TodoGoalStatus.archived),
          ),
        ];
      case TodoGoalStatus.achieved:
        return [
          _GoalActionChip(
            keyValue: 'goal_reopen',
            label: l10n.todoGoalReopen,
            icon: Icons.refresh,
            highlighted: true,
            onTap: () => onSetStatus(TodoGoalStatus.active),
          ),
          _GoalActionChip(
            keyValue: 'goal_archive',
            label: l10n.todoGoalArchive,
            icon: Icons.archive_outlined,
            onTap: () => onSetStatus(TodoGoalStatus.archived),
          ),
        ];
      case TodoGoalStatus.archived:
        return [
          _GoalActionChip(
            keyValue: 'goal_restore',
            label: l10n.todoGoalRestore,
            icon: Icons.unarchive_outlined,
            highlighted: true,
            onTap: () => onSetStatus(TodoGoalStatus.active),
          ),
        ];
    }
  }
}

class _GoalActionChip extends StatelessWidget {
  const _GoalActionChip({
    required this.keyValue,
    required this.label,
    required this.icon,
    required this.onTap,
    this.highlighted = false,
  });

  final String keyValue;
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final color = highlighted ? AppColors.primary : AppColors.textSecondary;
    return AppSurface(
      key: ValueKey<String>(keyValue),
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      radius: AppRadius.pillAll,
      color: highlighted ? AppColors.iconBgLight : AppColors.surfaceMuted,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppControlSizes.s14, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTextStyles.size13.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _FollowUpCard extends StatelessWidget {
  const _FollowUpCard({
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  final GoalFollowUpEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final card = entry.card;
    final createdSeconds = card.createdAt ?? card.timestamp;
    final createdLabel = formatDateTimeMinute(
      DateTime.fromMillisecondsSinceEpoch(createdSeconds * 1000),
    );
    final body = (card.fact ?? '').trim();
    final displayText = body.isNotEmpty ? body : (card.title ?? '').trim();
    return AppSurface(
      key: ValueKey<String>('goal_follow_up_${card.factId}'),
      margin: const EdgeInsets.only(bottom: AppSpacing.s10),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s14,
        AppSpacing.s10,
        AppSpacing.s10,
        AppSpacing.s14,
      ),
      radius: AppRadius.lgAll,
      color: AppColors.cardBackground,
      border: Border.all(color: AppColors.border),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.notes_outlined,
                size: AppControlSizes.iconSm,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.s6),
              Expanded(
                child: Text(
                  createdLabel,
                  style: AppTextStyles.size12.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
              IconButton(
                key: ValueKey<String>('goal_follow_up_delete_${card.factId}'),
                tooltip: l10n.delete,
                onPressed: onDelete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: AppControlSizes.s32,
                  minHeight: AppControlSizes.s32,
                ),
                icon: Icon(
                  Icons.delete_outline,
                  size: AppControlSizes.iconSm,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          if (displayText.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(
                right: AppSpacing.xs,
                top: AppSpacing.xs,
              ),
              child: Text(
                displayText,
                maxLines: 8,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}


class _GoalMilestonesCard extends StatelessWidget {
  const _GoalMilestonesCard({
    required this.goal,
    required this.onAdd,
    required this.onToggle,
    required this.onDelete,
  });

  final TodoGoal goal;
  final VoidCallback onAdd;
  final void Function(GoalMilestone milestone, bool done) onToggle;
  final ValueChanged<GoalMilestone> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return AppSurface(
      key: const ValueKey<String>('goal_milestones_card'),
      padding: const EdgeInsets.all(AppSpacing.s16),
      radius: AppRadius.xlAll,
      color: AppColors.cardBackground,
      border: Border.all(color: AppColors.border),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.goalMilestonesTitle,
                    style: AppTextStyles.sectionTitle),
              ),
              AppButton(
                key: const ValueKey<String>('goal_milestone_add'),
                label: l10n.goalMilestoneAdd,
                icon: Icons.add,
                variant: AppButtonVariant.text,
                onPressed: onAdd,
              ),
            ],
          ),
          if (goal.milestones.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s8),
              child: Text(
                l10n.goalMilestoneEmpty,
                style: AppTextStyles.size13.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            )
          else
            for (final milestone in goal.milestones)
              Row(
                key: ValueKey<String>('goal_milestone_${milestone.id}'),
                children: [
                  Checkbox(
                    key: ValueKey<String>('goal_milestone_check_${milestone.id}'),
                    value: milestone.done,
                    activeColor: AppColors.primary,
                    onChanged: (value) =>
                        onToggle(milestone, value ?? false),
                  ),
                  Expanded(
                    child: Text(
                      milestone.title,
                      style: AppTextStyles.size14.copyWith(
                        color: milestone.done
                            ? AppColors.textTertiary
                            : AppColors.textPrimary,
                        decoration: milestone.done
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                  ),
                  IconButton(
                    key: ValueKey<String>('goal_milestone_delete_${milestone.id}'),
                    tooltip: l10n.delete,
                    icon: Icon(
                      Icons.close_rounded,
                      size: AppControlSizes.iconSm,
                      color: AppColors.textTertiary,
                    ),
                    onPressed: () => onDelete(milestone),
                  ),
                ],
              ),
        ],
      ),
    );
  }
}
