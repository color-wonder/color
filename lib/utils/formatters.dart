import 'package:intl/intl.dart';

/// 全项目唯一的格式化工具集合：字节数 / 时长 / 日期时间。
///
/// 不要在页面或服务里再写一套 `_formatBytes` / `_formatDateTime` 等私有副本。

String _two(int n) => n.toString().padLeft(2, '0');

/// Formats [bytes] as a human-readable size.
///
/// Default output uses a space and stops at GB: `1.5 KB`, `1.0 MB`, `2.0 GB`.
/// With [compact] it emits `1.5MB` / `512B` and caps at MB (for agent prompts
/// and diagnostics).
String formatBytes(int bytes, {bool compact = false}) {
  final int value = bytes < 0 ? 0 : bytes;
  if (compact) {
    if (value >= 1024 * 1024) {
      return '${(value / (1024 * 1024)).toStringAsFixed(1)}MB';
    }
    if (value >= 1024) {
      return '${(value / 1024).toStringAsFixed(1)}KB';
    }
    return '${value}B';
  }
  if (value < 1024) return '$value B';
  if (value < 1024 * 1024) return '${(value / 1024).toStringAsFixed(1)} KB';
  if (value < 1024 * 1024 * 1024) {
    return '${(value / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(value / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
}

/// Formats a playback / elapsed duration as `mm:ss`, or `HH:mm:ss` once it
/// reaches one hour. Negative durations are clamped to zero.
String formatDuration(Duration duration) {
  final Duration total = duration.isNegative ? Duration.zero : duration;
  final int hours = total.inHours;
  final String minutes = _two(total.inMinutes.remainder(60));
  final String seconds = _two(total.inSeconds.remainder(60));
  return hours > 0 ? '${_two(hours)}:$minutes:$seconds' : '$minutes:$seconds';
}

/// ISO-8601 local timestamp, used for debug exports / state snapshots.
String formatDateTimeIso(DateTime value) => value.toLocal().toIso8601String();

/// `yyyy-MM-dd HH:mm` in local time, used for compact rule / range labels.
String formatDateTimeMinute(DateTime value) {
  final DateTime dt = value.toLocal();
  return '${dt.year}-${_two(dt.month)}-${_two(dt.day)} '
      '${_two(dt.hour)}:${_two(dt.minute)}';
}

/// Locale-aware date + time (e.g. `12/18/2026, 13:05`), used in backup lists.
String formatLocalizedDateTime(DateTime value, String localeName) {
  return DateFormat.yMd(localeName).add_Hm().format(value.toLocal());
}
