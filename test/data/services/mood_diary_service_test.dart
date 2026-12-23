import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/mood_diary_service.dart';
import 'package:color/domain/models/mood_models.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../../helpers/workspace_test_paths.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const user = 'mood-service-user';
  late Directory tempDir;
  late PathProviderPlatform originalPathProvider;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('color_mood_service_test_');
    originalPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = WorkspaceTestPaths(tempDir.path);
    await FileSystemService.init(tempDir.path);
  });

  tearDown(() async {
    PathProviderPlatform.instance = originalPathProvider;
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('adds, updates and deletes mood records in day order', () async {
    final service = MoodDiaryService.instance;
    final first = await service.addRecord(
      user,
      dayKey: '2026-12-20',
      timestampMs: 1000,
      moodId: 'default_happy_0',
      name: '开心',
      emoji: '😊',
      category: MoodCategory.happy,
      content: '  早上的咖啡  ',
    );
    final second = await service.addRecord(
      user,
      dayKey: '2026-12-20',
      timestampMs: 2000,
      moodId: 'default_calm_0',
      name: '平静',
      emoji: '😌',
      category: MoodCategory.calm,
    );
    await service.addRecord(
      user,
      dayKey: '2026-12-19',
      timestampMs: 500,
      moodId: 'default_sad_0',
      name: '难过',
      emoji: '😢',
      category: MoodCategory.sad,
    );

    var data = await service.load(user);
    expect(data.records.length, 3);
    expect(data.records.firstWhere((r) => r.id == first.id).content, '早上的咖啡');

    await service.updateRecord(
      user,
      second.id,
      dayKey: '2026-12-18',
      timestampMs: 2500,
      moodId: 'default_tired_0',
      name: '疲惫',
      emoji: '😩',
      category: MoodCategory.tired,
      content: '改到更早一天',
    );
    data = await service.load(user);
    final updated = data.records.firstWhere((r) => r.id == second.id);
    expect(updated.dayKey, '2026-12-18');
    expect(updated.name, '疲惫');
    expect(updated.content, '改到更早一天');

    await service.deleteRecord(user, first.id);
    data = await service.load(user);
    expect(data.records.any((r) => r.id == first.id), isFalse);
    expect(data.records.length, 2);
  });

  test('custom moods survive and records keep their snapshot after delete',
      () async {
    final service = MoodDiaryService.instance;
    final custom = await service.addCustomMood(
      user,
      name: '困困',
      emoji: '🥱',
      category: MoodCategory.tired,
    );
    await service.addRecord(
      user,
      dayKey: '2026-12-20',
      timestampMs: 1000,
      moodId: custom.id,
      name: custom.name,
      emoji: custom.emoji,
      category: custom.category,
    );
    var data = await service.load(user);
    expect(data.customMoods.single.name, '困困');

    await service.deleteCustomMood(user, custom.id);
    data = await service.load(user);
    expect(data.customMoods, isEmpty);
    expect(data.records.single.name, '困困');
    expect(data.records.single.emoji, '🥱');
  });

  test('empty and corrupted files fall back to an empty diary', () async {
    final service = MoodDiaryService.instance;
    expect((await service.load(user)).records, isEmpty);
    final file = File(service.filePath(user));
    await file.parent.create(recursive: true);
    await file.writeAsString('not json');
    expect((await service.load(user)).records, isEmpty);
  });

  test('concurrent records are all persisted', () async {
    final service = MoodDiaryService.instance;
    await Future.wait([
      for (var i = 0; i < 12; i++)
        service.addRecord(
          user,
          dayKey: '2026-12-21',
          timestampMs: 1000 + i,
          moodId: 'default_happy_0',
          name: '开心',
          emoji: '😊',
          category: MoodCategory.happy,
          content: 'record $i',
        ),
    ]);
    final data = await service.load(user);
    expect(data.records.length, 12);
    expect(data.records.map((r) => r.content).toSet().length, 12);
  });

  test('recovers a leftover temp file when the main file is missing',
      () async {
    final service = MoodDiaryService.instance;
    await service.addRecord(
      user,
      dayKey: '2026-12-21',
      timestampMs: 1000,
      moodId: 'default_happy_0',
      name: '开心',
      emoji: '😊',
      category: MoodCategory.happy,
    );
    final path = service.filePath(user);
    final file = File(path);
    final tmp = File('$path.tmp');
    await file.rename(tmp.path);
    expect(await file.exists(), isFalse);

    final data = await service.load(user);
    expect(data.records.length, 1);
    expect(await file.exists(), isTrue);
    expect(await tmp.exists(), isFalse);
  });
}
