import 'package:color/domain/models/todo_models.dart';
import 'package:color/utils/logical_day.dart';

/// Resolves a goal's progress as a 0..1 fraction.
///
/// Manual progress set by the user always wins; otherwise it falls back to
/// elapsed time between creation and the end of the target day (null when the
/// goal has no target date).
double? goalProgressFraction(TodoGoal goal, DateTime now) {
  final manual = goal.manualProgress;
  if (manual != null) return (manual.clamp(0, 100)) / 100.0;
  final targetKey = goal.targetDateKey;
  if (targetKey == null || targetKey.isEmpty) return null;
  DateTime target;
  try {
    target = LogicalDay.parseKey(targetKey);
  } catch (_) {
    return null;
  }
  final start = DateTime.fromMillisecondsSinceEpoch(goal.createdAt);
  final end = LogicalDay.physicalEnd(target);
  final total = end.millisecondsSinceEpoch - start.millisecondsSinceEpoch;
  if (total <= 0) return 1;
  final elapsed = now.millisecondsSinceEpoch - start.millisecondsSinceEpoch;
  return (elapsed / total).clamp(0.0, 1.0);
}
