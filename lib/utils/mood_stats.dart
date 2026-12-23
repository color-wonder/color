import 'package:color/domain/models/mood_models.dart';
import 'package:color/utils/date_util.dart';

/// Time span used by the mood trend chart.
enum MoodTrendRange { month, year }

/// One bar of the mood trend chart: a natural day (month range) or a calendar
/// month (year range) with the number of mood entries recorded in it.
class MoodTrendBucket {
  const MoodTrendBucket({
    required this.label,
    required this.count,
    this.isCurrent = false,
  });

  final String label;
  final int count;
  final bool isCurrent;
}

/// Counts mood entries into chart buckets ending at [now].
///
/// Mood diary entries always use natural calendar days (00:00 boundary), so
/// keys come straight from [MoodRecord.dayKey]. Month range covers the last
/// 30 days (oldest first); year range covers the last 12 calendar months.
List<MoodTrendBucket> buildMoodTrendBuckets(
  List<MoodRecord> records, {
  required MoodTrendRange range,
  required DateTime now,
}) {
  final counts = <String, int>{};
  for (final record in records) {
    counts[record.dayKey] = (counts[record.dayKey] ?? 0) + 1;
  }
  final buckets = <MoodTrendBucket>[];
  if (range == MoodTrendRange.month) {
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(today.year, today.month, today.day - 29);
    for (var i = 0; i < 30; i++) {
      final day = DateTime(start.year, start.month, start.day + i);
      final key = dateKey(day);
      buckets.add(
        MoodTrendBucket(
          label: '${day.month}/${day.day}',
          count: counts[key] ?? 0,
          isCurrent: i == 29,
        ),
      );
    }
    return buckets;
  }
  final base = DateTime(now.year, now.month);
  for (var i = 11; i >= 0; i--) {
    final month = DateTime(base.year, base.month - i);
    final prefix =
        '${month.year}-${month.month.toString().padLeft(2, '0')}';
    var count = 0;
    counts.forEach((dayKey, value) {
      if (dayKey.startsWith(prefix)) count += value;
    });
    buckets.add(
      MoodTrendBucket(
        label: '${month.year}/${month.month}',
        count: count,
        isCurrent: i == 0,
      ),
    );
  }
  return buckets;
}

/// Mood name -> entry count, sorted by count (desc) then name.
List<MapEntry<String, int>> moodDistribution(
  List<MoodRecord> records,
) {
  final counts = <String, int>{};
  for (final record in records) {
    counts[record.name] = (counts[record.name] ?? 0) + 1;
  }
  final entries = counts.entries.toList()
    ..sort((a, b) {
      final byCount = b.value.compareTo(a.value);
      return byCount != 0 ? byCount : a.key.compareTo(b.key);
    });
  return entries;
}
