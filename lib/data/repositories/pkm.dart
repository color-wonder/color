import 'package:color/data/services/file_operation_service.dart';
import 'dart:io';
import 'dart:convert';
import 'package:color/utils/logger.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/api_exception.dart';
import 'package:path/path.dart' as p;

final _logger = getLogger('PkmEndpoint');
FileSystemService get _fileSystemService => FileSystemService.instance;

/// English → Chinese mapping for PARA root categories.
const _paraCategoryMapping = <String, String>{
  'Projects': '项目',
  'Areas': '领域',
  'Resources': '资源',
  'Archives': '归档',
};

/// Check if [dirPath] is a PARA root category path (e.g. "Projects", "Areas").
bool _isParaRootCategory(String dirPath) {
  // Only top-level paths like "Projects", not "Projects/Foo"
  return _paraCategoryMapping.containsKey(dirPath);
}

/// Migrate Chinese PARA root directory contents into the English directory.
///
/// Moves all files/subdirectories from the Chinese-named directory into the
/// English-named one, then removes the now-empty Chinese directory.
/// Silently skips if either directory is missing or if individual items
/// already exist in the target (no overwrite).
Future<void> _migrateChineseToEnglish(
    String pkmRoot, String englishName, String chineseName) async {
  final englishDir = Directory(p.join(pkmRoot, englishName));
  final chineseDir = Directory(p.join(pkmRoot, chineseName));

  if (!await chineseDir.exists()) return;
  if (!await englishDir.exists()) return; // nothing to migrate into

  try {
    await for (final entity in chineseDir.list()) {
      final name = p.basename(entity.path);
      if (name.startsWith('.')) continue;

      final targetPath = p.join(englishDir.path, name);
      if (await FileSystemEntity.isDirectory(targetPath) ||
          await FileSystemEntity.isFile(targetPath)) {
        // Already exists in target, skip
        continue;
      }
      await entity.rename(targetPath);
    }

    // Remove Chinese dir if empty
    final remaining = await chineseDir.list().toList();
    final nonHidden =
        remaining.where((e) => !p.basename(e.path).startsWith('.')).toList();
    if (nonHidden.isEmpty) {
      await chineseDir.delete(recursive: false);
      _logger.info(
          'Migrated PARA category $chineseName → $englishName and removed empty dir');
    }
  } catch (e) {
    _logger.warning('Failed to migrate PARA category $chineseName: $e');
  }
}

