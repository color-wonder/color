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
      'user_id': 'todo-ui-test',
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

  testWidgets('renders daily items, calendar and toggles completion',
      (tester) async {
    final todayKey = dateKey(LogicalDay.dateOf(DateTime.now()));
    final itemId = await repo.addItem(
      title: 'Morning stretch',
      description: 'Five minutes of mobility',
      kind: TodoKind.daily,
      startDateKey: todayKey,
      longTerm: true,
      reminder: const TodoReminder(mode: TodoReminderMode.daily, hour: 8),
    );
    await repo.addItem(
      title: 'Plan the week',
      kind: TodoKind.weekly,
      startDateKey: todayKey,
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    await repo.addGoal(
      title: 'Ship side project',
      reminder: TodoReminder.disabled,
    );
    await tester.pump();
    await pumpTodo(tester);

    expect(find.text('To-dos'), findsOneWidget);
    expect(find.text('Morning stretch'), findsOneWidget);
    expect(find.text('Five minutes of mobility'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('todo_calendar')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(ValueKey<String>('todo_item_check_$itemId')));
    await tester.pumpAndSettle();
    expect(await repo.listCompletions(), hasLength(1));
    expect(
      find.text(UserStorage.l10n.todoCompletedSection),
      findsOneWidget,
    );
  });

  testWidgets('switches to weekly and goals segments', (tester) async {
    final todayKey = dateKey(LogicalDay.dateOf(DateTime.now()));
    await repo.addItem(
      title: 'Weekly review',
      kind: TodoKind.weekly,
      startDateKey: todayKey,
      longTerm: true,
      reminder: const TodoReminder(
        mode: TodoReminderMode.weekly,
        weekdays: [DateTime.monday, DateTime.friday],
      ),
    );
    final goalId = await repo.addGoal(
      title: 'Read twelve books',
      description: 'One book each month',
      targetDateKey: '2027-12-31',
      reminder: TodoReminder.disabled,
    );
    await tester.pump();
    await pumpTodo(tester);

    await tester.tap(find.byKey(const ValueKey<String>('todo_segment_weekly')));
    await tester.pumpAndSettle();
    expect(find.text('Weekly review'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('todo_calendar')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('todo_segment_goals')));
    await tester.pumpAndSettle();
    expect(find.text('Read twelve books'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('todo_calendar')), findsNothing);

    await tester.tap(find.byKey(ValueKey<String>('todo_goal_$goalId')));
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.text(UserStorage.l10n.todoGoalDetailTitle), findsOneWidget);
    expect(find.text(UserStorage.l10n.todoGoalFollowUpEmpty), findsOneWidget);
  });

  testWidgets('creates a new todo and a new goal through the editor sheets',
      (tester) async {
    await pumpTodo(tester);

    // New daily todo.
    await tester.tap(find.byKey(const ValueKey<String>('todo_header_add')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('todo_editor_title_field')),
      'Drink water',
    );
    await tester.tap(find.byKey(const ValueKey<String>('todo_editor_save')));
    await tester.pumpAndSettle();
    expect(find.text('Drink water'), findsOneWidget);
    final items = await repo.listItems();
    expect(items.map((item) => item.title), contains('Drink water'));

    // New goal.
    await tester.tap(find.byKey(const ValueKey<String>('todo_segment_goals')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('todo_header_add')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('todo_goal_title_field')),
      'Run a half marathon',
    );
    await tester.tap(find.byKey(const ValueKey<String>('todo_goal_save')));
    await tester.pumpAndSettle();
    expect(find.text('Run a half marathon'), findsOneWidget);
    final goals = await repo.listGoals();
    expect(goals.map((goal) => goal.title), contains('Run a half marathon'));
  });

  testWidgets('shows empty state with an add action for goals', (tester) async {
    await pumpTodo(tester);
    await tester.tap(find.byKey(const ValueKey<String>('todo_segment_goals')));
    await tester.pumpAndSettle();
    expect(find.text(UserStorage.l10n.todoEmptyGoals), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filters by status and keyword and shows archived items',
      (tester) async {
    final todayKey = dateKey(LogicalDay.dateOf(DateTime.now()));
    final stretchId = await repo.addItem(
      title: 'Morning stretch',
      kind: TodoKind.daily,
      startDateKey: todayKey,
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    final waterId = await repo.addItem(
      title: 'Drink water',
      kind: TodoKind.daily,
      startDateKey: todayKey,
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    await tester.pump();
    await pumpTodo(tester);

    final search = find.byKey(const ValueKey<String>('todo_search_field'));
    expect(search, findsOneWidget);
    await tester.enterText(search, 'water');
    await tester.pumpAndSettle();
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('Morning stretch'), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('todo_search_clear')));
    await tester.pumpAndSettle();
    expect(find.text('Morning stretch'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);

    await repo.setItemCompleted(stretchId, true,
        now: DateTime.now(), logicalDate: LogicalDay.dateOf(DateTime.now()));
    await vm.reload();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('todo_filter_pending')));
    await tester.pumpAndSettle();
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('Morning stretch'), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('todo_filter_done')));
    await tester.pumpAndSettle();
    expect(find.text('Morning stretch'), findsOneWidget);
    expect(find.text('Drink water'), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('todo_filter_all')));
    await tester.pumpAndSettle();

    await repo.setItemArchived(waterId, true);
    await vm.reload();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('todo_archive_toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('Morning stretch'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
