import 'dart:io';

import 'package:archive/archive.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as path;

/// A directory entry inside the user's skills folder.
class SkillFileEntry {
  const SkillFileEntry({
    required this.path,
    required this.name,
    required this.isDirectory,
  });

  final String path;
  final String name;
  final bool isDirectory;
}

/// File operations for the skills directory browser
/// (`_UserSettings/skills/`), keeping `dart:io` / download details out of UI.
class SkillsFileService {
  SkillsFileService._();

  static final SkillsFileService instance = SkillsFileService._();

  Future<void> ensureDirectory(String dirPath) async {
    final dir = Directory(dirPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
  }

  Future<List<SkillFileEntry>> listDirectory(String dirPath) async {
    final dir = Directory(dirPath);
    final list = await dir.list().toList();
    list.sort((a, b) {
      final aIsDir = a is Directory;
      final bIsDir = b is Directory;
      if (aIsDir != bIsDir) return aIsDir ? -1 : 1;
      return path.basename(a.path).compareTo(path.basename(b.path));
    });
    return list
        .map((entity) => SkillFileEntry(
              path: entity.path,
              name: path.basename(entity.path),
              isDirectory: entity is Directory,
            ))
        .toList(growable: false);
  }

  Future<void> createDirectory(String dirPath) async {
    await Directory(dirPath).create(recursive: true);
  }

  Future<void> createFile(String filePath) async {
    await File(filePath).create(recursive: true);
  }

  Future<void> delete(String entityPath) async {
    final type = await FileSystemEntity.type(entityPath);
    if (type == FileSystemEntityType.directory) {
      await Directory(entityPath).delete(recursive: true);
    } else {
      await File(entityPath).delete();
    }
  }

  Future<String> readFile(String filePath) => File(filePath).readAsString();

  Future<void> writeFile(String filePath, String content) =>
      File(filePath).writeAsString(content);

  /// Downloads a zip archive from [url] and extracts it under [targetDir].
  /// When entries share no common top-level folder, a wrapper directory is
  /// derived from Content-Disposition / the URL filename.
  Future<void> downloadAndExtractZip({
    required String url,
    required String targetDir,
  }) async {
    final dio = Dio();
    final response = await dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    final bytes = response.data!;
    final archive = ZipDecoder().decodeBytes(bytes);

    final commonRoot = _detectCommonRoot(archive);
    var extractBase = targetDir;

    if (commonRoot == null) {
      final folderName = _deriveZipName(url, response.headers);
      extractBase = path.join(targetDir, folderName);
      await Directory(extractBase).create(recursive: true);
    }

    for (final file in archive) {
      final filePath = path.join(extractBase, file.name);
      if (file.isFile) {
        final outFile = File(filePath);
        await outFile.parent.create(recursive: true);
        await outFile.writeAsBytes(file.content as List<int>);
      } else {
        await Directory(filePath).create(recursive: true);
      }
    }
  }

  String? _detectCommonRoot(Archive archive) {
    String? commonRoot;
    for (final file in archive) {
      var name = file.name;
      if (name.endsWith('/')) name = name.substring(0, name.length - 1);
      final slashIdx = name.indexOf('/');
      if (slashIdx < 0) continue;
      final topDir = name.substring(0, slashIdx);
      if (commonRoot == null) {
        commonRoot = topDir;
      } else if (topDir != commonRoot) {
        return null;
      }
    }
    return commonRoot;
  }

  String _deriveZipName(String url, Headers headers) {
    final cd = headers.value('content-disposition');
    if (cd != null) {
      final match = RegExp(r'filename[*]?=["\s]*([^";]+)').firstMatch(cd);
      if (match != null) {
        var name = match.group(1)!.trim();
        if (name.toLowerCase().endsWith('.zip')) {
          name = name.substring(0, name.length - 4);
        }
        if (name.isNotEmpty) return name;
      }
    }

    final uri = Uri.tryParse(url);
    if (uri != null) {
      final lastSeg = uri.pathSegments.lastOrNull ?? '';
      if (lastSeg.toLowerCase().endsWith('.zip')) {
        return lastSeg.substring(0, lastSeg.length - 4);
      }
    }

    return 'skill';
  }
}
