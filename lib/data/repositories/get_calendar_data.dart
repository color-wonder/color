import 'package:path/path.dart' as path;
import 'package:color/domain/models/calendar_model.dart';
import 'package:color/domain/models/civil_date.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/db/app_database.dart';

final _logger = getLogger('GetCalendarDataEndpoint');

/// Get calendar data
/// Maps to backend GET /cards/calendar
Future<List<CalendarDay>> getCalendarData(
  int fromTimestamp,
  int toTimestamp, {
  Duration? utcOffset,
}) async {
  _logger.info(
    'getCalendarData called: fromTimestamp=$fromTimestamp, toTimestamp=$toTimestamp',
  );

  try {
    final userId = await UserStorage.getUserId();
    if (userId == null) {
      _logger.warning('No user ID found, returning empty calendar data');
      return [];
    }

    final fileSystemService = FileSystemService.instance;
    var goalCardIds = const <String>{};
    try {
      if (AppDatabase.isInitialized) {
        goalCardIds =
            (await TodoRepository.instance.listAllGoalCardIds()).toSet();
      }
    } catch (_) {
      // Goal follow-up cards stay out of the card calendar when available.
    }

    // Convert timestamps to the device's local calendar days. Card files and
    // the calendar UI both use local dates; UTC year/month/day drops cards
    // that fall on the previous UTC day (for example 02:00 in UTC+4).
    final startWall = _calendarWallClock(fromTimestamp, utcOffset: utcOffset);
    final endWall = _calendarWallClock(toTimestamp, utcOffset: utcOffset);
    final startDate = DateTime(startWall.year, startWall.month, startWall.day);
    final endDate = DateTime(endWall.year, endWall.month, endWall.day);

    // Card files are stored under their natural creation date, but the
    // calendar groups them by logical day (default start 01:00). A card
    // written between midnight and the boundary belongs to the previous
    // logical day, so scan one extra day ahead to cover the last logical day.
    final scanEndDate = LogicalDay.addDays(endDate, 1);
    final cardFiles = await fileSystemService.getCardFilesInDateRange(
      userId,
      startDate,
      scanEndDate,
    );

    // Group data by date
    final dailyData = <int, List<CalendarCard>>{};

    // Init container per day (ensure empty list even when no cards)
    for (final currentDate in civilDaysInclusive(startDate, endDate)) {
      final ts = _calendarDayStartUnix(
        currentDate.year,
        currentDate.month,
        currentDate.day,
        utcOffset: utcOffset,
      );
      dailyData[ts] = [];
    }

    // Process card files
    for (final cardFile in cardFiles) {
      try {
        // Parse fact_id from path
        // Path format: Cards/YYYY/MM/DD_ts_X.yaml
        final parts = path.split(cardFile);
        if (parts.length < 3) {
          continue;
        }
        final year = parts[parts.length - 3];
        final month = parts[parts.length - 2];
        final dayTsFile = parts[parts.length - 1];
        final dayTs = dayTsFile.replaceAll('.yaml', '');
        final dayTsParts = dayTs.split('_');
        if (dayTsParts.length < 2) {
          continue;
        }
        final day = dayTsParts[0];
        final tsPart = dayTsParts.sublist(1).join('_');
        final factId = '$year/$month/$day.md#$tsPart';

        if (goalCardIds.contains(factId)) {
          continue;
        }

        // Read card data
        final cardData = await fileSystemService.readCardFile(userId, factId);
        if (cardData == null) {
          continue;
        }

        if (cardData.deleted == true) {
          continue;
        }

        var ts = cardData.userFixedTimestamp ?? cardData.timestamp;

        // Assign to the logical day so the card calendar matches the
        // timeline / todo / summary day boundary.
        final cardWall = _calendarWallClock(ts, utcOffset: utcOffset);
        final logicalDate = LogicalDay.dateOf(cardWall);
        final dayStartTs = _calendarDayStartUnix(
          logicalDate.year,
          logicalDate.month,
          logicalDate.day,
          utcOffset: utcOffset,
        );

        if (dailyData.containsKey(dayStartTs)) {
          final location =
              cardData.userFixedAddress ??
              cardData.userFixedLocation?.name ??
              cardData.address ??
              '';

          final calCard = CalendarCard(
            id: factId,
            timestamp: ts,
            title: cardData.title ?? 'Untitled',
            tags: List<String>.from(cardData.tags),
            location: location,
          );
          dailyData[dayStartTs]!.add(calCard);
        }
      } catch (e) {
        _logger.warning('Error processing card file $cardFile: $e');
        continue;
      }
    }

    // Build result list
    final result = <CalendarDay>[];

    // Sort by time
    final sortedDays = dailyData.keys.toList()..sort();

    for (final dayTs in sortedDays) {
      final cards = dailyData[dayTs]!;
      // Sort day's cards by time
      cards.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      result.add(
        CalendarDay(timestamp: dayTs, cards: cards, total: cards.length),
      );
    }

    return result;
  } catch (e) {
    _logger.severe('Failed to get calendar data: $e');
    return [];
  }
}

/// Wall-clock time for a unix timestamp. [utcOffset] is for tests; production
/// uses the device zone, including the offset that applied at that instant.
DateTime _calendarWallClock(int unixSeconds, {Duration? utcOffset}) {
  final utc = DateTime.fromMillisecondsSinceEpoch(
    unixSeconds * 1000,
    isUtc: true,
  );
  if (utcOffset == null) return utc.toLocal();
  return utc.add(utcOffset);
}

/// Unix seconds for local midnight of a civil date.
int _calendarDayStartUnix(int year, int month, int day, {Duration? utcOffset}) {
  if (utcOffset == null) {
    return DateTime(year, month, day).millisecondsSinceEpoch ~/ 1000;
  }
  return DateTime.utc(
        year,
        month,
        day,
      ).subtract(utcOffset).millisecondsSinceEpoch ~/
      1000;
}
