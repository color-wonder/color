import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:color/data/services/character_service.dart';
import 'package:color/data/services/character_workspace_service.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/domain/models/character_model.dart';
import 'package:color/domain/models/default_character_visuals.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// Imports a persona / thinking "skill" (a `SKILL.md` with YAML front matter,
/// optionally packaged in a zip together with its `references/` folder) as a
/// regular C.O.L.O.R. character.
///
/// The skill body becomes the character persona; reference files are copied
/// into the character's workspace (`World/skill/<slug>/`) so the character can
/// `Read` / `Grep` them on demand during private chat.
class SkillCharacterImportService {
  SkillCharacterImportService._();

  static final SkillCharacterImportService instance =
      SkillCharacterImportService._();

  static const String skillTag = '技能角色';

  /// Skill bundles bundled with the app and seeded as regular characters for
  /// every user (new installs and existing data on upgrade). Values are asset
  /// paths declared in `pubspec.yaml`.
  static const Map<String, String> preinstalledSkillAssets = {
    DefaultCharacterVisuals.elonMuskPerspectiveName:
        'assets/preinstalled_skills/elon-musk-perspective.zip',
    DefaultCharacterVisuals.mungerPerspectiveName:
        'assets/preinstalled_skills/munger-perspective.zip',
  };

  /// Distillation metadata shipped next to SKILL.md; never copied into the
  /// character workspace.
  static const Set<String> _metadataFileNames = {
    'skill.md',
    'fidelity.md',
    'extraction-notes.md',
    'quality-report.md',
    'readme.md',
  };

  static const int _maxZipEntries = 800;
  static const int _maxTotalBytes = 24 * 1024 * 1024;
  static const int _personaPreviewLimit = 4000;

  FileSystemService get _fileSystem => FileSystemService.instance;

  /// Whether [filePath] is a candidate for skill import (`.md` or `.zip`).
  bool supportsFile(String filePath) {
    final lower = filePath.toLowerCase();
    return lower.endsWith('.zip') || lower.endsWith('.md');
  }

  Future<Map<String, dynamic>> previewFromFile({
    required String filePath,
  }) async {
    final bundle = await _readBundle(filePath);
    return _buildPreview(bundle);
  }

  Future<Map<String, dynamic>> detectConflicts({
    required String userId,
    required String filePath,
  }) async {
    final preview = await previewFromFile(filePath: filePath);
    final incomingName = (preview['name'] as String).trim().toLowerCase();
    final existing = await CharacterService.instance.getAllCharacters(userId);
    final sameName = existing
        .where((c) => c.name.trim().toLowerCase() == incomingName)
        .map((c) => {'id': c.id, 'name': c.name})
        .toList();
    return {
      'has_conflict': sameName.isNotEmpty,
      'same_name_characters': sameName,
      'incoming': preview,
    };
  }

  Future<CharacterModel> importFromFile({
    required String userId,
    required String filePath,
    bool setPrimaryCompanion = false,
  }) async {
    final bundle = await _readBundle(filePath);
    final slug = _slugFor(bundle.name);
    final characterData = buildCharacterData(bundle);

    final incomingName = bundle.name.trim().toLowerCase();
    // Re-importing the same skill updates the existing character in place so
    // its ID, chat history and workspace are preserved instead of creating a
    // duplicate entry in the friend switcher.
    final survivorId = await CharacterService.instance
        .mergeDuplicateSkillCharacters(userId, incomingName);

    final CharacterModel character;
    if (survivorId != null) {
      final updated = await CharacterService.instance.updateCharacter(
        userId: userId,
        characterId: survivorId,
        updates: characterData,
      );
      if (updated == null) {
        throw StateError('Failed to update existing skill character $survivorId');
      }
      character = updated;
    } else {
      character = await CharacterService.instance.createCharacter(
        userId: userId,
        characterData: characterData,
      );
    }

    await CharacterWorkspaceService.instance.ensureInitialized(
      userId,
      character,
    );
    await _writeSkillFiles(userId, character.id, slug, bundle);
    if (setPrimaryCompanion) {
      await CharacterService.instance.setPrimaryCompanion(userId, character.id);
    }
    return character;
  }

