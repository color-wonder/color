import 'dart:io';
import 'dart:convert';

import 'package:logging/logging.dart';
import 'package:color/agent/memory_agent/memory_agent.dart';
import 'package:color/data/services/agent_activity_service.dart';
import 'package:color/domain/models/agent_definitions.dart';
import 'package:color/domain/models/llm_config.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/summary_store.dart';
import 'package:color/utils/time_context.dart';
import 'package:color/utils/user_storage.dart';
import 'package:path/path.dart' as path;

class _UserSyncState {
  final List<String> pendingFactIds = [];
  final List<String> pendingSummaryIds = [];
  bool isProcessing = false;
  bool isLoaded = false;
}

class MemorySyncService {
  static final MemorySyncService _instance = MemorySyncService._internal();
  static MemorySyncService get instance => _instance;

  final Logger _logger = Logger('MemorySyncService');

  MemorySyncService._internal();

  // State management per user
  final Map<String, _UserSyncState> _userStates = {};
  static const int _batchThreshold = 5;

  _UserSyncState _getState(String userId) {
    return _userStates.putIfAbsent(userId, () => _UserSyncState());
  }

  /// Handles a single memory sync task by accumulating fact IDs.
  /// When the batch threshold is reached, triggers asynchronous processing.
  Future<void> enqueueFact(String userId, String factId) async {
    final state = _getState(userId);

    // Load pending facts if this is the first call for this user
    if (!state.isLoaded) {
      await _loadPendingIds(userId);
      state.isLoaded = true;
    }

    state.pendingFactIds.add(factId);
    _logger.info(
        'Added fact $factId to memory sync queue for user $userId. Queue size: ${state.pendingFactIds.length}');

    // Persist after adding
    await _savePendingIds(userId);

    // Trigger processing if threshold reached and not already processing
    if (!state.isProcessing &&
        state.pendingFactIds.length + state.pendingSummaryIds.length >=
            _batchThreshold) {
      _logger.info(
          'Batch threshold reached for user $userId. Triggering async processing.');
      // Start processing in background (fire and forget)
      _processQueue(userId);
    }
  }

  /// Adds a standalone summary to the memory sync queue.
  Future<void> enqueueSummary(String userId, String summaryId) async {
    final state = _getState(userId);
    if (!state.isLoaded) {
      await _loadPendingIds(userId);
      state.isLoaded = true;
    }
    state.pendingSummaryIds.add(summaryId);
    _logger.info(
        'Added summary $summaryId to memory sync queue for user $userId. Queue size: ${state.pendingSummaryIds.length}');
    await _savePendingIds(userId);
    if (!state.isProcessing &&
        state.pendingFactIds.length + state.pendingSummaryIds.length >=
            _batchThreshold) {
      _logger.info(
          'Batch threshold reached for user $userId. Triggering async processing.');
      _processQueue(userId);
    }
  }

  /// Processes pending facts in the queue asynchronously.
  /// Handles concurrency using `isProcessing` flag per user.
  Future<void> _processQueue(String userId) async {
    final state = _getState(userId);
    if (state.isProcessing) return;

    state.isProcessing = true;

    try {
      AgentActivityService.instance.pushMessage(
        type: AgentActivityType.agent_start,
        title: 'Syncing User Memories',
        icon: '🧠',
        agentName: 'memory_sync_service',
        agentId: 'memory_sync',
        userId: userId,
      );

      while (state.pendingFactIds.isNotEmpty ||
          state.pendingSummaryIds.isNotEmpty) {
        // Take a snapshot of the current batch
        final factBatch = List<String>.from(state.pendingFactIds);
        final summaryBatch = List<String>.from(state.pendingSummaryIds);

        _logger.info(
            'Processing batch of ${factBatch.length} facts and ${summaryBatch.length} summaries for user $userId...');

        final facts = <Map<String, dynamic>>[];
        final fileSystem = FileSystemService.instance;

        for (final factId in factBatch) {
          // The card's own `fact` field is the source-of-truth user input
          // (text + meaningful attachment content). Cards created through
          // SuperAgent have no Facts file, so read the card directly.
          final card = await fileSystem.readCardFile(userId, factId);
          final factText = card?.fact?.trim() ?? '';
          if (card == null || factText.isEmpty) {
            _logger.warning('No card.fact to sync for: $factId');
            continue;
          }

          final contentBuffer = StringBuffer();
          contentBuffer.writeln("<user_fact>");
          contentBuffer.writeln('ID: $factId');
          if (card.timestamp > 0) {
            contentBuffer.writeln(
                "Published Time: ${formatLocalDateTimeWithZone(DateTime.fromMillisecondsSinceEpoch(card.timestamp * 1000))}");
          }
          contentBuffer.writeln('User Original Content:');
          contentBuffer.writeln(factText);
          contentBuffer.writeln("</user_fact>");

          facts.add({
            'id': factId,
            'content': contentBuffer.toString(),
          });
        }

        for (final summaryId in summaryBatch) {
          final record =
              await SummaryStore.instance.readSummary(userId, summaryId);
          final summaryText = record?.content.trim() ?? '';
          if (record == null || summaryText.isEmpty) {
            _logger.warning('No summary content to sync for: $summaryId');
            continue;
          }
          final contentBuffer = StringBuffer();
          contentBuffer.writeln('<user_summary>');
          contentBuffer.writeln('ID: ${record.id}');
          contentBuffer.writeln('Type: ${record.ruleName}');
          contentBuffer.writeln('Period: ${record.periodLabel}');
          contentBuffer.writeln(
            'Generated At: ${formatLocalDateTimeWithZone(record.generatedAt)}',
          );
          contentBuffer.writeln('Summary Content:');
          contentBuffer.writeln(summaryText);
          contentBuffer.writeln('</user_summary>');
          facts.add({
            'id': summaryId,
            'content': contentBuffer.toString(),
          });
        }

        if (facts.isNotEmpty) {
          await _processBatch(userId, facts);
        }

        // Only clear successfully processed items from the queue
        // Since we are single-threaded (mostly), and only append to end,
        // removing the first N items (batch.length) is safe.
        // If newer items were added during processing, they remain at the end.
        if (factBatch.length <= state.pendingFactIds.length) {
          state.pendingFactIds.removeRange(0, factBatch.length);
        } else {
          // Should not happen unless list was modified unexpectedly
          state.pendingFactIds.clear();
        }

        if (summaryBatch.length <= state.pendingSummaryIds.length) {
          state.pendingSummaryIds.removeRange(0, summaryBatch.length);
        } else {
          state.pendingSummaryIds.clear();
        }

        await _savePendingIds(userId);

        _logger.info(
            'Successfully processed batch for user $userId. Remaining queue size: ${state.pendingFactIds.length} facts, ${state.pendingSummaryIds.length} summaries');
      }
    } catch (e, stack) {
      _logger.severe(
          'Failed to process memory sync batch for user $userId', e, stack);
      // Stop processing loop on error. Failed items remain in queue.
      // Next time enqueueFact triggers, it will retry.
    } finally {
      AgentActivityService.instance.pushMessage(
        type: AgentActivityType.agent_stop,
        title: 'Memory Sync Completed',
        icon: '✅',
        agentName: 'memory_sync_service',
        agentId: 'memory_sync',
        userId: userId,
      );
      state.isProcessing = false;
    }
  }

