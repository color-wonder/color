import 'dart:async';

import 'package:flutter/material.dart';
import 'package:color/data/repositories/todo_repository.dart';
import 'package:color/data/services/direct_record_service.dart';
import 'package:color/data/services/widget_snapshot_service.dart';
import 'package:color/domain/models/todo_models.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_button.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/widgets/app_feedback.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/utils/widget_models.dart';

/// Opens the home-screen card editor for one widget instance.
Future<void> showWidgetEditorSheet({
  required BuildContext context,
  required String widgetId,
}) {
  return showAppSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => WidgetEditorSheet(widgetId: widgetId),
  );
}

class WidgetEditorSheet extends StatefulWidget {
  const WidgetEditorSheet({super.key, required this.widgetId});

  final String widgetId;

  @override
  State<WidgetEditorSheet> createState() => _WidgetEditorSheetState();
}

class _GoalOption {
  const _GoalOption({required this.goal, required this.progressText});

  final TodoGoal goal;
  final String progressText;
}

class _WidgetEditorSheetState extends State<WidgetEditorSheet> {
  final TextEditingController _noteController = TextEditingController();

  WidgetConfig _config = const WidgetConfig();
  WidgetType _type = WidgetType.note;
  int? _selectedGoalId;
  bool _loading = true;
  bool _saving = false;
  String _savedNoteText = '';
  List<_GoalOption> _goals = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final service = WidgetSnapshotService.instance;
    final config = await service.fetchConfig(widget.widgetId);
    WidgetNote? boundNote;
    if (config.type == WidgetType.note && config.cardId != null) {
      boundNote = await service.readBoundNote(config.cardId!);
    }
    final goals = await _loadGoalOptions();
    if (!mounted) return;
    setState(() {
      _config = config;
      _type = config.type;
      _selectedGoalId = config.goalId;
      _savedNoteText = boundNote?.text ?? '';
      _noteController.text = _savedNoteText;
      _goals = goals;
      _loading = false;
    });
  }

  Future<List<_GoalOption>> _loadGoalOptions() async {
    try {
      final repo = TodoRepository.instance;
      final l10n = UserStorage.l10n;
      final goals = await repo.listGoals();
      final options = <_GoalOption>[];
      for (final goal in goals) {
        if (!goal.isActive) continue;
        final links = await repo.listGoalCards(goal.id);
        final targetKey = goal.targetDateKey;
        final progressText = targetKey != null && targetKey.isNotEmpty
            ? l10n.widgetGoalProgressText(links.length, targetKey)
            : l10n.widgetGoalProgressNoTarget(links.length);
        options.add(_GoalOption(goal: goal, progressText: progressText));
      }
      return options;
    } catch (_) {
      return const [];
    }
  }

  int _nowMs() => DateTime.now().millisecondsSinceEpoch;

  Future<void> _save() async {
    if (_saving) return;
    final l10n = UserStorage.l10n;
    final service = WidgetSnapshotService.instance;
    setState(() => _saving = true);
    try {
      if (_type == WidgetType.note) {
        final text = _noteController.text.trim();
        final cardId = _config.cardId;
        if (cardId == null) {
          if (text.isEmpty) {
            ToastHelper.showInfo(context, l10n.widgetSaveEmptyNote);
            return;
          }
          final newCardId =
              await DirectRecordService.instance.saveRawCard(message: text);
          _config = _config.copyWith(
            type: WidgetType.note,
            cardId: newCardId,
            updatedAt: _nowMs(),
          );
        } else {
          if (text != _savedNoteText.trim()) {
            await DirectRecordService.instance.updateRawCard(
              cardId: cardId,
              message: text,
            );
          }
          _config = _config.copyWith(
            type: WidgetType.note,
            updatedAt: _nowMs(),
          );
        }
        await service.setConfig(widget.widgetId, _config);
        await service.syncNow();
        if (!mounted) return;
        ToastHelper.showSuccess(context, l10n.widgetSavedToast);
      } else {
        _config = _config.copyWith(
          type: _type,
          goalId: _selectedGoalId,
          clearGoalId: _selectedGoalId == null,
          updatedAt: _nowMs(),
        );
        await service.setConfig(widget.widgetId, _config);
        await service.syncNow();
      }
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ToastHelper.showError(
          context,
          l10n.widgetEditorLoadFailed(error.toString()),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _writeAnother() async {
    if (_saving) return;
    final l10n = UserStorage.l10n;
    final service = WidgetSnapshotService.instance;
    final text = _noteController.text.trim();
    setState(() => _saving = true);
    try {
      var config = _config.copyWith(clearCardId: true, updatedAt: _nowMs());
      if (text.isNotEmpty) {
        final newCardId =
            await DirectRecordService.instance.saveRawCard(message: text);
        config = config.copyWith(
          type: WidgetType.note,
          cardId: newCardId,
          updatedAt: _nowMs(),
        );
      }
      _config = config;
      await service.setConfig(widget.widgetId, config);
      await service.syncNow();
      if (!mounted) return;
      if (text.isNotEmpty) {
        ToastHelper.showSuccess(context, l10n.widgetSavedToast);
      }
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ToastHelper.showError(
          context,
          l10n.widgetEditorLoadFailed(error.toString()),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _clearContent() async {
    final cardId = _config.cardId;
    if (cardId == null || _saving) return;
    final l10n = UserStorage.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.widgetClearContent,
      message: l10n.widgetClearContentConfirm,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    final service = WidgetSnapshotService.instance;
    setState(() => _saving = true);
    try {
      await DirectRecordService.instance.updateRawCard(
        cardId: cardId,
        message: '',
        organizeWithAi: false,
      );
      _config = _config.copyWith(updatedAt: _nowMs());
      await service.setConfig(widget.widgetId, _config);
      await service.syncNow();
      if (!mounted) return;
      _noteController.clear();
      _savedNoteText = '';
      ToastHelper.showSuccess(context, l10n.widgetSavedToast);
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ToastHelper.showError(
          context,
          l10n.widgetEditorLoadFailed(error.toString()),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: _loading
          ? const SizedBox(
              height: AppSpacing.s120,
              child: AppLoading(),
            )
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.widgetEditorTitle, style: AppTextStyles.sectionTitle),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      _typeButton(WidgetType.note, l10n.widgetTypeNote),
                      _typeButton(WidgetType.todo, l10n.widgetTypeTodo),
                      _typeButton(WidgetType.goal, l10n.widgetTypeGoal),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (_type == WidgetType.note) _buildNoteSection(),
                  if (_type == WidgetType.todo) _buildTodoSection(),
                  if (_type == WidgetType.goal) _buildGoalSection(),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: l10n.save,
                    onPressed: _saving ? null : _save,
                    loading: _saving,
                    expand: true,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _typeButton(WidgetType type, String label) {
    return AppButton(
      label: label,
      variant: _type == type
          ? AppButtonVariant.primary
          : AppButtonVariant.outline,
      onPressed: _saving
          ? null
          : () {
              setState(() => _type = type);
            },
    );
  }

  Widget _buildNoteSection() {
    final l10n = UserStorage.l10n;
    final boundCardId = _config.cardId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _noteController,
          enabled: !_saving,
          minLines: 3,
          maxLines: 6,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            hintText: l10n.widgetNoteHint,
            hintStyle: AppTextStyles.caption,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.widgetNoteSavedHint,
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            if (boundCardId != null)
              AppButton(
                label: l10n.widgetSaveAndNew,
                variant: AppButtonVariant.outline,
                onPressed: _saving ? null : _writeAnother,
              ),
            if (boundCardId != null)
              AppButton(
                label: l10n.widgetClearContent,
                variant: AppButtonVariant.textDanger,
                onPressed: _saving ? null : _clearContent,
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildTodoSection() {
    final l10n = UserStorage.l10n;
    return Text(
      l10n.widgetTodoReadOnlyHint,
      style: AppTextStyles.bodySmall,
    );
  }

  Widget _buildGoalSection() {
    final l10n = UserStorage.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.widgetGoalSelectTitle, style: AppTextStyles.sectionTitle),
        const SizedBox(height: AppSpacing.sm),
        if (_goals.isEmpty)
          Text(l10n.widgetNoActiveGoals, style: AppTextStyles.bodySmall)
        else
          for (final option in _goals) ...[
            _goalTile(option),
            const SizedBox(height: AppSpacing.sm),
          ],
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.widgetGoalReadOnlyHint, style: AppTextStyles.caption),
      ],
    );
  }

  Widget _goalTile(_GoalOption option) {
    final selected = option.goal.id == _selectedGoalId;
    return AppSurface(
      radius: AppRadius.mdAll,
      color: selected ? AppColors.surfaceMuted : AppColors.cardBackground,
      border: Border.all(
        color: selected ? AppColors.primary : AppColors.border,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: _saving
          ? null
          : () {
              setState(() => _selectedGoalId = option.goal.id);
            },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(option.goal.title, style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.xxs),
          Text(option.progressText, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
