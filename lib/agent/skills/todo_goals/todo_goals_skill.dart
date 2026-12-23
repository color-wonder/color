import 'package:dart_agent_core/dart_agent_core.dart';
import 'package:color/agent/run_mode/agent_action_approval_service.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/db/app_database.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/text_truncate.dart';
import 'package:color/utils/todo_schedule.dart';

const List<String> _weekdayNames = ['一', '二', '三', '四', '五', '六', '日'];

/// Read-only skill that lets the SuperAgent inspect the user's todos and
/// long-term goals. Kept separate from [ManageTodoGoalsSkill] so Quick Query
/// (read-only mode) can still answer "what do I have to do today?".
class ReviewTodoGoalsSkill extends Skill {
  ReviewTodoGoalsSkill({super.forceActivate})
      : super(
          name: 'review_todo_and_goals',
          description:
              "Reads the user's C.O.L.O.R. todos (daily / weekly items with "
              'completion status over a date range) and long-term goals. Use '
              'when the user asks what they need to do, about their todo '
              'list, goal progress, or deadlines.',
          systemPrompt: _reviewSystemPrompt,
          tools: _buildReviewTools(),
        );

  static const String _reviewSystemPrompt = '''
## 读取待办与长期目标

当用户问起今天/某天要做什么、待办有哪些、完成得怎么样、长期目标进展时使用本技能：

- `list_todos`：按逻辑日区间列出应做的待办与完成情况。用户没指定日期时从今天起看 7 天；用户说“明天/下周一”等相对日期，先用当前时间换算成 `YYYY-MM-DD` 再传 `start_date`；想看更长范围时传 `days`（最多 31）。
- `list_goals`：列出长期目标及其状态、目标日期。默认不含已归档目标，用户明确要查看已归档时传 `include_archived: true`。
- 这些工具只读，不会修改任何数据。不要用文件工具去读取待办存储。
- 回答时基于工具返回的真实内容，不要编造不存在的待办或目标。
''';

  static List<Tool> _buildReviewTools() {
    return [
      Tool(
        name: 'list_todos',
        description:
            'List todo items due within a logical-day range together with '
            'their completion status. Returns per-item expected/completed '
            'occurrences.',
        parameterMode: ToolParameterMode.object,
        parameters: {
          'type': 'object',
          'properties': {
            'start_date': {
              'type': 'string',
              'description':
                  'First logical day (YYYY-MM-DD). Defaults to today.',
            },
            'days': {
              'type': 'integer',
              'description':
                  'Number of logical days to include, 1-31. Defaults to 7.',
            },
          },
        },
        executable: (Map<String, dynamic> args) async {
          final startKey = TodoGoalsTools.parseDateKey(
            args['start_date']?.toString(),
            field: 'start_date',
          );
          final days = TodoGoalsTools.parseDays(args['days']);
          return TodoGoalsTools.listTodos(
            startDateKey: startKey,
            days: days,
          );
        },
      ),
      Tool(
        name: 'list_goals',
        description:
            'List the user\'s long-term goals with status, target date and '
            'short description.',
        parameterMode: ToolParameterMode.object,
        parameters: {
          'type': 'object',
          'properties': {
            'include_archived': {
              'type': 'boolean',
              'description':
                  'Include archived goals as well. Defaults to false.',
            },
          },
        },
        executable: (Map<String, dynamic> args) async {
          final includeArchived = args['include_archived'] == true;
          return TodoGoalsTools.listGoals(includeArchived: includeArchived);
        },
      ),
    ];
  }
}

/// Skill that creates todos and long-term goals on explicit user request.
/// Every write goes through the ask-first approval gate so confirm-mode users
/// approve it before anything is stored.
class ManageTodoGoalsSkill extends Skill {
  ManageTodoGoalsSkill({super.forceActivate})
      : super(
          name: 'manage_todo_and_goals',
          description:
              "Creates C.O.L.O.R. todo items and long-term goals when the "
              'user explicitly asks to add one. Use review_todo_and_goals to '
              'read existing todos or goals.',
          systemPrompt: _manageSystemPrompt,
          tools: _buildManageTools(),
        );

