import 'dart:async';

import 'package:dart_agent_core/dart_agent_core.dart';
import 'package:logging/logging.dart';
import 'package:color/domain/models/agent_definitions.dart';
import 'package:color/domain/models/llm_config.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/agent/prompt_registry.dart';
import 'package:color/agent/prompt_catalog.dart';
import 'package:color/utils/durations.dart';

/// Quick-note helpers: AI polishing of the text currently being edited.
class QuickNoteService {
  QuickNoteService._();

  static final QuickNoteService instance = QuickNoteService._();

  final Logger _logger = getLogger('QuickNoteService');

  /// Returns a polished version of [text]. The caller replaces the editor
  /// content with the result (keeping its own undo snapshot).
  Future<String> polish(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Empty text');
    }

    final config = await UserStorage.getAgentLLMConfig(
      AgentDefinitions.chatAgent,
      defaultClientKey: LLMConfig.defaultClientKey,
    );
    if (!config.isValid) {
      throw StateError(UserStorage.l10n.invalidConfigurationWarning);
    }

    final resources = await UserStorage.buildLLMResources(config);
    final response = await resources.client.generate(
      [
        SystemMessage(
          PromptRegistry.instance.resolve(
            'quick_note_polish',
            quickNotePolishPrompt,
          ),
        ),
        UserMessage([TextPart(trimmed)]),
      ],
      modelConfig: resources.modelConfig,
    ).timeout(AppDurations.sec60);
    final polished = response.textOutput?.trim() ?? '';
    if (polished.isEmpty) {
      throw StateError('Empty response from model');
    }
    if (polished == trimmed) {
      _logger.warning('Quick note polish returned identical text');
    }
    _logger.fine(
      'Quick note polished (${trimmed.length} -> ${polished.length} chars)',
    );
    return polished;
  }
}
