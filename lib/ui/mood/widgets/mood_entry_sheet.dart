import 'package:flutter/material.dart';

import 'package:color/data/services/mood_diary_service.dart';
import 'package:color/domain/models/mood_models.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_button.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/mood/widgets/mood_palette.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/mood_catalog.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';

/// Opens the add / edit mood bottom sheet. Returns `true` when data changed.
Future<bool?> showMoodEntrySheet(
  BuildContext context, {
  required String userId,
  required List<CustomMood> customMoods,
  required String initialDayKey,
  MoodRecord? existing,
  DateTime Function()? now,
}) {
  return showAppSheet<bool>(
    context: context,
    builder: (_) => MoodEntrySheet(
      userId: userId,
      initialCustomMoods: customMoods,
      initialDayKey: initialDayKey,
      existing: existing,
      now: now,
    ),
  );
}

class MoodEntrySheet extends StatefulWidget {
  const MoodEntrySheet({
    super.key,
    required this.userId,
    required this.initialCustomMoods,
    required this.initialDayKey,
    this.existing,
    this.now,
  });

  final String userId;
  final List<CustomMood> initialCustomMoods;
  final String initialDayKey;
  final MoodRecord? existing;
  final DateTime Function()? now;

  @override
  State<MoodEntrySheet> createState() => _MoodEntrySheetState();
}