  /// Character fields for a parsed skill bundle (imported or preinstalled).
  Map<String, dynamic> buildCharacterData(SkillBundle bundle) {
    final slug = _slugFor(bundle.name);
    final characterData = <String, dynamic>{
      'name': bundle.name,
      'tags': const [skillTag],
      'persona': _buildPersona(bundle, slug),
      'avatar': DefaultCharacterVisuals.avatarAssetForSkillName(bundle.name) ??
          'skill-$slug',
      'enabled': true,
    };
    final background =
        DefaultCharacterVisuals.chatBackgroundAssetForSkillName(bundle.name);
    if (background != null) {
      characterData['chat_background'] = background;
    }
    return characterData;
  }

  /// Reads a preinstalled skill bundle shipped as an app asset.
  Future<SkillBundle> readPreinstalledBundle({
    required String assetPath,
  }) async {
    final data = await rootBundle.load(assetPath);
    return _readZipBundle(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
  }

  /// Writes the skill markdown and its reference files into the character
  /// workspace at `World/skill/<slug>/`.
  Future<void> writeSkillFiles({
    required String userId,
    required String characterId,
    required SkillBundle bundle,
  }) async {
    await _writeSkillFiles(userId, characterId, _slugFor(bundle.name), bundle);
  }

  /// Lists the skill packages stored in the character workspace under
  /// `World/skill/<slug>/` (each folder that contains a `SKILL.md`).
  Future<List<SkillWorkspaceFile>> listSkillFiles({
    required String userId,
    required String characterId,
  }) async {
    final worldPath = _fileSystem.getCharacterWorldPath(userId, characterId);
    final skillRoot = Directory(p.join(worldPath, 'skill'));
    if (!await skillRoot.exists()) return const [];
    final entries = <SkillWorkspaceFile>[];
    await for (final entity in skillRoot.list(followLinks: false)) {
      if (entity is! Directory) continue;
      final slug = p.basename(entity.path);
      final skillFile = File(p.join(entity.path, 'SKILL.md'));
      if (!await skillFile.exists()) continue;
      var name = slug;
      var description = '';
      try {
        final doc = _parseSkillMarkdown(
          utf8.decode(await skillFile.readAsBytes(), allowMalformed: true),
          fallbackName: slug,
        );
        name = doc.name;
        description = doc.description;
      } catch (_) {
        // Malformed SKILL.md still shows up so the user can delete/replace it.
      }
      var fileCount = 0;
      await for (final file
          in entity.list(recursive: true, followLinks: false)) {
        if (file is File) fileCount += 1;
      }
      entries.add(SkillWorkspaceFile(
        slug: slug,
        name: name,
        description: description,
        fileCount: fileCount,
      ));
    }
    entries.sort((a, b) => a.slug.compareTo(b.slug));
    return entries;
  }

  /// Adds (or replaces) the skill package at [filePath] in the workspace of an
  /// existing character, without touching the character's persona or chats.
  Future<SkillWorkspaceFile> addSkillFilesToCharacter({
    required String userId,
    required String characterId,
    required String filePath,
  }) async {
    final bundle = await _readBundle(filePath);
    final slug = _slugFor(bundle.name);
    await _writeSkillFiles(userId, characterId, slug, bundle);
    return SkillWorkspaceFile(
      slug: slug,
      name: bundle.name,
      description: bundle.description,
      fileCount: 1 + bundle.references.length,
    );
  }

  /// Deletes the skill package folder `World/skill/<slug>/`.
  Future<bool> deleteSkillFiles({
    required String userId,
    required String characterId,
    required String slug,
  }) async {
    if (slug.isEmpty ||
        slug == '.' ||
        slug == '..' ||
        slug.contains('/') ||
        slug.contains(r'\')) {
      throw ArgumentError.value(slug, 'slug');
    }
    final worldPath = _fileSystem.getCharacterWorldPath(userId, characterId);
    final root = Directory(p.join(worldPath, 'skill', slug));
    if (!await root.exists()) return false;
    await root.delete(recursive: true);
    return true;
  }

  Map<String, dynamic> _buildPreview(SkillBundle bundle) {
    final files = bundle.references.keys.toList()..sort();
    final body = bundle.body.trim();
    return {
      'kind': 'skill',
      'name': bundle.name,
      'tags': const [skillTag],
      'description': bundle.description,
      'persona_preview': body.length <= _personaPreviewLimit
          ? body
          : '${body.substring(0, _personaPreviewLimit)}...',
      'reference_files': files,
      'reference_count': files.length,
    };
  }

  String _buildPersona(SkillBundle bundle, String slug) {
    final body = bundle.body.trim();
    if (bundle.references.isEmpty) {
      return '$body\n\n---\n\n'
          '## 技能资料文件\n\n'
          '本角色的原始技能说明保存在角色工作区 `/World/skill/$slug/SKILL.md`，'
          '需要核对细节时先用 Read 查阅。';
    }
    return '$body\n\n---\n\n'
        '## 技能资料文件\n\n'
        '本角色的原始技能资料保存在角色工作区 `/World/skill/$slug/`：'
        '`SKILL.md` 是技能正文，`references/` 下是案例、原话与调研底稿。\n'
        '当对话涉及具体案例、原话、时间线或需要核对出处时，先用 Read / Grep '
        '查阅对应文件再作答；文中出现的 `references/...` 路径都对应 '
        '`/World/skill/$slug/references/...`。';
  }

  Future<void> _writeSkillFiles(
    String userId,
    String characterId,
    String slug,
    SkillBundle bundle,
  ) async {
    final worldPath = _fileSystem.getCharacterWorldPath(userId, characterId);
    final root = Directory(p.join(worldPath, 'skill', slug));
    if (await root.exists()) {
      await root.delete(recursive: true);
    }
    await root.create(recursive: true);
    await File(p.join(root.path, 'SKILL.md'))
        .writeAsString(bundle.markdown, flush: true);
    for (final entry in bundle.references.entries) {
      final target = p.normalize(p.join(root.path, entry.key));
      if (!p.isWithin(root.path, target)) continue;
      final file = File(target);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(entry.value, flush: true);
    }
  }

  Future<SkillBundle> _readBundle(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw ArgumentError('File not found: $filePath');
    }
    final lower = filePath.toLowerCase();
    if (lower.endsWith('.zip')) {
      return _readZipBundle(await file.readAsBytes());
    }
    if (lower.endsWith('.md')) {
      final content = utf8.decode(await file.readAsBytes(), allowMalformed: true);
      final doc = _parseSkillMarkdown(
        content,
        fallbackName: p.basenameWithoutExtension(filePath),
      );
      return SkillBundle(
        name: doc.name,
        description: doc.description,
        body: doc.body,
        markdown: content,
        references: const {},
      );
    }
    throw ArgumentError('Unsupported skill format: $filePath');
  }

  SkillBundle _readZipBundle(Uint8List bytes) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw const FormatException('Invalid zip archive');
    }

