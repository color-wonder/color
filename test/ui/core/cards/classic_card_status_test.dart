import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:color/ui/core/cards/templates/classic_card.dart';
import 'package:color/utils/user_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await UserStorage.initL10n();
  });

  testWidgets('failed classic card exposes the failure reason sheet',
      (tester) async {
    const failureReason =
        'Card Agent did not produce a completed persisted card.';

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ClassicCard(
            data: {
              'content': 'A card waiting for recovery.',
              'status': 'failed',
              'failure_reason': failureReason,
            },
          ),
        ),
      ),
    );

    expect(find.text(failureReason), findsNothing);

    await tester.tap(find.text(UserStorage.l10n.failedStatus));
    await tester.pumpAndSettle();

    expect(find.text(failureReason), findsOneWidget);
  });

  testWidgets('classic card preview keeps one blank line between paragraphs',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ClassicCard(
            data: {
              'content': '12:22 第一条\n\n\n\n18:01\n\n\n\n#每时统计',
              'status': 'completed',
            },
          ),
        ),
      ),
    );

    expect(find.text('12:22 第一条\n\n18:01\n\n#每时统计'), findsOneWidget);
  });

  testWidgets('classic card prefers rich content for the preview',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ClassicCard(
            data: {
              'content': '旧正文\n\n\n\n旧正文第二行',
              'rich_content':
                  '[{"insert":"新正文\\n"},{"insert":"\\n"},{"insert":"新正文第二行\\n"}]',
              'status': 'completed',
            },
          ),
        ),
      ),
    );

    expect(find.text('新正文\n\n新正文第二行'), findsOneWidget);
  });
}
