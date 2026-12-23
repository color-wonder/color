import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/tag_service.dart';
import 'package:color/domain/models/card_model.dart';
import 'package:color/utils/user_storage.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/workspace_test_paths.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const user = 'tag-service-user';
  const cardId = '2026/12/20.md#ts_1';
  late Directory tempDir;
  late PathProviderPlatform originalPathProvider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'language': 'zh'});
    await UserStorage.initL10n();
    await UserStorage.saveUser(user);
    tempDir = await Directory.systemTemp.createTemp('color_tag_service_test_');
    originalPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = WorkspaceTestPaths(tempDir.path);
    await FileSystemService.init(tempDir.path);
  });

  tearDown(() async {
    PathProviderPlatform.instance = originalPathProvider;
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('addTag validates empty and duplicate names', () async {
    await TagService.instance.addTag(user, '#工作');
    final tags = await TagService.instance.listTags(user);
    expect(tags.map((tag) => tag['name']), contains('工作'));

    await expectLater(
      TagService.instance.addTag(user, '工作'),
      throwsA(
        isA<TagOperationException>().having((e) => e.code, 'code', 'duplicate'),
      ),
    );
    await expectLater(
      TagService.instance.addTag(user, '  '),
      throwsA(
        isA<TagOperationException>().having((e) => e.code, 'code', 'empty'),
      ),
    );
  });

  test('renaming and deleting a tag rewrites existing cards', () async {
    final fs = FileSystemService.instance;
    await fs.writeTagsFile(user, [
      {'name': '工作', 'icon': '🏷️', 'icon_type': 'emoji'},
      {'name': '生活', 'icon': '🏷️', 'icon_type': 'emoji'},
    ]);
    await fs.updateCardFile(
      user,
      cardId,
      (card) => card.copyWith(
        status: 'completed',
        timestamp: 1790000000,
        title: '今天',
        fact: '今天在工作 #工作 还有 #工作台',
        tags: const ['工作', '生活'],
        uiConfigs: [
          UiConfig(
            templateId: 'classic_card',
            data: {
              'content': '今天在工作 #工作 还有 #工作台',
              'tags': ['工作', '生活'],
              'status': 'completed',
            },
          ),
        ],
      ),
      createIfNotExists: true,
    );

    final renamed = await TagService.instance.renameTag(user, '工作', '项目');
    expect(renamed, 1);
    final tagsAfterRename = await TagService.instance.listTags(user);
    expect(tagsAfterRename.map((tag) => tag['name']), contains('项目'));
    expect(tagsAfterRename.map((tag) => tag['name']), isNot(contains('工作')));

    var card = await fs.readCardFile(user, cardId);
    expect(card, isNotNull);
    expect(card!.tags, ['项目', '生活']);
    expect(card.fact, '今天在工作 #项目 还有 #工作台');
    expect(card.uiConfigs.first.data['tags'], ['项目', '生活']);
    expect(card.uiConfigs.first.data['content'], '今天在工作 #项目 还有 #工作台');

    await expectLater(
      TagService.instance.renameTag(user, '项目', '生活'),
      throwsA(
        isA<TagOperationException>().having((e) => e.code, 'code', 'duplicate'),
      ),
    );

    final deleted = await TagService.instance.deleteTag(user, '项目');
    expect(deleted, 1);
    final tagsAfterDelete = await TagService.instance.listTags(user);
    expect(tagsAfterDelete.map((tag) => tag['name']), ['生活']);

    card = await fs.readCardFile(user, cardId);
    expect(card!.tags, ['生活']);
    expect(card.fact, '今天在工作  还有 #工作台');
    expect(card.uiConfigs.first.data['tags'], ['生活']);
  });

  test('concurrent tag mutations are serialized', () async {
    final fs = FileSystemService.instance;
    await fs.writeTagsFile(user, [
      {'name': '工作', 'icon': '🏷️', 'icon_type': 'emoji'},
    ]);
    await fs.updateCardFile(
      user,
      cardId,
      (card) => card.copyWith(
        status: 'completed',
        timestamp: 1790000000,
        title: '今天',
        fact: '今天在工作 #工作',
        tags: const ['工作'],
        uiConfigs: const [],
      ),
      createIfNotExists: true,
    );

    Future<String> attemptRename(String newName) async {
      try {
        await TagService.instance.renameTag(user, '工作', newName);
        return 'ok';
      } on TagOperationException catch (e) {
        return 'error:${e.code}';
      }
    }

    final results = await Future.wait([
      attemptRename('事业'),
      attemptRename('职业'),
    ]);
    expect(results.where((r) => r == 'ok').length, 1);
    expect(results.where((r) => r.startsWith('error:')).length, 1);

    final tags = await TagService.instance.listTags(user);
    expect(tags, hasLength(1));
    final card = await fs.readCardFile(user, cardId);
    expect(card!.tags, [tags.single['name']]);
  });
}
