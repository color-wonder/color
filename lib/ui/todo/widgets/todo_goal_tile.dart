import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/todo/todo_formatters.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/user_storage.dart';

/// Card displaying a long-term goal in the goals segment.
class TodoGoalTile extends StatelessWidget {
  const TodoGoalTile({
    super.key,
    required this.goal,
    required this.onTap,
  });

  final TodoGoal goal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final locale = l10n.localeName;
    final colors = goalStatusColors(goal.status);
    final target = _formatTarget(goal.targetDateKey, locale);
    final reminder = goal.reminder.enabled
        ? formatTodoReminderSummary(goal.reminder, l10n)
        : '';
    final metaParts = <String>[
      if (target.isNotEmpty) target,
      if (reminder.isNotEmpty) reminder,
    ];
    return AppSurface(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        0,
        AppSpacing.s16,
        AppSpacing.sm,
      ),
      padding: const EdgeInsets.all(AppSpacing.s14),
      radius: AppRadius.lgAll,
      color: AppColors.cardBackground,
      border: Border.all(color: AppColors.border),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        goal.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.size15.copyWith(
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
                  const SizedBox(height: AppSpacing.s6),
                  Text(
                    goal.description.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.size13.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (metaParts.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    metaParts.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.size12.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s2),
            child: Icon(
              Icons.chevron_right,
              size: AppControlSizes.iconMd,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  static String _formatTarget(String? key, String locale) {
    if (key == null || key.isEmpty) return '';
    try {
      return DateFormat.MMMd(locale).format(LogicalDay.parseKey(key));
    } catch (_) {
      return key;
    }
  }

}
