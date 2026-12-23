import 'package:flutter/material.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/l10n/app_localizations_ext.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_feedback.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/core/widgets/app_time_picker.dart';
import 'package:color/ui/todo/todo_formatters.dart';
import 'package:color/data/services/todo_reminder_service.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/platform_utils.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';

/// Requests notification + exact-alarm permissions and explains denial.
Future<void> requestTodoReminderPermissions(BuildContext context) async {
  if (!PlatformUtils.isAndroid) return;
  final result = await TodoReminderService.instance.requestPermissions();
  if (!result.notificationsGranted && context.mounted) {
    ToastHelper.showInfo(context, UserStorage.l10n.todoReminderPermissionOff);
  }
}

/// Shared reminder editor for recurring todos and goals.
class TodoReminderEditor extends StatefulWidget {
  const TodoReminderEditor({
    super.key,
    required this.reminder,
    required this.fallback,
    required this.onChanged,
  });

  final TodoReminder reminder;

  /// Enabled reminder applied when the switch is turned on.
  final TodoReminder fallback;
  final ValueChanged<TodoReminder> onChanged;

  @override
  State<TodoReminderEditor> createState() => _TodoReminderEditorState();
}

class _TodoReminderEditorState extends State<TodoReminderEditor> {
  late bool _useHours;

  @override
  void initState() {
    super.initState();
    _useHours = _prefersHours(widget.reminder.intervalMinutes);
  }

