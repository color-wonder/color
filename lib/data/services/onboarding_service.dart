import 'package:shared_preferences/shared_preferences.dart';
import 'package:color/utils/pref_keys.dart';

/// Manages onboarding state flags for new user guidance.
class OnboardingService {

  /// Whether the full onboarding flow (user setup + model config) is complete.
  static Future<bool> isOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(PrefKeys.onboardingComplete) ?? false;
  }

  static Future<void> markOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(PrefKeys.onboardingComplete, true);
  }
}
