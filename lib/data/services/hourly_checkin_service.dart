import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    show DateTimeComponents;
import 'package:logging/logging.dart';
import 'package:color/data/services/app_notification_host.dart';
import 'package:color/domain/models/hourly_checkin_config.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/user_storage.dart';

/// Outcome of applying the reminder configuration to the platform scheduler.
class HourlyCheckInApplyResult {
  const HourlyCheckInApplyResult({
    required this.supported,
    required this.permissionRequested,
    required this.notificationsGranted,
    required this.exactAlarmsGranted,
    required this.scheduled,
  });

  /// Whether this platform supports scheduled local reminders (Android only).
  final bool supported;

  /// Whether permission checks were needed (at least one reminder is enabled).
  final bool permissionRequested;

  /// Whether Android notification permission was granted.
  final bool notificationsGranted;

  /// Whether exact-alarm permission was granted.
  final bool exactAlarmsGranted;

  /// Whether at least one reminder was scheduled.
  final bool scheduled;

  bool get hasPermissionWarning =>
      supported && permissionRequested && !notificationsGranted;

  bool get hasExactAlarmWarning =>
      supported && permissionRequested && scheduled && !exactAlarmsGranted;
}

/// Schedules the "what did you do this hour?" reminders and the daily review
/// prompt, and routes a notification tap into the existing quick-note action.
///
/// The app has no other system notification path: character initiative
/// messages are stored in-app only. This service is therefore the single
/// owner of scheduled local notifications, and it only ever cancels the
/// notification IDs it owns.
class HourlyCheckInService {
  HourlyCheckInService._();

  static final HourlyCheckInService instance = HourlyCheckInService._();

  /// Visible for testing so widget/unit tests can inject a fake plugin.
  @visibleForTesting
  HourlyCheckInService.test();

  static const String checkInChannelId = 'color_hourly_checkin';
  static const String reviewChannelId = 'color_daily_review';

  /// Notification IDs owned by this service. Hourly reminders use
  /// [hourlyIdBase] + hour so every hour keeps a stable, cancelable slot.
  static const int reviewNotificationId = 900;
  static const int hourlyIdBase = 1000;

  static const String checkInPayload = 'hourly_checkin';
  static const String reviewPayload = 'daily_review';

  final Logger _logger = getLogger('HourlyCheckInService');

  final AppNotificationHost _host = AppNotificationHost.instance;

  bool _initialized = false;

  /// Every notification ID this service may have scheduled.
  static Iterable<int> get ownedIds sync* {
    yield reviewNotificationId;
    for (var hour = 0; hour <= 23; hour++) {
      yield hourlyIdBase + hour;
    }
  }

  /// Ensures the shared notification host is initialized.
  ///
  /// Safe to call more than once. Never throws: a failure here must not stop
  /// app startup, it only means reminders stay off.
  Future<void> initialize() async {
    if (_initialized) return;
    try {
      await _host.ensureInitialized();
    } catch (e, st) {
      _logger.warning('Hourly check-in init failed: $e', e, st);
    }
    _initialized = true;
  }

