import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/domain/models/character_model.dart';
import 'package:color/domain/models/persona_chat.dart';
import 'package:color/ui/character/view_models/persona_chat_viewmodel.dart';
import 'package:color/ui/character/widgets/persona_chat_screen.dart';
import 'package:color/utils/result.dart';
import 'package:color/utils/user_storage.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'language': 'en'});
    await UserStorage.initL10n();
    await initializeDateFormatting('en_US');
    await EventBusService.instance.connect();
  });

  Future<_ScreenHarness> pumpScreen(WidgetTester tester) async {
    final router = _ScreenColorRouter();
    final viewModel = PersonaChatViewModel(
      router: router,
      initialCharacterId: 'character-1',
      eventBus: EventBusService.instance,
      typingIndicatorDelay: const Duration(hours: 1),
    );
    // PersonaChatScreen disposes its view model when the widget tree does.
    await tester.pumpWidget(
      MaterialApp(
        home: PersonaChatScreen(viewModel: viewModel),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    return _ScreenHarness(router: router, viewModel: viewModel);
  }

  testWidgets('search filters loaded messages, shows count and empty state',
      (tester) async {
    await pumpScreen(tester);

    expect(find.text('hello world'), findsOneWidget);
    expect(find.text('good morning'), findsOneWidget);
    expect(find.text('see you soon'), findsOneWidget);

    await tester.tap(find.byKey(const Key('persona_search_button')));
    await _settle(tester);
    expect(find.byKey(const Key('persona_search_field')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('persona_search_field')),
      'hello',
    );
    await _settle(tester);
    expect(find.text('1 matches'), findsOneWidget);
    expect(find.text('hello world'), findsOneWidget);
    expect(find.text('good morning'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('persona_search_field')),
      'zzz',
    );
    await _settle(tester);
    expect(find.byKey(const Key('persona_search_empty')), findsOneWidget);
    expect(find.text('good morning'), findsNothing);

    await tester.tap(find.byKey(const Key('persona_search_button')));
    await _settle(tester);
    expect(find.byKey(const Key('persona_search_field')), findsNothing);
    expect(find.text('good morning'), findsOneWidget);
  });

  testWidgets('long press quotes a message and sends with quote prefix',
      (tester) async {
    final harness = await pumpScreen(tester);

    await tester.longPress(find.text('good morning'));
    await _settle(tester);
    expect(find.byKey(const Key('persona_action_copy')), findsOneWidget);
    expect(find.byKey(const Key('persona_action_quote')), findsOneWidget);

    await tester.tap(find.byKey(const Key('persona_action_quote')));
    await _settle(tester);
    expect(find.byKey(const Key('persona_quote_bar')), findsOneWidget);
    expect(find.textContaining('good morning'), findsWidgets);

    await tester.enterText(find.byType(TextField).last, 'hi there');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Send message'));
    await _settle(tester);

    expect(find.byKey(const Key('persona_quote_bar')), findsNothing);
    expect(harness.router.sentContents.single, '「good morning」\nhi there');
  });
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

class _ScreenHarness {
  _ScreenHarness({required this.router, required this.viewModel});

  final _ScreenColorRouter router;
  final PersonaChatViewModel viewModel;
}

class _ScreenColorRouter implements ColorRouter {
  final List<String> sentContents = [];
  int _nextId = 100;

  @override
  Future<Result<PersonaChatThreadModel>> loadPersonaChatThread(
    String characterId, {
    int limit = 30,
  }) async {
    return Ok(
      PersonaChatThreadModel(
        character: CharacterModel(
          id: characterId,
          name: 'Laura',
          tags: const [],
          persona: 'A calm companion.',
          enabled: true,
        ),
        userId: 'user-1',
        messages: [
          _message(3, 'good morning'),
          _message(2, 'hello world'),
          _message(1, 'see you soon'),
        ],
        olderCursor: null,
        newestCursor: 3,
      ),
    );
  }

  @override
  Future<Result<int>> sendPersonaChatMessage(
    String characterId,
    String content,
  ) async {
    sentContents.add(content);
    return Ok(++_nextId);
  }

  @override
  Future<Result<int>> markPersonaChatRead(String characterId) async {
    return const Ok(0);
  }

  @override
  Future<Result<PersonaChatMessagePageModel>> fetchNewPersonaChatMessages(
    String characterId, {
    required int afterCursor,
  }) async {
    return Ok(
      PersonaChatMessagePageModel(
        messages: const [],
        olderCursor: null,
        newestCursor: afterCursor,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return Future<Result<int>>.value(const Ok(0));
  }
}

PersonaChatMessageModel _message(int id, String content) {
  return PersonaChatMessageModel(
    id: id,
    characterId: 'character-1',
    isFromCharacter: true,
    content: content,
    isRead: true,
    timestamp: DateTime(2026, 12, 23, 9, id),
    messageType: 'chat',
    origin: 'conversation',
  );
}