  @override
  void didUpdateWidget(covariant TodoReminderEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reminder.mode != widget.reminder.mode) {
      _useHours = _prefersHours(widget.reminder.intervalMinutes);
    }
  }

  bool _prefersHours(int minutes) => minutes >= 60 && minutes % 60 == 0;

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final reminder = widget.reminder;
    final enabled = reminder.mode != TodoReminderMode.none;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile.adaptive(
          key: const ValueKey<String>('todo_reminder_switch'),
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(
            l10n.todoReminderEnable,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500),
          ),
          value: enabled,
          onChanged: (value) {
            widget.onChanged(
              value
                  ? widget.fallback
                  : reminder.copyWith(mode: TodoReminderMode.none),
            );
          },
        ),
        if (enabled) ...[
          const SizedBox(height: AppSpacing.s4),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppChip(
                key: const ValueKey<String>('todo_reminder_mode_daily'),
                label: l10n.todoReminderModeDaily,
                selected: reminder.mode == TodoReminderMode.daily,
                onSelected: (_) => widget.onChanged(
                  reminder.copyWith(mode: TodoReminderMode.daily),
                ),
              ),
              AppChip(
                key: const ValueKey<String>('todo_reminder_mode_weekly'),
                label: l10n.todoReminderModeWeekly,
                selected: reminder.mode == TodoReminderMode.weekly,
                onSelected: (_) => widget.onChanged(
                  reminder.copyWith(mode: TodoReminderMode.weekly),
                ),
              ),
              AppChip(
                key: const ValueKey<String>('todo_reminder_mode_interval'),
                label: l10n.todoReminderModeInterval,
                selected: reminder.mode == TodoReminderMode.interval,
                onSelected: (_) => widget.onChanged(
                  reminder.copyWith(mode: TodoReminderMode.interval),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          if (reminder.mode == TodoReminderMode.daily)
            _ReminderTimeRow(
              label: l10n.todoReminderTimeLabel,
              minutes: reminder.hour * 60 + reminder.minute,
              onTap: () => _pickClock(
                context: context,
                initialHour: reminder.hour,
                initialMinute: reminder.minute,
                title: l10n.todoReminderTimeLabel,
                onPicked: (picked) => widget.onChanged(
                  reminder.copyWith(hour: picked.hour, minute: picked.minute),
                ),
              ),
            ),
          if (reminder.mode == TodoReminderMode.weekly) ...[
            Text(
              l10n.todoReminderWeekdaysLabel,
              style: AppTextStyles.size13.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Wrap(
              spacing: AppSpacing.s6,
              runSpacing: AppSpacing.s6,
              children: [
                for (var weekday = DateTime.monday;
                    weekday <= DateTime.sunday;
                    weekday++)
                  AppChip(
                    key: ValueKey<String>('todo_reminder_weekday_$weekday'),
                    label: todoWeekdayShortLabel(l10n, weekday),
                    selected: reminder.weekdays.contains(weekday),
                    onSelected: (_) => _toggleWeekday(reminder, weekday),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            _ReminderTimeRow(
              label: l10n.todoReminderTimeLabel,
              minutes: reminder.hour * 60 + reminder.minute,
              onTap: () => _pickClock(
                context: context,
                initialHour: reminder.hour,
                initialMinute: reminder.minute,
                title: l10n.todoReminderTimeLabel,
                onPicked: (picked) => widget.onChanged(
                  reminder.copyWith(hour: picked.hour, minute: picked.minute),
                ),
              ),
            ),
          ],
          if (reminder.mode == TodoReminderMode.interval)
            _buildInterval(reminder, l10n),
        ],
      ],
    );
  }

  Widget _buildInterval(TodoReminder reminder, AppLocalizationsExt l10n) {
    final minutes = reminder.intervalMinutes.clamp(1, 1440);
    final stepValue = _useHours ? (minutes ~/ 60).clamp(1, 24) : minutes;
    final start = reminder.activeWindowStart;
    final end = reminder.activeWindowEnd;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              l10n.todoIntervalEvery,
              style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(width: AppSpacing.s12),
            _NumberStepper(
              valueKey: const ValueKey<String>('todo_interval_value'),
              value: stepValue,
              onMinus: () => _changeInterval(reminder, -1),
              onPlus: () => _changeInterval(reminder, 1),
            ),
            const SizedBox(width: AppSpacing.s8),
            AppChip(
              key: const ValueKey<String>('todo_interval_unit_minutes'),
              label: l10n.todoIntervalUnitMinutes,
              selected: !_useHours,
              onSelected: (_) => _setIntervalUnit(reminder, useHours: false),
            ),
            const SizedBox(width: AppSpacing.s6),
            AppChip(
              key: const ValueKey<String>('todo_interval_unit_hours'),
              label: l10n.todoIntervalUnitHours,
              selected: _useHours,
              onSelected: (_) => _setIntervalUnit(reminder, useHours: true),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        Text(
          l10n.todoActiveWindowLabel,
          style: AppTextStyles.size13.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s2),
        Text(
          l10n.todoActiveWindowHint,
          style: AppTextStyles.size12.copyWith(color: AppColors.textTertiary),
        ),
        const SizedBox(height: AppSpacing.s8),
        Row(
          children: [
            Expanded(
              child: _TimeChip(
                key: const ValueKey<String>('todo_window_start'),
                minutes: start,
                onTap: () => _pickClock(
                  context: context,
                  initialHour: start ~/ 60,
                  initialMinute: start % 60,
                  title: l10n.todoActiveWindowLabel,
                  onPicked: (picked) =>
                      widget.onChanged(reminder.copyWith(
                    activeWindowStart: picked.hour * 60 + picked.minute,
                  )),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text(
                '–',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ),
            Expanded(
              child: _TimeChip(
                key: const ValueKey<String>('todo_window_end'),
                minutes: end,
                onTap: () => _pickClock(
                  context: context,
                  initialHour: end ~/ 60,
                  initialMinute: end % 60,
                  title: l10n.todoActiveWindowLabel,
                  onPicked: (picked) =>
                      widget.onChanged(reminder.copyWith(
                    activeWindowEnd: picked.hour * 60 + picked.minute,
                  )),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _toggleWeekday(TodoReminder reminder, int weekday) {
    final next = reminder.weekdays.toSet();
    if (next.contains(weekday)) {
      if (next.length == 1) return;
      next.remove(weekday);
    } else {
      next.add(weekday);
    }
    final sorted = next.toList()..sort();
    widget.onChanged(reminder.copyWith(weekdays: sorted));
  }

  void _changeInterval(TodoReminder reminder, int direction) {
    final minutes = reminder.intervalMinutes.clamp(1, 1440);
    if (_useHours) {
      final hours = (minutes ~/ 60).clamp(1, 24) + direction;
      widget.onChanged(
        reminder.copyWith(intervalMinutes: hours.clamp(1, 24) * 60),
      );
      return;
    }
    final next = (minutes + direction * 5).clamp(5, 720);
    widget.onChanged(reminder.copyWith(intervalMinutes: next));
  }

  void _setIntervalUnit(TodoReminder reminder, {required bool useHours}) {
    if (_useHours == useHours) return;
    final minutes = reminder.intervalMinutes.clamp(1, 1440);
    setState(() => _useHours = useHours);
    if (useHours) {
      final hours = (minutes / 60).round().clamp(1, 24);
      widget.onChanged(reminder.copyWith(intervalMinutes: hours * 60));
    } else {
      widget.onChanged(
        reminder.copyWith(intervalMinutes: minutes.clamp(5, 720)),
      );
    }
  }

  Future<void> _pickClock({
    required BuildContext context,
    required int initialHour,
    required int initialMinute,
    required String title,
    required ValueChanged<TimeOfDay> onPicked,
  }) async {
    final picked = await showAppTimePicker(
      context,
      initialTime: TimeOfDay(hour: initialHour, minute: initialMinute),
      title: title,
    );
    if (picked != null) onPicked(picked);
  }
}

class _ReminderTimeRow extends StatelessWidget {
  const _ReminderTimeRow({
    required this.label,
    required this.minutes,
    required this.onTap,
  });

  final String label;
  final int minutes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
        ),
        _TimeChip(
          key: const ValueKey<String>('todo_reminder_time_button'),
          minutes: minutes,
          onTap: onTap,
          showChevron: true,
        ),
      ],
    );
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip({
    super.key,
    required this.minutes,
    required this.onTap,
    this.showChevron = false,
  });

  final int minutes;
  final VoidCallback onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      color: AppColors.iconBgLight,
      radius: AppRadius.mdAll,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.schedule,
            size: AppControlSizes.iconSm,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.s6),
          Text(
            LogicalDay.formatMinutes(minutes),
            style: AppTextStyles.size14.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (showChevron) ...[
            const SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.chevron_right,
              size: AppControlSizes.iconSm,
              color: AppColors.primary,
            ),
          ],
        ],
      ),
    );
  }
}

class _NumberStepper extends StatelessWidget {
  const _NumberStepper({
    required this.valueKey,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  final Key valueKey;
  final int value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepButton(
          icon: Icons.remove,
          tooltip: l10n.todoDecrease,
          onTap: onMinus,
        ),
        SizedBox(
          width: AppControlSizes.s32,
          child: Center(
            child: Text(
              '$value',
              key: valueKey,
              style: AppTextStyles.size16.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        _StepButton(
          icon: Icons.add,
          tooltip: l10n.todoIncrease,
          onTap: onPlus,
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      width: AppControlSizes.s32,
      height: AppControlSizes.s32,
      padding: EdgeInsets.zero,
      radius: AppRadius.smAll,
      color: AppColors.surfaceMuted,
      onTap: onTap,
      child: Tooltip(
        message: tooltip,
        child: Icon(icon, size: AppControlSizes.iconSm, color: AppColors.textSecondary),
      ),
    );
  }
}
