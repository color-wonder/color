import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/routing/routes.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:color/data/services/avatar_media_service.dart';
import 'package:color/domain/models/character_model.dart';
import 'package:color/domain/models/character_message.dart';
import 'package:color/domain/models/character_emoji.dart';
import 'package:color/domain/models/default_character_visuals.dart';
import 'package:color/domain/models/persona_chat.dart';
import 'package:color/ui/character/view_models/persona_chat_viewmodel.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/ui/core/widgets/character_avatar.dart';
import 'package:color/ui/core/widgets/local_image.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/utils/chat_time_divider.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/local_file_utils.dart';

/// Soft personality-tinted ambient glow colors resolved from the active skin.
(Color, Color) _atmosphereAccentPair(String? characterId) {
  return switch (characterId) {
    DefaultCharacterVisuals.mentorId => (AppColors.warmAmber, AppColors.primary),
    DefaultCharacterVisuals.auntieId =>
      (AppColors.terracotta, AppColors.warmAmber),
    DefaultCharacterVisuals.moonlightId =>
      (AppColors.mineralBlue, AppColors.accentPurple),
    DefaultCharacterVisuals.bestieId =>
      (AppColors.accentCyan, AppColors.warmAmber),
    DefaultCharacterVisuals.counselorId =>
      (AppColors.accentGreen, AppColors.accentTeal),
    _ => (AppColors.primary, AppColors.warmAmber),
  };
}

/// 1-on-1 chat screen with an AI companion character.
class PersonaChatScreen extends StatefulWidget {
  final PersonaChatViewModel viewModel;
  const PersonaChatScreen({super.key, required this.viewModel});

  @override
  State<PersonaChatScreen> createState() => _PersonaChatScreenState();
}

class _PersonaChatScreenState extends State<PersonaChatScreen> {
  final _textController = TextEditingController();
  final _inputFocusNode = FocusNode();
  final _scrollController = ScrollController();
  String? _lastObservedCharacterId;
  int? _lastNewestMessageId;
  String? _lastPresentedError;
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  bool _isSearching = false;
  String _searchQuery = '';
  PersonaChatMessageModel? _quotedMessage;

  PersonaChatViewModel get _viewModel => widget.viewModel;
  String get _currentCharacterId => _viewModel.currentCharacterId;
  CharacterModel? get _character => _viewModel.character;
  String? get _userId => _viewModel.userId;
  String? get _userAvatar => _viewModel.userAvatar;
  List<PersonaChatMessageModel> get _messages => _viewModel.messages;
  bool get _isLoading => _viewModel.isLoading;
  bool get _isReplying => _viewModel.isReplying;
  bool get _hasMoreHistory => _viewModel.hasMoreHistory;
  bool get _isLoadingMore => _viewModel.isLoadingMore;

