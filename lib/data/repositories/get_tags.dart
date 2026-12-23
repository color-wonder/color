import 'package:color/domain/models/tag_model.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/data/services/file_system_service.dart';

final _logger = getLogger('GetTagsEndpoint');

/// Local customization: seed the "#每时统计" tag exactly once per install, so
/// both fresh installs and existing users see it. Deleting it afterwards is
/// permanent (the seeded flag stays set).
Future<void> ensureDefaultTags(String userId) async {
  if (!await UserStorage.isHourlyStatsTagSeeded()) {
    try {
      await FileSystemService.instance.appendNewTags(userId, [
        {'name': '每时统计', 'icon': '⏱', 'icon_type': 'emoji'},
      ]);
      await UserStorage.markHourlyStatsTagSeeded();
    } catch (e) {
      _logger.warning('Failed to seed hourly stats tag: $e');
    }
  }
}

/// Ensures every tag in [rawTags] is registered in the user's `tags.json` so
/// newly typed `#标签` badges appear in the timeline tag filter bar and tag
/// management immediately.
Future<void> ensureUserTagsExist(
  String userId,
  Iterable<String> rawTags,
) async {
  final normalized = normalizeTagList(rawTags);
  if (normalized.isEmpty) return;
  try {
    final fs = FileSystemService.instance;
    await fs.ensureTagsFileInitialized(userId);
    await ensureDefaultTags(userId);
    final existing = await fs.readTagsFile(userId);
    final existingLower = existing
        .map((e) => normalizeTagName((e['name'] ?? '').toString()).toLowerCase())
        .where((name) => name.isNotEmpty)
        .toSet();
    final toAppend = <Map<String, String>>[];
    for (final tag in normalized) {
      if (!existingLower.add(tag.toLowerCase())) continue;
      final icon = (tag == '每时统计' || tag == '每时提醒') ? '⏱' : '🏷️';
      toAppend.add({
        'name': tag,
        'icon': icon,
        'icon_type': 'emoji',
      });
    }
    if (toAppend.isNotEmpty) {
      await fs.appendNewTags(userId, toAppend);
    }
  } catch (e) {
    _logger.warning('Failed to register inline user tags: $e');
  }
}

/// Get all tags
/// Maps to backend GET /tags
Future<List<TagModel>> getTags() async {
  _logger.info('getTags called');

  try {
    final userId = await UserStorage.getUserId();
    if (userId == null) {
      _logger.warning('No user ID found, returning empty tags list');
      return [];
    }

    final fileSystemService = FileSystemService.instance;

    // Ensure tags file is initialized
    await fileSystemService.ensureTagsFileInitialized(userId);

    // Local customization: make sure the "#每时统计" reminder tag exists.
    await ensureDefaultTags(userId);

    // Read tag definitions (name, icon, icon_type)
    final tagDefinitions = await fileSystemService.readTagsFile(userId);

    // Build TagModel list
    return tagDefinitions.map((tagDef) {
      final iconTypeStr = tagDef['icon_type'] as String? ?? 'emoji';
      TagIconType? iconType;
      if (iconTypeStr == 'svg') {
        iconType = TagIconType.svg;
      } else if (iconTypeStr == 'flutter_icon') {
        iconType = TagIconType.flutter_icon;
      } else {
        iconType = TagIconType.emoji;
      }

      return TagModel(
        name: tagDef['name'] as String? ?? '',
        icon: tagDef['icon'] as String?,
        iconType: iconType,
      );
    }).toList();
  } catch (e) {
    _logger.severe('Failed to fetch tags: $e');
    return [];
  }
}
