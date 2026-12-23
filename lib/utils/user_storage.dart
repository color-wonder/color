import 'dart:io';
import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logging/logging.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/pref_keys.dart';
import 'package:color/domain/models/llm_config.dart';
import 'package:color/domain/models/agent_config.dart';
import 'package:color/domain/models/location_context_config.dart';
import 'package:color/domain/models/hourly_checkin_config.dart';
import 'package:color/domain/models/scheduled_summary_config.dart';
import 'package:dart_agent_core/dart_agent_core.dart';
import 'package:color/domain/models/agent_definitions.dart';
import 'package:color/domain/models/app_skin.dart';
import 'package:color/l10n/supported_languages.dart';
import 'package:color/config/app_flavor.dart';
import '../l10n/app_localizations_ext.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/data/services/openai_auth_service.dart';
import 'package:color/data/services/gemini_auth_service.dart';
import 'package:color/domain/models/task_exceptions.dart';
import 'package:color/llm_client/codex_responses_client.dart';
import 'package:color/llm_client/gemini_oauth_client.dart';
import 'package:color/data/services/avatar_media_service.dart';

/// Storage location for a user's workspace.
/// Like Obsidian: app storage (default), custom device folder, or iCloud (iOS).
/// Only affects this user's workspace; logs and DB stay in app storage.
enum StorageLocation {
  /// Default: app documents directory. Workspace may be removed on uninstall.
  app,

  /// User-chosen folder on device. Workspace persists across reinstall if path is still valid.
  custom,

  /// iCloud container (iOS only). Workspace syncs across devices; persists across reinstall.
  icloud,
}

/// User storage: userId persistence and per-user workspace storage preference.
class UserStorage {
  static const _libraryPinsPrefix = 'library.pins.';
  static const _libraryHiddenPrefix = 'library.hidden.';
  static const _libraryVisitsPrefix = 'library.visits.';
  static const _libraryRemovedDefaultsPrefix = 'library.removed_defaults.';

  static Future<Set<String>> removedDefaultCategories(String user) async =>
      ((await sharedPrefs())
                  .getStringList('$_libraryRemovedDefaultsPrefix$user') ??
              const <String>[])
          .toSet();

  static Future<void> saveRemovedDefaultCategories(
      String user, Iterable<String> categories) async {
    final sorted = categories.toSet().toList()..sort();
    if (!await (await sharedPrefs())
        .setStringList('$_libraryRemovedDefaultsPrefix$user', sorted)) {
      throw StateError('Unable to save removed default categories');
    }
  }

  static Future<List<String>> libraryChoices(String user,
          {required bool pins}) async =>
      (await sharedPrefs())
          .getStringList(_libraryChoicesKey(user, pins: pins)) ??
      [];

  static Future<void> saveLibraryChoices(String user, List<String> paths,
      {required bool pins}) async {
    if (!await (await sharedPrefs())
        .setStringList(_libraryChoicesKey(user, pins: pins), paths)) {
      throw StateError('Unable to save library preference');
    }
  }

  static String _libraryChoicesKey(String user, {required bool pins}) =>
      '${pins ? _libraryPinsPrefix : _libraryHiddenPrefix}$user';

  // Bounded local history for ranking documents the user returns to.
  static Future<List<String>> libraryVisits(String user) async =>
      (await sharedPrefs()).getStringList('$_libraryVisitsPrefix$user') ?? [];

  static Future<List<String>> recordLibraryVisit(
      String user, String path) async {
    final prefs = await sharedPrefs();
    final key = '$_libraryVisitsPrefix$user';
    final next = [path, ...?prefs.getStringList(key)].take(40).toList();
    if (!await prefs.setStringList(key, next)) {
      throw StateError('Unable to save library visit');
    }
    return next;
  }

  static AppLocalizationsExt? _l10n;
  static const String userIdPreferenceKey = 'user_id';
  static const String _keyPhotoSuggestionCache = 'photo_suggestion_cache';
  static const String _keyUserAvatar = 'user_avatar';
  static const String _keyUserSignaturePrefix = 'color_user_signature_';
  static const String _keyLocationContextConfig = 'location_context_config';
  static const String _keyGeocodingCache = 'geocoding_cache';
  static const String _keyLatestSuperAgentHomeSessionIdPrefix =
      'latest_super_agent_home_session_id_';
  static const String _keyColorAgentNotificationPermissionPromptedPrefix =
      'color_agent_notification_permission_prompted_';
  static const String _keyAppSkin = 'app_skin';
  static const String _keyAppSkinFollowSystem = 'app_skin_follow_system';
  static const String _keyDayStartMinutes = 'day_start_minutes';

  /// Per-user workspace storage preference keys.
  static const String _keyStorageLocationPrefix = 'color_storage_location_';
  static const String _keyCustomDataRootPathPrefix =
      'color_custom_data_root_path_';
  static const String _keyAutoBackupEnabledPrefix =
      'color_auto_backup_enabled_';
  static const String _keyAutoBackupRetentionDaysPrefix =
      'color_auto_backup_retention_days_';
  static const String _keyAutoBackupMaxBytesPrefix =
      'color_auto_backup_max_bytes_';
  static const String _keyLastAutoBackupAtPrefix = 'color_last_auto_backup_at_';
  static const String _keyLastAutoBackupFingerprintPrefix =
      'color_last_auto_backup_fingerprint_';
  static const String _keyAndroidBackupTreeUriPrefix =
      'color_android_backup_tree_uri_';
  static const String _keyAndroidBackupTreeNamePrefix =
      'color_android_backup_tree_name_';

  static const _perUserPreferencePrefixes = [
    _keyUserSignaturePrefix,
    _keyLatestSuperAgentHomeSessionIdPrefix,
    _keyColorAgentNotificationPermissionPromptedPrefix,
    _keyStorageLocationPrefix,
    _keyCustomDataRootPathPrefix,
    _keyAutoBackupEnabledPrefix,
    _keyAutoBackupRetentionDaysPrefix,
    _keyAutoBackupMaxBytesPrefix,
    _keyLastAutoBackupAtPrefix,
    _keyLastAutoBackupFingerprintPrefix,
    _keyAndroidBackupTreeUriPrefix,
    _keyAndroidBackupTreeNamePrefix,
    _libraryPinsPrefix,
    _libraryHiddenPrefix,
    _libraryVisitsPrefix,
  ];

  /// With no account ID, every account-scoped preference is excluded.
  static bool isPreferenceForAnotherUser(String key, String? userId) =>
      _perUserPreferencePrefixes.any(
        (prefix) =>
            key.startsWith(prefix) &&
            (userId == null || key != '$prefix$userId'),
      );

  static const int defaultAutoBackupRetentionDays = 30;
  static const int autoBackupRetentionForever = -1;
  static const List<int> autoBackupRetentionDayOptions = <int>[7, 14, 30, 90];
  static const int defaultAutoBackupMaxBytes = 2 * 1024 * 1024 * 1024;
  static const List<int> autoBackupMaxBytesOptions = <int>[
    512 * 1024 * 1024,
    1024 * 1024 * 1024,
    defaultAutoBackupMaxBytes,
    5 * 1024 * 1024 * 1024,
    10 * 1024 * 1024 * 1024,
  ];

  static final Logger _logger = getLogger('UserStorage');
  static const MethodChannel _storageChannel =
      MethodChannel('com.colorlab.color/storage');

  static Future<SharedPreferences>? _prefsFuture;

  /// Override in tests. Production uses [SharedPreferences.getInstance].
  static Future<SharedPreferences> Function() prefsLoader =
      SharedPreferences.getInstance;

  /// When true, tests exercise the production cache (including error retry).
  @visibleForTesting
  static bool cachePrefsInTests = false;

  @visibleForTesting
  static void resetPrefsCache() {
    _prefsFuture = null;
    cachePrefsInTests = false;
    prefsLoader = SharedPreferences.getInstance;
  }

