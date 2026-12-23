import 'package:dart_agent_core/dart_agent_core.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:color/agent/skills/todo_goals/todo_goals_skill.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/db/app_database.dart';
import 'package:color/domain/models/todo_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    AppDatabase.setTestInstance(db);
  });

  tearDown(() async {
    await AppDatabase.closeCurrent();
  });

  test('exposes read and write tools as separate skills', () {
    final review = ReviewTodoGoalsSkill();
    expect(review.name, 'review_todo_and_goals');
    expect(review.tools!.map((tool) => tool.name), ['list_todos', 'list_goals']);

    final manage = ManageTodoGoalsSkill();
    expect(manage.name, 'manage_todo_and_goals');
    expect(
      manage.tools!.map((tool) => tool.name),
      ['create_todo', 'create_goal'],
    );
  });

  test('listTodos reports expected and completed occurrences per range',
      () async {
    final repo = TodoRepository.instance;
    await TodoGoalsTools.createTodo(
      title: '每天喝水',
      kind: TodoKind.daily,
      startDateKey: '2026-12-20',
      longTerm: true,
      remindHour: 9,
      remindMinute: 0,
    );
    await TodoGoalsTools.createTodo(
      title: '写周报',
      kind: TodoKind.daily,
      startDateKey: '2026-12-21',
    );
    final items = await repo.listItems();
    final water = items.firstWhere((item) => item.title == '每天喝水');
    final report = items.firstWhere((item) => item.title == '写周报');
    expect(water.reminder.mode, TodoReminderMode.daily);
    expect(water.reminder.hour, 9);

    await repo.setItemCompleted(
      water.id,
      true,
      logicalDate: DateTime(2026, 12, 20),
    );
    await repo.setItemCompleted(
      water.id,
      true,
      logicalDate: DateTime(2026, 12, 22),
    );
    await repo.setItemCompleted(
      report.id,
      true,
      logicalDate: DateTime(2026, 12, 21),
    );

    final output = await TodoGoalsTools.listTodos(
      startDateKey: '2026-12-20',
      days: 3,
    );
    expect(output, contains('待办（2026-12-20 至 2026-12-22，共 2 项）'));
    expect(output, contains('[部分完成 2/3] 每天喝水'));
    expect(output, contains('区间内应做 3 次，已完成 2 次'));
    expect(output, contains('[已完成] 写周报（单次，2026-12-21）'));

    final empty = await TodoGoalsTools.listTodos(
      startDateKey: '2026-12-01',
      days: 2,
    );
    expect(empty, contains('没有应做的待办'));
  });

  test('createGoal and listGoals include status and target countdown',
      () async {
    await TodoGoalsTools.createGoal(
      title: '学会 Flutter',
      description: '完成一个自己的应用',
      targetDateKey: '2026-12-31',
    );
    final output = await TodoGoalsTools.listGoals(
      now: DateTime(2026, 12, 23, 10),
    );
    expect(output, contains('[进行中] 学会 Flutter'));
    expect(output, contains('目标日 2026-12-31，还剩 8 天'));
    expect(output, contains('描述：完成一个自己的应用'));
  });

  test('create_todo tool maps arguments, long_term and reminder time',
      () async {
    final manage = ManageTodoGoalsSkill();
    final result = await _runTool(manage, 'create_todo', {
      'title': ' 晨跑 ',
      'kind': 'daily',
      'start_date': '2026-12-23',
      'long_term': true,
      'remind_time': '08:30',
    });
    expect(result, contains('已创建待办'));
    expect(result, contains('晨跑'));
    expect(result, contains('每天重复'));
    expect(result, contains('提醒=每天 08:30'));

    final items = await TodoRepository.instance.listItems();
    final item = items.single;
    expect(item.title, '晨跑');
    expect(item.longTerm, isTrue);
    expect(item.startDateKey, '2026-12-23');
    expect(item.reminder.mode, TodoReminderMode.daily);
    expect(item.reminder.hour, 8);
    expect(item.reminder.minute, 30);
  });

  test('create_goal tool stores a goal with target date', () async {
    final manage = ManageTodoGoalsSkill();
    final result = await _runTool(manage, 'create_goal', {
      'title': '读完十本书',
      'target_date': '2027-03-01',
    });
    expect(result, contains('已创建长期目标'));
    expect(result, contains('目标日=2027-03-01'));

    final goals = await TodoRepository.instance.listGoals();
    expect(goals.single.title, '读完十本书');
    expect(goals.single.targetDateKey, '2027-03-01');
  });

  test('rejects malformed date and reminder arguments', () {
    expect(
      () => TodoGoalsTools.parseDateKey('2026-13-01', field: 'start_date'),
      throwsFormatException,
    );
    expect(
      () => TodoGoalsTools.parseDateKey('next monday', field: 'start_date'),
      throwsFormatException,
    );
    expect(
      () => TodoGoalsTools.parseRemindTime('25:00'),
      throwsFormatException,
    );
    expect(TodoGoalsTools.parseRemindTime('08:05'), (hour: 8, minute: 5));
  });
}

Future<String> _runTool(
  Skill skill,
  String toolName,
  Map<String, dynamic> args,
) async {
  final tool = skill.tools!.firstWhere((t) => t.name == toolName);
  final result = await Function.apply(tool.executable!, [args]);
  return result is String ? result : result.toString();
}
