import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/summary_migration_service.dart';
import 'package:color/data/services/summary_store.dart';
import 'package:color/domain/models/card_model.dart';
import 'package:color/domain/models/scheduled_summary_config.dart';
import 'package:color/domain/models/summary_record.dart';
import 'package:color/utils/user_storage.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const userId = 'summary-store-user';
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('color_summary_');
    await FileSystemService.init(tempDir.path);
    SharedPreferences.setMockInitialValues({});
    UserStorage.resetPrefsCache();
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  SummaryRecord record({
    required String id,
    String ruleId = 'daily',
    String ruleName = '每日总结',
    String title = '一天回顾',
    String content = '今天的总结内容',
    DateTime? occurrence,
  }) {
    final time = occurrence ?? DateTime(2026, 12, 15, 22);
    return SummaryRecord(
      id: id,
      ruleId: ruleId,
      ruleName: ruleName,
      title: title,
      content: content,
      periodStart: DateTime(time.year, time.month, time.day),
      periodEnd: DateTime(time.year, time.month, time.day, 23, 59, 59, 999),
      occurrence: time,
      generatedAt: time,
      updatedAt: time,
      sourceCount: 2,
      sourceCardIds: const ['card-a', 'card-b'],
    );
  }

  group('SummaryStore', () {
    test('saves, lists, reads and updates markdown body independently',
        () async {
      final store = SummaryStore();
      final first = record(id: 'summary_daily_1');
      final second = record(
        id: 'summary_weekly_1',
        ruleId: 'weekly',
        ruleName: '每周总结',
        occurrence: DateTime(2026, 12, 14, 22),
      );

      await store.saveSummary(userId, first);
      await store.saveSummary(userId, second);

      final dir = Directory(store.summariesDirectory(userId));
      expect(
        File(p.join(dir.path, 'summary_daily_1.md')).existsSync(),
        isTrue,
      );
      expect(
        File(p.join(dir.path, 'summary_daily_1.json')).existsSync(),
        isTrue,
      );
      expect(
        File(p.join(FileSystemService.instance.getCardsPath(userId), '2026'))
            .existsSync(),
        isFalse,
      );

      final list = await store.listSummaries(userId);
      expect(list.map((e) => e.id), ['summary_daily_1', 'summary_weekly_1']);

      final updated = await store.updateSummaryContent(
        userId,
        'summary_daily_1',
        '用户手动改过的内容',
      );
      expect(updated, isNotNull);
      expect(updated!.content, '用户手动改过的内容');

      final reread = await store.readSummary(userId, 'summary_daily_1');
      expect(reread?.content, '用户手动改过的内容');
      expect(reread?.title, '一天回顾');
      expect(reread?.sourceCount, 2);
    });

    test('deletes summary and searches title/rule/content', () async {
      final store = SummaryStore();
      await store.saveSummary(
        userId,
        record(
          id: 'summary_search_1',
          title: '健身复盘',
          content: '今天完成了五公里跑步',
        ),
      );
      await store.saveSummary(
        userId,
        record(
          id: 'summary_search_2',
          title: '工作复盘',
          content: '推进了项目计划',
          occurrence: DateTime(2026, 12, 14, 22),
        ),
      );

      expect(
        (await store.searchSummaries(userId, '跑步')).map((e) => e.id),
        ['summary_search_1'],
      );
      expect(
        (await store.searchSummaries(userId, '每周')).map((e) => e.id),
        isEmpty,
      );
      expect(
        (await store.searchSummaries(userId, '工作')).map((e) => e.id),
        ['summary_search_2'],
      );

      await store.deleteSummary(userId, 'summary_search_1');
      expect(await store.readSummary(userId, 'summary_search_1'), isNull);
      expect((await store.listSummaries(userId)).single.id, 'summary_search_2');
    });

    test('generates stable ids for rule occurrences and legacy facts', () {
      final occurrence = DateTime(2026, 12, 15, 22);
      expect(
        SummaryStore.newSummaryId('daily', occurrence),
        'summary_daily_${occurrence.millisecondsSinceEpoch}',
      );
      expect(
        SummaryStore.legacySummaryId('2026/12/15.md#ts_1'),
        'summary_legacy_2026_12_15_md_ts_1',
      );
    });

    test('serializes and restores SummaryRecord json', () {
      final original = record(id: 'summary_json_1');
      final restored = SummaryRecord.tryFromJson(original.toJson());

      expect(restored, isNotNull);
      expect(restored!.id, original.id);
      expect(restored.ruleId, original.ruleId);
      expect(restored.content, original.content);
      expect(restored.periodStart, original.periodStart);
      expect(restored.sourceCardIds, original.sourceCardIds);
    });

    test('concurrent saves all persist and leftover temp files recover',
        () async {
      final store = SummaryStore(fileSystem: FileSystemService.instance);
      await Future.wait([
        for (var i = 0; i < 8; i++)
          store.saveSummary(
            userId,
            record(id: 'summary_concurrent_$i', content: 'body $i'),
          ),
      ]);
      final list = await store.listSummaries(userId);
      expect(list.length, 8);
      expect(list.map((r) => r.content).toSet().length, 8);

      final metaPath = store.metadataPath(userId, 'summary_concurrent_0');
      final mdPath = store.markdownPath(userId, 'summary_concurrent_0');
      await File(metaPath).rename('$metaPath.tmp');
      await File(mdPath).delete();
      final read = await store.readSummary(userId, 'summary_concurrent_0');
      expect(read, isNotNull);
      expect(read!.content, 'body 0');
      expect(await File(metaPath).exists(), isTrue);

      final updated = await store.updateSummaryContent(
        userId,
        'summary_concurrent_0',
        'edited body',
      );
      expect(updated!.content, 'edited body');
      expect(
        (await store.readSummary(userId, 'summary_concurrent_0'))!.content,
        'edited body',
      );
    });
  });

  group('SummaryMigrationService', () {
    test('migrates legacy summary cards and deletes them from timeline',
        () async {
      const factId = '2026/12/15.md#ts_1';
      final occurrence = DateTime(2026, 12, 15, 22);
      await UserStorage.saveScheduledSummaryRules(
        ScheduledSummaryRule.defaults(),
      );
      await FileSystemService.instance.safeWriteCardFile(
        userId,
        factId,
        CardData(
          factId: factId,
          createdAt: occurrence.millisecondsSinceEpoch ~/ 1000,
          timestamp: occurrence.millisecondsSinceEpoch ~/ 1000,
          status: 'completed',
          title: '旧总结卡片',
          fact: '旧卡片里的总结正文',
          tags: const ['每日总结'],
          uiConfigs: const [
            UiConfig(
              templateId: 'classic_card',
              data: {
                'content': '旧卡片里的总结正文',
                'summary_rule_id': 'daily',
                'summary_period_start': '2026-12-15T22:00:00.000',
              },
            ),
          ],
        ),
      );

      final migration = SummaryMigrationService(
        fileSystem: FileSystemService.instance,
        store: SummaryStore(),
      );
      final migrated = await migration.migrateLegacyCards(userId);

      expect(migrated, 1);
      expect(await FileSystemService.instance.readCardFile(userId, factId),
          isNull);
      final summaryId = SummaryStore.newSummaryId('daily', occurrence);
      final summary = await SummaryStore().readSummary(userId, summaryId);
      expect(summary, isNotNull);
      expect(summary!.content, '旧卡片里的总结正文');
      expect(summary.ruleId, 'daily');
      expect(await UserStorage.isSummariesMigrated(userId), isTrue);
      expect(
        await Directory(
          FileSystemService.instance.getCardsPath(userId),
        ).list(recursive: true).where((e) => e.path.endsWith('.yaml')).toList(),
        isEmpty,
      );

      expect(await migration.migrateLegacyCards(userId), 0);
    });
  });
}
