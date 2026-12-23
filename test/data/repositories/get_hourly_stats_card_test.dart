import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:color/data/repositories/get_hourly_stats_card.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/db/app_database.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/utils/logical_day.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const user = 'hourly-user';
  late Directory tempDir;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    tempDir = await Directory.systemTemp.createTemp('color_hourly_card_');
    await FileSystemService.init(tempDir.path);
    SharedPreferences.setMockInitialValues({
      'user_id': user,
      'language': 'en',
    });
    await UserStorage.initL10n();
    LogicalDay.resetToDefault();
  });

  tearDown(() async {
    LogicalDay.resetToDefault();
    try {
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    } catch (_) {}
  });

  Future<AppDatabase> openDb() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    AppDatabase.setTestInstance(db);
    addTearDown(db.close);
    return db;
  }

  Future<void> insertCard(
    AppDatabase db,
    String factId,
    DateTime createdAt,
    List<String> tags,
  ) {
    return db.cardDao.upsertCard(
      CardCacheCompanion.insert(
        factId: factId,
        cardPath: 'Cards/${factId.replaceAll('/', '_')}.yaml',
        timestamp: createdAt.millisecondsSinceEpoch ~/ 1000,
        tags: jsonEncode(tags),
      ),
    );
  }

  test('returns the newest tagged card created on the requested local day',
      () async {
    final db = await openDb();
    final day = DateTime(2026, 12, 19, 12);
    await insertCard(
      db,
      '2026/12/18.md#ts_9',
      DateTime(2026, 12, 18, 23, 59, 59),
      const ['每时统计'],
    );
    await insertCard(
      db,
      '2026/12/19.md#ts_1',
      DateTime(2026, 12, 19, 0, 0),
      const ['每时统计'],
    );
    await insertCard(
      db,
      '2026/12/19.md#ts_3',
      DateTime(2026, 12, 19, 10, 30),
      const ['每时统计'],
    );
    await insertCard(
      db,
      '2026/12/19.md#ts_4',
      DateTime(2026, 12, 19, 11, 0),
      const ['工作'],
    );

    expect(await getLatestHourlyStatsCardIdForDay(day), '2026/12/19.md#ts_3');
  });

  test('includes the last second of the day and breaks ties by card id',
      () async {
    final db = await openDb();
    final day = DateTime(2026, 12, 19, 8);
    final sameTime = DateTime(2026, 12, 19, 9, 12);
    await insertCard(
      db,
      '2026/12/19.md#ts_2',
      sameTime,
      const ['每时统计'],
    );
    await insertCard(
      db,
      '2026/12/19.md#ts_10',
      sameTime,
      const ['每时统计'],
    );
    await insertCard(
      db,
      '2026/12/19.md#ts_11',
      DateTime(2026, 12, 19, 23, 59, 59),
      const ['每时统计'],
    );

    expect(await getLatestHourlyStatsCardIdForDay(day), '2026/12/19.md#ts_11');

    final tieDay = DateTime(2026, 12, 20, 8);
    await insertCard(
      db,
      '2026/12/20.md#ts_2',
      DateTime(2026, 12, 20, 9, 12),
      const ['每时统计'],
    );
    await insertCard(
      db,
      '2026/12/20.md#ts_10',
      DateTime(2026, 12, 20, 9, 12),
      const ['每时统计'],
    );
    expect(
        await getLatestHourlyStatsCardIdForDay(tieDay), '2026/12/20.md#ts_2');
  });

  test('uses the logical day boundary instead of midnight', () async {
    final db = await openDb();
    await insertCard(
      db,
      '2026/12/18.md#ts_late',
      DateTime(2026, 12, 19, 0, 30),
      const ['每时统计'],
    );
    await insertCard(
      db,
      '2026/12/19.md#ts_early',
      DateTime(2026, 12, 19, 1, 0),
      const ['每时统计'],
    );

    // 00:30 still belongs to Dec 18 when the day starts at 01:00.
    expect(
      await getLatestHourlyStatsCardIdForDay(DateTime(2026, 12, 18)),
      '2026/12/18.md#ts_late',
    );
    expect(
      await getLatestHourlyStatsCardIdForDay(DateTime(2026, 12, 19)),
      '2026/12/19.md#ts_early',
    );

    // With midnight boundaries 00:30 moves to Dec 19, so Dec 18 is empty.
    LogicalDay.configure(0);
    expect(
      await getLatestHourlyStatsCardIdForDay(DateTime(2026, 12, 18)),
      isNull,
    );
    expect(
      await getLatestHourlyStatsCardIdForDay(DateTime(2026, 12, 19)),
      '2026/12/19.md#ts_early',
    );
  });

  test('returns null when today has no hourly stats card', () async {
    final db = await openDb();
    final day = DateTime(2026, 12, 19, 12);
    await insertCard(
      db,
      '2026/12/18.md#ts_1',
      DateTime(2026, 12, 18, 10),
      const ['每时统计'],
    );
    await insertCard(
      db,
      '2026/12/19.md#ts_1',
      DateTime(2026, 12, 19, 10),
      const ['工作'],
    );

    expect(await getLatestHourlyStatsCardIdForDay(day), isNull);
  });
}
