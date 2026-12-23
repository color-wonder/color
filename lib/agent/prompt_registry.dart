import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:color/utils/pref_keys.dart';

/// A built-in prompt that can be viewed and overridden by the user.
class PromptDescriptor {
  const PromptDescriptor({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    this.defaultText = '',
    this.dynamic = false,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final String defaultText;

  /// True when the prompt contains runtime context appended by the app.
  /// Supported placeholders are written as `{{name}}`.
  final bool dynamic;
}

/// Stores user overrides for built-in prompts.
class PromptRegistry {
  PromptRegistry._();

  static final PromptRegistry instance = PromptRegistry._();


  final Map<String, String> _overrides = {};
  final Map<String, String> _capturedDefaults = {};
  final List<PromptDescriptor> _descriptors = [];
  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(PrefKeys.promptOverrides);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          for (final entry in decoded.entries) {
            final value = entry.value;
            if (value is String && value.isNotEmpty) {
              _overrides[entry.key.toString()] = value;
            }
          }
        }
      } catch (_) {}
    }
    _loaded = true;
  }

  void register(PromptDescriptor descriptor) {
    _descriptors.removeWhere((item) => item.id == descriptor.id);
    _descriptors.add(descriptor);
  }

  void registerDefault(String id, String text) {
    if (text.isNotEmpty) _capturedDefaults[id] = text;
  }

  List<PromptDescriptor> get descriptors {
    final result = List<PromptDescriptor>.from(_descriptors);
    result.sort((a, b) {
      final category = a.category.compareTo(b.category);
      if (category != 0) return category;
      return a.title.compareTo(b.title);
    });
    return result;
  }

  String? overrideFor(String id) => _overrides[id];

  String defaultTextFor(String id) {
    for (final descriptor in _descriptors) {
      if (descriptor.id == id && descriptor.defaultText.isNotEmpty) {
        return descriptor.defaultText;
      }
    }
    return _capturedDefaults[id] ?? '';
  }

  bool hasOverride(String id) => _overrides.containsKey(id);

  Future<void> setOverride(String id, String text) async {
    final normalized = text.trimRight();
    if (normalized.isEmpty) {
      await reset(id);
      return;
    }
    _overrides[id] = normalized;
    await _persist();
  }

  Future<void> reset(String id) async {
    _overrides.remove(id);
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(PrefKeys.promptOverrides, jsonEncode(_overrides));
  }

  /// Returns the user's override (with `{{variables}}` substituted) or the
  /// built-in prompt (also substituted) so runtime placeholders never leak to
  /// the model when no override exists.
  String resolve(
    String id,
    String defaultPrompt, {
    Map<String, String> variables = const {},
  }) {
    _capturedDefaults.putIfAbsent(id, () => defaultPrompt);
    final override = _overrides[id];
    var result = override ?? defaultPrompt;
    variables.forEach((key, value) {
      result = result.replaceAll('{{$key}}', value);
    });
    return result;
  }

  /// Keeps the latest runtime default for prompts whose default text is built
  /// dynamically. Used by the management page to show the effective prompt.
  void captureDefault(String id, String text) {
    if (text.isNotEmpty && !_capturedDefaults.containsKey(id)) {
      _capturedDefaults[id] = text;
    }
  }

  @visibleForTesting
  void resetForTesting() {
    _overrides.clear();
    _capturedDefaults.clear();
    _descriptors.clear();
    _loaded = false;
  }
}
