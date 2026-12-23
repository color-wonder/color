import 'dart:convert';

import 'package:color/data/services/file_system_service.dart';
import 'package:color/ui/core/widgets/rich_note_editor.dart';
import 'package:color/utils/local_file_utils.dart';

/// 把富文本里的本地媒体文件持久化到工作区资产目录，并把文档中的本地路径
/// 替换成 `fs://` 引用，返回更新后的富文本 JSON。
///
/// 知识库文件编辑与总结编辑共用这一份实现。
Future<String> persistRichNoteMedia(String userId, String richJson) async {
  final fs = FileSystemService.instance;
  final media = RichNoteCodec.extractMedia(
    RichNoteCodec.documentFromJson(richJson),
  );
  final replacements = <String, String>{};
  for (final item in media) {
    final mediaPath = item.path;
    if (mediaPath.isEmpty ||
        mediaPath.startsWith('fs://') ||
        mediaPath.startsWith('http://') ||
        mediaPath.startsWith('https://')) {
      continue;
    }
    if (!await localFileExists(mediaPath)) continue;
    final (fileName, _) = await fs.saveAssetFromFile(
      userId: userId,
      sourcePath: mediaPath,
      assetType: item.isVideo ? 'video' : 'img',
    );
    replacements[mediaPath] = 'fs://$fileName';
  }
  if (replacements.isEmpty) return richJson;
  try {
    dynamic replace(dynamic value) {
      if (value is String) return replacements[value] ?? value;
      if (value is List) return value.map(replace).toList();
      if (value is Map) {
        return value.map((key, item) => MapEntry(key, replace(item)));
      }
      return value;
    }

    return jsonEncode(replace(jsonDecode(richJson)));
  } catch (_) {
    return richJson;
  }
}
