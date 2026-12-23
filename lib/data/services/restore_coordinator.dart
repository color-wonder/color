import 'dart:async';

import 'package:logging/logging.dart';

import 'package:color/data/services/hourly_checkin_service.dart';
import 'package:color/data/services/scheduled_summary_service.dart';
import 'package:color/data/services/widget_snapshot_service.dart';
import 'package:color/utils/day_boundary.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/user_storage.dart';

/// Re-arms persisted schedules and refreshes preferences-driven app state
/// after a backup restore completes.
///
/// A restore replaces the database, workspace and SharedPreferences beneath
/// the running app. `BackupService` re-initializes storage and emits
/// `BackupRestoredMessage`; this coordinator reloads what only lives in
/// memory (day boundary, locale, reminders, widget snapshot) and notifies
/// screens through [onRestored] so they can drop caches without a restart.
class RestoreCoordinator {
  RestoreCoordinator._();

  static final RestoreCoordinator instance = RestoreCoordinator._();

  final Logger _logger = getLogger('RestoreCoordinator');
  final StreamController<void> _restored = StreamController<void>.broadcast();

  Stream<void> get onRestored => _restored.stream;

  /// Re-applies the saved hourly check-in schedule. Never throws.
  static Future<void> rearmHourlyCheckIn() async {
    try {
      final config = await UserStorage.getHourlyCheckInConfig();
      await HourlyCheckInService.instance.applyConfig(config);
    } catch (e, st) {
      getLogger('RestoreCoordinator')
          .warning('Could not restore hourly check-in: $e', e, st);
    }
  }

  /// Restarts the scheduled-summary scheduler from saved preferences.
  /// Never throws.
  static Future<void> rearmScheduledSummaries() async {
    try {
      await ScheduledSummaryService.instance.bootstrap();
    } catch (e, st) {
      getLogger('RestoreCoordinator')
          .warning('Could not restore scheduled summaries: $e', e, st);
    }
  }

  /// Reloads app-wide state after a restore and notifies screen listeners.
  Future<void> reloadAfterRestore() async {
    try {
      await DayBoundary.load();
    } catch (e, st) {
      _logger.warning('Could not reload day boundary: $e', e, st);
    }
    try {
      await UserStorage.initL10n();
    } catch (e, st) {
      _logger.warning('Could not reload locale: $e', e, st);
    }
    await rearmHourlyCheckIn();
    await rearmScheduledSummaries();
    try {
      await WidgetSnapshotService.instance.syncNow();
    } catch (e, st) {
      _logger.warning('Could not refresh widget snapshot: $e', e, st);
    }
    _restored.add(null);
  }
}
