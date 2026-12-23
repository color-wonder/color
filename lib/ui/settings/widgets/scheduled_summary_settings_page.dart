import 'package:flutter/material.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/data/services/scheduled_summary_service.dart';
import 'package:color/domain/models/agent_definitions.dart';
import 'package:color/domain/models/llm_config.dart';
import 'package:color/domain/models/scheduled_summary_config.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/core/widgets/app_time_picker.dart';

/// Settings for daily / weekly / monthly / custom AI summaries.
class ScheduledSummarySettingsPage extends StatefulWidget {
  const ScheduledSummarySettingsPage({super.key});

  @override
  State<ScheduledSummarySettingsPage> createState() =>
      _ScheduledSummarySettingsPageState();
}

class _ScheduledSummarySettingsPageState
    extends State<ScheduledSummarySettingsPage> {
  List<ScheduledSummaryRule> _rules = ScheduledSummaryRule.defaults();
  bool _loading = true;
  bool _saving = false;
  bool _modelConfigured = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rules = await UserStorage.getScheduledSummaryRules();
    var modelConfigured = false;
    try {
      final config = await UserStorage.getAgentLLMConfig(
        AgentDefinitions.chatAgent,
        defaultClientKey: LLMConfig.defaultClientKey,
      );
      modelConfigured = config.isValid;
    } catch (_) {
      modelConfigured = false;
    }
    if (!mounted) return;
    setState(() {
      _rules = List<ScheduledSummaryRule>.from(rules);
      _modelConfigured = modelConfigured;
      _loading = false;
    });
  }

  String _displayName(AppLocalizations l, ScheduledSummaryRule rule) {
    switch (rule.id) {
      case ScheduledSummaryRule.dailyId:
        return l.scheduledSummaryDaily;
      case ScheduledSummaryRule.weeklyId:
        return l.scheduledSummaryWeekly;
      case ScheduledSummaryRule.monthlyId:
        return l.scheduledSummaryMonthly;
      default:
        return rule.displayName;
    }
  }

  String _timeLabel(ScheduledSummaryRule rule) =>
      '${rule.hour.toString().padLeft(2, '0')}:'
      '${rule.minute.toString().padLeft(2, '0')}';

  String _unitLabel(AppLocalizations l, SummaryScheduleUnit unit) {
    switch (unit) {
      case SummaryScheduleUnit.day:
        return l.scheduledSummaryDay;
      case SummaryScheduleUnit.week:
        return l.scheduledSummaryWeek;
      case SummaryScheduleUnit.month:
        return l.scheduledSummaryMonth;
    }
  }

  String _scheduleLabel(
    BuildContext context,
    AppLocalizations l,
    ScheduledSummaryRule rule,
  ) {
    final time = _timeLabel(rule);
    final step = rule.interval.clamp(1, 365);
    if (step > 1) {
      return l.scheduledSummaryAtInterval(
        step,
        _unitLabel(l, rule.unit),
        time,
      );
    }
    switch (rule.unit) {
      case SummaryScheduleUnit.day:
        return l.scheduledSummaryAtDaily(time);
      case SummaryScheduleUnit.week:
        final weekdays = MaterialLocalizations.of(context).narrowWeekdays;
        final label = weekdays[rule.weekday.clamp(1, 7) % 7];
        return l.scheduledSummaryAtWeekly(label, time);
      case SummaryScheduleUnit.month:
        final day = rule.dayOfMonth == 0
            ? l.scheduledSummaryLastDay
            : '${rule.dayOfMonth.clamp(1, 31)}';
        return l.scheduledSummaryAtMonthly(day, time);
    }
  }

  Future<void> _pickTime(int index) async {
    final rule = _rules[index];
    final picked = await showAppTimePicker(
      context,
      initialTime: TimeOfDay(hour: rule.hour, minute: rule.minute),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _rules[index] = rule.copyWith(
        hour: picked.hour,
        minute: picked.minute,
      );
    });
  }

  void _updateRule(int index, ScheduledSummaryRule rule) {
    setState(() => _rules[index] = rule);
  }

  Future<void> _deleteRule(int index) async {
    final l = UserStorage.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l.scheduledSummaryDelete,
      message: l.scheduledSummaryDeleteConfirm,
      confirmLabel: l.scheduledSummaryDelete,
      cancelLabel: l.scheduledSummaryCancel,
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    setState(() => _rules.removeAt(index));
  }

  Future<void> _addCustomRule() async {
    final l = UserStorage.l10n;
    final created = await showDialog<ScheduledSummaryRule>(
      context: context,
      builder: (dialogContext) => _CustomSummaryRuleDialog(
        l: l,
        existingTags: _rules.map((rule) => rule.tagName).toSet(),
      ),
    );
    if (created == null || !mounted) return;
    setState(() => _rules.add(created));
  }

  Future<void> _save() async {
    final l = UserStorage.l10n;
    setState(() => _saving = true);
    try {
      final previous = await UserStorage.getScheduledSummaryRules();
      final sanitized =
          _rules.map((rule) => rule.sanitized()).toList(growable: false);
      final saved = await UserStorage.saveScheduledSummaryRules(sanitized);
      if (!saved) {
        throw Exception(l.settingsWriteFailed);
      }
      await ScheduledSummaryService.instance.applyConfig(
        sanitized,
        previousRules: previous,
      );
      if (!mounted) return;
      setState(() {
        _rules = List<ScheduledSummaryRule>.from(sanitized);
        _saving = false;
      });
      ToastHelper.showSuccess(context, l.scheduledSummarySaved);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ToastHelper.showErrorText(
        context,
        l.scheduledSummarySaveFailed(e.toString()),
      );
    }
  }

  Widget _infoCard({
    required IconData icon,
    required String text,
    Color? color,
  }) =>
      AppSurface(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: AppSpacing.s12),
        padding: const EdgeInsets.all(AppSpacing.s14),
        color: AppColors.iconBgLight,
        radius: BorderRadius.circular(AppRadius.s14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: AppControlSizes.s18, color: color ?? AppColors.textSecondary),
            const SizedBox(width: AppSpacing.s10),
            Expanded(
              child: Text(
                text,
                style: AppTextStyles.size13
                    .copyWith(height: 1.45, color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      );

  Widget _ruleCard(int index, AppLocalizations l) {
    final rule = _rules[index];
    final isCustom = !rule.isBuiltIn;
    final weekdays = MaterialLocalizations.of(context).narrowWeekdays;
    return AppSurface(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.s12),
      padding: EdgeInsets.zero,
      color: AppColors.cardBackground,
      radius: BorderRadius.circular(AppRadius.s16),
      child: Column(
        children: [
          SwitchListTile(
            contentPadding: const EdgeInsets.fromLTRB(
                AppSpacing.s16, AppSpacing.s6, AppSpacing.s8, 0),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    _displayName(l, rule),
                    style: AppTextStyles.size15.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary),
                  ),
                ),
                if (isCustom)
                  IconButton(
                    tooltip: l.scheduledSummaryDelete,
                    icon: Icon(
                      Icons.delete_outline,
                      size: AppControlSizes.iconMd,
                      color: AppColors.textTertiary,
                    ),
                    onPressed: () => _deleteRule(index),
                  ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s2),
              child: Text(
                _scheduleLabel(context, l, rule),
                style: AppTextStyles.size12
                    .copyWith(color: AppColors.textSecondary),
              ),
            ),
            value: rule.enabled,
            onChanged: (value) =>
                _updateRule(index, rule.copyWith(enabled: value)),
          ),
          if (rule.enabled) ...[
            const Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(
              dense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
              title: Text(
                l.scheduledSummaryTime,
                style: AppTextStyles.size13,
              ),
              trailing: Text(
                _timeLabel(rule),
                style: AppTextStyles.size14.copyWith(
                    fontWeight: FontWeight.w600, color: AppColors.primary),
              ),
              onTap: () => _pickTime(index),
            ),
            if (isCustom)
              ListTile(
                dense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                title: Text(
                  l.scheduledSummaryInterval,
                  style: AppTextStyles.size13,
                ),
                trailing: DropdownButton<int>(
                  value: rule.interval.clamp(1, 30),
                  underline: const SizedBox.shrink(),
                  items: List.generate(30, (i) => i + 1)
                      .map((value) => DropdownMenuItem(
                            value: value,
                            child: Text(
                              l.scheduledSummaryEvery(
                                value,
                                _unitLabel(l, rule.unit),
                              ),
                            ),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    _updateRule(index, rule.copyWith(interval: value));
                  },
                ),
              ),
            if (rule.unit == SummaryScheduleUnit.week)
              ListTile(
                dense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                title: Text(
                  l.scheduledSummaryWeekday,
                  style: AppTextStyles.size13,
                ),
                trailing: DropdownButton<int>(
                  value: rule.weekday.clamp(1, 7),
                  underline: const SizedBox.shrink(),
                  items: List.generate(7, (i) => i + 1)
                      .map((value) => DropdownMenuItem(
                            value: value,
                            child: Text(weekdays[value % 7]),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    _updateRule(index, rule.copyWith(weekday: value));
                  },
                ),
              ),
            if (rule.unit == SummaryScheduleUnit.month)
              ListTile(
                dense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                title: Text(
                  l.scheduledSummaryMonthDay,
                  style: AppTextStyles.size13,
                ),
                trailing: DropdownButton<int>(
                  value: rule.dayOfMonth.clamp(0, 31),
                  underline: const SizedBox.shrink(),
                  items: [
                    DropdownMenuItem(
                      value: 0,
                      child: Text(l.scheduledSummaryLastDay),
                    ),
                    ...List.generate(31, (i) => i + 1).map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text('$value'),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    _updateRule(index, rule.copyWith(dayOfMonth: value));
                  },
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s16, 0, AppSpacing.s16, AppSpacing.s12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l.scheduledSummaryStorageNote,
                  style: AppTextStyles.size11
                      .copyWith(color: AppColors.textTertiary),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = UserStorage.l10n;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l.scheduledSummaryTitle),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.s16, AppSpacing.s16,
                  AppSpacing.s16, AppSpacing.s28),
              children: [
                _infoCard(
                  icon: Icons.auto_awesome_outlined,
                  text: l.scheduledSummaryIntro,
                ),
                _infoCard(
                  icon: Icons.toll_outlined,
                  text: l.scheduledSummaryCostNote,
                ),
                _infoCard(
                  icon: Icons.schedule_outlined,
                  text: l.scheduledSummaryPlatformNote,
                ),
                if (!_modelConfigured)
                  _infoCard(
                    icon: Icons.warning_amber_rounded,
                    text: l.scheduledSummaryModelHint,
                    color: AppColors.warning,
                  ),
                for (var i = 0; i < _rules.length; i++) _ruleCard(i, l),
                TextButton.icon(
                  onPressed: _addCustomRule,
                  icon: const Icon(Icons.add, size: AppControlSizes.s18),
                  label: Text(l.scheduledSummaryAddCustom),
                ),
                const SizedBox(height: AppSpacing.s12),
                SizedBox(
                  width: double.infinity,
                  height: AppSpacing.s48,
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(
                      _saving
                          ? l.scheduledSummarySaving
                          : l.scheduledSummarySave,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _CustomSummaryRuleDialog extends StatefulWidget {
  const _CustomSummaryRuleDialog({
    required this.l,
    required this.existingTags,
  });

  final AppLocalizations l;
  final Set<String> existingTags;

  @override
  State<_CustomSummaryRuleDialog> createState() =>
      _CustomSummaryRuleDialogState();
}

class _CustomSummaryRuleDialogState extends State<_CustomSummaryRuleDialog> {
  final TextEditingController _controller = TextEditingController();
  SummaryScheduleUnit _unit = SummaryScheduleUnit.day;
  int _interval = 1;
  int _hour = 22;
  int _minute = 0;
  int _weekday = DateTime.sunday;
  int _dayOfMonth = 0;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _unitLabel(SummaryScheduleUnit unit) {
    switch (unit) {
      case SummaryScheduleUnit.day:
        return widget.l.scheduledSummaryDay;
      case SummaryScheduleUnit.week:
        return widget.l.scheduledSummaryWeek;
      case SummaryScheduleUnit.month:
        return widget.l.scheduledSummaryMonth;
    }
  }

  Future<void> _pickTime() async {
    final picked = await showAppTimePicker(
      context,
      initialTime: TimeOfDay(hour: _hour, minute: _minute),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _hour = picked.hour;
      _minute = picked.minute;
    });
  }

  void _confirm() {
    final l = widget.l;
    final name = _controller.text.trim();
    final tag = ScheduledSummaryRule.normalizeRuleTag(name);
    if (name.isEmpty) {
      setState(() => _error = l.scheduledSummaryNameLabel);
      return;
    }
    if (widget.existingTags.contains(tag)) {
      setState(() => _error = l.scheduledSummaryDuplicateName);
      return;
    }
    final rule = ScheduledSummaryRule(
      id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      enabled: true,
      hour: _hour,
      minute: _minute,
      unit: _unit,
      interval: _interval,
      weekday: _weekday,
      dayOfMonth: _dayOfMonth,
    ).sanitized();
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(rule);
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    return AlertDialog(
      title: Text(l.scheduledSummaryCustomTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              maxLength: 24,
              decoration: InputDecoration(
                labelText: l.scheduledSummaryNameLabel,
                hintText: l.scheduledSummaryNameHint,
                errorText: _error,
              ),
            ),
            DropdownButtonFormField<SummaryScheduleUnit>(
              initialValue: _unit,
              decoration: InputDecoration(
                labelText: l.scheduledSummaryUnit,
              ),
              items: SummaryScheduleUnit.values.map((value) {
                return DropdownMenuItem(
                  value: value,
                  child: Text(_unitLabel(value)),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() => _unit = value);
              },
            ),
            const SizedBox(height: AppSpacing.s8),
            DropdownButtonFormField<int>(
              initialValue: _interval,
              decoration: InputDecoration(
                labelText: l.scheduledSummaryInterval,
              ),
              items: List.generate(30, (i) => i + 1)
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text('$value'),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() => _interval = value);
              },
            ),
            const SizedBox(height: AppSpacing.s8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.scheduledSummaryTime),
              trailing: Text(
                '${_hour.toString().padLeft(2, '0')}:'
                '${_minute.toString().padLeft(2, '0')}',
              ),
              onTap: _pickTime,
            ),
            if (_unit == SummaryScheduleUnit.week)
              DropdownButtonFormField<int>(
                initialValue: _weekday,
                decoration: InputDecoration(
                  labelText: l.scheduledSummaryWeekday,
                ),
                items: List.generate(7, (i) => i + 1).map((value) {
                  final weekdays =
                      MaterialLocalizations.of(context).narrowWeekdays;
                  return DropdownMenuItem(
                    value: value,
                    child: Text(weekdays[value % 7]),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _weekday = value);
                },
              ),
            if (_unit == SummaryScheduleUnit.month)
              DropdownButtonFormField<int>(
                initialValue: _dayOfMonth,
                decoration: InputDecoration(
                  labelText: l.scheduledSummaryMonthDay,
                ),
                items: [
                  DropdownMenuItem(
                    value: 0,
                    child: Text(l.scheduledSummaryLastDay),
                  ),
                  ...List.generate(31, (i) => i + 1).map(
                    (value) => DropdownMenuItem(
                      value: value,
                      child: Text('$value'),
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _dayOfMonth = value);
                },
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.scheduledSummaryCancel),
        ),
        FilledButton(
          onPressed: _confirm,
          child: Text(l.scheduledSummaryConfirm),
        ),
      ],
    );
  }
}
