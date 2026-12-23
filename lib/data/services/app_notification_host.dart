import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:logging/logging.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:color/data/services/app_action_service.dart';
import 'package:color/data/services/todo_action_service.dart';
import 'package:color/utils/logger.dart';

/// The single owner of the local-notifications plugin.
///
/// Both the hourly check-in service and the todo reminder service schedule
/// through this host. Centralizing the plugin avoids registering multiple
/// Android method-channel callbacks (the last initialized instance wins) and
/// gives one place to route notification taps and action buttons.
class AppNotificationHost {
  AppNotificationHost._();

  static final AppNotificationHost instance = AppNotificationHost._();

  static const String hourlyCheckInChannelId = 'color_hourly_checkin';
  static const String dailyReviewChannelId = 'color_daily_review';
  static const String todoChannelId = 'color_todo_reminders';

  static const String hourlyCheckInPayload = 'hourly_checkin';
  static const String dailyReviewPayload = 'daily_review';

  static const String actionComplete = 'complete';
  static const String actionSnooze = 'snooze';

  final Logger _logger = getLogger('AppNotificationHost');
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  Future<void>? _initFuture;

  Future<void> ensureInitialized() {
    if (_initialized) return Future<void>.value();
    return _initFuture ??= _initialize();
  }

  Future<void> _initialize() async {
    if (kIsWeb || !Platform.isAndroid) {
      _initialized = true;
      return;
    }
    try {
      await _ensureTimezone();
      const androidSettings =
          AndroidInitializationSettings('@mipmap/launcher_icon');
      await _plugin.initialize(
        settings: const InitializationSettings(android: androidSettings),
        onDidReceiveNotificationResponse: _onNotificationResponse,
      );
      await _createChannels();
      _initialized = true;
      _logger.info('Local notification host initialized.');
      await _handleLaunchNotification();
    } catch (e, st) {
      _logger.warning('Local notification host init failed: $e', e, st);
      _initialized = true;
    }
  }

  Future<void> _ensureTimezone() async {
    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e, st) {
      _logger.warning('Could not resolve local timezone: $e', e, st);
    }
  }

  Future<void> _createChannels() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;

    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        hourlyCheckInChannelId,
        'Hourly check-in',
        description: 'Asks what you did during the last hour.',
        importance: Importance.high,
      ),
    );
    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        dailyReviewChannelId,
        'Daily review',
        description: 'Daily prompt to review where your time went.',
        importance: Importance.defaultImportance,
      ),
    );
    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        todoChannelId,
        'Todo reminders',
        description: 'Daily, weekly and interval todo and goal reminders.',
        importance: Importance.high,
      ),
    );
  }

  Future<void> _handleLaunchNotification() async {
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (!(details?.didNotificationLaunchApp ?? false)) return;
      final response = details?.notificationResponse;
      if (response != null) {
        _dispatch(response, source: 'notification_launch');
      }
    } catch (e, st) {
      _logger.warning('Could not read launch notification: $e', e, st);
    }
  }

  void _onNotificationResponse(NotificationResponse response) {
    _dispatch(response, source: 'notification_tap');
  }

  void _dispatch(NotificationResponse response, {required String source}) {
    if (response.notificationResponseType ==
        NotificationResponseType.notificationDismissed) {
      return;
    }
    final payload = response.payload ?? '';
    final actionId = response.actionId ?? '';

    if (payload == hourlyCheckInPayload) {
      AppActionService.instance.handleAction(
        AppActionService.hourlyCheckInAction,
        source: 'hourly_checkin',
      );
      _logger.info('Check-in notification routed from $source.');
      return;
    }
    if (payload == dailyReviewPayload) {
      _logger.info('Daily review notification tapped from $source.');
      return;
    }

    final target = parseTodoNotificationPayload(payload);
    if (target == null) return;
    final action = switch (actionId) {
      actionComplete => TodoNotificationAction.complete,
      actionSnooze => TodoNotificationAction.snooze,
      _ => TodoNotificationAction.open,
    };
    // Goals never complete from the notification shade.
    final safeAction = target.kind == TodoNotificationTargetKind.goal &&
            action == TodoNotificationAction.complete
        ? TodoNotificationAction.open
        : action;
    TodoActionService.instance.handle(
      TodoNotificationIntent(kind: target.kind, id: target.id, action: safeAction),
      source: source,
    );
  }

  Future<void> scheduleZoned({
    required int id,
    required DateTime when,
    required String title,
    required String body,
    required String channelId,
    required String channelName,
    required String payload,
    bool highImportance = true,
    List<AndroidNotificationAction> actions = const <AndroidNotificationAction>[],
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    await ensureInitialized();
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(when, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelName,
          importance: highImportance
              ? Importance.high
              : Importance.defaultImportance,
          priority: highImportance ? Priority.high : Priority.defaultPriority,
          autoCancel: true,
          actions: actions,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: matchDateTimeComponents,
      payload: payload,
    );
  }

  Future<void> cancel(int id) async {
    try {
      await _plugin.cancel(id: id);
    } catch (e, st) {
      _logger.warning('Could not cancel notification $id: $e', e, st);
    }
  }

  Future<List<PendingNotificationRequest>> pendingRequests() async {
    try {
      return await _plugin.pendingNotificationRequests();
    } catch (e, st) {
      _logger.warning('Could not list pending notifications: $e', e, st);
      return const <PendingNotificationRequest>[];
    }
  }

  Future<({bool notificationsGranted, bool exactAlarmsGranted})>
      requestPermissions() async {
    await ensureInitialized();
    if (kIsWeb || !Platform.isAndroid) {
      return (notificationsGranted: false, exactAlarmsGranted: false);
    }
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) {
      return (notificationsGranted: false, exactAlarmsGranted: false);
    }
    try {
      final notificationsGranted =
          await android.requestNotificationsPermission() ?? false;
      final exactGranted =
          await android.requestExactAlarmsPermission() ?? false;
      _logger.info(
        'Notification permission: $notificationsGranted, '
        'exact alarm permission: $exactGranted',
      );
      return (
        notificationsGranted: notificationsGranted,
        exactAlarmsGranted: exactGranted,
      );
    } catch (e, st) {
      _logger.warning('Permission request failed: $e', e, st);
      return (notificationsGranted: false, exactAlarmsGranted: false);
    }
  }
}
