import 'dart:io';

/// Local (non-workspace) file helpers shared by UI widgets, so pages do not
/// import `dart:io` directly for media pickers / storage checks.
bool localFileExistsSync(String path) => File(path).existsSync();

Future<bool> localFileExists(String path) => File(path).exists();

Future<int> localFileLength(String path) => File(path).length();

/// Verifies the directory can be created and written (creates and removes a
/// temporary probe file). Returns false on any filesystem error.
Future<bool> isDirectoryWritable(String path) async {
  try {
    final dir = Directory(path);
    if (!await dir.exists()) await dir.create(recursive: true);
    final testFile = File('$path/.color_write_test');
    await testFile.writeAsString('test');
    await testFile.delete();
    return true;
  } catch (_) {
    return false;
  }
}
