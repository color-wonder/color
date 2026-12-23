import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/services/file_system_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const userId = 'tag_user';
  late Directory tempDir;
  late FileSystemService fs;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('color_tags_');
    await FileSystemService.init(tempDir.path);
    fs = FileSystemService.instance;
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('reads legacy hashed names normalized and deduplicated', () async {
    final file = File(fs.getTagsFilePath(userId));
    await file.parent.create(recursive: true);
    await file.writeAsString(
      '${jsonEncode({'name': '#每时统计', 'icon': '⏱'})}\n'
      '${jsonEncode({'name': '每时统计', 'icon': '⏱'})}\n'
      '${jsonEncode({'name': '#work', 'icon': '💼'})}\n'
      '${jsonEncode({'name': 'Work', 'icon': '💼'})}\n',
    );

    final tags = await fs.readTagsFile(userId);

    expect(tags.map((tag) => tag['name']), ['每时统计', 'work']);
  });

  test('concurrent appends keep both tags and store canonical names',
      () async {
    await Future.wait([
      fs.appendNewTags(userId, [
        {'name': '#Alpha', 'icon': '🅰️', 'icon_type': 'emoji'},
      ]),
      fs.appendNewTags(userId, [
        {'name': 'beta', 'icon': '🅱️', 'icon_type': 'emoji'},
      ]),
    ]);
    await fs.appendNewTags(userId, [
      {'name': 'work', 'icon': '💼', 'icon_type': 'emoji'},
    ]);
    await fs.appendNewTags(userId, [
      {'name': '#Work', 'icon': '💼', 'icon_type': 'emoji'},
    ]);

    final tags = await fs.readTagsFile(userId);
    expect(tags.map((tag) => tag['name']), ['Alpha', 'beta', 'work']);
    final raw = await File(fs.getTagsFilePath(userId)).readAsString();
    expect(raw.contains('"#'), isFalse);
  });

  test('writeTagsFile normalizes and deduplicates before writing', () async {
    await fs.writeTagsFile(userId, [
      {'name': '#Trip', 'icon': '🧳'},
      {'name': 'trip', 'icon': '🧳'},
      {'name': '每时统计', 'icon': '⏱'},
    ]);

    final tags = await fs.readTagsFile(userId);
    expect(tags.map((tag) => tag['name']), ['Trip', '每时统计']);
  });

  test('readTagsFile returns an empty list when no file exists', () async {
    expect(await fs.readTagsFile(userId), isEmpty);
  });
}
