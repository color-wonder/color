import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:color/data/services/image_preview_cache_service.dart';
import 'package:color/utils/durations.dart';

// 1x1 transparent PNG used when a local file is missing/unsafe.
final Uint8List _transparentPng = Uint8List.fromList(const [
  0x89,
  0x50,
  0x4e,
  0x47,
  0x0d,
  0x0a,
  0x1a,
  0x0a,
  0x00,
  0x00,
  0x00,
  0x0d,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1f,
  0x15,
  0xc4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0a,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9c,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0d,
  0x0a,
  0x2d,
  0xb4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4e,
  0x44,
  0xae,
  0x42,
  0x60,
  0x82,
]);

/// Image provider for an already-resolved local preview file path.
ImageProvider localPreviewImageProvider(String path) => FileImage(File(path));

/// Defers local file inspection until resolution, without synchronous disk reads
/// during widget build. Unsafe/missing files retain the transparent placeholder.
class SafeLocalFileImage extends ImageProvider<SafeLocalFileImage> {
  const SafeLocalFileImage(this.path,
      {this.maxSide = ImagePreviewCacheService.maxPreviewSide});
  final int maxSide;
  final String path;

  @override
  Future<SafeLocalFileImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
          SafeLocalFileImage key, ImageDecoderCallback decode) =>
      MultiFrameImageStreamCompleter(
          codec: _load(decode), scale: 1, debugLabel: path);

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    try {
      final preview = await ImagePreviewCacheService.instance
          .getOrCreatePreview(source: path, isLocalFile: true, maxSide: maxSide);
      return await decode(
          await ui.ImmutableBuffer.fromFilePath(preview.file.path));
    } on ImagePreviewUnavailable {
      return decode(await ui.ImmutableBuffer.fromUint8List(_transparentPng));
    }
  }

  @override
  bool operator ==(Object other) =>
      other is SafeLocalFileImage &&
      other.path == path &&
      other.maxSide == maxSide;
  @override
  int get hashCode => Object.hash(SafeLocalFileImage, path, maxSide);
}

/// Remote [ImageProvider] with a download timeout so a bad URL cannot hang
/// [DecorationImage] / [CircleAvatar] the way [NetworkImage] can.
class TimeoutNetworkImage extends ImageProvider<TimeoutNetworkImage> {
  const TimeoutNetworkImage(
    this.url, {
    this.scale = 1.0,
    this.timeout = AppDurations.sec20,
  });

  final String url;
  final double scale;
  final Duration timeout;

  @override
  Future<TimeoutNetworkImage> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<TimeoutNetworkImage>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    TimeoutNetworkImage key,
    ImageDecoderCallback decode,
  ) {
    final chunkEvents = StreamController<ImageChunkEvent>();

    return MultiFrameImageStreamCompleter(
      codec: _loadAsync(key, chunkEvents, decode),
      chunkEvents: chunkEvents.stream,
      scale: key.scale,
      debugLabel: key.url,
      informationCollector: () => <DiagnosticsNode>[
        DiagnosticsProperty<ImageProvider>('Image provider', this),
        DiagnosticsProperty<TimeoutNetworkImage>('Image key', key),
      ],
    );
  }

  Future<ui.Codec> _loadAsync(
    TimeoutNetworkImage key,
    StreamController<ImageChunkEvent> chunkEvents,
    ImageDecoderCallback decode,
  ) async {
    assert(key == this);

    final uri = Uri.parse(key.url);
    final stopwatch = Stopwatch()..start();
    final client = HttpClient()
      ..connectionTimeout = key.timeout
      ..idleTimeout = key.timeout;

    Duration remainingTimeout() {
      final remaining = key.timeout - stopwatch.elapsed;
      if (remaining <= Duration.zero) {
        throw TimeoutException(
          'Timed out loading network image after ${key.timeout}: $uri',
          key.timeout,
        );
      }
      return remaining;
    }

    try {
      final request = await client.getUrl(uri).timeout(remainingTimeout());
      final response = await request.close().timeout(remainingTimeout());
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>().timeout(remainingTimeout());
        throw NetworkImageLoadException(
          statusCode: response.statusCode,
          uri: uri,
        );
      }

      final bytes = await consolidateHttpClientResponseBytes(
        response,
        onBytesReceived: (int cumulative, int? total) {
          chunkEvents.add(
            ImageChunkEvent(
              cumulativeBytesLoaded: cumulative,
              expectedTotalBytes: total,
            ),
          );
        },
      ).timeout(remainingTimeout());

      if (bytes.isEmpty) {
        throw Exception('TimeoutNetworkImage is an empty file: $uri');
      }

      return await decode(await ui.ImmutableBuffer.fromUint8List(bytes));
    } catch (error) {
      scheduleMicrotask(() {
        PaintingBinding.instance.imageCache.evict(key);
      });
      rethrow;
    } finally {
      chunkEvents.close();
      client.close(force: true);
    }
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is TimeoutNetworkImage &&
        other.url == url &&
        other.scale == scale &&
        other.timeout == timeout;
  }

  @override
  int get hashCode => Object.hash(url, scale, timeout);

  @override
  String toString() =>
      '${objectRuntimeType(this, 'TimeoutNetworkImage')}("$url", scale: ${scale.toStringAsFixed(1)}, timeout: $timeout)';
}
