import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import 'package:color/utils/logger.dart';

/// Actions sent from the home-screen card widget through the native
/// `com.colorlab.color/widget` channel.
enum WidgetActionKind { edit, openTodo, openGoal, refresh, unknown }

class WidgetAction {
  const WidgetAction({
    required this.kind,
    this.widgetId,
    this.itemId,
    this.rawAction,
  });

  final WidgetActionKind kind;
  final int? widgetId;
  final int? itemId;
  final String? rawAction;

  @override
  String toString() =>
      'WidgetAction($kind, widgetId: $widgetId, itemId: $itemId)';
}

/// Receives widget taps from native and delivers them to the UI.
///
/// Works for cold and warm launches: native holds the first tap until Dart
/// calls `consumeInitialWidgetAction`; later taps arrive as `widgetAction`
/// method calls on the same channel. If the UI has not attached yet, the
/// action is queued until [attach].
class WidgetActionService {
  WidgetActionService._({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'com.colorlab.color/widget';

  static final WidgetActionService instance = WidgetActionService._();

  @visibleForTesting
  factory WidgetActionService.forTesting({
    MethodChannel? channel,
  }) =>
      WidgetActionService._(channel: channel);

  final MethodChannel _channel;
  final Logger _logger = getLogger('WidgetActionService');
  final StreamController<WidgetAction> _controller =
      StreamController<WidgetAction>.broadcast();

  WidgetAction? _pending;
  bool _hasListener = false;
  bool _initialized = false;

  Stream<WidgetAction> get stream => _controller.stream;

  bool get hasPendingAction => _pending != null;

  static WidgetAction? fromChannelPayload(Object? payload) {
    if (payload is! Map) return null;
    final rawAction = payload['action']?.toString() ?? '';
    final kind = switch (rawAction) {
      'edit' => WidgetActionKind.edit,
      'open_todo' => WidgetActionKind.openTodo,
      'open_goal' => WidgetActionKind.openGoal,
      'refresh' => WidgetActionKind.refresh,
      _ => WidgetActionKind.unknown,
    };
    final rawWidgetId = payload['widgetId'];
    final rawItemId = payload['itemId'];
    return WidgetAction(
      kind: kind,
      widgetId: rawWidgetId is num ? rawWidgetId.toInt() : null,
      itemId: rawItemId is num ? rawItemId.toInt() : null,
      rawAction: rawAction,
    );
  }

  /// Registers the channel handler and drains any tap that launched the app.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    try {
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'widgetAction') {
          final action = fromChannelPayload(call.arguments);
          if (action != null) handle(action);
        }
      });
      final initial = await _channel.invokeMethod<Object?>(
        'consumeInitialWidgetAction',
      );
      final action = fromChannelPayload(initial);
      if (action != null) handle(action);
    } on MissingPluginException {
      // Platform bridge is unavailable (tests / non-Android platforms).
    } catch (error, stackTrace) {
      _logger.warning(
        'Failed to initialize widget action bridge: $error',
        error,
        stackTrace,
      );
    }
  }

  void handle(WidgetAction action) {
    _logger.info('Widget action received: $action');
    if (_hasListener) {
      _controller.add(action);
    } else {
      _pending = action;
    }
  }

  void attach() {
    _hasListener = true;
    final pending = _pending;
    if (pending != null && !_controller.isClosed) {
      _pending = null;
      scheduleMicrotask(() => _controller.add(pending));
    }
  }

  void detach() {
    _hasListener = false;
  }

  WidgetAction? consumePending() {
    final pending = _pending;
    _pending = null;
    return pending;
  }

  @visibleForTesting
  void resetForTesting() {
    _pending = null;
    _hasListener = false;
    _initialized = false;
    _channel.setMethodCallHandler(null);
  }
}
