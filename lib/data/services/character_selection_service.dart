import 'dart:math';
import 'package:dart_agent_core/dart_agent_core.dart';
import 'package:logging/logging.dart';
import 'package:color/domain/models/character_model.dart';
import 'package:color/data/services/character_service.dart';
import 'package:color/utils/logger.dart';
import 'package:color/agent/prompt_registry.dart';

/// Selects characters to comment on a given input.
///
/// - [selectCharacter]: lightweight keyword-matching for single-character
///   scenarios (reprocess, explicit triggers). No LLM call.
/// - [selectMultipleCharacters]: LLM-based selection for multi-character
///   interaction on new records. One short LLM call decides which characters
///   should participate.
class CharacterSelectionService {
  static final Logger _logger = getLogger('CharacterSelectionService');

  // ---------------------------------------------------------------------------
  // Single-character selection (keyword-based, no LLM) — original logic
  // ---------------------------------------------------------------------------

  /// Select the best character for the given input content.
  /// Falls back to weighted-random if no clear winner.
  static Future<CharacterModel?> selectCharacter({
    required String userId,
    required String inputContent,
    required String factId,
  }) async {
    final characters = await CharacterService.instance.getAllCharacters(userId);
    final enabled = characters.where((c) => c.enabled).toList();

    if (enabled.isEmpty) return null;
    if (enabled.length == 1) return enabled.first;

    // Score each character against the input
    final scores = <String, double>{};
    for (final char in enabled) {
      scores[char.id] = _scoreAffinity(char, inputContent);
    }

    // Find the max score
    final maxScore = scores.values.reduce(max);

    // If there's a clear winner (score > 0 and at least 2x the average),
    // pick that character. Otherwise, do weighted-random.
    final avgScore =
        scores.values.reduce((a, b) => a + b) / scores.values.length;

    if (maxScore > 0 && maxScore >= avgScore * 1.5) {
      // Clear affinity match
      final winnerId =
          scores.entries.firstWhere((e) => e.value == maxScore).key;
      final winner = enabled.firstWhere((c) => c.id == winnerId);
      _logger
          .info('Selected ${winner.name} (score: $maxScore) for fact $factId');
      return winner;
    }

    // Weighted random: higher scores = higher probability, but everyone
    // has a chance. This prevents the same character from always winning.
    return _weightedRandom(enabled, scores, factId);
  }

  /// Score how well a character matches the input content.
  /// Higher = better match. Uses tags + persona keywords.
  static double _scoreAffinity(CharacterModel char, String content) {
    final lower = content.toLowerCase();
    var score = 0.0;

    // 1. Tag matching (tags are the primary signal)
    for (final tag in char.tags) {
      if (lower.contains(tag.toLowerCase())) {
        score += 3.0;
      }
    }

    // 2. Extract interest keywords from the dedicated interest filter.
    // Legacy characters may still have this embedded in persona, so keep a
    // fallback for compatibility.
    final interestKeywords = _extractInterestKeywords(
      char.interestFilter?.trim().isNotEmpty == true
          ? char.interestFilter!
          : char.persona,
    );
    for (final keyword in interestKeywords) {
      if (lower.contains(keyword.toLowerCase())) {
        score += 2.0;
      }
    }

    // 3. Emotional tone matching
    score += _emotionalAffinity(char, lower);

    return score;
  }

