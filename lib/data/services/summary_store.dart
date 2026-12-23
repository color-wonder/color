import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/models/summary_record.dart';
import '../../utils/atomic_file_writer.dart';
import '../../utils/keyed_serial_queue.dart';
import '../../utils/logger.dart';
import 'file_system_service.dart';

final _logger = getLogger('SummaryStore');

/// File-backed storage for standalone summaries.
///
/// Layout under `<workspace>/Summaries`:
/// - `<id>.md`   — the summary body (source of truth, user editable)
/// - `<id>.json` — metadata + a copy of the body for fast listing
///
/// Writes are serialized per user and replace files atomically so a crash
/// between writing and renaming cannot lose the previous summary.
class SummaryStore {
  SummaryStore({FileSystemService? fileSystem})
      : _fileSystem = fileSystem ?? FileSystemService.instance;

  final FileSystemService _fileSystem;
  final KeyedSerialQueue _writes = KeyedSerialQueue();

  static final SummaryStore instance = SummaryStore();

  String summariesDirectory(String userId) =>
      p.join(_fileSystem.getWorkspacePath(userId), 'Summaries');

  String markdownPath(String userId, String id) =>
      p.join(summariesDirectory(userId), '${safeFileId(id)}.md');

  String metadataPath(String userId, String id) =>
      p.join(summariesDirectory(userId), '${safeFileId(id)}.json');

  static String safeFileId(String value) =>
      value.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');

  static String newSummaryId(String ruleId, DateTime occurrence) =>
      'summary_${safeFileId(ruleId)}_${occurrence.millisecondsSinceEpoch}';

  static String legacySummaryId(String factId) =>
      'summary_legacy_${safeFileId(factId)}';

  Future<List<SummaryRecord>> listSummaries(String userId) async {
    final dir = Directory(summariesDirectory(userId));
    if (!await dir.exists()) return const [];
    final ids = <String>{};
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is! File) continue;
      final name = p.basename(entity.path);
      if (name.endsWith('.json')) {
        ids.add(name.substring(0, name.length - '.json'.length));
      } else if (name.endsWith('.json.tmp')) {
        // A leftover temp file means the process stopped before the rename
        // completed; AtomicFileWriter.readString promotes it back.
        ids.add(name.substring(0, name.length - '.json.tmp'.length));
      }
    }
    final records = <SummaryRecord>[];
    for (final id in ids) {
      try {
        final raw = await AtomicFileWriter.readString(metadataPath(userId, id));
        if (raw == null) continue;
        final decoded = jsonDecode(raw);
        if (decoded is! Map<String, dynamic>) continue;
        final record = SummaryRecord.tryFromJson(decoded);
        if (record == null) continue;
        final content =
            await AtomicFileWriter.readString(markdownPath(userId, record.id));
        records.add(
          content != null ? record.copyWith(content: content) : record,
        );
      } catch (e) {
        _logger.severe('SummaryStore: failed to read summary $id: $e');
      }
    }
    records.sort((a, b) {
      final byOccurrence = b.occurrence.compareTo(a.occurrence);
      if (byOccurrence != 0) return byOccurrence;
      return b.generatedAt.compareTo(a.generatedAt);
    });
    return records;
  }

  Future<SummaryRecord?> readSummary(String userId, String id) async {
    try {
      final raw = await AtomicFileWriter.readString(metadataPath(userId, id));
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final record = SummaryRecord.tryFromJson(decoded);
      if (record == null) return null;
      final content =
          await AtomicFileWriter.readString(markdownPath(userId, record.id));
      if (content != null) {
        return record.copyWith(content: content);
      }
      return record;
    } catch (e) {
      _logger.severe('SummaryStore: failed to read summary $id: $e');
      return null;
    }
  }

  Future<void> saveSummary(String userId, SummaryRecord record) {
    return _writes.run(userId, () => _saveSummaryUnlocked(userId, record));
  }

  Future<void> _saveSummaryUnlocked(
    String userId,
    SummaryRecord record,
  ) async {
    final dir = Directory(summariesDirectory(userId));
    await dir.create(recursive: true);
    await AtomicFileWriter.writeString(
      markdownPath(userId, record.id),
      record.content,
    );
    await AtomicFileWriter.writeString(
      metadataPath(userId, record.id),
      const JsonEncoder.withIndent('  ').convert(record.toJson()),
    );
  }

  Future<SummaryRecord?> updateSummaryContent(
    String userId,
    String id,
    String content, {
    String? richContent,
  }) {
    return _writes.run(userId, () async {
      final existing = await readSummary(userId, id);
      if (existing == null) return null;
      final updated = SummaryRecord(
        id: existing.id,
        ruleId: existing.ruleId,
        ruleName: existing.ruleName,
        title: existing.title,
        content: content,
        richContent: richContent,
        periodStart: existing.periodStart,
        periodEnd: existing.periodEnd,
        occurrence: existing.occurrence,
        generatedAt: existing.generatedAt,
        updatedAt: DateTime.now(),
        sourceCount: existing.sourceCount,
        sourceCardIds: existing.sourceCardIds,
      );
      await _saveSummaryUnlocked(userId, updated);
      return updated;
    });
  }

  Future<void> deleteSummary(String userId, String id) {
    return _writes.run(userId, () async {
      for (final path in [
        markdownPath(userId, id),
        metadataPath(userId, id),
      ]) {
        final file = File(path);
        if (await file.exists()) await file.delete();
        final tmp = File('$path.tmp');
        if (await tmp.exists()) await tmp.delete();
      }
    });
  }

  Future<List<SummaryRecord>> searchSummaries(
    String userId,
    String query, {
    int limit = 50,
  }) async {
    final keyword = query.trim().toLowerCase();
    if (keyword.isEmpty) return const [];
    final all = await listSummaries(userId);
    final matches = all
        .where((record) {
          return record.title.toLowerCase().contains(keyword) ||
              record.ruleName.toLowerCase().contains(keyword) ||
              record.content.toLowerCase().contains(keyword);
        })
        .take(limit)
        .toList(growable: false);
    return matches;
  }
}
