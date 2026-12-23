import 'dart:convert';

import 'package:color/data/services/event_bus_service.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/timeline_card_event_publisher.dart';
import 'package:color/domain/models/card_model.dart';
import 'package:color/domain/models/event_bus_message.dart';
import 'package:color/domain/models/tag_model.dart';
import 'package:color/utils/keyed_serial_queue.dart';
import 'package:color/utils/logger.dart';

final _logger = getLogger('TagService');

/// Raised when a tag operation fails validation (empty / duplicate / missing).
class TagOperationException implements Exception {
  TagOperationException(this.code);

  /// `empty`, `duplicate` or `missing`.
  final String code;

  @override
  String toString() => 'TagOperationException($code)';
}

/// Tag list CRUD shared by the timeline side panel.
///
/// Tag definitions live in `tags.json` (JSON Lines). Renaming or deleting a
/// tag also rewrites every card that carries it: card metadata, template tags
/// and inline `#标签` tokens in the body, so the tag does not reappear from
/// old card content.
class TagService {
  TagService._();

  static final TagService instance = TagService._();

  FileSystemService get _fs => FileSystemService.instance;

  /// Serializes tag mutations per account so overlapping rename / delete / add
  /// actions cannot rewrite the tag list and card files from stale state.
  final KeyedSerialQueue _mutations = KeyedSerialQueue();

  Future<List<Map<String, dynamic>>> listTags(String userId) async {
    await _fs.ensureTagsFileInitialized(userId);
    return _fs.readTagsFile(userId);
  }

  Future<void> addTag(String userId, String rawName) {
    return _mutations.run(userId, () => _addTagUnlocked(userId, rawName));
  }

  Future<void> _addTagUnlocked(String userId, String rawName) async {
    final name = normalizeTagName(rawName);
    if (name.isEmpty) throw TagOperationException('empty');
    await _fs.ensureTagsFileInitialized(userId);
    final existing = await _fs.readTagsFile(userId);
    final lower = name.toLowerCase();
    if (existing.any(
      (tag) => (tag['name']?.toString() ?? '').toLowerCase() == lower,
    )) {
      throw TagOperationException('duplicate');
    }
    await _fs.appendNewTags(userId, [
      {'name': name, 'icon': '🏷️', 'icon_type': 'emoji'},
    ]);
    EventBusService.instance.emitEvent(TagsChangedMessage(reason: 'added'));
  }

  /// Renames [oldRawName] to [newRawName] in the tag list and in every card
  /// that uses it. Returns the number of cards updated.
  Future<int> renameTag(
    String userId,
    String oldRawName,
    String newRawName,
  ) {
    return _mutations.run(
      userId,
      () => _renameTagUnlocked(userId, oldRawName, newRawName),
    );
  }

  Future<int> _renameTagUnlocked(
    String userId,
    String oldRawName,
    String newRawName,
  ) async {
    final oldName = normalizeTagName(oldRawName);
    final newName = normalizeTagName(newRawName);
    if (newName.isEmpty) throw TagOperationException('empty');
    if (oldName == newName) return 0;
    await _fs.ensureTagsFileInitialized(userId);
    final tags = await _fs.readTagsFile(userId);
    final hasOld = tags.any(
      (tag) => (tag['name']?.toString() ?? '') == oldName,
    );
    if (!hasOld) throw TagOperationException('missing');
    final lowerNew = newName.toLowerCase();
    if (tags.any(
      (tag) =>
          (tag['name']?.toString() ?? '') != oldName &&
          (tag['name']?.toString() ?? '').toLowerCase() == lowerNew,
    )) {
      throw TagOperationException('duplicate');
    }
    final nextTags = tags.map((tag) {
      final current = tag['name']?.toString() ?? '';
      if (current != oldName) return tag;
      return <String, dynamic>{...tag, 'name': newName};
    }).toList();
    await _fs.writeTagsFile(userId, nextTags);

    final updatedCards = await _rewriteCards(userId, (card) {
      return _rewriteCard(
        card,
        textTransform: (text) => renameHashtagInText(text, oldName, newName),
        tagTransform: (tag) => tag == oldName ? newName : tag,
        dropTags: false,
      );
    });
    EventBusService.instance.emitEvent(TagsChangedMessage(reason: 'renamed'));
    return updatedCards;
  }

  /// Deletes [rawName] from the tag list and removes it from every card.
  /// Returns the number of cards updated.
  Future<int> deleteTag(String userId, String rawName) {
    return _mutations.run(userId, () => _deleteTagUnlocked(userId, rawName));
  }

  Future<int> _deleteTagUnlocked(String userId, String rawName) async {
    final name = normalizeTagName(rawName);
    if (name.isEmpty) throw TagOperationException('empty');
    await _fs.ensureTagsFileInitialized(userId);
    final tags = await _fs.readTagsFile(userId);
    if (!tags.any((tag) => (tag['name']?.toString() ?? '') == name)) {
      throw TagOperationException('missing');
    }
    final nextTags = tags
        .where((tag) => (tag['name']?.toString() ?? '') != name)
        .toList();
    await _fs.writeTagsFile(userId, nextTags);

    final updatedCards = await _rewriteCards(userId, (card) {
      return _rewriteCard(
        card,
        textTransform: (text) => removeHashtagFromText(text, name),
        tagTransform: (tag) => tag,
        dropTags: true,
        removedTag: name,
      );
    });
    EventBusService.instance.emitEvent(TagsChangedMessage(reason: 'removed'));
    return updatedCards;
  }

