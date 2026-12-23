import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/domain/models/card_model.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/l10n/app_localizations_ext.dart';
import 'package:color/utils/card_preview_text.dart';
import 'package:color/utils/durations.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/goal_progress.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/todo_schedule.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/data/services/widget_action_service.dart';
import 'package:color/utils/widget_models.dart';

/// Loads a bound note card and returns its preview text, or `null` when the
/// card no longer exists.
typedef WidgetNoteReader = Future<WidgetNote?> Function(String cardId);

/// Builds the JSON snapshot the native home-screen card widget renders, and
/// pushes it over the `com.colorlab.color/widget` method channel.
///
/// Native code has no Flutter engine, so it can never read Drift or the card
/// workspace itself; this service is the single source of truth for desktop
/// content. It rebuilds (debounced) on app start, todo changes, card timeline
/// events and foreground resume.
class WidgetSnapshotService {
  WidgetSnapshotService._({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(WidgetActionService.channelName);

  static final WidgetSnapshotService instance = WidgetSnapshotService._();

  @visibleForTesting
  factory WidgetSnapshotService.forTesting({MethodChannel? channel}) =>
      WidgetSnapshotService._(channel: channel);

  final MethodChannel _channel;
  final Logger _logger = getLogger('WidgetSnapshotService');

  static const int maxTodos = 5;

  bool _started = false;
  bool _syncing = false;
  bool _syncAgain = false;
  Timer? _debounceTimer;

  bool get isStarted => _started;

  /// Subscribes to data-change sources and schedules the first snapshot.
  void start() {
    if (_started) return;
    _started = true;
    TodoRepository.instance.addListener(_onDataChanged);
    final bus = EventBusService.instance;
    bus.addHandler(EventBusMessageType.cardAdded, _onBusMessage);
    bus.addHandler(EventBusMessageType.cardUpdated, _onBusMessage);
    bus.addHandler(EventBusMessageType.cardRemoved, _onBusMessage);
    scheduleSync();
  }

  @visibleForTesting
  void stop() {
    if (!_started) return;
    _started = false;
    _debounceTimer?.cancel();
    _debounceTimer = null;
    TodoRepository.instance.removeListener(_onDataChanged);
    final bus = EventBusService.instance;
    bus.removeHandler(EventBusMessageType.cardAdded, _onBusMessage);
    bus.removeHandler(EventBusMessageType.cardUpdated, _onBusMessage);
    bus.removeHandler(EventBusMessageType.cardRemoved, _onBusMessage);
  }

  void _onDataChanged() => scheduleSync();

  void _onBusMessage(EventBusMessage message) => scheduleSync();

  /// Coalesces bursts of changes (typing, bulk AI updates) into one rebuild.
  void scheduleSync({Duration delay = AppDurations.ms300}) {
    if (!_started) return;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(delay, () {
      _debounceTimer = null;
      unawaited(syncNow());
    });
  }

  /// Fetches configs, rebuilds the snapshot and hands it to native.
  Future<void> syncNow() async {
    if (_syncing) {
      _syncAgain = true;
      return;
    }
    _syncing = true;
    try {
      final userId = await UserStorage.getUserId();
      if (userId == null || userId.isEmpty) return;
      final configs = await fetchConfigs();
      final snapshot = await buildSnapshot(
        configs: configs,
        userId: userId,
        l10n: UserStorage.l10n,
      );
      await pushSnapshot(snapshot);
    } catch (error, stackTrace) {
      _logger.warning('Widget snapshot sync failed: $error', error, stackTrace);
    } finally {
      _syncing = false;
      if (_syncAgain) {
        _syncAgain = false;
        unawaited(syncNow());
      }
    }
  }

  /// Builds the snapshot from current data. Pure aside from reads, so tests
  /// can drive it with an in-memory [TodoRepository] and injected reader.
  Future<WidgetSnapshot> buildSnapshot({
    required Map<String, WidgetConfig> configs,
    required String userId,
    required AppLocalizationsExt l10n,
    TodoRepository? repository,
    DateTime? now,
    WidgetNoteReader? noteReader,
  }) async {
    final current = now ?? DateTime.now();
    final repo = repository ?? TodoRepository.instance;
    final reader = noteReader ?? (cardId) => _readNote(userId, cardId);

    final notes = <String, WidgetNote>{};
    final cardIds = <String>{
      for (final config in configs.values)
        if (config.type == WidgetType.note &&
            config.cardId != null &&
            config.cardId!.isNotEmpty)
          config.cardId!,
    };
    for (final cardId in cardIds) {
      final note = await reader(cardId);
      if (note != null) notes[cardId] = note;
    }

    final todos = await _buildTodos(repo, current);
    final goals = await _buildGoals(repo, current, l10n);

    return WidgetSnapshot(
      generatedAt: current.millisecondsSinceEpoch,
      labels: WidgetLabels(
        tapToEdit: l10n.widgetTapToEdit,
        emptyTodo: l10n.widgetEmptyTodo,
        emptyGoal: l10n.widgetEmptyGoal,
        progress: l10n.widgetProgressLabel,
      ),
      notes: notes,
      todos: todos,
      goals: goals,
    );
  }

  Future<List<WidgetTodoEntry>> _buildTodos(
    TodoRepository repo,
    DateTime now,
  ) async {
    final logicalToday = LogicalDay.dateOf(now);
    final dateKey = LogicalDay.dateKeyOf(now);
    final items = await repo.listItems();
    final completions = await repo.listCompletions();
    final result = <WidgetTodoEntry>[];
    for (final item in items) {
      if (item.archived) continue;
      final applies = item.kind == TodoKind.weekly
          ? todoWeeklyDueOn(item, logicalToday)
          : todoDailyAppliesOn(item, logicalToday);
      if (!applies) continue;
      final periodKey = todoPeriodKeyForDate(item.kind, logicalToday);
      final done = completions.any(
        (completion) =>
            completion.itemId == item.id && completion.periodKey == periodKey,
      );
      if (done) continue;
      result.add(
        WidgetTodoEntry(
          id: item.id,
          title: item.title,
          dateKey: dateKey,
          done: false,
        ),
      );
      if (result.length >= maxTodos) break;
    }
    return result;
  }

  Future<List<WidgetGoalEntry>> _buildGoals(
    TodoRepository repo,
    DateTime now,
    AppLocalizationsExt l10n,
  ) async {
    final goals = await repo.listGoals();
    final result = <WidgetGoalEntry>[];
    for (final goal in goals) {
      if (!goal.isActive) continue;
      final links = await repo.listGoalCards(goal.id);
      final count = links.length;
      final targetKey = goal.targetDateKey;
      final progress = computeGoalProgress(goal, now);
      if (targetKey != null && targetKey.isNotEmpty) {
        result.add(
          WidgetGoalEntry(
            id: goal.id,
            title: goal.title,
            status: goal.status.name,
            progress: progress,
            progressText:
                l10n.widgetGoalProgressText(count, targetKey),
          ),
        );
      } else {
        result.add(
          WidgetGoalEntry(
            id: goal.id,
            title: goal.title,
            status: goal.status.name,
            progress: progress,
            progressText: l10n.widgetGoalProgressNoTarget(count),
          ),
        );
      }
    }
    return result;
  }

  /// Manual progress first, otherwise time-based progress from goal creation
  /// to the end of its target day. Returns `null` when neither is available.
  @visibleForTesting
  static double? computeGoalProgress(TodoGoal goal, DateTime now) =>
      goalProgressFraction(goal, now);

  Future<WidgetNote?> _readNote(String userId, String cardId) async {
    try {
      final card = await FileSystemService.instance.readCardFile(
        userId,
        cardId,
      );
      if (card == null) return null;
      return WidgetNote(
        text: extractNoteText(card),
        title: card.title ?? '',
      );
    } catch (error) {
      _logger.warning('Failed to read widget note $cardId: $error');
      return null;
    }
  }

  /// Reads the current text / title of a bound card (used by the editor sheet
  /// to prefill the text field and detect deleted cards).
  Future<WidgetNote?> readBoundNote(String cardId) async {
    final userId = await UserStorage.getUserId();
    if (userId == null || userId.isEmpty) return null;
    return _readNote(userId, cardId);
  }

  /// Same preview rule as the classic timeline card: rich content first,
  /// then the plain content field, then the raw fact.
  static String extractNoteText(CardData card) {
    String? rich;
    String? content;
    for (final config in card.uiConfigs) {
      final rawRich = config.data['rich_content'];
      if (rich == null && rawRich is String && rawRich.trim().isNotEmpty) {
        rich = rawRich;
      }
      final rawContent = config.data['content'];
      if (content == null && rawContent is String) {
        content = rawContent;
      }
    }
    final richText = richContentPreviewText(rich);
    if (richText != null && richText.isNotEmpty) return richText;
    if (content != null) {
      final preview = compactCardPreviewText(content);
      if (preview.isNotEmpty) return preview;
    }
    return compactCardPreviewText(card.fact ?? '');
  }

  // ── Native channel helpers ────────────────────────────────────────────────

  Future<void> pushSnapshot(WidgetSnapshot snapshot) async {
    try {
      await _channel.invokeMethod<bool>('updateSnapshot', {
        'json': snapshot.toJsonString(),
      });
    } on MissingPluginException {
      // Platform bridge unavailable (tests / non-Android).
    }
  }

  Future<Map<String, WidgetConfig>> fetchConfigs() async {
    try {
      final raw = await _channel.invokeMethod<Map<Object?, Object?>>(
        'getWidgetConfigs',
      );
      final configs = <String, WidgetConfig>{};
      if (raw == null) return configs;
      for (final entry in raw.entries) {
        final id = entry.key?.toString();
        final value = entry.value;
        if (id == null || id.isEmpty) continue;
        final config = value is String
            ? WidgetConfig.tryParse(value)
            : (value is Map
                ? WidgetConfig.fromJson(Map<String, dynamic>.from(value))
                : null);
        if (config != null) configs[id] = config;
      }
      return configs;
    } on MissingPluginException {
      return const {};
    } catch (error, stackTrace) {
      _logger.warning('Failed to read widget configs: $error', error, stackTrace);
      return const {};
    }
  }

  Future<WidgetConfig> fetchConfig(String widgetId) async {
    final configs = await fetchConfigs();
    return configs[widgetId] ?? const WidgetConfig();
  }

  Future<bool> setConfig(String widgetId, WidgetConfig config) async {
    try {
      final ok = await _channel.invokeMethod<bool>('setWidgetConfig', {
        'widgetId': widgetId,
        'config': config.toJsonString(),
      });
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } catch (error, stackTrace) {
      _logger.warning('Failed to save widget config: $error', error, stackTrace);
      return false;
    }
  }

  Future<bool> deleteConfig(String widgetId) async {
    try {
      final ok = await _channel.invokeMethod<bool>('deleteWidgetConfig', {
        'widgetId': widgetId,
      });
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } catch (error, stackTrace) {
      _logger.warning(
        'Failed to delete widget config: $error',
        error,
        stackTrace,
      );
      return false;
    }
  }
}