  static const String _manageSystemPrompt = '''
## 创建待办与长期目标

只有在用户明确要求“加个待办 / 记一下要做的事 / 建一个目标”时才使用本技能；随口的计划、想法或历史记录不等于授权创建。

- `create_todo`：新建一条待办。默认是今天的一次性待办。
  - 用户说“每天/每周都要做/长期坚持”时，把 `kind` 设为 `daily` 或 `weekly`，并把 `long_term` 设为 `true`。
  - `start_date` 用 `YYYY-MM-DD`；用户没提就从今天（逻辑日）开始。
  - 只有用户明确给了提醒时间（如“早上 9 点提醒我”）才传 `remind_time`（24 小时制 `HH:MM`）；没提就不要擅自加提醒。
- `create_goal`：新建一条长期目标；用户给了截止日期才传 `target_date`（`YYYY-MM-DD`）。
- 用户一次要求创建多条时，逐条调用工具，不要合并成一个标题。
- 工具返回成功后，如实告诉用户已创建（带标题和关键信息）；如果被用户在确认框里拒绝或返回失败，如实说明，不要假装已创建。
''';

  static List<Tool> _buildManageTools() {
    return [
      Tool(
        name: 'create_todo',
        description:
            'Create a todo item for the user. Requires the user to have '
            'explicitly asked for a new todo.',
        parameterMode: ToolParameterMode.object,
        parameters: {
          'type': 'object',
          'properties': {
            'title': {
              'type': 'string',
              'description': 'Short todo title.',
            },
            'description': {
              'type': 'string',
              'description': 'Optional details.',
            },
            'note': {
              'type': 'string',
              'description': 'Optional extra note.',
            },
            'kind': {
              'type': 'string',
              'enum': ['daily', 'weekly'],
              'description':
                  'daily for day-based todos, weekly for weekday-based '
                  'todos. Defaults to daily.',
            },
            'start_date': {
              'type': 'string',
              'description':
                  'Logical start day in YYYY-MM-DD. Defaults to today.',
            },
            'long_term': {
              'type': 'boolean',
              'description':
                  'True when the todo repeats every day/week from its start '
                  'date. Defaults to false (single occurrence).',
            },
            'remind_time': {
              'type': 'string',
              'description':
                  'Optional reminder time as 24-hour HH:MM. Only pass this '
                  'when the user explicitly asked for a reminder time.',
            },
          },
          'required': ['title'],
        },
        executable: (Map<String, dynamic> args) async {
          final title = TodoGoalsTools.requiredText(args, 'title');
          final description = args['description']?.toString().trim() ?? '';
          final note = args['note']?.toString().trim() ?? '';
          final kind = TodoGoalsTools.parseKind(args['kind']?.toString());
          final longTerm = args['long_term'] == true;
          final startKey = TodoGoalsTools.parseDateKey(
                args['start_date']?.toString(),
                field: 'start_date',
              ) ??
              dateKey(LogicalDay.dateOf(DateTime.now()));
          final remind = TodoGoalsTools.parseRemindTime(
            args['remind_time']?.toString(),
          );
          final denied = await gateMutatingToolCall(
            toolName: 'create_todo',
            summary: '新建待办：$title',
          );
          if (denied != null) return denied;
          return TodoGoalsTools.createTodo(
            title: title,
            description: description,
            note: note,
            kind: kind,
            startDateKey: startKey,
            longTerm: longTerm,
            remindHour: remind?.hour,
            remindMinute: remind?.minute,
          );
        },
      ),
      Tool(
        name: 'create_goal',
        description:
            'Create a long-term goal for the user. Requires the user to have '
            'explicitly asked for a new goal.',
        parameterMode: ToolParameterMode.object,
        parameters: {
          'type': 'object',
          'properties': {
            'title': {
              'type': 'string',
              'description': 'Short goal title.',
            },
            'description': {
              'type': 'string',
              'description': 'Optional details.',
            },
            'target_date': {
              'type': 'string',
              'description': 'Optional target date in YYYY-MM-DD.',
            },
          },
          'required': ['title'],
        },
        executable: (Map<String, dynamic> args) async {
          final title = TodoGoalsTools.requiredText(args, 'title');
          final description = args['description']?.toString().trim() ?? '';
          final targetKey = TodoGoalsTools.parseDateKey(
            args['target_date']?.toString(),
            field: 'target_date',
          );
          final denied = await gateMutatingToolCall(
            toolName: 'create_goal',
            summary: '新建长期目标：$title',
          );
          if (denied != null) return denied;
          return TodoGoalsTools.createGoal(
            title: title,
            description: description,
            targetDateKey: targetKey,
          );
        },
      ),
    ];
  }
}

