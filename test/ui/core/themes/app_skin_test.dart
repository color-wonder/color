import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:color/domain/models/app_skin.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/user_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    UserStorage.resetPrefsCache();
  });

  tearDown(() {
    AppColors.apply(AppSkin.eyeCare);
  });

  test('defaults to eyeCare when nothing or an unknown value is stored',
      () async {
    expect(await UserStorage.getAppSkin(), AppSkin.eyeCare);
    expect(AppSkin.fromStorageValue(null), AppSkin.eyeCare);
    expect(AppSkin.fromStorageValue('unknown'), AppSkin.eyeCare);
    expect(AppSkin.fromStorageValue('night'), AppSkin.night);
  });

  test('persists and restores the selected skin', () async {
    await UserStorage.setAppSkin(AppSkin.classic);
    expect(await UserStorage.getAppSkin(), AppSkin.classic);
    final prefs = await UserStorage.sharedPrefs();
    expect(prefs.getString('app_skin'), 'classic');

    await UserStorage.setAppSkin(AppSkin.night);
    expect(await UserStorage.getAppSkin(), AppSkin.night);
    expect((await UserStorage.sharedPrefs()).getString('app_skin'), 'night');

    await UserStorage.setAppSkin(AppSkin.eyeCare);
    expect(await UserStorage.getAppSkin(), AppSkin.eyeCare);
  });

  test('skin preference is device-local and excluded from backup', () {
    expect(UserStorage.isDeviceLocalPreferenceKey('app_skin'), isTrue);
    expect(UserStorage.isDeviceLocalPreferenceKey('user_id'), isFalse);
  });

  test('apply switches every color token between the two palettes', () {
    AppColors.apply(AppSkin.eyeCare);
    expect(AppColors.skin, AppSkin.eyeCare);
    expect(AppColors.primary, const Color(0xFF2F5D4B));
    expect(AppColors.background, const Color(0xFFF7F4EE));
    expect(AppColors.warmAmber, const Color(0xFFC87A3B));
    // Eye-care wordmark keeps the amber period.
    expect(AppColors.brandDot, const Color(0xFFC87A3B));

    AppColors.apply(AppSkin.classic);
    expect(AppColors.skin, AppSkin.classic);
    // Original blue-purple theme values.
    expect(AppColors.primary, const Color(0xFF5B6CFF));
    expect(AppColors.background, const Color(0xFFF7F8FA));
    expect(AppColors.cardBackground, const Color(0xFFFFFFFF));
    expect(AppColors.textPrimary, const Color(0xFF0A0A0A));
    expect(AppColors.avatarGradient.first, const Color(0xFF5B6CFF));
    // Eye-care-only fields map to the nearest legacy colors.
    expect(AppColors.warmAmber, const Color(0xFFF97316));
    expect(AppColors.avatarPaperBg, const Color(0xFFF2F4FF));
    expect(AppColors.mineralBlue, const Color(0xFF3B82F6));
    expect(AppColors.terracotta, const Color(0xFFEF4444));
    // Legacy wordmark: "R." falls back to the primary blue-purple.
    expect(AppColors.brandDot, const Color(0xFF5B6CFF));
    expect(AppColors.brandDot, AppColors.primary);
  });

  test('night skin provides a high-contrast dark palette', () {
    AppColors.apply(AppSkin.night);
    expect(AppColors.skin, AppSkin.night);
    expect(AppColors.isNight, isTrue);
    expect(AppColors.primary, const Color(0xFF93A4FF));
    expect(AppColors.onPrimary, const Color(0xFF0A0E1A));
    expect(AppColors.background, const Color(0xFF06080F));
    expect(AppColors.cardBackground, const Color(0xFF121927));
    expect(AppColors.textPrimary, const Color(0xFFF7F9FF));
    expect(AppColors.border, const Color(0xFF2F3D5C));
    expect(AppColors.warmAmber, const Color(0xFFFFB454));
    expect(AppColors.brandDot, const Color(0xFFFFB454));
    expect(AppColors.shadowCard, const Color(0x59000000));
    expect(AppColors.inverseSurface, const Color(0xFF93A4FF));
    expect(AppColors.onInverseSurface, const Color(0xFF0A0E1A));

    AppColors.apply(AppSkin.eyeCare);
    expect(AppColors.isNight, isFalse);
  });

  test('apply notifies skinNotifier only when the skin changes', () {
    AppColors.apply(AppSkin.eyeCare);
    final seen = <AppSkin>[];
    void listener() => seen.add(AppColors.skinNotifier.value);
    AppColors.skinNotifier.addListener(listener);
    addTearDown(() => AppColors.skinNotifier.removeListener(listener));

    AppColors.apply(AppSkin.eyeCare);
    expect(seen, isEmpty);

    AppColors.apply(AppSkin.classic);
    expect(seen, [AppSkin.classic]);
    expect(AppColors.skinNotifier.value, AppSkin.classic);

    AppColors.apply(AppSkin.classic);
    expect(seen, [AppSkin.classic]);

    AppColors.apply(AppSkin.night);
    expect(seen, [AppSkin.classic, AppSkin.night]);
  });
}
