import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/data/services/mood_diary_service.dart';
import 'package:color/db/app_database.dart';
import 'package:color/domain/models/mood_models.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/text_truncate.dart';
import 'package:color/utils/todo_schedule.dart';

final _logger = getLogger('SummaryContextBuilder');

/// Extra context attached to a scheduled summary: the user's mood diary and
/// todo / goal progress for the summary range.
class SummaryContextDigest {
  const SummaryContextDigest({
    required this.moodDigest,
    required this.todoDigest,
  });

  final String moodDigest;
  final String todoDigest;
}

/// Builds plain-text summaries of the mood diary and todo / goal data so
/// scheduled summaries can mention how the user felt and how goals advanced.
abstract final class SummaryContextBuilder {
  static const String noMoodData = '（这段时间没有情绪日记记录）';
  static const String noTodoData = '（这段时间没有安排待办）';
  static const String noGoalData = '（还没有长期目标）';
  static const String unavailableTodoData = '（待办与目标数据暂不可用）';

  static const int maxMoodNotes = 6;
  static const int maxUnfinishedTodos = 10;
  static const int maxGoalsListed = 8;

  /// Loads mood records and todo / goal data for [userId] within
  /// [rangeStart]..[rangeEnd]. Failures in one source never block the other:
  /// the summary still generates with a placeholder instead of failing.
  static Future<SummaryContextDigest> load({
    required String userId,
    required DateTime rangeStart,
    required DateTime rangeEnd,
    TodoRepository? todoRepository,
  }) async {
    var moodDigest = noMoodData;
    try {
      final data = await MoodDiaryService.instance.load(userId);
      moodDigest = buildMoodDigest(
        records: data.records,
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
      );
    } catch (e, st) {
      _logger.warning('Could not load mood digest for summary: $e', e, st);
    }

    var todoDigest = unavailableTodoData;
    try {
      if (AppDatabase.isInitialized) {
        final repository = todoRepository ?? TodoRepository.instance;
        final items = await repository.listItems();
        final completions = await repository.listCompletions();
        final goals = await repository.listGoals();
        todoDigest = [
          buildTodoDigest(
            items: items,
            completions: completions,
            rangeStart: rangeStart,
            rangeEnd: rangeEnd,
          ),
          buildGoalDigest(
            goals: goals,
            rangeStart: rangeStart,
            rangeEnd: rangeEnd,
          ),
        ].join('\n');
      }
    } catch (e, st) {
      _logger.warning('Could not load todo digest for summary: $e', e, st);
    }

    return SummaryContextDigest(moodDigest: moodDigest, todoDigest: todoDigest);
  }

  /// Mood entries whose physical timestamp falls inside the range, grouped
  /// into an overall distribution, per-day lines and note excerpts.
  static String buildMoodDigest({
    required List<MoodRecord> records,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) {
    final startMs = rangeStart.millisecondsSinceEpoch;
    final endMs = rangeEnd.millisecondsSinceEpoch;
    final inRange = records
        .where(
          (record) =>
              record.timestampMs >= startMs && record.timestampMs <= endMs,
        )
        .toList()
      ..sort((a, b) => a.timestampMs.compareTo(b.timestampMs));
    if (inRange.isEmpty) return noMoodData;

    final moodCounts = <String, int>{};
    final byDay = <String, Map<String, int>>{};
    for (final record in inRange) {
      final label = record.displayLabel;
      moodCounts[label] = (moodCounts[label] ?? 0) + 1;
      final day = byDay.putIfAbsent(record.dayKey, () => <String, int>{});
      day[label] = (day[label] ?? 0) + 1;
    }
    final sortedMoods = moodCounts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        if (byCount != 0) return byCount;
        return a.key.compareTo(b.key);
      });

    final buffer = StringBuffer()
      ..writeln('情绪日记：${inRange.length} 条记录，覆盖 ${byDay.length} 天。')
      ..writeln(
        '心情分布：${sortedMoods.map((entry) => '${entry.key} ×${entry.value}').join('；')}',
      );
    final days = byDay.keys.toList()..sort();
    buffer.writeln('按天：');
    for (final day in days) {
      final summary = byDay[day]!.entries
          .map((entry) => entry.value > 1
              ? '${entry.key} ×${entry.value}'
              : entry.key)
          .join('、');
      buffer.writeln('- $day：$summary');
    }

