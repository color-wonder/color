import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/domain/models/tag_model.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/ui/character/view_models/persona_avatar_viewmodel.dart';
import 'package:color/ui/timeline/view_models/timeline_viewmodel.dart';
import 'package:color/ui/timeline/widgets/timeline_side_panel.dart';
import 'package:color/utils/result.dart';
import 'package:color/utils/user_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({'language': 'zh'});
    await UserStorage.initL10n();
  });

  testWidgets('shows cards entry, tags without all, calendar, friend and entries',
      (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final vm = TimelineViewModel.forTest(
      autoLoad: false,
      fetchTags: () async => Ok(<TagModel>[
        TagModel(name: '工作', icon: '🏷️'),
        TagModel(name: '生活', icon: '🏷️'),
      ]),
    );
    addTearDown(vm.dispose);
    await vm.fetchTags();
    final persona = PersonaAvatarViewModel(router: ColorRouter());
    addTearDown(persona.dispose);

    final selected = <String>[];
    var closed = 0;
    var insightTaps = 0;
    var calendarTaps = 0;
    var summaryTaps = 0;
    var remindersTaps = 0;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TimelineSidePanel(
            viewModel: vm,
            personaAvatarViewModel: persona,
            onClose: () => closed++,
            onInsightTap: () => insightTaps++,
            onTagTap: selected.add,
            onCalendarTap: () => calendarTaps++,
            onFriendTap: (_) {},
            onSummaryTap: () => summaryTaps++,
            onRemindersTap: () => remindersTaps++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('timeline_side_panel')), findsOneWidget);
    expect(find.byKey(const Key('timeline_side_panel_all_cards')),
        findsOneWidget);
    expect(find.text(UserStorage.l10n.sidePanelAllCards), findsOneWidget);
    expect(find.text(UserStorage.l10n.sidePanelFriend), findsOneWidget);
    expect(find.text(UserStorage.l10n.bottomNavSummary), findsOneWidget);
    expect(find.text(UserStorage.l10n.reminders), findsOneWidget);
    expect(find.text('#工作'), findsNothing);

    await tester.tap(find.byKey(const Key('timeline_side_panel_tags_toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('timeline_side_panel_tag_all')), findsNothing);
    expect(find.text(UserStorage.l10n.timelineFilterAll), findsNothing);
    expect(find.text('#工作'), findsOneWidget);
    expect(find.text('#生活'), findsOneWidget);

    await tester.tap(find.byKey(const Key('timeline_side_panel_tag_工作')));
    await tester.pump();
    expect(selected, ['工作']);
    expect(closed, 0);
    expect(find.byKey(const Key('timeline_side_panel')), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('timeline_side_panel_all_cards')),
    );
    await tester.pump();
    expect(selected, ['工作', 'all']);
    expect(closed, 0);

    await tester.tap(find.byKey(const Key('timeline_side_panel_calendar')));
    await tester.pump();
    expect(calendarTaps, 1);

    await tester.tap(find.byKey(const Key('timeline_side_panel_insight')));
    await tester.pump();
    expect(insightTaps, 1);

    await tester.tap(find.byKey(const Key('timeline_side_panel_summary')));
    await tester.pump();
    expect(summaryTaps, 1);

    await tester.tap(find.byKey(const Key('timeline_side_panel_reminders')));
    await tester.pump();
    expect(remindersTaps, 1);

    await tester.tapAt(const Offset(380, 400));
    await tester.pump();
    expect(closed, 1);

    await tester.drag(
      find.byKey(const Key('timeline_side_panel')),
      const Offset(-140, 0),
    );
    await tester.pump();
    expect(closed, 2);
  });
}
