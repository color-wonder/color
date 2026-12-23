import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/widget_action_service.dart';
import 'package:color/db/app_database.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/ui/widget_editor/widget_editor_sheet.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/user_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(WidgetActionService.channelName);
  late AppDatabase db;
  late TodoRepository repo;
  late Directory tempDir;
  late List<MethodCall> channelCalls;
  late Map<String, String> storedConfigs;

  setUp(() async {
    LogicalDay.resetToDefault();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    AppDatabase.setTestInstance(db);
    repo = TodoRepository.instance;
    repo.onRemindersChanged = null;

    SharedPreferences.setMockInitialValues({
      'language': 'en',
      'user_id': 'widget-editor-user',
    });
    await UserStorage.initL10n();
    tempDir = await Directory.systemTemp.createTemp('color_widget_editor_');
    await FileSystemService.init(tempDir.path);

    channelCalls = <MethodCall>[];
    storedConfigs = {
      '5': jsonEncode({
        'type': 'note',
        'cardId': null,
        'goalId': null,
        'updatedAt': 0,
      }),
    };
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      channelCalls.add(call);
      switch (call.method) {
        case 'getWidgetConfigs':
          return Map<String, dynamic>.from(storedConfigs);
        case 'setWidgetConfig':
          final args = Map<String, dynamic>.from(call.arguments as Map);
          final widgetId = args['widgetId'].toString();
          storedConfigs[widgetId] = args['config'].toString();
          return true;
        case 'updateSnapshot':
          return true;
        case 'consumeInitialWidgetAction':
          return null;
        default:
          return null;
      }
    });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    LogicalDay.resetToDefault();
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<void> pumpEditor(WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => showWidgetEditorSheet(
                  context: context,
                  widgetId: '5',
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('switches to goal type and saves the selected goal',
      (tester) async {
    final l10n = UserStorage.l10n;
    final goalId = await repo.addGoal(
      title: 'Launch reading',
      targetDateKey: '2027-03-01',
      reminder: TodoReminder.disabled,
    );
    await pumpEditor(tester);

    expect(find.text(l10n.widgetEditorTitle), findsOneWidget);
    expect(find.text(l10n.widgetTypeNote), findsOneWidget);

    await tester.tap(find.text(l10n.widgetTypeGoal));
    await tester.pumpAndSettle();
    expect(find.text('Launch reading'), findsOneWidget);

    await tester.tap(find.text('Launch reading'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();

    final setCall = channelCalls.lastWhere(
      (call) => call.method == 'setWidgetConfig',
    );
    final args = Map<String, dynamic>.from(setCall.arguments as Map);
    final saved = jsonDecode(args['config'] as String) as Map<String, dynamic>;
    expect(saved['type'], 'goal');
    expect(saved['goalId'], goalId);
  });

  testWidgets('note type shows the input and saved hint', (tester) async {
    final l10n = UserStorage.l10n;
    await pumpEditor(tester);

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text(l10n.widgetNoteHint), findsOneWidget);
    expect(find.text(l10n.widgetNoteSavedHint), findsOneWidget);
    // Unbound note hides the "write another" / "clear" actions until a card is
    // bound by the first save.
    expect(find.text(l10n.widgetSaveAndNew), findsNothing);
    expect(find.text(l10n.widgetClearContent), findsNothing);

    await tester.tap(find.text(l10n.widgetTypeTodo));
    await tester.pumpAndSettle();
    expect(find.text(l10n.widgetTodoReadOnlyHint), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });
}
