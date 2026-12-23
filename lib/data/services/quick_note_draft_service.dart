import 'dart:convert';

import 'package:logging/logging.dart';

import 'package:color/utils/logger.dart';
import 'package:color/utils/pref_keys.dart';
import 'package:color/utils/user_storage.dart';

/// Unsaved quick-note text captured while the editor is open.
class QuickNoteDraft {
  const QuickNoteDraft({
    required this.richJson,
    required this.text,
    required this.hasMedia,
    required this.updatedAt,
    this.recordedAtMs,
    this.aiOrganize,
    this.enrichTemplate,
    this.templateId,
  });

  final String richJson;
  final String text;
  final bool hasMedia;
  final DateTime updatedAt;

  /// Back-filled record time chosen in the editor (null means "now").
  final int? recordedAtMs;

  /// Whether the editor was set to run background AI organization.
  final bool? aiOrganize;

  /// Whether the editor was set to auto-enrich the card template with AI.
  final bool? enrichTemplate;

  /// Template chosen in the editor when it differs from the default classic.
  final String? templateId;

  bool get isEmpty => text.trim().isEmpty && !hasMedia;

  Map<String, dynamic> toJson() => {
        'version': 1,
        'rich_json': richJson,
        'text': text,
        'has_media': hasMedia,
        'updated_at': updatedAt.toIso8601String(),
        if (recordedAtMs != null) 'recorded_at_ms': recordedAtMs,
        if (aiOrganize != null) 'ai_organize': aiOrganize,
        if (enrichTemplate != null) 'enrich_template': enrichTemplate,
        if (templateId != null) 'template_id': templateId,
      };

  factory QuickNoteDraft.fromJson(Map<String, dynamic> json) {
    return QuickNoteDraft(
      richJson: json['rich_json'] as String? ?? '',
      text: json['text'] as String? ?? '',
      hasMedia: json['has_media'] as bool? ?? false,
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.now(),
      recordedAtMs: (json['recorded_at_ms'] as num?)?.toInt(),
      aiOrganize: json['ai_organize'] as bool?,
      enrichTemplate: json['enrich_template'] as bool?,
      templateId: json['template_id'] as String?,
    );
  }
}

/// Persists the quick-note editor draft in device-local preferences so an
/// accidental dismissal does not lose what the user was typing.
///
/// The draft is keyed per account, excluded from backups (see
/// `PrefKeys.isDeviceLocalKey`) and cleared once the note is saved or the user
/// confirms discarding it.
class QuickNoteDraftService {
  QuickNoteDraftService._();

  static final QuickNoteDraftService instance = QuickNoteDraftService._();

  final Logger _logger = getLogger('QuickNoteDraftService');

  Future<QuickNoteDraft?> load() async {
    try {
      final key = await _draftKey();
      if (key == null) return null;
      final prefs = await UserStorage.sharedPrefs();
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final draft = QuickNoteDraft.fromJson(
        Map<String, dynamic>.from(decoded),
      );
      return draft.isEmpty ? null : draft;
    } catch (e) {
      _logger.warning('Failed to load quick note draft: $e');
      return null;
    }
  }

  Future<void> save({
    required String richJson,
    required String text,
    required bool hasMedia,
    int? recordedAtMs,
    bool? aiOrganize,
    bool? enrichTemplate,
    String? templateId,
  }) async {
    try {
      final key = await _draftKey();
      if (key == null) return;
      final prefs = await UserStorage.sharedPrefs();
      final draft = QuickNoteDraft(
        richJson: richJson,
        text: text,
        hasMedia: hasMedia,
        updatedAt: DateTime.now(),
        recordedAtMs: recordedAtMs,
        aiOrganize: aiOrganize,
        enrichTemplate: enrichTemplate,
        templateId: templateId,
      );
      if (draft.isEmpty) {
        await prefs.remove(key);
        return;
      }
      await prefs.setString(key, jsonEncode(draft.toJson()));
    } catch (e) {
      _logger.warning('Failed to save quick note draft: $e');
    }
  }

  Future<void> clear() async {
    try {
      final key = await _draftKey();
      if (key == null) return;
      final prefs = await UserStorage.sharedPrefs();
      await prefs.remove(key);
    } catch (e) {
      _logger.warning('Failed to clear quick note draft: $e');
    }
  }

  Future<String?> _draftKey() async {
    final userId = await UserStorage.getUserId();
    if (userId == null || userId.isEmpty) return null;
    return '${PrefKeys.quickNoteDraftPrefix}$userId';
  }
}
