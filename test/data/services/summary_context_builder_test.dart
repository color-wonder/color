import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/services/summary_context_builder.dart';
import 'package:color/domain/models/mood_models.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/utils/date_util.dart';

MoodRecord _mood(
  String id,
  DateTime time,
  String name,
  String emoji, {
  String content = '',
}) {
  return MoodRecord(
    id: id,
    dayKey: dateKey(time),
    timestampMs: time.millisecondsSinceEpoch,
    moodId: 'default',
    name: name,
    emoji: emoji,
    category: MoodCategory.happy,
    content: content,
  );
}

void main() {
  final rangeStart = DateTime(2026, 12, 20, 1);
  final rangeEnd = DateTime(2026, 12, 23, 0, 59, 59, 999);

  group('SummaryContextBuilder.buildMoodDigest', () {
    test('counts moods per range and per day with note excerpts', () {
      final digest = SummaryContextBuilder.buildMoodDigest(
        records: [
          _mood('a', DateTime(2026, 12, 19, 23, 30), '平静', '😌',
              content: '范围外记录'),
          _mood('b', DateTime(2026, 12, 20, 9), '开心', '😊', content: '早起跑步'),
          _mood('c', DateTime(2026, 12, 20, 22), '开心', '😊', content: '晚上读书'),
          _mood('d', DateTime(2026, 12, 21, 10), '疲惫', '😪', content: '有点累'),
        ],
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
      );

      expect(digest, contains('3 条记录，覆盖 2 天'));
      expect(digest, contains('心情分布：开心 😊 ×2；疲惫 😪 ×1'));
      expect(digest, contains('- 2026-12-20：开心 😊 ×2'));
      expect(digest, contains('- 2026-12-21：疲惫 😪'));
      expect(digest, contains('早起跑步'));
      expect(digest, contains('晚上读书'));
      expect(digest, isNot(contains('范围外记录')));
    });

    test('returns a placeholder when no mood entry falls in range', () {
      final digest = SummaryContextBuilder.buildMoodDigest(
        records: [
          _mood('a', DateTime(2026, 12, 19, 23, 30), '平静', '😌'),
        ],
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
      );
      expect(digest, SummaryContextBuilder.noMoodData);
    });
  });

  group('SummaryContextBuilder.buildTodoDigest', () {
    const daily = TodoItem(
      id: 1,
      title: '每天喝水',
      kind: TodoKind.daily,
      startDateKey: '2026-12-20',
      longTerm: true,
      createdAt: 0,
      updatedAt: 0,
    );
    const single = TodoItem(
      id: 2,
      title: '写周报',
      kind: TodoKind.daily,
      startDateKey: '2026-12-21',
      createdAt: 0,
      updatedAt: 0,
    );
    const weekly = TodoItem(
      id: 3,
      title: '每周复盘',
      kind: TodoKind.weekly,
      startDateKey: '2026-12-14',
      longTerm: true,
      createdAt: 0,
      updatedAt: 0,
    );

    test('computes completion rate across daily, single and weekly items', () {
      final digest = SummaryContextBuilder.buildTodoDigest(
        items: [daily, single, weekly],
        completions: [
          const TodoCompletion(
            itemId: 1,
            periodKey: '2026-12-20',
            logicalDate: '2026-12-20',
            completedAt: 0,
          ),
          const TodoCompletion(
            itemId: 1,
            periodKey: '2026-12-21',
            logicalDate: '2026-12-21',
            completedAt: 0,
          ),
          const TodoCompletion(
            itemId: 2,
            periodKey: '2026-12-21',
            logicalDate: '2026-12-21',
            completedAt: 0,
          ),
          const TodoCompletion(
            itemId: 3,
            periodKey: 'W:2026-12-21',
            logicalDate: '2026-12-21',
            completedAt: 0,
          ),
        ],
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
      );

      expect(digest, contains('应做 5 次，已完成 4 次（完成率 80%）'));
      expect(digest, contains('未全部完成：每天喝水（2/3）'));
      expect(digest, isNot(contains('写周报')));
    });

    test('reports all done and no todos separately', () {
      final allDone = SummaryContextBuilder.buildTodoDigest(
        items: [single],
        completions: [
          const TodoCompletion(
            itemId: 2,
            periodKey: '2026-12-21',
            logicalDate: '2026-12-21',
            completedAt: 0,
          ),
        ],
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
      );
      expect(allDone, contains('应做 1 次，已完成 1 次（完成率 100%）'));
      expect(allDone, contains('全部完成'));

      final empty = SummaryContextBuilder.buildTodoDigest(
        items: const [],
        completions: const [],
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
      );
      expect(empty, contains(SummaryContextBuilder.noTodoData));
    });
  });

  group('SummaryContextBuilder.buildGoalDigest', () {
    test('lists active goals and goals achieved within the range', () {
      final digest = SummaryContextBuilder.buildGoalDigest(
        goals: [
          const TodoGoal(
            id: 1,
            title: '学会 Flutter',
            targetDateKey: '2026-12-31',
            createdAt: 0,
            updatedAt: 0,
          ),
          TodoGoal(
            id: 2,
            title: '读完三本书',
            status: TodoGoalStatus.achieved,
            createdAt: 0,
            updatedAt: DateTime(2026, 12, 21, 12).millisecondsSinceEpoch,
          ),
          const TodoGoal(
            id: 3,
            title: '早起',
            status: TodoGoalStatus.archived,
            createdAt: 0,
            updatedAt: 0,
          ),
        ],
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
      );

      expect(digest, contains('进行中 1 个，已达成 1 个'));
      expect(digest, contains('学会 Flutter（目标日 2026-12-31）'));
      expect(digest, contains('本期达成：读完三本书'));
      expect(digest, isNot(contains('早起')));
    });

    test('returns a placeholder when there are no goals', () {
      final digest = SummaryContextBuilder.buildGoalDigest(
        goals: const [],
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
      );
      expect(digest, contains(SummaryContextBuilder.noGoalData));
    });
  });
}
