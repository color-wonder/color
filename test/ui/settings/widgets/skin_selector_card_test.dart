import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:color/domain/models/app_skin.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/settings/widgets/skin_selector_card.dart';
import 'package:color/utils/user_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'language': 'zh'});
    UserStorage.resetPrefsCache();
    await UserStorage.initL10n();
  });

  testWidgets('shows all skins without a restart hint and reports the tap', (
    tester,
  ) async {
    AppSkin? tapped;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SkinSelectorCard(
            selectedSkin: AppSkin.eyeCare,
            onSelected: (skin) => tapped = skin,
          ),
        ),
      ),
    );

    expect(find.text('皮肤'), findsOneWidget);
    expect(find.text('默认'), findsOneWidget);
    expect(find.text('护眼'), findsOneWidget);
    expect(find.text('黑夜'), findsOneWidget);
    expect(find.text('切换后需重启 App 生效'), findsNothing);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

    await tester.tap(find.text('默认'));
    await tester.pumpAndSettle();
    expect(tapped, AppSkin.classic);

    await tester.tap(find.text('护眼'));
    await tester.pumpAndSettle();
    expect(tapped, AppSkin.eyeCare);

    await tester.tap(find.text('黑夜'));
    await tester.pumpAndSettle();
    expect(tapped, AppSkin.night);
  });

  testWidgets('checkmark follows the saved selection', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SkinSelectorCard(
            selectedSkin: AppSkin.classic,
            onSelected: (_) {},
          ),
        ),
      ),
    );

    // The single checkmark sits inside the capsule of the selected skin.
    final check = find.byIcon(Icons.check_circle_rounded);
    expect(check, findsOneWidget);
    final selectedCapsule = find.ancestor(
      of: check,
      matching: find.byType(InkWell),
    );
    expect(
      find.descendant(of: selectedCapsule, matching: find.text('默认')),
      findsOneWidget,
    );
    final icon = tester.widget<Icon>(check);
    expect(icon.color, AppColors.primary);
  });


  testWidgets('follow system capsule reports its own tap', (tester) async {
    var followTaps = 0;
    AppSkin? tapped;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SkinSelectorCard(
            selectedSkin: AppSkin.night,
            followSystem: false,
            onSelected: (skin) => tapped = skin,
            onFollowSystemSelected: () => followTaps++,
          ),
        ),
      ),
    );

    expect(find.text('跟随系统'), findsOneWidget);
    await tester.tap(find.byKey(const Key('skin_option_follow_system')));
    await tester.pumpAndSettle();
    expect(followTaps, 1);
    expect(tapped, isNull);
  });

  testWidgets('follow system checkmark replaces the skin checkmark', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SkinSelectorCard(
            selectedSkin: AppSkin.eyeCare,
            followSystem: true,
            onSelected: (_) {},
            onFollowSystemSelected: () {},
          ),
        ),
      ),
    );

    final check = find.byIcon(Icons.check_circle_rounded);
    expect(check, findsOneWidget);
    final selectedCapsule = find.ancestor(
      of: check,
      matching: find.byType(InkWell),
    );
    expect(
      find.descendant(of: selectedCapsule, matching: find.text('跟随系统')),
      findsOneWidget,
    );
  });
}
