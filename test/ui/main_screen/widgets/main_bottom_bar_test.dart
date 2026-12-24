import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/ui/main_screen/widgets/main_bottom_bar.dart';
import 'package:color/utils/user_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const timelineKey = ValueKey('test-timeline-tab');
  const libraryKey = ValueKey('test-library-tab');
  const summaryKey = ValueKey('test-summary-tab');
  const aiKey = ValueKey('test-ai-tab');
  const todoKey = ValueKey('test-todo-tab');
  const quickNoteKey = ValueKey('test-quick-note');

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      'user_id': 'bottom-bar-test',
      'language': 'en',
    });
    await UserStorage.initL10n();
  });

  Future<void> pumpBar(
    WidgetTester tester, {
    required int currentTab,
    required VoidCallback onTimelineTap,
    required VoidCallback onLibraryTap,
    VoidCallback? onMoodTap,
    VoidCallback? onAiTap,
    VoidCallback? onTodoTap,
    VoidCallback? onQuickNoteTap,
    double bottomInset = 0,
  }) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = FakeViewPadding(bottom: bottomInset);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Stack(
            children: [
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: MainBottomBar(
                  currentTab: currentTab,
                  onTimelineTap: onTimelineTap,
                  onLibraryTap: onLibraryTap,
                  onMoodTap: onMoodTap ?? () {},
                  onAiTap: onAiTap ?? () {},
                  onTodoTap: onTodoTap ?? () {},
                  onQuickNoteTap: onQuickNoteTap ?? () {},
                  quickNoteButtonKey: quickNoteKey,
                  timelineTabKey: timelineKey,
                  todoTabKey: todoKey,
                  libraryTabKey: libraryKey,
                  moodTabKey: summaryKey,
                  aiTabKey: aiKey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  testWidgets('tapping the Timeline label or icon area switches the tab', (
    tester,
  ) async {
    var timelineTaps = 0;
    var libraryTaps = 0;

    await pumpBar(
      tester,
      currentTab: 1,
      onTimelineTap: () => timelineTaps += 1,
      onLibraryTap: () => libraryTaps += 1,
    );

    await tester.tap(find.text(UserStorage.l10n.bottomNavTimeline));
    await tester.pump();
    expect(timelineTaps, 1);

    final tabBox = tester.getRect(find.byKey(timelineKey));
    await tester.tapAt(tabBox.topLeft + const Offset(8, 8));
    await tester.pump();
    expect(timelineTaps, 2);
    expect(libraryTaps, 0);
  });

  testWidgets('tapping the Library tab area switches the tab', (tester) async {
    var libraryTaps = 0;

    await pumpBar(
      tester,
      currentTab: 0,
      onTimelineTap: () {},
      onLibraryTap: () => libraryTaps += 1,
    );

    await tester.tap(find.text(UserStorage.l10n.bottomNavLibrary));
    await tester.pump();
    expect(libraryTaps, 1);
  });

  testWidgets('home-indicator inset keeps tab labels above the gesture zone', (
    tester,
  ) async {
    const inset = 34.0;
    await pumpBar(
      tester,
      currentTab: 0,
      onTimelineTap: () {},
      onLibraryTap: () {},
      bottomInset: inset,
    );

    final labelBottom =
        tester.getBottomLeft(find.text(UserStorage.l10n.bottomNavTimeline)).dy;
    expect(labelBottom, lessThan(852 - inset));
    expect(
      tester.getSize(find.byType(MainBottomBar)).height,
      MainBottomBar.designHeight + inset,
    );
  });

  testWidgets('Todo tab and floating quick-note button invoke callbacks', (
    tester,
  ) async {
    var todoTaps = 0;
    var quickNoteTaps = 0;
    await pumpBar(
      tester,
      currentTab: 1,
      onTimelineTap: () {},
      onLibraryTap: () {},
      onTodoTap: () => todoTaps += 1,
      onQuickNoteTap: () => quickNoteTaps += 1,
    );

    expect(find.text(UserStorage.l10n.bottomNavTodo), findsOneWidget);
    final todoRect = tester.getRect(find.byKey(todoKey));
    final libraryRect = tester.getRect(find.byKey(libraryKey));
    expect(todoRect.left, lessThan(libraryRect.left));

    await tester.tap(find.byKey(todoKey));
    await tester.pump();
    expect(todoTaps, 1);

    await tester.tap(find.byKey(quickNoteKey));
    await tester.pump();
    expect(quickNoteTaps, 1);
  });

  testWidgets('Mood diary and AI tabs are tappable on the expanded bar', (
    tester,
  ) async {
    var summaryTaps = 0;
    var aiTaps = 0;

    await pumpBar(
      tester,
      currentTab: 0,
      onTimelineTap: () {},
      onLibraryTap: () {},
      onMoodTap: () => summaryTaps += 1,
      onAiTap: () => aiTaps += 1,
    );

    expect(find.text(UserStorage.l10n.moodDiary), findsOneWidget);
    expect(find.text(UserStorage.l10n.bottomNavAi), findsOneWidget);

    await tester.tap(find.byKey(summaryKey));
    await tester.pump();
    expect(summaryTaps, 1);

    await tester.tap(find.byKey(aiKey));
    await tester.pump();
    expect(aiTaps, 1);
  });

  testWidgets('floating quick-note button is hidden on AI tab', (tester) async {
    await pumpBar(
      tester,
      currentTab: 4,
      onTimelineTap: () {},
      onLibraryTap: () {},
      onQuickNoteTap: () {},
    );

    expect(find.byKey(quickNoteKey), findsNothing);
  });
}
