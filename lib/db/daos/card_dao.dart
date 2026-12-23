import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables.dart';
import 'package:color/utils/durations.dart';

part 'card_dao.g.dart';

@DriftAccessor(tables: [CardCache, GoalCards])
class CardDao extends DatabaseAccessor<AppDatabase> with _$CardDaoMixin {
  CardDao(super.db);

  /// Check if the cache is empty
  Future<bool> isCacheEmpty() async {
    // Use limit(1) to check existence without scanning the full table
    final query = selectOnly(cardCache)
      ..addColumns([cardCache.factId])
      ..limit(1);
    final result = await query.get();
    return result.isEmpty;
  }

  /// Clear the entire cache
  Future<void> clearCache() async {
    await delete(cardCache).go();
  }

  /// Insert or update a card in the cache
  Future<void> upsertCard(CardCacheCompanion card) async {
    await into(cardCache).insertOnConflictUpdate(card);
  }

  /// Delete a card from cache by factId
  Future<void> deleteCard(String factId) async {
    await (delete(cardCache)..where((tbl) => tbl.factId.equals(factId))).go();
  }

  /// Query cards with filters and pagination
  Future<List<CardCacheData>> getCards({
    int page = 1,
    int limit = 20,
    List<String>? tags,
    DateTime? dateFrom,
    DateTime? dateTo,
    int? fromTimestampSec,
    int? toTimestampSec,
  }) async {
    final query = select(cardCache);

    // Goal follow-up cards live in the workspace but belong to their goal
    // detail page, so they never appear in the timeline list.
    final goalCardIds = selectOnly(goalCards)..addColumns([goalCards.cardId]);
    query.where((tbl) => tbl.factId.isNotInQuery(goalCardIds));

    // Explicit epoch-second window (logical-day queries bypass midnight
    // calendar-day truncation below).
    if (fromTimestampSec != null) {
      query.where(
        (tbl) => tbl.timestamp.isBiggerOrEqualValue(fromTimestampSec),
      );
    }
    if (toTimestampSec != null) {
      query.where((tbl) => tbl.timestamp.isSmallerOrEqualValue(toTimestampSec));
    }

    // Date Filters
    if (dateFrom != null) {
      final fromTs = DateTime(dateFrom.year, dateFrom.month, dateFrom.day)
              .millisecondsSinceEpoch ~/
          1000;
      query.where((tbl) => tbl.timestamp.isBiggerOrEqualValue(fromTs));
    }
    if (dateTo != null) {
      // End of dateTo's civil day. A 24-hour add drops the last hour when
      // clocks fall back.
      final toDate = DateTime(dateTo.year, dateTo.month, dateTo.day + 1)
          .subtract(AppDurations.sec1);
      final toTs = toDate.millisecondsSinceEpoch ~/ 1000;
      query.where((tbl) => tbl.timestamp.isSmallerOrEqualValue(toTs));
    }

    // Tag Filters (JSON list string 'contains' logic via LIKE)
    if (tags != null && tags.isNotEmpty) {
      final tagConditions = tags.map((t) => cardCache.tags.like('%"$t"%'));
      var combinedCondition = tagConditions.first;
      for (var i = 1; i < tagConditions.length; i++) {
        combinedCondition = combinedCondition | tagConditions.elementAt(i);
      }
      query.where((tbl) => combinedCondition);
    }

    // Sorting: Timestamp DESC, then FactId DESC
    query.orderBy([
      (t) => OrderingTerm(expression: t.timestamp, mode: OrderingMode.desc),
      (t) => OrderingTerm(expression: t.factId, mode: OrderingMode.desc)
    ]);

    // Pagination
    final offset = (page - 1) * limit;
    query.limit(limit, offset: offset);

    return await query.get();
  }
}
