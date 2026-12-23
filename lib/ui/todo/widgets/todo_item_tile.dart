import 'package:flutter/material.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

/// One todo row with a tappable completion circle.
class TodoItemTile extends StatelessWidget {
  const TodoItemTile({
    super.key,
    required this.item,
    required this.done,
    required this.canToggle,
    required this.subtitle,
    required this.onTap,
    this.description = '',
    this.onToggle,
  });

  final TodoItem item;
  final bool done;
  final bool canToggle;
  final String description;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final titleColor = done ? AppColors.textTertiary : AppColors.textPrimary;
    return AppSurface(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        0,
        AppSpacing.s16,
        AppSpacing.sm,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s12,
      ),
      radius: AppRadius.lgAll,
      color: AppColors.cardBackground,
      border: Border.all(color: AppColors.border),
      onTap: onTap,
      child: Row(
        children: [
          GestureDetector(
            key: ValueKey<String>('todo_item_check_${item.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: canToggle ? onToggle : () {},
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: AppSurface(
                width: AppControlSizes.s24,
                height: AppControlSizes.s24,
                padding: EdgeInsets.zero,
                radius: AppRadius.pillAll,
                color: done ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color: done
                      ? AppColors.primary
                      : (canToggle ? AppColors.primary : AppColors.border),
                ),
                child: done
                    ? Icon(
                        Icons.check,
                        size: AppControlSizes.iconSm,
                        color: AppColors.onPrimary,
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w500,
                    decoration: done
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.size13.copyWith(
                      color: done
                          ? AppColors.textTertiary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    subtitle,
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
          Icon(
            Icons.chevron_right,
            size: AppControlSizes.iconMd,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    );
  }
}