/// List PKM directory contents
///
/// Args:
///   path: path relative to PKM root (e.g. "Projects/MyProject"), empty = root
///
/// Returns:
///   Map with items and current_path
///     - items: list of { name, path, is_directory, size }
///     - current_path: current path string
Future<Map<String, dynamic>> listPkmDirectory({String? path}) async {
  _logger.info('listPkmDirectory called: path=$path');

  try {
    final userId = await UserStorage.getUserId();
    if (userId == null) {
      throw ApiException('User not logged in, cannot access PKM directory');
    }

    // Get PKM root
    final pkmRoot = _fileSystemService.getPkmPath(userId);
    final pkmRootDir = Directory(pkmRoot);

    // If PKM dir does not exist, return empty list
    if (!await pkmRootDir.exists()) {
      _logger.info('PKM directory does not exist: $pkmRoot');
      return {
        'items': <Map<String, dynamic>>[],
        'current_path': '',
      };
    }

    // Build target path
    Directory targetDir;
    final dirPath = path;
    if (dirPath != null && dirPath.isNotEmpty) {
      // Prevent path traversal
      final targetPath = p.normalize(p.join(pkmRoot, dirPath));
      final resolvedTarget = p.absolute(targetPath);
      final resolvedRoot = p.absolute(pkmRoot);

      if (!resolvedTarget.startsWith(resolvedRoot)) {
        throw ApiException('Invalid path: path is not safe');
      }

      targetDir = Directory(targetPath);

      // For PARA root categories: migrate Chinese dirs into English and merge listing
      if (_isParaRootCategory(dirPath)) {
        final chineseName = _paraCategoryMapping[dirPath]!;

        // Auto-migrate: move contents from Chinese dir into English dir
        await _migrateChineseToEnglish(pkmRoot, dirPath, chineseName);

        // If English dir doesn't exist but Chinese does, use Chinese as fallback
        if (!await targetDir.exists()) {
          final chineseDir = Directory(p.join(pkmRoot, chineseName));
          if (await chineseDir.exists()) {
            targetDir = chineseDir;
          }
        }
      }
    } else {
      targetDir = pkmRootDir;
    }

    if (!await targetDir.exists()) {
      _logger.info('PKM directory not found: $dirPath, returning empty list');
      return {
        'items': <Map<String, dynamic>>[],
        'current_path': dirPath ?? '',
      };
    }

    // List directory contents
    final items = <Map<String, dynamic>>[];
    final seenNames = <String>{};
    try {
      await for (final entity in targetDir.list()) {
        // Skip hidden files
        final entityPath = entity.path;
        final name = p.basename(entityPath);
        if (name.startsWith('.')) {
          continue;
        }

        seenNames.add(name);
        final isDirectory = await FileSystemEntity.isDirectory(entityPath);
        final item = <String, dynamic>{
          'name': name,
          'path': p.relative(entityPath, from: pkmRoot),
          'is_directory': isDirectory,
        };

        if (!isDirectory) {
          final file = File(entityPath);
          if (await file.exists()) {
            final stat = await file.stat();
            item['size'] = stat.size;
          }
        }

        items.add(item);
      }

      // For PARA root categories: if Chinese dir still exists (has leftover
      // duplicates that couldn't be moved), merge its items into the listing
      // with deduplication by name.
      if (dirPath != null &&
          dirPath.isNotEmpty &&
          _isParaRootCategory(dirPath)) {
        final chineseName = _paraCategoryMapping[dirPath]!;
        final chineseDir = Directory(p.join(pkmRoot, chineseName));
        if (await chineseDir.exists()) {
          await for (final entity in chineseDir.list()) {
            final name = p.basename(entity.path);
            if (name.startsWith('.')) continue;
            if (seenNames.contains(name)) continue;

            seenNames.add(name);
            final isDirectory = await FileSystemEntity.isDirectory(entity.path);
            final item = <String, dynamic>{
              'name': name,
              'path': p.relative(entity.path, from: pkmRoot),
              'is_directory': isDirectory,
            };

            if (!isDirectory) {
              final file = File(entity.path);
              if (await file.exists()) {
                final stat = await file.stat();
                item['size'] = stat.size;
              }
            }

            items.add(item);
          }
        }
      }
    } catch (e) {
      _logger.severe('Error listing directory ${targetDir.path}: $e');
      throw ApiException('Failed to list directory: $e');
    }

    // Compute relative path
    final currentPath = targetDir.path != pkmRoot
        ? p.relative(targetDir.path, from: pkmRoot)
        : '';

    return {
      'items': items,
      'current_path': currentPath,
    };
  } catch (e) {
    _logger.severe('Failed to list PKM directory: $e');
    rethrow;
  }
}

/// Read PKM file content
///
/// Args:
///   filePath: path relative to PKM root (e.g. "Projects/MyProject/readme.md")
///
/// Returns:
///   Map with path, content, is_binary
///     - path: file path
///     - content: text or base64 for binary
///     - is_binary: bool
Future<Map<String, dynamic>> readPkmFileEndpoint(String filePath) async {
  _logger.info('readPkmFile called: filePath=$filePath');

  try {
    final userId = await UserStorage.getUserId();
    if (userId == null) {
      throw ApiException('User not logged in, cannot read PKM file');
    }

    if (filePath.isEmpty) {
      throw ApiException('File path from root cannot be empty');
    }

    // Get PKM root
    final pkmRoot = _fileSystemService.getPkmPath(userId);

    // Build target file path
    final normalizedPath = p.normalize(p.join(pkmRoot, filePath));
    final resolvedTarget = p.absolute(normalizedPath);
    final resolvedRoot = p.absolute(pkmRoot);

    // Prevent path traversal
    if (!resolvedTarget.startsWith(resolvedRoot)) {
      throw ApiException('Invalid path: path is not safe');
    }

    final targetFile = File(resolvedTarget);

    if (!await targetFile.exists()) {
      throw ApiException('File not found: $filePath');
    }

    // Check file size (max 10MB)
    final stat = await targetFile.stat();
    if (stat.size > 10 * 1024 * 1024) {
      throw ApiException('File too large (max 10MB)');
    }

    // Read file content
    try {
      // Try read as text
      String content;
      bool isBinary = false;

      try {
        content = await targetFile.readAsString(
            encoding: const Utf8Codec(allowMalformed: true));
        // Check for invalid UTF-8
        if (content.contains('\uFFFD')) {
          // Replacement char present, likely binary
          throw FormatException('Binary file detected');
        }
        isBinary = false;
      } catch (e) {
        // If binary, return base64
        final bytes = await targetFile.readAsBytes();
        content = base64Encode(bytes);
        isBinary = true;
      }

      final relativePath = p.relative(targetFile.path, from: pkmRoot);

      return {
        'path': relativePath,
        'content': content,
        'is_binary': isBinary,
      };
    } catch (e) {
      _logger.severe('Error reading file ${targetFile.path}: $e');
      throw ApiException('Failed to read file: $e');
    }
  } catch (e) {
    _logger.severe('Failed to read PKM file $filePath: $e');
    rethrow;
  }
}