    final files = <String, Uint8List>{};
    var totalBytes = 0;
    var entryCount = 0;
    for (final entry in archive) {
      if (!entry.isFile) continue;
      final normalized = _normalizeEntryName(entry.name);
      if (normalized == null) continue;
      entryCount += 1;
      if (entryCount > _maxZipEntries) {
        throw const FormatException('Zip archive has too many files');
      }
      final raw = entry.content;
      totalBytes += raw.length;
      if (totalBytes > _maxTotalBytes) {
        throw const FormatException('Zip archive is too large');
      }
      files[normalized] = Uint8List.fromList(raw);
    }

    String? skillPath;
    var bestDepth = 1 << 30;
    for (final path in files.keys) {
      if (p.posix.basename(path).toLowerCase() == 'skill.md') {
        final depth = '/'.allMatches(path).length;
        if (depth < bestDepth) {
          bestDepth = depth;
          skillPath = path;
        }
      }
    }
    if (skillPath == null) {
      throw const FormatException('SKILL.md not found in zip archive');
    }

    final slash = skillPath.lastIndexOf('/');
    final rootPrefix = slash >= 0 ? skillPath.substring(0, slash + 1) : '';
    final folderName = rootPrefix.isEmpty
        ? p.posix.basenameWithoutExtension(skillPath)
        : rootPrefix.split('/').where((s) => s.isNotEmpty).last;
    final markdown =
        utf8.decode(files[skillPath]!, allowMalformed: true);
    final doc = _parseSkillMarkdown(markdown, fallbackName: folderName);

