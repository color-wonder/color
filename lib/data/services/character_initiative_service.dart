import 'package:flutter/foundation.dart';
import 'package:color/data/services/local_task_executor.dart';
import 'package:color/data/services/character_service.dart';

class CharacterInitiativeService {
  CharacterInitiativeService._({
    required LocalTaskExecutor taskExecutor,
    required DateTime Function() clock,
  })  : _taskExecutor = taskExecutor,
        _clock = clock;

  static final CharacterInitiativeService instance =
      CharacterInitiativeService._(
    taskExecutor: LocalTaskExecutor.instance,
    clock: DateTime.now,
  );

  @visibleForTesting
  factory CharacterInitiativeService.forTesting({
    required LocalTaskExecutor taskExecutor,
    DateTime Function()? clock,
  }) {
    return CharacterInitiativeService._(
      taskExecutor: taskExecutor,
      clock: clock ?? DateTime.now,
    );
  }

  static const taskType = 'character_initiative_task';
  static const taskBizId = 'character_initiative_wake:primary';
  static String taskBizIdFor(String? characterId) =>
      characterId == null || characterId.trim().isEmpty
          ? taskBizId
          : 'character_initiative_wake:${characterId.trim()}';
  static const _bootstrapReason =
      'Restore your own ongoing rhythm of contact from recent interaction '
      'and memory.';

  final LocalTaskExecutor _taskExecutor;
  final DateTime Function() _clock;

  /// Ensures wake loops are scheduled for all enabled, non-muted friends
  /// (not just the primary companion), staggering non-primary friends slightly
  /// so startup does not burst LLM calls simultaneously.
  Future<void> ensureCompanionWake(String userId) async {
    final all = await CharacterService.instance.getAllCharacters(userId);
    final active = all.where((c) => c.enabled && !c.muted).toList();
    if (active.isEmpty) return;

    active.sort((a, b) {
      if (a.isPrimaryCompanion != b.isPrimaryCompanion) {
        return a.isPrimaryCompanion ? -1 : 1;
      }
      return a.id.compareTo(b.id);
    });

    for (var i = 0; i < active.length; i++) {
      final character = active[i];
      await ensureScheduled(
        userId: userId,
        characterId: character.id,
        initialDelay: Duration(minutes: i * 5),
      );
    }
  }

  /// Restores a companion's wake loop after an upgrade or restart.
  /// Existing pending or processing work is left at the time the character
  /// previously chose.
  Future<void> ensureScheduled({
    required String userId,
    String? characterId,
    Duration initialDelay = Duration.zero,
  }) async {
    final bizId = taskBizIdFor(characterId);
    final hasWake = await _taskExecutor.hasActiveTask(
      taskType: taskType,
      bizId: bizId,
    );
    if (hasWake) return;

    final wakeAt = _clock().add(initialDelay);
    await _enqueueWake(
      userId: userId,
      characterId: characterId,
      wakeAt: wakeAt,
      reason: _bootstrapReason,
    );
  }

  Future<void> scheduleNextWake({
    required String userId,
    String? characterId,
    required DateTime wakeAt,
    required String reason,
  }) async {
    final now = _clock();
    final normalizedReason = reason.trim();
    if (normalizedReason.isEmpty) {
      throw ArgumentError.value(reason, 'reason', 'Must not be empty.');
    }
    await _enqueueWake(
      userId: userId,
      characterId: characterId,
      // A short wake can become due while the model is still thinking. In
      // that case the character should wake immediately, not lose the loop.
      wakeAt: wakeAt.isAfter(now) ? wakeAt : now,
      reason: normalizedReason,
    );
  }

  /// Defers the current initiative task without losing its source or pending
  /// thought identity while Conversation owns an unanswered user turn.
  Future<void> scheduleConversationDeferredRetry({
    required String userId,
    required String characterId,
    required Map<String, dynamic> payload,
    required DateTime retryAt,
    required String reason,
  }) {
    final retryPayload = Map<String, dynamic>.from(payload)
      ..['character_id'] = characterId
      ..['wake_reason'] = reason;
    return _taskExecutor.enqueueOrRescheduleTask(
      userId: userId,
      taskType: taskType,
      payload: retryPayload,
      bizId: taskBizIdFor(characterId),
      scheduledAt: retryAt.millisecondsSinceEpoch ~/ 1000,
      maxRetries: 3,
    );
  }

  Future<void> _enqueueWake({
    required String userId,
    String? characterId,
    required DateTime wakeAt,
    required String reason,
  }) {
    final bizId = taskBizIdFor(characterId);
    return _taskExecutor.enqueueOrRescheduleTask(
      userId: userId,
      taskType: taskType,
      payload: {
        if (characterId != null && characterId.trim().isNotEmpty)
          'character_id': characterId.trim(),
        'source_event_id': 'character_wake:${wakeAt.microsecondsSinceEpoch}',
        'wake_reason': reason,
        'scheduled_wake_at': wakeAt.toIso8601String(),
      },
      bizId: bizId,
      scheduledAt: wakeAt.millisecondsSinceEpoch ~/ 1000,
      maxRetries: 3,
    );
  }
}
