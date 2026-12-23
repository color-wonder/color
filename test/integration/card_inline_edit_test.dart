import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:color/config/app_flavor.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/local_asset_server.dart';
import 'package:color/data/services/local_task_executor.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/ui/core/widgets/rich_note_editor.dart';
import 'package:color/ui/timeline/widgets/timeline_card_detail_screen.dart';
import 'package:color/utils/user_storage.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/bundled_test_fonts.dart';
import '../helpers/workspace_test_paths.dart';

Future<void> waitFor(WidgetTester tester, Finder target) async {
  final elapsed = Stopwatch()..start();
  while (target.evaluate().isEmpty &&
      elapsed.elapsed < const Duration(seconds: 20)) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(target, findsWidgets);
}

Future<void> waitUntil(
    WidgetTester tester, Future<bool> Function() condition) async {
  final elapsed = Stopwatch()..start();
  while (elapsed.elapsed < const Duration(seconds: 20)) {
    if (await tester.runAsync(condition) == true) return;
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(await tester.runAsync(condition), isTrue);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBundledTestFonts);
  const user = 'card-edit-reader';
  late Directory root;
  late String cardId;
  late ColorRouter router;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('color-card-inline-edit');
    addTearDown(() async {
      // Windows keeps the SQLite/lock files open briefly after closing the
      // workspace; cleanup failures must not mask the test result.
      try {
        if (await root.exists()) await root.delete(recursive: true);
      } catch (_) {}
    });
    final paths = PathProviderPlatform.instance;
    final appDir = await Directory('${root.path}/documents').create();
    final customRoot = await Directory('${root.path}/selected').create();
    PathProviderPlatform.instance = WorkspaceTestPaths(appDir.path);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
        const MethodChannel('flutter.baseflow.com/permissions/methods'),
        (_) async => 0);
    for (final name in [
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers.global/events',
    ]) {
      messenger.setMockMethodCallHandler(
          MethodChannel(name), (_) async => null);
    }
    messenger.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (call) async {
      if (call.method == 'create') {
        final player = call.arguments['playerId'];
        messenger.setMockMethodCallHandler(
            MethodChannel('xyz.luan/audioplayers/events/$player'),
            (_) async => null);
      }
      return null;
    });
    addTearDown(() => PathProviderPlatform.instance = paths);
    AppFlavor.init('global');
    SharedPreferences.setMockInitialValues({'language': 'en'});
    await UserStorage.initL10n();
    await UserStorage.saveUser(user);
    await UserStorage.setWorkspaceStorageToCustom(user, customRoot.path);
    router = ColorRouter();
    await router.ensureInitialized();
    await LocalTaskExecutor.instance.stopAndWaitForActiveTasks();
    addTearDown(() async {
      if (await UserStorage.getUserId() != null) {
        await router.changeLocalUser(null);
      }
      await LocalAssetServer.stopServer();
    });
    final fs = FileSystemService.instance;
    cardId = await fs.allocateCardFactId(user);
    await fs.updateCardFile(
      user,
      cardId,
      (c) => c.copyWith(
        title: 'Original title',
        fact: 'Original body',
        status: 'completed',
      ),
    );
  });

  Widget app() => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TimelineCardDetailScreen(cardId: cardId),
      );

  testWidgets('edits a card inline with auto-save and flushes on exit',
      (tester) async {
    final fs = FileSystemService.instance;
    await tester.binding.setSurfaceSize(const Size(430, 1050));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(app());
    await waitFor(tester, find.text('Original title'));
    expect(find.byType(RichNoteView), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('card_detail_edit_button')));
    final editTitle = find.byKey(const ValueKey('card_detail_edit_title'));
    await waitFor(tester, editTitle);
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(RichNoteEditor), findsOneWidget);
    expect(find.byType(RichNoteView), findsNothing);
    final normalEditor =
        tester.widget<RichNoteEditor>(find.byType(RichNoteEditor));
    expect(normalEditor.autofocus, isFalse);
    expect(
      normalEditor.controller.quill.document.toPlainText(),
      'Original body\n',
    );
    expect(
        find.byKey(const ValueKey('card_detail_edit_toolbar')), findsOneWidget);
    expect(find.text(UserStorage.l10n.saySomething), findsNothing);
    expect(find.byKey(const ValueKey('card_detail_edit_done')), findsOneWidget);

    // Typing pauses trigger a debounced auto-save without leaving edit mode.
    await tester.enterText(editTitle, 'Updated title');
    await tester.pump(const Duration(milliseconds: 600));
    await waitFor(tester, find.byKey(const ValueKey('card_detail_edit_saved')));
    await waitUntil(tester, () async {
      final card = await fs.readCardFile(user, cardId);
      return card?.title == 'Updated title';
    });
    expect(editTitle, findsOneWidget);

    // An edit made right before tapping Done is flushed before exiting.
    await tester.enterText(editTitle, 'Final title');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('card_detail_edit_done')));
    await tester.pump();
    await waitFor(tester, find.byType(RichNoteView));
    expect(editTitle, findsNothing);
    expect(find.text('Final title'), findsOneWidget);
    expect(find.text(UserStorage.l10n.saySomething), findsOneWidget);
    await waitUntil(tester, () async {
      final card = await fs.readCardFile(user, cardId);
      return card?.title == 'Final title' && card?.fact == 'Original body';
    });
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('an empty title keeps edit mode with an inline error',
      (tester) async {
    final fs = FileSystemService.instance;
    await tester.runAsync(() => fs.updateCardFile(
          user,
          cardId,
          (c) => c.copyWith(title: 'Keep me', fact: 'Body'),
        ));
    await tester.binding.setSurfaceSize(const Size(430, 1050));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(app());
    await waitFor(tester, find.text('Keep me'));

    await tester.tap(find.byKey(const ValueKey('card_detail_edit_button')));
    final editTitle = find.byKey(const ValueKey('card_detail_edit_title'));
    await waitFor(tester, editTitle);
    await tester.pump(const Duration(milliseconds: 50));

    await tester.enterText(editTitle, '');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('card_detail_edit_done')));
    await tester.pump();
    await waitFor(tester, find.byKey(const ValueKey('card_detail_edit_error')));
    expect(find.text(UserStorage.l10n.cardEditTitleEmpty), findsWidgets);
    expect(editTitle, findsOneWidget);

    await tester.enterText(editTitle, 'Keep me');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('card_detail_edit_done')));
    await tester.pump();
    await waitFor(tester, find.byType(RichNoteView));
    expect(editTitle, findsNothing);
    expect(find.text('Keep me'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('manual edit of an hourly stats card adds a time prompt',
      (tester) async {
    final fs = FileSystemService.instance;
    await tester.runAsync(() => fs.updateCardFile(
          user,
          cardId,
          (c) => c.copyWith(
            title: 'Hourly stats',
            fact: '09:00 写周报\n#每时统计',
            tags: const ['每时统计'],
          ),
        ));
    await tester.binding.setSurfaceSize(const Size(430, 1050));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(app());
    await waitFor(tester, find.text('Hourly stats'));

    await tester.tap(find.byKey(const ValueKey('card_detail_edit_button')));
    final editTitle = find.byKey(const ValueKey('card_detail_edit_title'));
    await waitFor(tester, editTitle);
    await tester.pump(const Duration(milliseconds: 50));

    final editor = tester.widget<RichNoteEditor>(find.byType(RichNoteEditor));
    expect(editor.autofocus, isTrue);
    final docText = editor.controller.quill.document.toPlainText();
    expect(
      docText,
      matches(RegExp(r'^09:00 写周报\n\n\d{2}:\d{2} \n#每时统计\n$')),
    );
    expect(
      editor.controller.quill.selection.baseOffset,
      docText.indexOf('\n#每时统计'),
    );

    // Leaving without typing must not persist the injected prompt.
    await tester.tap(find.byKey(const ValueKey('card_detail_edit_done')));
    await tester.pump();
    await waitFor(tester, find.byType(RichNoteView));
    expect(editTitle, findsNothing);
    final saved = await tester.runAsync(() => fs.readCardFile(user, cardId));
    expect(saved?.fact, '09:00 写周报\n#每时统计');
    expect(saved?.tags, ['每时统计']);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('auto-started hourly edit keeps tag last and saves typed text',
      (tester) async {
    final fs = FileSystemService.instance;
    await tester.runAsync(() => fs.updateCardFile(
          user,
          cardId,
          (c) => c.copyWith(
            title: 'Hourly stats',
            fact: '09:00 写周报\n#每时统计',
            tags: const ['每时统计'],
          ),
        ));
    await tester.binding.setSurfaceSize(const Size(430, 1050));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: TimelineCardDetailScreen(
        cardId: cardId,
        autoStartEditing: true,
      ),
    ));

    final editTitle = find.byKey(const ValueKey('card_detail_edit_title'));
    await waitFor(tester, editTitle);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(RichNoteEditor), findsOneWidget);

    final editor = tester.widget<RichNoteEditor>(find.byType(RichNoteEditor));
    expect(editor.autofocus, isTrue);
    final docText = editor.controller.quill.document.toPlainText();
    expect(
      docText,
      matches(RegExp(r'^09:00 写周报\n\n\d{2}:\d{2} \n#每时统计\n$')),
    );
    final caret = editor.controller.quill.selection.baseOffset;
    expect(caret, docText.indexOf('\n#每时统计'));

    editor.controller.quill.replaceText(
      caret,
      0,
      '开会',
      TextSelection.collapsed(offset: caret + 2),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await waitFor(tester, find.byKey(const ValueKey('card_detail_edit_saved')));
    await waitUntil(tester, () async {
      final card = await fs.readCardFile(user, cardId);
      return card?.fact?.contains('开会') ?? false;
    });

    final saved = await tester.runAsync(() => fs.readCardFile(user, cardId));
    expect(saved?.tags, contains('每时统计'));
    // The saved rich document keeps the exact line layout: one blank line
    // before the new time line and the tag still on the last line.
    final richJson = saved!.uiConfigs
        .map((config) => config.data['rich_content'])
        .whereType<String>()
        .firstWhere((value) => value.trim().isNotEmpty);
    final savedDoc = RichNoteCodec.documentFromJson(richJson);
    expect(
      savedDoc.toPlainText(),
      matches(RegExp(r'^09:00 写周报\n\n\d{2}:\d{2} 开会\n#每时统计\n$')),
    );
    // The markdown fallback also carries the typed entry and the tag.
    expect(saved.fact, contains('开会'));
    expect(saved.fact, contains('#每时统计'));

    await tester.tap(find.byKey(const ValueKey('card_detail_edit_done')));
    await tester.pump();
    await waitFor(tester, find.byType(RichNoteView));
    expect(editTitle, findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
