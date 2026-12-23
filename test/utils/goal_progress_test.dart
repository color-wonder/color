import 'package:flutter_test/flutter_test.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/utils/goal_progress.dart';
import 'package:color/utils/logical_day.dart';

TodoGoal _goal({
  String? targetDateKey,
  int? manualProgress,
  DateTime? createdAt,
}) {
  final created = createdAt ?? DateTime(2026, 12, 1);
  return TodoGoal(
    id: 1,
    title: 'Goal',
    targetDateKey: targetDateKey,
    manualProgress: manualProgress,
    createdAt: created.millisecondsSinceEpoch,
    updatedAt: created.millisecondsSinceEpoch,
  );
}

void main() {
  setUp(LogicalDay.resetToDefault);
  tearDown(LogicalDay.resetToDefault);

  test('manual progress always wins over elapsed time', () {
    final goal = _goal(
      targetDateKey: '2026-12-31',
      manualProgress: 35,
      createdAt: DateTime(2026, 12, 1),
    );
    expect(goalProgressFraction(goal, DateTime(2026, 12, 20)), 0.35);
  });

  test('falls back to elapsed time between creation and target day end', () {
    final created = DateTime(2026, 12, 1);
    final end = LogicalDay.physicalEnd(DateTime(2026, 12, 11));
    final total = end.millisecondsSinceEpoch - created.millisecondsSinceEpoch;
    final goal = _goal(targetDateKey: '2026-12-11', createdAt: created);
    final now = DateTime.fromMillisecondsSinceEpoch(
      created.millisecondsSinceEpoch + total ~/ 2,
    );
    expect(goalProgressFraction(goal, now), closeTo(0.5, 0.001));
  });

  test('elapsed progress is clamped between 0 and 1', () {
    final goal = _goal(
      targetDateKey: '2026-12-10',
      createdAt: DateTime(2026, 12, 1),
    );
    expect(goalProgressFraction(goal, DateTime(2026, 11, 1)), 0);
    expect(goalProgressFraction(goal, DateTime(2027, 2, 1)), 1);
  });

  test('returns null when there is no target date or manual progress', () {
    final goal = _goal(createdAt: DateTime(2026, 12, 1));
    expect(goalProgressFraction(goal, DateTime(2026, 12, 20)), isNull);
  });

  test('goal milestone json round-trips and drops malformed rows', () {
    const milestones = [
      GoalMilestone(id: 'm1', title: 'First step'),
      GoalMilestone(id: 'm2', title: 'Second step', done: true),
    ];
    final encoded = GoalMilestone.encodeList(milestones);
    final decoded = GoalMilestone.decodeList(encoded);
    expect(decoded.map((m) => m.id).toList(), ['m1', 'm2']);
    expect(decoded.last.done, isTrue);

    expect(GoalMilestone.decodeList(null), isEmpty);
    expect(GoalMilestone.decodeList('not json'), isEmpty);
    expect(
      GoalMilestone.decodeList('[{"id":"m3","title":""}]'),
      isEmpty,
    );
  });
}
