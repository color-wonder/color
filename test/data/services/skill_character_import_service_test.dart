import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:color/data/services/character_service.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/skill_character_import_service.dart';
import 'package:color/utils/user_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

const _skillMarkdown = '''---
name: elon-musk-perspective
description: "马斯克的视角：第一性原理拆成本。"
---

# 埃隆·马斯克 · 思维操作系统

## 怎么用我

我直接说话。

具体案例先读 `references/casebook.md`。
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  late SkillCharacterImportService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await UserStorage.initL10n();
    tempRoot = await Directory.systemTemp.createTemp('color_skill_import_');
    await FileSystemService.init(tempRoot.path);
    await EventBusService.instance.connect();
    service = SkillCharacterImportService.instance;
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  Future<String> writeSkillZip({
    required String name,
    List<ArchiveFile> extraFiles = const [],
  }) async {
    final archive = Archive();
    void add(String entry, String content) {
      final bytes = utf8.encode(content);
      archive.addFile(ArchiveFile(entry, bytes.length, bytes));
    }

    add('elon-musk-perspective/SKILL.md', _skillMarkdown);
    add('elon-musk-perspective/README.md', '# metadata only');
    add('elon-musk-perspective/FIDELITY.md', 'metadata');
    add('elon-musk-perspective/extraction-notes.md', 'metadata');
    add('elon-musk-perspective/quality-report.md', 'metadata');
    add('elon-musk-perspective/references/casebook.md', '# cases');
    add('elon-musk-perspective/references/voice.md', '# voice');
    add('elon-musk-perspective/references/research/06-timeline.md', '# time');
    for (final file in extraFiles) {
      archive.addFile(file);
    }
    final bytes = ZipEncoder().encode(archive);
    final path = p.join(tempRoot.path, name);
    await File(path).writeAsBytes(bytes, flush: true);
    return path;
  }

  test('previews a standalone SKILL.md and parses front matter', () async {
    final path = p.join(tempRoot.path, 'SKILL.md');
    await File(path).writeAsString(_skillMarkdown);

    final preview = await service.previewFromFile(filePath: path);

    expect(preview['kind'], 'skill');
    expect(preview['name'], 'elon-musk-perspective');
    expect(preview['description'], '马斯克的视角：第一性原理拆成本。');
    expect(preview['persona_preview'], contains('# 埃隆·马斯克'));
    expect(preview['persona_preview'], isNot(contains('name: elon-musk')));
    expect(preview['reference_files'], isEmpty);
  });

  test('previews a skill zip, skips distilled metadata and keeps references',
      () async {
    final path = await writeSkillZip(name: 'skill.zip');

    final preview = await service.previewFromFile(filePath: path);

    expect(preview['name'], 'elon-musk-perspective');
    expect(
      preview['reference_files'],
      [
        'references/casebook.md',
        'references/research/06-timeline.md',
        'references/voice.md',
      ],
    );
  });

  test('rejects zips without SKILL.md and ignores traversal entries', () async {
    final archive = Archive();
    final bytes = utf8.encode('not a skill');
    archive.addFile(ArchiveFile('random/notes.txt', bytes.length, bytes));
    final badPath = p.join(tempRoot.path, 'bad.zip');
    await File(badPath).writeAsBytes(ZipEncoder().encode(archive));
    await expectLater(
      service.previewFromFile(filePath: badPath),
      throwsA(isA<FormatException>()),
    );

    final evil = utf8.encode('evil');
    final path = await writeSkillZip(
      name: 'traversal.zip',
      extraFiles: [
        ArchiveFile('../escape.md', evil.length, evil),
        ArchiveFile('elon-musk-perspective/../../escape2.md', evil.length, evil),
      ],
    );
    final preview = await service.previewFromFile(filePath: path);
    expect(
      preview['reference_files'],
      isNot(contains(contains('escape'))),
    );
    expect(File(p.join(tempRoot.path, 'escape.md')).existsSync(), isFalse);
  });

  test('imports a skill as a character and stores references in workspace',
      () async {
    final path = await writeSkillZip(name: 'skill.zip');

    final character = await service.importFromFile(
      userId: 'skill_user',
      filePath: path,
    );

    expect(character.name, 'elon-musk-perspective');
    expect(character.tags, contains(SkillCharacterImportService.skillTag));
    expect(character.enabled, isTrue);
    expect(character.persona, contains('# 埃隆·马斯克'));
    expect(character.avatar, 'assets/characters/elon_musk_perspective_avatar.jpg');
    expect(
      character.chatBackground,
      'assets/characters/elon_musk_perspective_bg.jpg',
    );
    expect(
      character.persona,
      contains('/World/skill/elon-musk-perspective/'),
    );
    expect(character.persona, contains('/World/skill/elon-musk-perspective/references/'));

    final loaded =
        await CharacterService.instance.getCharacter('skill_user', character.id);
    expect(loaded, isNotNull);
    expect(loaded!.persona, character.persona);

    final worldPath = FileSystemService.instance
        .getCharacterWorldPath('skill_user', character.id);
    final skillRoot = Directory(
      p.join(worldPath, 'skill', 'elon-musk-perspective'),
    );
    expect(
      File(p.join(skillRoot.path, 'SKILL.md')).existsSync(),
      isTrue,
    );
    expect(
      File(p.join(skillRoot.path, 'references', 'casebook.md')).existsSync(),
      isTrue,
    );
    expect(
      File(p.join(skillRoot.path, 'references', 'research', '06-timeline.md'))
          .existsSync(),
      isTrue,
    );
    expect(File(p.join(skillRoot.path, 'README.md')).existsSync(), isFalse);
    expect(
      File(p.join(skillRoot.path, 'quality-report.md')).existsSync(),
      isFalse,
    );
    expect(
      File(p.join(worldPath, '..', 'escape2.md')).existsSync(),
      isFalse,
    );
  });

  test('re-importing the same skill updates in place instead of duplicating',
      () async {
    final path = await writeSkillZip(name: 'skill.zip');
    final first = await service.importFromFile(
      userId: 'skill_user',
      filePath: path,
    );
    final second = await service.importFromFile(
      userId: 'skill_user',
      filePath: path,
    );

    expect(second.id, first.id);
    final characters = await CharacterService.instance.getAllCharacters('skill_user');
    expect(
      characters.where((c) => c.name == 'elon-musk-perspective'),
      hasLength(1),
    );
    expect(second.avatar, 'assets/characters/elon_musk_perspective_avatar.jpg');
  });

  test('lists, adds and deletes skill files in a character workspace',
      () async {
    final character = await service.importFromFile(
      userId: 'skill_user',
      filePath: await writeSkillZip(name: 'skill.zip'),
    );

    final initial = await service.listSkillFiles(
      userId: 'skill_user',
      characterId: character.id,
    );
    expect(initial, hasLength(1));
    expect(initial.single.slug, 'elon-musk-perspective');
    expect(initial.single.name, 'elon-musk-perspective');
    expect(initial.single.description, '马斯克的视角：第一性原理拆成本。');
    expect(initial.single.fileCount, 4);

    final mdPath = p.join(tempRoot.path, 'coach.md');
    await File(mdPath).writeAsString('''---
