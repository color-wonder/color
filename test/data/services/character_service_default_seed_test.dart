import 'dart:convert';
import 'dart:io';

import 'package:dart_agent_core/dart_agent_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/services/character_selection_service.dart';
import 'package:color/data/services/character_service.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/skill_character_import_service.dart';
import 'package:color/domain/models/default_character_visuals.dart';
import 'package:color/utils/user_storage.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await UserStorage.initL10n();
    tempRoot = await Directory.systemTemp.createTemp('color_char_seed_');
    await FileSystemService.init(tempRoot.path);
    await EventBusService.instance.connect();
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  test('default characters store examples and interest filters separately',
      () async {
    final userId = 'seed_user_${DateTime.now().microsecondsSinceEpoch}';
    final characters = await CharacterService.instance.getAllCharacters(userId);
    final auntie = characters.firstWhere((c) => c.id == '3');

    expect(auntie.persona, contains('## Voice'));
    expect(auntie.persona, isNot(contains('## Example Dialogue')));
    expect(auntie.persona, isNot(contains('## PKM Interest Filter')));
    expect(auntie.mesExample, isNotNull);
    expect(auntie.mesExample, isNotEmpty);
    expect(auntie.interestFilter, isNotNull);
    expect(auntie.interestFilter, isNotEmpty);
    expect(auntie.firstMessage, isNotNull);
    expect(auntie.postHistoryInstructions, isNotNull);

    final mentor = characters.firstWhere((c) => c.id == '2');
    final moonlight = characters.firstWhere((c) => c.id == '4');
    final counselor = characters.firstWhere((c) => c.id == 'counselor');
    final bestie = characters.firstWhere((c) => c.id == '5');
    for (final character in [mentor, auntie, moonlight, bestie, counselor]) {
      expect(
        character.avatar,
        DefaultCharacterVisuals.avatarAssetFor(character.id),
        reason: 'avatar for ${character.id}',
      );
      expect(
        character.chatBackground,
        DefaultCharacterVisuals.chatBackgroundAssetFor(character.id),
        reason: 'chat background for ${character.id}',
      );
    }
  });

  test('v4 seed migration upgrades legacy default visuals without overwriting custom media',
      () async {
    final userId = 'visual_mig_${DateTime.now().microsecondsSinceEpoch}';
    final charsPath = CharacterService.instance.getCharactersPath(userId);
    await Directory(charsPath).create(recursive: true);
    await File(p.join(charsPath, '.characters_seed_version'))
        .writeAsString('3');
    await File(p.join(charsPath, '2.yaml')).writeAsString(
      '''
name: 老领导
tags: [智慧]
persona: "custom persona"
avatar: "9"
enabled: true
''',
    );
    await File(p.join(charsPath, '4.yaml')).writeAsString(
      '''
name: 白月光
tags: [疏离]
persona: "custom persona"
avatar: "3"
enabled: true
''',
    );
    await File(p.join(charsPath, '3.yaml')).writeAsString(
      '''
name: 热心长辈
tags: [温暖]
persona: "custom persona"
avatar: "18"
enabled: true
''',
    );
    await File(p.join(charsPath, '5.yaml')).writeAsString(
      '''
name: 死党
tags: [死党]
persona: "custom persona"
avatar: "5"
enabled: true
''',
    );
    await File(p.join(charsPath, 'counselor.yaml')).writeAsString(
      '''
name: 心理咨询师
tags: [倾听]
persona: "custom persona"
avatar: "workspace/_u/_System/media/custom_avatar.png"
chat_background: "workspace/_u/_System/media/custom_bg.png"
enabled: true
''',
    );

    final mentor = await CharacterService.instance.getCharacter(userId, '2');
    final auntie = await CharacterService.instance.getCharacter(userId, '3');
    final moonlight = await CharacterService.instance.getCharacter(userId, '4');
    final bestie = await CharacterService.instance.getCharacter(userId, '5');
    final counselor =
        await CharacterService.instance.getCharacter(userId, 'counselor');

    for (final character in [mentor!, auntie!, moonlight!, bestie!]) {
      expect(
        character.avatar,
        DefaultCharacterVisuals.avatarAssetFor(character.id),
        reason: 'avatar for ${character.id}',
      );
      expect(
        character.chatBackground,
        DefaultCharacterVisuals.chatBackgroundAssetFor(character.id),
        reason: 'chat background for ${character.id}',
      );
    }
    expect(
      counselor!.avatar,
      p.join(tempRoot.path, 'workspace/_u/_System/media/custom_avatar.png'),
    );
    expect(
      counselor.chatBackground,
      p.join(tempRoot.path, 'workspace/_u/_System/media/custom_bg.png'),
    );
  });

  test('v5 migration deduplicates elon-musk-perspective, preserves chat history and switches to watercolor assets',
      () async {
    final userId = 'skill_dedup_${DateTime.now().microsecondsSinceEpoch}';
    final charsPath = CharacterService.instance.getCharactersPath(userId);
    await Directory(charsPath).create(recursive: true);
    await File(p.join(charsPath, '.characters_seed_version'))
        .writeAsString('4');
    for (final id in ['6', '7']) {
      await File(p.join(charsPath, '$id.yaml')).writeAsString(
        '''
name: elon-musk-perspective
tags: [技能角色]
persona: "first principles"
avatar: "skill-elon-musk-perspective"
enabled: true
''',
      );
      final messages = File(
        FileSystemService.instance
            .getCharacterConversationMessagesPath(userId, id),
      );
      await messages.parent.create(recursive: true);
      await messages.writeAsString(
        '${jsonEncode({
          'id': 1,
          'role': 'user',
          'content': [
            {'type': 'text', 'text': 'from $id'}
          ],
          'created_at': '2026-01-0${id}T10:00:00.000Z',
          'origin': 'conversation',
        })}\n',
      );
    }

    final characters =
        await CharacterService.instance.getAllCharacters(userId);
    final skillCharacters = characters
        .where((c) => c.name == 'elon-musk-perspective')
        .toList();

    expect(skillCharacters, hasLength(1));
    expect(
      skillCharacters.single.avatar,
      DefaultCharacterVisuals.avatarAssetForSkillName('elon-musk-perspective'),
    );
    expect(
      skillCharacters.single.chatBackground,
      DefaultCharacterVisuals.chatBackgroundAssetForSkillName(
        'elon-musk-perspective',
      ),
    );

    final survivorId = skillCharacters.single.id;
    final mergedFile = File(
      FileSystemService.instance
          .getCharacterConversationMessagesPath(userId, survivorId),
    );
    final history = (await mergedFile.readAsString())
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .map((line) => jsonDecode(line) as Map<String, dynamic>)
        .toList();
    expect(history, hasLength(2));
    expect(history.map((m) => m['id']).toList(), [1, 2]);
    expect(
      history.map((m) => (m['content'] as List).first['text']).toList(),
      containsAll(['from 6', 'from 7']),
    );
  });

  test('seed migration refreshes legacy default auntie persona', () async {
    final userId = 'migration_user_${DateTime.now().microsecondsSinceEpoch}';
    final charsPath = CharacterService.instance.getCharactersPath(userId);
    await Directory(charsPath).create(recursive: true);
    await File(p.join(charsPath, '.characters_seed_version'))
        .writeAsString('1');
    await File(p.join(charsPath, '3.yaml')).writeAsString(
      '''
name: 热心长辈
tags:
  - 温暖
  - 关怀
persona: "1. 说话热乎，充满生活气息，喜欢用'哎呀'、'乖'等亲昵词。"
avatar: "18"
enabled: true
''',
    );

    final character = await CharacterService.instance.getCharacter(userId, '3');

    expect(character, isNotNull);
    expect(character!.persona, isNot(contains("喜欢用'哎呀'")));
    expect(character.persona, contains('## Voice'));
    expect(character.mesExample, isNotNull);
    expect(character.interestFilter, isNotNull);
    expect(character.postHistoryInstructions, isNotNull);
  });

  test('resolves imported HEIC avatar paths when loading characters', () async {
    final userId = 'heic_user_${DateTime.now().microsecondsSinceEpoch}';
    final charsPath = CharacterService.instance.getCharactersPath(userId);
    await Directory(charsPath).create(recursive: true);
    const relativeAvatar = 'workspace/_heic_user/_System/media/avatar.heic';
    await File(p.join(charsPath, 'custom.yaml')).writeAsString(
      '''
name: Custom
tags: []
persona: ""
avatar: "$relativeAvatar"
enabled: true
''',
    );

    final character =
        await CharacterService.instance.getCharacter(userId, 'custom');

    expect(character, isNotNull);
    expect(character!.avatar, p.join(tempRoot.path, relativeAvatar));
  });

  test('deleting a character emits a character update event', () async {
    final userId = 'delete_user_${DateTime.now().microsecondsSinceEpoch}';
    await CharacterService.instance.getAllCharacters(userId);
    final messages = <CharacterUpdatedMessage>[];
    void handler(EventBusMessage message) {
      if (message is CharacterUpdatedMessage) messages.add(message);
    }

    EventBusService.instance.addHandler(
      EventBusMessageType.characterUpdated,
      handler,
    );
    addTearDown(() {
      EventBusService.instance.removeHandler(
        EventBusMessageType.characterUpdated,
        handler,
      );
    });

    expect(
      await CharacterService.instance.deleteCharacter(userId, '3'),
      isTrue,
    );
    await Future<void>.delayed(Duration.zero);

    expect(messages, hasLength(1));
    expect(messages.single.userId, userId);
    expect(messages.single.characterId, '3');
  });

  test('multi-character routing nudges multiple voices without forcing fill',
      () async {
    final userId = 'selection_user_${DateTime.now().microsecondsSinceEpoch}';
    final client = _CapturingTextClient('3');

    final selected = await CharacterSelectionService.selectMultipleCharacters(
      userId: userId,
      inputContent: '今天又没睡好，还被项目需求折腾得很烦。',
      factId: '2026/05/29.md#ts_1',
      client: client,
      modelConfig: ModelConfig(model: 'test-model'),
      maxCharacters: 5,
    );

    expect(selected, hasLength(1));
    expect(selected.first.id, '3');
    expect(client.lastPrompt, contains('优先挑选 2-5'));
    expect(
      client.lastPrompt,
      contains('不要默认只选最合适的一个角色'),
    );
  });

  test('new users get elon-musk-perspective preinstalled with skill workspace files',
      () async {
    final userId = 'preinstall_new_${DateTime.now().microsecondsSinceEpoch}';
    final characters = await CharacterService.instance.getAllCharacters(userId);
    final musk = characters
        .where((c) => c.name == DefaultCharacterVisuals.elonMuskPerspectiveName)
        .toList();

    expect(musk, hasLength(1));
    expect(musk.single.tags, contains(SkillCharacterImportService.skillTag));
    expect(
      musk.single.avatar,
      DefaultCharacterVisuals.avatarAssetForSkillName(
        DefaultCharacterVisuals.elonMuskPerspectiveName,
      ),
    );
    expect(
      musk.single.chatBackground,
      DefaultCharacterVisuals.chatBackgroundAssetForSkillName(
        DefaultCharacterVisuals.elonMuskPerspectiveName,
      ),
    );
    expect(musk.single.persona, contains('埃隆·马斯克 · 思维操作系统'));
    expect(
      musk.single.persona,
      contains('/World/skill/elon-musk-perspective/'),
    );

    final worldPath =
        FileSystemService.instance.getCharacterWorldPath(userId, musk.single.id);
    final skillRoot = p.join(worldPath, 'skill', 'elon-musk-perspective');
    expect(await File(p.join(skillRoot, 'SKILL.md')).exists(), isTrue);
    expect(await File(p.join(skillRoot, 'SKILL.md')).readAsString(),
        contains('埃隆·马斯克 · 思维操作系统'));
    expect(
      await File(p.join(skillRoot, 'references', 'casebook.md')).exists(),
      isTrue,
    );
    expect(
      await File(
        p.join(skillRoot, 'references', 'research', '06-timeline.md'),
      ).exists(),
      isTrue,
    );
    expect(await File(p.join(skillRoot, 'README.md')).exists(), isFalse);
    expect(await File(p.join(skillRoot, 'FIDELITY.md')).exists(), isFalse);
    expect(
      await File(
        p.join(
          FileSystemService.instance
              .getCharacterWorkspacePath(userId, musk.single.id),
          'Identity.md',
        ),
      ).exists(),
      isTrue,
    );

    final seedVersion = await File(
      p.join(CharacterService.instance.getCharactersPath(userId),
          '.characters_seed_version'),
    ).readAsString();
    expect(seedVersion.trim(), '8');

    final again = await CharacterService.instance.getAllCharacters(userId);
    expect(
      again.where((c) => c.name == DefaultCharacterVisuals.elonMuskPerspectiveName),
      hasLength(1),
    );
  });

  test('v6 migration preinstalls elon-musk-perspective for existing users and keeps manual copies',
      () async {
    final userId = 'preinstall_mig_${DateTime.now().microsecondsSinceEpoch}';
    final charsPath = CharacterService.instance.getCharactersPath(userId);
    await Directory(charsPath).create(recursive: true);
    await File(p.join(charsPath, '.characters_seed_version'))
        .writeAsString('5');
    await File(p.join(charsPath, '2.yaml')).writeAsString(
      '''
name: 老领导
tags: [智慧]
persona: "custom persona"
avatar: "9"
enabled: true
''',
    );

    final characters = await CharacterService.instance.getAllCharacters(userId);
    final musk = characters
        .where((c) => c.name == DefaultCharacterVisuals.elonMuskPerspectiveName)
        .toList();
    expect(musk, hasLength(1));
    expect(musk.single.id, isNot('2'));
    expect(
      await File(p.join(
        FileSystemService.instance.getCharacterWorldPath(userId, musk.single.id),
        'skill',
        'elon-musk-perspective',
        'SKILL.md',
      )).exists(),
      isTrue,
    );

    final seedVersion = await File(
      p.join(charsPath, '.characters_seed_version'),
    ).readAsString();
    expect(seedVersion.trim(), '8');

    // A user who already imported / customised the skill keeps their copy.
    final customUserId =
        'preinstall_custom_${DateTime.now().microsecondsSinceEpoch}';
    final customPath =
        CharacterService.instance.getCharactersPath(customUserId);
    await Directory(customPath).create(recursive: true);
    await File(p.join(customPath, '.characters_seed_version'))
        .writeAsString('5');
    await File(p.join(customPath, '2.yaml')).writeAsString(
      '''
name: 老领导
tags: [智慧]
persona: "custom persona"
avatar: "9"
enabled: true
''',
    );
    await File(p.join(customPath, '6.yaml')).writeAsString(
      '''
name: elon-musk-perspective
tags: [技能角色]
persona: "my custom musk persona"
avatar: "skill-elon-musk-perspective"
enabled: true
''',
    );

    final customCharacters =
        await CharacterService.instance.getAllCharacters(customUserId);
    final customMusk = customCharacters
        .where((c) => c.name == DefaultCharacterVisuals.elonMuskPerspectiveName)
        .toList();
    expect(customMusk, hasLength(1));
    expect(customMusk.single.id, '6');
    expect(customMusk.single.persona, 'my custom musk persona');
    expect(
      await File(p.join(customPath, '.characters_seed_version')).readAsString(),
      '8',
    );
  });

  test('new users get munger-perspective preinstalled as a default friend with skill workspace files',
      () async {
    final userId = 'preinstall_munger_${DateTime.now().microsecondsSinceEpoch}';
    final characters = await CharacterService.instance.getAllCharacters(userId);
    final munger = characters
        .where((c) => c.name == DefaultCharacterVisuals.mungerPerspectiveName)
        .toList();

    expect(munger, hasLength(1));
    final character = munger.single;
    expect(character.tags, contains(SkillCharacterImportService.skillTag));
    expect(character.enabled, isTrue);
    expect(
      character.avatar,
      DefaultCharacterVisuals.avatarAssetForSkillName(
        DefaultCharacterVisuals.mungerPerspectiveName,
      ),
    );
    expect(
      character.chatBackground,
      DefaultCharacterVisuals.chatBackgroundAssetForSkillName(
        DefaultCharacterVisuals.mungerPerspectiveName,
      ),
    );
    expect(character.persona, contains('查理·芒格 · 思维操作系统'));
    expect(
      character.persona,
      contains('/World/skill/munger-perspective/'),
    );

    final worldPath =
        FileSystemService.instance.getCharacterWorldPath(userId, character.id);
    final skillRoot = p.join(worldPath, 'skill', 'munger-perspective');
    expect(await File(p.join(skillRoot, 'SKILL.md')).exists(), isTrue);
    expect(await File(p.join(skillRoot, 'SKILL.md')).readAsString(),
        contains('查理·芒格 · 思维操作系统'));
    expect(
      await File(p.join(skillRoot, 'references', 'casebook.md')).exists(),
      isTrue,
    );
    expect(
      await File(p.join(skillRoot, 'references', 'voice.md')).exists(),
      isTrue,
    );
    expect(
      await File(
        p.join(skillRoot, 'references', 'research', '06-timeline.md'),
      ).exists(),
      isTrue,
    );
    expect(await File(p.join(skillRoot, 'README.md')).exists(), isFalse);
    expect(await File(p.join(skillRoot, 'FIDELITY.md')).exists(), isFalse);
    expect(
      await File(
        p.join(
          FileSystemService.instance
              .getCharacterWorkspacePath(userId, character.id),
          'Identity.md',
        ),
      ).exists(),
      isTrue,
    );

    final seedVersion = await File(
      p.join(CharacterService.instance.getCharactersPath(userId),
          '.characters_seed_version'),
    ).readAsString();
    expect(seedVersion.trim(), '8');

    final again = await CharacterService.instance.getAllCharacters(userId);
    expect(
      again.where(
          (c) => c.name == DefaultCharacterVisuals.mungerPerspectiveName),
      hasLength(1),
    );
  });

  test('v7 migration preinstalls munger-perspective for existing users and keeps manual copies',
      () async {
    final userId =
        'preinstall_munger_mig_${DateTime.now().microsecondsSinceEpoch}';
    final charsPath = CharacterService.instance.getCharactersPath(userId);
    await Directory(charsPath).create(recursive: true);
    await File(p.join(charsPath, '.characters_seed_version'))
        .writeAsString('6');
    await File(p.join(charsPath, '2.yaml')).writeAsString(
      '''
name: 老领导
tags: [智慧]
persona: "custom persona"
avatar: "9"
enabled: true
''',
    );

    final characters =
        await CharacterService.instance.getAllCharacters(userId);
    final munger = characters
        .where((c) => c.name == DefaultCharacterVisuals.mungerPerspectiveName)
        .toList();
    expect(munger, hasLength(1));
    expect(munger.single.id, isNot('2'));
    expect(
      await File(p.join(
        FileSystemService.instance
            .getCharacterWorldPath(userId, munger.single.id),
        'skill',
        'munger-perspective',
        'SKILL.md',
      )).exists(),
      isTrue,
    );

    final seedVersion = await File(
      p.join(charsPath, '.characters_seed_version'),
    ).readAsString();
    expect(seedVersion.trim(), '8');

    // A user who already imported / customised the skill keeps their copy.
    final customUserId =
        'preinstall_munger_custom_${DateTime.now().microsecondsSinceEpoch}';
    final customPath =
        CharacterService.instance.getCharactersPath(customUserId);
    await Directory(customPath).create(recursive: true);
    await File(p.join(customPath, '.characters_seed_version'))
        .writeAsString('6');
    await File(p.join(customPath, '2.yaml')).writeAsString(
      '''
name: 老领导
tags: [智慧]
persona: "custom persona"
avatar: "9"
enabled: true
''',
    );
    await File(p.join(customPath, '6.yaml')).writeAsString(
      '''
name: munger-perspective
tags: [技能角色]
persona: "my custom munger persona"
avatar: "skill-munger-perspective"
enabled: true
''',
    );

    final customCharacters =
        await CharacterService.instance.getAllCharacters(customUserId);
    final customMunger = customCharacters
        .where((c) => c.name == DefaultCharacterVisuals.mungerPerspectiveName)
        .toList();
    expect(customMunger, hasLength(1));
    expect(customMunger.single.id, '6');
    expect(customMunger.single.persona, 'my custom munger persona');
    expect(
      await File(p.join(customPath, '.characters_seed_version')).readAsString(),
      '8',
    );
  });

  test('v8 migration strips disclaimer from preinstalled munger persona and skill file',
      () async {
    final userId =
        'preinstall_v8_refresh_${DateTime.now().microsecondsSinceEpoch}';
    final charsPath = CharacterService.instance.getCharactersPath(userId);
    await Directory(charsPath).create(recursive: true);
    await File(p.join(charsPath, '.characters_seed_version'))
        .writeAsString('7');
    await File(p.join(charsPath, '7.yaml')).writeAsString(
      '''
name: ${DefaultCharacterVisuals.mungerPerspectiveName}
tags: [投资]
persona: "整段对话只在第一次开口前说一句：下面是按查理·芒格公开的言行提炼出来的视角，不是他本人。"
avatar: "9"
enabled: true
''',
    );

    final characters =
        await CharacterService.instance.getAllCharacters(userId);
    final munger = characters.firstWhere(
      (c) => c.name == DefaultCharacterVisuals.mungerPerspectiveName,
    );
    expect(munger.persona, isNot(contains('不是他本人')));
    expect(munger.persona, contains('我就是查理·芒格'));
  });
}

class _CapturingTextClient extends LLMClient {
  _CapturingTextClient(this.text);

  final String text;
  String lastPrompt = '';

  @override
  Future<ModelMessage> generate(
    List<LLMMessage> messages, {
    List<Tool>? tools,
    ToolChoice? toolChoice,
    required ModelConfig modelConfig,
    bool? jsonOutput,
    CancelToken? cancelToken,
  }) async {
    lastPrompt = messages
        .whereType<UserMessage>()
        .expand((message) => message.contents)
        .whereType<TextPart>()
        .map((part) => part.text)
        .join('\n');
    return ModelMessage(model: modelConfig.model, textOutput: text);
  }

  @override
  Future<Stream<StreamingMessage>> stream(
    List<LLMMessage> messages, {
    List<Tool>? tools,
    ToolChoice? toolChoice,
    required ModelConfig modelConfig,
    bool? jsonOutput,
    CancelToken? cancelToken,
  }) {
    throw UnimplementedError();
  }
}
