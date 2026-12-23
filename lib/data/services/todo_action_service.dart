import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:color/utils/logger.dart';

enum TodoNotificationTargetKind { item, goal }

enum TodoNotificationAction { open, complete, snooze }

/// A user intent coming from a todo/goal local notification.
class TodoNotificationIntent {
  const TodoNotificationIntent({
    required this.kind,
    required this.id,
    this.action = TodoNotificationAction.open,
  });

  final TodoNotificationTargetKind kind;
  final int id;
  final TodoNotificationAction action;

  @override
  String toString() => 'TodoNotificationIntent($kind, $id, $action)';
}

const String todoItemPayloadPrefix = 'todo_item:';
const String todoGoalPayloadPrefix = 'todo_goal:';

String todoItemNotificationPayload(int id) => '$todoItemPayloadPrefix$id';
String todoGoalNotificationPayload(int id) => '$todoGoalPayloadPrefix$id';

/// Parses a todo notification payload into its target, or returns `null` for
/// unrelated payloads (hourly check-in, daily review, etc.).
({TodoNotificationTargetKind kind, int id})? parseTodoNotificationPayload(
  String? payload,
) {
  if (payload == null) return null;
  if (payload.startsWith(todoItemPayloadPrefix)) {
    final id = int.tryParse(payload.substring(todoItemPayloadPrefix.length));
    if (id == null) return null;
    return (kind: TodoNotificationTargetKind.item, id: id);
  }
  if (payload.startsWith(todoGoalPayloadPrefix)) {
    final id = int.tryParse(payload.substring(todoGoalPayloadPrefix.length));
    if (id == null) return null;
    return (kind: TodoNotificationTargetKind.goal, id: id);
  }
  return null;
}

/// Queues notification taps/actions until the main screen is listening.
///
/// Works for both running-app callbacks and cold launches: the platform host
/// calls [handle] as soon as the notification launches the process, and the
/// shell consumes the queued intent after the UI attaches.
class TodoActionService {
  TodoActionService._();

  static final TodoActionService instance = TodoActionService._();

  final Logger _logger = getLogger('TodoActionService');
  final StreamController<TodoNotificationIntent> _controller =
      StreamController<TodoNotificationIntent>.broadcast();

  TodoNotificationIntent? _pending;
  bool _hasListener = false;

  Stream<TodoNotificationIntent> get stream => _controller.stream;

  bool get hasPendingIntent => _pending != null;

  void handle(TodoNotificationIntent intent, {String source = 'notification'}) {
    _logger.info('Todo notification intent from $source: $intent');
    if (_hasListener) {
      _controller.add(intent);
    } else {
      _pending = intent;
    }
  }

  void attach() {
    _hasListener = true;
    final pending = _pending;
    if (pending != null) {
      _pending = null;
      scheduleMicrotask(() => _controller.add(pending));
    }
  }

  void detach() {
    _hasListener = false;
  }

  TodoNotificationIntent? consumePending() {
    final pending = _pending;
    _pending = null;
    return pending;
  }

  @visibleForTesting
  void resetForTesting() {
    _pending = null;
    _hasListener = false;
  }
}
