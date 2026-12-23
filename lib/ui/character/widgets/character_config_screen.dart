import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logging/logging.dart';
import 'package:file_picker/file_picker.dart';
import 'package:color/data/services/avatar_media_service.dart';
import 'package:color/data/services/skill_character_import_service.dart';
import 'package:color/utils/error_message_util.dart';
import 'package:color/domain/models/character_editor.dart';
import 'package:color/domain/models/character_model.dart';
import 'package:color/routing/routes.dart';
import 'package:color/ui/character/view_models/character_viewmodel.dart';
import 'package:color/ui/character/view_models/character_edit_viewmodel.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/widgets/character_avatar.dart';
import 'package:color/ui/core/widgets/avatar_picker.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/ui/core/widgets/back_button.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/widgets/local_image.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/local_file_utils.dart';

/// 固定不随皮肤的独立配色（开关滑块 / 图片遮罩）。
const _switchThumb = Colors.white; // health-guard: allow 开关滑块固定白色（三套皮肤一致）
const _imageScrim = Colors.black; // health-guard: allow 图片遮罩固定黑色
const _imageScrimInk = Colors.white; // health-guard: allow 图片遮罩上的固定白色图标

@visibleForTesting
String characterImageImportFailureMessage(String? errorMessage) =>
    UserStorage.l10n.operationFailed(
      errorMessage ?? UserStorage.l10n.unknownError,
    );

/// AI character config screen. Receives [viewModel] from parent (Compass-style).
class CharacterConfigScreen extends StatefulWidget {
  const CharacterConfigScreen({super.key, required this.viewModel});

  final CharacterViewModel viewModel;

  @override
  State<CharacterConfigScreen> createState() => _CharacterConfigScreenState();
}

class _CharacterConfigScreenState extends State<CharacterConfigScreen> {
  @override
  void initState() {
    super.initState();
    _scheduleLoadCharacters();
  }

