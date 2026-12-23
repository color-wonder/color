import 'package:flutter/material.dart';

import 'package:color/data/services/tag_service.dart';
import 'package:color/domain/models/character_model.dart';
import 'package:color/domain/models/tag_model.dart';
import 'package:color/ui/character/view_models/persona_avatar_viewmodel.dart';
import 'package:color/ui/character/widgets/persona_avatar_button.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_button.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/timeline/view_models/timeline_viewmodel.dart';
import 'package:color/utils/durations.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';

/// Left-side panel of the timeline page (opened by swiping right or tapping
/// the menu button above the feed). Contains Insights, the expandable tag
/// list with inline management, Summary and Reminders entries.
class TimelineSidePanel extends StatefulWidget {
  const TimelineSidePanel({
    super.key,
    required this.viewModel,
    required this.personaAvatarViewModel,
    required this.onClose,
    required this.onInsightTap,
    required this.onTagTap,
    required this.onCalendarTap,
    required this.onFriendTap,
    required this.onSummaryTap,
    required this.onRemindersTap,
  });

  final TimelineViewModel viewModel;
  final PersonaAvatarViewModel personaAvatarViewModel;
  final VoidCallback onClose;
  final VoidCallback onInsightTap;

  /// `all` clears all filters (cards entry); any other value filters by tag.
  final ValueChanged<String> onTagTap;
  final VoidCallback onCalendarTap;
  final ValueChanged<CharacterModel> onFriendTap;
  final VoidCallback onSummaryTap;
  final VoidCallback onRemindersTap;

  @override
  State<TimelineSidePanel> createState() => _TimelineSidePanelState();
}

class _TimelineSidePanelState extends State<TimelineSidePanel> {
  bool _tagsExpanded = false;
  double _closeSwipeDx = 0;

  Future<String?> _promptTagName({
    required String title,
    required String hint,
    String initial = '',
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => _TagNameDialog(
        title: title,
        hint: hint,
        initial: initial,
      ),
    );
  }

  Future<void> _addTag() async {
    final l10n = UserStorage.l10n;
    final userId = await UserStorage.getUserId();
    if (!mounted || userId == null) return;
    final raw = await _promptTagName(
      title: l10n.sidePanelAddTag,
      hint: l10n.tagManagementHint,
    );
    if (raw == null || !mounted) return;
    final name = normalizeTagName(raw);
    if (name.isEmpty) {
      ToastHelper.showInfo(context, l10n.tagManagementNameRequired);
      return;
    }
    try {
      await TagService.instance.addTag(userId, name);
      await widget.viewModel.fetchTags();
    } on TagOperationException catch (e) {
      if (!mounted) return;
      ToastHelper.showInfo(
        context,
        e.code == 'duplicate'
            ? l10n.tagManagementDuplicate
            : l10n.tagManagementNameRequired,
      );
    } catch (e) {
      if (!mounted) return;
      ToastHelper.showErrorText(context, l10n.tagManagementAddFailed('$e'));
    }
  }

  Future<void> _renameTag(String oldName) async {
    final l10n = UserStorage.l10n;
    final userId = await UserStorage.getUserId();
    if (!mounted || userId == null) return;
    final raw = await _promptTagName(
      title: l10n.tagRenameTitle,
      hint: l10n.tagRenameHint,
      initial: oldName,
    );
    if (raw == null || !mounted) return;
    final newName = normalizeTagName(raw);
    if (newName.isEmpty) {
      ToastHelper.showInfo(context, l10n.tagManagementNameRequired);
      return;
    }
    if (newName == oldName) return;
    final wasActive = widget.viewModel.viewMode == TimelineViewMode.timeline &&
        widget.viewModel.activeFilter == oldName;
    try {
      await TagService.instance.renameTag(userId, oldName, newName);
      await widget.viewModel.fetchTags();
      if (wasActive) {
        widget.onTagTap(newName);
      }
    } on TagOperationException catch (e) {
      if (!mounted) return;
      ToastHelper.showInfo(
        context,
        e.code == 'duplicate'
            ? l10n.tagManagementDuplicate
            : l10n.tagManagementNameRequired,
      );
    } catch (e) {
      if (!mounted) return;
      ToastHelper.showErrorText(context, l10n.tagRenameFailed('$e'));
    }
  }

  Future<void> _deleteTag(String name) async {
    final l10n = UserStorage.l10n;
    final userId = await UserStorage.getUserId();
    if (!mounted || userId == null) return;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.tagDeleteTitle(displayTagName(name)),
      message: l10n.tagDeleteMessage,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    final wasActive = widget.viewModel.viewMode == TimelineViewMode.timeline &&
        widget.viewModel.activeFilter == name;
    try {
      await TagService.instance.deleteTag(userId, name);
      await widget.viewModel.fetchTags();
      if (wasActive) {
        widget.onTagTap('all');
      }
    } catch (e) {
      if (!mounted) return;
      ToastHelper.showErrorText(
        context,
        l10n.tagManagementDeleteFailed('$e'),
      );
    }
  }

