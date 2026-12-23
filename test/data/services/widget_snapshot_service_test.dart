import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/data/services/widget_snapshot_service.dart';
import 'package:color/db/app_database.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/l10n/app_localizations_ext.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/widget_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late TodoRepository repository;
  late DateTime now;
  final l10n = lookupAppLocalizationsExt(const Locale('en'));

  setUp(() {
    LogicalDay.resetToDefault();
    now = DateTime(2026, 12, 20, 10);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    AppDatabase.setTestInstance(db);
    repository = TodoRepository(db: db, now: () => now);
    repository.onRemindersChanged = () async {};
  });

  tearDown(() async {
    LogicalDay.resetToDefault();
    await db.close();
  });

  Future<WidgetSnapshot> build({
    Map<String, WidgetConfig> configs = const {},
  }) {
    return WidgetSnapshotService.instance.buildSnapshot(
      configs: configs,
      userId: 'user_test',
      l10n: l10n,
      repository: repository,
      now: now,
      noteReader: (cardId) async =>
          cardId == 'f_missing' ? null : WidgetNote(text: 'hello $cardId', title: 'Title $cardId'),
    );
  }

  test('builds labels from ARB and only loads bound notes', () async {
    final snapshot = await build(configs: {
      '1': const WidgetConfig(type: WidgetType.note, cardId: 'f_1'),
      '2': const WidgetConfig(type: WidgetType.note, cardId: 'f_missing'),
      '3': const WidgetConfig(type: WidgetType.note, cardId: 'f_1'),
      '4': const WidgetConfig(type: WidgetType.todo),
    });

    expect(snapshot.labels.tapToEdit, l10n.widgetTapToEdit);
    expect(snapshot.labels.emptyTodo, l10n.widgetEmptyTodo);
    expect(snapshot.labels.emptyGoal, l10n.widgetEmptyGoal);
    expect(snapshot.labels.progress, l10n.widgetProgressLabel);
    expect(snapshot.notes.keys, ['f_1']);
    expect(snapshot.notes['f_1']!.text, 'hello f_1');
    expect(snapshot.generatedAt, now.millisecondsSinceEpoch);
  });

  test('todos only include today\'s undone items capped at five', () async {
    for (var i = 0; i < 6; i++) {
      await repository.addItem(
        title: 'Daily $i',
        kind: TodoKind.daily,
        startDateKey: '2026-12-19',
        longTerm: true,
        reminder: TodoReminder.disabled,
      );
    }
    final doneId = await repository.addItem(
      title: 'Done today',
      kind: TodoKind.daily,
      startDateKey: '2026-12-20',
      longTerm: false,
      reminder: TodoReminder.disabled,
    );
    await repository.setItemCompleted(doneId, true, now: now);
    await repository.addItem(
      title: 'Weekly today',
      kind: TodoKind.weekly,
      startDateKey: '2026-12-20',
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    await repository.addItem(
      title: 'Weekly other day',
      kind: TodoKind.weekly,
      startDateKey: '2026-12-14',
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    await repository.addItem(
      title: 'Tomorrow only',
      kind: TodoKind.daily,
      startDateKey: '2026-12-21',
      longTerm: false,
      reminder: TodoReminder.disabled,
    );

    final snapshot = await build();
    final titles = snapshot.todos.map((todo) => todo.title).toList();
    expect(titles, hasLength(5));
    expect(titles, ['Daily 0', 'Daily 1', 'Daily 2', 'Daily 3', 'Daily 4']);
    expect(snapshot.todos.every((todo) => todo.dateKey == '2026-12-20'), isTrue);
    expect(snapshot.todos.every((todo) => !todo.done), isTrue);
  });

  test('weekly todo due today appears when under the cap', () async {
    await repository.addItem(
      title: 'Gym',
      kind: TodoKind.weekly,
      startDateKey: '2026-12-20',
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    final snapshot = await build();
    expect(snapshot.todos.map((todo) => todo.title), ['Gym']);
  });

  test('goals include active goals with progress text and counts', () async {
    final goalId = await repository.addGoal(
      title: 'Launch',
      targetDateKey: '2027-01-19',
      reminder: TodoReminder.disabled,
    );
    await repository.linkGoalCard(goalId, 'card_a');
    await repository.linkGoalCard(goalId, 'card_b');
    await repository.addGoal(
      title: 'No target',
      reminder: TodoReminder.disabled,
    );
    final archivedId = await repository.addGoal(
      title: 'Archived',
      reminder: TodoReminder.disabled,
    );
    await repository.setGoalStatus(archivedId, TodoGoalStatus.archived);

    final snapshot = await build();
    expect(
      snapshot.goals.map((goal) => goal.title).toSet(),
      {'Launch', 'No target'},
    );
    final launch = snapshot.goals.firstWhere((goal) => goal.id == goalId);
    expect(launch.progress, isNotNull);
    expect(launch.progress, inInclusiveRange(0.0, 1.0));
    expect(launch.progressText, l10n.widgetGoalProgressText(2, '2027-01-19'));
    final noTarget =
        snapshot.goals.firstWhere((goal) => goal.title == 'No target');
    expect(noTarget.progress, isNull);
    expect(noTarget.progressText, l10n.widgetGoalProgressNoTarget(0));
  });

  test('goal progress is null without target and clamps to 0..1', () {
    TodoGoal goal({String? target, int createdAt = 0}) => TodoGoal(
          id: 1,
          title: 'G',
          targetDateKey: target,
          createdAt: createdAt,
          updatedAt: createdAt,
        );
    expect(WidgetSnapshotService.computeGoalProgress(goal(), now), isNull);

    final start = DateTime(2026, 1, 1);
    final withTarget = goal(
      target: '2026-01-11',
      createdAt: start.millisecondsSinceEpoch,
    );
    expect(
      WidgetSnapshotService.computeGoalProgress(
        withTarget,
        DateTime(2025, 12, 1),
      ),
      0.0,
    );
    expect(
      WidgetSnapshotService.computeGoalProgress(
        withTarget,
        DateTime(2026, 3, 1),
      ),
      1.0,
    );
    final mid = WidgetSnapshotService.computeGoalProgress(
      withTarget,
      DateTime(2026, 1, 6, 12),
    );
    expect(mid, isNotNull);
    expect(mid!, greaterThan(0.4));
    expect(mid, lessThan(0.6));
  });

  test('snapshot JSON round-trips and tolerates bad configs', () async {
    final snapshot = await build(configs: {
      '1': const WidgetConfig(type: WidgetType.note, cardId: 'f_1'),
      '2': const WidgetConfig(type: WidgetType.goal, goalId: 7, updatedAt: 99),
    });
    final decoded = WidgetSnapshot.fromJson(
      Map<String, dynamic>.from(jsonDecode(snapshot.toJsonString()) as Map),
    );
    expect(decoded.labels.tapToEdit, snapshot.labels.tapToEdit);
    expect(decoded.notes['f_1']!.text, 'hello f_1');
    expect(decoded.generatedAt, snapshot.generatedAt);

    final config = WidgetConfig.tryParse(
      const WidgetConfig(type: WidgetType.goal, goalId: 7, updatedAt: 99)
          .toJsonString(),
    );
    expect(config, isNotNull);
    expect(config!.type, WidgetType.goal);
    expect(config.goalId, 7);
    expect(WidgetConfig.tryParse('not-json'), isNull);
    expect(WidgetConfig.tryParse('{"type":"unknown"}')!.type, WidgetType.note);
  });
}
