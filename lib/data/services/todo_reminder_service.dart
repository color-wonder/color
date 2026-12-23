import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    show AndroidNotificationAction, DateTimeComponents;
import 'package:logging/logging.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/data/services/app_notification_host.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/data/services/todo_action_service.dart';
import 'package:color/l10n/app_localizations_ext.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/todo_schedule.dart';
import 'package:color/utils/user_storage.dart';

/// Schedules local reminders for todo items and long-term goals.
///
/// Owns notification ids in two dedicated ranges so it never cancels hourly
/// check-in alarms. Every sync cancels only its own pending notifications and
/// rebuilds them from the current data + completion history. Completion,
/// snooze and edits trigger a resync through [TodoRepository.onRemindersChanged].
class TodoReminderService {
  TodoReminderService._();

  static final TodoReminderService instance = TodoReminderService._();

  static const int itemIdBase = 20000;
  static const int maxItemSlots = 9000;
  static const int goalIdBase = 1000000;
  static const int maxGoalSlots = 20000;
  static const int idStride = 32;
  static const int maxOccurrences = 24;

  final Logger _logger = getLogger('TodoReminderService');
  final TodoRepository _repository = TodoRepository.instance;
  final AppNotificationHost _host = AppNotificationHost.instance;

  Future<void> _queue = Future<void>.value();

  /// Notification ids this service may own.
  static bool isTodoNotificationId(int id) {
    final inItems =
        id >= itemIdBase && id < itemIdBase + maxItemSlots * idStride;
    final inGoals =
        id >= goalIdBase && id < goalIdBase + maxGoalSlots * idStride;
    return inItems || inGoals;
  }

  static int itemNotificationId(int itemId, int index) =>
      itemIdBase + itemId * idStride + index;

  static int goalNotificationId(int goalId, int index) =>
      goalIdBase + goalId * idStride + index;

  /// Requests notification + exact-alarm permissions. Call when the user
  /// enables a reminder in the editor.
  Future<({bool notificationsGranted, bool exactAlarmsGranted})>
      requestPermissions() {
    return _host.requestPermissions();
  }

  /// Rebuilds all todo/goal reminders. Safe to call repeatedly; runs are
  /// serialized so a quick sequence of edits cannot interleave schedules.
  Future<void> syncAll() {
    if (kIsWeb || !Platform.isAndroid) return Future<void>.value();
    _queue = _queue.then((_) => _syncOnce()).catchError((Object e, StackTrace st) {
      _logger.warning('Todo reminder sync failed: $e', st);
    });
    return _queue;
  }

  Future<void> _syncOnce() async {
    await _host.ensureInitialized();
    final now = DateTime.now();
    final l10n = _tryL10n();

    final pending = await _host.pendingRequests();
    for (final request in pending) {
      if (isTodoNotificationId(request.id)) {
        await _host.cancel(request.id);
      }
    }

    final items = await _repository.listItems();
    final goals = await _repository.listGoals();
    final completions = await _repository.listCompletions();
    final completedKeys = <String>{
      for (final completion in completions)
        '${completion.itemId}:${completion.periodKey}',
    };

    for (final item in items) {
      if (item.archived || !item.reminder.enabled) continue;
      if (item.id >= maxItemSlots) continue;
      final actions = _itemActions(l10n);
      final snooze = _activeSnooze(item.snoozedUntil, now);
      bool periodDone(String periodKey) =>
          completedKeys.contains('${item.id}:$periodKey');

      if (!item.longTerm) {
        final due = todoOccurrencePhysical(
          item.startDateKey,
          item.reminder.hour,
          item.reminder.minute,
        );
        final times = upcomingAtDueTimes(
          reminder: item.reminder,
          due: due,
          now: now,
          completed: periodDone(
            todoPeriodKeyForDate(item.kind, item.startDate),
          ),
          snoozedUntil: snooze,
          maxOccurrences: maxOccurrences,
        );
        await _scheduleExplicit(
          baseId: itemNotificationId(item.id, 0),
          times: times,
          title: item.title,
          body: l10n.todoReminderNotificationBody,
          payload: todoItemNotificationPayload(item.id),
          actions: actions,
        );
        continue;
      }

      await _scheduleRecurring(
        baseId: itemNotificationId(item.id, 0),
        reminder: item.reminder,
        kind: item.kind,
        now: now,
        snooze: snooze,
        title: item.title,
        body: l10n.todoReminderNotificationBody,
        payload: todoItemNotificationPayload(item.id),
        actions: actions,
        isPeriodCompleted: periodDone,
        startDateKey: item.startDateKey,
      );
    }

    for (final goal in goals) {
      if (!goal.isActive || !goal.reminder.enabled) continue;
      if (goal.id >= maxGoalSlots) continue;
      final actions = <AndroidNotificationAction>[
        AndroidNotificationAction(
          AppNotificationHost.actionSnooze,
          l10n.todoNotificationSnooze,
          showsUserInterface: true,
          cancelNotification: true,
        ),
      ];
      final snooze = _activeSnooze(goal.snoozedUntil, now);
      await _scheduleRecurring(
        baseId: goalNotificationId(goal.id, 0),
        reminder: goal.reminder,
        kind: null,
        now: now,
        snooze: snooze,
        title: goal.title,
        body: l10n.goalReminderNotificationBody,
        payload: todoGoalNotificationPayload(goal.id),
        actions: actions,
        isPeriodCompleted: (_) => false,
      );
    }
    _logger.fine('Todo reminders synchronized.');
  }

