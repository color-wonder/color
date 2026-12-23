import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/services/backup_service.dart';

void main() {
  group('BackupService file extensions', () {
    test('recognizes .color backups only', () {
      expect(BackupService.isColorBackupFile('/tmp/backup.color'), isTrue);
      expect(BackupService.isColorBackupFile('/tmp/backup.COLOR'), isTrue);
      expect(BackupService.isColorBackupFile('/tmp/backup.zip'), isFalse);
      expect(BackupService.isColorBackupFile('/tmp/notes.txt'), isFalse);
    });

    test('selectable files include .color and .zip', () {
      expect(BackupService.isSelectableBackupFile('/tmp/a.color'), isTrue);
      expect(BackupService.isSelectableBackupFile('/tmp/a.zip'), isTrue);
      expect(BackupService.isSelectableBackupFile('/tmp/a.txt'), isFalse);
    });

    test('snapshots use color prefixes', () {
      final auto = BackupSnapshot(
        id: 'a',
        name: 'color_auto_2026-05-15T10-00-00.color',
        createdAt: DateTime(2026, 5, 15),
        sizeBytes: 1,
      );
      final safety = BackupSnapshot(
        id: 'b',
        name: 'color_safety_before_restore_2026-05-15T10-00-00.color',
        createdAt: DateTime(2026, 5, 15),
        sizeBytes: 1,
      );
      final manual = BackupSnapshot(
        id: 'e',
        name: 'color_backup_2026-05-15T10-00-00.color',
        createdAt: DateTime(2026, 5, 15),
        sizeBytes: 1,
      );

      expect(auto.isAutoSnapshot, isTrue);
      expect(safety.isSafetySnapshot, isTrue);
      expect(manual.isAutoSnapshot, isFalse);
      expect(manual.isSafetySnapshot, isFalse);
    });
  });
}