/// Shared todo / goal read + write helpers so both the tool layer and tests
/// exercise the same behaviour.
abstract final class TodoGoalsTools {
  static Future<String> listTodos({
    String? startDateKey,
    int days = 7,
    DateTime? now,
  }) async {
    if (!AppDatabase.isInitialized) {
      return '待办数据暂不可用（存储尚未初始化）。';
    }
    final current = now ?? DateTime.now();
    final startKey = startDateKey ?? dateKey(LogicalDay.dateOf(current));
    final start = LogicalDay.parseKey(startKey);
    final effectiveDays = days.clamp(1, 31);
    final end = LogicalDay.addDays(start, effectiveDays - 1);

    final repository = TodoRepository.instance;
    final items = await repository.listItems();
    final completions = await repository.listCompletions();
    final completed = <String>{
      for (final entry in completions) '${entry.itemId}|${entry.periodKey}',
    };

    final entries = <_TodoRangeEntry>[];
    for (final item in items) {
      var expected = 0;
      var done = 0;
      String? firstDay;
      final seenPeriods = <String>{};
      for (var offset = 0; offset < effectiveDays; offset++) {
        final day = LogicalDay.addDays(start, offset);
        final due = item.kind == TodoKind.daily
            ? todoDailyAppliesOn(item, day)
            : todoWeeklyDueOn(item, day);
        if (!due) continue;
        final periodKey = todoPeriodKeyForDate(item.kind, day);
        if (!seenPeriods.add(periodKey)) continue;
        expected++;
        if (completed.contains('${item.id}|$periodKey')) done++;
        firstDay ??= dateKey(day);
      }
      if (expected == 0) continue;
      entries.add(
        _TodoRangeEntry(
          item: item,
          expected: expected,
          done: done,
          firstDay: firstDay!,
        ),
      );
    }

    final rangeText = '$startKey 至 ${dateKey(end)}';
    if (entries.isEmpty) {
      return '$rangeText 没有应做的待办。';
    }
    entries.sort((a, b) {
      final byDay = a.firstDay.compareTo(b.firstDay);
      if (byDay != 0) return byDay;
      return a.item.id.compareTo(b.item.id);
    });

    const maxListed = 40;
    final shown = entries.take(maxListed).toList();
    final buffer = StringBuffer()
      ..writeln('待办（$rangeText，共 ${entries.length} 项）：');
    for (final entry in shown) {
      final item = entry.item;
      final status = entry.done == 0
          ? '未完成'
          : entry.done >= entry.expected
              ? '已完成'
              : '部分完成 ${entry.done}/${entry.expected}';
      final cadence = item.longTerm
          ? item.kind == TodoKind.daily
              ? '每天重复'
              : '每周重复'
          : '单次';
      final repeatText =
          item.longTerm ? '，从 ${item.startDateKey} 起' : '，${entry.firstDay}';
      final progress = item.longTerm
          ? '；区间内应做 ${entry.expected} 次，已完成 ${entry.done} 次'
          : '';
      buffer.writeln(
        '- [$status] ${item.title}（$cadence$repeatText$progress）id=${item.id}',
      );
    }
    if (entries.length > shown.length) {
      buffer.writeln('- ……还有 ${entries.length - shown.length} 项未列出');
    }
    return buffer.toString().trimRight();
  }

