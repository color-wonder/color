import 'dart:ui' show Brightness;

/// Selectable in-app UI skins.
///
/// The active skin is resolved once at app startup from local preferences
/// (`UserStorage.getAppSkin`) and applied through `AppColors.apply`. Changing
/// the skin therefore takes effect after the app is restarted.
enum AppSkin {
  /// The original C.O.L.O.R. blue-purple theme ("默认").
  classic('classic'),

  /// The warm archival paper & forest ink theme ("护眼"), used by default.
  eyeCare('eyeCare'),

  /// The high-contrast obsidian & iris night theme ("黑夜").
  night('night');

  const AppSkin(this.storageValue);

  /// Value persisted in SharedPreferences under `app_skin`.
  final String storageValue;

  /// Resolves a persisted value, falling back to [AppSkin.eyeCare] for missing
  /// or unknown values so fresh installs and upgrades keep the eye-care skin.
  static AppSkin fromStorageValue(String? value) {
    for (final skin in AppSkin.values) {
      if (skin.storageValue == value) return skin;
    }
    return AppSkin.eyeCare;
  }

  /// The skin used while "follow system" is on: dark system appearance maps
  /// to [night], light appearance keeps the default [eyeCare] paper look.
  static AppSkin forBrightness(Brightness brightness) {
    return brightness == Brightness.dark ? AppSkin.night : AppSkin.eyeCare;
  }
}
