import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/repositories/get_tags.dart';
import 'package:color/data/services/direct_record_service.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/domain/models/tag_model.dart';
import 'package:color/utils/user_storage.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/workspace_test_paths.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('extractHashtagsFromText', () {
    test('extracts CJK and ASCII hashtags while ignoring headings and URLs', () {
      const text = '# 一级标题\n'
          '## 二级标题\n'
          '#每时统计 刚写完需求 #每时提醒，顺便记一下 https://example.com/doc#section1 #Work_2026\n'
          '```\n#代码块里的假标签\n```';
      expect(
        extractHashtagsFromText(text),
        ['每时统计', '每时提醒', 'Work_2026'],
      );
    });

    test('handles escaped leading hashtag and full-width Chinese ＃', () {
      expect(
        extractHashtagsFromText(r'\#每时提醒 完成打卡'),
        ['每时提醒'],
      );
      expect(
        extractHashtagsFromText('、＃HourlyCheckin 完成打卡 #每时提醒#工作'),
        ['HourlyCheckin', '每时提醒', '工作'],
      );
    });
  });

  group('DirectRecordService hashtag persistence', () {
    const user = 'hashtag-card-user';
    late Directory tempDir;
    late PathProviderPlatform originalPathProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'language': 'zh'});
      await UserStorage.initL10n();
      await UserStorage.saveUser(user);
      tempDir = await Directory.systemTemp.createTemp('color_hashtag_test_');
      originalPathProvider = PathProviderPlatform.instance;
      PathProviderPlatform.instance = WorkspaceTestPaths(tempDir.path);
      await FileSystemService.init(tempDir.path);
    });

    tearDown(() async {
      PathProviderPlatform.instance = originalPathProvider;
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    });

    test('saveRawCard attaches extracted #tags to card and registers new tags',
        () async {
      final factId = await DirectRecordService.instance.saveRawCard(
        message: '#每时提醒 下午整理知识库 #高效工作',
      );
      final card = await FileSystemService.instance.readCardFile(user, factId);
      expect(card, isNotNull);
      expect(card!.tags, ['每时提醒', '高效工作']);
      expect(card.uiConfigs.first.data['tags'], ['每时提醒', '高效工作']);

      final allTags = await getTags();
      expect(allTags.map((t) => t.name), containsAll(['每时提醒', '高效工作']));
    });
  });
}