  Future<int> _rewriteCards(
    String userId,
    CardData? Function(CardData card) rewrite,
  ) async {
    final paths = await _fs.listAllCardFiles(userId);
    var changed = 0;
    var processed = 0;
    for (final path in paths) {
      final cardId = _fs.factIdFromCardPath(path);
      if (cardId == null) continue;
      try {
        final card = await _fs.readCardFile(userId, cardId);
        if (card == null) continue;
        final updated = rewrite(card);
        if (updated == null) continue;
        final saved = await _fs.updateCardFile(userId, cardId, (_) => updated);
        if (saved == null) continue;
        changed++;
        try {
          await emitTimelineCardUpdated(
            userId: userId,
            cardId: cardId,
            cardData: saved,
          );
        } catch (e) {
          _logger.warning('Failed to emit card update for $cardId: $e');
        }
      } catch (e) {
        _logger.severe('Failed to rewrite tag on card $path: $e');
      }
      processed++;
      if (processed % 20 == 0) {
        // Yield to the event loop between small batches so a large library
        // does not freeze the timeline while tags are rewritten.
        await Future<void>.delayed(Duration.zero);
      }
    }
    return changed;
  }

  CardData? _rewriteCard(
    CardData card, {
    required String Function(String text) textTransform,
    required String Function(String tag) tagTransform,
    required bool dropTags,
    String? removedTag,
  }) {
    var changed = false;

    final oldTags = normalizeTagList(card.tags);
    final nextTags = <String>[];
    final seen = <String>{};
    for (final tag in oldTags) {
      if (dropTags && removedTag != null && tag == removedTag) {
        changed = true;
        continue;
      }
      final mapped = tagTransform(tag);
      if (mapped != tag) changed = true;
      if (seen.add(mapped.toLowerCase())) {
        nextTags.add(mapped);
      } else {
        changed = true;
      }
    }

    String? nextFact = card.fact;
    if (card.fact != null && card.fact!.isNotEmpty) {
      final transformed = textTransform(card.fact!);
      if (transformed != card.fact) {
        changed = true;
        nextFact = transformed;
      }
    }

    final nextConfigs = <UiConfig>[];
    for (final config in card.uiConfigs) {
      final data = _rewriteMap(
        config.data,
        textTransform: textTransform,
        tagTransform: tagTransform,
        dropTags: dropTags,
        removedTag: removedTag,
        onChanged: () => changed = true,
      );
      nextConfigs.add(UiConfig(templateId: config.templateId, data: data));
    }

    if (!changed) return null;
    return card.copyWith(
      tags: nextTags,
      fact: nextFact,
      uiConfigs: nextConfigs,
    );
  }

  Map<String, dynamic> _rewriteMap(
    Map<String, dynamic> source, {
    required String Function(String text) textTransform,
    required String Function(String tag) tagTransform,
    required bool dropTags,
    required String? removedTag,
    required void Function() onChanged,
  }) {
    final result = <String, dynamic>{};
    for (final entry in source.entries) {
      final key = entry.key;
      final value = entry.value;
      if (key == 'tags' && value is List) {
        final next = <String>[];
        final seen = <String>{};
        for (final item in value) {
          final tag = normalizeTagName(item.toString());
          if (tag.isEmpty) continue;
          if (dropTags && removedTag != null && tag == removedTag) {
            onChanged();
            continue;
          }
          final mapped = tagTransform(tag);
          if (mapped != tag) onChanged();
          if (seen.add(mapped.toLowerCase())) {
            next.add(mapped);
          } else {
            onChanged();
          }
        }
        result[key] = next;
        continue;
      }
      if (key == 'rich_content' && value is String && value.isNotEmpty) {
        final rewritten = _rewriteRichContent(value, textTransform, onChanged);
        result[key] = rewritten;
        continue;
      }
      result[key] = _rewriteValue(value, textTransform, onChanged);
    }
    return result;
  }

  Object? _rewriteValue(
    Object? value,
    String Function(String text) textTransform,
    void Function() onChanged,
  ) {
    if (value is String) {
      final transformed = textTransform(value);
      if (transformed != value) onChanged();
      return transformed;
    }
    if (value is List) {
      return value
          .map((item) => _rewriteValue(item, textTransform, onChanged))
          .toList();
    }
    if (value is Map) {
      final result = <String, dynamic>{};
      for (final entry in value.entries) {
        result[entry.key.toString()] =
            _rewriteValue(entry.value, textTransform, onChanged);
      }
      return result;
    }
    return value;
  }

  String _rewriteRichContent(
    String raw,
    String Function(String text) textTransform,
    void Function() onChanged,
  ) {
    try {
      final decoded = jsonDecode(raw);
      final transformed = _rewriteValue(decoded, textTransform, onChanged);
      return jsonEncode(transformed);
    } catch (_) {
      final transformed = textTransform(raw);
      if (transformed != raw) onChanged();
      return transformed;
    }
  }
}
