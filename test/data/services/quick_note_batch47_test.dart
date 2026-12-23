import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/services/direct_record_service.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/quick_note_draft_service.dart';
import 'package:color/data/services/quick_note_enrich_service.dart';
import 'package:color/data/services/quick_note_template_mapper.dart';
import 'package:color/utils/user_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const userId = 'quick_note_batch47_user';
  late Directory tempDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await UserStorage.saveUser(userId);
    await UserStorage.setLocale(const Locale('en'));
    tempDir = await Directory.systemTemp.createTemp('color_quick_note_b47_');
    await FileSystemService.init(tempDir.path);
    EventBusService.instance.clearHandlers();
    await EventBusService.instance.connect();
  });

  tearDown(() async {
    EventBusService.instance.clearHandlers();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('QuickNoteTemplateMapper', () {
    test('builds valid manual templates from the raw note', () {
      final classic = QuickNoteTemplateMapper.buildData(
        templateId: 'classic_card',
        text: 'hello',
        title: 'hello',
        tags: ['work'],
        imageUris: ['fs://a'],
        videoUris: const [],
        richContent: '{"ops":[]}',
        cardId: 'card_1',
      );
      expect(classic['content'], 'hello');
      expect(classic['rich_content'], '{"ops":[]}');
      expect(classic['images'], ['fs://a']);

      final snippet = QuickNoteTemplateMapper.buildData(
        templateId: 'snippet',
        text: 'hello',
        title: 'hello',
        tags: const [],
        imageUris: const [],
        videoUris: const [],
        richContent: null,
        cardId: 'card_1',
      );
      expect(snippet['text'], 'hello');
      expect(QuickNoteTemplateMapper.isValidFor('snippet', snippet), isTrue);

      final article = QuickNoteTemplateMapper.buildData(
        templateId: 'article',
        text: 'body text',
        title: 'title',
        tags: const [],
        imageUris: ['fs://cover'],
        videoUris: const [],
        richContent: null,
        cardId: 'card_1',
      );
      expect(article['body'], 'body text');
      expect(article['image_url'], 'fs://cover');
      expect(QuickNoteTemplateMapper.isValidFor('article', article), isTrue);

      final task = QuickNoteTemplateMapper.buildData(
        templateId: 'task',
        text: '- [ ] alpha\n- [x] beta',
        title: 't',
        tags: const [],
        imageUris: const [],
        videoUris: const [],
        richContent: null,
        cardId: 'card_1',
      );
      expect(task['subtasks'], [
        {'title': 'alpha', 'completed': false},
        {'title': 'beta', 'completed': true},
      ]);
      expect(QuickNoteTemplateMapper.isValidFor('task', task), isTrue);
    });

    test('rejects templates that need AI to fill fields', () {
      expect(QuickNoteTemplateMapper.supportsManual('metric'), isFalse);
      expect(
        () => QuickNoteTemplateMapper.buildData(
          templateId: 'metric',
          text: 'x',
          title: 'x',
          tags: const [],
          imageUris: const [],
          videoUris: const [],
          richContent: null,
          cardId: 'card_1',
        ),
        throwsArgumentError,
      );
    });
  });

  group('QuickNoteEnrichService.parseResponse', () {
    test('accepts a valid fenced template payload', () {
      const output = '```json\n'
          '{"template_id": "link", "data": {"url": "https://example.com"}}\n'
          '```';
      final parsed = QuickNoteEnrichService.parseResponse(output);
      expect(parsed, isNotNull);
      expect(parsed!.templateId, 'link');
      expect(parsed.data['url'], 'https://example.com');
    });

    test('rejects unknown template ids and missing required fields', () {
      expect(
        QuickNoteEnrichService.parseResponse(
          '{"template_id": "made_up", "data": {}}',
        ),
        isNull,
      );
      expect(
        QuickNoteEnrichService.parseResponse(
          '{"template_id": "link", "data": {}}',
        ),
        isNull,
      );
      expect(QuickNoteEnrichService.parseResponse('not json'), isNull);
    });

    test('buildPrompt lists every native template id', () {
      final prompt = QuickNoteEnrichService.buildPrompt(tags: ['work']);
      expect(prompt, contains('### task'));
      expect(prompt, contains('### link'));
      expect(prompt, contains('work'));
    });
  });

  group('DirectRecordService batch47 options', () {
    test('stores back-filled record time and chosen template', () async {
      final recordedAt = DateTime(2026, 12, 20, 8, 30);
      final cardId = await DirectRecordService.instance.saveRawCard(
        message: '- [ ] alpha\n- [x] beta',
        organizeWithAi: false,
        recordedAt: recordedAt,
        templateId: 'task',
      );
      final card =
          await FileSystemService.instance.readCardFile(userId, cardId);
      expect(card, isNotNull);
      expect(card!.timestamp, recordedAt.millisecondsSinceEpoch ~/ 1000);
      expect(card.createdAt, recordedAt.millisecondsSinceEpoch ~/ 1000);
      expect(card.uiConfigs.single.templateId, 'task');
      final data = card.uiConfigs.single.data;
      expect(data['content'], '- [ ] alpha\n- [x] beta');
      expect(QuickNoteTemplateMapper.isValidFor('task', data), isTrue);
    });

    test('future recorded time falls back to now', () async {
      final future = DateTime.now().add(const Duration(days: 1));
      final cardId = await DirectRecordService.instance.saveRawCard(
        message: 'future note',
        organizeWithAi: false,
        recordedAt: future,
      );
      final card =
          await FileSystemService.instance.readCardFile(userId, cardId);
      expect(card!.timestamp, lessThanOrEqualTo(DateTime.now().millisecondsSinceEpoch ~/ 1000));
    });

    test('applyEnrichment rewrites template and keeps original text', () async {
      const raw = 'read https://example.com today';
      final cardId = await DirectRecordService.instance.saveRawCard(
        message: raw,
        organizeWithAi: false,
      );
      final ok = await QuickNoteEnrichService.applyEnrichment(
        userId: userId,
        cardId: cardId,
        templateId: 'link',
        data: {'url': 'https://example.com'},
      );
      expect(ok, isTrue);
      final card =
          await FileSystemService.instance.readCardFile(userId, cardId);
      expect(card!.uiConfigs.single.templateId, 'link');
      expect(card.fact, raw);
      expect(card.uiConfigs.single.data['url'], 'https://example.com');
      expect(card.uiConfigs.single.data['content'], raw);

      final rejected = await QuickNoteEnrichService.applyEnrichment(
        userId: userId,
        cardId: cardId,
        templateId: 'link',
        data: const {},
      );
      expect(rejected, isFalse);
      final unchanged =
          await FileSystemService.instance.readCardFile(userId, cardId);
      expect(unchanged!.uiConfigs.single.templateId, 'link');
    });
  });

  test('QuickNoteDraft keeps record time and switches', () {
    final draft = QuickNoteDraft(
      richJson: '{}',
      text: 'hello',
      hasMedia: false,
      updatedAt: DateTime(2026, 12, 23, 18),
      recordedAtMs: 123456,
      aiOrganize: false,
      enrichTemplate: true,
      templateId: 'task',
    );
    final restored = QuickNoteDraft.fromJson(draft.toJson());
    expect(restored.recordedAtMs, 123456);
    expect(restored.aiOrganize, isFalse);
    expect(restored.enrichTemplate, isTrue);
    expect(restored.templateId, 'task');

    final legacy = QuickNoteDraft.fromJson({
      'rich_json': '{}',
      'text': 'old',
      'has_media': false,
      'updated_at': '2026-12-20T10:00:00.000',
    });
    expect(legacy.recordedAtMs, isNull);
    expect(legacy.templateId, isNull);
  });
}
