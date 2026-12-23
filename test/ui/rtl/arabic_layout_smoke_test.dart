import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/ui/insight/widgets/insight_cards/summary_card.dart';
import 'package:color/ui/main_screen/widgets/main_bottom_bar.dart';
import 'package:color/ui/timeline/view_models/timeline_viewmodel.dart';
import 'package:color/ui/timeline/widgets/timeline_side_panel.dart';
import 'package:color/ui/character/view_models/persona_avatar_viewmodel.dart';
import 'package:color/utils/user_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'user_id': 'rtl-smoke-test',
      'language': 'ar',
    });
    await UserStorage.setLocale(const Locale('ar'));
    await UserStorage.initL10n();
  });

  Future<void> pumpArabicRtl(
    WidgetTester tester,
    Widget child, {
    Size viewport = const Size(393, 852),
  }) async {
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: child,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  testWidgets('MainBottomBar lays out without overflow in Arabic RTL', (
    tester,
  ) async {
    await pumpArabicRtl(
      tester,
      Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: MainBottomBar(
            currentTab: 0,
            onTimelineTap: () {},
            onLibraryTap: () {},
            onTodoTap: () {},
            onQuickNoteTap: () {},
          ),
        ),
      ),
    );

    expect(find.byType(MainBottomBar), findsOneWidget);
    expect(find.text(UserStorage.l10n.bottomNavTimeline), findsOneWidget);
    expect(find.text(UserStorage.l10n.bottomNavLibrary), findsOneWidget);
  });

  testWidgets('TimelineSidePanel lays out without overflow in Arabic RTL', (
    tester,
  ) async {
    final viewModel = TimelineViewModel(
      router: ColorRouter(),
      autoLoad: false,
    );
    final persona = PersonaAvatarViewModel(router: ColorRouter());
    addTearDown(viewModel.dispose);
    addTearDown(persona.dispose);

    await pumpArabicRtl(
      tester,
      Scaffold(
        body: TimelineSidePanel(
          viewModel: viewModel,
          personaAvatarViewModel: persona,
          onClose: () {},
          onInsightTap: () {},
          onTagTap: (_) {},
          onCalendarTap: () {},
          onFriendTap: (_) {},
          onSummaryTap: () {},
          onRemindersTap: () {},
        ),
      ),
    );

    expect(find.byKey(const Key('timeline_side_panel')), findsOneWidget);
    expect(find.text(UserStorage.l10n.insights), findsOneWidget);
    expect(find.text(UserStorage.l10n.bottomNavSummary), findsOneWidget);
  });

  testWidgets('SummaryCard metrics lay out without overflow in Arabic RTL', (
    tester,
  ) async {
    await pumpArabicRtl(
      tester,
      SingleChildScrollView(
        child: SummaryCard(
          tag: 'ملخص',
          title: 'نشاط الأسبوع',
          date: '٠٢/٠٩',
          insightContent: 'هذا نص تجريبي باللغة العربية للتحقق من الاتجاه.',
          metrics: [
            SummaryMetric(label: 'الخطوات', value: '8,420'),
            SummaryMetric(label: 'الساعات', value: '6.5'),
            SummaryMetric(label: 'الجلسات', value: '12'),
          ],
        ),
      ),
      viewport: const Size(360, 640),
    );

    expect(find.byType(SummaryCard), findsOneWidget);
    expect(find.text('8,420'), findsOneWidget);
  });
}