class _MoodEntrySheetState extends State<MoodEntrySheet> {
  late final TextEditingController _contentController;
  late List<CustomMood> _customMoods;
  late String _dayKey;
  MoodOption? _selected;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _contentController = TextEditingController(
      text: widget.existing?.content ?? '',
    );
    _customMoods = List<CustomMood>.from(widget.initialCustomMoods);
    _dayKey = widget.existing?.dayKey ?? widget.initialDayKey;
    final existing = widget.existing;
    if (existing != null) {
      _selected = MoodOption(
        id: existing.moodId,
        name: existing.name,
        emoji: existing.emoji,
        category: existing.category,
        isCustom: existing.moodId.startsWith('custom_'),
      );
    }
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }


  DateTime _currentTime() => (widget.now ?? DateTime.now)();

  Future<void> _pickDate() async {
    final l10n = UserStorage.l10n;
    final current = _currentTime();
    final today = DateTime(current.year, current.month, current.day);
    final initial = parseDateKey(_dayKey);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(today) ? today : initial,
      firstDate: DateTime(2000),
      lastDate: today,
      currentDate: today,
      helpText: l10n.todoDateLabel,
    );
    if (picked == null || !mounted) return;
    setState(() => _dayKey = dateKey(picked));
  }

  Future<void> _openCustomManager() async {
    await showDialog<bool>(
      context: context,
      builder: (_) => _CustomMoodDialog(
        userId: widget.userId,
        initialCustomMoods: _customMoods,
      ),
    );
    if (!mounted) return;
    final data = await MoodDiaryService.instance.load(widget.userId);
    if (!mounted) return;
    setState(() {
      _customMoods = data.customMoods;
      final selected = _selected;
      if (selected != null &&
          selected.isCustom &&
          !_customMoods.any((mood) => mood.id == selected.id)) {
        _selected = null;
      }
    });
  }

  Future<void> _submit() async {
    final l10n = UserStorage.l10n;
    final selected = _selected;
    if (selected == null) {
      ToastHelper.showInfo(context, l10n.moodPickerTitle);
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final now = _currentTime();
      final existing = widget.existing;
      int timestampMs;
      if (existing != null) {
        if (existing.dayKey == _dayKey) {
          timestampMs = existing.timestampMs;
        } else {
          final chosen = parseDateKey(_dayKey);
          timestampMs = DateTime(
            chosen.year,
            chosen.month,
            chosen.day,
            existing.time.hour,
            existing.time.minute,
            existing.time.second,
          ).millisecondsSinceEpoch;
        }
        await MoodDiaryService.instance.updateRecord(
          widget.userId,
          existing.id,
          dayKey: _dayKey,
          timestampMs: timestampMs,
          moodId: selected.id,
          name: selected.name,
          emoji: selected.emoji,
          category: selected.category,
          content: _contentController.text,
        );
      } else {
        if (_dayKey == dateKey(now)) {
          timestampMs = now.millisecondsSinceEpoch;
        } else {
          final chosen = parseDateKey(_dayKey);
          timestampMs = DateTime(
            chosen.year,
            chosen.month,
            chosen.day,
            now.hour,
            now.minute,
            now.second,
          ).millisecondsSinceEpoch;
        }
        await MoodDiaryService.instance.addRecord(
          widget.userId,
          dayKey: _dayKey,
          timestampMs: timestampMs,
          moodId: selected.id,
          name: selected.name,
          emoji: selected.emoji,
          category: selected.category,
          content: _contentController.text,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ToastHelper.showErrorText(context, l10n.operationFailed('$e'));
    }
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final l10n = UserStorage.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.moodDeleteTitle,
      message: l10n.todoDeleteItemMessage,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    try {
      await MoodDiaryService.instance.deleteRecord(widget.userId, existing.id);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ToastHelper.showErrorText(context, l10n.operationFailed('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final defaults = defaultMoodOptions(l10n);
    final customOptions = customMoodOptions(_customMoods);
    final chosenDate = parseDateKey(_dayKey);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.86;

    Widget moodChip(MoodOption option) {
      final selected = _selected?.id == option.id;
      return AppSurface(
        key: ValueKey('mood_option_${option.id}'),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s10,
          vertical: AppSpacing.s8,
        ),
        radius: AppRadius.pillAll,
        color: selected ? AppColors.iconBgLight : AppColors.background,
        border: Border.all(
          color: selected
              ? AppColors.primary
              : AppColors.border.withValues(alpha: 0.7),
        ),
        onTap: () => setState(() => _selected = option),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(option.emoji, style: AppTextStyles.size18),
            const SizedBox(width: AppSpacing.s6),
            Text(
              option.name,
              style: AppTextStyles.size14.copyWith(
                color: selected ? AppColors.primary : AppColors.textPrimary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s16,
          AppSpacing.s20,
          AppSpacing.s20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null ? l10n.moodAdd : l10n.moodEditTitle,
              style: AppTextStyles.size17.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s12),
            AppSurface(
              key: const Key('mood_date_picker'),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s10,
              ),
              radius: AppRadius.mdAll,
              color: AppColors.background,
              onTap: _pickDate,
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: AppControlSizes.s18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: Text(
                      l10n.moodDayHeader(
                        chosenDate.month,
                        chosenDate.day,
                        moodWeekdayShort(l10n, chosenDate.weekday),
                      ),
                      style: AppTextStyles.size14.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.expand_more_rounded,
                    size: AppControlSizes.s21,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            for (final category in MoodCategory.values) ...[
              Row(
                children: [
                  AppSurface(
                    width: AppSpacing.s8,
                    height: AppSpacing.s8,
                    padding: EdgeInsets.zero,
                    radius: AppRadius.pillAll,
                    color: moodCategoryColor(category),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Text(
                    moodCategoryLabel(l10n, category),
                    style: AppTextStyles.size13.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: [
                  for (final option in defaults)
                    if (option.category == category) moodChip(option),
                ],
              ),
              const SizedBox(height: AppSpacing.s14),
            ],
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.moodCustomExisting,
                    style: AppTextStyles.size13.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                AppButton(
                  key: const Key('mood_custom_open'),
                  label: l10n.moodCustomTitle,
                  variant: AppButtonVariant.text,
                  icon: Icons.add_rounded,
                  onPressed: _openCustomManager,
                ),
              ],
            ),
            if (customOptions.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                child: Text(
                  l10n.moodCustomEmpty,
                  style: AppTextStyles.size13.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              )
            else
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: [for (final option in customOptions) moodChip(option)],
              ),
            const SizedBox(height: AppSpacing.s16),
            TextField(
              key: const Key('mood_content_field'),
              controller: _contentController,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(hintText: l10n.moodContentHint),
            ),
            const SizedBox(height: AppSpacing.s16),
            AppButton(
              key: const Key('mood_submit_button'),
              label: l10n.moodSubmit,
              expand: true,
              loading: _saving,
              onPressed: _submit,
            ),
            if (widget.existing != null) ...[
              const SizedBox(height: AppSpacing.s8),
              AppButton(
                key: const Key('mood_delete_button'),
                label: l10n.delete,
                variant: AppButtonVariant.textDanger,
                expand: true,
                onPressed: _delete,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CustomMoodDialog extends StatefulWidget {
  const _CustomMoodDialog({
    required this.userId,
    required this.initialCustomMoods,
  });

  final String userId;
  final List<CustomMood> initialCustomMoods;

  @override
  State<_CustomMoodDialog> createState() => _CustomMoodDialogState();
}

class _CustomMoodDialogState extends State<_CustomMoodDialog> {
  late final TextEditingController _nameController;
  late List<CustomMood> _customMoods;
  String _emoji = moodCustomEmojiChoices.first;
  MoodCategory _category = MoodCategory.happy;
  bool _saving = false;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _customMoods = List<CustomMood>.from(widget.initialCustomMoods);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final l10n = UserStorage.l10n;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ToastHelper.showInfo(context, l10n.moodCustomNameRequired);
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final mood = await MoodDiaryService.instance.addCustomMood(
        widget.userId,
        name: name,
        emoji: _emoji,
        category: _category,
      );
      if (!mounted) return;
      _nameController.clear();
      setState(() {
        _customMoods = [..._customMoods, mood];
        _saving = false;
        _changed = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ToastHelper.showErrorText(context, l10n.operationFailed('$e'));
    }
  }

  Future<void> _delete(CustomMood mood) async {
    final l10n = UserStorage.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.moodCustomDeleteTitle(mood.name),
      message: l10n.moodCustomDeleteMessage,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    try {
      await MoodDiaryService.instance.deleteCustomMood(
        widget.userId,
        mood.id,
      );
      if (!mounted) return;
      setState(() {
        _customMoods =
            _customMoods.where((item) => item.id != mood.id).toList();
        _changed = true;
      });
    } catch (e) {
      if (!mounted) return;
      ToastHelper.showErrorText(context, l10n.operationFailed('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return AlertDialog(
      title: Text(l10n.moodCustomTitle),
      content: SizedBox(
        width: MediaQuery.sizeOf(context).width * 0.78,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const Key('mood_custom_name_field'),
                controller: _nameController,
                decoration: InputDecoration(hintText: l10n.moodCustomNameHint),
              ),
              const SizedBox(height: AppSpacing.s12),
              Text(
                l10n.moodCustomEmojiLabel,
                style: AppTextStyles.size13.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              Wrap(
                spacing: AppSpacing.s6,
                runSpacing: AppSpacing.s6,
                children: [
                  for (final emoji in moodCustomEmojiChoices)
                    AppSurface(
                      key: ValueKey('mood_custom_emoji_$emoji'),
                      width: AppSpacing.s36,
                      height: AppSpacing.s36,
                      padding: EdgeInsets.zero,
                      radius: AppRadius.smAll,
                      color: _emoji == emoji
                          ? AppColors.iconBgLight
                          : AppColors.background,
                      border: Border.all(
                        color: _emoji == emoji
                            ? AppColors.primary
                            : AppColors.border.withValues(alpha: 0.5),
                      ),
                      alignment: Alignment.center,
                      onTap: () => setState(() => _emoji = emoji),
                      child: Text(emoji, style: AppTextStyles.size18),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              Text(
                l10n.moodCustomCategoryLabel,
                style: AppTextStyles.size13.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: [
                  for (final category in MoodCategory.values)
                    AppSurface(
                      key: ValueKey('mood_custom_category_${category.name}'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s10,
                        vertical: AppSpacing.s6,
                      ),
                      radius: AppRadius.pillAll,
                      color: _category == category
                          ? AppColors.iconBgLight
                          : AppColors.background,
                      border: Border.all(
                        color: _category == category
                            ? AppColors.primary
                            : AppColors.border.withValues(alpha: 0.5),
                      ),
                      onTap: () => setState(() => _category = category),
                      child: Text(
                        moodCategoryLabel(l10n, category),
                        style: AppTextStyles.size13.copyWith(
                          color: _category == category
                              ? AppColors.primary
                              : AppColors.textPrimary,
                          fontWeight: _category == category
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s14),
              AppButton(
                key: const Key('mood_custom_add_button'),
                label: l10n.tagManagementAdd,
                icon: Icons.add_rounded,
                loading: _saving,
                onPressed: _add,
              ),
              const SizedBox(height: AppSpacing.s16),
              Text(
                l10n.moodCustomExisting,
                style: AppTextStyles.size13.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              if (_customMoods.isEmpty)
                Text(
                  l10n.moodCustomEmpty,
                  style: AppTextStyles.size13.copyWith(
                    color: AppColors.textTertiary,
                  ),
                )
              else
                for (final mood in _customMoods)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s6),
                    child: Row(
                      children: [
                        Text(mood.emoji, style: AppTextStyles.size18),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: Text(
                            mood.name,
                            style: AppTextStyles.size14.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          moodCategoryLabel(l10n, mood.category),
                          style: AppTextStyles.size12.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                        IconButton(
                          key: ValueKey('mood_custom_delete_${mood.id}'),
                          tooltip: l10n.delete,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(
                            width: AppSpacing.s36,
                            height: AppSpacing.s36,
                          ),
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            size: AppControlSizes.s18,
                            color: AppColors.textTertiary,
                          ),
                          onPressed: () => _delete(mood),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ),
      actions: [
        AppButton(
          key: const Key('mood_custom_done_button'),
          label: l10n.ok,
          onPressed: () => Navigator.pop(context, _changed),
        ),
      ],
    );
  }
}
