import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Centralized text styles from the Figma design system.
/// All UI code should reference these instead of inline TextStyle definitions.
class AppTextStyles {
  const AppTextStyles._();

  // ── Brand ──

  static TextStyle brandTitle({Color? color}) => GoogleFonts.bricolageGrotesque(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.41,
        height: 22 / 32,
        color: color ?? AppColors.textPrimary,
      );

  // ── Card Detail ──

  static TextStyle get cardTitle => TextStyle(
        fontFamily: 'PingFang SC',
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 33 / 24,
        letterSpacing: -0.45,
        color: AppColors.textPrimary,
      );

  static TextStyle get cardListTitle => TextStyle(
        fontSize: 20, // uses GoogleFonts.inter() at call site
        fontWeight: FontWeight.w600,
        height: 23 / 20,
        letterSpacing: -0.45,
        color: AppColors.textPrimary,
      );

  static TextStyle get tag => TextStyle(
        fontFamily: 'PingFang SC',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 20 / 16,
        letterSpacing: 0,
        color: AppColors.primary,
      );

  // ── Comments ──

  static TextStyle get commentName => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 20 / 16,
        letterSpacing: -0.15,
        color: AppColors.textPrimary,
      );

  static TextStyle get commentContent => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        letterSpacing: 0,
        color: AppColors.textSecondary,
      );

  static TextStyle get commentDate => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        letterSpacing: -0.15,
        color: AppColors.textTertiary,
      );

  // ── Timeline ──

  static TextStyle get timestampHeader => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 20 / 12,
        letterSpacing: -0.15,
        color: AppColors.textTertiary,
      );

  static const TextStyle filterTabLabel = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
    letterSpacing: -0.15,
  );

  static const TextStyle bottomNavLabel = TextStyle(
    fontSize: 14,
    letterSpacing: 0.14,
    height: 1.0,
  );

  // ── Knowledge ──

  static TextStyle get fileCardTitle => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 20 / 14,
        letterSpacing: -0.15,
        color: AppColors.textPrimary,
      );

  static TextStyle get aiGeneratedLabel => TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w400,
        height: 20 / 10,
        letterSpacing: -0.15,
        color: AppColors.primary,
      );

  // ── General ──

  static TextStyle get sectionTitle => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.15,
        color: AppColors.textSecondary,
      );

  // ── General content (batch 13: shared widgets & local pages) ──

  static TextStyle get title => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: AppColors.textPrimary,
      );

  static TextStyle get body => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.textPrimary,
      );

  static TextStyle get bodySmall => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.textSecondary,
      );

  static TextStyle get caption => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AppColors.textTertiary,
      );

  static TextStyle get emptyTitle => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.5,
        color: AppColors.textSecondary,
      );

  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
    letterSpacing: 0.1,
  );

  /// Message shown on the privacy / lock placeholder screen.
  static TextStyle get lockMessage => TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
      );

  /// PIN-pad digit (lock screen / lock settings).
  static TextStyle get pinKey => TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      );

  // ── 字号档位（存量迁移用）──
  //
  // 只固定字号，其余属性在调用点用 `.copyWith(...)` 覆盖，保证把旧页面里的
  // 内联 `TextStyle(` 收进来时视觉 1:1 不变。新代码优先用上面的语义样式。

  static const TextStyle plain = TextStyle();

  static const TextStyle size8 = TextStyle(fontSize: 8);
  static const TextStyle size9 = TextStyle(fontSize: 9);
  static const TextStyle size10 = TextStyle(fontSize: 10);
  static const TextStyle size10_5 = TextStyle(fontSize: 10.5);
  static const TextStyle size11 = TextStyle(fontSize: 11);
  static const TextStyle size11_5 = TextStyle(fontSize: 11.5);
  static const TextStyle size12 = TextStyle(fontSize: 12);
  static const TextStyle size12_5 = TextStyle(fontSize: 12.5);
  static const TextStyle size13 = TextStyle(fontSize: 13);
  static const TextStyle size13_5 = TextStyle(fontSize: 13.5);
  static const TextStyle size14 = TextStyle(fontSize: 14);
  static const TextStyle size15 = TextStyle(fontSize: 15);
  static const TextStyle size16 = TextStyle(fontSize: 16);
  static const TextStyle size17 = TextStyle(fontSize: 17);
  static const TextStyle size18 = TextStyle(fontSize: 18);
  static const TextStyle size20 = TextStyle(fontSize: 20);
  static const TextStyle size21 = TextStyle(fontSize: 21);
  static const TextStyle size22 = TextStyle(fontSize: 22);
  static const TextStyle size24 = TextStyle(fontSize: 24);
  static const TextStyle size26 = TextStyle(fontSize: 26);
  static const TextStyle size28 = TextStyle(fontSize: 28);
  static const TextStyle size32 = TextStyle(fontSize: 32);
  static const TextStyle size36 = TextStyle(fontSize: 36);
  static const TextStyle size48 = TextStyle(fontSize: 48);

  // ── 字重档位（只写字重、不带字号）──

  static const TextStyle weightMedium = TextStyle(fontWeight: FontWeight.w500);
  static const TextStyle weightSemiBold =
      TextStyle(fontWeight: FontWeight.w600);
  static const TextStyle weightBold = TextStyle(fontWeight: FontWeight.bold);
  static const TextStyle weightExtraBold =
      TextStyle(fontWeight: FontWeight.w800);
}
