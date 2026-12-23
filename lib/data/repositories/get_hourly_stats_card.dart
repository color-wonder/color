import 'package:color/data/services/card_cache_rebuild.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/db/app_database.dart';
import 'package:color/utils/hourly_stats_entry.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/user_storage.dart';

final _logger = getLogger('GetHourlyStatsCard');

/// Returns the id of the newest card created during the logical day [day]
/// that carries the [hourlyStatsTagName] tag, or `null` when none exists.
///
/// [day] is a logical calendar date (`DateTime(y, m, d)`). The physical query
/// window follows the user's day-start setting (`LogicalDay`), so with the
/// default 01:00 boundary a card at 00:30 belongs to the previous logical day.
/// The card cache stores `created_at ?? timestamp` as its sort time, so the
/// cached query matches the day the card shows up on the timeline. Reads are
/// ordered newest first (timestamp descending, then card id descending), the
/// same order the timeline uses.
Future<String?> getLatestHourlyStatsCardIdForDay(DateTime day) async {
  final userId = await UserStorage.getUserId();
  if (userId == null || userId.isEmpty) return null;
  try {
    final fs = FileSystemService.instance;
    final db = AppDatabase.instance;
    final needsRebuild = cardCacheNeedsRebuild(
      cacheEmpty: await db.cardDao.isCacheEmpty(),
      rebuildInterrupted: await fs.isCardCacheRebuildInterrupted(userId),
    );
    if (needsRebuild || fs.isCardCacheRebuilding) {
      await fs.rebuildCardCache(userId);
    }
    final logicalDate = DateTime(day.year, day.month, day.day);
    final fromSec =
        LogicalDay.physicalStart(logicalDate).millisecondsSinceEpoch ~/ 1000;
    final toSec =
        LogicalDay.physicalEnd(logicalDate).millisecondsSinceEpoch ~/ 1000;
    final rows = await db.cardDao.getCards(
      page: 1,
      limit: 1,
      tags: const [hourlyStatsTagName],
      fromTimestampSec: fromSec,
      toTimestampSec: toSec,
    );
    if (rows.isEmpty) return null;
    return rows.first.factId;
  } catch (e) {
    _logger.warning('Could not resolve hourly stats card for $day: $e');
    return null;
  }
}