name: coach-skill
description: "教练视角"
---
# 教练
正文
''');
    final added = await service.addSkillFilesToCharacter(
      userId: 'skill_user',
      characterId: character.id,
      filePath: mdPath,
    );
    expect(added.slug, 'coach-skill');
    expect(added.name, 'coach-skill');
    expect(added.fileCount, 1);

    final withBoth = await service.listSkillFiles(
      userId: 'skill_user',
      characterId: character.id,
    );
    expect(withBoth.map((entry) => entry.slug), [
      'coach-skill',
      'elon-musk-perspective',
    ]);

    expect(
      await service.deleteSkillFiles(
        userId: 'skill_user',
        characterId: character.id,
        slug: 'coach-skill',
      ),
      isTrue,
    );
    final remaining = await service.listSkillFiles(
      userId: 'skill_user',
      characterId: character.id,
    );
    expect(remaining.map((entry) => entry.slug), ['elon-musk-perspective']);
    expect(
      await service.deleteSkillFiles(
        userId: 'skill_user',
        characterId: character.id,
        slug: 'coach-skill',
      ),
      isFalse,
    );
    await expectLater(
      service.deleteSkillFiles(
        userId: 'skill_user',
        characterId: character.id,
        slug: '..',
      ),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('lists no skill files before any skill is written', () async {
    final files = await service.listSkillFiles(
      userId: 'skill_user',
      characterId: 'no-workspace-yet',
    );
    expect(files, isEmpty);
  });

  test('reports conflicts when a character with the same name exists',
      () async {
    final path = await writeSkillZip(name: 'skill.zip');
    await service.importFromFile(userId: 'skill_user', filePath: path);

    final conflicts = await service.detectConflicts(
      userId: 'skill_user',
      filePath: path,
    );

    expect(conflicts['has_conflict'], isTrue);
    expect(
      (conflicts['same_name_characters'] as List).single['name'],
      'elon-musk-perspective',
    );
  });
}
