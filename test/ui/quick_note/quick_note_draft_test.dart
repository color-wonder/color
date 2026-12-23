import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:color/data/services/quick_note_draft_service.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/ui/core/widgets/rich_note_editor.dart';
import 'package:color/ui/quick_note/quick_note_editor_page.dart';
import 'package:color/utils/user_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      'user_id': 'quick-note-draft-test',
      'language': 'en',
    });
    await UserStorage.initL10n();
    await QuickNoteDraftService.instance.clear();
  });

  testWidgets('auto-saves a draft and restores it on the next open',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const QuickNoteEditorPage(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 50));
    final controller =
        tester.widget<RichNoteEditor>(find.byType(RichNoteEditor)).controller;
    controller.setMarkdown('unsaved thought');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();

    final saved = await QuickNoteDraftService.instance.load();
    expect(saved, isNotNull);
    expect(saved!.text, contains('unsaved thought'));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const QuickNoteEditorPage(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final restored =
        tester.widget<RichNoteEditor>(find.byType(RichNoteEditor)).controller;
    expect(restored.editableText, contains('unsaved thought'));
    expect(find.text(UserStorage.l10n.quickNoteDraftRestored), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('closing asks before discarding and cancel keeps the draft',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final l10n = UserStorage.l10n;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const QuickNoteEditorPage(),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final controller =
        tester.widget<RichNoteEditor>(find.byType(RichNoteEditor)).controller;
    controller.setMarkdown('draft that should survive');
    await tester.pump(const Duration(milliseconds: 600));

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text(l10n.discardChangesTitle), findsOneWidget);

    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(find.byType(QuickNoteEditorPage), findsOneWidget);
    expect(await QuickNoteDraftService.instance.load(), isNotNull);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.discardButton));
    await tester.pumpAndSettle();

    expect(find.byType(QuickNoteEditorPage), findsNothing);
    expect(await QuickNoteDraftService.instance.load(), isNull);
  });
}
