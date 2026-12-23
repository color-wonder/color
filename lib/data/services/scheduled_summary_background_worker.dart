import 'package:flutter/widgets.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/file_logger_service.dart';
import 'package:color/data/services/scheduled_summary_service.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/user_storage.dart';

/// Runs due scheduled summaries from the WorkManager background isolate.
class ScheduledSummaryBackgroundWorker {
  static bool isScheduledSummaryTask(String taskName) {
    return taskName == ScheduledSummaryService.taskName ||
        taskName == ScheduledSummaryService.uniqueName;
  }

  static Future<bool> run({
    ScheduledSummaryService? service,
  }) async {
    WidgetsFlutterBinding.ensureInitialized();
    await setupLogger();
    final logger = getLogger('ScheduledSummaryBackgroundWorker');
    try {
      await UserStorage.initL10n();
      final userId = await UserStorage.getUserId();
      if (userId == null || userId.isEmpty) {
        logger.info('Skipping scheduled summary: no active user.');
        return true;
      }
      // WorkManager runs in a fresh isolate; initialize the workspace service
      // just like the foreground bootstrap does before reading card files.
      final dataRoot = await UserStorage.resolveDataRoot(userId);
      await FileSystemService.init(dataRoot);
      final summaryService = service ?? ScheduledSummaryService.instance;
      await summaryService.runDueSummaries(userId: userId);
      await summaryService.scheduleNext(fromBackground: true);
      return true;
    } catch (e, stackTrace) {
      logger.severe('Scheduled summary worker failed', e, stackTrace);
      return false;
    } finally {
      await FileLoggerService.instance.dispose();
    }
  }
}
