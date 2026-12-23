import 'package:flutter/material.dart';
import 'package:color/ui/core/themes/app_colors.dart';

/// Centralized shadow definitions. Light skins keep warm paper shadows; the
/// night skin swaps in deeper black elevation shadows.
class AppShadows {
  const AppShadows._();

  /// Standard paper card shadow: warm subtle elevation
  static BoxShadow get card => AppColors.isNight
      ? const BoxShadow(
          color: Color(0x99000000),
          blurRadius: 24,
          offset: Offset(0, 10),
        )
      : const BoxShadow(
          color: Color(0x0C2A2118),
          blurRadius: 14,
          offset: Offset(0, 3),
        );

  /// Snapshot/event card shadow
  static BoxShadow get cardAccent => AppColors.isNight
      ? const BoxShadow(
          color: Color(0x99000000),
          blurRadius: 28,
          offset: Offset(0, 12),
        )
      : const BoxShadow(
          color: Color(0x0E2A2118),
          blurRadius: 22,
          offset: Offset(0, 4),
        );

  /// Event card shadow
  static BoxShadow get eventCard => AppColors.isNight
      ? const BoxShadow(
          color: Color(0x80000000),
          blurRadius: 20,
          offset: Offset(0, 6),
        )
      : const BoxShadow(
          color: Color(0x0A2A2118),
          blurRadius: 16,
          offset: Offset(0, 2),
        );

  /// Back button shadow
  static BoxShadow get backButton => AppColors.isNight
      ? const BoxShadow(
          color: Color(0x80000000),
          blurRadius: 12,
          offset: Offset(0, 4),
        )
      : const BoxShadow(
          color: Color(0x0C2A2118),
          blurRadius: 8,
          offset: Offset(0, 2),
        );

  /// Floating element shadow
  static BoxShadow get floating => AppColors.isNight
      ? const BoxShadow(
          color: Color(0xB3000000),
          blurRadius: 28,
          offset: Offset(0, 10),
        )
      : const BoxShadow(
          color: Color(0x14261E16),
          blurRadius: 24,
          offset: Offset(0, 6),
        );
}
