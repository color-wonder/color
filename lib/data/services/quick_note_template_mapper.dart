import 'package:color/agent/skills/manage_timeline_card/timeline_templates.dart';

/// Maps a plain quick-note into the `uiConfigs` data of a native card
/// template. Only templates whose required fields can be filled directly
/// from the raw note (without AI) are supported for manual selection;
/// everything else is left to AI enrichment ([QuickNoteEnrichService]).
abstract final class QuickNoteTemplateMapper {
  static const String classicTemplateId = 'classic_card';

  /// Templates the editor lets the user pick manually.
  static const List<String> manualTemplateIds = [
    classicTemplateId,
    'snippet',
    'article',
    'quote',
    'task',
  ];

  static bool supportsManual(String templateId) =>
      manualTemplateIds.contains(templateId);

  /// Builds the uiConfig data map for [templateId] from the raw note.
  /// Keeps the original text / rich content / media / tags alongside the
  /// template fields so the classic content is never lost.
  static Map<String, dynamic> buildData({
    required String templateId,
    required String text,
    required String title,
    required List<String> tags,
    required List<String> imageUris,
    required List<String> videoUris,
    required String? richContent,
    required String cardId,
  }) {
    if (!supportsManual(templateId)) {
      throw ArgumentError('Unsupported quick note template: $templateId');
    }
    final base = <String, dynamic>{
      'content': text,
      if (richContent != null) 'rich_content': richContent,
      'images': imageUris,
      if (videoUris.isNotEmpty) 'videos': videoUris,
      'tags': tags,
      'status': 'completed',
      'card_id': cardId,
    };
    switch (templateId) {
      case classicTemplateId:
        return base;
      case 'snippet':
        return {...base, 'text': text, 'style': 'default'};
      case 'article':
        return {
          ...base,
          'title': title,
          'body': text,
          if (imageUris.isNotEmpty) 'image_url': imageUris.first,
        };
      case 'quote':
        return {...base, 'content': text};
      case 'task':
        return {
          ...base,
          'title': title,
          'is_completed': false,
          'subtasks': _parseSubtasks(text),
        };
      default:
        throw ArgumentError('Unsupported quick note template: $templateId');
    }
  }

  /// Validates [data] against the shared template schema (classic is always
  /// accepted as it carries the raw note payload).
  static bool isValidFor(String templateId, Map<String, dynamic> data) {
    if (templateId == classicTemplateId) return true;
    try {
      validateTemplateData(templateId, data);
      return true;
    } on ArgumentError {
      return false;
    }
  }

  /// Pulls markdown checklist lines (`- [ ]` / `- [x]`) into task subtasks.
  static List<Map<String, dynamic>> _parseSubtasks(String text) {
    final result = <Map<String, dynamic>>[];
    for (final rawLine in text.split(RegExp(r'\r?\n'))) {
      final match =
          RegExp(r'^[-*]\s*\[( |x|X)\]\s*(.+)$').firstMatch(rawLine.trim());
      if (match == null) continue;
      result.add({
        'title': match.group(2)!.trim(),
        'completed': match.group(1)!.toLowerCase() == 'x',
      });
    }
    return result;
  }
}