  /// Calls MemoryAgent to process the batch
  Future<void> _processBatch(
      String userId, List<Map<String, dynamic>> batch) async {
    // 1. Prepare Content Buffer
    final buffer = StringBuffer();

    // Add global context about the data structure
    buffer.writeln("## Data Structure Definition");
    buffer.writeln("Each item in <user_facts> contains:");
    buffer.writeln(
        "'User Original Content': the source-of-truth record for this user — the user's own text plus the meaningful content of any attachments they captured. Base memory extraction on this.");
    buffer.writeln(
        "Each item in <user_summary> contains an AI-generated summary of the user's records for a time period. It is derived from those records; use it as supporting context for durable memories, not as a new independent user statement.");
    buffer.writeln("");

    buffer.writeln("## User Facts");
    buffer.writeln("<user_facts>");
    for (final fact in batch) {
      buffer.writeln(fact['content']);
    }
    buffer.writeln("</user_facts>");

    // 2. Get LLM Resources
    final resources = await UserStorage.getAgentLLMResources(
      AgentDefinitions.profileAgent,
      defaultClientKey: LLMConfig.defaultClientKey,
    );

    // 3. Run Memory Agent
    await MemoryAgent.run(
      client: resources.client,
      modelConfig: resources.modelConfig,
      userId: userId,
      bufferedContent: buffer.toString(),
    );
  }

  /// Loads pending fact and summary IDs from disk
  Future<void> _loadPendingIds(String userId) async {
    try {
      final fileService = FileSystemService.instance;
      final systemPath = fileService.getSystemPath(userId);
      final memoryDir = path.join(systemPath, 'memory');
      final pendingFile =
          File(path.join(memoryDir, 'memory_sync_pending.json'));
      final pendingSummariesFile =
          File(path.join(memoryDir, 'memory_sync_pending_summaries.json'));

      // Use state directly instead of clearing instance variable
      final state = _getState(userId);

      if (await pendingFile.exists()) {
        final content = await pendingFile.readAsString();
        final List<dynamic> jsonList = jsonDecode(content);
        state.pendingFactIds.clear();
        state.pendingFactIds.addAll(jsonList.cast<String>());
        _logger.info(
            'Loaded ${state.pendingFactIds.length} pending facts for user $userId');
      } else {
        state.pendingFactIds.clear(); // Ensure empty valid state
      }

      if (await pendingSummariesFile.exists()) {
        final content = await pendingSummariesFile.readAsString();
        final List<dynamic> jsonList = jsonDecode(content);
        state.pendingSummaryIds.clear();
        state.pendingSummaryIds.addAll(jsonList.cast<String>());
        _logger.info(
            'Loaded ${state.pendingSummaryIds.length} pending summaries for user $userId');
      } else {
        state.pendingSummaryIds.clear();
      }
    } catch (e) {
      _logger.severe('Failed to load pending memory IDs for user $userId', e);
      // Ensure we start fresh on error to avoid infinite loop
      _getState(userId).pendingFactIds.clear();
      _getState(userId).pendingSummaryIds.clear();
    }
  }

  /// Saves pending fact and summary IDs to disk
  Future<void> _savePendingIds(String userId) async {
    try {
      final fileService = FileSystemService.instance;
      final systemPath = fileService.getSystemPath(userId);
      final memoryDir = path.join(systemPath, 'memory');
      final pendingFile =
          File(path.join(memoryDir, 'memory_sync_pending.json'));
      final pendingSummariesFile =
          File(path.join(memoryDir, 'memory_sync_pending_summaries.json'));

      if (!await pendingFile.parent.exists()) {
        await pendingFile.parent.create(recursive: true);
      }

      final state = _getState(userId);
      await pendingFile.writeAsString(jsonEncode(state.pendingFactIds));
      await pendingSummariesFile.writeAsString(
        jsonEncode(state.pendingSummaryIds),
      );
    } catch (e) {
      _logger.severe('Failed to save pending memory IDs for user $userId', e);
    }
  }
}
