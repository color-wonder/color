import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:color/ui/knowledge/widgets/knowledge_directory_page.dart';
import 'package:color/ui/knowledge/widgets/knowledge_folder_grid.dart';
import 'package:color/utils/user_storage.dart';

import '../../helpers/bundled_test_fonts.dart';

void main() {
  setUpAll(loadBundledTestFonts);
  setUpAll(UserStorage.initL10n);

  testWidgets('custom categories append tappable folder rows',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: KnowledgeFolderGrid(
              folders: const [],
              rootCounts: const {'Learning': 3},
              extraCategories: const ['Learning', 'Projects', '  '],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Learning'), findsOneWidget);
    expect(find.text('Projects'), findsNothing);

    await tester.ensureVisible(find.text('Learning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learning'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(
      tester
          .widget<KnowledgeDirectoryPage>(find.byType(KnowledgeDirectoryPage))
          .path,
      'Learning',
    );
  });
}