const canonicalDefaultCategories = <String>[
  'Projects',
  'Areas',
  'Resources',
  'Archives',
];

String? canonicalDefaultCategoryName(String raw) {
  final trimmed = raw.trim();
  if (_paraCategoryMapping.containsKey(trimmed)) return trimmed;
  for (final entry in _paraCategoryMapping.entries) {
    if (entry.value == trimmed) return entry.key;
  }
  return null;
}

/// Moves a Markdown document to another relative path under PKM.
Future<void> moveLibraryDocument(String user, String from, String to) async {
  final rootDir = Directory(_fileSystemService.getPkmPath(user));
  if (!await rootDir.exists()) {
    await rootDir.create(recursive: true);
  }
  final root = await rootDir.resolveSymbolicLinks();
  for (final relative in [from, to]) {
    final trimmed = relative.trim();
    if (trimmed.isEmpty ||
        p.posix.isAbsolute(trimmed) ||
        trimmed.contains('\\') ||
        p.posix.normalize(trimmed) != trimmed ||
        trimmed.split('/').any((part) => part.isEmpty || part.startsWith('.')) ||
        p.posix.extension(trimmed).toLowerCase() != '.md') {
      throw ArgumentError('Invalid Markdown document path');
    }
  }
  final source = p.joinAll([root, ...from.trim().split('/')]);
  final destination = p.joinAll([root, ...to.trim().split('/')]);
  if (!await File(source).exists() ||
      !p.isWithin(root, await File(source).resolveSymbolicLinks())) {
    throw ArgumentError('Invalid document location');
  }
  final destParentPath = p.dirname(destination);
  if (!(p.equals(destParentPath, root) || p.isWithin(root, destParentPath))) {
    throw ArgumentError('Invalid document location');
  }
  final destParentDir = Directory(destParentPath);
  if (!await destParentDir.exists()) {
    await destParentDir.create(recursive: true);
  }
  final parent = await destParentDir.resolveSymbolicLinks();
  if (!(p.equals(parent, root) || p.isWithin(root, parent))) {
    throw ArgumentError('Invalid document location');
  }
  if (p.equals(source, destination)) return;
  if (await FileSystemEntity.type(destination, followLinks: false) !=
      FileSystemEntityType.notFound) {
    throw StateError('Destination already exists');
  }
  await FileOperationService.instance.moveFile(
      sourcePath: source, destinationPath: destination, workingDirectory: root);
}

String _validateCategoryName(String raw) {
  final name = raw.trim();
  if (name.isEmpty) {
    throw ApiException('Category name cannot be empty');
  }
  if (name.length > 50) {
    throw ApiException('Category name is too long');
  }
  if (name.contains('/') ||
      name.contains('\\') ||
      name.startsWith('.') ||
      name.contains('\x00')) {
    throw ApiException('Invalid category name');
  }
  return name;
}

