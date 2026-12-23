import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/l10n/app_localizations_ext.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_button.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/widgets/app_feedback.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/core/widgets/app_time_picker.dart';
import 'package:color/ui/todo/todo_formatters.dart';
import 'package:color/ui/todo/widgets/todo_reminder_editor.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/todo_schedule.dart';
import 'package:color/utils/user_storage.dart';

/// Opens the create / edit sheet for a todo item.
Future<void> showTodoItemEditor(
  BuildContext context, {
  TodoItem? item,
  TodoKind initialKind = TodoKind.daily,
  DateTime? initialDate,
}) {
  return showAppSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => TodoItemEditorSheet(
      item: item,
      initialKind: initialKind,
      initialDate: initialDate,
    ),
  );
}

/// Opens the create / edit sheet for a long-term goal.
Future<void> showTodoGoalEditor(
  BuildContext context, {
  TodoGoal? goal,
}) {
  return showAppSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => TodoGoalEditorSheet(goal: goal),
  );
}

class TodoItemEditorSheet extends StatefulWidget {
  const TodoItemEditorSheet({
    super.key,
    this.item,
    this.initialKind = TodoKind.daily,
    this.initialDate,
  });

  final TodoItem? item;
  final TodoKind initialKind;
  final DateTime? initialDate;

  @override
  State<TodoItemEditorSheet> createState() => _TodoItemEditorSheetState();
}

