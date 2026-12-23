import 'package:flutter_test/flutter_test.dart';
import 'package:color/domain/models/mood_models.dart';
import 'package:color/utils/mood_stats.dart';

MoodRecord _record(String dayKey, String name, {String emoji = '😊'}) {
  return MoodRecord(
    id: '$dayKey-$name',
    dayKey: dayKey,
    timestampMs: DateTime.parse(dayKey).millisecondsSinceEpoch,
    moodId: name,
    name: name,
    emoji: emoji,
    category: MoodCategory.happy,
  );
}

void main() {
  test('month buckets cover the last 30 natural days ending at now', () {
    final now = DateTime(2026, 12, 20, 9, 30);
    final buckets = buildMoodTrendBuckets(
      [
        _record('2026-12-20', '开心'),
        _record('2026-12-20', '平静'),
        _record('2026-11-21', '开心'),
        _record('2026-11-20', '开心'),
      ],
      range: MoodTrendRange.month,
      now: now,
    );

    expect(buckets, hasLength(30));
    expect(buckets.first.label, '11/21');
    expect(buckets.first.count, 1);
    expect(buckets.first.isCurrent, isFalse);
    expect(buckets[1].label, '11/22');
    expect(buckets[1].count, 0);
    expect(buckets.last.label, '12/20');
    expect(buckets.last.count, 2);
    expect(buckets.last.isCurrent, isTrue);
  });

  test('year buckets aggregate the last 12 calendar months', () {
    final now = DateTime(2026, 12, 20);
    final buckets = buildMoodTrendBuckets(
      [
        _record('2026-12-01', '开心'),
        _record('2026-12-20', '开心'),
        _record('2026-01-05', '平静'),
        _record('2025-12-31', '开心'),
        _record('2025-11-30', '开心'),
      ],
      range: MoodTrendRange.year,
      now: now,
    );

    expect(buckets, hasLength(12));
    expect(buckets.first.label, '2026/1');
    expect(buckets.first.count, 1);
    expect(buckets.last.label, '2026/12');
    expect(buckets.last.count, 2);
    expect(buckets.last.isCurrent, isTrue);
    // A record before the 12-month window is not counted anywhere.
    expect(buckets.fold<int>(0, (sum, bucket) => sum + bucket.count), 3);
  });

  test('mood distribution sorts by count then name', () {
    final distribution = moodDistribution([
      _record('2026-12-01', '平静'),
      _record('2026-12-02', '开心'),
      _record('2026-12-03', '开心'),
      _record('2026-12-04', '疲惫'),
      _record('2026-12-05', '平静'),
    ]);

    expect(
      distribution.map((entry) => '${entry.key}:${entry.value}').toList(),
      ['平静:2', '开心:2', '疲惫:1'],
    );
    expect(distribution.first.value, 2);
    expect(distribution.last.key, '疲惫');
    expect(distribution.last.value, 1);
  });

  test('mood distribution is empty for no records', () {
    expect(moodDistribution(const []), isEmpty);
  });
}
