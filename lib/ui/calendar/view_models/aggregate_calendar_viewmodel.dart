import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:logging/logging.dart';

import 'package:color/data/repositories/color_router.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/data/services/mood_diary_service.dart';
import 'package:color/data/services/summary_store.dart';
import 'package:color/domain/models/calendar_model.dart';
import 'package:color/domain/models/mood_models.dart';
import 'package:color/domain/models/summary_record.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/durations.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/result.dart';
import 'package:color/utils/todo_schedule.dart';
import 'package:color/utils/user_storage.dart';

/// A todo item scheduled for a specific day inside the aggregate calendar.
class AggregateTodoEntry {
  const AggregateTodoEntry({
    required this.item,
    required this.periodKey,
    required this.completed,
  });

  final TodoItem item;
  final String periodKey;
  final bool completed;
}

/// ViewModel for the aggregate calendar page: merges cards, todos, mood diary
/// entries and summaries for the visible month / selected day.
class AggregateCalendarViewModel extends ChangeNotifier {
  AggregateCalendarViewModel({
    ColorRouter? router,
    DateTime Function()? now,
  })  : _router = router ?? ColorRouter(),
        _now = now ?? DateTime.now {
    final current = _now();
    _today = LogicalDay.dateOf(current);
    _focusedMonth = DateTime(_today.year, _today.month);
    _selectedDay = _today;
  }

  final Logger _logger = getLogger('AggregateCalendarViewModel');
  final ColorRouter _router;
  final DateTime Function() _now;

  late DateTime _today;
  late DateTime _focusedMonth;
  late DateTime _selectedDay;
  bool _loading = false;
  bool _disposed = false;

  final Map<String, List<CalendarCard>> _cardsByDay = {};
  final Set<String> _loadedCardMonths = {};
  List<TodoItem> _todoItems = const [];
  Set<String> _completedKeys = const {};
  Set<String> _completionDays = const {};
  List<MoodRecord> _moodRecords = const [];
  List<SummaryRecord> _summaries = const [];

  DateTime get today => _today;
  DateTime get focusedMonth => _focusedMonth;
  DateTime get selectedDay => _selectedDay;
  bool get loading => _loading;

  Future<void> reload() async {
    _today = LogicalDay.dateOf(_now());
    _loadedCardMonths.clear();
    _cardsByDay.clear();
    _loading = true;
    _notify();
    await _loadMonthCards(_focusedMonth);
    await _loadTodos();
    await _loadMoods();
    await _loadSummaries();
    _loading = false;
    _notify();
  }

  void previousMonth() => _changeMonth(-1);

  void nextMonth() => _changeMonth(1);

  void _changeMonth(int delta) {
    _focusedMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + delta);
    _notify();
    unawaited(_loadMonthCards(_focusedMonth).then((_) => _notify()));
  }

  void selectDay(DateTime day) {
    final normalized = DateTime(day.year, day.month, day.day);
    if (_sameDay(normalized, _selectedDay)) return;
    _selectedDay = normalized;
    _notify();
  }

  void goToday() {
    _today = LogicalDay.dateOf(_now());
    _focusedMonth = DateTime(_today.year, _today.month);
    _selectedDay = _today;
    _notify();
    unawaited(_loadMonthCards(_focusedMonth).then((_) => _notify()));
  }

  List<CalendarCard> cardsOn(DateTime day) =>
      _cardsByDay[dateKey(day)] ?? const <CalendarCard>[];

  List<AggregateTodoEntry> todosOn(DateTime day) {
    final result = <AggregateTodoEntry>[];
    for (final item in _todoItems) {
      final isDaily = todoDailyAppliesOn(item, day);
      final isWeekly = todoWeeklyDueOn(item, day);
      if (!isDaily && !isWeekly) continue;
      final periodKey = isWeekly
          ? todoPeriodKeyForDate(TodoKind.weekly, day)
          : dateKey(day);
      result.add(
        AggregateTodoEntry(
          item: item,
          periodKey: periodKey,
          completed: _completedKeys.contains('${item.id}:$periodKey'),
        ),
      );
    }
    return result;
  }

  bool hasTodoOn(DateTime day) =>
      todosOn(day).isNotEmpty || _completionDays.contains(dateKey(day));

  List<MoodRecord> moodsOn(DateTime day) {
    final key = dateKey(day);
    final result = _moodRecords.where((r) => r.dayKey == key).toList()
      ..sort((a, b) => a.timestampMs.compareTo(b.timestampMs));
    return result;
  }

  List<SummaryRecord> summariesOn(DateTime day) {
    final key = dateKey(day);
    return _summaries
        .where((record) => summaryDayKey(record) == key)
        .toList(growable: false);
  }

  static String summaryDayKey(SummaryRecord record) {
    final occurrence = record.occurrence.toLocal();
    return dateKey(occurrence);
  }

  Future<void> _loadMonthCards(DateTime month) async {
    final monthKey = DateFormat('yyyy-MM').format(month);
    if (_loadedCardMonths.contains(monthKey)) return;
    final start = DateTime(month.year, month.month, 1);
    final end =
        DateTime(month.year, month.month + 1, 1).subtract(AppDurations.sec1);
    try {
      final result = await _router.fetchCalendarData(
        start.millisecondsSinceEpoch ~/ 1000,
        end.millisecondsSinceEpoch ~/ 1000,
      );
      result.when(
        onOk: (days) {
          _loadedCardMonths.add(monthKey);
          for (final day in days) {
            final date =
                DateTime.fromMillisecondsSinceEpoch(day.timestamp * 1000)
                    .toLocal();
            _cardsByDay[dateKey(date)] = day.cards;
          }
        },
        onError: (error, _) {
          _logger.warning('Failed to load month cards: $error');
        },
      );
    } catch (e) {
      _logger.warning('Failed to load month cards: $e');
    }
  }

  Future<void> _loadTodos() async {
    try {
      final items = await TodoRepository.instance.listItems();
      final completions = await TodoRepository.instance.listCompletions();
      _todoItems = items;
      _completedKeys = {
        for (final completion in completions)
          '${completion.itemId}:${completion.periodKey}',
      };
      _completionDays = {
        for (final completion in completions) completion.logicalDate,
      };
    } catch (e) {
      _logger.warning('Failed to load todos: $e');
    }
  }

  Future<void> _loadMoods() async {
    try {
      final userId = await UserStorage.getUserId();
      if (userId == null) {
        _moodRecords = const [];
        return;
      }
      final data = await MoodDiaryService.instance.load(userId);
      _moodRecords = data.records;
    } catch (e) {
      _logger.warning('Failed to load mood diary: $e');
    }
  }

  Future<void> _loadSummaries() async {
    try {
      final userId = await UserStorage.getUserId();
      if (userId == null) {
        _summaries = const [];
        return;
      }
      _summaries = await SummaryStore.instance.listSummaries(userId);
    } catch (e) {
      _logger.warning('Failed to load summaries: $e');
    }
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
