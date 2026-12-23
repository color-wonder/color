import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:color/domain/models/app_skin.dart';
import 'package:color/domain/models/character_emoji.dart';
import 'package:color/domain/models/character_model.dart';
import 'package:color/domain/models/default_character_visuals.dart';
import 'package:color/ui/character/widgets/persona_chat_screen.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/user_storage.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'language': 'en'});
    await UserStorage.initL10n();
  });

  test('loading older chat does not request an automatic bottom scroll', () {
    expect(
      shouldAutoScrollPersonaChat(
        previousCharacterId: 'yaoyao',
        currentCharacterId: 'yaoyao',
        previousNewestMessageId: 9,
        currentNewestMessageId: 9,
      ),
      isFalse,
    );
    expect(
      shouldAutoScrollPersonaChat(
        previousCharacterId: 'yaoyao',
        currentCharacterId: 'yaoyao',
        previousNewestMessageId: 9,
        currentNewestMessageId: 10,
      ),
      isTrue,
    );
  });

  Widget buildSubject({
    required TextEditingController controller,
    required FocusNode focusNode,
    required VoidCallback onSend,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: PersonaChatInputBar(
          controller: controller,
          focusNode: focusNode,
          onSend: onSend,
          hintText: 'Message...',
        ),
      ),
    );
  }

  testWidgets('send button is disabled until the user enters text',
      (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    var sends = 0;
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(buildSubject(
      controller: controller,
      focusNode: focusNode,
      onSend: () => sends++,
    ));

    await tester.tap(find.bySemanticsLabel('Send message'));
    await tester.pump();
    expect(sends, 0);

    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pump();

    await tester.tap(find.bySemanticsLabel('Send message'));
    await tester.pump();
    expect(sends, 1);
  });

  testWidgets('input remains enabled for consecutive sends', (tester) async {
    final controller = TextEditingController(text: 'hello');
    final focusNode = FocusNode();
    var sends = 0;
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(buildSubject(
      controller: controller,
      focusNode: focusNode,
      onSend: () => sends++,
    ));

    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.enabled, isNot(false));

    await tester.tap(find.bySemanticsLabel('Send message'));
    await tester.pump();
    expect(sends, 1);

    await tester.enterText(find.byType(TextField), 'another message');
    await tester.tap(find.bySemanticsLabel('Send message'));
    await tester.pump();
    expect(sends, 2);
  });

  testWidgets('sending keeps the input focused for the next message',
      (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    var sends = 0;
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(buildSubject(
      controller: controller,
      focusNode: focusNode,
      onSend: () {
        sends++;
        controller.clear();
      },
    ));

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);

    await tester.tap(find.bySemanticsLabel('Send message'));
    await tester.pump();

    expect(sends, 1);
    expect(controller.text, isEmpty);
    expect(focusNode.hasFocus, isTrue);
  });

  testWidgets('tapping the message area dismisses the input focus',
      (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              TextField(
                controller: controller,
                focusNode: focusNode,
              ),
              Expanded(
                child: PersonaChatKeyboardDismissRegion(
                  focusNode: focusNode,
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);

    await tester.tap(find.byType(PersonaChatKeyboardDismissRegion));
    await tester.pump();
    expect(focusNode.hasFocus, isFalse);
  });

  testWidgets('supported emoji uses the Fluent 3D asset', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PersonaChatEmojiGlyph(emoji: '😊'),
        ),
      ),
    );

    final image = tester.widget<Image>(
      find.descendant(
        of: find.byType(PersonaChatEmojiGlyph),
        matching: find.byType(Image),
      ),
    );
    expect(
      (image.image as AssetImage).assetName,
      'assets/fluent_emoji/smiling_face_with_smiling_eyes_3d.png',
    );
    expect(image.width, 36);
    expect(image.height, 36);
    final semantics = tester.widget<Semantics>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'Emoji message: 😊',
      ),
    );
    expect(semantics.properties.label, 'Emoji message: 😊');
    expect(semantics.properties.image, isTrue);
  });

  testWidgets('unsupported emoji falls back to a smaller system glyph',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PersonaChatEmojiGlyph(emoji: '🙂🙂'),
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('🙂🙂'));
    expect(text.style?.fontSize, 32);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('every protocol emoji has a bundled Fluent asset',
      (tester) async {
    for (final emoji in CharacterEmoji.values) {
      final data = await rootBundle.load(
        'assets/fluent_emoji/${emoji.assetFileName}',
      );
      expect(data.lengthInBytes, greaterThan(0), reason: emoji.agentId);
    }
  });

  testWidgets('every configured default character visual asset is bundled',
      (tester) async {
    expect(DefaultCharacterVisuals.bundledAssetPaths, hasLength(14));
    for (final spec in DefaultCharacterVisuals.byId.values) {
      expect(spec.avatarAsset, isNotNull, reason: spec.id);
      expect(spec.chatBackgroundAsset, isNotNull, reason: spec.id);
    }
    for (final assetPath in DefaultCharacterVisuals.bundledAssetPaths) {
      final data = await rootBundle.load(assetPath);
      expect(data.lengthInBytes, greaterThan(0), reason: assetPath);
    }
  });

  testWidgets(
      'PersonaChatAtmosphereBackground renders bundled chat background across all skins',
      (tester) async {
    addTearDown(() => AppColors.apply(AppSkin.eyeCare));
    final mentor = CharacterModel(
      id: DefaultCharacterVisuals.mentorId,
      name: 'Mentor',
      tags: const ['wisdom'],
      persona: 'steady mentor',
      enabled: true,
      chatBackground: DefaultCharacterVisuals.chatBackgroundAssetFor(
        DefaultCharacterVisuals.mentorId,
      ),
    );

    for (final skin in AppSkin.values) {
      AppColors.apply(skin);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PersonaChatAtmosphereBackground(character: mentor),
          ),
        ),
      );
      final image = tester.widget<Image>(find.byType(Image));
      expect(
        (image.image as AssetImage).assetName,
        'assets/characters/mentor_bg.jpg',
        reason: skin.name,
      );
    }
  });

  test('reversed chat list reserves index zero for the typing indicator', () {
    expect(
      personaChatMessageIndexForReversedList(
        listIndex: 1,
        extraItems: 1,
      ),
      0,
    );
    expect(
      personaChatMessageIndexForReversedList(
        listIndex: 0,
        extraItems: 0,
      ),
      0,
    );
  });

  test('marks chat read after open even without a scroll client', () async {
    final events = <String>[];

    await markPersonaChatReadAfterOpen(
      hasScrollClients: false,
      scrollToLatest: () async => events.add('scroll'),
      markRead: () async => events.add('read'),
    );

    expect(events, ['read']);
  });

  test('scrolls to latest then marks chat read when a client is attached',
      () async {
    final events = <String>[];

    await markPersonaChatReadAfterOpen(
      hasScrollClients: true,
      scrollToLatest: () async => events.add('scroll'),
      markRead: () async => events.add('read'),
    );

    expect(events, ['scroll', 'read']);
  });


  testWidgets('image picker button shows only when onPickImage is provided',
      (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    var picks = 0;
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(buildSubject(
      controller: controller,
      focusNode: focusNode,
      onSend: () {},
    ));
    expect(find.byKey(const Key('persona_pick_image')), findsNothing);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PersonaChatInputBar(
          controller: controller,
          focusNode: focusNode,
          onSend: () {},
          onPickImage: () => picks++,
          hintText: 'Message...',
        ),
      ),
    ));
    await tester.tap(find.byKey(const Key('persona_pick_image')));
    expect(picks, 1);
  });
}
