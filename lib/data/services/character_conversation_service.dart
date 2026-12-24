import 'package:flutter/foundation.dart';
import 'package:color/data/services/agent_foreground_task_tracker.dart';
import 'package:color/data/services/local_task_executor.dart';
import 'package:color/data/services/persona_chat_service.dart';
import 'package:color/db/app_database.dart';
import 'package:color/utils/durations.dart';
import 'package:color/utils/logger.dart';

class CharacterConversationService {
  CharacterConversationService._({
    required PersonaChatService chatService,
    required LocalTaskExecutor taskExecutor,
    required DateTime Function() clock,
    required Duration settleDelay,
    Future<void> Function(String taskId)? trackForegroundTask,
  })  : _chatService = chatService,
        _taskExecutor = taskExecutor,
        _clock = clock,
        _settleDelay = settleDelay,
        _trackForegroundTask = trackForegroundTask ?? _defaultTrackForegroundTask;

  static final CharacterConversationService instance =
      CharacterConversationService._(
    chatService: PersonaChatService.instance,
    taskExecutor: LocalTaskExecutor.instance,
    clock: DateTime.now,
    settleDelay: AppDurations.sec1,
  );

  @visibleForTesting
  factory CharacterConversationService.forTesting({
    required PersonaChatService chatService,
    required LocalTaskExecutor taskExecutor,
    DateTime Function()? clock,
    Duration settleDelay = AppDurations.sec1,
    Future<void> Function(String taskId)? trackForegroundTask,
  }) {
    return CharacterConversationService._(
      chatService: chatService,
      taskExecutor: taskExecutor,
      clock: clock ?? DateTime.now,
      settleDelay: settleDelay,
      trackForegroundTask: trackForegroundTask ?? (_) async {},
    );
  }

  static const taskType = 'character_conversation_task';
  static final _logger = getLogger('CharacterConversationService');

  final PersonaChatService _chatService;
  final LocalTaskExecutor _taskExecutor;
  final DateTime Function() _clock;
  final Duration _settleDelay;
  final Future<void> Function(String taskId) _trackForegroundTask;

  static Future<void> _defaultTrackForegroundTask(String taskId) async {
    if (!AppDatabase.isInitialized) return;
    try {
      await AgentForegroundTaskTracker.instance.trackTask(taskId);
    } catch (e) {
      _logger.warning('Failed to track conversation task $taskId: $e');
    }
  }

  static String taskBizId(String characterId) =>
      'character_conversation:$characterId';

  Future<int> sendUserMessage({
    required String userId,
    required String characterId,
    required String content,
    DateTime? timestamp,
  }) async {
    final text = content.trim();
    if (text.isEmpty) {
      throw ArgumentError.value(content, 'content', 'Message cannot be empty.');
    }
    final sentAt = timestamp ?? _clock();
    final messageId = await _chatService.addUserMessage(
      characterId,
      text,
      timestamp: sentAt,
      userId: userId,
    );
    await schedulePendingReply(
      userId: userId,
      characterId: characterId,
      delay: _settleDelay,
    );
    return messageId;
  }

  Future<int> sendUserImageMessage({
    required String userId,
    required String characterId,
    required String imagePath,
    DateTime? timestamp,
  }) async {
    final path = imagePath.trim();
    if (path.isEmpty) {
      throw ArgumentError.value(
        imagePath,
        'imagePath',
        'Image path cannot be empty.',
      );
    }
    final sentAt = timestamp ?? _clock();
    final messageId = await _chatService.addUserImageMessage(
      characterId,
      path,
      timestamp: sentAt,
      userId: userId,
    );
    await schedulePendingReply(
      userId: userId,
      characterId: characterId,
      delay: _settleDelay,
    );
    return messageId;
  }

  /// Ensures pending direct messages have one durable conversation task.
  ///
  /// Initiative uses this as a recovery path when it observes an unclaimed
  /// user message before deciding whether to speak.
  Future<void> schedulePendingReply({
    required String userId,
    required String characterId,
    Duration delay = Duration.zero,
  }) async {
    final scheduledAt = _clock().add(delay).millisecondsSinceEpoch ~/ 1000;
    final taskId = await _taskExecutor.enqueueOrRescheduleTask(
      userId: userId,
      taskType: taskType,
      payload: {'character_id': characterId},
      bizId: taskBizId(characterId),
      scheduledAt: scheduledAt,
      maxRetries: 3,
    );
    await _trackForegroundTask(taskId);
  }

  /// Restores a missing conversation task without changing the debounce time
  /// of one that is already pending or processing.
  Future<void> ensurePendingReplyScheduled({
    required String userId,
    required String characterId,
  }) async {
    final bizId = taskBizId(characterId);
    final alreadyScheduled = await _taskExecutor.hasActiveTask(
      taskType: taskType,
      bizId: bizId,
    );
    if (alreadyScheduled) return;

    final taskId = await _taskExecutor.enqueueOrRescheduleTask(
      userId: userId,
      taskType: taskType,
      payload: {'character_id': characterId},
      bizId: bizId,
      scheduledAt: _clock().millisecondsSinceEpoch ~/ 1000,
      maxRetries: 3,
    );
    await _trackForegroundTask(taskId);
  }

  /// Rebuilds missing durable tasks from workspace-authoritative inbox state.
  ///
  /// This closes the crash window between appending a user message and
  /// enqueueing its SQLite task, and also restores work after the task cache is
  /// recreated.
  Future<void> reconcilePendingReplies({required String userId}) async {
    final characterIds =
        await _chatService.getCharactersWithPendingUserMessages(userId: userId);
    for (final characterId in characterIds) {
      await ensurePendingReplyScheduled(
        userId: userId,
        characterId: characterId,
      );
    }
  }
}
