import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/services/todo_action_service.dart';

void main() {
  setUp(() => TodoActionService.instance.resetForTesting());

  test('payload helpers round-trip item and goal targets', () {
    expect(
      parseTodoNotificationPayload(todoItemNotificationPayload(42)),
      (kind: TodoNotificationTargetKind.item, id: 42),
    );
    expect(
      parseTodoNotificationPayload(todoGoalNotificationPayload(7)),
      (kind: TodoNotificationTargetKind.goal, id: 7),
    );
    expect(parseTodoNotificationPayload('hourly_checkin'), isNull);
    expect(parseTodoNotificationPayload('todo_item:abc'), isNull);
    expect(parseTodoNotificationPayload(null), isNull);
  });

  test('queues an intent until a listener attaches, then emits it', () async {
    final service = TodoActionService.instance;
    const intent = TodoNotificationIntent(
      kind: TodoNotificationTargetKind.item,
      id: 5,
      action: TodoNotificationAction.complete,
    );
    service.handle(intent, source: 'test');
    expect(service.hasPendingIntent, isTrue);

    final received = <TodoNotificationIntent>[];
    final subscription = service.stream.listen(received.add);
    service.attach();
    await Future<void>.delayed(Duration.zero);
    expect(received, [intent]);
    expect(service.hasPendingIntent, isFalse);

    const second = TodoNotificationIntent(
      kind: TodoNotificationTargetKind.goal,
      id: 2,
      action: TodoNotificationAction.open,
    );
    service.handle(second, source: 'test');
    await Future<void>.delayed(Duration.zero);
    expect(received.last, second);

    await subscription.cancel();
    service.detach();
  });

  test('consumePending clears a queued intent', () {
    final service = TodoActionService.instance;
    const intent = TodoNotificationIntent(
      kind: TodoNotificationTargetKind.item,
      id: 9,
      action: TodoNotificationAction.snooze,
    );
    service.handle(intent);
    expect(service.consumePending(), intent);
    expect(service.hasPendingIntent, isFalse);
  });
}
