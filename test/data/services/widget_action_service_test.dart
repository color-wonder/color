import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/services/widget_action_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('parses widget channel payloads', () {
    final edit = WidgetActionService.fromChannelPayload({
      'action': 'edit',
      'widgetId': 12,
      'itemId': null,
    });
    expect(edit, isNotNull);
    expect(edit!.kind, WidgetActionKind.edit);
    expect(edit.widgetId, 12);
    expect(edit.itemId, isNull);

    final todo = WidgetActionService.fromChannelPayload({
      'action': 'open_todo',
      'widgetId': 3,
      'itemId': 42,
    });
    expect(todo!.kind, WidgetActionKind.openTodo);
    expect(todo.itemId, 42);

    expect(
      WidgetActionService.fromChannelPayload({'action': 'open_goal', 'itemId': 9})!
          .kind,
      WidgetActionKind.openGoal,
    );
    expect(
      WidgetActionService.fromChannelPayload({'action': 'other'})!.kind,
      WidgetActionKind.unknown,
    );
    expect(WidgetActionService.fromChannelPayload('bad'), isNull);
  });

  test('queues actions until the UI attaches', () async {
    final service = WidgetActionService.forTesting(
      channel: const MethodChannel('test/widget_actions'),
    );
    final received = <WidgetAction>[];
    final sub = service.stream.listen(received.add);

    service.handle(
      const WidgetAction(kind: WidgetActionKind.edit, widgetId: 5),
    );
    expect(service.hasPendingAction, isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(received, isEmpty);

    service.attach();
    await Future<void>.delayed(Duration.zero);
    expect(received, hasLength(1));
    expect(received.single.widgetId, 5);
    expect(service.hasPendingAction, isFalse);

    service.handle(
      const WidgetAction(kind: WidgetActionKind.openTodo, itemId: 7),
    );
    await Future<void>.delayed(Duration.zero);
    expect(received, hasLength(2));
    expect(received.last.kind, WidgetActionKind.openTodo);

    service.detach();
    service.handle(
      const WidgetAction(kind: WidgetActionKind.openGoal, itemId: 8),
    );
    expect(service.consumePending()!.itemId, 8);
    expect(service.consumePending(), isNull);

    await sub.cancel();
    service.resetForTesting();
  });
}
