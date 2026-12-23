import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:color/agent/skills/mood_summary/mood_summary_skill.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/mood_diary_service.dart';
import 'package:color/data/services/summary_store.dart';
import 'package:color/domain/models/mood_models.dart';
import 'package:color/domain/models/summary_record.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../../helpers/workspace_test_paths.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const user = 'mood-summary-skill-user';
  late Directory tempDir;
  late PathProviderPlatform originalPathProvider;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('color_mood_skill_test_');
    originalPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = WorkspaceTestPaths(tempDir.path);
    await FileSystemService.init(tempDir.path);
  });

  tearDown(() async {
    PathProviderPlatform.instance = originalPathProvider;
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('exposes only read-only mood and summary tools', () {
    final skill = ReviewMoodSummariesSkill();
    expect(skill.name, 'review_mood_and_summaries');
    expect(
      skill.tools!.map((tool) => tool.name),
      ['get_mood_summary', 'list_summaries', 'read_summary'],
    );
  });

  test('getMoodSummary aggregates moods and notes within the range', () async {
    final service = MoodDiaryService.instance;
    Future<void> add(DateTime time, String name, String emoji, String note) {
      return service.addRecord(
        user,
        dayKey:
            '${time.year}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')}',
        timestampMs: time.millisecondsSinceEpoch,
        moodId: 'default',
        name: name,
        emoji: emoji,
        category: MoodCategory.happy,
        content: note,
      );
    }

    await add(DateTime(2026, 12, 20, 9), '开心', '😊', '早起跑步');
    await add(DateTime(2026, 12, 20, 22), '开心', '😊', '晚上读书');
    await add(DateTime(2026, 12, 21, 10), '疲惫', '😪', '有点累');
    await add(DateTime(2026, 12, 23, 9), '平静', '😌', '');

    final output = await MoodSummaryTools.getMoodSummary(
      userId: user,
      startKey: '2026-12-20',
      endKey: '2026-12-22',
    );
    expect(output, contains('共 3 条，记录 2 天'));
    expect(output, contains('开心 😊 ×2'));
    expect(output, contains('疲惫 😪 ×1'));
    expect(output, contains('- 2026-12-20：开心 😊 ×2'));
    expect(output, contains('- 2026-12-21：疲惫 😪'));
    expect(output, contains('备注摘录'));
    expect(output, contains('早起跑步'));
    expect(output, isNot(contains('2026-12-23')));

    final empty = await MoodSummaryTools.getMoodSummary(
      userId: user,
      startKey: '2026-11-01',
      endKey: '2026-11-02',
    );
    expect(empty, contains('没有情绪日记记录'));
  });

  test('getMoodSummary defaults to the last 14 natural days', () async {
    await MoodDiaryService.instance.addRecord(
      user,
      dayKey: '2026-12-23',
      timestampMs: DateTime(2026, 12, 23, 9).millisecondsSinceEpoch,
      moodId: 'default',
      name: '平静',
      emoji: '😌',
      category: MoodCategory.calm,
    );
    await MoodDiaryService.instance.addRecord(
      user,
      dayKey: '2026-11-01',
      timestampMs: DateTime(2026, 11, 1, 9).millisecondsSinceEpoch,
      moodId: 'default',
      name: '开心',
      emoji: '😊',
      category: MoodCategory.happy,
    );

    final output = await MoodSummaryTools.getMoodSummary(
      userId: user,
      now: DateTime(2026, 12, 23, 12),
    );
    expect(output, contains('2026-12-10 至 2026-12-23'));
    expect(output, contains('平静 😌 ×1'));
    expect(output, isNot(contains('开心')));
  });

  test('lists and reads saved summaries', () async {
    final store = SummaryStore.instance;
    await store.saveSummary(
      user,
      SummaryRecord(
        id: 'daily_2026-12-21',
        ruleId: 'daily',
        ruleName: '每日总结',
        title: '2026-12-21 总结',
        content: '# 今日总结\n\n- 完成了任务',
        periodStart: DateTime(2026, 12, 21),
        periodEnd: DateTime(2026, 12, 21, 23, 59),
        occurrence: DateTime(2026, 12, 21, 22),
        generatedAt: DateTime(2026, 12, 21, 22, 5),
        updatedAt: DateTime(2026, 12, 21, 22, 5),
      ),
    );
    await store.saveSummary(
      user,
      SummaryRecord(
        id: 'weekly_2026-12-21',
        ruleId: 'weekly',
        ruleName: '每周总结',
        title: '2026-12-15 ~ 2026-12-21 总结',
        content: '本周总结正文',
        periodStart: DateTime(2026, 12, 15),
        periodEnd: DateTime(2026, 12, 21, 23, 59),
        occurrence: DateTime(2026, 12, 21, 22),
        generatedAt: DateTime(2026, 12, 21, 22, 10),
        updatedAt: DateTime(2026, 12, 21, 22, 10),
      ),
    );

    final listed = await MoodSummaryTools.listSummaries(userId: user, limit: 1);
    expect(listed, contains('共 2 篇，显示前 1 篇'));
    expect(listed, contains('id=weekly_2026-12-21'));
    expect(listed, isNot(contains('id=daily_2026-12-21')));

    final full = await MoodSummaryTools.listSummaries(userId: user);
    expect(full, contains('2026-12-21 总结'));
    expect(full, contains('id=weekly_2026-12-21'));
    expect(full, contains('本周总结正文'));

    final read = await MoodSummaryTools.readSummary(
      'daily_2026-12-21',
      userId: user,
    );
    expect(read, contains('《2026-12-21 总结》'));
    expect(read, contains('每日总结'));
    expect(read, contains('完成了任务'));

    final missing = await MoodSummaryTools.readSummary(
      'missing_id',
      userId: user,
    );
    expect(missing, contains('没有找到'));
  });
}