    final references = <String, Uint8List>{};
    for (final entry in files.entries) {
      if (!entry.key.startsWith(rootPrefix)) continue;
      final relative = entry.key.substring(rootPrefix.length);
      if (relative.isEmpty) continue;
      if (!relative.contains('/') &&
          _metadataFileNames.contains(relative.toLowerCase())) {
        continue;
      }
      references[relative] = entry.value;
    }

    return SkillBundle(
      name: doc.name,
      description: doc.description,
      body: doc.body,
      markdown: markdown,
      references: references,
    );
  }

  String? _normalizeEntryName(String rawName) {
    var name = rawName.replaceAll('\\', '/');
    while (name.startsWith('./')) {
      name = name.substring(2);
    }
    if (name.startsWith('/')) return null;
    final segments =
        name.split('/').where((segment) => segment.isNotEmpty).toList();
    if (segments.isEmpty) return null;
    if (segments.any((segment) => segment == '.' || segment == '..')) {
      return null;
    }
    if (segments.first == '__MACOSX') return null;
    if (segments.last.startsWith('.')) return null;
    return segments.join('/');
  }

  _SkillDocument _parseSkillMarkdown(
    String content, {
    required String fallbackName,
  }) {
    final text = content.replaceFirst('\ufeff', '');
    var name = '';
    var description = '';
    var body = text.trim();
    final frontMatter = RegExp(
      r'^---\s*\r?\n([\s\S]*?)\r?\n---\s*(?:\r?\n|$)',
    ).firstMatch(text);
    if (frontMatter != null) {
      try {
        final parsed = loadYaml(frontMatter.group(1)!);
        if (parsed is Map) {
          name = (parsed['name'] ?? '').toString().trim();
          description = (parsed['description'] ?? '').toString().trim();
        }
      } catch (_) {
        // Malformed front matter falls back to the markdown heading/name.
      }
      body = text.substring(frontMatter.end).trim();
    }
    if (name.isEmpty) {
      final heading =
          RegExp(r'^#\s+(.+)$', multiLine: true).firstMatch(body);
      name = heading?.group(1)?.trim() ?? '';
    }
    if (name.isEmpty) name = fallbackName.trim();
    if (name.isEmpty) {
      throw const FormatException('Skill is missing a name');
    }
    if (body.isEmpty) {
      throw const FormatException('Skill has no content');
    }
    return _SkillDocument(name: name, description: description, body: body);
  }

  String _slugFor(String name) {
    var slug = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    if (slug.length > 48) slug = slug.substring(0, 48);
    if (slug.isEmpty) slug = 'skill';
    return slug;
  }
}

class _SkillDocument {
  const _SkillDocument({
    required this.name,
    required this.description,
    required this.body,
  });

  final String name;
  final String description;
  final String body;
}

class SkillBundle {
  const SkillBundle({
    required this.name,
    required this.description,
    required this.body,
    required this.markdown,
    required this.references,
  });

  final String name;
  final String description;
  final String body;
  final String markdown;
  final Map<String, Uint8List> references;
}

/// One skill package folder inside a character workspace.
class SkillWorkspaceFile {
  const SkillWorkspaceFile({
    required this.slug,
    required this.name,
    required this.description,
    required this.fileCount,
  });

  final String slug;
  final String name;
  final String description;
  final int fileCount;
}
