import 'package:intl/intl.dart';
import 'package:color/utils/user_storage.dart';

/// 聊天时间分隔文案（微信风格，按当前语言本地化）：
/// - 今天：`HH:mm`
/// - 昨天：`昨天 HH:mm` / `Yesterday HH:mm`
/// - 7 天内：`周三 HH:mm` / `Wed HH:mm`
/// - 今年：`3月15日 HH:mm` / `Mar 15 HH:mm`
/// - 更早：`2024年3月15日 HH:mm` / `Mar 15, 2024 HH:mm`
///
/// 角色私聊与助手对话共用这一份实现，不要在页面里再写私有副本。
String formatChatTimeDivider(DateTime date, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final locale = UserStorage.l10n.localeName;
  final time = DateFormat('HH:mm', locale).format(date);

  if (isSameCalendarDay(date, current)) {
    return time;
  }

  if (isSameCalendarDay(date, current.subtract(const Duration(days: 1)))) {
    return '${UserStorage.l10n.yesterday} $time';
  }

  final daysAgo = DateTime(current.year, current.month, current.day)
      .difference(DateTime(date.year, date.month, date.day))
      .inDays;

  if (daysAgo < 7) {
    final weekday = DateFormat.E(locale).format(date);
    return '$weekday $time';
  }

  if (date.year == current.year) {
    return '${DateFormat.MMMd(locale).format(date)} $time';
  }

  return '${DateFormat.yMMMd(locale).format(date)} $time';
}

/// 两个时间是否落在同一个本地日历日。
bool isSameCalendarDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
