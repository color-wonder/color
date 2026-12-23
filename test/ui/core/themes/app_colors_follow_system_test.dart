import 'dart:ui' show Brightness;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:color/domain/models/app_skin.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/user_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() => AppColors.apply(AppSkin.eyeCare));

  test('AppSkin.forBrightness maps system appearance to skins', () {
    expect(AppSkin.forBrightness(Brightness.light), AppSkin.eyeCare);
    expect(AppSkin.forBrightness(Brightness.dark), AppSkin.night);
  });

  test('follow system applies and reacts to platform brightness', () {
    AppColors.setFollowSystem(true, brightness: Brightness.light);
    expect(AppColors.followSystem, isTrue);
    expect(AppColors.skin, AppSkin.eyeCare);

    AppColors.applyPlatformBrightness(Brightness.dark);
    expect(AppColors.followSystem, isTrue);
    expect(AppColors.skin, AppSkin.night);

    AppColors.applyPlatformBrightness(Brightness.light);
    expect(AppColors.skin, AppSkin.eyeCare);

    AppColors.setFollowSystem(false, brightness: Brightness.dark);
    expect(AppColors.followSystem, isFalse);
    expect(AppColors.skin, AppSkin.eyeCare);
    AppColors.applyPlatformBrightness(Brightness.dark);
    expect(AppColors.skin, AppSkin.eyeCare);
  });

  test('manual apply disables follow system', () {
    AppColors.setFollowSystem(true, brightness: Brightness.dark);
    expect(AppColors.skin, AppSkin.night);
    AppColors.apply(AppSkin.classic);
    expect(AppColors.followSystem, isFalse);
    AppColors.applyPlatformBrightness(Brightness.light);
    expect(AppColors.skin, AppSkin.classic);
  });

  test('follow system preference persists as a device-local key', () async {
    SharedPreferences.setMockInitialValues({'language': 'zh'});
    UserStorage.resetPrefsCache();
    expect(await UserStorage.getAppSkinFollowSystem(), isFalse);

    await UserStorage.setAppSkinFollowSystem(true);
    expect(await UserStorage.getAppSkinFollowSystem(), isTrue);
    expect(
      UserStorage.isDeviceLocalPreferenceKey('app_skin_follow_system'),
      isTrue,
    );
  });
}
