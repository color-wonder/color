import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:color/data/repositories/get_timeline_cards.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/data/services/asset_reference_service.dart';
import 'package:color/data/services/mood_diary_service.dart';
import 'package:color/data/services/summary_store.dart';
import 'package:color/domain/models/card_detail_model.dart';
import 'package:color/domain/models/timeline_card_model.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:path/path.dart' as p;

/// Result of a readable data export: a zip containing Markdown, CSV files
/// and an `images/` folder.
class DataExportSummary {
  const DataExportSummary({
    required this.zipPath,
    required this.cardCount,
    required this.todoCount,
    required this.goalCount,
    required this.moodCount,
    required this.summaryCount,
    required this.imageCount,
  });

  final String zipPath;
  final int cardCount;
  final int todoCount;
  final int goalCount;
  final int moodCount;
  final int summaryCount;
  final int imageCount;
}

/// Exports user data in a human-readable form for a date range:
/// `记录.md` (cards + linked images), `待办.csv`, `目标.csv`, `情绪.csv`,
/// `总结.md` and `images/`. Independent from the `.color` backup format.
class DataExportService {
  DataExportService._();

  static final DataExportService instance = DataExportService._();

  Future<DataExportSummary> exportRange({
    required String userId,
    required DateTime start,
    required DateTime end,
  }) async {
    final startDay = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);
    final rangeStart = startDay;
    final rangeEndExclusive = DateTime(endDay.year, endDay.month, endDay.day + 1);

    final tmp = await Directory.systemTemp.createTemp('color_export_');
    final folderName = 'C.O.L.O.R.导出_${_ymd(startDay)}_${_ymd(endDay)}';
    final root = Directory(p.join(tmp.path, folderName));
    final imagesDir = Directory(p.join(root.path, 'images'));
    await imagesDir.create(recursive: true);

    // ---- Cards ----
    final cards = <TimelineCardModel>[];
    const pageSize = 100;
    for (var page = 1; page <= 100; page++) {
      final batch = await getTimelineCards(
        page: page,
        limit: pageSize,
        dateFrom: startDay,
        dateTo: endDay,
      );
      cards.addAll(batch);
      if (batch.length < pageSize) break;
    }
    cards.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final exportedImages = <String, String>{};
    final markdown = StringBuffer()
      ..writeln('# C.O.L.O.R. 导出')
      ..writeln()
      ..writeln('时间范围：${_ymd(startDay)} 至 ${_ymd(endDay)}')
      ..writeln()
      ..writeln('## 记录')
      ..writeln();
    if (cards.isEmpty) {
      markdown
        ..writeln('（无记录）')
        ..writeln();
    }
    String? lastDay;
    for (final card in cards) {
      final day = _ymd(card.timestamp);
      if (day != lastDay) {
        markdown
          ..writeln('### $day')
          ..writeln();
        lastDay = day;
      }
      final time =
          '${_two(card.timestamp.hour)}:${_two(card.timestamp.minute)}';
      final title = (card.title ?? '').trim();
      markdown.writeln('#### $time${title.isEmpty ? '' : ' · $title'}');
      if (card.tags.isNotEmpty) {
        markdown.writeln('标签：${card.tags.join('、')}');
      }
      final raw = (card.rawText ?? '').trim();
      if (raw.isNotEmpty) {
        markdown
          ..writeln()
          ..writeln(raw);
      }
      final imageNames = <String>[];
      for (final absolutePath in await _collectImagePaths(userId, card)) {
        var exportedName = exportedImages[absolutePath];
        if (exportedName == null) {
          final base = p.basename(absolutePath);
          final prefix = card.id.length > 8 ? card.id.substring(0, 8) : card.id;
          exportedName = exportedImages.containsValue(base) ? '${prefix}_$base' : base;
          exportedImages[absolutePath] = exportedName;
          await File(absolutePath).copy(p.join(imagesDir.path, exportedName));
        }
        imageNames.add(exportedName);
      }
      if (imageNames.isNotEmpty) {
        markdown.writeln();
        for (final name in imageNames) {
          markdown.writeln('![图片](images/$name)');
        }
      }
      markdown.writeln();
    }

    // ---- Todos & goals ----
    final allItems = await TodoRepository.instance.listItems(
      includeArchived: true,
    );
    final items = allItems.where((item) {
      final created = DateTime.fromMillisecondsSinceEpoch(item.createdAt);
      return !created.isBefore(rangeStart) && created.isBefore(rangeEndExclusive);
    }).toList(growable: false);

    final goals = (await TodoRepository.instance.listGoals()).where((goal) {
      final created = DateTime.fromMillisecondsSinceEpoch(goal.createdAt);
      return !created.isBefore(rangeStart) && created.isBefore(rangeEndExclusive);
    }).toList(growable: false);

    final todoCsv = StringBuffer()
      ..write(encodeCsv([
        ['类型', '标题', '描述', '备注', '开始日期', '归档', '创建时间'],
        for (final item in items)
          [
            item.longTerm ? (item.kind == TodoKind.daily ? '每日重复' : '每周重复') : '单次',
            item.title,
            item.description,
            item.note,
            item.startDateKey,
            item.archived ? '是' : '否',
            _dateTime(item.createdAt),
          ],
      ]));

