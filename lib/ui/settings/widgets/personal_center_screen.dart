import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:color/routing/routes.dart';
import 'package:color/ui/timeline/widgets/timeline_template_gallery_page.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/ui/settings/widgets/ai_service_setup_page.dart';
import 'package:color/ui/settings/widgets/system_authorization_page.dart';
import 'package:color/ui/settings/widgets/debug_settings_screen.dart';
import 'package:color/ui/settings/widgets/settings_page.dart';
import 'package:color/ui/settings/widgets/model_stats_page.dart';
import 'package:color/ui/settings/widgets/settings_search_screen.dart';
import 'package:color/ui/settings/view_models/settings_search_viewmodel.dart';
import 'package:color/ui/settings/widgets/experimental_lab_page.dart';
import 'package:color/ui/settings/widgets/prompt_settings_page.dart';
import 'package:color/ui/core/widgets/avatar_picker.dart';
import 'package:color/ui/core/widgets/character_avatar.dart';
import 'package:color/data/services/media_service.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/domain/models/app_skin.dart';
import 'package:color/ui/settings/widgets/skin_selector_card.dart';
import 'package:color/ui/settings/widgets/export_data_sheet.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/utils/durations.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/core/widgets/app_button.dart';
import 'package:color/utils/toast_helper.dart';

/// Personal center screen
class PersonalCenterScreen extends StatefulWidget {
  const PersonalCenterScreen({super.key});

  @override
  State<PersonalCenterScreen> createState() => _PersonalCenterScreenState();
}

class _PersonalCenterScreenState extends State<PersonalCenterScreen> {
  final ColorRouter _colorRouter = ColorRouter();
  String? _userId;
  String? _userSignature;

  String? _userAvatar;
  bool _followSystemSkin = false;

