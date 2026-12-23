import 'package:color/domain/models/tag_model.dart';

/// Tag name that marks an hourly check-in ("每时统计") card.
const String hourlyStatsTagName = '每时统计';

/// Display token of the hourly check-in tag, used for the standalone trailing
/// tag line in quick-note drafts and cards.
const String hourlyStatsTagToken = '#$hourlyStatsTagName';

/// A quick-note draft prefilled for an hourly check-in: the current time sits
/// at the very front and the tag stays at the bottom.
class HourlyStatsQuickNoteDraft {
  const HourlyStatsQuickNoteDraft({
    required this.text,
    required this.caretOffset,
  });

  final String text;

  /// Caret offset right after the leading time + trailing space, so typing
  /// continues on the time line while the tag stays at the bottom.
  final int caretOffset;
}

/// Local 24-hour `HH:mm` stamp (e.g. `09:05`) for hourly check-in prompts.
String formatHourlyStatsTime(DateTime now) {
  final local = now.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

/// Flush-left prefix placed before text typed into an hourly check-in entry.
String hourlyStatsTimePrefix(DateTime now) => '${formatHourlyStatsTime(now)} ';

/// Draft for the quick note opened from an hourly check-in reminder when no
/// check-in card exists for today: `HH:mm ` on the first line, the tag as the
/// last line, and the caret at the end of the time prefix.
HourlyStatsQuickNoteDraft buildHourlyStatsQuickNoteDraft(DateTime now) {
  final timeLine = hourlyStatsTimePrefix(now);
  return HourlyStatsQuickNoteDraft(
    text: '$timeLine\n$hourlyStatsTagToken',
    caretOffset: timeLine.length,
  );
}

/// Whether [content] has a line that consists only of the hourly check-in tag
/// (e.g. the trailing `#每时统计` footer of a quick-note draft).
bool isStandaloneHourlyStatsTagLine(String line) {
  final trimmed = line.trim();
  if (trimmed.isEmpty) return false;
  final tags = extractHashtagsFromText(trimmed);
  if (!tags.contains(hourlyStatsTagName)) return false;
  final rest =
      trimmed.replaceAll(RegExp(r'[#＃]' + hourlyStatsTagName), '').trim();
  return rest.isEmpty;
}

/// Whether a card is an hourly check-in card: either the structured tag list
/// carries [hourlyStatsTagName], or the body still contains the inline
/// `#每时统计` hashtag.
bool isHourlyStatsCard({
  required Iterable<String> tags,
  required String content,
}) {
  if (normalizeTagList(tags).contains(hourlyStatsTagName)) return true;
  return extractHashtagsFromText(content).contains(hourlyStatsTagName);
}
