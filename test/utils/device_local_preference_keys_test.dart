import 'package:flutter_test/flutter_test.dart';
import 'package:color/utils/pref_keys.dart';
import 'package:color/utils/user_storage.dart';

void main() {
  test('secrets and device-bound preferences never cross backups', () {
    for (final key in const [
      'llm_client_configs',
      'default_llm_config_key',
      'app_lock_password',
      'app_lock_enabled',
      'app_lock_biometrics_enabled',
      'app_lock_failed_attempts',
      'app_lock_locked_until_ms',
      'gemini_access_token',
      'gemini_refresh_token',
      'openai_access_token',
      'openai_refresh_token',
      'color_cloud_auth_token',
      'color_cloud_user_id',
      'color_cloud_username',
      'location_context_config',
      'geocoding_cache',
      'photo_suggestion_cache',
      'app_skin',
      'onboarding_complete',
      'early_update_settings',
      'pedometer_attempting',
      'color_storage_location_user-a',
      'color_custom_data_root_path_user-a',
      'color_android_backup_tree_uri_user-a',
      'color_android_backup_tree_name_user-a',
      'color_last_auto_backup_at_user-a',
      'color_last_auto_backup_fingerprint_user-a',
      'latest_super_agent_home_session_id_user-a',
      'summaries_migrated_user-a',
      'last_report_time_steps',
      'last_reported_date_sleep',
      'scheduled_summary_last_occurrence_daily',
      'scheduled_summary_last_attempt_daily',
      'color_backup_include_ai_config',
    ]) {
      expect(
        UserStorage.isDeviceLocalPreferenceKey(key),
        isTrue,
        reason: key,
      );
    }
  });

  test('portable preferences still travel with backups', () {
    for (final key in const [
      'language',
      'day_start_minutes',
      'color_prompt_overrides_v1',
      'agent_configs',
      'super_agent_run_mode',
      'hourly_check_in_enabled',
      'scheduled_summary_rules_v1',
      'color_user_signature_user-a',
      'library.pins.user-a',
      'library.hidden.user-a',
      'library.visits.user-a',
      'library.removed_defaults.user-a',
      'color_auto_backup_enabled_user-a',
      'color_auto_backup_retention_days_user-a',
      'color_auto_backup_max_bytes_user-a',
    ]) {
      expect(
        UserStorage.isDeviceLocalPreferenceKey(key),
        isFalse,
        reason: key,
      );
    }
  });

  test('PrefKeys classifies credential and scheduler keys as device-local',
      () {
    expect(PrefKeys.isDeviceLocalKey(PrefKeys.geminiRefreshToken), isTrue);
    expect(PrefKeys.isDeviceLocalKey(PrefKeys.openaiAccessToken), isTrue);
    expect(PrefKeys.isDeviceLocalKey(PrefKeys.cloudAuthToken), isTrue);
    expect(PrefKeys.isDeviceLocalKey(PrefKeys.appLockPassword), isTrue);
    expect(PrefKeys.isDeviceLocalKey(PrefKeys.appLockFailedAttempts), isTrue);
    expect(PrefKeys.isDeviceLocalKey(PrefKeys.backupIncludeAiConfig), isTrue);
    expect(PrefKeys.isDeviceLocalKey(PrefKeys.lastReportTime('steps')), isTrue);
    expect(
      PrefKeys.isDeviceLocalKey(PrefKeys.lastReportedDate('sleep')),
      isTrue,
    );
    expect(PrefKeys.isDeviceLocalKey(PrefKeys.promptOverrides), isFalse);
    expect(PrefKeys.isDeviceLocalKey(PrefKeys.dailyStepSnapshots), isFalse);
  });
}
