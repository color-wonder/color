import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:color/domain/models/app_skin.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/ui/core/cards/templates/temporal/event_card.dart';
import 'package:color/ui/core/cards/templates/temporal/procedure_card.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/user_storage.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({'language': 'zh'});
    await UserStorage.initL10n();
    AppColors.apply(AppSkin.eyeCare);
  });

  tearDown(() {
    AppColors.apply(AppSkin.eyeCare);
  });

  Future<void> pumpCard(WidgetTester tester, Widget card) {
    return tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: card),
      ),
    );
  }

  for (final skin in AppSkin.values) {
    testWidgets('EventCard surface and title follow skin tokens (${skin.name})',
        (tester) async {
      AppColors.apply(skin);
      await pumpCard(
        tester,
        const EventCard(
          data: {
            'title': 'Dentist appointment',
            'start_time': '2026-12-18T09:30:00',
            'end_time': '2026-12-18T10:15:00',
          },
        ),
      );

      final cardDecorations = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(EventCard),
              matching: find.byType(Container),
            ),
          )
          .map((c) => c.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.borderRadius == BorderRadius.circular(24))
          .toList();
      expect(cardDecorations, hasLength(1));
      final decoration = cardDecorations.single;
      expect(decoration.color, AppColors.cardBackground);
      expect((decoration.border! as Border).top.color, AppColors.border);

      final title = tester.widget<Text>(find.text('Dentist appointment'));
      expect(title.style!.color, AppColors.textPrimary);
      // The title must stay readable on the card surface in every skin
      // (the old hard-coded white surface made it near-white on white at night).
      expect(_contrast(title.style!.color!, decoration.color!), greaterThan(4.5));
    });

    testWidgets('ProcedureCard step numbers follow skin tokens (${skin.name})',
        (tester) async {
      AppColors.apply(skin);
      await pumpCard(
        tester,
        const ProcedureCard(
          data: {
            'title': 'Packing list',
            'steps': ['Shoes', 'Charger'],
          },
        ),
      );

      final number = tester.widget<Text>(find.text('1'));
      expect(number.style!.color, AppColors.primary);
      expect(_contrast(AppColors.primary, AppColors.cardBackground),
          greaterThan(3.0));
    });
  }
}
