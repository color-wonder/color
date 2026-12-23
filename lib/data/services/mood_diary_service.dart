import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'package:color/data/services/file_system_service.dart';
import 'package:color/domain/models/mood_models.dart';
import 'package:color/utils/atomic_file_writer.dart';
import 'package:color/utils/keyed_serial_queue.dart';
import 'package:color/utils/logger.dart';

final _logger = getLogger('MoodDiaryService');

/// File-backed mood diary storage under `<workspace>/_System/mood_diary.json`.
///
/// Because it lives inside the user workspace, backups and restores include
/// it automatically with the rest of the user's data. Writes are serialized
/// per user and replace the file atomically so concurrent edits cannot drop
/// records.
class MoodDiaryService {
  MoodDiaryService._();

  static final MoodDiaryService instance = MoodDiaryService._();

  final KeyedSerialQueue _writes = KeyedSerialQueue();

  FileSystemService get _fs => FileSystemService.instance;

  String filePath(String userId) =>
      p.join(_fs.getSystemPath(userId), 'mood_diary.json');

  Future<MoodDiaryData> load(String userId) async {
    try {
      final raw = await AtomicFileWriter.readString(filePath(userId));
      if (raw == null) return const MoodDiaryData();
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const MoodDiaryData();
      return MoodDiaryData.fromJson(Map<String, dynamic>.from(decoded));
    } catch (e) {
      _logger.warning('Failed to read mood diary: $e');
      return const MoodDiaryData();
    }
  }

  Future<void> _save(String userId, MoodDiaryData data) async {
    final path = filePath(userId);
    final dir = Directory(p.dirname(path));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    await AtomicFileWriter.writeString(path, jsonEncode(data.toJson()));
  }

  Future<MoodRecord> addRecord(
    String userId, {
    required String dayKey,
    required int timestampMs,
    required String moodId,
    required String name,
    required String emoji,
    required MoodCategory category,
    String content = '',
  }) {
    return _writes.run(userId, () async {
      final data = await load(userId);
      final record = MoodRecord(
        id: 'mood_${DateTime.now().microsecondsSinceEpoch}',
        dayKey: dayKey,
        timestampMs: timestampMs,
        moodId: moodId,
        name: name,
        emoji: emoji,
        category: category,
        content: content.trim(),
      );
      await _save(
        userId,
        MoodDiaryData(
          customMoods: data.customMoods,
          records: [...data.records, record],
        ),
      );
      return record;
    });
  }

  Future<void> updateRecord(
    String userId,
    String recordId, {
    required String dayKey,
    required int timestampMs,
    required String moodId,
    required String name,
    required String emoji,
    required MoodCategory category,
    required String content,
  }) {
    return _writes.run(userId, () async {
      final data = await load(userId);
      final next = data.records.map((record) {
        if (record.id != recordId) return record;
        return record.copyWith(
          dayKey: dayKey,
          timestampMs: timestampMs,
          moodId: moodId,
          name: name,
          emoji: emoji,
          category: category,
          content: content.trim(),
        );
      }).toList();
      await _save(
        userId,
        MoodDiaryData(customMoods: data.customMoods, records: next),
      );
    });
  }

  Future<void> deleteRecord(String userId, String recordId) {
    return _writes.run(userId, () async {
      final data = await load(userId);
      final next = data.records
          .where((record) => record.id != recordId)
          .toList(growable: false);
      await _save(
        userId,
        MoodDiaryData(customMoods: data.customMoods, records: next),
      );
    });
  }

  Future<CustomMood> addCustomMood(
    String userId, {
    required String name,
    required String emoji,
    required MoodCategory category,
  }) {
    return _writes.run(userId, () async {
      final data = await load(userId);
      final mood = CustomMood(
        id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        emoji: emoji.trim().isEmpty ? '🙂' : emoji.trim(),
        category: category,
      );
      await _save(
        userId,
        MoodDiaryData(
          customMoods: [...data.customMoods, mood],
          records: data.records,
        ),
      );
      return mood;
    });
  }

  Future<void> deleteCustomMood(String userId, String moodId) {
    return _writes.run(userId, () async {
      final data = await load(userId);
      final next = data.customMoods
          .where((mood) => mood.id != moodId)
          .toList(growable: false);
      await _save(
        userId,
        MoodDiaryData(customMoods: next, records: data.records),
      );
    });
  }
}
