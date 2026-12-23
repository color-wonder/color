import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' as fq;
import 'package:flutter_test/flutter_test.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/core/widgets/rich_note_editor.dart';
import 'package:color/utils/user_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'language': 'en'});
    await UserStorage.initL10n();
  });

  Widget wrap(Widget child) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      );

  testWidgets('editor is borderless with a bottom toolbar and secondary panel',
      (tester) async {
    final controller = RichNoteController.fromMarkdown(initialMarkdown: 'hello');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrap(
        Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: RichNoteEditor(controller: controller, hintText: 'hint'),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(AppSurface), findsNothing);
    final l10n = UserStorage.l10n;
    expect(find.byTooltip(l10n.richNoteHideKeyboard), findsOneWidget);
    expect(find.byTooltip(l10n.richNoteMoreFormats), findsOneWidget);
    expect(find.byTooltip(l10n.cardEditBold), findsNothing);

    await tester.tap(find.byTooltip(l10n.richNoteMoreFormats));
    await tester.pump();

    expect(find.byTooltip(l10n.cardEditBold), findsOneWidget);
    expect(find.byTooltip(l10n.richNoteLink), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty editor shows the placeholder', (tester) async {
    final controller = RichNoteController.fromMarkdown(initialMarkdown: '');
    addTearDown(controller.dispose);
    expect(controller.quill.document.isEmpty(), isTrue);
    await tester.pumpWidget(
      wrap(
        RichNoteEditor(controller: controller, hintText: 'Write here'),
      ),
    );
    await tester.pump();

    expect(
      find.textContaining('Write here', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('unbounded editor renders body and toolbar inside a scroll view',
      (tester) async {
    final controller = RichNoteController.fromMarkdown(initialMarkdown: 'body');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrap(
        SingleChildScrollView(
          child: RichNoteEditor(
            controller: controller,
            minHeight: 0,
            showToolbar: false,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(RichNoteEditor), findsOneWidget);
    expect(find.byType(RichNoteToolbar), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wires Markdown shortcuts and applies the provided text style',
      (tester) async {
    final controller = RichNoteController.fromMarkdown(initialMarkdown: '');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrap(
        SingleChildScrollView(
          child: RichNoteEditor(
            controller: controller,
            textStyle: AppTextStyles.size15.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final editor =
        tester.widget<fq.QuillEditor>(find.byType(fq.QuillEditor));
    // ignore: experimental_member_use
    expect(editor.config.characterShortcutEvents, isNotEmpty);
    // ignore: experimental_member_use
    expect(editor.config.spaceShortcutEvents, isNotEmpty);
    expect(editor.config.customStyles?.paragraph?.style.fontSize, 15);
    expect(
      editor.config.customStyles?.paragraph?.style.color,
      AppColors.textPrimary,
    );
  });

  testWidgets('secondary panel applies bold to the current selection',
      (tester) async {
    final controller = RichNoteController.fromMarkdown(initialMarkdown: 'hello');
    controller.quill.updateSelection(
      const TextSelection(baseOffset: 0, extentOffset: 5),
      fq.ChangeSource.local,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrap(
        SizedBox(
          height: 400,
          child: RichNoteEditor(controller: controller),
        ),
      ),
    );
    await tester.pump();

    final l10n = UserStorage.l10n;
    await tester.tap(find.byTooltip(l10n.richNoteMoreFormats));
    await tester.pump();
    await tester.tap(find.byTooltip(l10n.cardEditBold));
    await tester.pump();

    expect(
      controller.quill.getSelectionStyle().attributes
          .containsKey(fq.Attribute.bold.key),
      isTrue,
    );
  });
}
