import 'package:flutter/material.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';

/// Shared PIN-pad key used by both the lock screen and the lock settings page.
///
/// Keeping the circle decoration and digit style here avoids two copies of the
/// same keypad implementation drifting apart.
class AppLockKey extends StatelessWidget {
  const AppLockKey({
    super.key,
    required this.value,
    required this.onTap,
  });

  final String value;
  final ValueChanged<String> onTap;

  static const double size = 72;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(value),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.cardBackground,
          border: Border.all(color: AppColors.border),
        ),
        alignment: Alignment.center,
        child: Text(value, style: AppTextStyles.pinKey),
      ),
    );
  }
}

/// One evenly spaced row of PIN-pad keys.
class AppLockKeyRow extends StatelessWidget {
  const AppLockKeyRow({
    super.key,
    required this.keys,
    required this.onTap,
  });

  final List<String> keys;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final key in keys) AppLockKey(value: key, onTap: onTap),
      ],
    );
  }
}
