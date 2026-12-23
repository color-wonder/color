import 'package:audioplayers/audioplayers.dart';
import 'package:color/data/services/file_system_service.dart';

/// Audio source helper: local server URL and local file path
/// - If URL starts with http://127.0.0.1, parse as local path and use DeviceFileSource
/// - If URL does not start with http (local path), use DeviceFileSource
/// - else use UrlSource for network audio
class LocalAudioSource {
  /// Create appropriate audio source from URL
  /// Returns DeviceFileSource (local) or UrlSource (network URL)
  static Source createSource(String url) {
    // try parse local file path (from http://127.0.0.1 URL)
    final localFilePath = FileSystemService.resolveLocalAssetPath(url);

    // check if local file path
    final isLocalFile = localFilePath != null || !url.startsWith('http');

    if (isLocalFile) {
      // use local file path
      final filePath = localFilePath ?? url;
      return DeviceFileSource(filePath);
    } else {
      // use network URL
      return UrlSource(url);
    }
  }
}
