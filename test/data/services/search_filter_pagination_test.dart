import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/search_service.dart';
import 'package:color/db/app_database.dart';
import 'package:color/utils/user_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const user = 'search-filter-user';
  late Directory root;
  late AppDatabase db;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'language': 'en'});
    await UserStorage.initL10n();
    await UserStorage.saveUser(user);
    root = await Directory.systemTemp.createTemp('color_search_filter_');
    await FileSystemService.init(root.path);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    AppDatabase.setTestInstance(db);
  });

  tearDown(() async {
    SearchService.instance.reset();
    await db.close();
    if (await root.exists()) await root.delete(recursive: true);
  });

  Future<void> seed(String id, int ts, String text, List<String> tags) async {
    await FileSystemService.instance.updateCardFile(
      user,
      id,
      (card) => card.copyWith(
        factId: id,
        timestamp: ts,
        createdAt: ts,
        fact: text,
        title: text,
        tags: tags,
        status: 'completed',
        uiConfigs: const [],
      ),
      createIfNotExists: true,
    );
  }

  test('filters by tag and time range in SQL and pages with offset', () async {
    // 2026-12-20 09:00, 2026-12-20 10:00, 2026-12-19 10:00 (local time).
    final day1 = DateTime(2026, 12, 20, 9);
    final day2 = DateTime(2026, 12, 20, 10);
    final prev = DateTime(2026, 12, 19, 10);
    await seed('2026/12/20.md#ts_1', day1.millisecondsSinceEpoch ~/ 1000,
        'meeting notes alpha', ['work']);
    await seed('2026/12/20.md#ts_2', day2.millisecondsSinceEpoch ~/ 1000,
        'meeting notes beta', ['life']);
    await seed('2026/12/19.md#ts_1', prev.millisecondsSinceEpoch ~/ 1000,
        'meeting notes gamma', ['work']);
    await SearchService.instance
        .rebuildCardFtsIndex(user);

    final search = SearchService.instance;
    final all = await search.searchCards('meeting', limit: 10);
    expect(all.length, 3);

    final work = await search.searchCards('meeting', limit: 10, tag: 'work');
    expect(work.map((r) => r['fact_id']).toSet(), {
      '2026/12/20.md#ts_1',
      '2026/12/19.md#ts_1',
    });

    final dayStart = DateTime(2026, 12, 20).millisecondsSinceEpoch ~/ 1000;
    final dayEnd = DateTime(2026, 12, 21).millisecondsSinceEpoch ~/ 1000;
    final today = await search.searchCards(
      'meeting',
      limit: 10,
      fromSeconds: dayStart,
      toSeconds: dayEnd,
    );
    expect(today.map((r) => r['fact_id']).toSet(), {
      '2026/12/20.md#ts_1',
      '2026/12/20.md#ts_2',
    });

    final todayWork = await search.searchCards(
      'meeting',
      limit: 10,
      tag: 'work',
      fromSeconds: dayStart,
      toSeconds: dayEnd,
    );
    expect(todayWork.map((r) => r['fact_id']), ['2026/12/20.md#ts_1']);

    final firstPage = await search.searchCards('meeting', limit: 2);
    final secondPage =
        await search.searchCards('meeting', limit: 2, offset: 2);
    expect(firstPage.length, 2);
    expect(secondPage.length, 1);
    expect(
      {...firstPage.map((r) => r['fact_id']), ...secondPage.map((r) => r['fact_id'])},
      hasLength(3),
    );
  });
}