  /// One SharedPreferences load per process on device. Tests skip the cache
  /// so [SharedPreferences.setMockInitialValues] keeps working, unless
  /// [cachePrefsInTests] is set.
  static Future<SharedPreferences> sharedPrefs() {
    final useCache =
        cachePrefsInTests || !Platform.environment.containsKey('FLUTTER_TEST');
    if (!useCache) {
      return prefsLoader();
    }
    final existing = _prefsFuture;
    if (existing != null) return existing;

    late final Future<SharedPreferences> created;
    created = prefsLoader().then(
      (prefs) => prefs,
      onError: (Object error, StackTrace stackTrace) {
        if (identical(_prefsFuture, created)) {
          _prefsFuture = null;
        }
        Error.throwWithStackTrace(error, stackTrace);
      },
    );
    _prefsFuture = created;
    return created;
  }

  /// Get the global l10n instance
  /// Throws an exception if not initialized (should be initialized in main())
  static AppLocalizationsExt get l10n {
    if (_l10n == null) {
      throw Exception(
          'l10n not initialized. Call UserStorage.initL10n() during app initialization.');
    }
    return _l10n!;
  }

  /// Global notifier for the active locale, used to rebuild the app on change.
  static final ValueNotifier<Locale> localeNotifier =
      ValueNotifier<Locale>(const Locale('en'));

  /// Locales that have corresponding l10n files (must match app_localizations_ext).
  static const Locale fallbackLocale = Locale('en');
  static const Locale traditionalChineseLocale =
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');
  static const List<Locale> supportedLocales = supportedLanguageLocales;
  static const List<String> supportedLanguageCodes = supportedLanguageTags;

  static String localeTag(Locale locale) {
    final parts = <String>[locale.languageCode];
    if (locale.scriptCode != null && locale.scriptCode!.isNotEmpty) {
      parts.add(locale.scriptCode!);
    }
    if (locale.countryCode != null && locale.countryCode!.isNotEmpty) {
      parts.add(locale.countryCode!);
    }
    return parts.join('_');
  }

  static Locale localeFromTag(String tag) {
    final parts = tag
        .replaceAll('-', '_')
        .split('_')
        .where((part) => part.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) {
      return fallbackLocale;
    }
    if (parts.length == 1) {
      return Locale(parts[0]);
    }

    final regionOrScript = parts[1];
    if (regionOrScript.length == 4) {
      return Locale.fromSubtags(
        languageCode: parts[0],
        scriptCode: regionOrScript,
        countryCode: parts.length > 2 ? parts[2] : null,
      );
    }

    return Locale(parts[0], regionOrScript);
  }

  /// Returns [locale] if the app has l10n for it, otherwise English.
  static Locale resolveToSupportedLocale(Locale locale) {
    final normalized = locale.countryCode == 'Hant'
        ? Locale.fromSubtags(
            languageCode: locale.languageCode,
            scriptCode: locale.countryCode,
          )
        : locale;

    for (final supported in supportedLocales) {
      if (localeTag(supported) == localeTag(normalized)) {
        return supported;
      }
    }

    if (normalized.languageCode == 'zh' &&
        (normalized.scriptCode == 'Hant' ||
            normalized.countryCode == 'TW' ||
            normalized.countryCode == 'HK' ||
            normalized.countryCode == 'MO')) {
      return traditionalChineseLocale;
    }

    for (final supported in supportedLocales) {
      if (supported.languageCode == normalized.languageCode &&
          supported.scriptCode == null &&
          supported.countryCode == null) {
        return supported;
      }
    }
    return fallbackLocale;
  }

  static void _applyResolvedLocale(Locale locale) {
    _l10n = lookupAppLocalizationsExt(locale);
    if (localeNotifier.value != locale) {
      localeNotifier.value = locale;
    }
  }

  /// Initialize the global l10n instance
  /// Must be called during app initialization (in main())
  /// Uses English if the user locale has no matching l10n file.
  static Future<void> initL10n() async {
    final locale = await getLocale();
    _applyResolvedLocale(resolveToSupportedLocale(locale));
  }

  /// Get stored userId
  static Future<String?> getUserId() async {
    try {
      final prefs = await sharedPrefs();
      final userId = prefs.getString(userIdPreferenceKey);
      if (userId == null || userId.trim().isEmpty) return null;
      return userId;
    } catch (e) {
      return null;
    }
  }

  /// Save userId
  ///
  /// [userId] user-entered ID
  static Future<void> saveUser(String userId) async {
    try {
      final prefs = await sharedPrefs();
      if (!await prefs.setString(userIdPreferenceKey, userId)) {
        throw StateError('Could not save local account');
      }
    } catch (e) {
      throw Exception(UserStorage.l10n.saveUserInfoFailed(e));
    }
  }

  /// Clear user info (used on logout)
  static Future<void> clearUser() async {
    final prefs = await sharedPrefs();
    if (prefs.containsKey(userIdPreferenceKey) &&
        !await prefs.remove(userIdPreferenceKey)) {
      throw StateError('Could not clear local account');
    }
  }

  /// Personal signature shown under the user name in the personal center.
  static Future<String?> getUserSignature() async {
    try {
      final userId = await getUserId();
      if (userId == null || userId.isEmpty) return null;
      final prefs = await sharedPrefs();
      final value = prefs.getString('$_keyUserSignaturePrefix$userId');
      if (value == null || value.trim().isEmpty) return null;
      return value;
    } catch (_) {
      return null;
    }
  }

  /// Saves (or clears, when blank) the current user's personal signature.
  static Future<void> setUserSignature(String signature) async {
    final userId = await getUserId();
    if (userId == null || userId.isEmpty) {
      throw StateError('Could not save signature without an account');
    }
    final prefs = await sharedPrefs();
    final key = '$_keyUserSignaturePrefix$userId';
    final trimmed = signature.trim();
    if (trimmed.isEmpty) {
      await prefs.remove(key);
      return;
    }
    if (!await prefs.setString(key, trimmed)) {
      throw StateError('Could not save signature');
    }
  }

  static String _latestSuperAgentHomeSessionIdKey(String userId) {
    return '$_keyLatestSuperAgentHomeSessionIdPrefix$userId';
  }

  static String _colorAgentNotificationPermissionPromptedKey(String userId) {
    return '$_keyColorAgentNotificationPermissionPromptedPrefix$userId';
  }

  /// Whether [key] represents state owned by the current device/OS, secrets
  /// (API keys, OAuth tokens, app-lock material) or device-bound paths that
  /// must not cross devices through backup and restore.
  ///
  /// For example, Android notification permission is reset by the OS on a
  /// fresh install, so restoring an old "already prompted" marker could
  /// prevent the app from explaining the permission on the new device. The
  /// selected UI skin is also device-local: restoring data must not silently
  /// change the look of the device it is restored on. API keys and tokens are
  /// excluded so a shared backup never leaks credentials.
  static bool isDeviceLocalPreferenceKey(String key) {
    return key == _keyAppSkin ||
        key == _keyAppSkinFollowSystem ||
        key.startsWith(_keyColorAgentNotificationPermissionPromptedPrefix) ||
        key == _keyLLMConfigs ||
        key == _keyDefaultLLMConfigKey ||
        key == _keyLocationContextConfig ||
        key == _keyGeocodingCache ||
        key == _keyPhotoSuggestionCache ||
        key.startsWith(_keyLatestSuperAgentHomeSessionIdPrefix) ||
        key.startsWith(_keyStorageLocationPrefix) ||
        key.startsWith(_keyCustomDataRootPathPrefix) ||
        key.startsWith(_keyLastAutoBackupAtPrefix) ||
        key.startsWith(_keyLastAutoBackupFingerprintPrefix) ||
        key.startsWith(_keyAndroidBackupTreeUriPrefix) ||
        key.startsWith(_keyAndroidBackupTreeNamePrefix) ||
        key.startsWith(_keySummariesMigratedPrefix) ||
        PrefKeys.isDeviceLocalKey(key);
  }

