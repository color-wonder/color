import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/user_storage.dart';

/// Removable chip showing the active single-day calendar filter.
class DateFilterChip extends StatelessWidget {
  const DateFilterChip({
    super.key,
    required this.date,
    required this.onClear,
    required this.clearButtonKey,
  });

  final DateTime date;
  final VoidCallback onClear;
  final Key clearButtonKey;

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return AppSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s10,
        vertical: AppSpacing.s6,
      ),
      radius: AppRadius.pillAll,
      color: AppColors.iconBgLight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.event_outlined,
            size: AppControlSizes.s14,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.s4),
          Text(
            DateFormat.yMMMd(l10n.localeName).format(date),
            style: AppTextStyles.size12.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: AppSpacing.s4),
          Tooltip(
            message: l10n.calendarClearDate,
            child: GestureDetector(
              key: clearButtonKey,
              behavior: HitTestBehavior.opaque,
              onTap: onClear,
              child: Icon(
                Icons.close_rounded,
                size: AppControlSizes.s14,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
