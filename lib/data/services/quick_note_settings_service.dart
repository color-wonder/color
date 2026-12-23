import 'package:color/utils/pref_keys.dart';
import 'package:color/utils/user_storage.dart';

/// Device-local sticky switches for the quick-note editor.
///
/// Both switches are remembered per device (not backed up; see
/// `PrefKeys.isDeviceLocalKey`). Defaults: background AI organization is on,
/// automatic template enrichment is off so a plain note never spends tokens
/// unless the user opted in.
class QuickNoteSettingsService {
  QuickNoteSettingsService._();

  static final QuickNoteSettingsService instance = QuickNoteSettingsService._();

  Future<bool> loadAiOrganizeEnabled() async {
    final prefs = await UserStorage.sharedPrefs();
    return prefs.getBool(PrefKeys.quickNoteAiOrganizeEnabled) ?? true;
  }

  Future<void> saveAiOrganizeEnabled(bool value) async {
    final prefs = await UserStorage.sharedPrefs();
    await prefs.setBool(PrefKeys.quickNoteAiOrganizeEnabled, value);
  }

  Future<bool> loadEnrichTemplateEnabled() async {
    final prefs = await UserStorage.sharedPrefs();
    return prefs.getBool(PrefKeys.quickNoteEnrichTemplateEnabled) ?? false;
  }

  Future<void> saveEnrichTemplateEnabled(bool value) async {
    final prefs = await UserStorage.sharedPrefs();
    await prefs.setBool(PrefKeys.quickNoteEnrichTemplateEnabled, value);
  }
}
