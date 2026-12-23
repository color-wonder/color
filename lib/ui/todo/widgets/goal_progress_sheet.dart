import 'package:flutter/material.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_button.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/utils/user_storage.dart';

/// Result of the goal progress sheet: [progress] null means "back to the
/// elapsed-time estimate"; the sheet returns null when dismissed.
class GoalProgressUpdate {
  const GoalProgressUpdate(this.progress);

  final int? progress;
}

Future<GoalProgressUpdate?> showGoalProgressSheet(
  BuildContext context, {
  required TodoGoal goal,
}) {
  return showAppSheet<GoalProgressUpdate>(
    context: context,
    showDragHandle: true,
    builder: (_) => _GoalProgressSheet(goal: goal),
  );
}

class _GoalProgressSheet extends StatefulWidget {
  const _GoalProgressSheet({required this.goal});

  final TodoGoal goal;

  @override
  State<_GoalProgressSheet> createState() => _GoalProgressSheetState();
}

class _GoalProgressSheetState extends State<_GoalProgressSheet> {
  late double _value;

  @override
  void initState() {
    super.initState();
    _value = (widget.goal.manualProgress ?? 0).toDouble().clamp(0, 100);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s8,
        AppSpacing.s20,
        AppSpacing.s20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.goalProgressTitle,
            style: AppTextStyles.size16.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            l10n.goalProgressLabel(_value.round()),
            style: AppTextStyles.size14.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Slider(
            key: const Key('goal_progress_slider'),
            value: _value,
            min: 0,
            max: 100,
            divisions: 20,
            activeColor: AppColors.primary,
            label: '${_value.round()}%',
            onChanged: (value) => setState(() => _value = value),
          ),
          if (widget.goal.manualProgress != null)
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton(
                key: const Key('goal_progress_reset'),
                label: l10n.goalProgressReset,
                variant: AppButtonVariant.text,
                onPressed: () =>
                    Navigator.of(context).pop(const GoalProgressUpdate(null)),
              ),
            ),
          const SizedBox(height: AppSpacing.s8),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.cancel,
                  variant: AppButtonVariant.outline,
                  expand: true,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: AppButton(
                  key: const Key('goal_progress_save'),
                  label: l10n.save,
                  expand: true,
                  onPressed: () => Navigator.of(
                    context,
                  ).pop(GoalProgressUpdate(_value.round())),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Prompts for a milestone title; returns null when cancelled.
Future<String?> showGoalMilestoneSheet(
  BuildContext context, {
  String? initialTitle,
}) {
  return showAppSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (_) => _GoalMilestoneSheet(initialTitle: initialTitle),
  );
}

class _GoalMilestoneSheet extends StatefulWidget {
  const _GoalMilestoneSheet({this.initialTitle});

  final String? initialTitle;

  @override
  State<_GoalMilestoneSheet> createState() => _GoalMilestoneSheetState();
}

class _GoalMilestoneSheetState extends State<_GoalMilestoneSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialTitle ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final canSave = _controller.text.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s8,
        AppSpacing.s20,
        AppSpacing.s20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.goalMilestoneAdd,
            style: AppTextStyles.size16.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          TextField(
            key: const Key('goal_milestone_field'),
            controller: _controller,
            autofocus: true,
            maxLength: 60,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l10n.goalMilestoneHint,
              hintStyle: AppTextStyles.size14.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.cancel,
                  variant: AppButtonVariant.outline,
                  expand: true,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: AppButton(
                  key: const Key('goal_milestone_save'),
                  label: l10n.save,
                  expand: true,
                  onPressed: canSave
                      ? () => Navigator.of(context).pop(
                            _controller.text.trim(),
                          )
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