  static Future<String> listGoals({
    bool includeArchived = false,
    DateTime? now,
  }) async {
    if (!AppDatabase.isInitialized) {
      return '长期目标数据暂不可用（存储尚未初始化）。';
    }
    final goals = await TodoRepository.instance.listGoals();
    final today = LogicalDay.dateOf(now ?? DateTime.now());
    final visible = goals
        .where(
          (goal) => includeArchived || goal.status != TodoGoalStatus.archived,
        )
        .toList();
    if (visible.isEmpty) {
      return includeArchived ? '还没有长期目标。' : '还没有进行中或已达成的长期目标。';
    }

    const maxListed = 20;
    final shown = visible.take(maxListed).toList();
    final buffer = StringBuffer()
      ..writeln('长期目标（共 ${visible.length} 项）：');
    for (final goal in shown) {
      final status = switch (goal.status) {
        TodoGoalStatus.active => '进行中',
        TodoGoalStatus.achieved => '已达成',
        TodoGoalStatus.archived => '已归档',
      };
      final targetText = _goalTargetText(goal.targetDateKey, today);
      buffer.writeln(
        '- [$status] ${goal.title}（id=${goal.id}$targetText）',
      );
      final summary = goal.description.trim();
      if (summary.isNotEmpty) {
        buffer.writeln('  描述：${truncateText(summary, 80)}');
      }
    }
    if (visible.length > shown.length) {
      buffer.writeln('- ……还有 ${visible.length - shown.length} 项未列出');
    }
    return buffer.toString().trimRight();
  }

