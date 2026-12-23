import 'package:flutter/material.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

/// Visual variants for [AppButton]. Base styling comes from `AppTheme`'s
/// global button themes; pages should use this widget instead of local
/// `styleFrom` overrides.
enum AppButtonVariant { primary, outline, text, danger, textDanger }

/// Unified button: primary / outline / text / danger, token-sized.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.expand = false,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool expand;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? effectiveOnPressed = loading ? null : onPressed;
    final bool isFilled = variant == AppButtonVariant.primary ||
        variant == AppButtonVariant.danger;

    Widget content;
    if (loading) {
      content = SizedBox(
        width: AppControlSizes.iconSm,
        height: AppControlSizes.iconSm,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: isFilled
              ? AppColors.onPrimary
              : variant == AppButtonVariant.textDanger
                  ? AppColors.danger
                  : AppColors.primary,
        ),
      );
    } else if (icon != null) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppControlSizes.iconSm),
          const SizedBox(width: AppSpacing.sm),
          Text(label),
        ],
      );
    } else {
      content = Text(label);
    }

    Widget button;
    if (variant == AppButtonVariant.outline) {
      button = OutlinedButton(onPressed: effectiveOnPressed, child: content);
    } else if (variant == AppButtonVariant.text) {
      button = TextButton(onPressed: effectiveOnPressed, child: content);
    } else if (variant == AppButtonVariant.textDanger) {
      button = TextButton(
        onPressed: effectiveOnPressed,
        style: TextButton.styleFrom(foregroundColor: AppColors.danger), // health-guard: allow AppButton textDanger 变体定义
        child: content,
      );
    } else if (variant == AppButtonVariant.danger) {
      button = FilledButton(
        onPressed: effectiveOnPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.danger,
          foregroundColor: AppColors.onPrimary,
        ),
        child: content,
      );
    } else {
      button = FilledButton(onPressed: effectiveOnPressed, child: content);
    }

    final Widget sized = ConstrainedBox(
      constraints:
          const BoxConstraints(minHeight: AppControlSizes.buttonHeight),
      child: button,
    );
    return expand ? SizedBox(width: double.infinity, child: sized) : sized;
  }
}