    final goalCsv = StringBuffer()
      ..write(encodeCsv([
        ['标题', '描述', '状态', '目标日期', '手动进度', '里程碑', '创建时间'],
        for (final goal in goals)
          [
            goal.title,
            goal.description,
            switch (goal.status) {
              TodoGoalStatus.active => '进行中',
              TodoGoalStatus.achieved => '已达成',
              TodoGoalStatus.archived => '已归档',
            },
            goal.targetDateKey ?? '',
            goal.manualProgress == null ? '' : '${goal.manualProgress}%',
            goal.milestones
                .map((m) => '${m.done ? '[x]' : '[ ]'} ${m.title}')
                .join('；'),
            _dateTime(goal.createdAt),
          ],
      ]));

    // ---- Moods ----
    final moodData = await MoodDiaryService.instance.load(userId);
    final moods = moodData.records.where((record) {
      final at = DateTime.fromMillisecondsSinceEpoch(record.timestampMs);
      return !at.isBefore(rangeStart) && at.isBefore(rangeEndExclusive);
    }).toList()
      ..sort((a, b) => a.timestampMs.compareTo(b.timestampMs));

    final moodCsv = StringBuffer()
      ..write(encodeCsv([
        ['日期', '时间', '情绪', '分类', '备注'],
        for (final mood in moods)
          [
            mood.dayKey,
            _time(mood.timestampMs),
            mood.name,
            mood.category.name,
            mood.content,
          ],
      ]));

    // ---- Summaries ----
    final summaries = (await SummaryStore.instance.listSummaries(userId))
        .where((summary) =>
            !summary.occurrence.isBefore(rangeStart) &&
            summary.occurrence.isBefore(rangeEndExclusive))
        .toList()
      ..sort((a, b) => a.occurrence.compareTo(b.occurrence));

    final summaryMd = StringBuffer()
      ..writeln('# 总结')
      ..writeln();
    if (summaries.isEmpty) {
      summaryMd.writeln('（无总结）');
    }
    for (final summary in summaries) {
      summaryMd
        ..writeln('## ${summary.title}')
        ..writeln()
        ..writeln(summary.periodLabel)
        ..writeln()
        ..writeln(summary.content.trim())
        ..writeln();
    }

    await File(p.join(root.path, '记录.md'))
        .writeAsString(markdown.toString(), flush: true);
    await File(p.join(root.path, '待办.csv'))
        .writeAsString(todoCsv.toString(), flush: true);
    await File(p.join(root.path, '目标.csv'))
        .writeAsString(goalCsv.toString(), flush: true);
    await File(p.join(root.path, '情绪.csv'))
        .writeAsString(moodCsv.toString(), flush: true);
    await File(p.join(root.path, '总结.md'))
        .writeAsString(summaryMd.toString(), flush: true);

    // ---- Zip ----
    final archive = Archive();
    await for (final entity in root.list(recursive: true, followLinks: false)) {
      if (entity is! File) continue;
      final relative = p.relative(entity.path, from: root.path).replaceAll('\\', '/');
      final bytes = await entity.readAsBytes();
      archive.addFile(ArchiveFile(relative, bytes.length, bytes));
    }
    final zipBytes = ZipEncoder().encode(archive);
    final zipPath = p.join(tmp.path, '$folderName.zip');
    await File(zipPath).writeAsBytes(zipBytes, flush: true);
    try {
      await root.delete(recursive: true);
    } catch (_) {
      // Temporary folder cleanup is best effort.
    }

    return DataExportSummary(
      zipPath: zipPath,
      cardCount: cards.length,
      todoCount: items.length,
      goalCount: goals.length,
      moodCount: moods.length,
      summaryCount: summaries.length,
      imageCount: exportedImages.length,
    );
  }

  /// Encodes rows as RFC 4180 CSV with a UTF-8 BOM so spreadsheet apps read
  /// Chinese characters correctly.
  @visibleForTesting
  static String encodeCsv(List<List<String>> rows) {
    final buffer = StringBuffer('\ufeff');
    for (final row in rows) {
      buffer.writeln(row.map(_csvCell).join(','));
    }
    return buffer.toString();
  }

  static String _csvCell(String value) {
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  Future<List<String>> _collectImagePaths(
    String userId,
    TimelineCardModel card,
  ) async {
    final references = <String>{
      ...AssetReferenceService.extractReferences(card.rawText ?? ''),
      for (final asset in card.assets ?? const <AssetData>[])
        if (asset.isImage && asset.url.isNotEmpty) asset.url,
    };
    final paths = <String>[];
    for (final reference in references) {
      final resolved = await _resolveImage(userId, reference);
      if (resolved != null && !paths.contains(resolved)) {
        paths.add(resolved);
      }
    }
    return paths;
  }

  Future<String?> _resolveImage(String userId, String reference) async {
    try {
      final resolved = await AssetReferenceService.resolveExisting(
        userId: userId,
        reference: reference,
      );
      if (resolved != null && resolved.type == AssetReferenceType.image) {
        return resolved.absolutePath;
      }
      if (reference.startsWith('file://')) {
        final uri = Uri.tryParse(reference);
        if (uri != null) {
          final file = File(uri.toFilePath());
          if (await file.exists()) return file.path;
        }
      }
    } catch (_) {
      // Unresolvable references are skipped from the export.
    }
    return null;
  }

  static String _two(int value) => value.toString().padLeft(2, '0');

  static String _ymd(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${_two(date.month)}-${_two(date.day)}';

  static String _time(int epochMs) {
    final at = DateTime.fromMillisecondsSinceEpoch(epochMs);
    return '${_two(at.hour)}:${_two(at.minute)}';
  }

  static String _dateTime(int epochMs) {
    final at = DateTime.fromMillisecondsSinceEpoch(epochMs);
    return '${_ymd(at)} ${_two(at.hour)}:${_two(at.minute)}';
  }
}
