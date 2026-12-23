import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/repositories/card.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/domain/models/card_model.dart';
import 'package:color/utils/user_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const userId = 'content_user';
  const cardId = '2026/06/18.md#ts_1';
  late Directory tempDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await UserStorage.saveUser(userId);
    await UserStorage.setLocale(const Locale('en'));
    tempDir = await Directory.systemTemp.createTemp('color_card_content_');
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

  test('updates title/content/tags and syncs matching template fields',
      () async {
    await FileSystemService.instance.safeWriteCardFile(
      userId,
      cardId,
      const CardData(
        factId: cardId,
        timestamp: 1781790000,
        status: 'completed',
        title: 'Old title',
        fact: 'Old fact',
        tags: ['work'],
        uiConfigs: [
          UiConfig(
            templateId: 'classic_card',
            data: {
              'content': 'Old fact',
              'tags': ['work'],
              'nested': ['Old fact'],
            },
          ),
        ],
      ),
    );

    final error = await updateCardContentEndpoint(
      cardId,
      title: 'New title',
      fact: 'New fact',
      tags: ['#Trip', 'trip', 'Work'],
    );
    await Future<void>.delayed(Duration.zero);

    expect(error, isNull);
    final card = await FileSystemService.instance.readCardFile(userId, cardId);
    expect(card, isNotNull);
    expect(card!.title, 'New title');
    expect(card.fact, 'New fact');
    expect(card.tags, ['Trip', 'Work']);
    final config = card.uiConfigs.single;
    expect(config.templateId, 'classic_card');
    expect(config.data['content'], 'New fact');
    expect(config.data['tags'], ['Trip', 'Work']);
    expect(config.data['nested'], ['New fact']);
  });

  test('falls back to a classic card when a template cannot be synced',
      () async {
    await FileSystemService.instance.safeWriteCardFile(
      userId,
      cardId,
      const CardData(
        factId: cardId,
        timestamp: 1781790000,
        status: 'completed',
        fact: 'Old fact',
        tags: ['work'],
        uiConfigs: [
          UiConfig(
            templateId: 'legacy_html',
            data: {'html': '<p>Old fact</p>'},
          ),
        ],
      ),
    );

    final error = await updateCardContentEndpoint(
      cardId,
      fact: 'New fact',
    );

    expect(error, isNull);
    final card = await FileSystemService.instance.readCardFile(userId, cardId);
    expect(card!.fact, 'New fact');
    final config = card.uiConfigs.single;
    expect(config.templateId, 'classic_card');
    expect(config.data['content'], 'New fact');
    expect(config.data['tags'], ['work']);
  });

  test('returns a user-facing error for a missing card', () async {
    final error = await updateCardContentEndpoint(
      '2026/06/18.md#ts_999',
      fact: 'New fact',
    );

    expect(error, isNotNull);
    expect(error, contains('卡片不存在'));
  });

  test('updates asset refs and syncs classic card media config', () async {
    await FileSystemService.instance.safeWriteCardFile(
      userId,
      cardId,
      const CardData(
        factId: cardId,
        timestamp: 1781790000,
        status: 'completed',
        fact: 'Body',
        title: 'Title',
        tags: ['work'],
        assets: ['![image](fs://old.jpg)'],
        uiConfigs: [
          UiConfig(
            templateId: 'classic_card',
            data: {
              'content': 'Body',
              'tags': ['work'],
              'images': ['fs://old.jpg'],
            },
          ),
        ],
      ),
    );

    final error = await updateCardContentEndpoint(
      cardId,
      assets: [
        '![image](fs://new.jpg)',
        '[video](fs://clip.mp4)',
      ],
    );

    expect(error, isNull);
    final card = await FileSystemService.instance.readCardFile(userId, cardId);
    expect(card, isNotNull);
    expect(card!.assets, [
      '![image](fs://new.jpg)',
      '[video](fs://clip.mp4)',
    ]);
    final config = card.uiConfigs.single;
    expect(config.data['images'], ['fs://new.jpg']);
    expect(config.data['videos'], ['fs://clip.mp4']);
  });
}
