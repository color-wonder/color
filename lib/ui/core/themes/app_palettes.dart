import 'package:flutter/material.dart';

/// Complete set of UI colors for one skin.
///
/// `AppColors` exposes every field below as a static getter that delegates to
/// the active palette, so UI code keeps reading `AppColors.primary` unchanged.
@immutable
class AppPalette {
  const AppPalette({
    required this.primary,
    required this.primaryDark,
    required this.warmAmber,
    required this.mineralBlue,
    required this.terracotta,
    required this.background,
    required this.cardBackground,
    required this.iconBgLight,
    required this.avatarPaperBg,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.tabActive,
    required this.tabInactive,
    required this.tagActiveBg,
    required this.success,
    required this.successLight,
    required this.warning,
    required this.danger,
    required this.dangerSoft,
    required this.info,
    required this.infoDark,
    required this.accentBlue,
    required this.accentCyan,
    required this.accentOrange,
    required this.accentPurple,
    required this.accentTeal,
    required this.accentAmber,
    required this.accentGreen,
    required this.successContainer,
    required this.successBorder,
    required this.successBorderStrong,
    required this.successOnContainer,
    required this.dangerContainer,
    required this.dangerBorder,
    required this.dangerBorderStrong,
    required this.dangerOnContainer,
    required this.warningContainer,
    required this.warningBorder,
    required this.warningStrong,
    required this.warningDark,
    required this.onPrimary,
    required this.onDanger,
    required this.onSuccess,
    required this.onWarning,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.shadowLight,
    required this.shadowCard,
    required this.avatarGradient,
    required this.avatarGradientStops,
  });

  // Brand
  final Color primary;
  final Color primaryDark;
  final Color warmAmber;
  final Color mineralBlue;
  final Color terracotta;

  // Backgrounds
  final Color background;
  final Color cardBackground;
  final Color iconBgLight;
  final Color avatarPaperBg;
  final Color surfaceMuted;
  final Color border;

  // Text
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;

  // Navigation & filter pills
  final Color tabActive;
  final Color tabInactive;
  final Color tagActiveBg;

  // Semantic & accents
  final Color success;
  final Color successLight;
  final Color warning;
  final Color danger;
  final Color dangerSoft;
  final Color info;
  final Color infoDark;
  final Color accentBlue;
  final Color accentCyan;
  final Color accentOrange;
  final Color accentPurple;
  final Color accentTeal;
  final Color accentAmber;
  final Color accentGreen;

  // Containers
  final Color successContainer;
  final Color successBorder;
  final Color successBorderStrong;
  final Color successOnContainer;
  final Color dangerContainer;
  final Color dangerBorder;
  final Color dangerBorderStrong;
  final Color dangerOnContainer;
  final Color warningContainer;
  final Color warningBorder;
  final Color warningStrong;
  final Color warningDark;

  final Color onPrimary;

  /// Content drawn on top of a solid semantic color (danger / success /
  /// warning): white-ish in light skins, dark in the night skin, mirroring
  /// [onPrimary] so contrast stays readable on the brighter night accents.
  final Color onDanger;
  final Color onSuccess;
  final Color onWarning;

  // Inverse CTA: dark pill in light skins, luminous iris in the night skin
  final Color inverseSurface;
  final Color onInverseSurface;

  final Color shadowLight;
  final Color shadowCard;

  final List<Color> avatarGradient;
  final List<double> avatarGradientStops;
}

/// Const palettes for every [AppSkin]. Values mirror the pre-skin theme files.
abstract final class AppPalettes {
  static const List<double> _avatarStops = [
    0.0,
    0.0909,
    0.1818,
    0.2727,
    0.3636,
    0.4545,
    0.5455,
    0.6364,
    0.7273,
    0.8182,
    0.9091,
    1.0,
  ];

