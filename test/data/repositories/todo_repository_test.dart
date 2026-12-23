import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/db/app_database.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/utils/logical_day.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late TodoRepository repository;
  var now = DateTime(2026, 12, 19, 10);

  setUp(() {
    LogicalDay.resetToDefault();
    now = DateTime(2026, 12, 19, 10);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    AppDatabase.setTestInstance(db);
    repository = TodoRepository(db: db, now: () => now);
    repository.onRemindersChanged = () async {};
  });

  tearDown(() async {
    LogicalDay.resetToDefault();
    await db.close();
  });

  test('adds, lists, updates and deletes todo items', () async {
    final id = await repository.addItem(
      title: '  Read 20 minutes  ',
      description: ' Deep work before breakfast ',
      note: ' before breakfast ',
      kind: TodoKind.daily,
      startDateKey: '2026-12-19',
      longTerm: true,
      reminder: const TodoReminder(
        mode: TodoReminderMode.daily,
        hour: 8,
        minute: 30,
      ),
    );
    var items = await repository.listItems();
    expect(items, hasLength(1));
    expect(items.single.title, 'Read 20 minutes');
    expect(items.single.description, 'Deep work before breakfast');
    expect(items.single.note, 'before breakfast');
    expect(items.single.startDateKey, '2026-12-19');
    expect(items.single.longTerm, isTrue);
    expect(items.single.reminder.mode, TodoReminderMode.daily);
    expect(items.single.createdAt, now.millisecondsSinceEpoch);

    await repository.updateItem(items.single.copyWith(
      title: 'Read 30 minutes',
      description: 'Evening reading',
      kind: TodoKind.weekly,
      startDateKey: '2026-12-15',
      longTerm: false,
      reminder: const TodoReminder(mode: TodoReminderMode.daily, hour: 9),
    ));
    final updated = (await repository.getItem(id))!;
    expect(updated.title, 'Read 30 minutes');
    expect(updated.description, 'Evening reading');
    expect(updated.kind, TodoKind.weekly);
    expect(updated.startDateKey, '2026-12-15');
    expect(updated.longTerm, isFalse);
    // Single-occurrence items normalize reminders to atDue.
    expect(updated.reminder.mode, TodoReminderMode.atDue);

    await repository.updateItem(updated.copyWith(
      longTerm: true,
      reminder: const TodoReminder(mode: TodoReminderMode.atDue, hour: 7, minute: 15),
    ));
    final recurring = (await repository.getItem(id))!;
    // Recurring items normalize atDue back to a repeating reminder.
    expect(recurring.reminder.mode, TodoReminderMode.daily);
    expect(recurring.reminder.hour, 7);
    expect(recurring.reminder.minute, 15);

    await repository.deleteItem(id);
    expect(await repository.listItems(), isEmpty);
  });

  test('daily completion is idempotent per logical day and can be undone',
      () async {
    final id = await repository.addItem(
      title: 'Stretch',
      kind: TodoKind.daily,
      startDateKey: '2026-12-19',
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    await repository.setItemCompleted(id, true);
    await repository.setItemCompleted(id, true);
    expect(await repository.isPeriodCompleted(id, '2026-12-19'), isTrue);
    expect((await repository.listCompletions()), hasLength(1));

    // 00:30 the next calendar day still belongs to Dec 19's logical day.
    await repository.setItemCompleted(
      id,
      true,
      now: DateTime(2026, 12, 20, 0, 30),
    );
    expect(await repository.listCompletions(), hasLength(1));

    // 01:00 starts a new logical day.
    await repository.setItemCompleted(
      id,
      true,
      now: DateTime(2026, 12, 20, 1, 0),
    );
    expect(await repository.listCompletions(), hasLength(2));
    expect(await repository.isPeriodCompleted(id, '2026-12-20'), isTrue);

    await repository.setItemCompleted(
      id,
      false,
      now: DateTime(2026, 12, 20, 8, 0),
    );
    expect(await repository.isPeriodCompleted(id, '2026-12-20'), isFalse);
    expect(await repository.isPeriodCompleted(id, '2026-12-19'), isTrue);
  });

  test('backs up completions for an explicit past logical day', () async {
    final id = await repository.addItem(
      title: 'Backfill',
      kind: TodoKind.daily,
      startDateKey: '2026-12-15',
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    await repository.setItemCompleted(
      id,
      true,
      logicalDate: DateTime(2026, 12, 15),
    );
    expect(await repository.isPeriodCompleted(id, '2026-12-15'), isTrue);
    expect(await repository.isPeriodCompleted(id, '2026-12-19'), isFalse);
    final rows = await repository.listCompletions();
    expect(rows.single.logicalDate, '2026-12-15');

    await repository.setItemCompleted(
      id,
      false,
      logicalDate: DateTime(2026, 12, 15),
    );
    expect(await repository.listCompletions(), isEmpty);
  });

  test('non-long-term items complete only their own start period', () async {
    final weeklyId = await repository.addItem(
      title: 'One Tuesday',
      kind: TodoKind.weekly,
      startDateKey: '2026-12-15',
      longTerm: false,
      reminder: TodoReminder.disabled,
    );
    await repository.setItemCompleted(
      weeklyId,
      true,
      now: DateTime(2026, 12, 22, 10),
    );
    expect(await repository.isPeriodCompleted(weeklyId, 'W:2026-12-14'), isTrue);
    expect(await repository.isPeriodCompleted(weeklyId, 'W:2026-12-21'), isFalse);
  });

  test('weekly completion resets on the next logical week', () async {
    final id = await repository.addItem(
      title: 'Weekly review',
      kind: TodoKind.weekly,
      startDateKey: '2026-12-14',
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    await repository.setItemCompleted(id, true, now: DateTime(2026, 12, 20, 22));
    expect(await repository.isPeriodCompleted(id, 'W:2026-12-14'), isTrue);
    // Monday 00:30 still belongs to the previous week; 01:00 starts a new one.
    await repository.setItemCompleted(
      id,
      true,
      now: DateTime(2026, 12, 21, 0, 30),
    );
    expect(await repository.listCompletions(), hasLength(1));
    await repository.setItemCompleted(id, true, now: DateTime(2026, 12, 21, 1));
    expect(await repository.isPeriodCompleted(id, 'W:2026-12-21'), isTrue);
    expect(await repository.listCompletions(), hasLength(2));
  });

  test('snoozing is skipped once the current period is completed', () async {
    final id = await repository.addItem(
      title: 'Drink water',
      kind: TodoKind.daily,
      startDateKey: '2026-12-19',
      longTerm: true,
      reminder: const TodoReminder(
        mode: TodoReminderMode.interval,
        intervalMinutes: 60,
      ),
    );
    await repository.setItemCompleted(id, true);
    await repository.snoozeItem(id, now.add(const Duration(minutes: 10)));
    expect((await repository.getItem(id))!.snoozedUntil, isNull);

    await repository.setItemCompleted(id, false);
    final until = now.add(const Duration(minutes: 10));
    await repository.snoozeItem(id, until);
    expect(
      (await repository.getItem(id))!.snoozedUntil,
      until.millisecondsSinceEpoch,
    );
  });

  test('goals, status changes, follow-up links and deletion', () async {
    final goalId = await repository.addGoal(
      title: 'Ship side project',
      description: ' Release v1 ',
      targetDateKey: '2027-01-31',
      reminder: const TodoReminder(mode: TodoReminderMode.weekly, weekdays: [7]),
    );
    var goal = (await repository.getGoal(goalId))!;
    expect(goal.title, 'Ship side project');
    expect(goal.description, 'Release v1');
    expect(goal.targetDateKey, '2027-01-31');
    expect(goal.reminder.weekdays, [7]);

    await repository.updateGoal(
      goal.copyWith(title: 'Ship v1', clearTargetDate: true),
    );
    goal = (await repository.getGoal(goalId))!;
    expect(goal.title, 'Ship v1');
    expect(goal.targetDateKey, isNull);

    await repository.linkGoalCard(goalId, '2026/12/19.md#ts_1');
    await repository.linkGoalCard(goalId, '2026/12/19.md#ts_1');
    await repository.linkGoalCard(goalId, '2026/12/20.md#ts_2');
    expect(await repository.listGoalCards(goalId), hasLength(2));

    await repository.setGoalStatus(goalId, TodoGoalStatus.achieved);
    expect((await repository.getGoal(goalId))!.status, TodoGoalStatus.achieved);

    final cards = await repository.deleteGoal(goalId);
    expect(cards.toSet(), {'2026/12/19.md#ts_1', '2026/12/20.md#ts_2'});
    expect(await repository.getGoal(goalId), isNull);
    expect(await repository.listGoalCards(goalId), isEmpty);
  });

  test('timeline card query excludes goal-linked cards', () async {
    await db.cardDao.upsertCard(
      CardCacheCompanion.insert(
        factId: '2026/12/19.md#ts_1',
        cardPath: 'Cards/2026/12/19.md',
        timestamp: now.millisecondsSinceEpoch ~/ 1000,
        tags: '[]',
      ),
    );
    await db.cardDao.upsertCard(
      CardCacheCompanion.insert(
        factId: '2026/12/19.md#ts_2',
        cardPath: 'Cards/2026/12/19.md',
        timestamp: now.millisecondsSinceEpoch ~/ 1000 + 1,
        tags: '[]',
      ),
    );
    final goalId = await repository.addGoal(
      title: 'Goal',
      reminder: TodoReminder.disabled,
    );
    await repository.linkGoalCard(goalId, '2026/12/19.md#ts_1');
    final cards = await db.cardDao.getCards();
    expect(cards.map((row) => row.factId), ['2026/12/19.md#ts_2']);
  });

  test('reorders items persistently and archives without deleting', () async {
    final a = await repository.addItem(
      title: 'A',
      kind: TodoKind.daily,
      startDateKey: '2026-12-19',
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    final b = await repository.addItem(
      title: 'B',
      kind: TodoKind.daily,
      startDateKey: '2026-12-19',
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    final c = await repository.addItem(
      title: 'C',
      kind: TodoKind.daily,
      startDateKey: '2026-12-19',
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    final byId = {
      for (final item in await repository.listItems()) item.id: item,
    };
    await repository.reorderItems([byId[c]!, byId[a]!, byId[b]!]);
    var items = await repository.listItems();
    expect(items.map((item) => item.title).toList(), ['C', 'A', 'B']);
    expect(items.map((item) => item.sortOrder).toList(), [0, 1, 2]);

    await repository.setItemArchived(b, true);
    items = await repository.listItems();
    expect(items.map((item) => item.id), isNot(contains(b)));
    final all = await repository.listItems(includeArchived: true);
    expect(all.firstWhere((item) => item.id == b).archived, isTrue);

    await repository.setItemArchived(b, false);
    items = await repository.listItems();
    expect(items.map((item) => item.id), contains(b));
  });

  test('goal manual progress and milestones persist and can be cleared',
      () async {
    final goalId = await repository.addGoal(
      title: 'Ship v1',
      targetDateKey: '2026-12-31',
      reminder: TodoReminder.disabled,
    );
    var goal = (await repository.getGoal(goalId))!;
    expect(goal.manualProgress, isNull);
    expect(goal.milestones, isEmpty);

    await repository.updateGoal(
      goal.copyWith(
        manualProgress: 40,
        milestones: const [
          GoalMilestone(id: 'm1', title: 'Design'),
          GoalMilestone(id: 'm2', title: 'Build', done: true),
        ],
      ),
    );
    goal = (await repository.getGoal(goalId))!;
    expect(goal.manualProgress, 40);
    expect(goal.milestones.map((m) => m.title).toList(), ['Design', 'Build']);
    expect(goal.milestones.last.done, isTrue);

    await repository.updateGoal(
      goal.copyWith(
        clearManualProgress: true,
        milestones: const [GoalMilestone(id: 'm1', title: 'Design')],
      ),
    );
    goal = (await repository.getGoal(goalId))!;
    expect(goal.manualProgress, isNull);
    expect(goal.milestones.map((m) => m.id).toList(), ['m1']);
  });
}