  /// Returns the saved in-app UI skin, defaulting to [AppSkin.eyeCare] (护眼)
  /// when nothing has been stored yet or the value cannot be read.
  static Future<AppSkin> getAppSkin() async {
    try {
      final prefs = await sharedPrefs();
      return AppSkin.fromStorageValue(prefs.getString(_keyAppSkin));
    } catch (_) {
      return AppSkin.eyeCare;
    }
  }

  /// Persists the chosen UI skin. It takes effect after the app restarts.
  static Future<void> setAppSkin(AppSkin skin) async {
    final prefs = await sharedPrefs();
    await prefs.setString(_keyAppSkin, skin.storageValue);
  }

  /// Whether the skin should follow the system light / dark appearance.
  static Future<bool> getAppSkinFollowSystem() async {
    try {
      final prefs = await sharedPrefs();
      return prefs.getBool(_keyAppSkinFollowSystem) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Persists whether the skin follows the system appearance.
  static Future<void> setAppSkinFollowSystem(bool followSystem) async {
    final prefs = await sharedPrefs();
    await prefs.setBool(_keyAppSkinFollowSystem, followSystem);
  }

  /// Minutes after midnight at which the app's logical day starts.
  ///
  /// Defaults to 01:00. Stored as a portable preference so it is included in
  /// backups together with the rest of the account's settings.
  static Future<int> getDayStartMinutes() async {
    try {
      final prefs = await sharedPrefs();
      final raw = prefs.getInt(_keyDayStartMinutes);
      if (raw == null) return LogicalDay.defaultStartMinutes;
      return raw.clamp(0, LogicalDay.minutesPerDay - 1);
    } catch (_) {
      return LogicalDay.defaultStartMinutes;
    }
  }

  static Future<void> setDayStartMinutes(int minutes) async {
    final prefs = await sharedPrefs();
    await prefs.setInt(
      _keyDayStartMinutes,
      minutes.clamp(0, LogicalDay.minutesPerDay - 1),
    );
  }

  static Future<String?> getLatestSuperAgentHomeSessionId() async {
    try {
      final userId = await getUserId();
      if (userId == null || userId.isEmpty) return null;

      final prefs = await sharedPrefs();
      final sessionId =
          prefs.getString(_latestSuperAgentHomeSessionIdKey(userId))?.trim();
      return sessionId == null || sessionId.isEmpty ? null : sessionId;
    } catch (e) {
      return null;
    }
  }

  static Future<void> setLatestSuperAgentHomeSessionId(String sessionId) async {
    final normalized = sessionId.trim();
    if (normalized.isEmpty) return;

    try {
      final userId = await getUserId();
      if (userId == null || userId.isEmpty) return;

      final prefs = await sharedPrefs();
      await prefs.setString(
        _latestSuperAgentHomeSessionIdKey(userId),
        normalized,
      );
    } catch (e) {
      // Cache misses are non-fatal; callers fall back to session discovery.
    }
  }

  static Future<void> clearLatestSuperAgentHomeSessionId() async {
    try {
      final userId = await getUserId();
      if (userId == null || userId.isEmpty) return;

      final prefs = await sharedPrefs();
      await prefs.remove(_latestSuperAgentHomeSessionIdKey(userId));
    } catch (e) {
      // Cache misses are non-fatal.
    }
  }

  static Future<bool> hasPromptedColorAgentNotificationPermission() async {
    try {
      final userId = await getUserId();
      if (userId == null || userId.isEmpty) return false;

      final prefs = await sharedPrefs();
      return prefs.getBool(
            _colorAgentNotificationPermissionPromptedKey(userId),
          ) ??
          false;
    } catch (e) {
      return false;
    }
  }

  static Future<void> setColorAgentNotificationPermissionPrompted() async {
    try {
      final userId = await getUserId();
      if (userId == null || userId.isEmpty) return;

      final prefs = await sharedPrefs();
      await prefs.setBool(
        _colorAgentNotificationPermissionPromptedKey(userId),
        true,
      );
    } catch (e) {
      // Cache misses are non-fatal; callers can continue without the marker.
    }
  }

  static const String _keyHourlyCheckInEnabled = 'hourly_check_in_enabled';
  static const String _keyHourlyCheckInStartHour = 'hourly_check_in_start_hour';
  static const String _keyHourlyCheckInEndHour = 'hourly_check_in_end_hour';
  static const String _keyHourlyCheckInEndNextDay =
      'hourly_check_in_end_next_day';
  static const String _keyHourlyCheckInIntervalHours =
      'hourly_check_in_interval_hours';
  static const String _keyHourlyStatsTagSeeded = 'hourly_stats_tag_seeded';

  /// Local customization: whether the "#每时统计" default tag has been added
  /// once. Kept separate so the user can later delete the tag for good.
  static Future<bool> isHourlyStatsTagSeeded() async {
    try {
      return (await sharedPrefs()).getBool(_keyHourlyStatsTagSeeded) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> markHourlyStatsTagSeeded() async {
    try {
      await (await sharedPrefs()).setBool(_keyHourlyStatsTagSeeded, true);
    } catch (_) {
      // Non-fatal: the tag will simply be offered again next launch.
    }
  }

  static const String _keyDailyReviewEnabled = 'daily_review_enabled';
  static const String _keyDailyReviewHour = 'daily_review_hour';
  static const String _keyDailyReviewMinute = 'daily_review_minute';

  /// Loads the hourly check-in reminder config.
  ///
  /// Device-level rather than per-user: reminders fire on the device clock
  /// regardless of which workspace is active. Defaults keep the feature off
  /// until the user opts in.
  static Future<HourlyCheckInConfig> getHourlyCheckInConfig() async {
    try {
      final prefs = await sharedPrefs();
      return HourlyCheckInConfig(
        enabled: prefs.getBool(_keyHourlyCheckInEnabled) ?? false,
        startHour: prefs.getInt(_keyHourlyCheckInStartHour) ?? 8,
        endHour: prefs.getInt(_keyHourlyCheckInEndHour) ?? 22,
        endNextDay: prefs.getBool(_keyHourlyCheckInEndNextDay) ?? false,
        reviewHour: prefs.getInt(_keyDailyReviewHour) ?? 22,
        reviewMinute: prefs.getInt(_keyDailyReviewMinute) ?? 30,
        reviewEnabled: prefs.getBool(_keyDailyReviewEnabled) ?? false,
        intervalHours: prefs.getInt(_keyHourlyCheckInIntervalHours) ?? 1,
      ).sanitized();
    } catch (e) {
      return HourlyCheckInConfig.disabled;
    }
  }

  static Future<bool> saveHourlyCheckInConfig(
    HourlyCheckInConfig config,
  ) async {
    try {
      final prefs = await sharedPrefs();
      final sanitized = config.sanitized();
      await prefs.setBool(_keyHourlyCheckInEnabled, sanitized.enabled);
      await prefs.setInt(_keyHourlyCheckInStartHour, sanitized.startHour);
      await prefs.setInt(_keyHourlyCheckInEndHour, sanitized.endHour);
      await prefs.setBool(
        _keyHourlyCheckInEndNextDay,
        sanitized.endNextDay,
      );
      await prefs.setBool(_keyDailyReviewEnabled, sanitized.reviewEnabled);
      await prefs.setInt(_keyDailyReviewHour, sanitized.reviewHour);
      await prefs.setInt(_keyDailyReviewMinute, sanitized.reviewMinute);
      await prefs.setInt(
          _keyHourlyCheckInIntervalHours, sanitized.intervalHours);
      return true;
    } catch (e) {
      return false;
    }
  }

  static const String _keyScheduledSummaryRules = 'scheduled_summary_rules_v1';
  static const String _keyScheduledSummaryLastOccurrencePrefix =
      'scheduled_summary_last_occurrence_';
  static const String _keyScheduledSummaryLastAttemptPrefix =
      'scheduled_summary_last_attempt_';
  static const String _keyScheduledSummaryTagsSeeded =
      'scheduled_summary_tags_seeded';

  /// Loads the scheduled summary rules. Built-in daily/weekly/monthly rules
  /// are always present; older or hand-edited data is sanitized on read.
  static Future<List<ScheduledSummaryRule>> getScheduledSummaryRules() async {
    final defaults = ScheduledSummaryRule.defaults();
    try {
      final prefs = await sharedPrefs();
      final raw = prefs.getString(_keyScheduledSummaryRules);
      if (raw == null || raw.trim().isEmpty) return defaults;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return defaults;
      final rules = <ScheduledSummaryRule>[];
      final seen = <String>{};
      for (final item in decoded) {
        if (item is! Map) continue;
        final rule = ScheduledSummaryRule.fromJson(
          Map<String, dynamic>.from(item),
        );
        if (rule == null || !seen.add(rule.id)) continue;
        rules.add(rule);
      }
      // Make sure all built-in rules exist even after an upgrade.
      for (final builtIn in defaults) {
        if (!seen.contains(builtIn.id)) {
          rules.add(builtIn);
          seen.add(builtIn.id);
        }
      }
      return rules;
    } catch (e) {
      return defaults;
    }
  }

  /// Persists the scheduled summary rules.
  static Future<bool> saveScheduledSummaryRules(
    List<ScheduledSummaryRule> rules,
  ) async {
    try {
      final prefs = await sharedPrefs();
      final encoded = jsonEncode(
        rules.map((rule) => rule.sanitized().toJson()).toList(),
      );
      await prefs.setString(_keyScheduledSummaryRules, encoded);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// The occurrence (scheduled instant) last processed for [ruleId].
  static Future<DateTime?> getSummaryLastOccurrence(String ruleId) async {
    try {
      final prefs = await sharedPrefs();
      final raw = prefs.getString(
        '$_keyScheduledSummaryLastOccurrencePrefix$ruleId',
      );
      if (raw == null || raw.isEmpty) return null;
      return DateTime.tryParse(raw);
    } catch (e) {
      return null;
    }
  }

  static Future<void> setSummaryLastOccurrence(
    String ruleId,
    DateTime occurrence,
  ) async {
    try {
      final prefs = await sharedPrefs();
      await prefs.setString(
        '$_keyScheduledSummaryLastOccurrencePrefix$ruleId',
        occurrence.toIso8601String(),
      );
      await prefs.remove(
        '$_keyScheduledSummaryLastAttemptPrefix$ruleId',
      );
    } catch (e) {
      // Non-fatal: the run will be retried on the next check.
    }
  }

  /// Last failed/skipped attempt timestamp, used for retry throttling.
  static Future<DateTime?> getSummaryLastAttempt(String ruleId) async {
    try {
      final prefs = await sharedPrefs();
      final raw = prefs.getString(
        '$_keyScheduledSummaryLastAttemptPrefix$ruleId',
      );
      if (raw == null || raw.isEmpty) return null;
      return DateTime.tryParse(raw);
    } catch (e) {
      return null;
    }
  }

  static Future<void> setSummaryLastAttempt(
    String ruleId,
    DateTime attemptedAt,
  ) async {
    try {
      final prefs = await sharedPrefs();
      await prefs.setString(
        '$_keyScheduledSummaryLastAttemptPrefix$ruleId',
        attemptedAt.toIso8601String(),
      );
    } catch (e) {
      // Non-fatal.
    }
  }

  static Future<bool> isScheduledSummaryTagsSeeded() async {
    try {
      return (await sharedPrefs()).getBool(_keyScheduledSummaryTagsSeeded) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> markScheduledSummaryTagsSeeded() async {
    try {
      await (await sharedPrefs()).setBool(_keyScheduledSummaryTagsSeeded, true);
    } catch (_) {
      // Non-fatal: the tags will simply be offered again next launch.
    }
  }

  static const String _keySummariesMigratedPrefix = 'summaries_migrated_';

  /// Whether legacy summary cards have already been migrated for [userId].
  static Future<bool> isSummariesMigrated(String userId) async {
    try {
      return (await sharedPrefs())
              .getBool('$_keySummariesMigratedPrefix$userId') ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> markSummariesMigrated(String userId) async {
    try {
      await (await sharedPrefs())
          .setBool('$_keySummariesMigratedPrefix$userId', true);
    } catch (_) {
      // Non-fatal: migration will be retried on the next launch.
    }
  }

  /// Check if user is saved
  static Future<bool> hasUser() async {
    final userId = await getUserId();
    return userId != null && userId.isNotEmpty;
  }

  static const String _keyLLMConfigs = 'llm_client_configs';
  static const String _keyDefaultLLMConfigKey = 'default_llm_config_key';

  /// AI 模型配置相关的偏好键（服务商、API Key 与默认模型）。
  ///
  /// 默认按设备本地处理、不进入备份；只有用户在「备份与恢复」里打开
  /// 「备份包含 AI 配置」后，备份服务才会把这两个键写进备份
  /// （备份文件带专用标记，恢复时仅接受带标记的备份）。
  static const Set<String> aiConfigPreferenceKeys = {
    _keyLLMConfigs,
    _keyDefaultLLMConfigKey,
  };

  /// 备份是否携带 AI 模型配置（含明文 API Key），设备本地，默认关。
  static Future<bool> getBackupIncludeAiConfig() async {
    try {
      final prefs = await sharedPrefs();
      return prefs.getBool(PrefKeys.backupIncludeAiConfig) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 设置备份是否携带 AI 模型配置（含明文 API Key）。
  static Future<void> setBackupIncludeAiConfig(bool value) async {
    final prefs = await sharedPrefs();
    await prefs.setBool(PrefKeys.backupIncludeAiConfig, value);
  }

  /// Get stored LLM config list. Creates default config if none.
  static Future<List<LLMConfig>> getLLMConfigs() async {
    try {
      final prefs = await sharedPrefs();
      final jsonString = prefs.getString(_keyLLMConfigs);

      List<LLMConfig> configs = [];
      if (jsonString != null) {
        final List<dynamic> jsonList = jsonDecode(jsonString);
        configs = jsonList.map((j) => LLMConfig.fromJson(j)).toList();
      }

      // Ensure default Gpt config exists
      bool changed = false;
      if (!configs.any((c) => c.key == LLMConfig.defaultClientKey)) {
        configs.add(LLMConfig.createDefaultClientConfig());
        changed = true;
      }

      // if changed (e.g. default config added), save back
      if (changed) {
        await saveLLMConfigs(configs);
      }

      return configs;
    } catch (e) {
      // on error return default list
      return [];
    }
  }

  /// Save LLM config list
  static Future<void> saveLLMConfigs(List<LLMConfig> configs) async {
    try {
      final prefs = await sharedPrefs();
      final jsonString = jsonEncode(configs.map((c) => c.toJson()).toList());
      await prefs.setString(_keyLLMConfigs, jsonString);

      final defaultKey = prefs.getString(_keyDefaultLLMConfigKey);
      if (defaultKey != null && !configs.any((c) => c.key == defaultKey)) {
        if (configs.any((c) => c.key == LLMConfig.defaultClientKey)) {
          await prefs.setString(
              _keyDefaultLLMConfigKey, LLMConfig.defaultClientKey);
        } else {
          await prefs.remove(_keyDefaultLLMConfigKey);
        }
      }
    } catch (e) {
      throw Exception(UserStorage.l10n.saveLlmConfigFailed(e));
    }
  }

  /// Get the globally selected default LLM config key.
  ///
  /// Agents without an explicit model selection use this key. The legacy
  /// `default` config remains the fallback so existing installs keep working.
  static Future<String> getDefaultLLMConfigKey() async {
    try {
      final prefs = await sharedPrefs();
      final configs = await getLLMConfigs();
      final storedKey = prefs.getString(_keyDefaultLLMConfigKey);

      if (storedKey != null && configs.any((c) => c.key == storedKey)) {
        return storedKey;
      }

      final fallbackKey =
          configs.any((c) => c.key == LLMConfig.defaultClientKey)
              ? LLMConfig.defaultClientKey
              : configs.isNotEmpty
                  ? configs.first.key
                  : LLMConfig.defaultClientKey;

      if (configs.any((c) => c.key == fallbackKey)) {
        await prefs.setString(_keyDefaultLLMConfigKey, fallbackKey);
      }
      return fallbackKey;
    } catch (e) {
      return LLMConfig.defaultClientKey;
    }
  }

  /// Set the globally selected default LLM config key.
  static Future<void> setDefaultLLMConfigKey(String configKey) async {
    final configs = await getLLMConfigs();
    final exists = configs.any((c) => c.key == configKey);
    if (!exists) {
      final availableKeys = configs.map((c) => c.key).join(', ');
      throw Exception(
          'Invalid default LLM Config Key: $configKey. Available keys: $availableKeys');
    }

    final prefs = await sharedPrefs();
    await prefs.setString(_keyDefaultLLMConfigKey, configKey);
  }

  static const String _keyLanguage = 'language';

  /// Get the preferred prompt locale for LLM interactions
  ///
  /// Returns the stored prompt locale preference, defaulting to the user's
  /// system locale if not set.
  static Future<Locale> getLocale() async {
    final defaultLocale = AppFlavor.isCN
        ? const Locale('zh')
        : PlatformDispatcher.instance.locale;
    try {
      final prefs = await sharedPrefs();
      final languageString = prefs.getString(_keyLanguage);
      if (languageString == null) {
        return defaultLocale;
      }

      // Parse locale string (format: "zh", "zh_Hant", or "zh_Hant_TW").
      return localeFromTag(languageString);
    } catch (e) {
      // Default to system locale on error, except CN builds default to zh.
      return defaultLocale;
    }
  }

  /// Set the preferred prompt locale for LLM interactions
  ///
  /// [locale] The prompt locale to use
  static Future<void> setLocale(Locale locale) async {
    try {
      final resolved = resolveToSupportedLocale(locale);
      final prefs = await sharedPrefs();
      await prefs.setString(_keyLanguage, localeTag(resolved));
      _applyResolvedLocale(resolved);
    } catch (e) {
      // Ignore errors
    }
  }

  static const String _keyAgentConfigs = 'agent_configs';
  static const String _keySuperAgentRunMode = 'super_agent_run_mode';

  /// Persisted run mode for the SuperAgent home entry ('auto' | 'confirm' |
  /// 'read_only'). Defaults to 'auto'.
  static Future<String> getSuperAgentRunMode() async {
    try {
      final prefs = await sharedPrefs();
      return prefs.getString(_keySuperAgentRunMode) ?? 'auto';
    } catch (e) {
      return 'auto';
    }
  }

  static Future<void> setSuperAgentRunMode(String value) async {
    try {
      final prefs = await sharedPrefs();
      await prefs.setString(_keySuperAgentRunMode, value);
    } catch (e) {
      // Non-fatal: mode falls back to in-memory state for this session.
    }
  }

  /// Get specified agent config
  static Future<AgentConfig> getAgentConfig(String agentId) async {
    try {
      final prefs = await sharedPrefs();
      final jsonString = prefs.getString('${_keyAgentConfigs}_$agentId');

      if (jsonString != null) {
        return AgentConfig.fromJson(jsonDecode(jsonString));
      }
    } catch (e) {
      // Ignore errors
    }
    // Default config
    return const AgentConfig();
  }

  /// Save specified agent config
  static Future<void> saveAgentConfig(
      String agentId, AgentConfig config) async {
    final allConfigs = await getLLMConfigs();
    final availableKeys = allConfigs.map((c) => c.key).join(', ');

    // Validate llmConfigKey if present
    if (config.llmConfigKey != null && config.llmConfigKey!.isNotEmpty) {
      final exists = allConfigs.any((c) => c.key == config.llmConfigKey);
      if (!exists) {
        throw Exception(
            'Invalid LLM Config Key: ${config.llmConfigKey}. Available keys: $availableKeys');
      }
    }

    try {
      final prefs = await sharedPrefs();
      final jsonString = jsonEncode(config.toJson());
      await prefs.setString('${_keyAgentConfigs}_$agentId', jsonString);
    } catch (e) {
      if (e.toString().contains('Invalid LLM Config Key')) {
        rethrow;
      }
      throw Exception('Failed to save agent config: $e');
    }
  }

  static Future<LocationContextConfig> getLocationContextConfig() async {
    try {
      final prefs = await sharedPrefs();
      final jsonString = prefs.getString(_keyLocationContextConfig);
      if (jsonString == null || jsonString.isEmpty) {
        return const LocationContextConfig();
      }
      return LocationContextConfig.fromJson(
        jsonDecode(jsonString) as Map<String, dynamic>,
      );
    } catch (e) {
      _logger.warning('Failed to load location context config: $e');
      return const LocationContextConfig();
    }
  }

  static Future<void> saveLocationContextConfig(
    LocationContextConfig config,
  ) async {
    try {
      final prefs = await sharedPrefs();
      await prefs.setString(
        _keyLocationContextConfig,
        jsonEncode(config.toJson()),
      );
    } catch (e) {
      throw Exception('Failed to save location context config: $e');
    }
  }

  static Future<Map<String, dynamic>> getGeocodingCache() async {
    try {
      final prefs = await sharedPrefs();
      final jsonString = prefs.getString(_keyGeocodingCache);
      if (jsonString == null || jsonString.isEmpty) return {};
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      _logger.warning('Failed to load geocoding cache: $e');
      return {};
    }
  }

  static Future<void> saveGeocodingCache(Map<String, dynamic> cache) async {
    try {
      final prefs = await sharedPrefs();
      await prefs.setString(_keyGeocodingCache, jsonEncode(cache));
    } catch (e) {
      _logger.warning('Failed to save geocoding cache: $e');
    }
  }

  /// Reset LLM config to default
  static Future<void> resetLLMConfigs() async {
    try {
      final prefs = await sharedPrefs();
      await prefs.remove(_keyLLMConfigs);
      await prefs.remove(_keyDefaultLLMConfigKey);
      // Force reload to ensure defaults are re-populated
      await getLLMConfigs();
    } catch (e) {
      throw Exception('Failed to reset LLM configs: $e');
    }
  }

  /// Reset all agent configs to default
  static Future<void> resetAllAgentConfigs() async {
    try {
      final prefs = await sharedPrefs();
      final keys = prefs.getKeys();
      for (final key in keys) {
        if (key.startsWith('${_keyAgentConfigs}_')) {
          await prefs.remove(key);
        }
      }
    } catch (e) {
      throw Exception('Failed to reset agent configs: $e');
    }
  }

  /// Helper: Get the effective LLMConfig for an agent.
  /// If [defaultClientKey] is provided, it is used as the fallback/verification target.
  /// If the agent has no config, or the config key is invalid:
  /// - If [defaultClientKey] is provided, tries to use that.
  /// - If still not found, THROWS Exception (strict mode).
  static Future<LLMConfig> getAgentLLMConfig(String agentId,
      {String? defaultClientKey}) async {
    final agentConfig = await getAgentConfig(agentId);
    final allConfigs = await getLLMConfigs();

    String? keyToUse = agentConfig.llmConfigKey;

    // If no user-set key, use the provided default for this agent
    if (keyToUse == null || keyToUse.isEmpty) {
      keyToUse = defaultClientKey == LLMConfig.defaultClientKey
          ? await getDefaultLLMConfigKey()
          : defaultClientKey;
    }

    if (keyToUse == null) {
      throw Exception(
          'No LLM config found for agent $agentId and no default key provided.');
    }

    try {
      return allConfigs.firstWhere((c) => c.key == keyToUse);
    } catch (e) {
      throw Exception(
          'LLM config not found for agent $agentId (key: $keyToUse)');
    }
  }

  /// Build an [LLMClient] and [ModelConfig] directly from an [LLMConfig].
  ///
  /// This is the core factory used by [getAgentLLMResources] and can also be
  /// called standalone (e.g. for model connectivity tests with unsaved configs).
  /// Throws on invalid config or missing credentials.
  static Future<({LLMClient client, ModelConfig modelConfig})>
      buildLLMResources(LLMConfig llmConfig) async {
    // Use proxy URL from LLM config if set
    String? proxyUrl = llmConfig.proxyUrl;

    LLMClient client;
    switch (llmConfig.type) {
      case LLMConfig.typeGemini:
        final effectiveApiKey = llmConfig.getEffectiveApiKey();
        if (effectiveApiKey.isEmpty) {
          throw InvalidModelConfigException(
            'LLM API Key is empty',
            InvalidModelConfigReason.emptyApiKey,
          );
        }
        client = GeminiClient(
          apiKey: effectiveApiKey,
          proxyUrl: proxyUrl,
        );
        break;
      case LLMConfig.typeGeminiOauth:
        final accessToken = await GeminiAuthService.getValidAccessToken();
        if (accessToken == null) {
          throw InvalidModelConfigException(
            'Gemini OAuth not authorized.',
            InvalidModelConfigReason.oauth,
          );
        }
        client = GeminiOAuthClient(
          proxyUrl: proxyUrl,
        );
        break;
      case LLMConfig.typeResponses:
        final effectiveApiKey = llmConfig.getEffectiveApiKey();
        if (effectiveApiKey.isEmpty) {
          throw InvalidModelConfigException(
            'LLM API Key is empty',
            InvalidModelConfigReason.emptyApiKey,
          );
        }
        client = ResponsesClient(
          apiKey: effectiveApiKey,
          baseUrl: llmConfig.baseUrl,
          proxyUrl: proxyUrl,
        );
        break;
      case LLMConfig.typeChatCompletion:
        final effectiveApiKey = llmConfig.getEffectiveApiKey();
        if (effectiveApiKey.isEmpty) {
          throw InvalidModelConfigException(
            'LLM API Key is empty',
            InvalidModelConfigReason.emptyApiKey,
          );
        }
        client = OpenAIClient(
          apiKey: effectiveApiKey,
          baseUrl: llmConfig.baseUrl,
          proxyUrl: proxyUrl,
        );
        break;
      case LLMConfig.typeClaude:
        final effectiveApiKey = llmConfig.getEffectiveApiKey();
        if (effectiveApiKey.isEmpty) {
          throw InvalidModelConfigException(
            'LLM API Key is empty',
            InvalidModelConfigReason.emptyApiKey,
          );
        }
        client = ClaudeClient(
          apiKey: effectiveApiKey,
          baseUrl: llmConfig.baseUrl.isNotEmpty
              ? llmConfig.baseUrl
              : 'https://api.anthropic.com',
          proxyUrl: proxyUrl,
        );
        break;
      case LLMConfig.typeBedrockClaude:
        final extra = llmConfig.extra;
        final accessKeyId = extra['accessKeyId'] as String? ?? '';
        final secretAccessKey = extra['secretAccessKey'] as String? ?? '';
        final region = extra['region'] as String? ?? 'us-west-2';

        if (accessKeyId.isEmpty || secretAccessKey.isEmpty) {
          throw Exception(
              'Bedrock validation failed: accessKeyId or secretAccessKey is empty');
        }

        client = BedrockClaudeClient(
          region: region,
          accessKeyId: accessKeyId,
          secretAccessKey: secretAccessKey,
          proxyUrl: proxyUrl,
        );
        break;
      case LLMConfig.typeOpenAiOauth:
        final tokens = await OpenAiAuthService.getSavedTokens();
        if (tokens == null) {
          throw InvalidModelConfigException(
            'OpenAI OAuth not authorized.',
            InvalidModelConfigReason.oauth,
          );
        }
        client = CodexResponsesClient(
          accessToken: tokens['accessToken'] as String,
          accountId: tokens['accountId'] as String?,
          baseUrl: llmConfig.baseUrl.isNotEmpty
              ? llmConfig.baseUrl
              : 'https://chatgpt.com/backend-api/codex',
          proxyUrl: proxyUrl,
        );
        break;
      // Providers compatible with OpenAI Chat Completions
      case LLMConfig.typeKimi:
      case LLMConfig.typeQwen:
      case LLMConfig.typeZhipu:
      case LLMConfig.typeDeepSeek:
      case LLMConfig.typeOpenRouter:
      case LLMConfig.typeOllama:
      case LLMConfig.typeColor:
        client = OpenAIClient(
          apiKey: llmConfig.getEffectiveApiKey(),
          baseUrl: llmConfig.baseUrl,
          proxyUrl: proxyUrl,
        );
        break;
      case LLMConfig.typeCustom:
        final baseUrl = llmConfig.type == LLMConfig.typeCustom
            ? llmConfig.baseUrl.trim().replaceFirst(RegExp(r'/+$'), '')
            : llmConfig.baseUrl;
        final allowSelfSignedCert = llmConfig.allowSelfSignedCert;
        client = OpenAIClient(
          apiKey: llmConfig.getEffectiveApiKey(),
          baseUrl: baseUrl,
          proxyUrl: allowSelfSignedCert ? null : proxyUrl,
          client: allowSelfSignedCert
              ? _createTrustedDio(proxyUrl: proxyUrl)
              : null,
        );
        break;
      // Seed (Doubao) is compatible with OpenAI Responses API
      case LLMConfig.typeSeed:
        client = ResponsesClient(
          apiKey: llmConfig.getEffectiveApiKey(),
          baseUrl: llmConfig.baseUrl,
          proxyUrl: proxyUrl,
        );
        break;
      // MiniMax and MIMO are compatible with Anthropic API
      case LLMConfig.typeMinimax:
      case LLMConfig.typeMimo:
        client = ClaudeClient(
          apiKey: llmConfig.getEffectiveApiKey(),
          baseUrl: llmConfig.baseUrl,
          proxyUrl: proxyUrl,
        );
        break;
      default:
        throw InvalidModelConfigException(
          'Unknown LLM type: ${llmConfig.type}',
          InvalidModelConfigReason.other,
        );
    }

    // Create ModelConfig
    final modelConfig = ModelConfig(
      model: llmConfig.modelId,
      maxTokens: llmConfig.maxTokens,
      temperature: llmConfig.temperature,
      topP: llmConfig.topP,
      extra: llmConfig.extra,
    );

    return (client: client, modelConfig: modelConfig);
  }

  /// Get both the LLMClient and ModelConfig for an agent.
  /// This centralized method handles client creation and model configuration mapping.
  /// [defaultClientKey] specifies which default config to use if the agent hasn't selected one.
  static Future<({LLMClient client, ModelConfig modelConfig})>
      getAgentLLMResources(String agentId, {String? defaultClientKey}) async {
    final llmConfig =
        await getAgentLLMConfig(agentId, defaultClientKey: defaultClientKey);

    if (!llmConfig.isValid) {
      final reason = llmConfig.configurationProblem ??
          InvalidModelConfigReason.notConfigured;
      final detail = switch (reason) {
        InvalidModelConfigReason.emptyApiKey => 'LLM API Key is empty',
        InvalidModelConfigReason.other when llmConfig.baseUrl.isEmpty =>
          'LLM base URL is empty',
        _ => 'The LLM configuration for $agentId is invalid.',
      };
      EventBusService.instance.emitEvent(InvalidModelConfigMessage(
        agentId: AgentDefinitions.displayNames[agentId] ?? agentId,
        configKey: llmConfig.key,
        reason: reason,
        detail: detail,
      ));
      throw InvalidModelConfigException(detail, reason);
    }

    return buildLLMResources(llmConfig);
  }

  /// Get photo suggestion cache
  static Future<Map<String, dynamic>> getPhotoSuggestionCache() async {
    try {
      final prefs = await sharedPrefs();
      final jsonString = prefs.getString(_keyPhotoSuggestionCache);
      if (jsonString == null) return {};
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      return {};
    }
  }

  /// Save photo suggestion cache
  static Future<void> savePhotoSuggestionCache(
      Map<String, dynamic> cache) async {
    try {
      final prefs = await sharedPrefs();
      await prefs.setString(_keyPhotoSuggestionCache, jsonEncode(cache));
    } catch (e) {
      // ignore error
    }
  }

  /// Default avatar seed for DiceBear Notionists style.
  static const String defaultAvatarSeed = 'Felix';

  /// Legacy emoji avatar options — kept for migration detection only.
  static const List<String> avatarOptions = ['Felix'];

  /// Get stored user avatar. Returns null if not set.
  /// Automatically migrates legacy emoji avatars to DiceBear seeds.
  static Future<String?> getUserAvatar() async {
    try {
      final prefs = await sharedPrefs();
      final avatar = prefs.getString(_keyUserAvatar);
      if (avatar != null && _isLegacyEmoji(avatar)) {
        // Migrate: replace emoji with user's nickname as seed
        final userId = prefs.getString(userIdPreferenceKey);
        final seed =
            (userId != null && userId.isNotEmpty) ? userId : defaultAvatarSeed;
        await prefs.setString(_keyUserAvatar, seed);
        AvatarMediaService.precacheDiceBearAvatar(seed);
        return seed;
      }
      return avatar;
    } catch (e) {
      return null;
    }
  }

  /// Check if a stored avatar is a legacy emoji (not a DiceBear seed).
  static bool _isLegacyEmoji(String s) {
    if (s.isEmpty) return false;
    // Emoji strings are short and contain non-ASCII codepoints
    return s.runes.length <= 7 && s.runes.any((r) => r > 255);
  }

  /// Save user avatar selection and cache the SVG locally.
  static Future<void> saveUserAvatar(String avatar) async {
    try {
      final prefs = await sharedPrefs();
      await prefs.setString(_keyUserAvatar, avatar);
      AvatarMediaService.precacheDiceBearAvatar(avatar);
    } catch (e) {
      // ignore error
    }
  }

  // ----- Per-user workspace data root (app / custom folder / iCloud) -----

  /// Resolve data root for [userId]. Used at init so this user's workspace lives under this path.
  /// When [userId] is null, returns app dir (e.g. before login). Logs/DB are always in app dir.
  static Future<String> resolveDataRoot(String? userId) async {
    if (userId == null || userId.isEmpty) {
      final dir = await getApplicationDocumentsDirectory();
      return dir.path;
    }
    final prefs = await sharedPrefs();
    final locationIndex = prefs.getInt(_keyStorageLocationPrefix + userId);
    final location = locationIndex != null
        ? StorageLocation
            .values[locationIndex.clamp(0, StorageLocation.values.length - 1)]
        : StorageLocation.app;

    switch (location) {
      case StorageLocation.app:
        final dir = await getApplicationDocumentsDirectory();
        return dir.path;

      case StorageLocation.custom:
        if (Platform.isIOS) {
          _logger.warning(
              'Custom device folder is not supported on iOS, falling back to app dir');
          final appDir = await getApplicationDocumentsDirectory();
          return appDir.path;
        }
        final path = prefs.getString(_keyCustomDataRootPathPrefix + userId);
        if (path != null && path.isNotEmpty) {
          final dir = Directory(path);
          if (await dir.exists()) {
            return path;
          }
          _logger.warning(
              'Custom data root no longer exists for user $userId: $path, falling back to app dir');
        }
        final appDir = await getApplicationDocumentsDirectory();
        return appDir.path;

      case StorageLocation.icloud:
        if (!Platform.isIOS) {
          _logger.warning(
              'iCloud is only supported on iOS, falling back to app dir');
          final dir = await getApplicationDocumentsDirectory();
          return dir.path;
        }
        try {
          final path = await _getICloudContainerPath();
          _logger.info('iCloud container path: $path');
          if (path != null && path.isNotEmpty) {
            // One-time migration: move data from container root to Documents/
            await migrateICloudToDocumentsIfNeeded(path);
            // iOS Files app only shows files inside the Documents/ subfolder
            // of the iCloud container. Root-level files are hidden.
            final documentsPath = '$path/Documents';
            final dir = Directory(documentsPath);
            if (!await dir.exists()) {
              await dir.create(recursive: true);
            }
            return documentsPath;
          }
        } catch (e, st) {
          _logger.warning('Failed to get iCloud path: $e', e, st);
        }
        _logger
            .warning('iCloud path resolution failed, falling back to app dir');
        final appDir = await getApplicationDocumentsDirectory();
        return appDir.path;
    }
  }

  /// Get storage location preference for [userId].
  static Future<StorageLocation> getWorkspaceStorageLocation(
      String userId) async {
    final prefs = await sharedPrefs();
    final index = prefs.getInt(_keyStorageLocationPrefix + userId);
    if (index == null) return StorageLocation.app;
    return StorageLocation
        .values[index.clamp(0, StorageLocation.values.length - 1)];
  }

  /// Get custom data root path for [userId] if set; otherwise null.
  static Future<String?> getCustomDataRootPath(String userId) async {
    final prefs = await sharedPrefs();
    return prefs.getString(_keyCustomDataRootPathPrefix + userId);
  }

  static Future<void> setWorkspaceStorage(
      String userId, StorageLocation location,
      {String? customPath}) {
    switch (location) {
      case StorageLocation.app:
        return setWorkspaceStorageToApp(userId);
      case StorageLocation.icloud:
        return setWorkspaceStorageToICloud(userId);
      case StorageLocation.custom:
        if (customPath == null || customPath.isEmpty) {
          throw ArgumentError('Missing custom workspace path');
        }
        return setWorkspaceStorageToCustom(userId, customPath);
    }
  }

  /// Set workspace storage to app (default) for [userId].
  static Future<void> setWorkspaceStorageToApp(String userId) async {
    final prefs = await sharedPrefs();
    await prefs.setInt(
        _keyStorageLocationPrefix + userId, StorageLocation.app.index);
  }

  /// Set workspace storage to custom directory for [userId]. [absolutePath] must be an existing directory path.
  static Future<void> setWorkspaceStorageToCustom(
      String userId, String absolutePath) async {
    if (Platform.isIOS) {
      throw UnsupportedError(
          'Custom device folder is not supported on iOS. Use app storage or iCloud.');
    }
    final prefs = await sharedPrefs();
    await prefs.setString(_keyCustomDataRootPathPrefix + userId, absolutePath);
    await prefs.setInt(
        _keyStorageLocationPrefix + userId, StorageLocation.custom.index);
  }

  /// Set workspace storage to iCloud for [userId] (iOS only). No-op on other platforms.
  static Future<void> setWorkspaceStorageToICloud(String userId) async {
    if (!Platform.isIOS) return;
    final prefs = await sharedPrefs();
    await prefs.setInt(
        _keyStorageLocationPrefix + userId, StorageLocation.icloud.index);
  }

  /// Whether automatic local snapshots are enabled for [userId].
  static Future<bool> isAutoBackupEnabled(String userId) async {
    final prefs = await sharedPrefs();
    return prefs.getBool(_keyAutoBackupEnabledPrefix + userId) ?? false;
  }

  static Future<void> setAutoBackupEnabled(String userId, bool enabled) async {
    final prefs = await sharedPrefs();
    await prefs.setBool(_keyAutoBackupEnabledPrefix + userId, enabled);
  }

  /// Number of days to keep automatic backups for [userId].
  ///
  /// Returns `null` when the user explicitly chooses to keep automatic backups
  /// forever. Missing or invalid values fall back to 30 days.
  static Future<int?> getAutoBackupRetentionDays(String userId) async {
    final prefs = await sharedPrefs();
    final value = prefs.getInt(_keyAutoBackupRetentionDaysPrefix + userId);
    if (value == autoBackupRetentionForever) return null;
    if (value == null || value <= 0) return defaultAutoBackupRetentionDays;
    return value;
  }

  static Future<void> setAutoBackupRetentionDays(
    String userId,
    int? days,
  ) async {
    if (days != null && days <= 0) {
      throw ArgumentError.value(days, 'days', 'must be positive or null');
    }

    final prefs = await sharedPrefs();
    await prefs.setInt(
      _keyAutoBackupRetentionDaysPrefix + userId,
      days ?? autoBackupRetentionForever,
    );
  }

  /// Total size cap for automatic backups. Invalid values fall back to 2 GB.
  static Future<int> getAutoBackupMaxBytes(String userId) async {
    final prefs = await sharedPrefs();
    final value = prefs.getInt(_keyAutoBackupMaxBytesPrefix + userId);
    if (value == null || value <= 0) return defaultAutoBackupMaxBytes;
    return value;
  }

  static Future<void> setAutoBackupMaxBytes(
    String userId,
    int bytes,
  ) async {
    if (bytes <= 0) {
      throw ArgumentError.value(bytes, 'bytes', 'must be positive');
    }

    final prefs = await sharedPrefs();
    await prefs.setInt(_keyAutoBackupMaxBytesPrefix + userId, bytes);
  }

  static Future<DateTime?> getLastAutoBackupAt(String userId) async {
    final prefs = await sharedPrefs();
    final value = prefs.getString(_keyLastAutoBackupAtPrefix + userId);
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }

  static Future<String?> getLastAutoBackupFingerprint(String userId) async {
    final prefs = await sharedPrefs();
    return prefs.getString(_keyLastAutoBackupFingerprintPrefix + userId);
  }

  static Future<void> setLastAutoBackupMetadata(
    String userId, {
    required DateTime createdAt,
    required String fingerprint,
  }) async {
    final prefs = await sharedPrefs();
    await prefs.setString(
        _keyLastAutoBackupAtPrefix + userId, createdAt.toIso8601String());
    await prefs.setString(
        _keyLastAutoBackupFingerprintPrefix + userId, fingerprint);
  }

  static Future<String?> getAndroidBackupTreeUri(String userId) async {
    final prefs = await sharedPrefs();
    return prefs.getString(_keyAndroidBackupTreeUriPrefix + userId);
  }

  static Future<String?> getAndroidBackupTreeName(String userId) async {
    final prefs = await sharedPrefs();
    return prefs.getString(_keyAndroidBackupTreeNamePrefix + userId);
  }

  static Future<void> setAndroidBackupTree({
    required String userId,
    required String treeUri,
    required String displayName,
  }) async {
    final prefs = await sharedPrefs();
    await prefs.setString(_keyAndroidBackupTreeUriPrefix + userId, treeUri);
    await prefs.setString(
        _keyAndroidBackupTreeNamePrefix + userId, displayName);
  }

  static Future<void> clearAndroidBackupTree(String userId) async {
    final prefs = await sharedPrefs();
    await prefs.remove(_keyAndroidBackupTreeUriPrefix + userId);
    await prefs.remove(_keyAndroidBackupTreeNamePrefix + userId);
  }

  /// Whether iCloud storage is available (iOS with iCloud capability).
  static Future<bool> isICloudAvailable() async {
    if (!Platform.isIOS) return false;
    try {
      final path = await _getICloudContainerPath();
      return path != null && path.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Resolve the user-visible iCloud Documents folder, if available.
  static Future<String?> resolveICloudDocumentsPath() async {
    if (!Platform.isIOS) return null;
    final path = await _getICloudContainerPath();
    if (path == null || path.isEmpty) return null;
    final documentsPath = '$path/Documents';
    final dir = Directory(documentsPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return documentsPath;
  }

  static Future<String?> _getICloudContainerPath() async {
    try {
      final String? path =
          await _storageChannel.invokeMethod<String>('getICloudContainerPath');
      return path;
    } on PlatformException catch (e) {
      _logger.warning(
          'Platform error getting iCloud path: ${e.code} ${e.message}');
      return null;
    }
  }

  /// Migrate iCloud workspace from container root to Documents/ subfolder.
  ///
  /// Before this fix, data was stored at the iCloud container root, which is
  /// invisible in the iOS Files app. The correct location is container/Documents/.
  /// This runs once per user and is a no-op if already migrated or no old data exists.
  static Future<void> migrateICloudToDocumentsIfNeeded(
      String containerPath) async {
    const migrationFlag = 'icloud_documents_migration_done';
    final prefs = await sharedPrefs();
    if (prefs.getBool(migrationFlag) == true) return;

    final documentsPath = '$containerPath/Documents';
    final oldDir = Directory(containerPath);
    final newDir = Directory(documentsPath);

    // Check if there's anything worth migrating at the root level
    // (skip system dirs like .Trash, tmp, etc.)
    final List<FileSystemEntity> rootEntities;
    try {
      rootEntities = await oldDir.list().where((e) {
        final name = e.path.split('/').last;
        return !name.startsWith('.') && name != 'Documents';
      }).toList();
    } catch (e) {
      _logger.warning('iCloud migration: failed to list root dir: $e');
      await prefs.setBool(migrationFlag, true);
      return;
    }

    if (rootEntities.isEmpty) {
      // Nothing to migrate
      await prefs.setBool(migrationFlag, true);
      return;
    }

    _logger.info(
        'iCloud migration: moving ${rootEntities.length} items to Documents/');

    if (!await newDir.exists()) {
      await newDir.create(recursive: true);
    }

    for (final entity in rootEntities) {
      final name = entity.path.split('/').last;
      final destination = '$documentsPath/$name';
      try {
        await entity.rename(destination);
        _logger.info('iCloud migration: moved $name');
      } catch (e) {
        _logger.warning('iCloud migration: failed to move $name: $e');
      }
    }

    await prefs.setBool(migrationFlag, true);
    _logger.info('iCloud migration: complete');
  }

  /// Reset this installation's settings and keep other accounts' workspace preferences.
  static Future<void> clearAllData({required String userId}) async {
    final prefs = await sharedPrefs();
    for (final key in prefs.getKeys()) {
      if (key == userIdPreferenceKey ||
          isPreferenceForAnotherUser(key, userId)) {
        continue;
      }
      if (!await prefs.remove(key)) {
        throw StateError('Could not reset local settings');
      }
    }
    if (!await prefs.remove(userIdPreferenceKey)) {
      throw StateError('Could not clear local account');
    }
  }

  /// Check if user has given consent for LLM data sharing with a specific provider.
  static Future<bool> hasLLMConsent({String? providerType}) async {
    try {
      final prefs = await sharedPrefs();
      // Check global consent first (legacy)
      if (prefs.getBool('llm_data_sharing_consent') == true &&
          providerType == null) {
        return true;
      }
      // Check per-provider consent
      if (providerType != null) {
        return prefs.getBool('llm_consent_$providerType') ?? false;
      }
      return prefs.getBool('llm_data_sharing_consent') ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Save LLM data sharing consent for a specific provider.
  static Future<void> saveLLMConsent(bool consent,
      {String? providerType}) async {
    try {
      final prefs = await sharedPrefs();
      await prefs.setBool('llm_data_sharing_consent', consent);
      if (providerType != null) {
        await prefs.setBool('llm_consent_$providerType', consent);
      }
    } catch (e) {
      _logger.warning('Failed to save LLM consent: $e');
    }
  }
}

/// Creates a Dio client that accepts self-signed certificates, optionally via
/// an explicit HTTP proxy. Used only when the user opts in for custom APIs.
Dio _createTrustedDio({String? proxyUrl}) {
  final dio = Dio();
  (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
    final httpClient = HttpClient();
    httpClient.badCertificateCallback = (cert, host, port) => true;
    final raw = proxyUrl?.trim() ?? '';
    if (raw.isNotEmpty) {
      final normalized = raw.contains('://') ? raw : 'http://$raw';
      final uri = Uri.tryParse(normalized);
      if (uri != null && uri.host.isNotEmpty) {
        final proxy = uri.hasPort ? '${uri.host}:${uri.port}' : uri.host;
        httpClient.findProxy = (uri) => 'PROXY $proxy';
      }
    }
    return httpClient;
  };
  return dio;
}
