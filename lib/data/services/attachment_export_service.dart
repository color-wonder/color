import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:color/data/services/asset_reference_service.dart';
import 'package:color/domain/models/card_detail_model.dart';
import 'package:color/utils/result.dart';
import 'package:color/utils/user_storage.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

/// Resolves card attachments to local files and exports them to the device or
/// the system share sheet. Attachments stay independent from their card.
class AttachmentExportService {
  static const _channel = MethodChannel('com.colorlab.color/media_export');

  static final Map<String, String> _imageMimeTypes = {
    '.jpg': 'image/jpeg',
    '.jpeg': 'image/jpeg',
    '.png': 'image/png',
    '.gif': 'image/gif',
    '.webp': 'image/webp',
    '.heic': 'image/heic',
    '.bmp': 'image/bmp',
  };

  static final Map<String, String> _audioMimeTypes = {
    '.m4a': 'audio/mp4',
    '.mp3': 'audio/mpeg',
    '.wav': 'audio/wav',
    '.aac': 'audio/aac',
    '.ogg': 'audio/ogg',
    '.flac': 'audio/flac',
    '.opus': 'audio/opus',
    '.amr': 'audio/amr',
  };

  static final Map<String, String> _videoMimeTypes = {
    '.mp4': 'video/mp4',
    '.m4v': 'video/x-m4v',
    '.mov': 'video/quicktime',
    '.webm': 'video/webm',
    '.mkv': 'video/x-matroska',
    '.3gp': 'video/3gpp',
    '.avi': 'video/x-msvideo',
  };

  static String mimeTypeFor(AssetData asset, String filePath) {
    final ext = p.extension(filePath).toLowerCase();
    final mime =
        _imageMimeTypes[ext] ?? _audioMimeTypes[ext] ?? _videoMimeTypes[ext];
    if (mime != null) return mime;
    if (asset.isAudio || asset.isVideo) return 'application/octet-stream';
    return 'image/jpeg';
  }

  static String get assetNotAvailableMessage => 'Attachment not available';

  static Future<String> _resolvePath(AssetData asset) async {
    final reference = asset.url.trim();
    if (reference.isEmpty) {
      throw StateError(assetNotAvailableMessage);
    }
    if (reference.startsWith('file://')) {
      final uri = Uri.tryParse(reference);
      if (uri != null) {
        final localFile = File(uri.toFilePath());
        if (await localFile.exists()) {
          return localFile.path;
        }
      }
    } else if (!reference.contains('://') && await File(reference).exists()) {
      return reference;
    }

    final userId = await UserStorage.getUserId();
    if (userId == null) throw StateError('User missing');
    AssetReference? resolved;
    if (reference.contains('fs://')) {
      resolved = await AssetReferenceService.resolveExisting(
          userId: userId, reference: reference);
    } else {
      final fileName = _fileNameFromLocalAssetUrl(reference);
      if (fileName != null) {
        resolved = await AssetReferenceService.resolveExistingFileName(
            userId: userId, fileName: fileName);
      }
    }
    if (resolved == null) {
      throw StateError(assetNotAvailableMessage);
    }
    return resolved.absolutePath;
  }

  /// Card detail assets are exposed as local asset-server URLs
  /// (`http://127.0.0.1:<port>/assets/<userId>/<fileName>?token=...`)
  /// rather than raw `fs://` references.
  static String? _fileNameFromLocalAssetUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    if (uri.scheme == 'http' || uri.scheme == 'https') {
      final isLocalHost = uri.host == '127.0.0.1' ||
          uri.host == 'localhost' ||
          uri.host == '::1';
      final segments = uri.pathSegments;
      if (!isLocalHost || segments.length < 3 || segments.first != 'assets') {
        return null;
      }
      return segments.last;
    }
    if (uri.scheme == 'file') {
      return uri.pathSegments.isEmpty ? null : uri.pathSegments.last;
    }
    return null;
  }

  /// Saves the attachment to the phone (Pictures/Music gallery on Android,
  /// Photos/Documents on iOS).
  static Future<Result<String>> saveToDevice(AssetData asset) =>
      runResult(() async {
        final filePath = await _resolvePath(asset);
        final fileName = p.basename(filePath);
        final saved = await _channel.invokeMethod<String>('saveToDevice', {
          'path': filePath,
          'fileName': fileName,
          'mimeType': mimeTypeFor(asset, fileName),
          'mediaType': asset.isAudio
              ? 'audio'
              : asset.isVideo
                  ? 'video'
                  : 'image',
        });
        if (saved == null || saved.isEmpty) {
          throw StateError('Unable to save attachment');
        }
        return saved;
      });

  static Future<Result<void>> share(
    BuildContext context,
    AssetData asset,
  ) {
    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null
        ? box.localToGlobal(Offset.zero) & box.size
        : const Rect.fromLTWH(0, 0, 100, 100);
    return runResult(() async {
      final filePath = await _resolvePath(asset);
      final fileName = p.basename(filePath);
      await Share.shareXFiles(
        [
          XFile(
            filePath,
            mimeType: mimeTypeFor(asset, filePath),
            name: fileName,
          )
        ],
        sharePositionOrigin: origin,
      );
    });
  }
}
