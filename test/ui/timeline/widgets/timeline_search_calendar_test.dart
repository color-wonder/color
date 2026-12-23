import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/domain/models/timeline_card_model.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/ui/insight/view_models/insight_viewmodel.dart';
import 'package:color/ui/timeline/view_models/timeline_viewmodel.dart';
import 'package:color/ui/timeline/widgets/timeline_screen.dart';
import 'package:color/utils/date_util.dart';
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

  testWidgets('search field, dropdown calendar and date chip work together',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final searched = <String>[];
    final vm = TimelineViewModel.forTest(
      fetchTimelineCards: ({
        int page = 1,
        int limit = 20,
        List<String>? tags,
        DateTime? dateFrom,
        DateTime? dateTo,
      }) async =>
          const Ok(<TimelineCardModel>[]),
      fetchSearchCards: (
          query, {
          int limit = 50,
          int offset = 0,
          String? tag,
          int? fromSeconds,
          int? toSeconds,
        }) async {
        searched.add(query);
        return const Ok(<TimelineCardModel>[]);
      },
    );
    final insight = InsightViewModel(router: ColorRouter());
    addTearDown(vm.dispose);
    addTearDown(insight.dispose);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TimelineScreen(
            viewModel: vm,
            insightViewModel: insight,
            onInputTap: () {},
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('timeline_search_field')), findsOneWidget);
    expect(find.byKey(const Key('timeline_calendar_button')), findsOneWidget);
    expect(find.byKey(const Key('timeline_calendar_panel')), findsNothing);

    await tester.tap(find.byKey(const Key('timeline_calendar_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byKey(const Key('timeline_calendar_panel')), findsOneWidget);

    final today = DateTime.now();
    await tester.tap(find.byKey(ValueKey('timeline_calendar_day_${dateKey(today)}')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(vm.selectedDate, DateTime(today.year, today.month, today.day));
    expect(find.byKey(const Key('timeline_calendar_panel')), findsNothing);
    expect(find.byKey(const Key('timeline_date_chip')), findsOneWidget);

    await tester.tap(find.byKey(const Key('timeline_date_chip_clear')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(vm.selectedDate, isNull);
    expect(find.byKey(const Key('timeline_date_chip')), findsNothing);

    await tester.enterText(
      find.byKey(const Key('timeline_search_field')),
      'meeting',
    );
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
    expect(vm.searchQuery, 'meeting');
    expect(searched, ['meeting']);
  });
}