  List<AndroidNotificationAction> _itemActions(_TodoStrings l10n) => [
        AndroidNotificationAction(
          AppNotificationHost.actionComplete,
          l10n.todoNotificationComplete,
          showsUserInterface: true,
          cancelNotification: true,
        ),
        AndroidNotificationAction(
          AppNotificationHost.actionSnooze,
          l10n.todoNotificationSnooze,
          showsUserInterface: true,
          cancelNotification: true,
        ),
      ];

  DateTime? _activeSnooze(int? snoozedUntilMs, DateTime now) {
    if (snoozedUntilMs == null) return null;
    final snooze = DateTime.fromMillisecondsSinceEpoch(snoozedUntilMs);
    return snooze.isAfter(now) ? snooze : null;
  }

  Future<void> _scheduleRecurring({
    required int baseId,
    required TodoReminder reminder,
    required TodoKind? kind,
    required DateTime now,
    required DateTime? snooze,
    required String title,
    required String body,
    required String payload,
    required List<AndroidNotificationAction> actions,
    required bool Function(String periodKey) isPeriodCompleted,
    String? startDateKey,
  }) async {
    final mode = reminder.sanitized().mode;
    var slot = 0;
    if (snooze != null) {
      await _schedule(
        id: baseId + slot++,
        when: snooze,
        title: title,
        body: body,
        payload: payload,
        actions: actions,
      );
    }
    final after = snooze ?? now;

    if (mode == TodoReminderMode.daily) {
      final starts = upcomingReminderTimes(
        reminder: reminder,
        kind: kind,
        now: after,
        isPeriodCompleted: isPeriodCompleted,
        startDateKey: startDateKey,
        maxOccurrences: 1,
      );
      for (final start in starts) {
        await _schedule(
          id: baseId + slot++,
          when: start,
          title: title,
          body: body,
          payload: payload,
          actions: actions,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
      return;
    }

    if (mode == TodoReminderMode.weekly) {
      final starts = firstWeeklyStartsPerWeekday(
        reminder: reminder,
        kind: kind,
        now: after,
        isPeriodCompleted: isPeriodCompleted,
        startDateKey: startDateKey,
      );
      for (final start in starts) {
        await _schedule(
          id: baseId + slot++,
          when: start,
          title: title,
          body: body,
          payload: payload,
          actions: actions,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      }
      return;
    }

    final times = upcomingReminderTimes(
      reminder: reminder,
      kind: kind,
      now: after,
      isPeriodCompleted: isPeriodCompleted,
      startDateKey: startDateKey,
      maxOccurrences: maxOccurrences - slot,
    );
    await _scheduleExplicit(
      baseId: baseId + slot,
      times: times,
      title: title,
      body: body,
      payload: payload,
      actions: actions,
    );
  }

  Future<void> _scheduleExplicit({
    required int baseId,
    required List<DateTime> times,
    required String title,
    required String body,
    required String payload,
    required List<AndroidNotificationAction> actions,
  }) async {
    for (var index = 0; index < times.length && index < maxOccurrences; index++) {
      await _schedule(
        id: baseId + index,
        when: times[index],
        title: title,
        body: body,
        payload: payload,
        actions: actions,
      );
    }
  }

  Future<void> _schedule({
    required int id,
    required DateTime when,
    required String title,
    required String body,
    required String payload,
    required List<AndroidNotificationAction> actions,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    try {
      await _host.scheduleZoned(
        id: id,
        when: when,
        title: title,
        body: body,
        channelId: AppNotificationHost.todoChannelId,
        channelName: 'Todo reminders',
        payload: payload,
        actions: actions,
        matchDateTimeComponents: matchDateTimeComponents,
      );
    } catch (e, st) {
      _logger.warning('Could not schedule todo reminder $id: $e', e, st);
    }
  }

  _TodoStrings _tryL10n() {
    try {
      return _TodoStrings.from(UserStorage.l10n);
    } catch (_) {
      return const _TodoStrings(
        todoReminderNotificationBody: 'Open C.O.L.O.R. to check off this todo',
        goalReminderNotificationBody:
            'Take a moment to log progress on your goal',
        todoNotificationComplete: 'Complete',
        todoNotificationSnooze: 'Snooze 10 min',
      );
    }
  }
}

class _TodoStrings {
  const _TodoStrings({
    required this.todoReminderNotificationBody,
    required this.goalReminderNotificationBody,
    required this.todoNotificationComplete,
    required this.todoNotificationSnooze,
  });

  factory _TodoStrings.from(AppLocalizationsExt l10n) => _TodoStrings(
        todoReminderNotificationBody: l10n.todoReminderNotificationBody,
        goalReminderNotificationBody: l10n.goalReminderNotificationBody,
        todoNotificationComplete: l10n.todoNotificationComplete,
        todoNotificationSnooze: l10n.todoNotificationSnooze,
      );

  final String todoReminderNotificationBody;
  final String goalReminderNotificationBody;
  final String todoNotificationComplete;
  final String todoNotificationSnooze;
}