  MarkdownStyleSheet _buildMarkdownStyle() {
    return MarkdownStyleSheet(
      p: AppTextStyles.size15
          .copyWith(height: 1.65, color: AppColors.textPrimary),
      strong: AppTextStyles.weightBold.copyWith(color: AppColors.textPrimary),
      em: AppTextStyles.plain.copyWith(
        fontStyle: FontStyle.italic,
        color: AppColors.textPrimary,
      ),
      listBullet: AppTextStyles.plain.copyWith(color: AppColors.primary),
      code: AppTextStyles.size13.copyWith(
        color: AppColors.textPrimary,
        backgroundColor: AppColors.surfaceMuted,
        fontFamily: 'monospace',
      ),
      codeblockDecoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.s8),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_onViewModelChanged);
    unawaited(_viewModel.init());
    _scrollController.addListener(_onScroll);
  }

  void _onViewModelChanged() {
    if (!mounted) return;
    final newestMessageId = _messages.firstOrNull?.id;
    final shouldScroll = shouldAutoScrollPersonaChat(
      previousCharacterId: _lastObservedCharacterId,
      currentCharacterId: _currentCharacterId,
      previousNewestMessageId: _lastNewestMessageId,
      currentNewestMessageId: newestMessageId,
    );
    _lastObservedCharacterId = _currentCharacterId;
    _lastNewestMessageId = newestMessageId;
    if (shouldScroll) {
      _scrollToBottom();
    }
    final error = _viewModel.errorMessage;
    if (error != null && error != _lastPresentedError) {
      _lastPresentedError = error;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      });
    }
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    _viewModel.dispose();
    _scrollController.removeListener(_onScroll);
    _textController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _inputFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Triggered when user scrolls toward the top (older messages).
  /// Since the list is reversed, maxScrollExtent = oldest direction.
  void _onScroll() {
    if (!_hasMoreHistory || _isLoadingMore) return;
    final pos = _scrollController.position;
    // Trigger load when within 20% of the top (maxScrollExtent in reversed list)
    if (pos.pixels >= pos.maxScrollExtent * 0.8) {
      _loadMoreHistory();
    }
  }

  /// Loads the next page of older messages and prepends them to the list.
  Future<void> _loadMoreHistory() async {
    await _viewModel.loadMoreHistory();
  }

  Future<void> _sendMessage() async {
    final raw = _textController.text.trim();
    if (raw.isEmpty) return;

    final quoted = _quotedMessage;
    final text = quoted == null ? raw : '\u300c${_quoteSnippet(quoted)}\u300d\n$raw';
    _textController.clear();
    if (quoted != null) {
      setState(() => _quotedMessage = null);
    }
    final sent = await _viewModel.sendMessage(text);
    if (!sent && mounted && _textController.text.isEmpty) {
      _textController.text = raw;
      _textController.selection = TextSelection.collapsed(offset: raw.length);
      if (quoted != null) {
        setState(() => _quotedMessage = quoted);
      }
    }
  }

  Future<void> _sendImage() async {
    final l10n = UserStorage.l10n;
    XFile? picked;
    try {
      picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
    } catch (_) {
      picked = null;
    }
    if (!mounted) return;
    if (picked == null) return;
    final sent = await _viewModel.sendImage(picked.path);
    if (!sent && mounted && _viewModel.errorMessage == null) {
      ToastHelper.showError(context, l10n.personaChatImageFailed);
    }
  }

  String _quoteSnippet(PersonaChatMessageModel message) {
    if (message.messageType == PersonaChatMessageTypes.image) {
      return UserStorage.l10n.personaChatSendImage;
    }
    return message.content;
  }

  List<PersonaChatMessageModel> _visibleMessages() {
    final query = _searchQuery.trim().toLowerCase();
    if (!_isSearching || query.isEmpty) return _messages;
    return _messages
        .where((message) =>
            message.messageType != PersonaChatMessageTypes.image &&
            message.content.toLowerCase().contains(query))
        .toList(growable: false);
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchQuery = '';
        _searchController.clear();
      }
    });
    if (_isSearching) {
      _inputFocusNode.unfocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _isSearching) {
          _searchFocusNode.requestFocus();
        }
      });
    } else {
      _searchFocusNode.unfocus();
      _inputFocusNode.unfocus();
    }
  }

  Future<void> _showMessageActions(PersonaChatMessageModel message) async {
    final l10n = UserStorage.l10n;
    final isImage = message.messageType == PersonaChatMessageTypes.image;
    final action = await showAppSheet<String>(
      context: context,
      isScrollControlled: false,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.s12),
          if (!isImage)
            ListTile(
              key: const Key('persona_action_copy'),
              leading: Icon(
                Icons.copy_rounded,
                size: AppControlSizes.iconMd,
                color: AppColors.textSecondary,
              ),
              title: Text(
                l10n.personaChatCopy,
                style: AppTextStyles.size15
                    .copyWith(color: AppColors.textPrimary),
              ),
              onTap: () => Navigator.pop(sheetContext, 'copy'),
            ),
          ListTile(
            key: const Key('persona_action_quote'),
            leading: Icon(
              Icons.format_quote_rounded,
              size: AppControlSizes.iconMd,
              color: AppColors.textSecondary,
            ),
            title: Text(
              l10n.personaChatQuote,
              style: AppTextStyles.size15
                  .copyWith(color: AppColors.textPrimary),
            ),
            onTap: () => Navigator.pop(sheetContext, 'quote'),
          ),
          const SizedBox(height: AppSpacing.s12),
        ],
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'copy') {
      await Clipboard.setData(ClipboardData(text: message.content));
      if (mounted) {
        ToastHelper.showSuccess(context, l10n.personaChatCopied);
      }
    } else if (action == 'quote') {
      setState(() => _quotedMessage = message);
      _inputFocusNode.requestFocus();
    }
  }

  Future<void> _showMoreMenu() async {
    final l10n = UserStorage.l10n;
    final current = _character;
    final action = await showAppSheet<String>(
      context: context,
      isScrollControlled: false,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.s12),
          ListTile(
            key: const Key('persona_menu_character_settings'),
            leading: Icon(
              Icons.tune_rounded,
              size: AppControlSizes.iconMd,
              color: AppColors.textSecondary,
            ),
            title: Text(
              l10n.personaChatCharacterSettings,
              style: AppTextStyles.size15
                  .copyWith(color: AppColors.textPrimary),
            ),
            onTap: () => Navigator.pop(sheetContext, 'settings'),
          ),
          ListTile(
            key: const Key('persona_menu_manage_characters'),
            leading: Icon(
              Icons.people_alt_outlined,
              size: AppControlSizes.iconMd,
              color: AppColors.textSecondary,
            ),
            title: Text(
              l10n.personaChatManageCharacters,
              style: AppTextStyles.size15
                  .copyWith(color: AppColors.textPrimary),
            ),
            onTap: () => Navigator.pop(sheetContext, 'manage'),
          ),
          ListTile(
            key: const Key('persona_menu_search'),
            leading: Icon(
              Icons.search_rounded,
              size: AppControlSizes.iconMd,
              color: AppColors.textSecondary,
            ),
            title: Text(
              l10n.personaChatSearch,
              style: AppTextStyles.size15
                  .copyWith(color: AppColors.textPrimary),
            ),
            onTap: () => Navigator.pop(sheetContext, 'search'),
          ),
          if (current != null) ...[
            ListTile(
              key: const Key('persona_menu_pin'),
              leading: Icon(
                current.pinned ? Icons.push_pin : Icons.push_pin_outlined,
                size: AppControlSizes.iconMd,
                color: AppColors.textSecondary,
              ),
              title: Text(
                current.pinned ? l10n.friendsUnpinChat : l10n.friendsPinChat,
                style: AppTextStyles.size15
                    .copyWith(color: AppColors.textPrimary),
              ),
              onTap: () => Navigator.pop(sheetContext, 'pin'),
            ),
            ListTile(
              key: const Key('persona_menu_mute'),
              leading: Icon(
                current.muted
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
                size: AppControlSizes.iconMd,
                color: AppColors.textSecondary,
              ),
              title: Text(
                current.muted ? l10n.friendsUnmuteChat : l10n.friendsMuteChat,
                style: AppTextStyles.size15
                    .copyWith(color: AppColors.textPrimary),
              ),
              onTap: () => Navigator.pop(sheetContext, 'mute'),
            ),
            ListTile(
              key: const Key('persona_menu_clear'),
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
          ],
          const SizedBox(height: AppSpacing.s12),
        ],
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'settings':
        final character = _character;
        if (character == null) return;
        await context.push(AppRoutes.characterEdit, extra: character);
        if (mounted) await _viewModel.refreshThread();
      case 'manage':
        await context.push(AppRoutes.characterConfig);
      case 'search':
        if (!_isSearching) _toggleSearch();
      case 'pin':
        await _viewModel.togglePinned();
      case 'mute':
        await _viewModel.toggleMuted();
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
          final cleared = await _viewModel.clearChatHistory();
          if (cleared && mounted) {
            ToastHelper.showSuccess(context, l10n.friendsChatCleared);
          }
        }
    }
  }

  void _closeChat() {
    _inputFocusNode.unfocus();
    Navigator.pop(context);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(AppDurations.ms16);
      if (!mounted) return;
      await markPersonaChatReadAfterOpen(
        hasScrollClients: _scrollController.hasClients,
        scrollToLatest: () => _scrollController.animateTo(
          _scrollController.position.minScrollExtent,
          duration: AppDurations.ms260,
          curve: Curves.easeOut,
        ),
        markRead: () async {
          if (mounted) {
            await _viewModel.markVisibleMessagesRead();
          }
        },
      );
    });
  }

  Future<void> _switchCharacter() async {
    final enabled = await _viewModel.loadEnabledCharacters();
    if (enabled.isEmpty || !mounted) return;

    final selected = await _CharacterSwitcherSheet.show(
      context,
      characters: enabled,
      currentId: _currentCharacterId,
    );

    if (selected != null && selected.id != _currentCharacterId && mounted) {
      await _viewModel.switchCharacter(selected.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _inputFocusNode.unfocus();
      },
      child: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Stack(
                    children: [
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: PersonaChatAtmosphereBackground(
                            character: _character,
                          ),
                        ),
                      ),
                      Column(
                        children: [
                          SizedBox(height: MediaQuery.of(context).padding.top),
                          _buildHeader(),
                          if (_isSearching && _searchQuery.trim().isNotEmpty)
                            _buildSearchStatus(),
                          Expanded(
                            child: PersonaChatKeyboardDismissRegion(
                              focusNode: _inputFocusNode,
                              child: _buildMessageList(),
                            ),
                          ),
                          _buildInputBar(),
                        ],
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    final hasCharacter = _character != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s14, AppSpacing.s8, AppSpacing.s14, AppSpacing.s10),
      child: Row(
        children: [
          GestureDetector(
            onTap: _closeChat,
            child: _FrostedCircleButton(
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.textPrimary,
                size: AppControlSizes.s17,
              ),
            ),
          ),
          if (hasCharacter) ...[
            const SizedBox(width: AppSpacing.s10),
            _buildHeaderLeading(),
            const SizedBox(width: AppSpacing.s8),
            GestureDetector(
              key: const Key('persona_search_button'),
              onTap: _toggleSearch,
              child: _FrostedCircleButton(
                child: Icon(
                  _isSearching
                      ? Icons.close_rounded
                      : Icons.search_rounded,
                  color: AppColors.textPrimary,
                  size: AppControlSizes.s19,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s6),
            GestureDetector(
              key: const Key('persona_more_button'),
              onTap: _showMoreMenu,
              child: _FrostedCircleButton(
                child: Icon(
                  Icons.more_horiz_rounded,
                  color: AppColors.textPrimary,
                  size: AppControlSizes.iconMd,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeaderLeading() {
    final character = _character;
    if (character == null) return const SizedBox.shrink();
    return Expanded(
      child: _isSearching
          ? _buildSearchField()
          : GestureDetector(
              onTap: _switchCharacter,
              child: AppSurface(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s6,
                  AppSpacing.s4,
                  AppSpacing.s12,
                  AppSpacing.s4,
                ),
                color: AppColors.cardBackground.withValues(
                  alpha: AppColors.isNight ? 0.80 : 0.86,
                ),
                radius: AppRadius.pillAll,
                border: Border.all(
                  color: AppColors.border.withValues(alpha: 0.85),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowLight,
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      padding: const EdgeInsets.all(AppSpacing.s1_5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          width: 1.2,
                        ),
                      ),
                      child: CharacterAvatar(
                        avatar: character.avatar,
                        name: character.name,
                        size: 37,
                        backgroundColor: AppColors.avatarPaperBg,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s10),
                    Expanded(
                      child: Text(
                        character.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.size16.copyWith(
                          height: 1.15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s4),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: AppControlSizes.s19,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSearchField() {
    final l10n = UserStorage.l10n;
    return AppSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s14,
        vertical: AppSpacing.s4,
      ),
      color: AppColors.cardBackground.withValues(
        alpha: AppColors.isNight ? 0.80 : 0.86,
      ),
      radius: AppRadius.pillAll,
      border: Border.all(color: AppColors.border.withValues(alpha: 0.85)),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            size: AppControlSizes.s18,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: TextField(
              key: const Key('persona_search_field'),
              controller: _searchController,
              focusNode: _searchFocusNode,
              style: AppTextStyles.size14.copyWith(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: l10n.personaChatSearchHint,
                hintStyle: AppTextStyles.size14
                    .copyWith(color: AppColors.textTertiary),
                isDense: true,
                border: InputBorder.none,
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          if (_searchQuery.isNotEmpty)
            GestureDetector(
              key: const Key('persona_search_clear'),
              onTap: () {
                _searchController.clear();
                setState(() => _searchQuery = '');
              },
              child: Icon(
                Icons.cancel_rounded,
                size: AppControlSizes.s18,
                color: AppColors.textTertiary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchStatus() {
    final count = _visibleMessages().length;
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.s4,
        left: AppSpacing.s16,
        right: AppSpacing.s16,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          UserStorage.l10n.personaChatSearchCount(count),
          key: const Key('persona_search_count'),
          style: AppTextStyles.size12.copyWith(color: AppColors.textSecondary),
        ),
      ),
    );
  }

  Widget _buildMessageList() {
    final showTypingIndicator = _isReplying;
    final extraItems = _isSearching ? 0 : (showTypingIndicator ? 1 : 0);
    // Extra item at the tail (top of reversed list) for load-more indicator
    final loadMoreItem = (_hasMoreHistory || _isLoadingMore) ? 1 : 0;
    final visible = _visibleMessages();
    final itemCount = visible.length + extraItems + loadMoreItem;

    if (_isSearching && visible.isEmpty) return _buildSearchEmptyState();
    if (_messages.isEmpty && extraItems == 0 && !_isSearching) {
      return _buildEmptyState();
    }

    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s10, AppSpacing.s8, AppSpacing.s12, AppSpacing.s10),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        // Typing indicator at the bottom (index 0 in reversed list).
        if (extraItems == 1 && index == 0) {
          return _buildTypingIndicator();
        }

        // Load-more indicator at the top (last index in reversed list)
        if (loadMoreItem == 1 && index == itemCount - 1) {
          return _buildLoadMoreIndicator();
        }

        final messageIndex = _messageIndexForListIndex(
          listIndex: index,
          extraItems: extraItems,
        );
        final msg = visible[messageIndex];
        final showDate = _shouldShowDateDivider(
          messageIndex,
          visible,
        );

        final Widget body;
        if (msg.messageType == PersonaChatMessageTypes.emoji) {
          body = _buildEmojiMessage(
            emoji: msg.content,
            isCharacter: msg.isFromCharacter,
          );
        } else if (msg.messageType == PersonaChatMessageTypes.action) {
          body = _buildActionMessage(text: msg.content);
        } else if (msg.messageType == PersonaChatMessageTypes.image) {
          body = _buildImageMessage(message: msg);
        } else {
          body = _buildBubble(
            text: msg.content,
            isCharacter: msg.isFromCharacter,
          );
        }

        return Column(
          children: [
            if (showDate) _buildDateDivider(msg.timestamp),
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onLongPress: () => _showMessageActions(msg),
              child: body,
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s32),
        child: Text(
          UserStorage.l10n.personaChatSearchEmpty,
          key: const Key('persona_search_empty'),
          textAlign: TextAlign.center,
          style: AppTextStyles.size14.copyWith(color: AppColors.textTertiary),
        ),
      ),
    );
  }

  Widget _buildImageMessage({required PersonaChatMessageModel message}) {
    final isCharacter = message.isFromCharacter;
    final absolutePath =
        FileSystemService.instance.toAbsolutePath(message.content);
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.s16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 200, maxHeight: 280),
        child: LocalImage(url: absolutePath, fit: BoxFit.cover),
      ),
    );
    final avatar = isCharacter
        ? SizedBox(
            width: AppSpacing.s46,
            child: Align(
              alignment: Alignment.topLeft,
              child: _FramedCharacterAvatar(
                avatar: _character?.avatar,
                name: _character?.name ?? '',
                size: 40,
              ),
            ),
          )
        : SizedBox(
            width: AppSpacing.s46,
            child: Align(
              alignment: Alignment.topRight,
              child: _UserAvatar(
                avatar: _userAvatar,
                name: _userId ?? '',
                size: 34,
              ),
            ),
          );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s18),
      child: Row(
        mainAxisAlignment: isCharacter
            ? MainAxisAlignment.start
            : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: isCharacter
            ? [
                avatar,
                const SizedBox(width: AppSpacing.s8),
                Flexible(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: image,
                  ),
                ),
                const SizedBox(width: AppSpacing.s54),
              ]
            : [
                const SizedBox(width: AppSpacing.s54),
                Flexible(
                  child: Align(
                    alignment: Alignment.topRight,
                    child: image,
                  ),
                ),
                avatar,
              ],
      ),
    );
  }

  int _messageIndexForListIndex({
    required int listIndex,
    required int extraItems,
  }) {
    return personaChatMessageIndexForReversedList(
      listIndex: listIndex,
      extraItems: extraItems,
    );
  }

  bool _shouldShowDateDivider(
    int messageIndex,
    List<PersonaChatMessageModel> messages,
  ) {
    // Always show timestamp for the oldest loaded message
    if (messageIndex == messages.length - 1) return true;
    // Show timestamp when gap between adjacent messages exceeds 10 minutes
    // (WeChat/WhatsApp convention)
    final current = messages[messageIndex].timestamp;
    final previous = messages[messageIndex + 1].timestamp;
    return current.difference(previous).inMinutes.abs() >= 10;
  }

  Widget _buildEmptyState() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s32, AppSpacing.s52, AppSpacing.s32, AppSpacing.s24),
      children: [
        Center(
          child: Column(
            children: [
              Container(
                width: 96,
                height: 96,
                padding: const EdgeInsets.all(AppSpacing.s2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.cardBackground.withValues(alpha: 0.9),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.28),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadowCard,
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: CharacterAvatar(
                  avatar: _character?.avatar,
                  name: _character?.name ?? '',
                  size: 92,
                  backgroundColor: AppColors.avatarPaperBg,
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              AppSurface(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s16,
                  vertical: AppSpacing.s8,
                ),
                color: AppColors.cardBackground.withValues(
                  alpha: AppColors.isNight ? 0.80 : 0.86,
                ),
                radius: AppRadius.pillAll,
                border: Border.all(
                  color: AppColors.border.withValues(alpha: 0.8),
                ),
                child: Text(
                  _character?.name ?? '',
                  style: AppTextStyles.size16.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateDivider(DateTime date) {
    final label = formatChatTimeDivider(date);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
      child: Center(
        child: AppSurface(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s12, vertical: AppSpacing.s6),
          color: AppColors.cardBackground
              .withValues(alpha: AppColors.isNight ? 0.78 : 0.86),
          radius: BorderRadius.circular(AppRadius.s18),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.75)),
          child: Text(
            label,
            style: AppTextStyles.size11
                .copyWith(color: AppColors.textSecondary),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadMoreIndicator() {
    if (_isLoadingMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s20),
        child: Center(
          child: SizedBox(
            width: AppSpacing.s20,
            height: AppSpacing.s20,
            child: CircularProgressIndicator(
              strokeWidth: 1.5,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }
    // Invisible sentinel — the scroll listener handles triggering the load.
    return const SizedBox(height: AppSpacing.s1);
  }

  /// Renders a narrative / action description message.
  /// No speech bubble — italic text centred with a subtle translucent backdrop
  /// so stage directions remain readable over illustrated chat backgrounds.
  Widget _buildActionMessage({required String text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.s10, horizontal: AppSpacing.s24),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 0.5,
              color: AppColors.border.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Flexible(
            flex: 0,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.68,
              ),
              child: AppSurface(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s12,
                  vertical: AppSpacing.s6,
                ),
                color: AppColors.cardBackground
                    .withValues(alpha: AppColors.isNight ? 0.72 : 0.82),
                radius: BorderRadius.circular(AppRadius.s12),
                border: Border.all(
                  color: AppColors.border.withValues(alpha: 0.55),
                ),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.size13_5.copyWith(
                    height: 1.55,
                    fontStyle: FontStyle.italic,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Container(
              height: 0.5,
              color: AppColors.border.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmojiMessage({
    required String emoji,
    required bool isCharacter,
  }) {
    final glyph = PersonaChatEmojiGlyph(emoji: emoji);
    if (isCharacter) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.s18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: AppSpacing.s46,
              child: Align(
                alignment: Alignment.topLeft,
                child: _FramedCharacterAvatar(
                  avatar: _character?.avatar,
                  name: _character?.name ?? '',
                  size: 40,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Flexible(child: glyph),
            const Spacer(),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          Flexible(child: glyph),
          const SizedBox(width: AppSpacing.s8),
          SizedBox(
            width: AppSpacing.s46,
            child: Align(
              alignment: Alignment.topRight,
              child: _UserAvatar(
                avatar: _userAvatar,
                name: _userId ?? '',
                size: 34,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBubble({
    required String text,
    required bool isCharacter,
  }) {
    if (isCharacter) {
      return _buildCharacterBubble(text: text);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: AppSpacing.s54),
          Flexible(
            child: Align(
              alignment: Alignment.topRight,
              child: AppSurface(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.68,
                ),
                padding: const EdgeInsets.fromLTRB(AppSpacing.s18,
                    AppSpacing.s12, AppSpacing.s18, AppSpacing.s12),
                color: AppColors.primary.withValues(alpha: 0.94),
                radius: const BorderRadius.only(
                  topLeft: Radius.circular(AppRadius.s18),
                  topRight: Radius.circular(AppRadius.s6),
                  bottomLeft: Radius.circular(AppRadius.s18),
                  bottomRight: Radius.circular(AppRadius.s18),
                ),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowCard,
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
                child: Text(
                  text,
                  style: AppTextStyles.size15
                      .copyWith(height: 1.55, color: AppColors.onPrimary),
                ),
              ),
            ),
          ),
          SizedBox(
            width: AppSpacing.s46,
            child: Align(
              alignment: Alignment.topRight,
              child: _UserAvatar(
                avatar: _userAvatar,
                name: _userId ?? '',
                size: 34,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCharacterBubble({
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: AppSpacing.s46,
            child: Align(
              alignment: Alignment.topLeft,
              child: _FramedCharacterAvatar(
                avatar: _character?.avatar,
                name: _character?.name ?? '',
                size: 40,
              ),
            ),
          ),
          Flexible(
            child: Align(
              alignment: Alignment.topLeft,
              child: _CharacterMessageFrame(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: MarkdownBody(
                        data: text,
                        softLineBreak: true,
                        styleSheet: _buildMarkdownStyle(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s54),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: AppSpacing.s46,
            child: Align(
              alignment: Alignment.topLeft,
              child: _FramedCharacterAvatar(
                avatar: _character?.avatar,
                name: _character?.name ?? '',
                size: 40,
              ),
            ),
          ),
          AppSurface(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s18, vertical: AppSpacing.s13),
            color: AppColors.cardBackground
                .withValues(alpha: AppColors.isNight ? 0.88 : 0.94),
            radius: const BorderRadius.only(
              topLeft: Radius.circular(AppRadius.s6),
              topRight: Radius.circular(AppRadius.s12),
              bottomLeft: Radius.circular(AppRadius.s12),
              bottomRight: Radius.circular(AppRadius.s12),
            ),
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.85),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowCard,
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
            child: const _TypingDots(),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    final quoted = _quotedMessage;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (quoted != null) _buildQuoteBar(quoted),
        PersonaChatInputBar(
          controller: _textController,
          focusNode: _inputFocusNode,
          onSend: _sendMessage,
          onPickImage: _sendImage,
          hintText: UserStorage.l10n.personaChatInputHint,
        ),
      ],
    );
  }

  Widget _buildQuoteBar(PersonaChatMessageModel message) {
    final l10n = UserStorage.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s14,
        AppSpacing.s8,
        AppSpacing.s14,
        0,
      ),
      child: AppSurface(
        key: const Key('persona_quote_bar'),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s12,
          vertical: AppSpacing.s8,
        ),
        color: AppColors.surfaceMuted,
        radius: BorderRadius.circular(AppRadius.s12),
        border: Border.all(color: AppColors.border),
        child: Row(
          children: [
            Icon(
              Icons.format_quote_rounded,
              size: AppControlSizes.s18,
              color: AppColors.primary,
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: Text(
                '${l10n.personaChatQuote}: ${_quoteSnippet(message)}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.size13
                    .copyWith(color: AppColors.textSecondary),
              ),
            ),
            GestureDetector(
              key: const Key('persona_quote_clear'),
              onTap: () => setState(() => _quotedMessage = null),
              child: Icon(
                Icons.close_rounded,
                size: AppControlSizes.s18,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

@visibleForTesting
class PersonaChatKeyboardDismissRegion extends StatelessWidget {
  const PersonaChatKeyboardDismissRegion({
    super.key,
    required this.focusNode,
    required this.child,
  });

  final FocusNode focusNode;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: focusNode.unfocus,
      child: child,
    );
  }
}

@visibleForTesting
class PersonaChatEmojiGlyph extends StatelessWidget {
  const PersonaChatEmojiGlyph({super.key, required this.emoji});

  final String emoji;

  @override
  Widget build(BuildContext context) {
    final fluentEmoji = CharacterEmoji.fromGlyph(emoji);
    return Semantics(
      label: UserStorage.l10n.personaEmojiMessage(emoji),
      image: fluentEmoji != null,
      child: ExcludeSemantics(
        child: fluentEmoji == null
            ? Text(
                emoji,
                style: AppTextStyles.size32
                    .copyWith(height: 1.15, letterSpacing: 0),
              )
            : Image.asset(
                'assets/fluent_emoji/${fluentEmoji.assetFileName}',
                width: 36,
                height: 36,
                filterQuality: FilterQuality.high,
              ),
      ),
    );
  }
}

@visibleForTesting
int personaChatMessageIndexForReversedList({
  required int listIndex,
  required int extraItems,
}) {
  return listIndex - extraItems;
}

@visibleForTesting
bool shouldAutoScrollPersonaChat({
  required String? previousCharacterId,
  required String currentCharacterId,
  required int? previousNewestMessageId,
  required int? currentNewestMessageId,
}) {
  return previousCharacterId != currentCharacterId ||
      previousNewestMessageId != currentNewestMessageId;
}

@visibleForTesting
Future<void> markPersonaChatReadAfterOpen({
  required bool hasScrollClients,
  required Future<void> Function() scrollToLatest,
  required Future<void> Function() markRead,
}) async {
  if (hasScrollClients) {
    await scrollToLatest();
  }
  await markRead();
}

@visibleForTesting
class PersonaChatAtmosphereBackground extends StatelessWidget {
  const PersonaChatAtmosphereBackground({super.key, required this.character});

  final CharacterModel? character;

  @override
  Widget build(BuildContext context) {
    final bgPath = character?.chatBackground?.trim();
    final isAssetBg = AvatarMediaService.isBundledAssetPath(bgPath);
    final hasCustomBg = bgPath != null &&
        bgPath.isNotEmpty &&
        (isAssetBg || localFileExistsSync(bgPath));
    final isNight = AppColors.isNight;
    final (glowPrimary, glowSecondary) = _atmosphereAccentPair(character?.id);

    return Stack(
      children: [
        if (hasCustomBg)
          Positioned.fill(
            child: isAssetBg
                ? Image.asset(
                    bgPath,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
                  )
                : LocalImage(
                    url: bgPath,
                    fit: BoxFit.cover,
                  ),
          )
        else
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.background,
                  AppColors.cardBackground,
                  AppColors.surfaceMuted,
                ],
                stops: const [0, 0.52, 1],
              ),
            ),
          ),
        if (!hasCustomBg) ...[
          Positioned(
            top: -88,
            left: -72,
            child: _AtmosphereGlow(
              size: 260,
              color: glowPrimary.withValues(alpha: isNight ? 0.18 : 0.14),
            ),
          ),
          Positioned(
            top: 96,
            right: -96,
            child: _AtmosphereGlow(
              size: 280,
              color: glowSecondary.withValues(alpha: isNight ? 0.14 : 0.12),
            ),
          ),
          Positioned(
            bottom: 64,
            left: -108,
            child: _AtmosphereGlow(
              size: 300,
              color: glowPrimary.withValues(alpha: isNight ? 0.12 : 0.10),
            ),
          ),
        ],
        if (hasCustomBg)
          // Gentle skin-aware veil: preserves luminous watercolor artwork in
          // light/eyeCare skins while ensuring top bar and input readability,
          // and dims softly in night skin for comfortable evening contrast.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isNight
                      ? [
                          AppColors.background.withValues(alpha: 0.78),
                          AppColors.background.withValues(alpha: 0.56),
                          AppColors.background.withValues(alpha: 0.52),
                          AppColors.background.withValues(alpha: 0.72),
                          AppColors.background.withValues(alpha: 0.88),
                        ]
                      : [
                          AppColors.background.withValues(alpha: 0.40),
                          AppColors.background.withValues(alpha: 0.08),
                          AppColors.background.withValues(alpha: 0.04),
                          AppColors.background.withValues(alpha: 0.24),
                          AppColors.background.withValues(alpha: 0.62),
                        ],
                  stops: const [0, 0.16, 0.52, 0.82, 1],
                ),
              ),
            ),
          )
        else
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.background.withValues(alpha: 0.18),
                    Colors.transparent,
                    Colors.transparent,
                    AppColors.background.withValues(alpha: 0.28),
                  ],
                  stops: const [0, 0.2, 0.75, 1],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AtmosphereGlow extends StatelessWidget {
  const _AtmosphereGlow({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 52, sigmaY: 52),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _CharacterMessageFrame extends StatelessWidget {
  const _CharacterMessageFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.72,
      ),
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s18, AppSpacing.s13, AppSpacing.s18, AppSpacing.s13),
      color: AppColors.cardBackground
          .withValues(alpha: AppColors.isNight ? 0.88 : 0.94),
      radius: const BorderRadius.only(
        topLeft: Radius.circular(AppRadius.s7),
        topRight: Radius.circular(AppRadius.s18),
        bottomLeft: Radius.circular(AppRadius.s18),
        bottomRight: Radius.circular(AppRadius.s18),
      ),
      border: Border.all(color: AppColors.border.withValues(alpha: 0.85)),
      boxShadow: [
        BoxShadow(
          color: AppColors.shadowCard,
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
      child: child,
    );
  }
}

class _FramedCharacterAvatar extends StatelessWidget {
  const _FramedCharacterAvatar({
    required this.avatar,
    required this.name,
    required this.size,
  });

  final String? avatar;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(AppSpacing.s1_5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.cardBackground.withValues(alpha: 0.92),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.85)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CharacterAvatar(
        avatar: avatar,
        name: name,
        size: size - 3,
        backgroundColor: AppColors.avatarPaperBg,
      ),
    );
  }
}

class _FrostedCircleButton extends StatelessWidget {
  const _FrostedCircleButton({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.cardBackground
            .withValues(alpha: AppColors.isNight ? 0.80 : 0.88),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.85)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IconTheme(
        data: IconThemeData(color: AppColors.textPrimary),
        child: child,
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({
    required this.avatar,
    required this.name,
    required this.size,
  });

  final String? avatar;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CharacterAvatar(
      avatar:
          avatar ?? (name.isNotEmpty ? name : UserStorage.defaultAvatarSeed),
      name: name,
      size: size,
      backgroundColor: AppColors.avatarPaperBg,
    );
  }
}

@visibleForTesting
class PersonaChatInputBar extends StatelessWidget {
  const PersonaChatInputBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSend,
    required this.hintText,
    this.onPickImage,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;
  final String hintText;
  final VoidCallback? onPickImage;

  bool _canSend(String value) => value.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.s14, AppSpacing.s10, AppSpacing.s14, bottomPadding + 12),
      child: AppSurface(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.s18, AppSpacing.s12, AppSpacing.s12, AppSpacing.s12),
        color: AppColors.cardBackground
            .withValues(alpha: AppColors.isNight ? 0.90 : 0.95),
        radius: BorderRadius.circular(AppRadius.s30),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.9)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowCard,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (onPickImage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                child: Semantics(
                  button: true,
                  label: UserStorage.l10n.personaChatSendImage,
                  child: GestureDetector(
                    key: const Key('persona_pick_image'),
                    onTap: onPickImage,
                    child: Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.s8),
                      child: Icon(
                        Icons.image_outlined,
                        size: AppControlSizes.s22,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                minLines: 1,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: AppTextStyles.size15
                      .copyWith(color: AppColors.textTertiary),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s6, vertical: AppSpacing.s10),
                  border: InputBorder.none,
                ),
                style: AppTextStyles.size15
                    .copyWith(height: 1.35, color: AppColors.textPrimary),
                textInputAction: TextInputAction.send,
                onEditingComplete: () {},
                onSubmitted: (_) {
                  if (_canSend(controller.text)) onSend();
                },
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) {
                final canSend = _canSend(value.text);
                return _SendButton(
                  enabled: canSend,
                  onTap: onSend,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.enabled,
    required this.onTap,
  });

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: UserStorage.l10n.personaSendMessage,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: AppDurations.ms180,
          curve: Curves.easeOut,
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: enabled ? AppColors.primary : AppColors.surfaceMuted,
            border: Border.all(
              color: enabled
                  ? AppColors.primary.withValues(alpha: 0.9)
                  : AppColors.border,
            ),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.22),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Icon(
            Icons.send_rounded,
            color: enabled ? AppColors.onPrimary : AppColors.textTertiary,
            size: AppControlSizes.s22,
          ),
        ),
      ),
    );
  }
}

/// Animated three-dot typing indicator.
class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.ms1200,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            // Stagger each dot by 0.2
            final delay = i * 0.2;
            final t = (_controller.value - delay) % 1.0;
            // Bounce: peak at 0.3, back to 0 at 0.6
            final offset = t < 0.3
                ? -4.0 * (t / 0.3)
                : t < 0.6
                    ? -4.0 * (1 - (t - 0.3) / 0.3)
                    : 0.0;
            return Padding(
              // health-guard: allow 打字动画的动态间距条件（i < 2 是序号不是像素值）
              padding: EdgeInsets.only(right: i < 2 ? AppSpacing.s4 : 0),
              child: Transform.translate(
                offset: Offset(0, offset),
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

/// Bottom sheet for switching companion characters.
class _CharacterSwitcherSheet extends StatelessWidget {
  final List<CharacterModel> characters;
  final String? currentId;

  const _CharacterSwitcherSheet({
    required this.characters,
    this.currentId,
  });

  static Future<CharacterModel?> show(
    BuildContext context, {
    required List<CharacterModel> characters,
    String? currentId,
  }) {
    return showAppSheet<CharacterModel>(
      context: context,
      isScrollControlled: false,
      builder: (ctx) => _CharacterSwitcherSheet(
        characters: characters,
        currentId: currentId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: AppSpacing.s12),
        AppSurface(
          width: 36,
          height: 4,
          padding: EdgeInsets.zero,
          color: AppColors.border,
          radius: BorderRadius.circular(AppRadius.s2),
        ),
        const SizedBox(height: AppSpacing.s16),
        Text(
          l10n.switchCompanion,
          style: AppTextStyles.size16.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.4,
          ),
          child: ListView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            itemCount: characters.length,
            itemBuilder: (context, index) {
              final char = characters[index];
              final isCurrent = char.id == currentId;
              return ListTile(
                leading: CharacterAvatar(
                  avatar: char.avatar,
                  name: char.name,
                  size: 40,
                  backgroundColor: AppColors.avatarPaperBg,
                ),
                title: Text(
                  char.name,
                  style: AppTextStyles.size15.copyWith(
                    fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: char.tags.isNotEmpty
                    ? Text(
                        char.tags.join(' · '),
                        style: AppTextStyles.size12
                            .copyWith(color: AppColors.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    : null,
                trailing: isCurrent
                    ? Icon(
                        Icons.check_circle,
                        color: AppColors.primary,
                        size: AppControlSizes.iconMd,
                      )
                    : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.s12),
                ),
                onTap: isCurrent
                    ? () => Navigator.pop(context)
                    : () => Navigator.pop(context, char),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
      ],
    );
  }
}
