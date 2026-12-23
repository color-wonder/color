import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:color/db/app_database.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/todo_schedule.dart';

/// Repository for todo items, completions, long-term goals and goal-card links.
///
/// All reminder scheduling is delegated through [onRemindersChanged], set by
/// the notification service at startup, so repository tests stay pure database
/// tests without touching platform plugins.
class TodoRepository extends ChangeNotifier {
  TodoRepository({AppDatabase? db, DateTime Function()? now})
      : _dbOverride = db,
        _now = now ?? DateTime.now;

  static final TodoRepository instance = TodoRepository();

  final AppDatabase? _dbOverride;
  final DateTime Function() _now;

  AppDatabase get _db => _dbOverride ?? AppDatabase.instance;

  /// Called after any mutation (via microtask) to rebuild local reminders.
  Future<void> Function()? onRemindersChanged;

  DateTime _timestamp() => _now();
  int _nowMs() => _timestamp().millisecondsSinceEpoch;

  void _notifyChanged() {
    notifyListeners();
    final hook = onRemindersChanged;
    if (hook != null) {
      unawaited(hook().catchError((Object _) {}));
    }
  }

  // ── Mapping helpers ──────────────────────────────────────────────────────

  TodoReminder _reminderFromColumns({
    required String? mode,
    required int? hour,
    required int? minute,
    required String? weekdaysJson,
    required int? intervalMinutes,
    required int? windowStart,
    required int? windowEnd,
  }) {
    final modeValue = TodoReminderMode.values.firstWhere(
      (value) => value.name == mode,
      orElse: () => TodoReminderMode.none,
    );
    var days = const <int>[DateTime.monday];
    if (weekdaysJson != null && weekdaysJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(weekdaysJson);
        if (decoded is List) {
          final parsed = decoded
              .whereType<num>()
              .map((value) => value.toInt())
              .toList(growable: false);
          if (parsed.isNotEmpty) days = parsed;
        }
      } catch (_) {
        // Keep the default weekday for legacy/corrupt rows.
      }
    }
    return TodoReminder(
      mode: modeValue,
      hour: hour ?? 9,
      minute: minute ?? 0,
      weekdays: days,
      intervalMinutes: intervalMinutes ?? 60,
      activeWindowStart: windowStart ?? 8 * 60,
      activeWindowEnd: windowEnd ?? 23 * 60,
    ).sanitized();
  }

  String? _weekdaysJson(TodoReminder reminder) =>
      reminder.mode == TodoReminderMode.weekly
          ? jsonEncode(reminder.weekdays)
          : null;

  TodoItem _itemFromRow(TodoItemRow row) {
    final kind = TodoKind.values.firstWhere(
      (value) => value.name == row.kind,
      orElse: () => TodoKind.daily,
    );
    final startDateKey = row.startDateKey ??
        LogicalDay.dateKeyOf(
          DateTime.fromMillisecondsSinceEpoch(row.createdAt),
        );
    return TodoItem(
      id: row.id,
      title: row.title,
      description: row.description ?? '',
      note: row.note ?? '',
      kind: kind,
      startDateKey: startDateKey,
      longTerm: row.longTerm,
      reminder: _reminderFromColumns(
        mode: row.reminderMode,
        hour: row.reminderHour,
        minute: row.reminderMinute,
        weekdaysJson: row.reminderWeekdays,
        intervalMinutes: row.reminderIntervalMinutes,
        windowStart: row.activeWindowStart,
        windowEnd: row.activeWindowEnd,
      ),
      snoozedUntil: row.snoozedUntil,
      archived: row.archived,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      sortOrder: row.sortOrder,
    );
  }

  TodoGoal _goalFromRow(TodoGoalRow row) {
    final status = TodoGoalStatus.values.firstWhere(
      (value) => value.name == row.status,
      orElse: () => TodoGoalStatus.active,
    );
    return TodoGoal(
      id: row.id,
      title: row.title,
      description: row.description ?? '',
      targetDateKey: row.targetDateKey,
      status: status,
      reminder: _reminderFromColumns(
        mode: row.reminderMode,
        hour: row.reminderHour,
        minute: row.reminderMinute,
        weekdaysJson: row.reminderWeekdays,
        intervalMinutes: row.reminderIntervalMinutes,
        windowStart: row.activeWindowStart,
        windowEnd: row.activeWindowEnd,
      ),
      snoozedUntil: row.snoozedUntil,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      sortOrder: row.sortOrder,
      manualProgress: row.manualProgress,
      milestones: GoalMilestone.decodeList(row.milestonesJson),
    );
  }

  TodoReminder _normalizeItemReminder(
    TodoKind kind,
    bool longTerm,
    TodoReminder reminder,
  ) {
    final clean = reminder.sanitized();
    if (!longTerm) {
      if (clean.mode == TodoReminderMode.none) return clean;
      return clean.copyWith(mode: TodoReminderMode.atDue);
    }
    if (clean.mode == TodoReminderMode.atDue) {
      return clean.copyWith(mode: TodoReminderMode.daily);
    }
    return clean;
  }

  // ── Todo items ───────────────────────────────────────────────────────────

  Future<List<TodoItem>> listItems({bool includeArchived = false}) async {
    final query = _db.select(_db.todoItems);
    if (!includeArchived) {
      query.where((table) => table.archived.equals(false));
    }
    query.orderBy([
      (table) => OrderingTerm.asc(table.sortOrder),
      (table) => OrderingTerm.asc(table.createdAt),
      (table) => OrderingTerm.asc(table.id),
    ]);
    final rows = await query.get();
    return rows.map(_itemFromRow).toList(growable: false);
  }

  Future<TodoItem?> getItem(int id) async {
    final row = await (_db.select(_db.todoItems)
          ..where((table) => table.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _itemFromRow(row);
  }

  Future<int> addItem({
    required String title,
    String description = '',
    String note = '',
    required TodoKind kind,
    required String startDateKey,
    bool longTerm = false,
    required TodoReminder reminder,
  }) async {
    final nowMs = _nowMs();
    final cleanReminder = _normalizeItemReminder(kind, longTerm, reminder);
    final id = await _db.into(_db.todoItems).insert(
          TodoItemsCompanion.insert(
            title: title.trim(),
            description: Value(description.trim()),
            note: Value(note.trim()),
            kind: kind.name,
            startDateKey: Value(startDateKey),
            longTerm: Value(longTerm),
            reminderMode: Value(cleanReminder.mode.name),
            reminderHour: Value(cleanReminder.hour),
            reminderMinute: Value(cleanReminder.minute),
            reminderWeekdays: Value(_weekdaysJson(cleanReminder)),
            reminderIntervalMinutes: Value(cleanReminder.intervalMinutes),
            activeWindowStart: Value(cleanReminder.activeWindowStart),
            activeWindowEnd: Value(cleanReminder.activeWindowEnd),
            archived: const Value(false),
            sortOrder: const Value(0),
            createdAt: nowMs,
            updatedAt: nowMs,
          ),
        );
    _notifyChanged();
    return id;
  }

  Future<void> updateItem(TodoItem item) async {
    final nowMs = _nowMs();
    final cleanReminder =
        _normalizeItemReminder(item.kind, item.longTerm, item.reminder);
    await (_db.update(_db.todoItems)
          ..where((table) => table.id.equals(item.id)))
        .write(
      TodoItemsCompanion(
        title: Value(item.title.trim()),
        description: Value(item.description.trim()),
        note: Value(item.note.trim()),
        kind: Value(item.kind.name),
        startDateKey: Value(item.startDateKey),
        longTerm: Value(item.longTerm),
        dueAt: const Value(null),
        reminderMode: Value(cleanReminder.mode.name),
        reminderHour: Value(cleanReminder.hour),
        reminderMinute: Value(cleanReminder.minute),
        reminderWeekdays: Value(_weekdaysJson(cleanReminder)),
        reminderIntervalMinutes: Value(cleanReminder.intervalMinutes),
        activeWindowStart: Value(cleanReminder.activeWindowStart),
        activeWindowEnd: Value(cleanReminder.activeWindowEnd),
        snoozedUntil: const Value(null),
        archived: Value(item.archived),
        sortOrder: Value(item.sortOrder),
        updatedAt: Value(nowMs),
      ),
    );
    _notifyChanged();
  }

  Future<void> deleteItem(int itemId) async {
    await _db.transaction(() async {
      await (_db.delete(_db.todoCompletions)
            ..where((table) => table.itemId.equals(itemId)))
          .go();
      await (_db.delete(_db.todoItems)
            ..where((table) => table.id.equals(itemId)))
          .go();
    });
    _notifyChanged();
  }

  // ── Completions ──────────────────────────────────────────────────────────

  Future<List<TodoCompletion>> listCompletions() async {
    final rows = await _db.select(_db.todoCompletions).get();
    return rows
        .map(
          (row) => TodoCompletion(
            id: row.id,
            itemId: row.itemId,
            periodKey: row.periodKey,
            logicalDate: row.logicalDate,
            completedAt: row.completedAt,
          ),
        )
        .toList(growable: false);
  }

  Future<bool> isPeriodCompleted(int itemId, String periodKey) async {
    final row = await (_db.select(_db.todoCompletions)
          ..where((table) =>
              table.itemId.equals(itemId) &
              table.periodKey.equals(periodKey)))
        .getSingleOrNull();
    return row != null;
  }

  String _periodKeyForItem(TodoItem item, DateTime logicalDay) {
    if (!item.longTerm) {
      return todoPeriodKeyForDate(item.kind, item.startDate);
    }
    return todoPeriodKeyForDate(item.kind, logicalDay);
  }

  /// Checks or unchecks [itemId] for the period containing [now] (or the
  /// explicit [logicalDate] when back-filling a past day/week).
  Future<void> setItemCompleted(
    int itemId,
    bool completed, {
    DateTime? now,
    DateTime? logicalDate,
  }) async {
    final item = await getItem(itemId);
    if (item == null) return;
    final at = now ?? _timestamp();
    final recordDay = logicalDate == null
        ? LogicalDay.dateOf(at)
        : DateTime(logicalDate.year, logicalDate.month, logicalDate.day);
    final periodKey = _periodKeyForItem(item, recordDay);
    if (completed) {
      await _db.into(_db.todoCompletions).insert(
            TodoCompletionsCompanion.insert(
              itemId: itemId,
              periodKey: periodKey,
              logicalDate: dateKey(recordDay),
              completedAt: at.millisecondsSinceEpoch,
            ),
            mode: InsertMode.insertOrIgnore,
          );
      await (_db.update(_db.todoItems)
            ..where((table) => table.id.equals(itemId)))
          .write(const TodoItemsCompanion(snoozedUntil: Value(null)));
    } else {
      await (_db.delete(_db.todoCompletions)
            ..where((table) =>
                table.itemId.equals(itemId) &
                table.periodKey.equals(periodKey)))
          .go();
    }
    _notifyChanged();
  }

  // ── Snooze ───────────────────────────────────────────────────────────────

  Future<void> snoozeItem(int itemId, DateTime until) async {
    final item = await getItem(itemId);
    if (item == null) return;
    final periodKey = _periodKeyForItem(item, LogicalDay.dateOf(_timestamp()));
    if (await isPeriodCompleted(itemId, periodKey)) return;
    await (_db.update(_db.todoItems)
          ..where((table) => table.id.equals(itemId)))
        .write(
      TodoItemsCompanion(
        snoozedUntil: Value(until.millisecondsSinceEpoch),
      ),
    );
    _notifyChanged();
  }

  // ── Goals ────────────────────────────────────────────────────────────────

  Future<List<TodoGoal>> listGoals() async {
    final query = _db.select(_db.todoGoals)
      ..orderBy([
        (table) => OrderingTerm.asc(table.sortOrder),
        (table) => OrderingTerm.desc(table.updatedAt),
        (table) => OrderingTerm.desc(table.id),
      ]);
    final rows = await query.get();
    return rows.map(_goalFromRow).toList(growable: false);
  }

  Future<TodoGoal?> getGoal(int id) async {
    final row = await (_db.select(_db.todoGoals)
          ..where((table) => table.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _goalFromRow(row);
  }

  Future<int> addGoal({
    required String title,
    String description = '',
    String? targetDateKey,
    required TodoReminder reminder,
  }) async {
    final nowMs = _nowMs();
    final cleanReminder = reminder.sanitized();
    final id = await _db.into(_db.todoGoals).insert(
          TodoGoalsCompanion.insert(
            title: title.trim(),
            description: Value(description.trim()),
            targetDateKey: Value(targetDateKey),
            status: Value(TodoGoalStatus.active.name),
            reminderMode: Value(cleanReminder.mode.name),
            reminderHour: Value(cleanReminder.hour),
            reminderMinute: Value(cleanReminder.minute),
            reminderWeekdays: Value(_weekdaysJson(cleanReminder)),
            reminderIntervalMinutes: Value(cleanReminder.intervalMinutes),
            activeWindowStart: Value(cleanReminder.activeWindowStart),
            activeWindowEnd: Value(cleanReminder.activeWindowEnd),
            snoozedUntil: const Value(null),
            sortOrder: const Value(0),
            createdAt: nowMs,
            updatedAt: nowMs,
          ),
        );
    _notifyChanged();
    return id;
  }

  Future<void> updateGoal(TodoGoal goal) async {
    final nowMs = _nowMs();
    final cleanReminder = goal.reminder.sanitized();
    await (_db.update(_db.todoGoals)
          ..where((table) => table.id.equals(goal.id)))
        .write(
      TodoGoalsCompanion(
        title: Value(goal.title.trim()),
        description: Value(goal.description.trim()),
        targetDateKey: Value(goal.targetDateKey),
        status: Value(goal.status.name),
        reminderMode: Value(cleanReminder.mode.name),
        reminderHour: Value(cleanReminder.hour),
        reminderMinute: Value(cleanReminder.minute),
        reminderWeekdays: Value(_weekdaysJson(cleanReminder)),
        reminderIntervalMinutes: Value(cleanReminder.intervalMinutes),
        activeWindowStart: Value(cleanReminder.activeWindowStart),
        activeWindowEnd: Value(cleanReminder.activeWindowEnd),
        snoozedUntil: const Value(null),
        sortOrder: Value(goal.sortOrder),
        manualProgress: Value(goal.manualProgress),
        milestonesJson: Value(
          goal.milestones.isEmpty
              ? null
              : GoalMilestone.encodeList(goal.milestones),
        ),
        updatedAt: Value(nowMs),
      ),
    );
    _notifyChanged();
  }

  /// Persists a new manual order for [ordered] items (sortOrder = position).
  Future<void> reorderItems(List<TodoItem> ordered) async {
    if (ordered.isEmpty) return;
    final nowMs = _nowMs();
    await _db.transaction(() async {
      for (var i = 0; i < ordered.length; i++) {
        await (_db.update(_db.todoItems)
              ..where((table) => table.id.equals(ordered[i].id)))
            .write(
          TodoItemsCompanion(
            sortOrder: Value(i),
            updatedAt: Value(nowMs),
          ),
        );
      }
    });
    _notifyChanged();
  }

  /// Archives or restores a todo item; archived items are hidden from active
  /// lists and shown in the archive view.
  Future<void> setItemArchived(int itemId, bool archived) async {
    final nowMs = _nowMs();
    await (_db.update(_db.todoItems)
          ..where((table) => table.id.equals(itemId)))
        .write(
      TodoItemsCompanion(
        archived: Value(archived),
        updatedAt: Value(nowMs),
      ),
    );
    _notifyChanged();
  }

  Future<void> setGoalStatus(int goalId, TodoGoalStatus status) async {
    final nowMs = _nowMs();
    await (_db.update(_db.todoGoals)
          ..where((table) => table.id.equals(goalId)))
        .write(
      TodoGoalsCompanion(
        status: Value(status.name),
        snoozedUntil: const Value(null),
        updatedAt: Value(nowMs),
      ),
    );
    _notifyChanged();
  }

  Future<void> snoozeGoal(int goalId, DateTime until) async {
    await (_db.update(_db.todoGoals)
          ..where((table) =>
              table.id.equals(goalId) &
              table.status.equals(TodoGoalStatus.active.name)))
        .write(
      TodoGoalsCompanion(
        snoozedUntil: Value(until.millisecondsSinceEpoch),
      ),
    );
    _notifyChanged();
  }

  /// Deletes the goal and its card links, returning the linked card ids so the
  /// caller can remove those workspace cards.
  Future<List<String>> deleteGoal(int goalId) async {
    late List<String> cardIds;
    await _db.transaction(() async {
      final rows = await (_db.select(_db.goalCards)
            ..where((table) => table.goalId.equals(goalId)))
          .get();
      cardIds = rows.map((row) => row.cardId).toList(growable: false);
      await (_db.delete(_db.goalCards)
            ..where((table) => table.goalId.equals(goalId)))
          .go();
      await (_db.delete(_db.todoGoals)
            ..where((table) => table.id.equals(goalId)))
          .go();
    });
    _notifyChanged();
    return cardIds;
  }

  // ── Goal follow-up card links ───────────────────────────────────────────

  Future<void> linkGoalCard(int goalId, String cardId) async {
    await _db.into(_db.goalCards).insert(
          GoalCardsCompanion.insert(
            goalId: goalId,
            cardId: cardId,
            createdAt: _nowMs(),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    _notifyChanged();
  }

  Future<void> unlinkGoalCard(int goalId, String cardId) async {
    await (_db.delete(_db.goalCards)
          ..where((table) =>
              table.goalId.equals(goalId) & table.cardId.equals(cardId)))
        .go();
    _notifyChanged();
  }

  Future<void> removeGoalCardLinkByCardId(String cardId) async {
    await (_db.delete(_db.goalCards)
          ..where((table) => table.cardId.equals(cardId)))
        .go();
    _notifyChanged();
  }

  Future<List<GoalCardLink>> listGoalCards(int goalId) async {
    final rows = await (_db.select(_db.goalCards)
          ..where((table) => table.goalId.equals(goalId))
          ..orderBy([
            (table) => OrderingTerm.desc(table.createdAt),
            (table) => OrderingTerm.desc(table.cardId),
          ]))
        .get();
    return rows
        .map(
          (row) => GoalCardLink(
            goalId: row.goalId,
            cardId: row.cardId,
            createdAt: row.createdAt,
          ),
        )
        .toList(growable: false);
  }

  Future<List<String>> listAllGoalCardIds() async {
    final rows = await _db.select(_db.goalCards).get();
    return rows.map((row) => row.cardId).toList(growable: false);
  }
}
