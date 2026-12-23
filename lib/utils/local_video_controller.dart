import 'dart:io';

import 'package:video_player/video_player.dart';

/// Creates a [VideoPlayerController] for an http(s) URL or a local file path.
/// Keeps `dart:io` out of video widgets.
VideoPlayerController createVideoControllerForUrl(String url) {
  if (url.startsWith('http')) {
    return VideoPlayerController.networkUrl(Uri.parse(url));
  }
  return VideoPlayerController.file(File(url));
}
