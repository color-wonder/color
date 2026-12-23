import 'dart:io';

import 'package:color/utils/logger.dart';
import 'package:color/utils/platform_utils.dart';

final _logger = getLogger('AtomicFileWriter');

/// Crash-safe text file writes via a sibling `<path>.tmp` file.
abstract final class AtomicFileWriter {
  /// Writes [content] to [path] through `<path>.tmp`.
  ///
  /// On POSIX platforms the temp file is renamed over the destination in one
  /// step. Windows refuses to rename over an existing file, so the
  /// destination is removed first; [readString] can then recover the temp
  /// file if the process dies between the delete and the rename.
  static Future<void> writeString(String path, String content) async {
    final tmp = File('$path.tmp');
    await tmp.writeAsString(content, flush: true);
    final target = File(path);
    if (PlatformUtils.isWindows) {
      if (await target.exists()) {
        await target.delete();
      }
      await tmp.rename(path);
      return;
    }
    try {
      await tmp.rename(path);
    } on FileSystemException {
      // Some filesystems still refuse to replace; fall back to delete + rename.
      if (await target.exists()) {
        await target.delete();
      }
      await tmp.rename(path);
    }
  }

  /// Reads [path], falling back to a leftover `<path>.tmp` when the main file
  /// is missing (Windows crash between delete and rename).
  static Future<String?> readString(String path) async {
    final target = File(path);
    if (await target.exists()) {
      try {
        return await target.readAsString();
      } catch (e) {
        _logger.warning('Failed to read $path: $e');
      }
    }
    final tmp = File('$path.tmp');
    if (!await tmp.exists()) return null;
    try {
      final content = await tmp.readAsString();
      try {
        await writeString(path, content);
      } catch (e) {
        _logger.warning('Failed to promote leftover temp file for $path: $e');
      }
      return content;
    } catch (e) {
      _logger.warning('Failed to read leftover temp file for $path: $e');
      return null;
    }
  }
}