/// Create an empty top-level knowledge category (a folder under /PKM).
Future<void> createPkmCategory(String name) async {
  final category = _validateCategoryName(name);
  final userId = await UserStorage.getUserId();
  if (userId == null) {
    throw ApiException('User not logged in, cannot create category');
  }
  final pkmRoot = _fileSystemService.getPkmPath(userId);
  final canonical = canonicalDefaultCategoryName(category);
  if (canonical != null) {
    final removed = await UserStorage.removedDefaultCategories(userId);
    if (!removed.contains(canonical)) {
      throw ApiException('Category already exists: $canonical');
    }
    removed.remove(canonical);
    await UserStorage.saveRemovedDefaultCategories(userId, removed);
    final dir = Directory(p.join(pkmRoot, canonical));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _logger.info('Restored default PKM category: $canonical');
    return;
  }

  final dir = Directory(p.join(pkmRoot, category));
  if (await dir.exists()) {
    throw ApiException('Category already exists: $category');
  }
  await dir.create(recursive: true);
  _logger.info('Created PKM category: $category');
}

/// Delete an empty top-level category (custom or default PARA). Non-empty
/// categories are kept to avoid losing documents.
Future<void> deletePkmCategory(String name) async {
  final category = _validateCategoryName(name);
  final userId = await UserStorage.getUserId();
  if (userId == null) {
    throw ApiException('User not logged in, cannot delete category');
  }
  final pkmRoot = _fileSystemService.getPkmPath(userId);
  final canonical = canonicalDefaultCategoryName(category);
  if (canonical != null) {
    final chineseAlias = _paraCategoryMapping[canonical]!;
    final candidateDirs = [
      Directory(p.join(pkmRoot, canonical)),
      Directory(p.join(pkmRoot, chineseAlias)),
    ];
    final removed = await UserStorage.removedDefaultCategories(userId);
    var anyExists = false;
    for (final dir in candidateDirs) {
      if (!await dir.exists()) continue;
      anyExists = true;
      final entries = await dir.list().toList();
      final visible =
          entries.where((e) => !p.basename(e.path).startsWith('.')).toList();
      if (visible.isNotEmpty) {
        throw ApiException(
            'Category is not empty; move or delete its files first');
      }
    }
    if (!anyExists && removed.contains(canonical)) {
      throw ApiException('Category not found: $category');
    }
    for (final dir in candidateDirs) {
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    }
    removed.add(canonical);
    await UserStorage.saveRemovedDefaultCategories(userId, removed);
    _logger.info('Deleted default PKM category: $canonical');
    return;
  }

  final dir = Directory(p.join(pkmRoot, category));
  if (!await dir.exists()) {
    throw ApiException('Category not found: $category');
  }
  final entries = await dir.list().toList();
  final visible =
      entries.where((e) => !p.basename(e.path).startsWith('.')).toList();
  if (visible.isNotEmpty) {
    throw ApiException('Category is not empty; move or delete its files first');
  }
  await dir.delete(recursive: true);
  _logger.info('Deleted PKM category: $category');
}

Future<({String root, String source})> _resolveValidMarkdownPath(
    String user, String relativePath) async {
  final root = await Directory(_fileSystemService.getPkmPath(user))
      .resolveSymbolicLinks();
  final relative = relativePath.trim();
  if (relative.isEmpty ||
      p.posix.isAbsolute(relative) ||
      relative.contains('\\') ||
      p.posix.normalize(relative) != relative ||
      relative.split('/').any((part) => part.isEmpty || part.startsWith('.')) ||
      p.posix.extension(relative).toLowerCase() != '.md') {
    throw ArgumentError('Invalid Markdown document path');
  }
  final source = p.joinAll([root, ...relative.split('/')]);
  if (!await File(source).exists() ||
      !p.isWithin(root, await File(source).resolveSymbolicLinks())) {
    throw ArgumentError('Invalid document location');
  }
  return (root: root, source: source);
}

/// Update the content of an existing Markdown document under /PKM.
Future<void> writeLibraryDocument(
    String user, String relativePath, String content) async {
  final resolved = await _resolveValidMarkdownPath(user, relativePath);
  await FileOperationService.instance.writeFile(
    filePath: resolved.source,
    workingDirectory: resolved.root,
    content: content,
  );
}

/// Delete an organized knowledge card (a Markdown file under /PKM). The
/// original timeline cards referenced by the document are left untouched.
Future<void> deleteLibraryDocument(String user, String relativePath) async {
  final resolved = await _resolveValidMarkdownPath(user, relativePath);
  await FileOperationService.instance.removeFile(
    filePath: resolved.source,
    workingDirectory: resolved.root,
    confirm: true,
  );
}