  /// 黑夜 — high-contrast obsidian night with luminous iris & gold accents.
  ///
  /// Layered blue-black surfaces (`background` → `cardBackground` →
  /// `iconBgLight` / `surfaceMuted`), crisp near-white type, luminous iris
  /// primary with dark ink on-primary text, deep black shadows for depth and
  /// warm gold as the accent pigment.
  static const AppPalette night = AppPalette(
    primary: Color(0xFF93A4FF),
    primaryDark: Color(0xFFC2CCFF),
    warmAmber: Color(0xFFFFB454),
    mineralBlue: Color(0xFF7EC8FF),
    terracotta: Color(0xFFFF7F6E),
    background: Color(0xFF06080F),
    cardBackground: Color(0xFF121927),
    iconBgLight: Color(0xFF1E2A45),
    avatarPaperBg: Color(0xFF19233A),
    surfaceMuted: Color(0xFF1A2335),
    border: Color(0xFF2F3D5C),
    textPrimary: Color(0xFFF7F9FF),
    textSecondary: Color(0xFFBCC8DE),
    textTertiary: Color(0xFF8594B0),
    tabActive: Color(0xFF9DB0FF),
    tabInactive: Color(0xFF7686A3),
    tagActiveBg: Color(0xFF93A4FF),
    success: Color(0xFF3DDC97),
    successLight: Color(0xFF7AEFC0),
    warning: Color(0xFFFFB454),
    danger: Color(0xFFFF6B7A),
    dangerSoft: Color(0xFFFF8D99),
    info: Color(0xFF7EC8FF),
    infoDark: Color(0xFF5FB4EE),
    accentBlue: Color(0xFF7EC8FF),
    accentCyan: Color(0xFF5ED6F2),
    accentOrange: Color(0xFFFFA45C),
    accentPurple: Color(0xFFB593FF),
    accentTeal: Color(0xFF4CD8CB),
    accentAmber: Color(0xFFFFC56E),
    accentGreen: Color(0xFF4ADE9B),
    successContainer: Color(0xFF0E2A23),
    successBorder: Color(0xFF1E5C4B),
    successBorderStrong: Color(0xFF2A7A63),
    successOnContainer: Color(0xFF7CF2C6),
    dangerContainer: Color(0xFF2B141B),
    dangerBorder: Color(0xFF6C2B39),
    dangerBorderStrong: Color(0xFF8B3B4C),
    dangerOnContainer: Color(0xFFFFA0AB),
    warningContainer: Color(0xFF2C2113),
    warningBorder: Color(0xFF6B4B1E),
    warningStrong: Color(0xFFFFC56E),
    warningDark: Color(0xFFFFD9A0),
    onPrimary: Color(0xFF0A0E1A),
    onDanger: Color(0xFF0A0E1A),
    onSuccess: Color(0xFF0A0E1A),
    onWarning: Color(0xFF0A0E1A),
    inverseSurface: Color(0xFF93A4FF),
    onInverseSurface: Color(0xFF0A0E1A),
    shadowLight: Color(0x33000000),
    shadowCard: Color(0x59000000),
    avatarGradient: [
      Color(0xFF3D4BC0),
      Color(0xFF4453CB),
      Color(0xFF4B5BD6),
      Color(0xFF5263E0),
      Color(0xFF596BEA),
      Color(0xFF6073F0),
      Color(0xFF677BF5),
      Color(0xFF6E83F9),
      Color(0xFF758BFC),
      Color(0xFF7C93FE),
      Color(0xFF849BFF),
      Color(0xFF8CA3FF),
    ],
    avatarGradientStops: _avatarStops,
  );

  /// 护眼 — Warm Archival Paper & Forest Ink (theme as of commit `fd22a10`).
  static const AppPalette eyeCare = AppPalette(
    primary: Color(0xFF2F5D4B),
    primaryDark: Color(0xFF214436),
    warmAmber: Color(0xFFC87A3B),
    mineralBlue: Color(0xFF4A6B82),
    terracotta: Color(0xFFB85D43),
    background: Color(0xFFF7F4EE),
    cardBackground: Color(0xFFFFFDF9),
    iconBgLight: Color(0xFFEBF1ED),
    avatarPaperBg: Color(0xFFF0EBE1),
    surfaceMuted: Color(0xFFEFEAE0),
    border: Color(0xFFE5DEC9),
    textPrimary: Color(0xFF1F1C18),
    textSecondary: Color(0xFF5C554C),
    textTertiary: Color(0xFF968E83),
    tabActive: Color(0xFF2F5D4B),
    tabInactive: Color(0xFF968E83),
    tagActiveBg: Color(0xFF23382F),
    success: Color(0xFF2F6F55),
    successLight: Color(0xFF4C8E72),
    warning: Color(0xFFC87A3B),
    danger: Color(0xFFC44D44),
    dangerSoft: Color(0xFFD05A50),
    info: Color(0xFF4A6B82),
    infoDark: Color(0xFF365164),
    accentBlue: Color(0xFF4A6B82),
    accentCyan: Color(0xFF2E7F8F),
    accentOrange: Color(0xFFC87A3B),
    accentPurple: Color(0xFF7A5C75),
    accentTeal: Color(0xFF356870),
    accentAmber: Color(0xFFB57232),
    accentGreen: Color(0xFF3B735B),
    successContainer: Color(0xFFEEF5F1),
    successBorder: Color(0xFFA8CCB8),
    successBorderStrong: Color(0xFFBDDAC9),
    successOnContainer: Color(0xFF1F4D3A),
    dangerContainer: Color(0xFFFAF0EE),
    dangerBorder: Color(0xFFE5B3AC),
    dangerBorderStrong: Color(0xFFECC6C0),
    dangerOnContainer: Color(0xFF8C2F27),
    warningContainer: Color(0xFFFAF3EA),
    warningBorder: Color(0xFFE8CEAA),
    warningStrong: Color(0xFF9C5A25),
    warningDark: Color(0xFF7D461B),
    onPrimary: Color(0xFFFFFDF9),
    onDanger: Color(0xFFFFFDF9),
    onSuccess: Color(0xFFFFFDF9),
    onWarning: Color(0xFFFFFDF9),
    inverseSurface: Color(0xFF1F1C18),
    onInverseSurface: Color(0xFFFFFDF9),
    shadowLight: Color(0x0C2A2118),
    shadowCard: Color(0x0E2A2118),
    avatarGradient: [
      Color(0xFF2F5D4B),
      Color(0xFF32614E),
      Color(0xFF366652),
      Color(0xFF396A56),
      Color(0xFF3D6F5A),
      Color(0xFF41735E),
      Color(0xFF457862),
      Color(0xFF497C66),
      Color(0xFF4D816A),
      Color(0xFF51856F),
      Color(0xFF568A73),
      Color(0xFF5B8F78),
    ],
    avatarGradientStops: _avatarStops,
  );