  /// Applies [config] by replacing every scheduled reminder this service owns.
  ///
  /// Always cancels first so shrinking the active window or disabling the
  /// feature cannot leave stale alarms behind.
  Future<HourlyCheckInApplyResult> applyConfig(
      HourlyCheckInConfig config) async {
    await initialize();
    if (kIsWeb || !Platform.isAndroid) {
      return const HourlyCheckInApplyResult(
        supported: false,
        permissionRequested: false,
        notificationsGranted: false,
        exactAlarmsGranted: false,
        scheduled: false,
      );
    }

    final sanitized = config.sanitized();
    await cancelAll();
    if (!sanitized.enabled && !sanitized.reviewEnabled) {
      _logger.info('Hourly check-in disabled; nothing scheduled.');
      return const HourlyCheckInApplyResult(
        supported: true,
        permissionRequested: false,
        notificationsGranted: false,
        exactAlarmsGranted: false,
        scheduled: false,
      );
    }

    // Android 13+ needs POST_NOTIFICATIONS granted at runtime, otherwise the
    // alarms still fire but nothing is ever shown. Ask before scheduling so a
    // first launch prompts once instead of failing silently.
    final permissions = await _requestPermissions();

    final l10n = await _localizedStrings();
    final now = DateTime.now();

    if (sanitized.enabled) {
      for (final hour in sanitized.activeHours) {
        await _scheduleDaily(
          id: hourlyIdBase + hour,
          hour: hour,
          minute: 0,
          title: l10n.hourlyCheckInNotificationTitle,
          body: l10n.hourlyCheckInNotificationBody,
          channelId: checkInChannelId,
          payload: checkInPayload,
          now: now,
        );
      }
      final endLabel = sanitized.endNextDay
          ? 'next-day ${sanitized.endHour}:00'
          : '${sanitized.endHour}:00';
      _logger.info(
        'Scheduled ${sanitized.activeHours.length} hourly check-ins '
        '(${sanitized.startHour}:00-$endLabel).',
      );
    }

    if (sanitized.reviewEnabled) {
      await _scheduleDaily(
        id: reviewNotificationId,
        hour: sanitized.reviewHour,
        minute: sanitized.reviewMinute,
        title: l10n.dailyReviewNotificationTitle,
        body: l10n.dailyReviewNotificationBody,
        channelId: reviewChannelId,
        payload: reviewPayload,
        now: now,
      );
      _logger.info(
        'Scheduled daily review at '
        '${sanitized.reviewHour}:${sanitized.reviewMinute.toString().padLeft(2, '0')}.',
      );
    }

    return HourlyCheckInApplyResult(
      supported: true,
      permissionRequested: true,
      notificationsGranted: permissions.notificationsGranted,
      exactAlarmsGranted: permissions.exactAlarmsGranted,
      scheduled: sanitized.enabled || sanitized.reviewEnabled,
    );
  }

  /// Schedules one notification that repeats every day at [hour]:[minute].
  ///
  /// Uses [DateTimeComponents.time] so the alarm repeats daily without the app
  /// having to re-register it, and [AndroidScheduleMode.exactAllowWhileIdle]
  /// so it survives Doze and fires on the full hour rather than drifting.
  Future<void> _scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    required String channelId,
    required String payload,
    required DateTime now,
  }) async {
    var scheduled = DateTime(
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _host.scheduleZoned(
      id: id,
      when: scheduled,
      title: title,
      body: body,
      channelId: channelId,
      channelName:
          channelId == reviewChannelId ? 'Daily review' : 'Hourly check-in',
      highImportance: channelId != reviewChannelId,
      payload: payload,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Cancels only the notification IDs owned by this service.
  Future<void> cancelAll() async {
    if (kIsWeb || !Platform.isAndroid) return;
    for (final id in ownedIds) {
      await _host.cancel(id);
    }
  }

  /// Requests notification and exact-alarm permissions.
  ///
  /// Returns true when reminders can be scheduled. Exact alarms are declared
  /// with USE_EXACT_ALARM in the manifest, so this is normally granted without
  /// a prompt; the request is kept for OEM builds that still gate it.
  Future<bool> requestPermissions() async {
    final result = await _requestPermissions();
    return result.notificationsGranted;
  }

  Future<({bool notificationsGranted, bool exactAlarmsGranted})>
      _requestPermissions() async {
    await initialize();
    if (kIsWeb || !Platform.isAndroid) {
      return (notificationsGranted: false, exactAlarmsGranted: false);
    }
    return _host.requestPermissions();
  }

  Future<AppLocalizations> _localizedStrings() async {
    final locale = await UserStorage.getLocale();
    return lookupAppLocalizations(
      UserStorage.resolveToSupportedLocale(locale),
    );
  }
}
