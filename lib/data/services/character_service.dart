import 'dart:convert';
import 'dart:io';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';
import 'package:color/domain/models/character_model.dart';
import 'package:color/domain/models/default_character_visuals.dart';
import 'package:color/data/services/avatar_media_service.dart';
import 'package:color/data/services/character_workspace_service.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/data/services/persona_chat_conversation_storage.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/skill_character_import_service.dart';
import 'package:color/utils/user_storage.dart';

import 'package:color/utils/logger.dart';

class CharacterService {
  static final CharacterService _instance = CharacterService._();
  static CharacterService get instance => _instance;

  /// Bump this whenever new default characters need to be seeded to existing users.
  /// New users get all characters from l10n.defaultCharacters at once.
  static const int _currentSeedVersion = 8;
  static const String _seedVersionFile = '.characters_seed_version';

  /// Migrations: version -> list of character IDs to seed for existing users.
  /// Existing default characters are refreshed only when they still match
  /// known legacy seed text, so user-created characters are left alone.
  static const Map<int, List<String>> _migrations = {
    1: ['counselor'],
  };

  static const Map<String, List<String>> _legacyDefaultPersonaMarkers = {
    '2': ['智慧认可者', 'Wise Validator'],
    '3': ["喜欢用'哎呀'", 'unconditionally caring elder'],
    '4': ['求而不得', 'distant moonlight'],
    '5': ['帮亲不帮理', 'ride-or-die bestie'],
    'counselor': ['心理咨询师型陪伴者', 'psychological counselor-style companion'],
  };

  final Logger _logger = getLogger('CharacterService');
  FileSystemService get _fileSystem => FileSystemService.instance;

  CharacterService._();

  /// Resolve relative media paths (avatar, chatBackground) to absolute.
  /// Absolute paths (legacy) and DiceBear seeds are returned as-is.
  CharacterModel _resolveMediaPaths(CharacterModel character) {
    final avatar = character.avatar;
    final bg = character.chatBackground;
    var resolved = character;
    if (avatar != null && avatar.isNotEmpty && isRelativeAvatarPath(avatar)) {
      final absolute = AvatarMediaService.resolveAvatarPath(
        avatar,
        fileSystemService: _fileSystem,
      );
      resolved = resolved.copyWith(avatar: absolute);
    }
    if (bg != null && bg.isNotEmpty && _isRelativeMediaPath(bg)) {
      final absolute = AvatarMediaService.resolveAvatarPath(
        bg,
        fileSystemService: _fileSystem,
      );
      resolved = resolved.copyWith(chatBackground: absolute);
    }
    return resolved;
  }

  /// Returns true if the path looks like a relative file path (image/media).
  static bool _isRelativeMediaPath(String path) {
    return AvatarMediaService.isRelativeImagePath(path);
  }

  /// Returns true if the avatar value looks like a relative file path
  /// (not a DiceBear seed, not already absolute).
  static bool isRelativeAvatarPath(String avatar) {
    return AvatarMediaService.isRelativeImagePath(avatar);
  }

  /// Get the Characters directory path for a user
  String getCharactersPath(String userId) {
    return p.join(_fileSystem.getWorkspacePath(userId), 'Characters');
  }

