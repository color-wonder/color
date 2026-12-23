import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/durations.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/todo_schedule.dart';

enum TodoSegment { daily, weekly, goals }

/// ViewModel for the todo tab. Holds loaded items/goals/completions and derives
/// the lists for the selected logical day / week and calendar markers.
class TodoViewModel extends ChangeNotifier {
  TodoViewModel({TodoRepository? repository, DateTime Function()? now})
      : _repo = repository ?? TodoRepository.instance,
        _now = now ?? DateTime.now {
    _selectedDate = LogicalDay.dateOf(_now());
    _focusedMonth = DateTime(_selectedDate.year, _selectedDate.month);
  }

  final TodoRepository _repo;
  final DateTime Function() _now;

  bool _started = false;
  bool _loading = true;
  bool _disposed = false;
  String? _error;
  TodoSegment _segment = TodoSegment.daily;
  late DateTime _selectedDate;
  late DateTime _focusedMonth;

  List<TodoItem> _items = const <TodoItem>[];
  List<TodoItem> _archivedItems = const <TodoItem>[];
  List<TodoGoal> _goals = const <TodoGoal>[];
  List<TodoCompletion> _completions = const <TodoCompletion>[];
  Set<String> _completedKeys = const <String>{};

  bool get started => _started;
  bool get loading => _loading;
  String? get error => _error;
  TodoSegment get segment => _segment;
  DateTime get selectedDate => _selectedDate;
  DateTime get focusedMonth => _focusedMonth;
  String get selectedDateKey => dateKey(_selectedDate);
  DateTime get today => LogicalDay.dateOf(_now());
  String get todayKey => dateKey(today);
  bool get isSelectedToday => selectedDateKey == todayKey;
  bool get isSelectedFuture => _selectedDate.isAfter(today);
  DateTime get selectedWeekStart => todoWeekStart(_selectedDate);
  DateTime get todayWeekStart => todoWeekStart(today);
  bool get isSelectedWeekCurrent => selectedWeekStart == todayWeekStart;
  bool get isSelectedWeekFuture => selectedWeekStart.isAfter(todayWeekStart);

  List<TodoItem> get items => _items;
  List<TodoItem> get archivedItems => _archivedItems;
  List<TodoGoal> get goals => _goals;
  List<TodoCompletion> get completions => _completions;

  /// Whether completion can be toggled for the current selection.
  ///
  /// Past days/weeks can be back-filled; future days/weeks stay read-only for
  /// completion until they arrive.
  bool get canToggleSelected {
    switch (_segment) {
      case TodoSegment.daily:
        return !isSelectedFuture;
      case TodoSegment.weekly:
        return !isSelectedWeekFuture;
      case TodoSegment.goals:
        return false;
    }
  }

  Future<void> start() async {
    if (_started) return;
    _started = true;
    _repo.addListener(_handleRepositoryChanged);
    // ColorRouter and the home shell may re-initialize the per-user database
    // during the first seconds after launch. Retry a few times instead of
    // leaving the tab permanently empty when the first query hits that gap.
    for (var attempt = 0; attempt < 6; attempt++) {
      await reload();
      if (_error == null) return;
      await Future<void>.delayed(AppDurations.ms300);
    }
  }

  void _handleRepositoryChanged() {
    if (!_started || _disposed) return;
    unawaited(reload());
  }