  /// 默认 — the original blue-purple theme (commit `81d4922`).
  ///
  /// Fields introduced by the eye-care theme that have no direct legacy
  /// counterpart map to the closest color of the old blue-purple system:
  /// warmAmber→accentOrange (#F97316), mineralBlue→accentBlue (#3B82F6),
  /// terracotta→dangerSoft (#EF4444), avatarPaperBg→iconBgLight (#F2F4FF).
  static const AppPalette classic = AppPalette(
    primary: Color(0xFF5B6CFF),
    primaryDark: Color(0xFF3730A3),
    warmAmber: Color(0xFFF97316),
    mineralBlue: Color(0xFF3B82F6),
    terracotta: Color(0xFFEF4444),
    background: Color(0xFFF7F8FA),
    cardBackground: Color(0xFFFFFFFF),
    iconBgLight: Color(0xFFF2F4FF),
    avatarPaperBg: Color(0xFFF2F4FF),
    surfaceMuted: Color(0xFFF1F5F9),
    border: Color(0xFFE2E8F0),
    textPrimary: Color(0xFF0A0A0A),
    textSecondary: Color(0xFF4A5565),
    textTertiary: Color(0xFF99A1AF),
    tabActive: Color(0xFF1F1F1F),
    tabInactive: Color(0xFF888888),
    tagActiveBg: Color(0xFF1A1A1A),
    success: Color(0xFF10B981),
    successLight: Color(0xFF34D399),
    warning: Color(0xFFF59E0B),
    danger: Color(0xFFF43F5E),
    dangerSoft: Color(0xFFEF4444),
    info: Color(0xFF8B5CF6),
    infoDark: Color(0xFF6D28D9),
    accentBlue: Color(0xFF3B82F6),
    accentCyan: Color(0xFF06B6D4),
    accentOrange: Color(0xFFF97316),
    accentPurple: Color(0xFF7C3AED),
    accentTeal: Color(0xFF0F766E),
    accentAmber: Color(0xFFD97706),
    accentGreen: Color(0xFF16A34A),
    successContainer: Color(0xFFF0FDF4),
    successBorder: Color(0xFF86EFAC),
    successBorderStrong: Color(0xFFBBF7D0),
    successOnContainer: Color(0xFF166534),
    dangerContainer: Color(0xFFFEF2F2),
    dangerBorder: Color(0xFFFCA5A5),
    dangerBorderStrong: Color(0xFFFECACA),
    dangerOnContainer: Color(0xFF991B1B),
    warningContainer: Color(0xFFFFF7ED),
    warningBorder: Color(0xFFFDE68A),
    warningStrong: Color(0xFFB45309),
    warningDark: Color(0xFF92400E),
    onPrimary: Color(0xFFFFFFFF),
    onDanger: Color(0xFFFFFFFF),
    onSuccess: Color(0xFFFFFFFF),
    onWarning: Color(0xFFFFFFFF),
    inverseSurface: Color(0xFF0A0A0A),
    onInverseSurface: Color(0xFFFFFFFF),
    shadowLight: Color(0x0D000000),
    shadowCard: Color(0x0D111827),
    avatarGradient: [
      Color(0xFF5B6CFF),
      Color(0xFF5E6FFF),
      Color(0xFF6172FF),
      Color(0xFF6375FF),
      Color(0xFF6677FF),
      Color(0xFF697AFF),
      Color(0xFF6C7DFF),
      Color(0xFF6F80FF),
      Color(0xFF7282FF),
      Color(0xFF7585FF),
      Color(0xFF7887FF),
      Color(0xFF7B8AFF),
    ],
    avatarGradientStops: _avatarStops,
  );
}
