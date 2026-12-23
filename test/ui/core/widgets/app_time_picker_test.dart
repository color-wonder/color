import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:color/ui/core/widgets/app_time_picker.dart';
import 'package:color/utils/user_storage.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'language': 'en'});
    await UserStorage.initL10n();
  });

  group('parseAppTimeInput', () {
    test('accepts common 24-hour time formats', () {
      expect(parseAppTimeInput('08:30'), const TimeOfDay(hour: 8, minute: 30));
      expect(parseAppTimeInput('8:30'), const TimeOfDay(hour: 8, minute: 30));
      expect(parseAppTimeInput('0830'), const TimeOfDay(hour: 8, minute: 30));
      expect(parseAppTimeInput('830'), const TimeOfDay(hour: 8, minute: 30));
      expect(
        parseAppTimeInput(' ２1：05 '.replaceAll('２', '2')),
        const TimeOfDay(hour: 21, minute: 5),
      );
      expect(parseAppTimeInput('00:00'), const TimeOfDay(hour: 0, minute: 0));
      expect(parseAppTimeInput('23:59'), const TimeOfDay(hour: 23, minute: 59));
    });

    test('rejects invalid values', () {
      expect(parseAppTimeInput(''), isNull);
      expect(parseAppTimeInput('24:00'), isNull);
      expect(parseAppTimeInput('12:60'), isNull);
      expect(parseAppTimeInput('12:5'), isNull);
      expect(parseAppTimeInput('12345'), isNull);
      expect(parseAppTimeInput('ab:cd'), isNull);
    });
  });

  testWidgets('preset selection and save return the chosen time',
      (tester) async {
    TimeOfDay? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                key: const ValueKey<String>('open_picker'),
                onPressed: () async {
                  result = await showAppTimePicker(
                    context,
                    initialTime: const TimeOfDay(hour: 9, minute: 15),
                    presets: const [
                      TimeOfDay(hour: 8, minute: 0),
                      TimeOfDay(hour: 12, minute: 30),
                    ],
                  );
                },
                child: Text(UserStorage.l10n.appTimePickerTitle),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('open_picker')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('app_time_picker_hour_wheel')),
        findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('app_time_picker_preset_12:30')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('app_time_picker_save')));
    await tester.pumpAndSettle();

    expect(result, const TimeOfDay(hour: 12, minute: 30));
  });

  testWidgets('keyboard mode validates and saves manual time',
      (tester) async {
    TimeOfDay? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                key: const ValueKey<String>('open_picker'),
                onPressed: () async {
                  result = await showAppTimePicker(
                    context,
                    initialTime: const TimeOfDay(hour: 9, minute: 15),
                    presets: const [],
                  );
                },
                child: Text(UserStorage.l10n.appTimePickerTitle),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('open_picker')));
    await tester.pumpAndSettle();
    await tester
        .tap(find.byKey(const ValueKey<String>('app_time_picker_keyboard_mode')));
    await tester.pumpAndSettle();

    final field =
        find.byKey(const ValueKey<String>('app_time_picker_manual_field'));
    await tester.enterText(field, '25:90');
    await tester.tap(find.byKey(const ValueKey<String>('app_time_picker_save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('app_time_picker_error')),
        findsOneWidget);
    expect(result, isNull);

    await tester.enterText(field, '2130');
    await tester.tap(find.byKey(const ValueKey<String>('app_time_picker_save')));
    await tester.pumpAndSettle();
    expect(result, const TimeOfDay(hour: 21, minute: 30));
  });
}