  bool _openingFriend = false;

  Future<void> _openFriend() async {
    if (_openingFriend) return;
    final vm = widget.personaAvatarViewModel;
    var character = vm.character;
    if (character == null) {
      _openingFriend = true;
      try {
        await vm.ensureLoaded();
        if (vm.character == null) {
          await vm.refresh();
        }
        character = vm.character;
      } finally {
        _openingFriend = false;
      }
    }
    if (!mounted) return;
    if (character == null) {
      ToastHelper.showInfo(context, UserStorage.l10n.loadFailed);
      return;
    }
    widget.onFriendTap(character);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final panelWidth = screenWidth * 0.8;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onClose();
      },
      child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppDurations.ms200,
      curve: Curves.easeOutCubic,
      builder: (context, t, _) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: (_) => _closeSwipeDx = 0,
          onHorizontalDragUpdate: (details) => _closeSwipeDx += details.delta.dx,
          onHorizontalDragEnd: (_) {
            final dx = _closeSwipeDx;
            _closeSwipeDx = 0;
            if (dx < -AppSpacing.s48) widget.onClose();
          },
          child: Stack(
          key: const Key('timeline_side_panel'),
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: t,
                child: GestureDetector(
                  key: const Key('timeline_side_panel_barrier'),
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onClose,
                  child: ColoredBox(
                    color: AppColors.textPrimary.withValues(alpha: 0.28),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              width: panelWidth,
              child: Transform.translate(
                offset: Offset(-(1 - t) * panelWidth, 0),
                child: Material(
                  color: AppColors.cardBackground,
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(AppRadius.s24),
                      bottomRight: Radius.circular(AppRadius.s24),
                    ),
                    child: SafeArea(
                      right: false,
                      child: ListenableBuilder(
                        listenable: Listenable.merge([
                          widget.viewModel,
                          widget.personaAvatarViewModel,
                        ]),
                        builder: (context, _) {
                          final vm = widget.viewModel;
                          return ListView(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.s8,
                              AppSpacing.s24,
                              AppSpacing.s8,
                              AppSpacing.s24,
                            ),
                            children: [
                              _PanelEntry(
                                key: const Key(
                                  'timeline_side_panel_all_cards',
                                ),
                                icon: Icons.style_outlined,
                                label: l10n.sidePanelAllCards,
                                selected: vm.activeFilter == 'all' &&
                                    vm.selectedDate == null &&
                                    !vm.isSearching,
                                onTap: () => widget.onTagTap('all'),
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              _PanelEntry(
                                key: const Key('timeline_side_panel_insight'),
                                icon: Icons.auto_awesome_outlined,
                                label: l10n.insights,
                                selected: false,
                                onTap: widget.onInsightTap,
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              _PanelEntry(
                                key: const Key(
                                  'timeline_side_panel_tags_toggle',
                                ),
                                icon: Icons.sell_outlined,
                                label: l10n.tagsLabel,
                                selected: false,
                                trailing: AnimatedRotation(
                                  turns: _tagsExpanded ? 0.5 : 0,
                                  duration: AppDurations.ms200,
                                  child: Icon(
                                    Icons.expand_more_rounded,
                                    size: AppControlSizes.s21,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                onTap: () => setState(
                                  () => _tagsExpanded = !_tagsExpanded,
                                ),
                              ),
                              if (_tagsExpanded)
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: AppSpacing.s20,
                                    end: AppSpacing.s4,
                                  ),
                                  child: Column(
                                    children: [
                                      for (final tag in vm.tags)
                                        _TagRow(
                                          key: Key(
                                            'timeline_side_panel_tag_${tag.name}',
                                          ),
                                          label: displayTagName(tag.name),
                                          selected: vm.activeFilter == tag.name,
                                          onTap: () =>
                                              widget.onTagTap(tag.name),
                                          onRename: () => _renameTag(tag.name),
                                          onDelete: () => _deleteTag(tag.name),
                                        ),
                                      if (vm.tags.isEmpty)
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: AppSpacing.s8,
                                          ),
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              l10n.tagListEmpty,
                                              style: AppTextStyles.size13
                                                  .copyWith(
                                                color:
                                                    AppColors.textTertiary,
                                              ),
                                            ),
                                          ),
                                        ),
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: AppSurface(
                                          key: const Key(
                                            'timeline_side_panel_add_tag',
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.s8,
                                            vertical: AppSpacing.s10,
                                          ),
                                          color: Colors.transparent,
                                          onTap: _addTag,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.add_rounded,
                                                size: AppControlSizes.s18,
                                                color: AppColors.primary,
                                              ),
                                              const SizedBox(
                                                width: AppSpacing.s6,
                                              ),
                                              Text(
                                                l10n.sidePanelAddTag,
                                                style: AppTextStyles.size14
                                                    .copyWith(
                                                  color: AppColors.primary,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: AppSpacing.s4),
                              _PanelEntry(
                                key: const Key('timeline_side_panel_calendar'),
                                icon: Icons.calendar_month_outlined,
                                label: l10n.calendar,
                                selected: false,
                                onTap: widget.onCalendarTap,
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              _PanelEntry(
                                key: const Key('timeline_side_panel_friend'),
                                leading: _FriendAvatar(
                                  viewModel: widget.personaAvatarViewModel,
                                  onTap: _openFriend,
                                ),
                                icon: Icons.chat_bubble_outline_rounded,
                                label: l10n.sidePanelFriend,
                                selected: false,
                                onTap: _openFriend,
                              ),
                              const SizedBox(height: AppSpacing.s8),
                              Divider(
                                height: AppSpacing.s16,
                                color:
                                    AppColors.border.withValues(alpha: 0.6),
                              ),
                              const SizedBox(height: AppSpacing.s8),
                              _PanelEntry(
                                key: const Key(
                                  'timeline_side_panel_summary',
                                ),
                                icon: Icons.summarize_outlined,
                                label: l10n.bottomNavSummary,
                                selected: false,
                                onTap: widget.onSummaryTap,
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              _PanelEntry(
                                key: const Key(
                                  'timeline_side_panel_reminders',
                                ),
                                icon: Icons.notifications_active_outlined,
                                label: l10n.reminders,
                                selected: false,
                                onTap: widget.onRemindersTap,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          ),
        );
      },
      ),
    );
  }
}

class _PanelEntry extends StatelessWidget {
  const _PanelEntry({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
    this.trailing,
  });

  final IconData icon;
  final Widget? leading;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return AppSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s12,
      ),
      radius: AppRadius.mdAll,
      color: selected ? AppColors.iconBgLight : Colors.transparent,
      onTap: onTap,
      child: Row(
        children: [
          if (leading != null)
            leading!
          else
            Icon(icon, size: AppControlSizes.s21, color: color),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.size15.copyWith(
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Companion avatar shown in the side panel "Your Friend" entry. Falls back to
/// a placeholder icon until the character summary finishes loading.
class _FriendAvatar extends StatelessWidget {
  const _FriendAvatar({required this.viewModel, required this.onTap});

  final PersonaAvatarViewModel viewModel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.character == null) {
          return Container(
            width: AppSpacing.s36,
            height: AppSpacing.s36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.iconBgLight,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.chat_bubble_outline_rounded,
              size: AppControlSizes.s18,
              color: AppColors.textSecondary,
            ),
          );
        }
        return SizedBox(
          width: AppSpacing.s36,
          height: AppSpacing.s36,
          child: PersonaAvatarButton(
            viewModel: viewModel,
            onTap: (_) => onTap(),
          ),
        );
      },
    );
  }
}

class _TagRow extends StatelessWidget {
  const _TagRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.onRename,
    this.onDelete,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onRename;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return AppSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s6,
      ),
      radius: AppRadius.smAll,
      color: selected ? AppColors.iconBgLight : Colors.transparent,
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.size14.copyWith(
                color: selected ? AppColors.primary : AppColors.textPrimary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          if (onRename != null)
            IconButton(
              key: ValueKey('timeline_side_panel_tag_edit_$label'),
              tooltip: l10n.tagRenameTitle,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(
                width: AppSpacing.s36,
                height: AppSpacing.s36,
              ),
              icon: Icon(
                Icons.edit_outlined,
                size: AppControlSizes.s18,
                color: AppColors.textTertiary,
              ),
              onPressed: onRename,
            ),
          if (onDelete != null)
            IconButton(
              key: ValueKey('timeline_side_panel_tag_delete_$label'),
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
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}

class _TagNameDialog extends StatefulWidget {
  const _TagNameDialog({
    required this.title,
    required this.hint,
    required this.initial,
  });

  final String title;
  final String hint;
  final String initial;

  @override
  State<_TagNameDialog> createState() => _TagNameDialogState();
}

class _TagNameDialogState extends State<_TagNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const Key('tag_name_dialog_field'),
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(hintText: widget.hint),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        AppButton(
          label: l10n.cancel,
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.pop(context),
        ),
        AppButton(
          key: const Key('tag_name_dialog_save'),
          label: l10n.save,
          onPressed: () => Navigator.pop(context, _controller.text),
        ),
      ],
    );
  }
}
