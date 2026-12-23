import 'package:flutter_test/flutter_test.dart';
import 'package:color/utils/hourly_stats_entry.dart';

void main() {
  group('formatHourlyStatsTime', () {
    test('zero-pads local 24-hour HH:mm', () {
      expect(formatHourlyStatsTime(DateTime(2026, 12, 19, 9, 5)), '09:05');
      expect(formatHourlyStatsTime(DateTime(2026, 12, 19, 23, 58)), '23:58');
      expect(formatHourlyStatsTime(DateTime(2026, 12, 19, 0, 0)), '00:00');
    });
  });

  group('buildHourlyStatsQuickNoteDraft', () {
    test('puts the time first, the tag at the bottom and caret after time', () {
      final draft =
          buildHourlyStatsQuickNoteDraft(DateTime(2026, 12, 19, 9, 5));
      expect(draft.text, '09:05 \n#每时统计');
      expect(draft.caretOffset, '09:05 '.length);
      expect(draft.text.substring(0, draft.caretOffset), '09:05 ');
      expect(draft.text.substring(draft.caretOffset), '\n#每时统计');
    });
  });

  group('isStandaloneHourlyStatsTagLine', () {
    test('matches a line that only carries the tag', () {
      expect(isStandaloneHourlyStatsTagLine('#每时统计'), isTrue);
      expect(isStandaloneHourlyStatsTagLine('  #每时统计  '), isTrue);
      expect(isStandaloneHourlyStatsTagLine('＃每时统计'), isTrue);
    });

    test('rejects lines with other text or tags', () {
      expect(isStandaloneHourlyStatsTagLine(''), isFalse);
      expect(isStandaloneHourlyStatsTagLine('#每时统计 10:02 开会'), isFalse);
      expect(isStandaloneHourlyStatsTagLine('#每时统计额外'), isFalse);
      expect(isStandaloneHourlyStatsTagLine('#工作'), isFalse);
      expect(isStandaloneHourlyStatsTagLine('10:02 开会'), isFalse);
    });
  });

  group('isHourlyStatsCard', () {
    test('detects the structured tag with or without a leading hash', () {
      expect(
        isHourlyStatsCard(tags: const ['每时统计'], content: 'body'),
        isTrue,
      );
      expect(
        isHourlyStatsCard(tags: const ['#每时统计'], content: 'body'),
        isTrue,
      );
    });

    test('detects the inline hashtag when the tag list lacks it', () {
      expect(
        isHourlyStatsCard(tags: const [], content: '09:00 写周报\n#每时统计'),
        isTrue,
      );
      expect(
        isHourlyStatsCard(tags: const [], content: '#每时统计 09:00 写周报'),
        isTrue,
      );
    });

    test('ignores cards without the tag or hashtag', () {
      expect(
        isHourlyStatsCard(tags: const ['工作'], content: '09:00 写周报'),
        isFalse,
      );
      expect(isHourlyStatsCard(tags: const [], content: ''), isFalse);
      expect(
        isHourlyStatsCard(tags: const [], content: 'https://x.test/#每时统计'),
        isFalse,
      );
    });
  });
}