  Future<void> reload() async {
    try {
      final results = await Future.wait<Object>([
        _repo.listItems(includeArchived: true),
        _repo.listGoals(),
        _repo.listCompletions(),
      ]);
      if (_disposed) return;
      final allItems = results[0] as List<TodoItem>;
      _items = allItems.where((item) => !item.archived).toList();
      _archivedItems = allItems.where((item) => item.archived).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      _goals = results[1] as List<TodoGoal>;
      _completions = results[2] as List<TodoCompletion>;
      _completedKeys = <String>{
        for (final completion in _completions)
          '${completion.itemId}:${completion.periodKey}',
      };
      _error = null;
    } catch (e) {
      if (_disposed) return;
      _error = '$e';
    } finally {
      if (!_disposed) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  void setSegment(TodoSegment segment) {
    if (_segment == segment) return;
    _segment = segment;
    notifyListeners();
  }

  void selectDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (_sameDate(normalized, _selectedDate)) return;
    _selectedDate = normalized;
    _focusedMonth = DateTime(normalized.year, normalized.month);
    notifyListeners();
  }

  void setFocusedMonth(DateTime month) {
    final normalized = DateTime(month.year, month.month);
    if (_focusedMonth.year == normalized.year &&
        _focusedMonth.month == normalized.month) {
      return;
    }
    _focusedMonth = normalized;
    notifyListeners();
  }

  void goToToday() {
    final todayDate = today;
    _selectedDate = todayDate;
    _focusedMonth = DateTime(todayDate.year, todayDate.month);
    notifyListeners();
  }

  bool isDone(int itemId, String periodKey) =>
      _completedKeys.contains('$itemId:$periodKey');

  /// Period key used when checking [item] on the currently selected day.
  String periodKeyForItemOnSelected(TodoItem item) {
    if (item.kind == TodoKind.weekly) {
      return todoPeriodKeyForDate(TodoKind.weekly, _selectedDate);
    }
    return dateKey(_selectedDate);
  }

  bool isItemDoneOnSelected(TodoItem item) =>
      isDone(item.id, periodKeyForItemOnSelected(item));

  bool _isDailyOn(TodoItem item, DateTime day) =>
      todoDailyAppliesOn(item, day);

  bool _isWeeklyDueOn(TodoItem item, DateTime day) =>
      todoWeeklyDueOn(item, day);

  /// Daily items that appear on the selected logical day.
  List<TodoItem> get dailyItemsForSelected {
    final list = _items
        .where((item) => _isDailyOn(item, _selectedDate))
        .toList();
    list.sort(_compareItems);
    return list;
  }

  /// Weekly items whose anchored weekday falls on the selected day.
  List<TodoItem> get weeklyItemsDueOnSelected {
    final list = _items
        .where((item) => _isWeeklyDueOn(item, _selectedDate))
        .toList();
    list.sort(_compareItems);
    return list;
  }

  /// All daily + weekday-due weekly items relevant to the selected day, split
  /// by completion state.
  ({List<TodoItem> pending, List<TodoItem> completed}) dailySections() {
    final all = <TodoItem>[...dailyItemsForSelected, ...weeklyItemsDueOnSelected];
    final pending = <TodoItem>[];
    final completed = <TodoItem>[];
    for (final item in all) {
      if (isItemDoneOnSelected(item)) {
        completed.add(item);
      } else {
        pending.add(item);
      }
    }
    pending.sort(_compareItems);
    completed.sort(_compareItems);
    return (pending: pending, completed: completed);
  }

  /// Weekly items active in the selected logical week.
  List<TodoItem> get weeklyItemsForSelected {
    final weekStartKey = dateKey(selectedWeekStart);
    final weekEndKey = dateKey(LogicalDay.addDays(selectedWeekStart, 6));
    final list = _items.where((item) {
      if (item.kind != TodoKind.weekly) return false;
      if (item.longTerm) {
        return item.startDateKey.compareTo(weekEndKey) <= 0;
      }
      return item.startDateKey.compareTo(weekStartKey) >= 0 &&
          item.startDateKey.compareTo(weekEndKey) <= 0;
    }).toList();
    list.sort(_compareItems);
    return list;
  }

  ({List<TodoItem> pending, List<TodoItem> completed}) weeklySections() {
    final pending = <TodoItem>[];
    final completed = <TodoItem>[];
    for (final item in weeklyItemsForSelected) {
      if (isItemDoneOnSelected(item)) {
        completed.add(item);
      } else {
        pending.add(item);
      }
    }
    return (pending: pending, completed: completed);
  }

  List<TodoGoal> get activeGoals {
    final list = _goals.where((goal) => goal.status == TodoGoalStatus.active).toList();
    list.sort(_compareGoals);
    return list;
  }

  List<TodoGoal> get inactiveGoals {
    final list = _goals.where((goal) => goal.status != TodoGoalStatus.active).toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  int completionCountOnDay(DateTime day) {
    final key = dateKey(day);
    var count = 0;
    for (final completion in _completions) {
      if (completion.logicalDate == key) count++;
    }
    return count;
  }

  /// Marker state for [day]: pending (not every item done) and completed
  /// (at least one done item or completion history).
  ({bool hasPending, bool hasCompleted}) dayMarkersOn(DateTime day) {
    var hasPending = false;
    var hasCompleted = false;
    final dailyKey = dateKey(day);
    final weekKey = todoPeriodKeyForDate(TodoKind.weekly, day);
    for (final item in _items) {
      if (_isDailyOn(item, day)) {
        if (isDone(item.id, dailyKey)) {
          hasCompleted = true;
        } else {
          hasPending = true;
        }
      } else if (_isWeeklyDueOn(item, day)) {
        if (isDone(item.id, weekKey)) {
          hasCompleted = true;
        } else {
          hasPending = true;
        }
      }
    }
    if (!hasCompleted && completionCountOnDay(day) > 0) {
      hasCompleted = true;
    }
    return (hasPending: hasPending, hasCompleted: hasCompleted);
  }

  /// Persists a drag-reordered pending list. The given order becomes the new
  /// `sortOrder` (0..n-1) for those items and updates the local state right
  /// away so the list does not jump while the write is in flight.
  Future<void> reorderPending(List<TodoItem> ordered) async {
    if (ordered.isEmpty) return;
    final byId = <int, TodoItem>{};
    for (var i = 0; i < ordered.length; i++) {
      byId[ordered[i].id] = ordered[i].copyWith(sortOrder: i);
    }
    _items = [
      for (final item in _items) byId[item.id] ?? item,
    ]..sort(_compareItems);
    notifyListeners();
    try {
      await _repo.reorderItems(ordered);
    } catch (e) {
      if (!_disposed) _error = '$e';
      await reload();
    }
  }

  /// Archives or restores [item] and reloads both active and archive lists.
  Future<void> setArchived(TodoItem item, bool archived) async {
    await _repo.setItemArchived(item.id, archived);
    await reload();
  }

  Future<void> toggleItemDone(TodoItem item, {required bool completed}) async {
    if (!canToggleSelected) return;
    await _repo.setItemCompleted(
      item.id,
      completed,
      now: _now(),
      logicalDate: _selectedDate,
    );
  }

  DateTime _logicalCreated(TodoItem item) => LogicalDay.dateOf(
      DateTime.fromMillisecondsSinceEpoch(item.createdAt));

  int _compareItems(TodoItem a, TodoItem b) {
    final order = a.sortOrder.compareTo(b.sortOrder);
    if (order != 0) return order;
    final created = _logicalCreated(a).compareTo(_logicalCreated(b));
    if (created != 0) return created;
    return a.id.compareTo(b.id);
  }

  int _compareGoals(TodoGoal a, TodoGoal b) {
    final order = a.sortOrder.compareTo(b.sortOrder);
    if (order != 0) return order;
    return b.updatedAt.compareTo(a.updatedAt);
  }

  static bool _sameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  void dispose() {
    _disposed = true;
    if (_started) _repo.removeListener(_handleRepositoryChanged);
    super.dispose();
  }
}
