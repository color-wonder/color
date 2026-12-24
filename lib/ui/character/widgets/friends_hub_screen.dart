import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:color/domain/models/character_message.dart';
import 'package:color/domain/models/character_model.dart';
import 'package:color/domain/models/persona_chat.dart';
import 'package:color/routing/routes.dart';
import 'package:color/ui/character/view_models/friends_hub_viewmodel.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/widgets/app_feedback.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/core/widgets/app_time_picker.dart';
import 'package:color/ui/core/widgets/character_avatar.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';

/// WeChat-style friends center with Chats and Contacts tabs, supporting
/// pin-to-top, mute (do-not-disturb), and clear chat history.
class FriendsHubScreen extends StatefulWidget {
  const FriendsHubScreen({
    super.key,
    required this.viewModel,
  });

  final FriendsHubViewModel viewModel;

  @override
  State<FriendsHubScreen> createState() => _FriendsHubScreenState();
}

class _FriendsHubScreenState extends State<FriendsHubScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _tabIndex = 0;
  bool _isSearching = false;

  FriendsHubViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    unawaited(_vm.load());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _vm.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _vm.setSearchQuery('');
      }
    });
  }

  Future<void> _openChat(CharacterModel character) async {
    await context.push('${AppRoutes.personaChat}/${character.id}');
    if (mounted) {
      unawaited(_vm.refresh());
    }
  }

  Future<void> _openManageCharacters() async {
    await context.push(AppRoutes.characterConfig);
    if (mounted) {
      unawaited(_vm.refresh());
    }
  }

  Future<void> _openCharacterEdit(CharacterModel character) async {
    await context.push(AppRoutes.characterEdit, extra: character);
    if (mounted) {
      unawaited(_vm.refresh());
    }
  }

  Future<void> _showConversationActions(
    FriendConversationSummary summary,
  ) async {
    final l10n = UserStorage.l10n;
    final character = summary.character;
    final action = await showAppSheet<String>(
      context: context,
      isScrollControlled: false,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.s12),
          ListTile(
            key: const Key('friends_action_pin'),
            leading: Icon(
              character.pinned ? Icons.push_pin : Icons.push_pin_outlined,
              size: AppControlSizes.iconMd,
              color: AppColors.textSecondary,
            ),
            title: Text(
              character.pinned ? l10n.friendsUnpinChat : l10n.friendsPinChat,
              style: AppTextStyles.size15
                  .copyWith(color: AppColors.textPrimary),
            ),
            onTap: () => Navigator.pop(sheetContext, 'pin'),
          ),
          ListTile(
            key: const Key('friends_action_mute'),
            leading: Icon(
              character.muted
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
              size: AppControlSizes.iconMd,
              color: AppColors.textSecondary,
            ),
            title: Text(
              character.muted ? l10n.friendsUnmuteChat : l10n.friendsMuteChat,
              style: AppTextStyles.size15
                  .copyWith(color: AppColors.textPrimary),
            ),
            onTap: () => Navigator.pop(sheetContext, 'mute'),
          ),
          ListTile(
            key: const Key('friends_action_clear'),
            leading: Icon(
              Icons.delete_outline_rounded,
              size: AppControlSizes.iconMd,
              color: AppColors.danger,
            ),
            title: Text(
              l10n.friendsClearChat,
              style: AppTextStyles.size15.copyWith(color: AppColors.danger),
            ),
            onTap: () => Navigator.pop(sheetContext, 'clear'),
          ),
          const SizedBox(height: AppSpacing.s12),
        ],
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'pin':
        await _vm.togglePinned(character);
      case 'mute':
        await _vm.toggleMuted(character);
      case 'clear':
        final confirmed = await showAppConfirmDialog(
          context,
          title: l10n.friendsClearChatConfirmTitle,
          message: l10n.friendsClearChatConfirmBody,
          confirmLabel: l10n.friendsClearChat,
          cancelLabel: l10n.cancel,
          destructive: true,
        );
        if (confirmed == true && mounted) {
          final cleared = await _vm.clearChat(character.id);
          if (cleared && mounted) {
            ToastHelper.showSuccess(context, l10n.friendsChatCleared);
          }
        }
    }
  }

  String _formatTimestamp(DateTime? timestamp) {
    if (timestamp == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDay = DateTime(timestamp.year, timestamp.month, timestamp.day);
    if (msgDay == today) {
      return formatAppTime24(TimeOfDay.fromDateTime(timestamp));
    }
    if (msgDay.year == now.year) {
      return '${timestamp.month}/${timestamp.day}';
    }
    return '${timestamp.year}/${timestamp.month}/${timestamp.day}';
  }

  String _previewFor(FriendConversationSummary summary) {
    final l10n = UserStorage.l10n;
    final msg = summary.lastMessage;
    if (msg == null) {
      final first = summary.character.firstMessage?.trim();
      if (first != null && first.isNotEmpty) return first;
      return l10n.friendsNoMessagesYet;
    }
    if (msg.messageType == PersonaChatMessageTypes.image) {
      return l10n.friendsImageMessagePreview;
    }
    return msg.content.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final title = _tabIndex == 0
            ? l10n.friendsTabChats
            : l10n.friendsTabContacts;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: AppControlSizes.iconSm,
                color: AppColors.textPrimary,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: _isSearching
                ? TextField(
                    key: const Key('friends_search_input'),
                    controller: _searchController,
                    autofocus: true,
                    onChanged: _vm.setSearchQuery,
                    style: AppTextStyles.size15
                        .copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: l10n.friendsSearchHint,
                      hintStyle: AppTextStyles.size14
                          .copyWith(color: AppColors.textTertiary),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  )
                : Text(
                    title,
                    style: AppTextStyles.size17.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
            actions: [
              IconButton(
                key: const Key('friends_search_button'),
                icon: Icon(
                  _isSearching ? Icons.close_rounded : Icons.search_rounded,
                  size: AppControlSizes.iconMd,
                  color: AppColors.textPrimary,
                ),
                tooltip: l10n.personaChatSearch,
                onPressed: _toggleSearch,
              ),
              IconButton(
                key: const Key('friends_manage_button'),
                icon: Icon(
                  Icons.person_add_alt_1_outlined,
                  size: AppControlSizes.iconMd,
                  color: AppColors.textPrimary,
                ),
                tooltip: l10n.personaChatManageCharacters,
                onPressed: _openManageCharacters,
              ),
            ],
          ),
          body: _vm.isLoading
              ? const Center(child: AppLoading())
              : _tabIndex == 0
                  ? _buildChatsTab()
                  : _buildContactsTab(),
          bottomNavigationBar: _buildBottomTabs(),
        );
      },
    );
  }

  Widget _buildChatsTab() {
    final l10n = UserStorage.l10n;
    final items = _vm.filteredConversations;
    if (items.isEmpty) {
      return AppEmptyState(
        icon: Icons.chat_bubble_outline_rounded,
        message: l10n.friendsNoMessagesYet,
      );
    }
    return ListView.separated(
      key: const Key('friends_chats_list'),
      itemCount: items.length,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        indent: AppSpacing.s72,
        color: AppColors.border,
      ),
      itemBuilder: (context, index) {
        final summary = items[index];
        return _ConversationRow(
          key: ValueKey('friend_chat_row_${summary.character.id}'),
          summary: summary,
          previewText: _previewFor(summary),
          timeText: _formatTimestamp(summary.lastMessage?.timestamp),
          onTap: () => _openChat(summary.character),
          onLongPress: () => _showConversationActions(summary),
        );
      },
    );
  }

  Widget _buildContactsTab() {
    final l10n = UserStorage.l10n;
    final enabled = _vm.enabledContacts;
    final disabled = _vm.disabledContacts;

    return ListView(
      key: const Key('friends_contacts_list'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.s6,
          ),
          child: AppSurface(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.s12,
            ),
            color: AppColors.cardBackground,
            radius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
            child: InkWell(
              key: const Key('friends_contacts_manage_entry'),
              onTap: _openManageCharacters,
              child: Row(
                children: [
                  AppSurface(
                    width: AppControlSizes.s36,
                    height: AppControlSizes.s36,
                    padding: EdgeInsets.zero,
                    color: AppColors.iconBgLight,
                    radius: BorderRadius.circular(AppRadius.sm),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.group_add_outlined,
                      size: AppControlSizes.iconSm,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Text(
                      l10n.personaChatManageCharacters,
                      style: AppTextStyles.size15.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: AppControlSizes.iconMd,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
            ),
          ),
        ),
        for (final character in enabled)
          _ContactRow(
            key: ValueKey('friend_contact_row_${character.id}'),
            character: character,
            primaryBadgeText: l10n.friendsPrimaryBadge,
            onTap: () => _openChat(character),
            onLongPress: () => _openCharacterEdit(character),
          ),
        if (disabled.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.s6,
            ),
            child: Text(
              l10n.friendsDisabledSection,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textTertiary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          for (final character in disabled)
            Opacity(
              opacity: 0.6,
              child: _ContactRow(
                key: ValueKey('friend_contact_disabled_${character.id}'),
                character: character,
                primaryBadgeText: l10n.friendsPrimaryBadge,
                onTap: () => _openCharacterEdit(character),
                onLongPress: () => _openCharacterEdit(character),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildBottomTabs() {
    final l10n = UserStorage.l10n;
    final unread = _vm.totalUnreadCount;
    return AppSurface(
      padding: EdgeInsets.zero,
      color: AppColors.cardBackground,
      radius: BorderRadius.zero,
      border: Border(top: BorderSide(color: AppColors.border)),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSpacing.s56,
          child: Row(
            children: [
              Expanded(
                child: _HubTabItem(
                  key: const Key('friends_tab_chats'),
                  selected: _tabIndex == 0,
                  icon: Icons.chat_bubble_outline_rounded,
                  selectedIcon: Icons.chat_bubble_rounded,
                  label: l10n.friendsTabChats,
                  badgeCount: unread,
                  onTap: () => setState(() => _tabIndex = 0),
                ),
              ),
              Expanded(
                child: _HubTabItem(
                  key: const Key('friends_tab_contacts'),
                  selected: _tabIndex == 1,
                  icon: Icons.contacts_outlined,
                  selectedIcon: Icons.contacts_rounded,
                  label: l10n.friendsTabContacts,
                  badgeCount: 0,
                  onTap: () => setState(() => _tabIndex = 1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConversationRow extends StatelessWidget {
  const _ConversationRow({
    super.key,
    required this.summary,
    required this.previewText,
    required this.timeText,
    required this.onTap,
    required this.onLongPress,
  });

  final FriendConversationSummary summary;
  final String previewText;
  final String timeText;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final character = summary.character;
    final hasUnread = summary.unreadCount > 0;
    return Material(
      color: character.pinned ? AppColors.surfaceMuted : AppColors.background,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.s12,
          ),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CharacterAvatar(
                    avatar: character.avatar,
                    name: character.name,
                    size: AppControlSizes.s48,
                    backgroundColor: AppColors.avatarPaperBg,
                  ),
                  if (hasUnread && !character.muted)
                    Positioned(
                      top: -AppSpacing.s4,
                      right: -AppSpacing.s4,
                      child: AppSurface(
                        constraints: const BoxConstraints(
                          minWidth: AppSpacing.s18,
                          minHeight: AppSpacing.s18,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s4,
                        ),
                        color: AppColors.danger,
                        radius: BorderRadius.circular(AppRadius.pill),
                        alignment: Alignment.center,
                        child: Text(
                          summary.unreadCount > 99
                              ? '99+'
                              : '${summary.unreadCount}',
                          style: AppTextStyles.size10.copyWith(
                            color: AppColors.onDanger,
                            fontWeight: FontWeight.w600,
                            height: 1,
                          ),
                        ),
                      ),
                    )
                  else if (hasUnread && character.muted)
                    Positioned(
                      top: -AppSpacing.s2,
                      right: -AppSpacing.s2,
                      child: AppSurface(
                        width: AppSpacing.s10,
                        height: AppSpacing.s10,
                        padding: EdgeInsets.zero,
                        color: AppColors.danger,
                        radius: BorderRadius.circular(AppRadius.pill),
                        child: const SizedBox.shrink(),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  character.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.size16.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (character.pinned) ...[
                                const SizedBox(width: AppSpacing.s4),
                                Icon(
                                  Icons.push_pin_rounded,
                                  size: AppControlSizes.s14,
                                  color: AppColors.textTertiary,
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (timeText.isNotEmpty) ...[
                          const SizedBox(width: AppSpacing.s8),
                          Text(
                            timeText,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            previewText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.size13.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        if (character.muted) ...[
                          const SizedBox(width: AppSpacing.s6),
                          Icon(
                            Icons.notifications_off_outlined,
                            size: AppControlSizes.s14,
                            color: AppColors.textTertiary,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    super.key,
    required this.character,
    required this.primaryBadgeText,
    required this.onTap,
    required this.onLongPress,
  });

  final CharacterModel character;
  final String primaryBadgeText;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.s10,
        ),
        child: Row(
          children: [
            CharacterAvatar(
              avatar: character.avatar,
              name: character.name,
              size: AppControlSizes.s40,
              backgroundColor: AppColors.avatarPaperBg,
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          character.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.size15.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (character.isPrimaryCompanion) ...[
                        const SizedBox(width: AppSpacing.s6),
                        AppSurface(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s6,
                            vertical: AppSpacing.s2,
                          ),
                          color: AppColors.iconBgLight,
                          radius: BorderRadius.circular(AppRadius.xs),
                          child: Text(
                            primaryBadgeText,
                            style: AppTextStyles.size10.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (character.tags.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      character.tags.take(3).join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (character.muted)
              Icon(
                Icons.notifications_off_outlined,
                size: AppControlSizes.iconSm,
                color: AppColors.textTertiary,
              ),
          ],
        ),
      ),
    );
  }
}

class _HubTabItem extends StatelessWidget {
  const _HubTabItem({
    super.key,
    required this.selected,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.badgeCount,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.tabActive : AppColors.tabInactive;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                selected ? selectedIcon : icon,
                size: AppControlSizes.iconMd,
                color: color,
              ),
              if (badgeCount > 0)
                Positioned(
                  top: -AppSpacing.s4,
                  right: -AppSpacing.s8,
                  child: AppSurface(
                    constraints: const BoxConstraints(
                      minWidth: AppSpacing.s16,
                      minHeight: AppSpacing.s16,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s4,
                    ),
                    color: AppColors.danger,
                    radius: BorderRadius.circular(AppRadius.pill),
                    alignment: Alignment.center,
                    child: Text(
                      badgeCount > 99 ? '99+' : '$badgeCount',
                      style: AppTextStyles.size10.copyWith(
                        color: AppColors.onDanger,
                        fontWeight: FontWeight.w600,
                        height: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.size11.copyWith(
              color: color,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
