import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/services/direct_record_service.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/utils/user_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const userId = 'widget_note_user';
  late Directory tempDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await UserStorage.saveUser(userId);
    await UserStorage.setLocale(const Locale('en'));
    tempDir = await Directory.systemTemp.createTemp('color_widget_note_');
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

  test('updateRawCard edits the same card in place', () async {
    final service = DirectRecordService.instance;
    final cardId = await service.saveRawCard(
      message: 'first line',
      organizeWithAi: false,
    );
    final before = await FileSystemService.instance.readCardFile(userId, cardId);
    expect(before, isNotNull);
    expect(before!.fact, 'first line');

    await service.updateRawCard(
      cardId: cardId,
      message: 'second line\nmore detail',
      organizeWithAi: false,
    );

    final after = await FileSystemService.instance.readCardFile(userId, cardId);
    expect(after, isNotNull);
    expect(after!.fact, 'second line\nmore detail');
    expect(after.title, 'second line');
    expect(after.uiConfigs.single.data['content'], 'second line\nmore detail');
    expect(after.createdAt, before.createdAt);
    expect(after.timestamp, before.timestamp);
  });

  test('updateRawCard syncs hashtag tags with the edited note', () async {
    final service = DirectRecordService.instance;
    final cardId = await service.saveRawCard(
      message: 'plan #work #today',
      organizeWithAi: false,
    );
    var card = await FileSystemService.instance.readCardFile(userId, cardId);
    expect(card!.tags.toSet(), {'work', 'today'});

    await service.updateRawCard(
      cardId: cardId,
      message: 'plan #work #later',
      organizeWithAi: false,
    );
    card = await FileSystemService.instance.readCardFile(userId, cardId);
    expect(card!.tags.toSet(), {'work', 'later'});
    expect(card.uiConfigs.single.data['tags'], containsAll(['work', 'later']));

    await service.updateRawCard(
      cardId: cardId,
      message: 'no tags anymore',
      organizeWithAi: false,
    );
    card = await FileSystemService.instance.readCardFile(userId, cardId);
    expect(card!.tags, isEmpty);
  });

  test('updateRawCard with empty message clears the card content', () async {
    final service = DirectRecordService.instance;
    final cardId = await service.saveRawCard(
      message: 'something',
      organizeWithAi: false,
    );

    await service.updateRawCard(
      cardId: cardId,
      message: '   ',
      organizeWithAi: false,
    );

    final cleared =
        await FileSystemService.instance.readCardFile(userId, cardId);
    expect(cleared, isNotNull);
    expect(cleared!.fact, '');
    expect(cleared.title, '');
    expect(cleared.uiConfigs.single.data['content'], '');
  });

  test('updateRawCard tolerates the organize tail without losing the edit',
      () async {
    final service = DirectRecordService.instance;
    final cardId = await service.saveRawCard(
      message: 'draft',
      organizeWithAi: false,
    );

    await service.updateRawCard(cardId: cardId, message: 'revised draft');

    final card = await FileSystemService.instance.readCardFile(userId, cardId);
    expect(card, isNotNull);
    expect(card!.fact, 'revised draft');
    expect(card.title, 'revised draft');
  });

  test('updateRawCard throws for a missing card', () async {
    await expectLater(
      DirectRecordService.instance.updateRawCard(
        cardId: '2026/12/20.md#ts_99',
        message: 'hello',
        organizeWithAi: false,
      ),
      throwsA(isA<StateError>()),
    );
  });
}
