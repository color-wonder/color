int isoWeekNumber(DateTime date) {
  // Method from https://stackoverflow.com/questions/49393231/how-to-get-day-of-year-week-of-year-from-a-datetime-dart-object
  int weekOfYear(DateTime date) {
    DateTime monday = date.subtract(Duration(days: date.weekday - 1));
    DateTime firstThursday = monday.add(const Duration(days: 3));
    int week =
        ((firstThursday.difference(DateTime(firstThursday.year, 1, 1)).inDays) /
                    7)
                .floor() +
            1;
    return week;
  }

  return weekOfYear(date);
}

DateTime? parseLocalDateTime(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value.toLocal();
  if (value is int) {
    final milliseconds = value > 100000000000 ? value : value * 1000;
    return DateTime.fromMillisecondsSinceEpoch(
      milliseconds,
      isUtc: true,
    ).toLocal();
  }
  if (value is num) {
    final milliseconds = value > 100000000000 ? value.toInt() : value * 1000;
    return DateTime.fromMillisecondsSinceEpoch(
      milliseconds.toInt(),
      isUtc: true,
    ).toLocal();
  }
  if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return DateTime.tryParse(trimmed)?.toLocal();
  }
  return null;
}

/// 全项目唯一的「日键」实现：把 [date] 归一化成 `yyyy-MM-dd`（本地日历日）。
/// 用于按天聚合、按天查表等场景，别在模型 / 服务各自再写一份。
String dateKey(DateTime date) {
  final normalized = DateTime(date.year, date.month, date.day);
  final year = normalized.year.toString().padLeft(4, '0');
  final month = normalized.month.toString().padLeft(2, '0');
  final day = normalized.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Parses a `yyyy-MM-dd` day key back to a local midnight calendar date.
DateTime parseDateKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) {
    throw FormatException('Invalid date key: $key');
  }
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}