  /// Extract keywords from a character interest filter or legacy persona text.
  static List<String> _extractInterestKeywords(String text) {
    final keywords = <String>[];

    if (!text.contains('\n') && !text.contains('#')) {
      return _tokenizeInterestKeywords(text);
    }

    // Look for "PKM Interest Filter" or "Focus on" sections in legacy
    // personas created before interest_filter was stored separately.
    final filterMatch = RegExp(
      r'(?:PKM Interest Filter|Focus on)[:\s]*(.*?)(?:\n#|\n\n|$)',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(text);

    if (filterMatch != null) {
      final filterText = filterMatch.group(1) ?? '';
      keywords.addAll(_tokenizeInterestKeywords(filterText));
    } else {
      keywords.addAll(_tokenizeInterestKeywords(text));
    }

    return keywords;
  }

  static List<String> _tokenizeInterestKeywords(String text) {
    return text
        .replaceAll(RegExp(r'[,;.!?()、，。；：！？（）]'), ' ')
        .replaceAll('和', ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 1)
        .where((w) => !_stopWords.contains(w.toLowerCase()))
        .toList();
  }

  /// Score emotional affinity between character and content tone.
  static double _emotionalAffinity(CharacterModel char, String lowerContent) {
    final charLower = '${char.name} ${char.tags.join(' ')}'.toLowerCase();
    var score = 0.0;

    // Health/fatigue signals → caring characters
    if (_matchesAny(lowerContent, _healthSignals)) {
      if (_matchesAny(charLower, ['care', 'health', 'warmth', '关心', '健康'])) {
        score += 4.0;
      }
    }

    // Venting/frustration signals → bestie characters
    if (_matchesAny(lowerContent, _ventingSignals)) {
      if (_matchesAny(
          charLower, ['bestie', 'venting', 'company', '闺蜜', '吐槽'])) {
        score += 4.0;
      }
    }

    // Reflective/philosophical signals → mentor characters
    if (_matchesAny(lowerContent, _reflectiveSignals)) {
      if (_matchesAny(
          charLower, ['wisdom', 'mentor', 'validation', '导师', '智慧'])) {
        score += 4.0;
      }
    }

    // Emotional/nostalgic signals → poetic characters
    if (_matchesAny(lowerContent, _emotionalSignals)) {
      if (_matchesAny(
          charLower, ['beauty', 'nostalgia', 'distant', '诗意', '月光'])) {
        score += 4.0;
      }
    }

    return score;
  }

  static bool _matchesAny(String text, List<String> patterns) {
    return patterns.any((p) => text.contains(p));
  }

  /// Weighted random selection. Characters with higher scores are more
  /// likely to be picked, but all enabled characters have a base chance.
  static CharacterModel _weightedRandom(
    List<CharacterModel> characters,
    Map<String, double> scores,
    String factId,
  ) {
    // Give everyone a base weight of 1.0 so no one is excluded
    final weights = characters.map((c) {
      return 1.0 + (scores[c.id] ?? 0.0);
    }).toList();

    final totalWeight = weights.reduce((a, b) => a + b);
    final rng = Random(factId.hashCode);
    var roll = rng.nextDouble() * totalWeight;

    for (var i = 0; i < characters.length; i++) {
      roll -= weights[i];
      if (roll <= 0) {
        _logger.info(
            'Weighted-random selected ${characters[i].name} for fact $factId');
        return characters[i];
      }
    }

    return characters.last;
  }

  // --- Signal word lists ---

  static const _healthSignals = [
    'tired',
    'exhausted',
    'sick',
    'headache',
    'sleep',
    'insomnia',
    'hospital',
    'doctor',
    'medicine',
    'pain',
    'fever',
    'cold',
    '累',
    '困',
    '生病',
    '头疼',
    '失眠',
    '医院',
    '吃药',
    '发烧',
    '感冒',
    '加班',
    '熬夜',
    '疲惫',
    '身体',
  ];

  static const _ventingSignals = [
    'angry',
    'annoyed',
    'frustrated',
    'hate',
    'ugh',
    'wtf',
    'unfair',
    'stupid',
    'ridiculous',
    'done with',
    'fed up',
    'pissed',
    '烦',
    '气死',
    '无语',
    '崩溃',
    '受不了',
    '讨厌',
    '垃圾',
    '傻逼',
    '操',
    '吐了',
    '服了',
    '离谱',
  ];

  static const _reflectiveSignals = [
    'thinking about',
    'wondering',
    'realize',
    'perspective',
    'growth',
    'decision',
    'career',
    'future',
    'meaning',
    'purpose',
    'goal',
    '思考',
    '反思',
    '成长',
    '方向',
    '意义',
    '目标',
    '选择',
    '人生',
    '职业',
    '未来',
  ];

  static const _emotionalSignals = [
    'miss',
    'remember',
    'nostalgia',
    'rain',
    'sunset',
    'music',
    'lonely',
    'quiet',
    'dream',
    'memory',
    'beautiful',
    'melancholy',
    '想念',
    '回忆',
    '孤独',
    '安静',
    '梦',
    '月亮',
    '雨',
    '夕阳',
    '音乐',
    '美',
    '忧伤',
    '感慨',
  ];

  static const _stopWords = {
    'the',
    'and',
    'for',
    'that',
    'this',
    'with',
    'from',
    'about',
    'into',
    'like',
    'just',
    'only',
    'also',
    'more',
    'than',
    'when',
    'will',
    'what',
    'which',
    'their',
    'them',
    'they',
    'have',
    'been',
    'focus',
    'ignore',
    'unless',
    'based',
    'user',
  };

  // ---------------------------------------------------------------------------
  // Multi-character selection (LLM-based)
  // ---------------------------------------------------------------------------

  /// Use an LLM call to decide which characters should comment on this input.
  /// Returns 1–N characters. The prompt nudges the router toward multiple
  /// distinct voices when the user allows them, but it still respects the
  /// model's choice when only one character is appropriate.
  static Future<List<CharacterModel>> selectMultipleCharacters({
    required String userId,
    required String inputContent,
    required String factId,
    required LLMClient client,
    required ModelConfig modelConfig,
    int maxCharacters = 3,
  }) async {
    final characters = await CharacterService.instance.getAllCharacters(userId);
    final enabled = characters.where((c) => c.enabled).toList();

    if (enabled.isEmpty) return [];
    if (enabled.length == 1) return [enabled.first];

    // Try LLM-based selection
    try {
      final selected = await _llmSelectCharacters(
        client: client,
        modelConfig: modelConfig,
        characters: enabled,
        inputContent: inputContent,
        maxCharacters: maxCharacters,
      );
      if (selected.isNotEmpty) {
        _logger.info(
            'LLM selected ${selected.length} characters for fact $factId: '
            '${selected.map((c) => c.name).join(', ')}');
        return selected;
      }
    } catch (e) {
      _logger.warning('LLM character selection failed, falling back: $e');
    }

    // Fallback: score all enabled characters and take up to maxCharacters
    // so multi-character mode still produces multiple voices when LLM routing
    // fails or returns unparseable output.
    final scored = enabled
        .map((c) => MapEntry(c, _scoreAffinity(c, inputContent)))
        .toList()
      ..sort((a, b) {
        final cmp = b.value.compareTo(a.value);
        if (cmp != 0) return cmp;
        if (a.key.isPrimaryCompanion != b.key.isPrimaryCompanion) {
          return a.key.isPrimaryCompanion ? -1 : 1;
        }
        return a.key.id.compareTo(b.key.id);
      });
    final fallbackCount = min(maxCharacters, scored.length);
    return scored.take(fallbackCount).map((e) => e.key).toList();
  }

  /// One-shot LLM call to pick which characters should respond.
  static Future<List<CharacterModel>> _llmSelectCharacters({
    required LLMClient client,
    required ModelConfig modelConfig,
    required List<CharacterModel> characters,
    required String inputContent,
    int maxCharacters = 3,
  }) async {
    // Build a concise character list for the prompt
    final charDescriptions = StringBuffer();
    for (final c in characters) {
      final tags = c.tags.isNotEmpty ? ' [${c.tags.join(', ')}]' : '';
      final interest = c.interestFilter != null && c.interestFilter!.isNotEmpty
          ? ' — ${c.interestFilter}'
          : '';
      charDescriptions
          .writeln('- id: "${c.id}", name: "${c.name}"$tags$interest');
    }

    final truncatedInput = inputContent.length > 500
        ? '${inputContent.substring(0, 500)}...'
        : inputContent;

    final targetCount = min(maxCharacters, characters.length);
    final prompt = PromptRegistry.instance.resolve(
        'character_selection',
        '选择哪些角色应该评论用户的这条记录。\n'
        '用户最多允许 $targetCount 条角色评论。这是多角色设置，当多个角色能给出有意义的差异化反应时，优先挑选 2-$targetCount 个不同的声音。\n'
        '不要默认只选最合适的一个角色。只有当记录明显狭窄、私密，或更多角色会显得重复时，才只选一个。\n'
        '按契合度从高到低排列所选角色。不要包含反应会重复或牵强的角色。\n\n'
        '角色列表：\n$charDescriptions\n'
        '用户记录：\n"$truncatedInput"\n\n'
        '只回复用逗号分隔的 ID，如 id1,id2。不要解释。',
        variables: {
          'characterList': charDescriptions.toString(),
          'targetCount': targetCount.toString(),
          'userInput': truncatedInput,
        });

    final selectionConfig = ModelConfig(
      model: modelConfig.model,
      maxTokens: 1024,
      extra: modelConfig.extra,
    );

    final response = await client.generate(
      [
        SystemMessage(
            '你是角色路由助手，只回复逗号分隔的角色 ID（例如 2,3,5），不要输出其他解释。'),
        UserMessage([TextPart(prompt)]),
      ],
      modelConfig: selectionConfig,
    );

    // Extract the text response
    final text = response.textOutput;
    if (text == null || text.isEmpty) return [];

    // Parse comma-separated IDs (or names as fallback)
    final tokens = _parseIdList(text);
    if (tokens.isEmpty) return [];

    // Map IDs (or character names) back to character models, preserving order
    final selected = <CharacterModel>[];
    for (final token in tokens) {
      final normalized = token.toLowerCase();
      final byId = characters.where((c) => c.id.toLowerCase() == normalized);
      final match = byId.isNotEmpty
          ? byId
          : characters.where((c) => c.name.toLowerCase() == normalized);
      if (match.isNotEmpty && !selected.contains(match.first)) {
        selected.add(match.first);
      }
    }

    return selected.take(maxCharacters).toList();
  }

  /// Parse comma/newline/Chinese-punctuation separated IDs from LLM output.
  /// Tolerant of whitespace, quotes, numbering prefixes, and markdown fences.
  static List<String> _parseIdList(String text) {
    var cleaned = text.trim();
    // Strip markdown code fences if present
    cleaned = cleaned.replaceAll(RegExp(r'^```\w*\n?'), '');
    cleaned = cleaned.replaceAll(RegExp(r'\n?```$'), '');
    cleaned = cleaned.trim();
    // Strip surrounding brackets/quotes if the model wrapped them
    cleaned = cleaned.replaceAll(RegExp(r'[\[\]"`「」' "'" r']'), '');
    // Split by English/Chinese commas, semicolons, pipes, or newlines
    return cleaned
        .split(RegExp(r'[,，、;；|\n]+'))
        .map((s) => s
            .trim()
            .replaceFirst(RegExp(r'^[-*•]\s*'), '')
            .replaceFirst(RegExp(r'^id\s*[:：=]\s*', caseSensitive: false), '')
            .trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }
}
