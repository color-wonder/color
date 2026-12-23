import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/mood_diary_service.dart';
import 'package:color/domain/models/mood_models.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/mood/widgets/mood_diary_page.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/day_boundary.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/user_storage.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/workspace_test_paths.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const user = 'mood-page-user';
  late Directory tempDir;
  late PathProviderPlatform originalPathProvider;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() async {
    LogicalDay.resetToDefault();
    DayBoundary.notifier.value = LogicalDay.startMinutes;
    SharedPreferences.setMockInitialValues({'language': 'zh'});
    await UserStorage.initL10n();
    await UserStorage.saveUser(user);
    tempDir = await Directory.systemTemp.createTemp('color_mood_page_test_');
    originalPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = WorkspaceTestPaths(tempDir.path);
    await FileSystemService.init(tempDir.path);
  });

  tearDown(() async {
    LogicalDay.resetToDefault();
    DayBoundary.notifier.value = LogicalDay.startMinutes;
    PathProviderPlatform.instance = originalPathProvider;
    try {
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    } catch (_) {}
  });

  testWidgets('shows a daily card and opens the add and custom-mood sheets', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final now = DateTime.now();
    final dayKey = dateKey(now);
    await tester.runAsync(() async {
      await MoodDiaryService.instance.addRecord(
        user,
        dayKey: dayKey,
        timestampMs: now.millisecondsSinceEpoch,
        moodId: 'default_happy_0',
        name: '开心',
        emoji: '😊',
        category: MoodCategory.happy,
        content: '早上好',
      );
    });

    await tester.runAsync(() async {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MoodDiaryPage(),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump();

    expect(find.text(UserStorage.l10n.moodDiary), findsOneWidget);
    expect(find.byKey(const Key('mood_calendar')), findsOneWidget);
    expect(find.text('开心'), findsOneWidget);
    expect(find.text('早上好'), findsOneWidget);
    expect(find.textContaining('本月记录 1 天'), findsOneWidget);

    await tester.tap(find.byKey(const Key('mood_add_button')));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    expect(find.byKey(const Key('mood_submit_button')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('mood_option_default_calm_0')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('mood_content_field')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('mood_content_field')), '午后放松');
    await tester.pump();

    await tester.tap(find.byKey(const Key('mood_custom_open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mood_custom_name_field')), findsOneWidget);
    await tester.tap(find.byKey(const Key('mood_custom_done_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('mood_submit_button')), findsOneWidget);
    expect(find.text('午后放松'), findsOneWidget);
  });

  testWidgets(
      'uses natural calendar day (00:00) after midnight regardless of custom day start',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Custom day start is 04:00, while current time is 2026-12-20 00:30.
    // LogicalDay maps this instant to 2026-12-19, but MoodDiary must stay on 2026-12-20.
    await tester.runAsync(() => DayBoundary.setStartMinutes(4 * 60));
    final fakeNow = DateTime(2026, 12, 20, 0, 30);
    expect(LogicalDay.dateKeyOf(fakeNow), '2026-12-19');

    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MoodDiaryPage(now: () => fakeNow),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();

    // Calendar "today" highlight must be on 2026-12-20, not 2026-12-19.
    final todaySurface = tester.widget<AppSurface>(
      find.byKey(const ValueKey('mood_calendar_day_2026-12-20')),
    );
    final yesterdaySurface = tester.widget<AppSurface>(
      find.byKey(const ValueKey('mood_calendar_day_2026-12-19')),
    );
    expect(todaySurface.color, AppColors.iconBgLight);
    expect(yesterdaySurface.color, Colors.transparent);

    // Adding a mood defaults to natural today (12/20) and saves under 2026-12-20.
    await tester.runAsync(
      () => tester.tap(find.byKey(const Key('mood_add_button'))),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('mood_date_picker')),
        matching: find.textContaining('12月20日'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('mood_option_default_happy_0')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('mood_submit_button')));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('mood_submit_button')));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    final saved = await tester.runAsync(
      () => MoodDiaryService.instance.load(user),
    );
    expect(saved!.records, hasLength(1));
    expect(saved.records.single.dayKey, '2026-12-20');
    expect(saved.records.single.timestampMs, fakeNow.millisecondsSinceEpoch);
    expect(find.textContaining('本月记录 1 天'), findsOneWidget);

    // Changing DayBoundary again to 06:00 must not shift today or day grouping.
    await tester.runAsync(() => DayBoundary.setStartMinutes(6 * 60));
    await tester.pump();
    final todayAfterChange = tester.widget<AppSurface>(
      find.byKey(const ValueKey('mood_calendar_day_2026-12-20')),
    );
    expect(todayAfterChange.color, AppColors.iconBgLight);
  });

  testWidgets(
      'counts cross-year midnight mood in the new natural month and allows picking natural today',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Custom day start is 05:00; current time is 2027-01-01 00:15.
    // LogicalDay still treats this as 2026-12-31.
    await tester.runAsync(() => DayBoundary.setStartMinutes(5 * 60));
    final fakeNow = DateTime(2027, 1, 1, 0, 15);
    expect(LogicalDay.dateKeyOf(fakeNow), '2026-12-31');

    // Seed an existing record on 2026-12-31.
    late MoodRecord seeded;
    await tester.runAsync(() async {
      seeded = await MoodDiaryService.instance.addRecord(
        user,
        dayKey: '2026-12-31',
        timestampMs: DateTime(2026, 12, 31, 23, 30).millisecondsSinceEpoch,
        moodId: 'default_calm_0',
        name: '平静',
        emoji: '😌',
        category: MoodCategory.calm,
        content: '跨年前',
      );
    });

    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MoodDiaryPage(now: () => fakeNow),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();

    // Visible month is Jan 2027 with 0 entries so far, and Jan 1 is highlighted as today.
    expect(
      find.byKey(const ValueKey('mood_calendar_day_2027-01-01')),
      findsOneWidget,
    );
    final jan1Surface = tester.widget<AppSurface>(
      find.byKey(const ValueKey('mood_calendar_day_2027-01-01')),
    );
    expect(jan1Surface.color, AppColors.iconBgLight);
    expect(find.text(UserStorage.l10n.moodMonthSummaryNoMood), findsOneWidget);

    // Add a new mood at 00:15 on 2027-01-01 -> saved in 2027-01-01 and counted in Jan 2027.
    await tester.runAsync(
      () => tester.tap(find.byKey(const Key('mood_add_button'))),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mood_option_default_happy_0')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('mood_submit_button')));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('mood_submit_button')));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    expect(find.textContaining('本月记录 1 天'), findsOneWidget);

    // Edit the 2026-12-31 record and verify the date picker permits moving it to natural today (2027-01-01).
    await tester.ensureVisible(find.byKey(ValueKey('mood_record_${seeded.id}')));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => tester.tap(find.byKey(ValueKey('mood_record_${seeded.id}'))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('mood_date_picker')));
    await tester.pumpAndSettle();
    final dialog = find.byType(DatePickerDialog);
    expect(dialog, findsOneWidget);
    // Navigate from Dec 2026 to Jan 2027 in Material DatePicker and pick day 1.
    final nextMonthBtn = find.descendant(
      of: dialog,
      matching: find.byIcon(Icons.chevron_right),
    );
    expect(nextMonthBtn, findsOneWidget);
    await tester.tap(nextMonthBtn);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: dialog, matching: find.text('1')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: dialog, matching: find.text('确定')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('mood_date_picker')),
        matching: find.textContaining('1月1日'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows trend, distribution, search and multi-emoji days',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final fixedNow = DateTime(2026, 12, 20, 10);
    final day1 = DateTime(2026, 12, 19, 8);
    await tester.runAsync(() async {
      await MoodDiaryService.instance.addRecord(
        user,
        dayKey: '2026-12-19',
        timestampMs: day1.millisecondsSinceEpoch,
        moodId: 'default_happy_0',
        name: '开心',
        emoji: '😊',
        category: MoodCategory.happy,
        content: '跑步五公里',
      );
      await MoodDiaryService.instance.addRecord(
        user,
        dayKey: '2026-12-20',
        timestampMs: DateTime(2026, 12, 20, 8).millisecondsSinceEpoch,
        moodId: 'default_happy_0',
        name: '开心',
        emoji: '😊',
        category: MoodCategory.happy,
        content: '早上好',
      );
      await MoodDiaryService.instance.addRecord(
        user,
        dayKey: '2026-12-20',
        timestampMs: DateTime(2026, 12, 20, 9).millisecondsSinceEpoch,
        moodId: 'default_calm_0',
        name: '平静',
        emoji: '😌',
        category: MoodCategory.calm,
        content: '午后散步',
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MoodDiaryPage(now: () => fixedNow),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump();

    final l10n = UserStorage.l10n;
    // Two entries on the same day show both emojis in the calendar cell.
    expect(find.text('😊😌'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('mood_trend_card')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mood_trend_card')), findsOneWidget);
    expect(find.text(l10n.moodTrendTitle), findsOneWidget);
    expect(find.text(l10n.moodDistributionTitle), findsOneWidget);

    final yearChip = find.byKey(const Key('mood_trend_year'));
    await tester.ensureVisible(yearChip);
    await tester.pump();
    await tester.tap(yearChip);
    await tester.pump();
    expect(tester.takeException(), isNull);

    final scrollable = find.byType(Scrollable).first;
    final search = find.byKey(const Key('mood_search_field'));
    await tester.scrollUntilVisible(search, -300, scrollable: scrollable);
    await tester.pumpAndSettle();
    await tester.enterText(search, '跑步');
    await tester.pump();
    expect(find.text('跑步五公里'), findsOneWidget);
    expect(find.text('早上好'), findsNothing);
    expect(find.byKey(const Key('mood_search_clear')), findsOneWidget);

    expect(find.byKey(const Key('mood_search_clear')), findsOneWidget);
    await tester.enterText(search, '');
    await tester.pump();
    expect(find.byKey(const Key('mood_search_clear')), findsNothing);
    expect(find.text('跑步五公里'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