  /// The active skin selection, updated immediately on tap.
  AppSkin _selectedSkin = AppColors.skin;
  bool _selectingSkin = false;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
    _loadSelectedSkin();
  }

  Future<void> _loadSelectedSkin() async {
    final skin = await UserStorage.getAppSkin();
    final followSystem = await UserStorage.getAppSkinFollowSystem();
    if (mounted) {
      setState(() {
        _selectedSkin = skin;
        _followSystemSkin = followSystem;
      });
    }
  }

  Future<void> _selectSkin(AppSkin skin) async {
    if (_selectingSkin) return;
    _selectingSkin = true;
    try {
      await UserStorage.setAppSkin(skin);
      await UserStorage.setAppSkinFollowSystem(false);
      if (!mounted) return;
      AppColors.apply(skin);
      setState(() {
        _selectedSkin = skin;
        _followSystemSkin = false;
      });
      // Let the checkmark register before the sheet closes.
      await Future<void>.delayed(AppDurations.ms260);
      if (!mounted) return;
      Navigator.of(context).pop();
    } finally {
      _selectingSkin = false;
    }
  }

  Future<void> _selectFollowSystemSkin() async {
    if (_selectingSkin) return;
    _selectingSkin = true;
    try {
      await UserStorage.setAppSkinFollowSystem(true);
      if (!mounted) return;
      AppColors.setFollowSystem(
        true,
        brightness: WidgetsBinding.instance.platformDispatcher.platformBrightness,
      );
      setState(() => _followSystemSkin = true);
      await Future<void>.delayed(AppDurations.ms260);
      if (!mounted) return;
      Navigator.of(context).pop();
    } finally {
      _selectingSkin = false;
    }
  }

  Future<void> _loadUserInfo() async {
    final userId = await UserStorage.getUserId();
    final avatar = await _colorRouter.getUserAvatar();
    final signature = await UserStorage.getUserSignature();
    if (mounted) {
      setState(() {
        _userId = userId ?? UserStorage.l10n.notSet;
        _userSignature = signature;
        _userAvatar = avatar;
      });
    }
  }

  Future<void> _editSignature() async {
    final l10n = UserStorage.l10n;
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _SignatureDialog(initialValue: _userSignature ?? ''),
    );
    if (result == null) return;
    try {
      await UserStorage.setUserSignature(result);
      if (mounted) {
        setState(() => _userSignature = result.trim().isEmpty ? null : result);
      }
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(context, l10n.saveFailed('$e'));
      }
    }
  }

  Future<void> _changeAvatar() async {
    final picked = await showAvatarPicker(
      context,
      _userAvatar ?? UserStorage.defaultAvatarSeed,
      onPickGallery: _pickUserAvatarFromGallery,
    );
    if (picked != null && mounted) {
      await _colorRouter.updateUserAvatar(picked);
      final resolvedAvatar = await _colorRouter.getUserAvatar();
      if (!mounted) return;
      setState(() => _userAvatar = resolvedAvatar);
    }
  }

  Future<String?> _pickUserAvatarFromGallery() async {
    final userId = await UserStorage.getUserId();
    if (userId == null) return null;

    final pickedPath = await pickAvatarImageFromGallery();
    if (pickedPath == null) return null;

    final imported = await MediaService.instance.importImage(
      userId: userId,
      sourcePath: pickedPath,
    );
    return imported.relativePath;
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return AppSurface(
              padding: EdgeInsets.zero,
              color: AppColors.background,
              radius: BorderRadiusDirectional.only(
                topStart: Radius.circular(AppRadius.xl),
                topEnd: Radius.circular(AppRadius.xl),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    // Header
                    Padding(
                      padding:
                          const EdgeInsetsDirectional.fromSTEB(20, 16, 12, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SettingsSearchScreen(
                                    viewModel: SettingsSearchViewModel(
                                      router: _colorRouter,
                                    ),
                                  ),
                                ),
                              );
                            },
                            child: AppSurface(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.s14,
                                  vertical: AppSpacing.s8),
                              color: AppColors.surfaceMuted,
                              radius: BorderRadius.circular(AppRadius.xl),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.search,
                                    color: AppColors.textTertiary,
                                    size: AppControlSizes.iconSm,
                                  ),
                                  const SizedBox(width: AppSpacing.s6),
                                  Text(
                                    UserStorage.l10n.settingsSearchPlaceholder,
                                    style: AppTextStyles.size13.copyWith(
                                        color: AppColors.textTertiary),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s4),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.of(context).pop(),
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.s24),

                    // User Profile Section
                    Column(
                      children: [
                        // Avatar (tappable to change)
                        GestureDetector(
                          onTap: _changeAvatar,
                          child: Stack(
                            children: [
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: AppColors.iconBgLight,
                                  shape: BoxShape.circle,
                                ),
                                child: CharacterAvatar(
                                  avatar: _userAvatar ??
                                      UserStorage.defaultAvatarSeed,
                                  name: _userId ?? '',
                                  size: 80,
                                ),
                              ),
                              PositionedDirectional(
                                end: 0,
                                bottom: 0,
                                child: Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.background,
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.edit,
                                    size: AppControlSizes.s13,
                                    color: AppColors.onPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: AppSpacing.s16),

                        // User Name
                        Text(
                          _userId ?? UserStorage.l10n.notSet,
                          style: AppTextStyles.size20.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary),
                        ),

                        const SizedBox(height: AppSpacing.s4),

                        // Personal signature (tap to edit)
                        GestureDetector(
                          key: const Key('personalCenterSignature'),
                          onTap: _editSignature,
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s24,
                              vertical: AppSpacing.s4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    _userSignature ??
                                        UserStorage
                                            .l10n.personalSignaturePlaceholder,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.size14.copyWith(
                                      color: _userSignature == null
                                          ? AppColors.textTertiary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s4),
                                Icon(
                                  Icons.edit_outlined,
                                  size: AppControlSizes.s14,
                                  color: AppColors.textTertiary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.s32),

                    // Functional Tabs
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s20),
                        children: [
                          SkinSelectorCard(
                            selectedSkin: _selectedSkin,
                            onSelected: _selectSkin,
                            followSystem: _followSystemSkin,
                            onFollowSystemSelected: _selectFollowSystemSkin,
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          _buildFunctionTab(
                            icon: Icons.security_outlined,
                            title: UserStorage.l10n.systemAuthorization,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const SystemAuthorizationPage(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          _buildFunctionTab(
                            icon: Icons.auto_awesome_rounded,
                            title: UserStorage.l10n.aiModelHubTitle,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const AiServiceSetupPage(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          _buildFunctionTab(
                            icon: Icons.edit_note_outlined,
                            title: UserStorage.l10n.aiPromptsTitle,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const PromptSettingsPage(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          _buildFunctionTab(
                            icon: Icons.dashboard_customize_outlined,
                            title: UserStorage.l10n.quickNoteTemplate,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const TimelineTemplateGalleryPage(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          _buildFunctionTab(
                            icon: Icons.ios_share_rounded,
                            title: UserStorage.l10n.exportDataTitle,
                            onTap: () => showExportDataSheet(context),
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          _buildFunctionTab(
                            icon: Icons.science_outlined,
                            title: UserStorage.l10n.experimentalLab,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ExperimentalLabPage(router: _colorRouter),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          _buildFunctionTab(
                            icon: Icons.memory,
                            title: UserStorage.l10n.memoryTitle,
                            onTap: () => context.push(AppRoutes.memory),
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          _buildFunctionTab(
                            icon: Icons.psychology,
                            title: UserStorage.l10n.aiCharacterConfig,
                            onTap: () =>
                                context.push(AppRoutes.characterConfig),
                            isLoading: false,
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          _buildFunctionTab(
                            icon: Icons.settings_outlined,
                            title: UserStorage.l10n.settings,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SettingsPage(),
                                ),
                              ).then((_) {
                                if (mounted) setState(() {});
                              });
                            },
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          _buildFunctionTab(
                            icon: Icons.payments_outlined,
                            title: UserStorage.l10n.modelUsageStats,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ModelStatsPage(),
                                ),
                              );
                            },
                          ),

                          _buildFunctionTab(
                            icon: Icons.bug_report_outlined,
                            title: UserStorage.l10n.debugging,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      DebugSettingsScreen.forRouter(
                                    router: _colorRouter,
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          const SizedBox(height: AppSpacing.s24),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFunctionTab({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isLoading = false,
    bool showBadge = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(AppRadius.s16),
        child: AppSurface(
          padding: const EdgeInsets.all(AppSpacing.s20),
          color: AppColors.cardBackground,
          radius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.cardBackground),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowCard,
              blurRadius: 16,
              offset: const Offset(0, AppSpacing.xs),
            ),
          ],
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon,
                      color: AppColors.primary, size: AppControlSizes.iconLg),
                  if (showBadge)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: AppSpacing.s16),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.size16.copyWith(
                      color: isLoading
                          ? AppColors.textTertiary
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w500),
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: AppSpacing.s20,
                  height: AppSpacing.s20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(Icons.chevron_right, color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignatureDialog extends StatefulWidget {
  const _SignatureDialog({required this.initialValue});

  final String initialValue;

  @override
  State<_SignatureDialog> createState() => _SignatureDialogState();
}

class _SignatureDialogState extends State<_SignatureDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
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
      title: Text(l10n.personalSignature),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 40,
        maxLines: 2,
        minLines: 1,
        decoration: InputDecoration(
          hintText: l10n.personalSignatureHint,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (value) => Navigator.pop(context, value.trim()),
      ),
      actions: [
        AppButton(
          label: l10n.cancel,
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.pop(context),
        ),
        AppButton(
          label: l10n.save,
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
        ),
      ],
    );
  }
}
