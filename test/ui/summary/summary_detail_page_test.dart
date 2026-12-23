import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:color/domain/models/summary_record.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/ui/core/widgets/rich_note_editor.dart';
import 'package:color/ui/summary/summary_detail_page.dart';
import 'package:color/utils/user_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({
      'user_id': 'summary-detail-test',
      'language': 'en',
    });
    await UserStorage.initL10n();
  });

  testWidgets('Summary detail renders rich body and switches to editing',
      (tester) async {
    final now = DateTime(2026, 12, 16, 17, 26);
    final record = SummaryRecord(
      id: 'summary_test',
      ruleId: 'daily',
      ruleName: '每日总结',
      title: '每日总结 · 2026-12-16',
      content: '**时间概览**\n\n当天仅有一条记录。',
      periodStart: DateTime(2026, 12, 16),
      periodEnd: DateTime(2026, 12, 16, 23, 59, 59),
      occurrence: DateTime(2026, 12, 16, 15, 25),
      generatedAt: now,
      updatedAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SummaryDetailPage(record: record),
      ),
    );
    await tester.pump();

    expect(find.byType(RichNoteView), findsOneWidget);
    expect(find.byType(RichNoteEditor), findsNothing);
    final view = tester.widget<RichNoteView>(find.byType(RichNoteView));
    expect(view.markdown, contains('时间概览'));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pump();

    expect(find.byType(RichNoteEditor), findsOneWidget);
    expect(find.byType(RichNoteView), findsNothing);
    await tester.tap(find.byIcon(Icons.edit_outlined).evaluate().isEmpty
        ? find.text(UserStorage.l10n.save)
        : find.text(UserStorage.l10n.save));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
