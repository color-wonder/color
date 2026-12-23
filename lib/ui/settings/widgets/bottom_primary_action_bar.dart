import 'package:flutter/material.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class BottomPrimaryActionBar extends StatelessWidget {
  const BottomPrimaryActionBar({
    required this.label,
    required this.icon,
    required this.onPressed,
    super.key,
    this.buttonKey,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: AppSurface(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16, AppSpacing.s10, AppSpacing.s16, AppSpacing.s12),
        color: AppColors.cardBackground,
        radius: BorderRadius.zero,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        child: SizedBox(
          width: double.infinity,
          height: AppSpacing.s48,
          child: FilledButton.icon(
            key: buttonKey,
            onPressed: onPressed,
            icon: Icon(icon, size: AppControlSizes.s18),
            label: Text(
              label,
              style: AppTextStyles.size16.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
