import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/repositories/pkm.dart';
import 'package:color/data/services/api_exception.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/utils/user_storage.dart';
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/workspace_test_paths.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const user = 'pkm-category-user';
  late Directory tempDir;
  late PathProviderPlatform originalPathProvider;
  late String pkmRoot;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'language': 'en'});
    await UserStorage.initL10n();
    await UserStorage.saveUser(user);
    tempDir = await Directory.systemTemp.createTemp('color_pkm_category_');
    originalPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = WorkspaceTestPaths(tempDir.path);
    await FileSystemService.init(tempDir.path);
    pkmRoot = FileSystemService.instance.getPkmPath(user);
    await Directory(pkmRoot).create(recursive: true);
  });

  tearDown(() async {
    PathProviderPlatform.instance = originalPathProvider;
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('creates a custom category and rejects duplicates or unsafe names',
      () async {
    await createPkmCategory('  Learning  ');
    expect(Directory(p.join(pkmRoot, 'Learning')).existsSync(), isTrue);

    await expectLater(
      createPkmCategory('Learning'),
      throwsA(isA<ApiException>()),
    );
    await expectLater(
      createPkmCategory('../escape'),
      throwsA(isA<ApiException>()),
    );
    await expectLater(
      createPkmCategory('   '),
      throwsA(isA<ApiException>()),
    );
  });

  test('deletes only empty custom categories', () async {
    await createPkmCategory('Learning');
    await File(p.join(pkmRoot, 'Learning', 'note.md')).writeAsString('hello');

    await expectLater(
      deletePkmCategory('Learning'),
      throwsA(isA<ApiException>()),
    );

    await File(p.join(pkmRoot, 'Learning', 'note.md')).delete();
    await deletePkmCategory('Learning');
    expect(Directory(p.join(pkmRoot, 'Learning')).existsSync(), isFalse);
  });

  test('default PARA categories can be deleted when empty and restored',
      () async {
    for (final name in ['Projects', 'Areas', 'Resources', 'Archives']) {
      await Directory(p.join(pkmRoot, name)).create();
      await deletePkmCategory(name);
      expect(Directory(p.join(pkmRoot, name)).existsSync(), isFalse);
    }
    final removed = await UserStorage.removedDefaultCategories(user);
    expect(
      removed,
      containsAll(['Projects', 'Areas', 'Resources', 'Archives']),
    );

    // Deleting an already-removed missing default category throws not found.
    await expectLater(
      deletePkmCategory('Projects'),
      throwsA(isA<ApiException>()),
    );

    // Re-creating restores it and clears its removed flag.
    await createPkmCategory('Projects');
    expect(Directory(p.join(pkmRoot, 'Projects')).existsSync(), isTrue);
    expect(
      await UserStorage.removedDefaultCategories(user),
      isNot(contains('Projects')),
    );
  });

  test('moves document into an uncreated default category folder', () async {
    final resDir = Directory(p.join(pkmRoot, 'Resources'))
      ..createSync(recursive: true);
    File(p.join(resDir.path, 'guide.md')).writeAsStringSync('# Guide');
    expect(Directory(p.join(pkmRoot, 'Projects')).existsSync(), isFalse);

    await moveLibraryDocument(user, 'Resources/guide.md', 'Projects/guide.md');

    expect(File(p.join(pkmRoot, 'Projects', 'guide.md')).existsSync(), isTrue);
    expect(
      File(p.join(pkmRoot, 'Resources', 'guide.md')).existsSync(),
      isFalse,
    );
  });

  test('deletes an organized Markdown document only below PKM', () async {
    final dir = Directory(p.join(pkmRoot, 'Projects', 'Note'))
      ..createSync(recursive: true);
    final document = File(p.join(dir.path, 'note.md'))
      ..writeAsStringSync('organized content');

    await deleteLibraryDocument(user, 'Projects/Note/note.md');
    expect(document.existsSync(), isFalse);

    await File(p.join(pkmRoot, 'Projects', 'not-markdown.txt'))
        .writeAsString('keep');
    await expectLater(
      deleteLibraryDocument(user, 'Projects/not-markdown.txt'),
      throwsArgumentError,
    );
    await expectLater(
      deleteLibraryDocument(user, '../outside.md'),
      throwsArgumentError,
    );
  });
}
