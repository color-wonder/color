import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/db/app_database.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/ui/todo/todo_screen.dart';
import 'package:color/ui/todo/todo_viewmodel.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/user_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late TodoRepository repo;
  late TodoViewModel vm;

  setUp(() async {
    LogicalDay.resetToDefault();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    AppDatabase.setTestInstance(db);
    repo = TodoRepository.instance;
    repo.onRemindersChanged = null;
    SharedPreferences.setMockInitialValues({
      'language': 'en',
      'user_id': 'todo-calendar-test',
    });
    await UserStorage.initL10n();
    vm = TodoViewModel(repository: repo);
    await vm.start();
  });

  tearDown(() async {
    vm.dispose();
    LogicalDay.resetToDefault();
    await db.close();
  });

  Future<void> pumpTodo(WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: TodoScreen(viewModel: vm)),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('month jump panel and year view navigate months and days',
      (tester) async {
    await pumpTodo(tester);
    final initialMonth = vm.focusedMonth;
    final initialSelected = vm.selectedDate;
    final l10n = UserStorage.l10n;

    await tapVisible(
      tester,
      find.byKey(const ValueKey<String>('todo_calendar_month_label')),
    );
    expect(
      find.byKey(const ValueKey<String>('todo_calendar_jump_sheet')),
      findsOneWidget,
    );
    expect(find.text(l10n.todoCalendarPickTitle), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('todo_calendar_jump_month_3')),
    );
    await tester.pumpAndSettle();
    expect(vm.focusedMonth, DateTime(initialMonth.year, 3));
    expect(vm.selectedDate, initialSelected);

    await tapVisible(
      tester,
      find.byKey(const ValueKey<String>('todo_calendar_month_label')),
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('todo_calendar_year_view_button')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('todo_year_grid')), findsOneWidget);

    final targetYear = initialMonth.year + 1;
    await tester.tap(find.byKey(const ValueKey<String>('todo_year_next')));
    await tester.pumpAndSettle();
    final target = DateTime(targetYear, 1, 15);
    final dayKey = ValueKey<String>('todo_year_day_${dateKey(target)}');
    await tapVisible(tester, find.byKey(dayKey));

    expect(vm.selectedDate, target);
    expect(vm.focusedMonth, DateTime(targetYear, 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('swiping the month body changes the focused month', (tester) async {
    await pumpTodo(tester);
    final start = vm.focusedMonth;
    await tester.fling(
      find.byKey(const ValueKey<String>('todo_calendar_month_body')),
      const Offset(-300, 0),
      1200,
    );
    await tester.pumpAndSettle();
    expect(vm.focusedMonth, DateTime(start.year, start.month + 1));
  });

  testWidgets('bottom add row creates described non-long-term items on the selected day',
      (tester) async {
    await pumpTodo(tester);
    final today = LogicalDay.dateOf(DateTime.now());
    final future = LogicalDay.addDays(today, 3);
    final l10n = UserStorage.l10n;
    vm.selectDate(future);
    await tester.pumpAndSettle();

    expect(find.textContaining(l10n.todoFutureNoComplete), findsOneWidget);
    await tapVisible(
      tester,
      find.byKey(const ValueKey<String>('todo_list_add_button')),
    );

    final descField = tester.widget<TextField>(
      find.byKey(const ValueKey<String>('todo_editor_description_field')),
    );
    expect(descField.minLines, 4);
    expect(descField.maxLines, 4);
    final longTermSwitch = tester.widget<SwitchListTile>(
      find.byKey(const ValueKey<String>('todo_editor_long_term_switch')),
    );
    expect(longTermSwitch.value, isFalse);
    expect(
      find.byKey(const ValueKey<String>('todo_editor_once_reminder_switch')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const ValueKey<String>('todo_editor_title_field')),
      'Future task',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('todo_editor_description_field')),
      'Plan ahead',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('todo_editor_note_field')),
      'note',
    );
    await tester.tap(find.byKey(const ValueKey<String>('todo_editor_save')));
    await tester.pumpAndSettle();

    final item = (await repo.listItems()).single;
    expect(item.title, 'Future task');
    expect(item.description, 'Plan ahead');
    expect(item.kind, TodoKind.daily);
    expect(item.startDateKey, dateKey(future));
    expect(item.longTerm, isFalse);
    expect(find.text('Future task'), findsOneWidget);
    expect(find.text('Plan ahead'), findsOneWidget);

    // Future checkbox is locked.
    await tapVisible(
      tester,
      find.byKey(ValueKey<String>('todo_item_check_${item.id}')),
    );
    expect(await repo.listCompletions(), isEmpty);

    // Past day: add and back-fill completion.
    final past = LogicalDay.addDays(today, -2);
    vm.selectDate(past);
    await tester.pumpAndSettle();
    expect(find.textContaining(l10n.todoHistoryReadOnly), findsNothing);
    await tapVisible(
      tester,
      find.byKey(const ValueKey<String>('todo_list_add_button')),
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('todo_editor_title_field')),
      'Past task',
    );
    await tester.tap(find.byKey(const ValueKey<String>('todo_editor_save')));
    await tester.pumpAndSettle();
    final pastItem =
        (await repo.listItems()).firstWhere((e) => e.title == 'Past task');
    expect(pastItem.startDateKey, dateKey(past));
    await tapVisible(
      tester,
      find.byKey(ValueKey<String>('todo_item_check_${pastItem.id}')),
    );
    final completions = await repo.listCompletions();
    expect(completions.single.periodKey, dateKey(past));
    expect(completions.single.logicalDate, dateKey(past));
  });

  testWidgets('long-term weekly todo editor switches reminder panel and saves',
      (tester) async {
    await pumpTodo(tester);
    await tapVisible(
      tester,
      find.byKey(const ValueKey<String>('todo_segment_weekly')),
    );
    await tapVisible(
      tester,
      find.byKey(const ValueKey<String>('todo_list_add_button')),
    );
    expect(
      find.byKey(const ValueKey<String>('todo_editor_kind_weekly')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('todo_editor_kind_weekly')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('todo_editor_long_term_switch')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('todo_reminder_switch')),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('todo_editor_title_field')),
      'Tuesday review',
    );
    await tester.tap(find.byKey(const ValueKey<String>('todo_editor_save')));
    await tester.pumpAndSettle();

    final item = (await repo.listItems()).single;
    expect(item.kind, TodoKind.weekly);
    expect(item.longTerm, isTrue);
    expect(item.startDateKey, dateKey(LogicalDay.dateOf(DateTime.now())));
    expect(find.text('Tuesday review'), findsOneWidget);
  });
}
