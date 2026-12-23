import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/db/app_database.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/ui/todo/todo_viewmodel.dart';
import 'package:color/utils/logical_day.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fixedNow = DateTime(2026, 12, 19, 10); // Saturday
  late AppDatabase db;
  late TodoRepository repository;
  late TodoViewModel vm;

  setUp(() async {
    LogicalDay.resetToDefault();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    AppDatabase.setTestInstance(db);
    repository = TodoRepository(db: db, now: () => fixedNow);
    repository.onRemindersChanged = () async {};
    vm = TodoViewModel(repository: repository, now: () => fixedNow);
    await vm.start();
  });

  tearDown(() async {
    vm.dispose();
    LogicalDay.resetToDefault();
    await db.close();
  });

  test('long-term weekly items appear every week on their anchor weekday',
      () async {
    await repository.addItem(
      title: 'Week plan',
      kind: TodoKind.weekly,
      startDateKey: '2026-12-15', // Tuesday
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    await vm.reload();
    vm.setSegment(TodoSegment.daily);

    vm.selectDate(DateTime(2026, 12, 15));
    expect(vm.dailySections().pending.map((e) => e.title), ['Week plan']);
    expect(vm.weeklySections().pending.map((e) => e.title), ['Week plan']);

    // Wednesday the same week: no daily entry, still in weekly overview.
    vm.selectDate(DateTime(2026, 12, 16));
    expect(vm.dailySections().pending, isEmpty);
    expect(vm.weeklySections().pending.map((e) => e.title), ['Week plan']);

    // Next Tuesday: appears again.
    vm.selectDate(DateTime(2026, 12, 22));
    expect(vm.dailySections().pending.map((e) => e.title), ['Week plan']);

    // A week before the start date: neither daily nor weekly.
    vm.selectDate(DateTime(2026, 12, 8));
    expect(vm.dailySections().pending, isEmpty);
    expect(vm.weeklySections().pending, isEmpty);
  });

  test('past dates allow back-filled completion; future dates do not',
      () async {
    final weeklyId = await repository.addItem(
      title: 'Week plan',
      kind: TodoKind.weekly,
      startDateKey: '2026-12-15',
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    await vm.reload();
    final item = (await repository.getItem(weeklyId))!;
    vm.setSegment(TodoSegment.daily);
    vm.selectDate(DateTime(2026, 12, 15));
    expect(vm.canToggleSelected, isTrue);
    await vm.toggleItemDone(item, completed: true);
    await vm.reload();
    expect(await repository.isPeriodCompleted(weeklyId, 'W:2026-12-14'),
        isTrue);
    expect(vm.dailySections().completed.map((e) => e.title), ['Week plan']);
    expect(vm.dailySections().pending, isEmpty);

    // Future day and future week keep checkboxes locked.
    vm.selectDate(DateTime(2026, 12, 22));
    expect(vm.isSelectedFuture, isTrue);
    expect(vm.canToggleSelected, isFalse);
    vm.setSegment(TodoSegment.weekly);
    expect(vm.isSelectedWeekFuture, isTrue);
    expect(vm.canToggleSelected, isFalse);
  });

  test('non-long-term items appear only on their start date', () async {
    await repository.addItem(
      title: 'One day',
      kind: TodoKind.daily,
      startDateKey: '2026-12-15',
      longTerm: false,
      reminder: TodoReminder.disabled,
    );
    await repository.addItem(
      title: 'Future once',
      kind: TodoKind.daily,
      startDateKey: '2026-12-25',
      longTerm: false,
      reminder: TodoReminder.disabled,
    );
    await vm.reload();

    vm.selectDate(DateTime(2026, 12, 15));
    expect(vm.dailySections().pending.map((e) => e.title), ['One day']);
    expect(vm.dayMarkersOn(DateTime(2026, 12, 15)).hasPending, isTrue);

    vm.selectDate(DateTime(2026, 12, 16));
    expect(vm.dailySections().pending, isEmpty);
    expect(vm.dayMarkersOn(DateTime(2026, 12, 16)).hasPending, isFalse);

    vm.selectDate(DateTime(2026, 12, 25));
    expect(vm.dailySections().pending.map((e) => e.title), ['Future once']);
    expect(vm.canToggleSelected, isFalse);
  });

  test('day markers keep pending and completed indicators side by side',
      () async {
    final doneId = await repository.addItem(
      title: 'Done item',
      kind: TodoKind.daily,
      startDateKey: '2026-12-15',
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    await repository.addItem(
      title: 'Pending item',
      kind: TodoKind.weekly,
      startDateKey: '2026-12-15',
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    await vm.reload();
    final doneItem = (await repository.getItem(doneId))!;
    vm.selectDate(DateTime(2026, 12, 15));
    await vm.toggleItemDone(doneItem, completed: true);
    await vm.reload();

    final markers = vm.dayMarkersOn(DateTime(2026, 12, 15));
    expect(markers.hasPending, isTrue);
    expect(markers.hasCompleted, isTrue);
  });

  test('reorderPending persists order and archive toggles lists', () async {
    await repository.addItem(
      title: 'A',
      kind: TodoKind.daily,
      startDateKey: '2026-12-19',
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    final bId = await repository.addItem(
      title: 'B',
      kind: TodoKind.daily,
      startDateKey: '2026-12-19',
      longTerm: true,
      reminder: TodoReminder.disabled,
    );
    await vm.reload();
    vm.setSegment(TodoSegment.daily);
    vm.selectDate(DateTime(2026, 12, 19));
    final pending = vm.dailySections().pending;
    expect(pending.map((item) => item.title).toList(), ['A', 'B']);

    await vm.reorderPending([pending[1], pending[0]]);
    await vm.reload();
    expect(
      vm.dailySections().pending.map((item) => item.title).toList(),
      ['B', 'A'],
    );

    final itemB = vm.dailySections().pending.first;
    await vm.setArchived(itemB, true);
    expect(vm.items.map((item) => item.id), isNot(contains(bId)));
    expect(vm.archivedItems.map((item) => item.id), [bId]);

    await vm.setArchived(itemB, false);
    expect(vm.items.map((item) => item.id), contains(bId));
    expect(vm.archivedItems, isEmpty);
  });
}
