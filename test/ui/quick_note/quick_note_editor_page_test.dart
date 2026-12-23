import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_quill/flutter_quill.dart' as fq;
import 'package:google_fonts/google_fonts.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/ui/core/widgets/rich_note_editor.dart';
import 'package:color/ui/quick_note/quick_note_editor_page.dart';
import 'package:color/utils/hourly_stats_entry.dart';
import 'package:color/utils/pref_keys.dart';
import 'package:color/utils/user_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      'user_id': 'quick-note-test',
      'language': 'en',
    });
    await UserStorage.initL10n();
  });

  testWidgets('Quick note editor exposes polish, save and attachment entries',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const QuickNoteEditorPage(initialDraftText: 'hello'),
      ),
    );

    final l10n = UserStorage.l10n;
    expect(find.text(l10n.quickNoteTitle), findsOneWidget);
    expect(find.text(l10n.quickNotePolish), findsOneWidget);
    expect(find.text(l10n.save), findsOneWidget);
    expect(find.byType(fq.QuillEditor), findsWidgets);

    expect(find.byIcon(Icons.image_outlined), findsWidgets);
    expect(find.byIcon(Icons.videocam_outlined), findsWidgets);
    expect(find.byTooltip(l10n.quickNoteAddImage), findsOneWidget);
    expect(find.byTooltip(l10n.quickNoteAddVideo), findsOneWidget);
    final editor = tester.widget<RichNoteEditor>(find.byType(RichNoteEditor));
    expect(editor.autofocus, isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Hourly check-in draft puts time first, tag at the bottom',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final draft = buildHourlyStatsQuickNoteDraft(DateTime(2026, 12, 19, 9, 5));

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: QuickNoteEditorPage(
          initialDraftText: draft.text,
          initialCaretOffset: draft.caretOffset,
          autofocus: true,
        ),
      ),
    );
    await tester.pump();
    // Let Quill's scheduled auto-focus callback run before assertions/dispose.
    await tester.pump(const Duration(milliseconds: 50));

    final editor = tester.widget<RichNoteEditor>(find.byType(RichNoteEditor));
    expect(editor.autofocus, isTrue);
    expect(
      editor.controller.quill.document.toPlainText(),
      '09:05 \n#每时统计\n',
    );
    expect(
      editor.controller.quill.selection.baseOffset,
      draft.caretOffset,
    );
    expect(editor.controller.quill.selection.isCollapsed, isTrue);
    // The bottom tag bar picks the inline hashtag up from the draft.
    expect(find.text('#每时统计'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Quick note exposes time, AI switches and template picker',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'user_id': 'quick-note-test',
      'language': 'en',
    });

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const QuickNoteEditorPage(initialDraftText: 'hello'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    final l10n = UserStorage.l10n;
    expect(find.byKey(const Key('quickNoteTimeChip')), findsOneWidget);
    expect(find.text(l10n.quickNoteTimeNow), findsOneWidget);
    expect(find.byKey(const Key('quickNoteAiOrganizeChip')), findsOneWidget);
    expect(find.byKey(const Key('quickNoteEnrichChip')), findsOneWidget);
    expect(find.byKey(const Key('quickNoteTemplateChip')), findsOneWidget);

    // Turning the AI organize switch off is remembered on the device.
    await tester.tap(find.byKey(const Key('quickNoteAiOrganizeChip')));
    await tester.pump(const Duration(milliseconds: 50));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(PrefKeys.quickNoteAiOrganizeEnabled), isFalse);

    // Manually pickable templates are enabled; AI-only ones are disabled.
    final templateChip = find.byKey(const Key('quickNoteTemplateChip'));
    await tester.ensureVisible(templateChip);
    await tester.pumpAndSettle();
    await tester.tap(templateChip);
    await tester.pumpAndSettle();
    final snippetRow = find.byKey(const ValueKey('quickNoteTemplate_snippet'));
    expect(snippetRow, findsOneWidget);
    final metricRow = find.byKey(const ValueKey('quickNoteTemplate_metric'));
    if (metricRow.evaluate().isNotEmpty) {
      expect(find.text(l10n.quickNoteTemplateAiOnlyHint), findsWidgets);
    }
    await tester.ensureVisible(snippetRow);
    await tester.tap(snippetRow);
    await tester.pumpAndSettle();
    expect(find.textContaining('Snippet'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
