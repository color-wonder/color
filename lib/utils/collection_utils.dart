// 全项目唯一的集合小工具（避免在模型 / 服务各写一份私有副本）。

/// 保持首次出现顺序去重。
List<T> dedupeList<T>(Iterable<T> values) {
  final seen = <T>{};
  final result = <T>[];
  for (final value in values) {
    if (seen.add(value)) result.add(value);
  }
  return result;
}