  @override
  void didUpdateWidget(covariant CharacterConfigScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.viewModel, widget.viewModel)) {
      _scheduleLoadCharacters();
    }
  }

  void _scheduleLoadCharacters() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final succeeded = await widget.viewModel.loadCharacters();
      if (!succeeded && mounted) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.loadCharacterFailed(
            widget.viewModel.errorMessage ?? UserStorage.l10n.unknownError,
          ),
        );
      }
    });
  }

  Future<void> _toggleCharacterEnabled(
      CharacterViewModel vm, CharacterModel character, bool enabled) async {
    final succeeded = await vm.setCharacterEnabled(character, enabled);
    if (!mounted) return;
    if (succeeded) {
      ToastHelper.showSuccess(context,
          enabled ? UserStorage.l10n.enabled : UserStorage.l10n.disabled);
    } else {
      ToastHelper.showError(
        context,
        UserStorage.l10n.operationFailed(
          vm.errorMessage ?? UserStorage.l10n.unknownError,
        ),
      );
    }
  }

  Future<void> _deleteCharacter(
      CharacterViewModel vm, CharacterModel character) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: UserStorage.l10n.confirmDelete,
      message: UserStorage.l10n.confirmDeleteCharacter(character.name),
      confirmLabel: UserStorage.l10n.delete,
      cancelLabel: UserStorage.l10n.cancel,
      destructive: true,
    );

    if (confirmed == true) {
      final succeeded = await vm.deleteCharacter(character);
      if (!mounted) return;
      if (succeeded) {
        ToastHelper.showSuccess(context, UserStorage.l10n.deleteSuccess);
      } else {
        ToastHelper.showError(
          context,
          UserStorage.l10n.deleteFailed(
            vm.errorMessage ?? UserStorage.l10n.unknownError,
          ),
        );
      }
    }
  }

  Future<void> _showAddCharacterDialog(CharacterViewModel vm) async {
    final result = await context.push(AppRoutes.characterEdit);
    if (result == true && mounted) vm.loadCharacters();
  }

  Future<void> _showEditCharacterDialog(
      CharacterViewModel vm, CharacterModel character) async {
    final result = await context.push(
      AppRoutes.characterEdit,
      extra: character,
    );
    if (result == true && mounted) vm.loadCharacters();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(
              UserStorage.l10n.configureAiCharacter,
              style: AppTextStyles.size18.copyWith(
                  fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
            backgroundColor: AppColors.background,
            surfaceTintColor: AppColors.background,
            elevation: 0,
            centerTitle: true,
            leading: const AppBackButton(),
            actions: [
              IconButton(
                icon: const Icon(Icons.download_rounded, size: AppControlSizes.iconLg),
                onPressed: () async {
                  final result = await context.push(AppRoutes.tavernImport);
                  if (result != null && mounted) vm.loadCharacters();
                },
                color: AppColors.primary,
                tooltip: UserStorage.l10n.importCharacterCard,
              ),
              IconButton(
                icon: const Icon(Icons.add, size: AppControlSizes.iconLg),
                onPressed: () => _showAddCharacterDialog(vm),
                color: AppColors.primary,
                tooltip: UserStorage.l10n.addCharacter,
              ),
              const SizedBox(width: AppSpacing.s8),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.s24,
                    AppSpacing.s8, AppSpacing.s24, AppSpacing.s24),
                child: Text(
                  UserStorage.l10n.addCharacterSubtitle,
                  style: AppTextStyles.size14
                      .copyWith(color: AppColors.textSecondary, height: 1.5),
                ),
              ),
              Expanded(
                child: vm.isLoading
                    ? const Center(child: AgentLogoLoading())
                    : vm.characters.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.person_off_outlined,
                                    size: AppControlSizes.s48, color: AppColors.border),
                                const SizedBox(height: AppSpacing.s16),
                                Text(
                                  UserStorage.l10n.noCharacters,
                                  style: AppTextStyles.plain
                                      .copyWith(color: AppColors.textTertiary),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(AppSpacing.s20,
                                0, AppSpacing.s20, AppSpacing.s24),
                            itemCount: vm.characters.length,
                            itemBuilder: (context, index) {
                              final character = vm.characters[index];
                              return _buildCharacterItem(vm, character);
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCharacterItem(CharacterViewModel vm, CharacterModel character) {
    return AppSurface(
      margin: const EdgeInsets.only(bottom: AppSpacing.s12),
      padding: EdgeInsets.zero,
      color: AppColors.cardBackground,
      radius: BorderRadius.circular(AppRadius.s16),
      border: Border.all(color: AppColors.background),
      boxShadow: [
          BoxShadow(
            color: AppColors.textSecondary.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.s16),
          onTap: () => _showEditCharacterDialog(vm, character),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16, vertical: AppSpacing.s16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CharacterAvatar(
                  avatar: character.avatar,
                  name: character.name,
                  size: 48,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                ),
                const SizedBox(width: AppSpacing.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s2),
                        child: Text(
                          character.name,
                          style: AppTextStyles.size16.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s6),
                      Text(
                        character.tags.isNotEmpty
                            ? character.tags.join('  ·  ')
                            : UserStorage.l10n.noTags,
                        style: AppTextStyles.size13.copyWith(
                            color: AppColors.textTertiary, height: 1.4),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SizedBox(
                      height: AppSpacing.s32,
                      child: Transform.scale(
                        scale: 0.9,
                        alignment: Alignment.centerRight,
                        child: Switch(
                          value: character.enabled,
                          onChanged: (enabled) =>
                              _toggleCharacterEnabled(vm, character, enabled),
                          activeThumbColor: _switchThumb,
                          activeTrackColor: AppColors.primary,
                          inactiveThumbColor: _switchThumb,
                          inactiveTrackColor: AppColors.border,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    GestureDetector(
                      onTap: () => _deleteCharacter(vm, character),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s8, vertical: AppSpacing.s4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                              size: AppControlSizes.s14,
                              color: AppColors.danger,
                            ),
                            const SizedBox(width: AppSpacing.s4),
                            Text(
                              UserStorage.l10n.delete,
                              style: AppTextStyles.size12.copyWith(
                                  color: AppColors.danger,
                                  fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Character edit page (create / edit)
class CharacterEditPage extends StatefulWidget {
  const CharacterEditPage({super.key, required this.viewModel});

  final CharacterEditViewModel viewModel;

  @override
  State<CharacterEditPage> createState() => _CharacterEditPageState();
}

class _CharacterEditPageState extends State<CharacterEditPage> {
  final Logger _logger = getLogger('CharacterEditPage');
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _tagsController = TextEditingController();
  final _personaController = TextEditingController();
  final _firstMessageController = TextEditingController();
  final _systemPromptController = TextEditingController();
  final _postHistoryController = TextEditingController();
  final _mesExampleController = TextEditingController();
  bool _allowImmediatePop = false;

  String _avatarValueForSave = '';
  String _avatarPreview = '';
  bool _hasPickedAvatar = false;
  String? _chatBackgroundValue;
  String? _chatBackgroundPreview;
  List<SkillWorkspaceFile> _skillFiles = const [];
  bool _skillFilesLoaded = false;

  CharacterModel? get _character => widget.viewModel.character;
  List<Map<String, dynamic>> get _worldEntries => widget.viewModel.worldEntries;
  List<Map<String, dynamic>> get _memoryEntries =>
      widget.viewModel.memoryEntries;

  @override
  void initState() {
    super.initState();
    if (_character != null) {
      _nameController.text = _character!.name;
      _tagsController.text = _character!.tags.join(', ');
      _personaController.text = _character!.persona;
      _firstMessageController.text = _character!.firstMessage ?? '';
      _systemPromptController.text = _character!.systemPromptOverride ?? '';
      _postHistoryController.text = _character!.postHistoryInstructions ?? '';
      _mesExampleController.text = _character!.mesExample ?? '';
      _avatarValueForSave = _character!.avatar ?? '';
      _avatarPreview = _character!.avatar ?? '';
      _hasPickedAvatar =
          _character!.avatar != null && _character!.avatar!.isNotEmpty;
      _chatBackgroundValue = _character!.chatBackground;
      _chatBackgroundPreview = _character!.chatBackground;
      unawaited(_loadCharacterData());
      unawaited(_loadSkillFiles());
    }
    if (_avatarValueForSave.isEmpty) {
      _avatarValueForSave = 'companion_${_nameController.text}';
    }
    if (_avatarPreview.isEmpty) {
      _avatarPreview = _avatarValueForSave;
    }
    _nameController.addListener(_onNameChanged);
  }

  void _onNameChanged() {
    // Only auto-derive avatar from name if user hasn't explicitly picked one
    if (!_hasPickedAvatar) {
      final seed = 'companion_${_nameController.text}';
      setState(() {
        _avatarValueForSave = seed;
        _avatarPreview = seed;
      });
    }
  }

  Future<void> _loadCharacterData() async {
    final succeeded = await widget.viewModel.load();
    if (!succeeded && mounted) {
      ToastHelper.showError(
        context,
        UserStorage.l10n.loadCharacterFailed(
          widget.viewModel.errorMessage ?? UserStorage.l10n.unknownError,
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.removeListener(_onNameChanged);
    _nameController.dispose();
    _tagsController.dispose();
    _personaController.dispose();
    _firstMessageController.dispose();
    _systemPromptController.dispose();
    _postHistoryController.dispose();
    _mesExampleController.dispose();
    super.dispose();
  }

  Future<void> _loadSkillFiles() async {
    final character = _character;
    if (character == null) return;
    final userId = await UserStorage.getUserId();
    if (userId == null) return;
    try {
      final files = await SkillCharacterImportService.instance
          .listSkillFiles(userId: userId, characterId: character.id);
      if (!mounted) return;
      setState(() {
        _skillFiles = files;
        _skillFilesLoaded = true;
      });
    } catch (e) {
      _logger.warning('Failed to list skill files: $e');
      if (!mounted) return;
      setState(() => _skillFilesLoaded = true);
    }
  }

  Future<void> _addSkillFile() async {
    final character = _character;
    if (character == null) return;
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['md', 'zip'],
      );
      final path = result?.files.single.path;
      if (path == null || !mounted) return;
      final userId = await UserStorage.getUserId();
      if (userId == null) return;
      await SkillCharacterImportService.instance.addSkillFilesToCharacter(
        userId: userId,
        characterId: character.id,
        filePath: path,
      );
      if (!mounted) return;
      await _loadSkillFiles();
      if (!mounted) return;
      ToastHelper.showSuccess(
        context,
        UserStorage.l10n.skillFilesAdded,
      );
    } catch (e) {
      _logger.warning('Failed to add skill file: $e');
      if (!mounted) return;
      ToastHelper.showError(
        context,
        UserStorage.l10n.skillFilesImportFailed(errorMessageText(e)),
      );
    }
  }

  Future<void> _deleteSkillFile(SkillWorkspaceFile file) async {
    final character = _character;
    if (character == null) return;
    final l10n = UserStorage.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.delete,
      message: l10n.skillFileDeleteConfirm(file.name),
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed != true) return;
    try {
      final userId = await UserStorage.getUserId();
      if (userId == null) return;
      await SkillCharacterImportService.instance.deleteSkillFiles(
        userId: userId,
        characterId: character.id,
        slug: file.slug,
      );
      if (!mounted) return;
      await _loadSkillFiles();
      if (!mounted) return;
      ToastHelper.showSuccess(context, l10n.skillFileDeleted);
    } catch (e) {
      _logger.warning('Failed to delete skill file: $e');
      if (!mounted) return;
      ToastHelper.showError(
        context,
        l10n.skillFilesImportFailed(errorMessageText(e)),
      );
    }
  }

  Widget _buildSkillFileTile(SkillWorkspaceFile file) {
    final l10n = UserStorage.l10n;
    return AppSurface(
      margin: const EdgeInsets.only(bottom: AppSpacing.s8),
      padding: const EdgeInsets.all(AppSpacing.s12),
      color: AppColors.background,
      radius: BorderRadius.circular(AppRadius.s12),
      border: Border.all(color: AppColors.border),
      child: Row(
        children: [
          Icon(
            Icons.auto_stories_outlined,
            size: AppControlSizes.iconMd,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.s10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.size13.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  file.description.isNotEmpty
                      ? file.description
                      : 'World/skill/${file.slug}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.size12
                      .copyWith(color: AppColors.textTertiary),
                ),
              ],
            ),
          ),
          IconButton(
            key: Key('skill_file_delete_${file.slug}'),
            icon: const Icon(
              Icons.delete_outline,
              size: AppControlSizes.s18,
            ),
            color: AppColors.textTertiary,
            onPressed: () => _deleteSkillFile(file),
            tooltip: l10n.delete,
          ),
        ],
      ),
    );
  }

  void _pickAvatar() async {
    final picked = await showAvatarPicker(
      context,
      _avatarPreview,
      onPickGallery: _pickImageFromGallery,
    );
    if (picked != null && mounted) {
      setState(() {
        _avatarValueForSave = picked;
        if (!isImageAvatar(picked)) {
          _avatarPreview = picked;
        }
        _hasPickedAvatar = true;
      });
    }
  }

  Future<String?> _pickImageFromGallery() async {
    try {
      final pickedPath = await pickAvatarImageFromGallery();
      if (pickedPath == null) return null;

      final imported = await widget.viewModel.importImage(pickedPath);
      if (imported == null) {
        if (mounted) {
          ToastHelper.showError(
            context,
            characterImageImportFailureMessage(widget.viewModel.errorMessage),
          );
        }
        return null;
      }
      if (!mounted) return null;
      setState(() {
        _avatarPreview = imported.absolutePath;
      });
      return imported.relativePath;
    } catch (e) {
      _logger.warning('Failed to pick avatar image: $e');
      if (mounted) {
        ToastHelper.showError(
            context, UserStorage.l10n.operationFailed(e.toString()));
      }
      return null;
    }
  }

  Future<void> _pickChatBackground() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 90,
      );
      if (picked == null) return;

      final imported = await widget.viewModel.importImage(picked.path);
      if (imported == null) {
        if (mounted) {
          ToastHelper.showError(
            context,
            characterImageImportFailureMessage(widget.viewModel.errorMessage),
          );
        }
        return;
      }
      if (!mounted) return;
      setState(() {
        _chatBackgroundValue = imported.relativePath;
        _chatBackgroundPreview = imported.absolutePath;
      });
    } catch (e) {
      _logger.warning('Failed to pick chat background: $e');
      if (mounted) {
        ToastHelper.showError(
            context, UserStorage.l10n.operationFailed(e.toString()));
      }
    }
  }

  void _removeChatBackground() {
    setState(() {
      _chatBackgroundValue = null;
      _chatBackgroundPreview = null;
    });
  }

  Widget _buildChatBackgroundPicker() {
    final preview = _chatBackgroundPreview;
    final hasBackground = preview != null &&
        preview.isNotEmpty &&
        (AvatarMediaService.isBundledAssetPath(preview) ||
            localFileExistsSync(preview));

    return GestureDetector(
      onTap: _pickChatBackground,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppRadius.s16),
          border: Border.all(color: AppColors.border),
          image: hasBackground
              ? DecorationImage(
                  image: LocalImage.provider(preview),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: hasBackground
            ? Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s8),
                  child: GestureDetector(
                    onTap: _removeChatBackground,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.s4),
                      decoration: BoxDecoration(
                        color: _imageScrim.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close,
                          size: AppControlSizes.iconSm, color: _imageScrimInk),
                    ),
                  ),
                ),
              )
            : Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_photo_alternate_outlined,
                        size: AppControlSizes.s32, color: AppColors.textTertiary),
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      UserStorage.l10n.chooseChatBackgroundImage,
                      style: AppTextStyles.size13
                          .copyWith(color: AppColors.textTertiary),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final tags = _tagsController.text
        .split(',')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();
    final succeeded = await widget.viewModel.save(
      CharacterDraft(
        characterId: _character?.id,
        name: _nameController.text,
        tags: tags,
        persona: _personaController.text,
        enabled: _character?.enabled ?? true,
        avatar: _avatarValueForSave.isEmpty ? null : _avatarValueForSave,
        firstMessage: _firstMessageController.text,
        systemPromptOverride: _systemPromptController.text,
        postHistoryInstructions: _postHistoryController.text,
        mesExample: _mesExampleController.text,
        chatBackground: _chatBackgroundValue,
        worldEntries: _worldEntries,
        memoryEntries: _memoryEntries,
      ),
    );
    if (!mounted) return;
    if (!succeeded) {
      ToastHelper.showError(
        context,
        UserStorage.l10n.saveFailed(
          widget.viewModel.errorMessage ?? UserStorage.l10n.unknownError,
        ),
      );
      return;
    }

    _allowImmediatePop = true;
    ToastHelper.showSuccess(
      context,
      _character == null
          ? UserStorage.l10n.createSuccess
          : UserStorage.l10n.updateSuccess,
    );
    Navigator.of(context).pop(true);
  }

  Future<void> _handleBackNavigation() async {
    if (_allowImmediatePop) {
      Navigator.of(context).pop();
      return;
    }

    final shouldPop = await showDiscardChangesConfirmDialog(context);
    if (shouldPop && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _allowImmediatePop,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await showDiscardChangesConfirmDialog(context);
        if (shouldPop && context.mounted) {
          _allowImmediatePop = true;
          Navigator.of(context).pop(result);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(
            _character == null
                ? UserStorage.l10n.newCharacter
                : UserStorage.l10n.editCharacter,
            style: AppTextStyles.size18.copyWith(
                fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          centerTitle: true,
          backgroundColor: AppColors.background,
          surfaceTintColor: AppColors.background,
          elevation: 0,
          leading: AppBackButton(onTap: _handleBackNavigation),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.s16),
              child: ListenableBuilder(
                listenable: widget.viewModel,
                builder: (_, __) => TextButton(
                  onPressed: widget.viewModel.isSaving ? null : _save,
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s16, vertical: AppSpacing.s8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.s8),
                    ),
                  ),
                  child: widget.viewModel.isSaving
                      ? const SizedBox(
                          width: AppSpacing.s16,
                          height: AppSpacing.s16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          UserStorage.l10n.save,
                          style: AppTextStyles.size14.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600),
                        ),
                ),
              ),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.s24),
            children: [
              // Avatar — tap to change
              Center(
                child: GestureDetector(
                  onTap: _pickAvatar,
                  child: Column(
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            width: 2.5,
                          ),
                        ),
                        child: CharacterAvatar(
                          key: ValueKey(_avatarPreview),
                          avatar:
                              _avatarPreview.isEmpty ? null : _avatarPreview,
                          name: _nameController.text,
                          size: 82,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit,
                              size: AppControlSizes.s13, color: AppColors.textTertiary),
                          const SizedBox(width: AppSpacing.s4),
                          Text(
                            UserStorage.l10n.chooseAvatar,
                            style: AppTextStyles.size12
                                .copyWith(color: AppColors.textTertiary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              _buildLabel(UserStorage.l10n.characterName),
              const SizedBox(height: AppSpacing.s8),
              TextFormField(
                controller: _nameController,
                style:
                    AppTextStyles.size16.copyWith(fontWeight: FontWeight.w500),
                decoration:
                    _buildInputDecoration(UserStorage.l10n.characterNameHint),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return UserStorage.l10n.pleaseEnterCharacterName;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.s24),
              _buildLabel(UserStorage.l10n.tagsLabel),
              const SizedBox(height: AppSpacing.s8),
              TextFormField(
                controller: _tagsController,
                style: AppTextStyles.size16,
                decoration: _buildInputDecoration(UserStorage.l10n.tagsHint),
              ),
              const SizedBox(height: AppSpacing.s24),
              // Chat background image picker
              _buildLabel(UserStorage.l10n.chatBackground),
              const SizedBox(height: AppSpacing.s8),
              _buildChatBackgroundPicker(),
              const SizedBox(height: AppSpacing.s24),
              _buildLabel(UserStorage.l10n.characterPersonaLabel),
              const SizedBox(height: AppSpacing.s8),
              AppSurface(
                padding: EdgeInsets.zero,
                color: AppColors.background,
                radius: BorderRadius.circular(AppRadius.s16),
                border: Border.all(color: AppColors.border),
                child: TextFormField(
                  controller: _personaController,
                  decoration: InputDecoration(
                    hintText: UserStorage.l10n.characterPersonaHint,
                    hintStyle: AppTextStyles.size14
                        .copyWith(color: AppColors.textTertiary, height: 1.5),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(AppSpacing.s20),
                  ),
                  style: AppTextStyles.size15
                      .copyWith(height: 1.6, color: AppColors.textPrimary),
                  maxLines: null,
                  minLines: 15,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return UserStorage.l10n.pleaseEnterCharacterPersona;
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              _buildLabel(UserStorage.l10n.firstMessageLabel),
              const SizedBox(height: AppSpacing.s8),
              _buildMultilineField(
                controller: _firstMessageController,
                hint: UserStorage.l10n.firstMessageHint,
                minLines: 3,
              ),
              const SizedBox(height: AppSpacing.s24),
              _buildLabel(UserStorage.l10n.systemPromptOverrideLabel),
              const SizedBox(height: AppSpacing.s8),
              _buildMultilineField(
                controller: _systemPromptController,
                hint: UserStorage.l10n.systemPromptOverrideHint,
                minLines: 4,
              ),
              const SizedBox(height: AppSpacing.s24),
              _buildLabel(UserStorage.l10n.postHistoryInstructionsLabel),
              const SizedBox(height: AppSpacing.s8),
              _buildMultilineField(
                controller: _postHistoryController,
                hint: UserStorage.l10n.postHistoryInstructionsHint,
                minLines: 3,
              ),
              const SizedBox(height: AppSpacing.s24),
              _buildLabel(UserStorage.l10n.mesExampleLabel),
              const SizedBox(height: AppSpacing.s8),
              _buildMultilineField(
                controller: _mesExampleController,
                hint: UserStorage.l10n.mesExampleHint,
                minLines: 4,
              ),
              const SizedBox(height: AppSpacing.s32),
              // --- World Book Section ---
              _buildSectionHeader(
                title: UserStorage.l10n.worldBookTitle,
                subtitle: UserStorage.l10n.worldBookSubtitle,
                onAdd: _addWorldEntry,
              ),
              const SizedBox(height: AppSpacing.s8),
              ListenableBuilder(
                listenable: widget.viewModel,
                builder: (_, __) => Column(
                  children: _worldEntries
                      .asMap()
                      .entries
                      .map((e) => _buildWorldEntryTile(e.key, e.value))
                      .toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              // --- Character Memory Section ---
              _buildSectionHeader(
                title: UserStorage.l10n.characterMemoryTitle,
                subtitle: UserStorage.l10n.characterMemorySubtitle,
                onAdd: _addMemoryEntry,
              ),
              const SizedBox(height: AppSpacing.s8),
              ListenableBuilder(
                listenable: widget.viewModel,
                builder: (_, __) => Column(
                  children: _memoryEntries
                      .asMap()
                      .entries
                      .map((e) => _buildMemoryEntryTile(e.key, e.value))
                      .toList(),
                ),
              ),
              if (_character != null) ...[
                const SizedBox(height: AppSpacing.s24),
                _buildSectionHeader(
                  title: UserStorage.l10n.skillFilesTitle,
                  subtitle: UserStorage.l10n.skillFilesSubtitle,
                  onAdd: _addSkillFile,
                ),
                const SizedBox(height: AppSpacing.s8),
                if (_skillFilesLoaded && _skillFiles.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                    child: Text(
                      UserStorage.l10n.skillFilesEmpty,
                      key: const Key('skill_files_empty'),
                      style: AppTextStyles.size12
                          .copyWith(color: AppColors.textTertiary),
                    ),
                  )
                else
                  ..._skillFiles.map(_buildSkillFileTile),
              ],
              const SizedBox(height: AppSpacing.s32),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // World Book & Memory entry management
  // ---------------------------------------------------------------------------

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required VoidCallback onAdd,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.size14.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(
                subtitle,
                style: AppTextStyles.size12
                    .copyWith(color: AppColors.textTertiary),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline, size: AppControlSizes.s22),
          color: AppColors.primary,
          onPressed: onAdd,
          tooltip: UserStorage.l10n.addTooltip,
        ),
      ],
    );
  }

  void _addWorldEntry() {
    _showWorldEntryDialog(null, null);
  }

  void _addMemoryEntry() {
    _showMemoryEntryDialog(null, null);
  }

  Widget _buildWorldEntryTile(int index, Map<String, dynamic> entry) {
    final keys = ((entry['keys'] as List?) ?? []).join(', ');
    final comment = (entry['comment'] as String?) ?? '';
    final content = (entry['content'] as String?) ?? '';
    final enabled = entry['enabled'] != false;
    final constant = entry['constant'] == true;

    return AppSurface(
      margin: const EdgeInsets.only(bottom: AppSpacing.s8),
      padding: const EdgeInsets.all(AppSpacing.s12),
      color: enabled ? AppColors.background : AppColors.surfaceMuted,
      radius: BorderRadius.circular(AppRadius.s12),
      border: Border.all(
          color: constant
              ? AppColors.primary.withValues(alpha: 0.3)
              : AppColors.border,
        ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (constant)
                AppSurface(
                  margin: const EdgeInsets.only(right: AppSpacing.s6),
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s6, vertical: AppSpacing.s2),
                  color: AppColors.primary.withValues(alpha: 0.1),
                  radius: BorderRadius.circular(AppRadius.s4),
                  child: Text(UserStorage.l10n.constantBadge,
                      style: AppTextStyles.size10
                          .copyWith(color: AppColors.primary)),
                ),
              Expanded(
                child: Text(
                  comment.isNotEmpty
                      ? comment
                      : (keys.isNotEmpty
                          ? keys
                          : UserStorage.l10n.worldEntryFallbackName(index + 1)),
                  style: AppTextStyles.size13.copyWith(
                      fontWeight: FontWeight.w500,
                      color: enabled
                          ? AppColors.textPrimary
                          : AppColors.textTertiary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: AppControlSizes.s18),
                onPressed: () => _showWorldEntryDialog(index, entry),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                color: AppColors.textTertiary,
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: AppControlSizes.s18),
                onPressed: () => widget.viewModel.removeWorldEntry(index),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                color: AppColors.danger,
              ),
            ],
          ),
          if (keys.isNotEmpty && comment.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s4),
            Text(
              UserStorage.l10n.keywordsPrefix(keys),
              style:
                  AppTextStyles.size11.copyWith(color: AppColors.textTertiary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (content.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s4),
            Text(
              content,
              style: AppTextStyles.size12
                  .copyWith(color: AppColors.textSecondary, height: 1.4),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMemoryEntryTile(int index, Map<String, dynamic> entry) {
    final label = (entry['label'] as String?) ?? '';
    final content = (entry['content'] as String?) ?? '';
    final salience = (entry['salience'] as num?)?.toDouble() ?? 0.5;

    return AppSurface(
      margin: const EdgeInsets.only(bottom: AppSpacing.s8),
      padding: const EdgeInsets.all(AppSpacing.s12),
      color: AppColors.background,
      radius: BorderRadius.circular(AppRadius.s12),
      border: Border.all(color: AppColors.border),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label.isNotEmpty
                      ? label
                      : UserStorage.l10n.memoryFallbackName(index + 1),
                  style: AppTextStyles.size13.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary),
                ),
              ),
              Text(
                '${(salience * 100).round()}%',
                style: AppTextStyles.size11
                    .copyWith(color: AppColors.textTertiary),
              ),
              const SizedBox(width: AppSpacing.s4),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: AppControlSizes.s18),
                onPressed: () => _showMemoryEntryDialog(index, entry),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                color: AppColors.textTertiary,
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: AppControlSizes.s18),
                onPressed: () => widget.viewModel.removeMemoryEntry(index),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                color: AppColors.danger,
              ),
            ],
          ),
          if (content.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s4),
            Text(
              content,
              style: AppTextStyles.size12
                  .copyWith(color: AppColors.textSecondary, height: 1.4),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showWorldEntryDialog(
      int? index, Map<String, dynamic>? existing) async {
    final keysCtrl = TextEditingController(
        text: ((existing?['keys'] as List?) ?? []).join(', '));
    final commentCtrl =
        TextEditingController(text: existing?['comment'] as String? ?? '');
    final contentCtrl =
        TextEditingController(text: existing?['content'] as String? ?? '');
    bool constant = existing?['constant'] == true;
    bool enabled = existing?['enabled'] != false;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(index == null
              ? UserStorage.l10n.addWorldEntry
              : UserStorage.l10n.editWorldEntry),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: commentCtrl,
                  decoration: InputDecoration(
                    labelText: UserStorage.l10n.commentTitleLabel,
                    hintText: UserStorage.l10n.entryDescriptionHint,
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: keysCtrl,
                  decoration: InputDecoration(
                    labelText: UserStorage.l10n.triggerKeywordsLabel,
                    hintText: UserStorage.l10n.triggerKeywordsHint,
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: contentCtrl,
                  decoration: InputDecoration(
                    labelText: UserStorage.l10n.contentLabel,
                    hintText: UserStorage.l10n.worldEntryContentHint,
                  ),
                  maxLines: 5,
                  minLines: 3,
                ),
                const SizedBox(height: AppSpacing.s12),
                Row(
                  children: [
                    Expanded(
                      child: CheckboxListTile(
                        title: Text(UserStorage.l10n.constantBadge,
                            style: AppTextStyles.size13),
                        value: constant,
                        onChanged: (v) =>
                            setDialogState(() => constant = v ?? false),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                    Expanded(
                      child: CheckboxListTile(
                        title: Text(UserStorage.l10n.enabledCheckbox,
                            style: AppTextStyles.size13),
                        value: enabled,
                        onChanged: (v) =>
                            setDialogState(() => enabled = v ?? true),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(UserStorage.l10n.cancel),
            ),
            TextButton(
              onPressed: () {
                final keys = keysCtrl.text
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();
                Navigator.pop(ctx, {
                  'uid': existing?['uid'] ??
                      existing?['id'] ??
                      'entry_${DateTime.now().microsecondsSinceEpoch}',
                  'keys': keys,
                  'comment': commentCtrl.text.trim(),
                  'content': contentCtrl.text.trim(),
                  'constant': constant,
                  'enabled': enabled,
                });
              },
              child: Text(UserStorage.l10n.save),
            ),
          ],
        ),
      ),
    );

    if (result != null && mounted) {
      widget.viewModel.upsertWorldEntry(index, result);
    }
  }

  Future<void> _showMemoryEntryDialog(
      int? index, Map<String, dynamic>? existing) async {
    final labelCtrl =
        TextEditingController(text: existing?['label'] as String? ?? '');
    final contentCtrl =
        TextEditingController(text: existing?['content'] as String? ?? '');
    double salience = (existing?['salience'] as num?)?.toDouble() ?? 0.5;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(index == null
              ? UserStorage.l10n.addMemory
              : UserStorage.l10n.editMemory),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: labelCtrl,
                  decoration: InputDecoration(
                    labelText: UserStorage.l10n.memoryLabelField,
                    hintText: UserStorage.l10n.memoryLabelHint,
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: contentCtrl,
                  decoration: InputDecoration(
                    labelText: UserStorage.l10n.contentLabel,
                    hintText: UserStorage.l10n.memoryContentHint,
                  ),
                  maxLines: 5,
                  minLines: 3,
                ),
                const SizedBox(height: AppSpacing.s12),
                Row(
                  children: [
                    Text(UserStorage.l10n.salienceLabel,
                        style: AppTextStyles.size13),
                    Expanded(
                      child: Slider(
                        value: salience,
                        min: 0,
                        max: 1,
                        divisions: 10,
                        label: '${(salience * 100).round()}%',
                        onChanged: (v) => setDialogState(() => salience = v),
                      ),
                    ),
                    Text('${(salience * 100).round()}%',
                        style: AppTextStyles.size12),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(UserStorage.l10n.cancel),
            ),
            TextButton(
              onPressed: () {
                if (labelCtrl.text.trim().isEmpty) {
                  ToastHelper.showError(
                      ctx, UserStorage.l10n.labelCannotBeEmpty);
                  return;
                }
                Navigator.pop(ctx, {
                  'label': labelCtrl.text.trim(),
                  'content': contentCtrl.text.trim(),
                  'salience': salience,
                  'updated_at': DateTime.now().toIso8601String(),
                });
              },
              child: Text(UserStorage.l10n.save),
            ),
          ],
        ),
      ),
    );

    if (result != null && mounted) {
      widget.viewModel.upsertMemoryEntry(index, result);
    }
  }

  // ---------------------------------------------------------------------------
  // Common UI helpers
  // ---------------------------------------------------------------------------

  Widget _buildMultilineField({
    required TextEditingController controller,
    required String hint,
    int minLines = 3,
  }) {
    return AppSurface(
      padding: EdgeInsets.zero,
      color: AppColors.background,
      radius: BorderRadius.circular(AppRadius.s16),
      border: Border.all(color: AppColors.border),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyles.size14
              .copyWith(color: AppColors.textTertiary, height: 1.5),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(AppSpacing.s20),
        ),
        style: AppTextStyles.size15
            .copyWith(height: 1.6, color: AppColors.textPrimary),
        maxLines: null,
        minLines: minLines,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: AppTextStyles.size14.copyWith(
          fontWeight: FontWeight.w600, color: AppColors.textSecondary),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.size14.copyWith(color: AppColors.textTertiary),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s20, vertical: AppSpacing.s16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.s16),
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.s16),
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.s16),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.s16),
        borderSide: BorderSide(color: AppColors.danger),
      ),
    );
  }
}
