import 'package:flutter/material.dart';
import 'package:color/domain/models/app_skin.dart';
import 'package:color/ui/core/themes/app_palettes.dart';

/// Centralized UI color tokens for C.O.L.O.R.
///
/// Values are resolved at runtime from the active [AppSkin] palette, so every
/// widget keeps referencing `AppColors.xxx` while the app supports more than
/// one skin. The skin is applied at startup (`AppColors.apply`) and can be
/// switched at runtime: [skinNotifier] tells the root `SkinRebuildScope` to
/// rebuild the mounted tree in place with the new palette.
///
/// All UI code should reference these instead of hardcoding hex values.
class AppColors {
  const AppColors._();

  static AppSkin _skin = AppSkin.eyeCare;
  static AppPalette _palette = AppPalettes.eyeCare;
  static bool _followSystem = false;

  /// Whether the active skin follows the system light / dark appearance.
  static bool get followSystem => _followSystem;

  /// The skin currently painted by the app.
  static AppSkin get skin => _skin;

  /// Fires whenever [apply] changes the active skin. The root
  /// `SkinRebuildScope` listens to this to repaint the mounted tree in place.
  static final ValueNotifier<AppSkin> skinNotifier =
      ValueNotifier<AppSkin>(_skin);

  /// The palette currently in use.
  static AppPalette get palette => _palette;

  /// Whether the active skin is the dark night theme.
  static bool get isNight => _skin == AppSkin.night;

  /// Switches the active palette and notifies listeners. Safe to call before
  /// `runApp` (no listeners yet) and from tests.
  static void apply(AppSkin skin) {
    _followSystem = false;
    _skin = skin;
    _palette = switch (skin) {
      AppSkin.classic => AppPalettes.classic,
      AppSkin.eyeCare => AppPalettes.eyeCare,
      AppSkin.night => AppPalettes.night,
    };
    skinNotifier.value = skin;
  }

  /// Enables or disables following the system appearance. When enabled the
  /// skin immediately resolves from [brightness].
  static void setFollowSystem(bool followSystem, {required Brightness brightness}) {
    if (!followSystem) {
      _followSystem = false;
      return;
    }
    apply(AppSkin.forBrightness(brightness));
    _followSystem = true;
  }

  /// Re-resolves the active skin after the platform brightness changed while
  /// following the system appearance; no-op otherwise.
  static void applyPlatformBrightness(Brightness brightness) {
    if (!_followSystem) return;
    final resolved = AppSkin.forBrightness(brightness);
    if (resolved == _skin) return;
    apply(resolved);
    _followSystem = true;
  }

  // Brand — Quiet Forest Ink Green & Warm Amber Accent (护眼) / Blue-Purple (默认)
  static Color get primary => _palette.primary;
  static Color get primaryDark => _palette.primaryDark;
  static Color get warmAmber => _palette.warmAmber;
  static Color get mineralBlue => _palette.mineralBlue;
  static Color get terracotta => _palette.terracotta;

  /// Accent for the "." in the "C.O.L.O.R." wordmark. The eye-care and night
  /// skins use the amber/gold accent; the legacy blue-purple skin falls back
  /// to the primary color so "R." reads as one blue-purple span like the
  /// original wordmark.
  static Color get brandDot =>
      _skin == AppSkin.classic ? _palette.primary : _palette.warmAmber;

  // Backgrounds
  static Color get background => _palette.background;
  static Color get cardBackground => _palette.cardBackground;
  static Color get iconBgLight => _palette.iconBgLight;
  static Color get avatarPaperBg => _palette.avatarPaperBg;
  static Color get surfaceMuted => _palette.surfaceMuted;
  static Color get border => _palette.border;

  // Typography
  static Color get textPrimary => _palette.textPrimary;
  static Color get textSecondary => _palette.textSecondary;
  static Color get textTertiary => _palette.textTertiary;

  // Navigation & Filter Pills
  static Color get tabActive => _palette.tabActive;
  static Color get tabInactive => _palette.tabInactive;
  static Color get tagActiveBg => _palette.tagActiveBg;

  // Semantic & Natural Pigment Accents
  static Color get success => _palette.success;
  static Color get successLight => _palette.successLight;
  static Color get warning => _palette.warning;
  static Color get danger => _palette.danger;
  static Color get dangerSoft => _palette.dangerSoft;
  static Color get info => _palette.info;
  static Color get infoDark => _palette.infoDark;
  static Color get accentBlue => _palette.accentBlue;
  static Color get accentCyan => _palette.accentCyan;
  static Color get accentOrange => _palette.accentOrange;
  static Color get accentPurple => _palette.accentPurple;
  static Color get accentTeal => _palette.accentTeal;
  static Color get accentAmber => _palette.accentAmber;
  static Color get accentGreen => _palette.accentGreen;

  static Color get successContainer => _palette.successContainer;
  static Color get successBorder => _palette.successBorder;
  static Color get successBorderStrong => _palette.successBorderStrong;
  static Color get successOnContainer => _palette.successOnContainer;
  static Color get dangerContainer => _palette.dangerContainer;
  static Color get dangerBorder => _palette.dangerBorder;
  static Color get dangerBorderStrong => _palette.dangerBorderStrong;
  static Color get dangerOnContainer => _palette.dangerOnContainer;
  static Color get warningContainer => _palette.warningContainer;
  static Color get warningBorder => _palette.warningBorder;
  static Color get warningStrong => _palette.warningStrong;
  static Color get warningDark => _palette.warningDark;

  // On-primary foreground
  static Color get onPrimary => _palette.onPrimary;

  // Foreground for content drawn on a solid semantic color
  static Color get onDanger => _palette.onDanger;
  static Color get onSuccess => _palette.onSuccess;
  static Color get onWarning => _palette.onWarning;

  // Inverse CTA surface & its foreground
  static Color get inverseSurface => _palette.inverseSurface;
  static Color get onInverseSurface => _palette.onInverseSurface;

  // Shadows
  static Color get shadowLight => _palette.shadowLight;
  static Color get shadowCard => _palette.shadowCard;

  // Forest-to-sage ink (护眼) / blue-purple (默认) avatar gradient
  static List<Color> get avatarGradient => _palette.avatarGradient;

  static List<double> get avatarGradientStops => _palette.avatarGradientStops;
}