  static Future<String> createTodo({
    required String title,
    String description = '',
    String note = '',
    TodoKind kind = TodoKind.daily,
    required String startDateKey,
    bool longTerm = false,
    int? remindHour,
    int? remindMinute,
  }) async {
    if (!AppDatabase.isInitialized) {
      throw StateError('待办存储尚未初始化，无法创建待办。');
    }
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      throw ArgumentError('title 不能为空。');
    }
    var reminder = TodoReminder.disabled;
    if (remindHour != null || remindMinute != null) {
      final hour = (remindHour ?? 9).clamp(0, 23);
      final minute = (remindMinute ?? 0).clamp(0, 59);
      if (!longTerm) {
        reminder = TodoReminder(
          mode: TodoReminderMode.atDue,
          hour: hour,
          minute: minute,
        );
      } else if (kind == TodoKind.weekly) {
        reminder = TodoReminder(
          mode: TodoReminderMode.weekly,
          hour: hour,
          minute: minute,
          weekdays: [LogicalDay.parseKey(startDateKey).weekday],
        );
      } else {
        reminder = TodoReminder(
          mode: TodoReminderMode.daily,
          hour: hour,
          minute: minute,
        );
      }
    }
    final id = await TodoRepository.instance.addItem(
      title: cleanTitle,
      description: description.trim(),
      note: note.trim(),
      kind: kind,
      startDateKey: startDateKey,
      longTerm: longTerm,
      reminder: reminder,
    );
    final cadence = longTerm
        ? kind == TodoKind.daily
            ? '每天重复'
            : '每周${_weekdayNames[LogicalDay.parseKey(startDateKey).weekday - 1]}重复'
        : '单次';
    final remindText = reminder.enabled
        ? '；提醒=${reminderLabel(reminder)}'
        : '；未设置提醒';
    return '已创建待办（id=$id）：$cleanTitle；类型=$cadence；起始日=$startDateKey$remindText。';
  }

  static Future<String> createGoal({
    required String title,
    String description = '',
    String? targetDateKey,
  }) async {
    if (!AppDatabase.isInitialized) {
      throw StateError('长期目标存储尚未初始化，无法创建目标。');
    }
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      throw ArgumentError('title 不能为空。');
    }
    final id = await TodoRepository.instance.addGoal(
      title: cleanTitle,
      description: description.trim(),
      targetDateKey: targetDateKey,
      reminder: TodoReminder.disabled,
    );
    final targetText = targetDateKey == null ? '' : '；目标日=$targetDateKey';
    return '已创建长期目标（id=$id）：$cleanTitle$targetText。';
  }

  /// Parses a `YYYY-MM-DD` (or `YYYY/MM/DD`) argument into a date key.
  static String? parseDateKey(String? raw, {required String field}) {
    if (raw == null) return null;
    final text = raw.trim().replaceAll('/', '-');
    if (text.isEmpty) return null;
    final match = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(text);
    if (match == null) {
      throw FormatException('$field 需为 YYYY-MM-DD 格式：$raw');
    }
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      throw FormatException('$field 不是有效日期：$raw');
    }
    return dateKey(parsed);
  }

  static int parseDays(Object? raw) {
    if (raw is num) return raw.toInt().clamp(1, 31);
    final parsed = int.tryParse(raw?.toString().trim() ?? '');
    return (parsed ?? 7).clamp(1, 31);
  }

  static TodoKind parseKind(String? raw) {
    final normalized = raw?.trim().toLowerCase();
    if (normalized == 'weekly') return TodoKind.weekly;
    return TodoKind.daily;
  }

  /// Parses a 24-hour `HH:MM` reminder time.
  static ({int hour, int minute})? parseRemindTime(String? raw) {
    if (raw == null) return null;
    final text = raw.trim();
    if (text.isEmpty) return null;
    final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(text);
    if (match == null) {
      throw FormatException('remind_time 需为 24 小时制 HH:MM：$raw');
    }
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      throw FormatException('remind_time 超出有效范围：$raw');
    }
    return (hour: hour, minute: minute);
  }

  static String requiredText(Map<String, dynamic> args, String key) {
    final value = args[key]?.toString().trim() ?? '';
    if (value.isEmpty) {
      throw ArgumentError('$key 不能为空。');
    }
    return value;
  }

  static String reminderLabel(TodoReminder reminder) {
    final time =
        '${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}';
    switch (reminder.mode) {
      case TodoReminderMode.none:
        return '无';
      case TodoReminderMode.atDue:
        return '当天 $time';
      case TodoReminderMode.daily:
        return '每天 $time';
      case TodoReminderMode.weekly:
        final days = reminder.weekdays
            .where((day) => day >= DateTime.monday && day <= DateTime.sunday)
            .map((day) => '周${_weekdayNames[day - 1]}')
            .join('、');
        return '每$days $time';
      case TodoReminderMode.interval:
        return '每 ${reminder.intervalMinutes} 分钟';
    }
  }

  static String _goalTargetText(String? targetDateKey, DateTime today) {
    if (targetDateKey == null || targetDateKey.isEmpty) return '';
    DateTime target;
    try {
      target = LogicalDay.parseKey(targetDateKey);
    } catch (_) {
      return '，目标日 $targetDateKey';
    }
    final diff = target.difference(today).inDays;
    if (diff > 0) return '，目标日 $targetDateKey，还剩 $diff 天';
    if (diff == 0) return '，目标日 $targetDateKey，今天到期';
    return '，目标日 $targetDateKey，已逾期 ${-diff} 天';
  }
}

class _TodoRangeEntry {
  const _TodoRangeEntry({
    required this.item,
    required this.expected,
    required this.done,
    required this.firstDay,
  });

  final TodoItem item;
  final int expected;
  final int done;
  final String firstDay;
}