class _TodoItemEditorSheetState extends State<TodoItemEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _noteController;
  late TodoKind _kind;
  late bool _longTerm;
  late DateTime _startDate;
  late TodoReminder _reminder;
  bool _saving = false;

  TodoRepository get _repo => TodoRepository.instance;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _titleController = TextEditingController(text: item?.title ?? '');
    _descriptionController =
        TextEditingController(text: item?.description ?? '');
    _noteController = TextEditingController(text: item?.note ?? '');
    _kind = item?.kind ?? widget.initialKind;
    _longTerm = item?.longTerm ?? false;
    final initialDate = item != null
        ? item.startDate
        : (widget.initialDate ?? LogicalDay.dateOf(DateTime.now()));
    _startDate = DateTime(
      initialDate.year,
      initialDate.month,
      initialDate.day,
    );
    _reminder = item?.reminder ?? TodoReminder.disabled;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  TodoReminder get _fallbackReminder => _longTerm
      ? defaultRecurringReminder(
          _kind,
          DateTime.now(),
          anchorDate: _startDate,
        )
      : const TodoReminder(mode: TodoReminderMode.atDue, hour: 9, minute: 0);

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      final oldWeekday = _startDate.weekday;
      _startDate = DateTime(picked.year, picked.month, picked.day);
      if (_longTerm &&
          _kind == TodoKind.weekly &&
          _reminder.mode == TodoReminderMode.weekly &&
          _reminder.weekdays.length == 1 &&
          _reminder.weekdays.first == oldWeekday) {
        _reminder = _reminder.copyWith(weekdays: [_startDate.weekday]);
      }
    });
  }

  Future<void> _pickAtDueTime() async {
    final picked = await showAppTimePicker(
      context,
      initialTime: TimeOfDay(hour: _reminder.hour, minute: _reminder.minute),
      title: UserStorage.l10n.todoReminderTimeLabel,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _reminder = _reminder.copyWith(
        mode: TodoReminderMode.atDue,
        hour: picked.hour,
        minute: picked.minute,
      );
    });
  }

  void _setKind(TodoKind kind) {
    if (_kind == kind) return;
    setState(() {
      _kind = kind;
      if (!_longTerm || !_reminder.enabled) return;
      if (_reminder.mode == TodoReminderMode.weekly &&
          kind == TodoKind.daily) {
        _reminder = _reminder.copyWith(mode: TodoReminderMode.daily);
      } else if (_reminder.mode == TodoReminderMode.daily &&
          kind == TodoKind.weekly) {
        _reminder = _reminder.copyWith(
          mode: TodoReminderMode.weekly,
          weekdays: [_startDate.weekday],
        );
      }
    });
  }

  void _toggleLongTerm(bool value) {
    setState(() {
      _longTerm = value;
      if (value) {
        if (_reminder.mode == TodoReminderMode.atDue) {
          if (_kind == TodoKind.weekly) {
            _reminder = _reminder.copyWith(
              mode: TodoReminderMode.weekly,
              weekdays: [_startDate.weekday],
            );
          } else {
            _reminder = _reminder.copyWith(mode: TodoReminderMode.daily);
          }
        }
      } else if (_reminder.enabled &&
          _reminder.mode != TodoReminderMode.atDue) {
        _reminder = _reminder.copyWith(mode: TodoReminderMode.atDue);
      }
    });
  }

  void _toggleSingleReminder(bool value) {
    setState(() {
      if (value) {
        _reminder = _reminder.copyWith(mode: TodoReminderMode.atDue);
      } else {
        _reminder = _reminder.copyWith(mode: TodoReminderMode.none);
      }
    });
  }

  Future<void> _save() async {
    final l10n = UserStorage.l10n;
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ToastHelper.showInfo(context, l10n.todoValidationTitleRequired);
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);
    final existing = widget.item;
    var reminderEnabled = false;
    try {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final TodoReminder reminder;
      if (_longTerm) {
        reminder = _reminder.mode == TodoReminderMode.none
            ? TodoReminder.disabled
            : _reminder.sanitized();
      } else {
        reminder = _reminder.enabled
            ? _reminder.copyWith(mode: TodoReminderMode.atDue)
            : TodoReminder.disabled;
      }
      reminderEnabled = reminder.enabled;
      final description = _descriptionController.text.trim();
      final note = _noteController.text.trim();
      final startDateKey = dateKey(_startDate);
      if (existing == null) {
        await _repo.addItem(
          title: title,
          description: description,
          note: note,
          kind: _kind,
          startDateKey: startDateKey,
          longTerm: _longTerm,
          reminder: reminder,
        );
      } else {
        await _repo.updateItem(
          existing.copyWith(
            title: title,
            description: description,
            note: note,
            kind: _kind,
            startDateKey: startDateKey,
            longTerm: _longTerm,
            reminder: reminder,
            updatedAt: nowMs,
          ),
        );
      }
      if (reminderEnabled && mounted) {
        await requestTodoReminderPermissions(context);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(context, l10n.saveFailed('$e'));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _toggleArchive() async {
    final item = widget.item;
    if (item == null) return;
    await _repo.setItemArchived(item.id, !item.archived);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final item = widget.item;
    if (item == null) return;
    final l10n = UserStorage.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.todoDeleteItemTitle,
      message: l10n.todoDeleteItemMessage,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    await _repo.deleteItem(item.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final locale = l10n.localeName;
    final dateLabel = _longTerm ? l10n.todoStartDateLabel : l10n.todoDateLabel;
    final startDateText =
        '${DateFormat.yMMMd(locale).format(_startDate)} '
        '${todoWeekdayShortLabel(l10n, _startDate.weekday)}';
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s4,
        AppSpacing.s20,
        AppSpacing.s20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.item == null ? l10n.todoAddItem : l10n.todoEditItem,
                  style: AppTextStyles.title,
                ),
              ),
              if (widget.item != null)
                IconButton(
                  key: const ValueKey<String>('todo_editor_archive'),
                  tooltip: widget.item!.archived
                      ? l10n.todoUnarchive
                      : l10n.todoArchive,
                  onPressed: _saving ? null : _toggleArchive,
                  icon: Icon(
                    widget.item!.archived
                        ? Icons.unarchive_outlined
                        : Icons.archive_outlined,
                    size: AppControlSizes.iconMd,
                    color: AppColors.textSecondary,
                  ),
                ),
              if (widget.item != null)
                IconButton(
                  key: const ValueKey<String>('todo_editor_delete'),
                  tooltip: l10n.delete,
                  onPressed: _saving ? null : _delete,
                  icon: Icon(
                    Icons.delete_outline,
                    size: AppControlSizes.iconMd,
                    color: AppColors.danger,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          TextField(
            key: const ValueKey<String>('todo_editor_title_field'),
            controller: _titleController,
            autofocus: widget.item == null,
            textInputAction: TextInputAction.next,
            style: AppTextStyles.body,
            decoration: InputDecoration(labelText: l10n.todoTitleLabel),
          ),
          const SizedBox(height: AppSpacing.s12),
          TextField(
            key: const ValueKey<String>('todo_editor_description_field'),
            controller: _descriptionController,
            minLines: 4,
            maxLines: 4,
            keyboardType: TextInputType.multiline,
            style: AppTextStyles.body,
            decoration: InputDecoration(
              labelText: l10n.todoDescriptionLabel,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          TextField(
            key: const ValueKey<String>('todo_editor_note_field'),
            controller: _noteController,
            maxLines: 2,
            style: AppTextStyles.body,
            decoration: InputDecoration(labelText: l10n.todoNoteLabel),
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            l10n.todoKindLabel,
            style: AppTextStyles.size13.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final kind in TodoKind.values)
                AppChip(
                  key: ValueKey<String>('todo_editor_kind_${kind.name}'),
                  label: _kindLabel(l10n, kind),
                  selected: _kind == kind,
                  onSelected: (_) => _setKind(kind),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          SwitchListTile.adaptive(
            key: const ValueKey<String>('todo_editor_long_term_switch'),
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(
              l10n.todoLongTermLabel,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              l10n.todoLongTermHint,
              style: AppTextStyles.size12.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
            value: _longTerm,
            onChanged: _saving ? null : _toggleLongTerm,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            dateLabel,
            style: AppTextStyles.size13.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          _EditorPickerButton(
            key: const ValueKey<String>('todo_editor_start_date'),
            icon: Icons.calendar_today_outlined,
            label: startDateText,
            onTap: _pickStartDate,
          ),
          const SizedBox(height: AppSpacing.s16),
          if (_longTerm)
            TodoReminderEditor(
              reminder: _reminder,
              fallback: _fallbackReminder,
              onChanged: (reminder) => setState(() => _reminder = reminder),
            )
          else
            _buildSingleReminderSection(l10n),
          const SizedBox(height: AppSpacing.s20),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.cancel,
                  variant: AppButtonVariant.text,
                  expand: true,
                  onPressed:
                      _saving ? null : () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                flex: 2,
                child: AppButton(
                  key: const ValueKey<String>('todo_editor_save'),
                  label: l10n.save,
                  expand: true,
                  loading: _saving,
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSingleReminderSection(AppLocalizationsExt l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile.adaptive(
          key: const ValueKey<String>('todo_editor_once_reminder_switch'),
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(
            l10n.todoReminderAtDue,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500),
          ),
          value: _reminder.enabled,
          onChanged: _toggleSingleReminder,
        ),
        if (_reminder.enabled) ...[
          const SizedBox(height: AppSpacing.s4),
          _EditorPickerButton(
            key: const ValueKey<String>('todo_editor_once_time'),
            icon: Icons.schedule_outlined,
            label: formatAppTime24(
              TimeOfDay(hour: _reminder.hour, minute: _reminder.minute),
            ),
            onTap: _pickAtDueTime,
          ),
        ],
      ],
    );
  }

  String _kindLabel(AppLocalizationsExt l10n, TodoKind kind) {
    switch (kind) {
      case TodoKind.daily:
        return l10n.todoKindDaily;
      case TodoKind.weekly:
        return l10n.todoKindWeekly;
    }
  }
}

class TodoGoalEditorSheet extends StatefulWidget {
  const TodoGoalEditorSheet({super.key, this.goal});

  final TodoGoal? goal;

  @override
  State<TodoGoalEditorSheet> createState() => _TodoGoalEditorSheetState();
}

class _TodoGoalEditorSheetState extends State<TodoGoalEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  DateTime? _targetDate;
  late TodoReminder _reminder;
  bool _saving = false;

  TodoRepository get _repo => TodoRepository.instance;

  @override
  void initState() {
    super.initState();
    final goal = widget.goal;
    _titleController = TextEditingController(text: goal?.title ?? '');
    _descriptionController =
        TextEditingController(text: goal?.description ?? '');
    if (goal?.targetDateKey != null) {
      try {
        _targetDate = LogicalDay.parseKey(goal!.targetDateKey!);
      } catch (_) {
        _targetDate = null;
      }
    }
    _reminder = goal?.reminder ?? TodoReminder.disabled;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickTargetDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() => _targetDate = picked);
  }

  Future<void> _save() async {
    final l10n = UserStorage.l10n;
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ToastHelper.showInfo(context, l10n.todoValidationTitleRequired);
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);
    final existing = widget.goal;
    final reminder = _reminder.mode == TodoReminderMode.none
        ? TodoReminder.disabled
        : _reminder.sanitized();
    final targetKey = _targetDate == null ? null : dateKey(_targetDate!);
    try {
      if (existing == null) {
        await _repo.addGoal(
          title: title,
          description: _descriptionController.text,
          targetDateKey: targetKey,
          reminder: reminder,
        );
      } else {
        await _repo.updateGoal(
          existing.copyWith(
            title: title,
            description: _descriptionController.text.trim(),
            targetDateKey: targetKey,
            clearTargetDate: targetKey == null,
            reminder: reminder,
            updatedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
      }
      if (reminder.enabled && mounted) {
        await requestTodoReminderPermissions(context);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(context, l10n.saveFailed('$e'));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final locale = l10n.localeName;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s4,
        AppSpacing.s20,
        AppSpacing.s20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.goal == null ? l10n.todoAddGoal : l10n.todoEditGoal,
            style: AppTextStyles.title,
          ),
          const SizedBox(height: AppSpacing.s12),
          TextField(
            key: const ValueKey<String>('todo_goal_title_field'),
            controller: _titleController,
            autofocus: widget.goal == null,
            textInputAction: TextInputAction.next,
            style: AppTextStyles.body,
            decoration: InputDecoration(labelText: l10n.todoTitleLabel),
          ),
          const SizedBox(height: AppSpacing.s12),
          TextField(
            key: const ValueKey<String>('todo_goal_description_field'),
            controller: _descriptionController,
            maxLines: 3,
            style: AppTextStyles.body,
            decoration: InputDecoration(labelText: l10n.todoNoteLabel),
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            l10n.todoGoalTarget,
            style: AppTextStyles.size13.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Row(
            children: [
              Expanded(
                child: _EditorPickerButton(
                  key: const ValueKey<String>('todo_goal_target_button'),
                  icon: Icons.flag_outlined,
                  label: _targetDate == null
                      ? l10n.todoGoalTargetNone
                      : DateFormat.yMMMd(locale).format(_targetDate!),
                  onTap: _pickTargetDate,
                ),
              ),
              if (_targetDate != null) ...[
                const SizedBox(width: AppSpacing.s4),
                IconButton(
                  key: const ValueKey<String>('todo_goal_clear_target'),
                  tooltip: l10n.todoGoalTargetNone,
                  onPressed: () => setState(() => _targetDate = null),
                  icon: Icon(
                    Icons.close,
                    size: AppControlSizes.iconSm,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          TodoReminderEditor(
            reminder: _reminder,
            fallback: defaultRecurringReminder(null, DateTime.now()),
            onChanged: (reminder) => setState(() => _reminder = reminder),
          ),
          const SizedBox(height: AppSpacing.s20),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.cancel,
                  variant: AppButtonVariant.text,
                  expand: true,
                  onPressed:
                      _saving ? null : () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                flex: 2,
                child: AppButton(
                  key: const ValueKey<String>('todo_goal_save'),
                  label: l10n.save,
                  expand: true,
                  loading: _saving,
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditorPickerButton extends StatelessWidget {
  const _EditorPickerButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s10,
      ),
      color: AppColors.iconBgLight,
      radius: AppRadius.mdAll,
      child: Row(
        children: [
          Icon(icon, size: AppControlSizes.iconSm, color: AppColors.primary),
          const SizedBox(width: AppSpacing.s6),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.size13.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