  /// Ensure Characters directory exists and create default characters if empty
  Future<String> _ensureCharactersDirectory(String userId) async {
    final charsPath = getCharactersPath(userId);
    final dir = Directory(charsPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    // Check if empty (ignore hidden files)
    final entities = await dir.list().toList();
    final visibleFiles = entities.where((e) {
      final name = p.basename(e.path);
      return !name.startsWith('.') && name.endsWith('.yaml');
    }).toList();

    if (visibleFiles.isEmpty) {
      await _createDefaultCharacters(userId, charsPath);
      await _seedPreinstalledSkillCharacters(userId, charsPath);
      await _writeSeedVersion(charsPath, _currentSeedVersion);
    } else {
      await _runMigrations(userId, charsPath);
    }

    return charsPath;
  }

  /// Create default characters
  Future<void> _createDefaultCharacters(String userId, String charsPath) async {
    final defaultCharacters = UserStorage.l10n.defaultCharacters;

    for (var charData in defaultCharacters) {
      final charId = charData['id'] as String;
      await _seedCharacterFromData(userId, charsPath, charId, charData);
    }
  }

  /// Build merged persona string from character data map.
  String _buildPersona(Map<String, dynamic> charData) {
    var persona = charData['persona'] as String;
    if (charData.containsKey('style_guide')) {
      persona += "\n\n## Voice\n${charData['style_guide']}";
    }
    return persona;
  }

  Map<String, dynamic> _buildDefaultCharacterYaml(
    Map<String, dynamic> charData,
  ) {
    final charId = charData['id']?.toString();
    final visual = DefaultCharacterVisuals.forId(charId);
    final avatar = visual?.avatarAsset ?? charData['avatar'];
    final chatBackground =
        visual?.chatBackgroundAsset ?? charData['chat_background'];
    return {
      "name": charData['name'],
      "tags": charData['tags'],
      "persona": _buildPersona(charData),
      "avatar": avatar,
      "enabled": true,
      if (charData['pkm_interest_filter'] != null)
        "interest_filter": charData['pkm_interest_filter'],
      if (charData['first_message'] != null)
        "first_message": charData['first_message'],
      if (charData['post_history_instructions'] != null)
        "post_history_instructions": charData['post_history_instructions'],
      if (charData['example_dialogue'] != null)
        "mes_example": charData['example_dialogue'],
      if (chatBackground != null) "chat_background": chatBackground,
    };
  }

  /// Seed a single character from its data map. Skips if file already exists.
  Future<void> _seedCharacterFromData(
    String userId,
    String charsPath,
    String charId,
    Map<String, dynamic> charData,
  ) async {
    final charFile = p.join(charsPath, '$charId.yaml');
    if (await File(charFile).exists()) return;

    final charDict = _buildDefaultCharacterYaml(charData);

    try {
      await _fileSystem.writeYamlFile(charFile, charDict);
      _logger.info("Created default character $charId for user $userId");
    } catch (e) {
      _logger.severe("Failed to create character $charId for user $userId: $e");
    }
  }

  /// Seed a single character by ID if it doesn't exist. Looks up data from l10n defaults.
  Future<void> _seedCharacterById(
    String userId,
    String charsPath,
    String charId,
  ) async {
    final allDefaults = UserStorage.l10n.defaultCharacters;
    final charData = allDefaults.cast<Map<String, dynamic>?>().firstWhere(
          (c) => c!['id'] == charId,
          orElse: () => null,
        );
    if (charData == null) return;
    await _seedCharacterFromData(userId, charsPath, charId, charData);
  }

  /// Read the current seed version (0 if file doesn't exist).
  Future<int> _readSeedVersion(String charsPath) async {
    final file = File(p.join(charsPath, _seedVersionFile));
    if (!await file.exists()) return 0;
    try {
      return int.parse((await file.readAsString()).trim());
    } catch (_) {
      return 0;
    }
  }

  /// Write the seed version marker.
  Future<void> _writeSeedVersion(String charsPath, int version) async {
    try {
      final file = File(p.join(charsPath, _seedVersionFile));
      await file.writeAsString(version.toString());
    } catch (e) {
      _logger.warning('Failed to write seed version: $e');
    }
  }

  /// Run all pending migrations from current version to [_currentSeedVersion].
  Future<void> _runMigrations(String userId, String charsPath) async {
    final currentVersion = await _readSeedVersion(charsPath);
    if (currentVersion >= _currentSeedVersion) return;

    for (int v = currentVersion + 1; v <= _currentSeedVersion; v++) {
      final charIds = _migrations[v];
      if (charIds != null) {
        for (final charId in charIds) {
          await _seedCharacterById(userId, charsPath, charId);
        }
      }
      if (v == 2 || v == 3) {
        await _refreshLegacyDefaultCharacters(userId, charsPath);
      }
      if (v == 4) {
        await _refreshLegacyDefaultVisuals(userId, charsPath);
      }
      if (v == 5) {
        await _migrateSkillCharacterVisuals(userId, charsPath);
      }
      if (v == 6 || v == 7) {
        await _seedPreinstalledSkillCharacters(userId, charsPath);
      }
      if (v == 8) {
        await _refreshPreinstalledSkillPersonas(userId, charsPath);
      }
    }

    await _writeSeedVersion(charsPath, _currentSeedVersion);
  }

  /// Seeds bundled skill characters (e.g. `elon-musk-perspective`,
  /// `munger-perspective`) into the user's Characters directory. Skips any
  /// skill whose character already exists so user-edited or previously
  /// imported copies are left untouched.
  Future<void> _seedPreinstalledSkillCharacters(
    String userId,
    String charsPath,
  ) async {
    final importService = SkillCharacterImportService.instance;
    for (final entry in SkillCharacterImportService.preinstalledSkillAssets.entries) {
      final normalizedName = entry.key.trim().toLowerCase();
      try {
        final existing =
            await _loadCharactersByName(userId, charsPath, normalizedName);
        if (existing.isNotEmpty) continue;

        final bundle =
            await importService.readPreinstalledBundle(assetPath: entry.value);
        final characterData = importService.buildCharacterData(bundle);
        final nextId = await _readNextId(charsPath);
        final newId = nextId.toString();
        await _writeNextId(charsPath, nextId + 1);

        final charDict = _buildCharacterYaml(characterData);
        await _fileSystem
            .writeYamlFile(p.join(charsPath, '$newId.yaml'), charDict);
        charDict['id'] = newId;
        final character = _resolveMediaPaths(CharacterModel.fromJson(charDict));

        await CharacterWorkspaceService.instance
            .ensureInitialized(userId, character);
        await importService.writeSkillFiles(
          userId: userId,
          characterId: newId,
          bundle: bundle,
        );
        AvatarMediaService.precacheDiceBearAvatar(
          charDict['avatar'] as String?,
        );
        EventBusService.instance.emitEvent(
          CharacterUpdatedMessage(userId: userId, characterId: newId),
        );
        _logger.info(
          'Seeded preinstalled skill character $newId (${bundle.name}) for user $userId',
        );
      } catch (e) {
        _logger.warning(
          'Failed to seed preinstalled skill character ${entry.key} for user $userId: $e',
        );
      }
    }
  }

  /// Refreshes persona text and bundled skill files for already-seeded
  /// preinstalled skill characters (preserving user-customized avatars,
  /// backgrounds, enabled state, and chat history).
  Future<void> _refreshPreinstalledSkillPersonas(
    String userId,
    String charsPath,
  ) async {
    final importService = SkillCharacterImportService.instance;
    for (final entry
        in SkillCharacterImportService.preinstalledSkillAssets.entries) {
      final normalizedName = entry.key.trim().toLowerCase();
      try {
        final existing =
            await _loadCharactersByName(userId, charsPath, normalizedName);
        if (existing.isEmpty) continue;

        final bundle =
            await importService.readPreinstalledBundle(assetPath: entry.value);
        final refreshedData = importService.buildCharacterData(bundle);
        final refreshedPersona = refreshedData['persona'] as String?;

        for (final entryChar in existing) {
          final charFile = File(p.join(charsPath, '${entryChar.id}.yaml'));
          var shouldRefresh = false;
          if (refreshedPersona != null && await charFile.exists()) {
            final doc = loadYaml(await charFile.readAsString());
            final data = jsonDecode(jsonEncode(doc)) as Map<String, dynamic>;
            final oldPersona = data['persona']?.toString() ?? '';
            if (oldPersona.contains('不是他本人') ||
                oldPersona.contains('提炼出来的视角') ||
                oldPersona.contains('不用扮演了')) {
              data['persona'] = refreshedPersona;
              await _fileSystem.writeYamlFile(charFile.path, data);
              shouldRefresh = true;
            }
          }
          if (!shouldRefresh) continue;
          await importService.writeSkillFiles(
            userId: userId,
            characterId: entryChar.id,
            bundle: bundle,
          );
          EventBusService.instance.emitEvent(
            CharacterUpdatedMessage(userId: userId, characterId: entryChar.id),
          );
          _logger.info(
            'Refreshed preinstalled skill persona for ${entryChar.id} '
            '(${bundle.name}) for user $userId',
          );
        }
      } catch (e) {
        _logger.warning(
          'Failed to refresh preinstalled skill persona ${entry.key} for user $userId: $e',
        );
      }
    }
  }

  /// Deduplicates imported skill characters (notably repeated imports of
  /// `elon-musk-perspective`), merges their chat history into the survivor,
  /// and switches known skill characters from DiceBear line-art avatars to the
  /// bundled watercolor illustrations.
  Future<void> _migrateSkillCharacterVisuals(
    String userId,
    String charsPath,
  ) async {
    for (final name in DefaultCharacterVisuals.skillVisualsByName.keys) {
      await mergeDuplicateSkillCharacters(userId, name, charsPath: charsPath);
      final visual = DefaultCharacterVisuals.forSkillName(name)!;
      final entries = await _loadCharactersByName(userId, charsPath, name);
      for (final entry in entries) {
        final charFile = File(p.join(charsPath, '${entry.id}.yaml'));
        try {
          final doc = loadYaml(await charFile.readAsString());
          final data = jsonDecode(jsonEncode(doc)) as Map<String, dynamic>;
          var changed = false;

          final currentAvatar = data['avatar']?.toString().trim() ?? '';
          final isCustomAvatar = currentAvatar.isNotEmpty &&
              AvatarMediaService.isImageAvatar(currentAvatar) &&
              !AvatarMediaService.isBundledAssetPath(currentAvatar);
          if (visual.avatarAsset != null && !isCustomAvatar) {
            data['avatar'] = visual.avatarAsset;
            changed = true;
          }

          final currentBg = data['chat_background']?.toString().trim() ?? '';
          final isCustomBg = currentBg.isNotEmpty &&
              _isRelativeMediaPath(currentBg);
          if (visual.chatBackgroundAsset != null && !isCustomBg) {
            data['chat_background'] = visual.chatBackgroundAsset;
            changed = true;
          }

          if (!changed) continue;
          await _fileSystem.writeYamlFile(charFile.path, data);
          EventBusService.instance.emitEvent(
            CharacterUpdatedMessage(userId: userId, characterId: entry.id),
          );
          _logger.info(
            'Updated bundled watercolor visuals for skill character ${entry.id} (user $userId)',
          );
        } catch (e) {
          _logger.warning(
            'Failed to update visuals for skill character ${entry.id} (user $userId): $e',
          );
        }
      }
    }
  }

  Future<List<CharacterModel>> _loadCharactersByName(
    String userId,
    String charsPath,
    String normalizedName,
  ) async {
    final results = <CharacterModel>[];
    final dir = Directory(charsPath);
    if (!await dir.exists()) return results;
    await for (final entity in dir.list()) {
      if (entity is! File ||
          !entity.path.endsWith('.yaml') ||
          p.basename(entity.path).startsWith('.')) {
        continue;
      }
      try {
        final doc = loadYaml(await entity.readAsString());
        final data = jsonDecode(jsonEncode(doc));
        if (data is! Map<String, dynamic>) continue;
        final name = data['name']?.toString().trim().toLowerCase() ?? '';
        if (name != normalizedName) continue;
        final isKnownSkill =
            DefaultCharacterVisuals.forSkillName(normalizedName) != null;
        final tags = data['tags'];
        final isTaggedSkill =
            tags is List && tags.contains('技能角色');
        if (!isKnownSkill && !isTaggedSkill) continue;
        final id = p.basenameWithoutExtension(entity.path);
        results.add(_resolveMediaPaths(CharacterModel.fromJson({
          ...data,
          'id': id,
        })));
      } catch (e) {
        _logger.warning('Failed to read character ${entity.path}: $e');
      }
    }
    results.sort((a, b) => a.id.compareTo(b.id));
    return results;
  }

  /// Merges duplicate skill characters with the same name into one entry,
  /// preserving chat history (chronologically renumbered) and skill workspace
  /// files. Returns the surviving character ID, or null when nothing to merge.
  Future<String?> mergeDuplicateSkillCharacters(
    String userId,
    String normalizedName, {
    String? charsPath,
  }) async {
    final path = charsPath ?? await _ensureCharactersDirectory(userId);
    final key = normalizedName.trim().toLowerCase();
    final matches = await _loadCharactersByName(userId, path, key);
    if (matches.length < 2) return matches.isEmpty ? null : matches.first.id;

    Future<int> messageCount(String id) async {
      final messages = File(
        _fileSystem.getCharacterConversationMessagesPath(userId, id),
      );
      if (!await messages.exists()) return 0;
      final lines = (await messages.readAsString()).split('\n');
      return lines.where((line) => line.trim().isNotEmpty).length;
    }

    final counts = <String, int>{
      for (final character in matches) character.id: await messageCount(character.id),
    };
    final sorted = [...matches]
      ..sort((a, b) {
        final byHistory = (counts[b.id] ?? 0).compareTo(counts[a.id] ?? 0);
        return byHistory != 0 ? byHistory : a.id.compareTo(b.id);
      });
    final survivor = sorted.first;
    final duplicates = matches
        .where((character) => character.id != survivor.id)
        .map((character) => character.id)
        .toList();

    await _mergeCharacterChatHistory(userId, survivor.id, duplicates);
    for (final duplicateId in duplicates) {
      await _copyMissingSkillFiles(userId, duplicateId, survivor.id);
      final duplicateFile = File(p.join(path, '$duplicateId.yaml'));
      if (await duplicateFile.exists()) {
        await duplicateFile.delete();
      }
      EventBusService.instance.emitEvent(
        CharacterUpdatedMessage(userId: userId, characterId: duplicateId),
      );
      _logger.info(
        'Merged duplicate skill character $duplicateId into ${survivor.id} (user $userId)',
      );
    }
    EventBusService.instance.emitEvent(
      CharacterUpdatedMessage(userId: userId, characterId: survivor.id),
    );
    return survivor.id;
  }

  Future<void> _mergeCharacterChatHistory(
    String userId,
    String survivorId,
    List<String> duplicateIds,
  ) async {
    final entries = <Map<String, dynamic>>[];
    for (final id in [survivorId, ...duplicateIds]) {
      final messages = File(
        _fileSystem.getCharacterConversationMessagesPath(userId, id),
      );
      if (!await messages.exists()) continue;
      try {
        for (final line in (await messages.readAsString()).split('\n')) {
          final trimmed = line.trim();
          if (trimmed.isEmpty) continue;
          final decoded = jsonDecode(trimmed);
          if (decoded is Map<String, dynamic>) entries.add(decoded);
        }
      } catch (e) {
        _logger.warning('Failed to read chat history for $id: $e');
      }
    }
    if (entries.isEmpty) return;

    int sortId(Map<String, dynamic> entry) {
      final value = entry['id'];
      return value is num ? value.toInt() : 0;
    }

    DateTime sortTime(Map<String, dynamic> entry) =>
        DateTime.tryParse(entry['created_at']?.toString() ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0);

    entries.sort((a, b) {
      final byTime = sortTime(a).compareTo(sortTime(b));
      return byTime != 0 ? byTime : sortId(a).compareTo(sortId(b));
    });

    var nextId = 1;
    final merged = entries.map((entry) {
      return {...entry, 'id': nextId++};
    }).toList();
    final lastId = nextId - 1;
    final target = File(
      _fileSystem.getCharacterConversationMessagesPath(userId, survivorId),
    );
    await target.parent.create(recursive: true);
    final content = '${merged.map(jsonEncode).join('\n')}\n';
    await target.writeAsString(content, flush: true);

    // Write a minimal metadata file with all merged history marked read; the
    // conversation storage recomputes summary counts from the journal on read.
    final metadataFile = File(
      _fileSystem.getCharacterConversationMetadataPath(userId, survivorId),
    );
    await metadataFile.writeAsString(
      jsonEncode({
        'schema_version': PersonaChatConversationStorage.schemaVersion,
        'generation': 1,
        'next_message_id': nextId,
        'read_through_message_id': lastId,
        'agent_processed_through_user_message_id': lastId,
      }),
      flush: true,
    );
  }

  Future<void> _copyMissingSkillFiles(
    String userId,
    String sourceId,
    String survivorId,
  ) async {
    final sourceSkill = Directory(
      p.join(_fileSystem.getCharacterWorldPath(userId, sourceId), 'skill'),
    );
    if (!await sourceSkill.exists()) return;
    final targetSkill = Directory(
      p.join(_fileSystem.getCharacterWorldPath(userId, survivorId), 'skill'),
    );
    await for (final entity in sourceSkill.list(recursive: true)) {
      if (entity is! File) continue;
      final relative = p.relative(entity.path, from: sourceSkill.path);
      final target = File(p.join(targetSkill.path, relative));
      if (await target.exists()) continue;
      await target.parent.create(recursive: true);
      await target.writeAsBytes(await entity.readAsBytes(), flush: true);
    }
  }

  Future<void> _refreshLegacyDefaultVisuals(
    String userId,
    String charsPath,
  ) async {
    for (final spec in DefaultCharacterVisuals.byId.values) {
      if (spec.avatarAsset == null && spec.chatBackgroundAsset == null) {
        continue;
      }
      final charFile = File(p.join(charsPath, '${spec.id}.yaml'));
      if (!await charFile.exists()) continue;

      try {
        final content = await charFile.readAsString();
        final doc = loadYaml(content);
        final charData = jsonDecode(jsonEncode(doc)) as Map<String, dynamic>;
        var changed = false;

        final currentAvatar = charData['avatar']?.toString().trim() ?? '';
        if (spec.avatarAsset != null &&
            (currentAvatar.isEmpty ||
                currentAvatar == spec.legacyAvatarSeed)) {
          charData['avatar'] = spec.avatarAsset;
          changed = true;
        }

        final currentBg = charData['chat_background']?.toString().trim() ?? '';
        if (spec.chatBackgroundAsset != null && currentBg.isEmpty) {
          charData['chat_background'] = spec.chatBackgroundAsset;
          changed = true;
        }

        if (!changed) continue;
        await _fileSystem.writeYamlFile(charFile.path, charData);
        _logger.info(
          'Updated default visual assets for character ${spec.id} (user $userId)',
        );
      } catch (e) {
        _logger.warning(
          'Failed to update default visuals for ${spec.id} (user $userId): $e',
        );
      }
    }
  }

  Future<void> _refreshLegacyDefaultCharacters(
    String userId,
    String charsPath,
  ) async {
    final defaultsById = {
      for (final data in UserStorage.l10n.defaultCharacters)
        data['id'] as String: data,
    };

    for (final entry in _legacyDefaultPersonaMarkers.entries) {
      final defaultData = defaultsById[entry.key];
      if (defaultData == null) continue;

      final charFile = File(p.join(charsPath, '${entry.key}.yaml'));
      if (!await charFile.exists()) continue;

      try {
        final content = await charFile.readAsString();
        final doc = loadYaml(content);
        final charData = jsonDecode(jsonEncode(doc)) as Map<String, dynamic>;
        final persona = charData['persona']?.toString() ?? '';
        final looksLikeOldDefault = entry.value.any(
          (marker) => persona.contains(marker),
        );
        if (!looksLikeOldDefault) continue;

        final refreshed = _buildDefaultCharacterYaml(defaultData);
        refreshed['enabled'] = charData['enabled'] ?? true;
        if (charData.containsKey('is_primary_companion')) {
          refreshed['is_primary_companion'] = charData['is_primary_companion'];
        }
        if (charData['chat_background'] != null) {
          refreshed['chat_background'] = charData['chat_background'];
        }

        await _fileSystem.writeYamlFile(charFile.path, refreshed);
        _logger.info(
          'Refreshed legacy default character ${entry.key} for user $userId',
        );
      } catch (e) {
        _logger.warning(
          'Failed to refresh default character ${entry.key} for user $userId: $e',
        );
      }
    }
  }

  /// Get all characters for a user
  Future<List<CharacterModel>> getAllCharacters(String userId) async {
    final charsPath = await _ensureCharactersDirectory(userId);
    final dir = Directory(charsPath);
    final characters = <CharacterModel>[];

    await for (final entity in dir.list()) {
      if (entity is File &&
          !p.basename(entity.path).startsWith('.') &&
          entity.path.endsWith('.yaml')) {
        try {
          final content = await entity.readAsString();
          final doc = loadYaml(content);
          final data = jsonDecode(jsonEncode(doc)); // Convert YamlMap to Map
          final charId = p.basenameWithoutExtension(entity.path);

          // Use CharacterModel.fromJson but handle id separately as it's not in the file sometimes or is filename
          // CharacterModel expects 'id' in json.
          data['id'] = charId;

          final character = CharacterModel.fromJson(data);
          characters.add(_resolveMediaPaths(character));
        } catch (e) {
          _logger.warning("Failed to load character from ${entity.path}: $e");
        }
      }
    }

    // Sort by ID to be consistent
    characters.sort((a, b) => a.id.compareTo(b.id));
    return characters;
  }

  /// Get specific character
  Future<CharacterModel?> getCharacter(
    String userId,
    String characterId, {
    bool returnPlaceholder = true,
  }) async {
    if (characterId == "0") {
      return CharacterModel(
        id: "0",
        name: "color",
        tags: [],
        persona: "",
        enabled: true,
      );
    }

    final charsPath = await _ensureCharactersDirectory(userId);
    var charFile = File(p.join(charsPath, '$characterId.yaml'));
    if (!await charFile.exists()) {
      _logger.warning("Character $characterId not found for user $userId");
      if (returnPlaceholder) {
        return CharacterModel(
          id: characterId,
          name: "[Deleted character]",
          tags: [],
          persona: "This character has been deleted",
          enabled: false,
          avatar: null,
        );
      }
      return null;
    }

    try {
      final content = await charFile.readAsString();
      final doc = loadYaml(content);
      final data = jsonDecode(jsonEncode(doc));
      data['id'] = characterId;

      final character = CharacterModel.fromJson(data);
      return _resolveMediaPaths(character);
    } catch (e) {
      _logger.severe("Failed to load character $characterId: $e");
      return null;
    }
  }

  /// Path to the file that tracks the next available numeric character ID.
  /// This prevents ID reuse after character deletion.
  static const String _nextIdFile = '.next_id';

  /// Read the next available ID from the tracker file.
  /// If the file doesn't exist, scans existing files to bootstrap.
  Future<int> _readNextId(String charsPath) async {
    final file = File(p.join(charsPath, _nextIdFile));
    if (await file.exists()) {
      try {
        return int.parse((await file.readAsString()).trim());
      } catch (_) {
        // Corrupted file — fall through to bootstrap
      }
    }

    // Bootstrap: scan existing numeric IDs and pick max + 1
    final dir = Directory(charsPath);
    int maxId = 0;
    await for (final entity in dir.list()) {
      if (entity is File && !p.basename(entity.path).startsWith('.')) {
        final name = p.basenameWithoutExtension(entity.path);
        final parsed = int.tryParse(name);
        if (parsed != null && parsed > maxId) {
          maxId = parsed;
        }
      }
    }
    final nextId = maxId + 1;
    await _writeNextId(charsPath, nextId);
    return nextId;
  }

  /// Persist the next available ID.
  Future<void> _writeNextId(String charsPath, int nextId) async {
    final file = File(p.join(charsPath, _nextIdFile));
    await file.writeAsString(nextId.toString());
  }

  /// Create new character
  Future<CharacterModel> createCharacter({
    required String userId,
    required Map<String, dynamic> characterData,
  }) async {
    final charsPath = await _ensureCharactersDirectory(userId);

    // Generate new ID using monotonically increasing counter (never reuses deleted IDs)
    final nextId = await _readNextId(charsPath);
    final newId = nextId.toString();
    await _writeNextId(charsPath, nextId + 1);

    final charFile = p.join(charsPath, '$newId.yaml');
    final charDict = _buildCharacterYaml(characterData);

    try {
      await _fileSystem.writeYamlFile(charFile, charDict);
      _logger.info("Created character $newId for user $userId");

      charDict['id'] = newId;
      AvatarMediaService.precacheDiceBearAvatar(charDict['avatar'] as String?);
      EventBusService.instance.emitEvent(
        CharacterUpdatedMessage(userId: userId, characterId: newId),
      );
      return _resolveMediaPaths(CharacterModel.fromJson(charDict));
    } catch (e) {
      _logger.severe("Failed to create character for user $userId: $e");
      rethrow;
    }
  }

  /// Serializable YAML fields for a character created from [characterData].
  Map<String, dynamic> _buildCharacterYaml(
    Map<String, dynamic> characterData,
  ) {
    return {
      "name": characterData['name'] ?? "",
      "tags": characterData['tags'] ?? [],
      "persona": characterData['persona'] ?? "",
      "avatar": characterData['avatar'],
      "enabled": characterData['enabled'] ?? true,
      "memory": characterData['memory'] ?? [],
      if (characterData['interest_filter'] != null)
        "interest_filter": characterData['interest_filter'],
      if (characterData['first_message'] != null)
        "first_message": characterData['first_message'],
      if (characterData['system_prompt_override'] != null)
        "system_prompt_override": characterData['system_prompt_override'],
      if (characterData['post_history_instructions'] != null)
        "post_history_instructions": characterData['post_history_instructions'],
      if (characterData['mes_example'] != null)
        "mes_example": characterData['mes_example'],
      if (characterData['chat_background'] != null)
        "chat_background": characterData['chat_background'],
    };
  }

  /// Update existing character
  Future<CharacterModel?> updateCharacter({
    required String userId,
    required String characterId,
    required Map<String, dynamic> updates,
  }) async {
    final charsPath = await _ensureCharactersDirectory(userId);
    var charFile = File(p.join(charsPath, '$characterId.yaml'));
    if (!await charFile.exists()) {
      _logger.warning("Character $characterId not found for user $userId");
      return null;
    }

    try {
      final content = await charFile.readAsString();
      final doc = loadYaml(content);
      final charData = jsonDecode(jsonEncode(doc)) as Map<String, dynamic>;

      // Update fields
      if (updates.containsKey('name')) {
        charData['name'] = updates['name'];
      }
      if (updates.containsKey('tags')) {
        charData['tags'] = updates['tags'];
      }
      if (updates.containsKey('persona')) {
        charData['persona'] = updates['persona'];
      }
      if (updates.containsKey('avatar')) {
        charData['avatar'] = updates['avatar'];
      }
      if (updates.containsKey('enabled')) {
        charData['enabled'] = updates['enabled'];
      }
      if (updates.containsKey('memory')) {
        charData['memory'] = updates['memory'];
      }
      if (updates.containsKey('is_primary_companion')) {
        charData['is_primary_companion'] = updates['is_primary_companion'];
      }
      if (updates.containsKey('interest_filter')) {
        charData['interest_filter'] = updates['interest_filter'];
      }
      if (updates.containsKey('first_message')) {
        if (updates['first_message'] == null) {
          charData.remove('first_message');
        } else {
          charData['first_message'] = updates['first_message'];
        }
      }
      if (updates.containsKey('system_prompt_override')) {
        if (updates['system_prompt_override'] == null) {
          charData.remove('system_prompt_override');
        } else {
          charData['system_prompt_override'] =
              updates['system_prompt_override'];
        }
      }
      if (updates.containsKey('post_history_instructions')) {
        if (updates['post_history_instructions'] == null) {
          charData.remove('post_history_instructions');
        } else {
          charData['post_history_instructions'] =
              updates['post_history_instructions'];
        }
      }
      if (updates.containsKey('mes_example')) {
        if (updates['mes_example'] == null) {
          charData.remove('mes_example');
        } else {
          charData['mes_example'] = updates['mes_example'];
        }
      }
      if (updates.containsKey('chat_background')) {
        if (updates['chat_background'] == null) {
          charData.remove('chat_background');
        } else {
          charData['chat_background'] = updates['chat_background'];
        }
      }
      if (updates.containsKey('pinned')) {
        charData['pinned'] = updates['pinned'] == true;
      }
      if (updates.containsKey('muted')) {
        charData['muted'] = updates['muted'] == true;
      }

      // Remove legacy fields if they exist (merged into persona already by backend logic usually, but cleanup is good)
      charData.remove('style_guide');
      charData.remove('example_dialogue');
      charData.remove('pkm_interest_filter');

      await _fileSystem.writeYamlFile(charFile.path, charData);

      _logger.info("Updated character $characterId for user $userId");
      charData['id'] = characterId;
      AvatarMediaService.precacheDiceBearAvatar(charData['avatar'] as String?);
      EventBusService.instance.emitEvent(
        CharacterUpdatedMessage(userId: userId, characterId: characterId),
      );
      return _resolveMediaPaths(CharacterModel.fromJson(charData));
    } catch (e) {
      _logger.severe(
        "Failed to update character $characterId for user $userId: $e",
      );
      rethrow;
    }
  }

  /// Toggle pinned state for a character in the friends chat list.
  Future<CharacterModel?> setPinned(
    String userId,
    String characterId,
    bool pinned,
  ) {
    return updateCharacter(
      userId: userId,
      characterId: characterId,
      updates: {'pinned': pinned},
    );
  }

  /// Toggle mute (do-not-disturb) state for a character.
  Future<CharacterModel?> setMuted(
    String userId,
    String characterId,
    bool muted,
  ) {
    return updateCharacter(
      userId: userId,
      characterId: characterId,
      updates: {'muted': muted},
    );
  }

  /// Physically delete character
  Future<bool> deleteCharacter(String userId, String characterId) async {
    final charsPath = await _ensureCharactersDirectory(userId);
    var charFile = File(p.join(charsPath, '$characterId.yaml'));
    if (!await charFile.exists()) {
      _logger.warning("Character $characterId not found for deletion");
      return false;
    }

    try {
      await charFile.delete();
      _logger.info(
        "Physically deleted character $characterId for user $userId",
      );
      EventBusService.instance.emitEvent(
        CharacterUpdatedMessage(userId: userId, characterId: characterId),
      );
      return true;
    } catch (e) {
      _logger.severe("Failed to delete character $characterId: $e");
      return false;
    }
  }

  /// Set character enabled status
  Future<bool> setCharacterEnabled(
    String userId,
    String characterId,
    bool enabled,
  ) async {
    final result = await updateCharacter(
      userId: userId,
      characterId: characterId,
      updates: {"enabled": enabled},
    );
    return result != null;
  }

  /// Set a character as the primary companion.
  /// Clears the flag on all other characters first.
  Future<bool> setPrimaryCompanion(String userId, String characterId) async {
    final characters = await getAllCharacters(userId);
    // Clear existing primary
    for (final char in characters) {
      if (char.isPrimaryCompanion && char.id != characterId) {
        await updateCharacter(
          userId: userId,
          characterId: char.id,
          updates: {'is_primary_companion': false},
        );
      }
    }
    // Set new primary
    final result = await updateCharacter(
      userId: userId,
      characterId: characterId,
      updates: {'is_primary_companion': true, 'enabled': true},
    );
    return result != null;
  }

  /// Get the user's primary companion character.
  /// Returns the first enabled character if none is explicitly set.
  Future<CharacterModel?> getPrimaryCompanion(String userId) async {
    final characters = await getAllCharacters(userId);
    final primary = characters.where((c) => c.isPrimaryCompanion).firstOrNull;
    if (primary != null) return primary;
    // Fallback: first enabled character
    return characters.where((c) => c.enabled).firstOrNull;
  }
}