    final notes = inRange
        .where((record) => record.content.trim().isNotEmpty)
        .toList()
        .reversed
        .take(maxMoodNotes)
        .toList();
    if (notes.isNotEmpty) {
      buffer.writeln('备注摘录：');
      for (final record in notes) {
        final text = record.content.trim().replaceAll(RegExp(r'\s+'), ' ');
        buffer.writeln(
          '- ${record.dayKey} ${record.displayLabel}：${truncateText(text, 60)}',
        );
      }
    }
    return buffer.toString().trimRight();
  }

  /// Todo completion rate over the logical days covered by the range, plus
  /// the items that were not fully completed.
  static String buildTodoDigest({
    required List<TodoItem> items,
    required List<TodoCompletion> completions,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) {
    final startDay = LogicalDay.dateOf(rangeStart);
    final endDay = LogicalDay.dateOf(rangeEnd);
    final completed = <String>{
      for (final entry in completions) '${entry.itemId}|${entry.periodKey}',
    };

    var totalExpected = 0;
    var totalDone = 0;
    final unfinished = <String>[];
    for (final item in items) {
      var expected = 0;
      var done = 0;
      final seenPeriods = <String>{};
      var day = startDay;
      while (!day.isAfter(endDay)) {
        final due = item.kind == TodoKind.daily
            ? todoDailyAppliesOn(item, day)
            : todoWeeklyDueOn(item, day);
        if (due) {
          final periodKey = todoPeriodKeyForDate(item.kind, day);
          if (seenPeriods.add(periodKey)) {
            expected++;
            if (completed.contains('${item.id}|$periodKey')) done++;
          }
        }
        day = LogicalDay.addDays(day, 1);
      }
      if (expected == 0) continue;
      totalExpected += expected;
      totalDone += done;
      if (done < expected) {
        unfinished.add('${item.title}（$done/$expected）');
      }
    }

    if (totalExpected == 0) return '待办：$noTodoData';
    final rate = (totalDone * 100 / totalExpected).round();
    final buffer = StringBuffer()
      ..writeln(
        '待办：区间内应做 $totalExpected 次，已完成 $totalDone 次（完成率 $rate%）。',
      );
    if (unfinished.isNotEmpty) {
      final listed = unfinished.take(maxUnfinishedTodos).join('、');
      final more = unfinished.length > maxUnfinishedTodos
          ? ' 等 ${unfinished.length} 项'
          : '';
      buffer.writeln('未全部完成：$listed$more');
    } else {
      buffer.writeln('区间内安排的待办全部完成。');
    }
    return buffer.toString().trimRight();
  }

  /// Active goals and goals achieved during the range.
  static String buildGoalDigest({
    required List<TodoGoal> goals,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) {
    if (goals.isEmpty) return '长期目标：$noGoalData';
    final startMs = rangeStart.millisecondsSinceEpoch;
    final endMs = rangeEnd.millisecondsSinceEpoch;
    final active =
        goals.where((goal) => goal.status == TodoGoalStatus.active).toList();
    final achievedTotal =
        goals.where((goal) => goal.status == TodoGoalStatus.achieved).length;
    final achievedInRange = goals
        .where(
          (goal) =>
              goal.status == TodoGoalStatus.achieved &&
              goal.updatedAt >= startMs &&
              goal.updatedAt <= endMs,
        )
        .toList();

    final buffer = StringBuffer()
      ..writeln('长期目标：进行中 ${active.length} 个，已达成 $achievedTotal 个。');
    if (active.isNotEmpty) {
      final listed = active.take(maxGoalsListed).toList();
      buffer.writeln(
        '进行中：${listed.map(_goalLine).join('；')}'
        '${active.length > listed.length ? ' 等 ${active.length} 个' : ''}',
      );
    }
    if (achievedInRange.isNotEmpty) {
      final titles = achievedInRange.take(maxGoalsListed).map((g) => g.title);
      buffer.writeln('本期达成：${titles.join('、')}');
    }
    return buffer.toString().trimRight();
  }

  static String _goalLine(TodoGoal goal) {
    final target = goal.targetDateKey;
    if (target == null || target.isEmpty) return goal.title;
    return '${goal.title}（目标日 $target）';
  }
}
