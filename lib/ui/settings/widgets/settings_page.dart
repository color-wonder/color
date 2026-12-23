import 'package:flutter/material.dart';
import 'package:color/config/app_flavor.dart';
import 'package:color/ui/app_lock/widgets/app_lock_settings_page.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/widgets/language_picker.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/settings/widgets/backup_restore_page.dart';
import 'package:color/ui/settings/widgets/data_import_page.dart';
import 'package:color/ui/settings/widgets/data_storage_page.dart';
import 'package:color/ui/settings/widgets/day_start_settings_tile.dart';
import 'package:color/ui/settings/widgets/location_context_settings_page.dart';
import 'package:color/ui/settings/widgets/early_update_settings_card.dart';
import 'package:color/ui/settings/view_models/data_import_viewmodel.dart';
import 'package:color/data/services/comment_settings_service.dart'
    show CommentSettings;
import 'package:color/data/repositories/color_router.dart';
import 'package:color/main.dart' show rootShellKey;
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/platform_utils.dart';

class SettingsPage extends StatefulWidget {
  final ColorRouter? router;

  const SettingsPage({super.key, this.router});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _currentLocaleTag = 'en';
  ColorRouter get _router => widget.router ?? ColorRouter();
  bool _canEditCommentSettings = false;
  CommentSettings _commentSettings = const CommentSettings();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final locale = await UserStorage.getLocale();
    final commentSettings = await _router.getCommentSettings();
    if (mounted) {
      setState(() {
        _currentLocaleTag = UserStorage.localeTag(
          UserStorage.resolveToSupportedLocale(locale),
        );
        _commentSettings = commentSettings;
        _canEditCommentSettings = true;
      });
    }
  }

  Future<void> _changeLanguage(String localeTag) async {
    if (_currentLocaleTag == localeTag) return;
    final locale = UserStorage.localeFromTag(localeTag);
    await UserStorage.setLocale(locale);
    if (mounted) {
      setState(() {
        _currentLocaleTag = UserStorage.localeTag(
          UserStorage.resolveToSupportedLocale(locale),
        );
      });
    }
  }

  Future<void> _showLanguagePicker() async {
    final localeTag = await showLanguagePickerSheet(
      context: context,
      selectedLocaleTag: _currentLocaleTag,
      title: UserStorage.l10n.chooseLanguage,
    );
    if (localeTag != null) {
      await _changeLanguage(localeTag);
    }
  }

  Future<void> _saveCommentSettings(CommentSettings updated) async {
    if (!_canEditCommentSettings) return;
    setState(() => _canEditCommentSettings = false);
    try {
      await _router.saveCommentSettings(updated);
      if (mounted) setState(() => _commentSettings = updated);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(UserStorage.l10n.saveFailed(error.toString()))),
        );
      }
    } finally {
      if (mounted) setState(() => _canEditCommentSettings = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(UserStorage.l10n.settings),
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.s16),
        children: [
          // Language
          AppSurface(
            padding: const EdgeInsets.all(AppSpacing.s20),
            color: AppColors.cardBackground,
            radius: BorderRadius.circular(AppRadius.s16),
            boxShadow: [
                BoxShadow(
                  color: AppColors.textSecondary.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.language,
                      color: AppColors.primary,
                      size: AppControlSizes.s22,
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            UserStorage.l10n.languageSettings,
                            style: AppTextStyles.size16.copyWith(
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          Text(
                            UserStorage.l10n.languageSettingsDesc,
                            style: AppTextStyles.size13
                                .copyWith(color: AppColors.textTertiary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                _buildLanguageValueRow(),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          const DayStartSettingTile(),
          const SizedBox(height: AppSpacing.s16),
          if (PlatformUtils.isAndroid && AppFlavor.isEarly) ...[
            EarlyUpdateSettingsCard(),
            const SizedBox(height: AppSpacing.s16),
          ],
          // Show Insight Text toggle
          _SwitchCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                Icons.lightbulb_outline,
                color: AppColors.primary,
                size: AppControlSizes.s22,
              ),
              title: Text(
                UserStorage.l10n.showInsightTextTitle,
                style: AppTextStyles.size16.copyWith(
                    fontWeight: FontWeight.w500, color: AppColors.textPrimary),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s6),
                child: Text(
                  UserStorage.l10n.showInsightTextDesc,
                  style: AppTextStyles.size13
                      .copyWith(color: AppColors.textSecondary, height: 1.4),
                ),
              ),
              value: _commentSettings.showInsightText,
              onChanged: _canEditCommentSettings
                  ? (v) => _saveCommentSettings(
                      _commentSettings.copyWith(showInsightText: v))
                  : null,
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          // Enable Character Comment toggle
          _SwitchCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                Icons.chat_bubble_outline,
                color: AppColors.primary,
                size: AppControlSizes.s22,
              ),
              title: Text(
                UserStorage.l10n.enableCharacterCommentTitle,
                style: AppTextStyles.size16.copyWith(
                    fontWeight: FontWeight.w500, color: AppColors.textPrimary),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s6),
                child: Text(
                  UserStorage.l10n.enableCharacterCommentDesc,
                  style: AppTextStyles.size13
                      .copyWith(color: AppColors.textSecondary, height: 1.4),
                ),
              ),
              value: _commentSettings.enableCharacterComment,
              onChanged: _canEditCommentSettings
                  ? (v) => _saveCommentSettings(
                      _commentSettings.copyWith(enableCharacterComment: v))
                  : null,
            ),
          ),
          // Max comment characters slider (only visible when comments are enabled)
          if (_commentSettings.enableCharacterComment) ...[
            const SizedBox(height: AppSpacing.s16),
            AppSurface(
              padding: const EdgeInsets.all(AppSpacing.s20),
              color: AppColors.cardBackground,
              radius: BorderRadius.circular(AppRadius.s16),
              boxShadow: [
                  BoxShadow(
                    color: AppColors.textSecondary.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.groups_outlined,
                        color: AppColors.primary,
                        size: AppControlSizes.s22,
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              UserStorage.l10n.maxCommentCharactersTitle,
                              style: AppTextStyles.size16.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: AppSpacing.s2),
                            Text(
                              UserStorage.l10n.maxCommentCharactersDesc,
                              style: AppTextStyles.size13.copyWith(
                                  color: AppColors.textSecondary, height: 1.4),
                            ),
                          ],
                        ),
                      ),
                      AppSurface(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s12,
                            vertical: AppSpacing.s4),
                        color: AppColors.primary.withValues(alpha: 0.1),
                        radius: BorderRadius.circular(AppRadius.s8),
                        child: Text(
                          '${_commentSettings.maxCommentCharacters}',
                          style: AppTextStyles.size16.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  Slider(
                    value: _commentSettings.maxCommentCharacters.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    activeColor: AppColors.primary,
                    onChanged: _canEditCommentSettings
                        ? (v) => _saveCommentSettings(_commentSettings.copyWith(
                            maxCommentCharacters: v.round()))
                        : null,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          _SwitchCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                Icons.psychology_outlined,
                color: AppColors.primary,
                size: AppControlSizes.s22,
              ),
              title: Text(
                UserStorage.l10n.enableCharacterAutonomyTitle,
                style: AppTextStyles.size16.copyWith(
                    fontWeight: FontWeight.w500, color: AppColors.textPrimary),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s6),
                child: Text(
                  UserStorage.l10n.enableCharacterAutonomyDesc,
                  style: AppTextStyles.size13
                      .copyWith(color: AppColors.textSecondary, height: 1.4),
                ),
              ),
              value: _commentSettings.enableCharacterAutonomy,
              onChanged: _canEditCommentSettings
                  ? (v) => _saveCommentSettings(
                      _commentSettings.copyWith(enableCharacterAutonomy: v))
                  : null,
            ),
          ),
          // Data Storage (iOS only — Android has no storage options to choose)
          if (PlatformUtils.isIOS) ...[
            const SizedBox(height: AppSpacing.s16),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DataStoragePage(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(AppRadius.s16),
                child: AppSurface(
                  padding: const EdgeInsets.all(AppSpacing.s20),
                  color: AppColors.cardBackground,
                  radius: BorderRadius.circular(AppRadius.s16),
                  boxShadow: [
                      BoxShadow(
                        color: AppColors.textSecondary.withValues(alpha: 0.08),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  child: Row(
                    children: [
                      Icon(
                        Icons.folder_outlined,
                        color: AppColors.primary,
                        size: AppControlSizes.s22,
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              UserStorage.l10n.dataStorage,
                              style: AppTextStyles.size16.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: AppSpacing.s2),
                            Text(
                              UserStorage.l10n.dataStorageDescriptionIOS,
                              style: AppTextStyles.size13
                                  .copyWith(color: AppColors.textTertiary),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: AppColors.textTertiary),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LocationContextSettingsPage(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(AppRadius.s16),
              child: AppSurface(
                padding: const EdgeInsets.all(AppSpacing.s20),
                color: AppColors.cardBackground,
                radius: BorderRadius.circular(AppRadius.s16),
                boxShadow: [
                    BoxShadow(
                      color: AppColors.textSecondary.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                child: Row(
                  children: [
                    Icon(
                      Icons.my_location_outlined,
                      color: AppColors.primary,
                      size: AppControlSizes.s22,
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            UserStorage.l10n.location,
                            style: AppTextStyles.size16.copyWith(
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          Text(
                            UserStorage.l10n.locationContextDescription,
                            style: AppTextStyles.size13
                                .copyWith(color: AppColors.textTertiary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: AppColors.textTertiary),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DataImportPage(
                      viewModel: DataImportViewModel(router: ColorRouter()),
                    ),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(AppRadius.s16),
              child: AppSurface(
                padding: const EdgeInsets.all(AppSpacing.s20),
                color: AppColors.cardBackground,
                radius: BorderRadius.circular(AppRadius.s16),
                boxShadow: [
                    BoxShadow(
                      color: AppColors.textSecondary.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                child: Row(
                  children: [
                    Icon(
                      Icons.upload_file_outlined,
                      color: AppColors.primary,
                      size: AppControlSizes.s22,
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            UserStorage.l10n.dataImportTitle,
                            style: AppTextStyles.size16.copyWith(
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          Text(
                            UserStorage.l10n.dataImportSettingsDescription,
                            style: AppTextStyles.size13
                                .copyWith(color: AppColors.textTertiary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: AppColors.textTertiary),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          // Backup & Restore
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BackupRestorePage(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(AppRadius.s16),
              child: AppSurface(
                padding: const EdgeInsets.all(AppSpacing.s20),
                color: AppColors.cardBackground,
                radius: BorderRadius.circular(AppRadius.s16),
                boxShadow: [
                    BoxShadow(
                      color: AppColors.textSecondary.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                child: Row(
                  children: [
                    Icon(
                      Icons.backup_outlined,
                      color: AppColors.primary,
                      size: AppControlSizes.s22,
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            UserStorage.l10n.backupAndRestore,
                            style: AppTextStyles.size16.copyWith(
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          Text(
                            UserStorage.l10n.backupDescription,
                            style: AppTextStyles.size13
                                .copyWith(color: AppColors.textTertiary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: AppColors.textTertiary),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          Material(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(AppRadius.s16),
            child: ListTile(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.s16)),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s20, vertical: AppSpacing.s8),
              leading: Icon(Icons.lock_outline, color: AppColors.primary),
              title: Text(UserStorage.l10n.appLockSettings),
              subtitle: Text(UserStorage.l10n.enableAppLockSubtitle),
              trailing:
                  Icon(Icons.chevron_right, color: AppColors.textTertiary),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => const AppLockSettingsPage()),
              ),
            ),
          ),
          if (PlatformUtils.isAndroid && !AppFlavor.isEarly) ...[
            const SizedBox(height: AppSpacing.s16),
            // Check for Updates
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  ToastHelper.showInfo(
                    context,
                    UserStorage.l10n.featureNotAvailableYet,
                  );
                },
                borderRadius: BorderRadius.circular(AppRadius.s16),
                child: AppSurface(
                  padding: const EdgeInsets.all(AppSpacing.s20),
                  color: AppColors.cardBackground,
                  radius: BorderRadius.circular(AppRadius.s16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textSecondary.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  child: Row(
                    children: [
                      Icon(
                        Icons.system_update_alt,
                        color: AppColors.primary,
                        size: AppControlSizes.s22,
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              UserStorage.l10n.checkForUpdates,
                              style: AppTextStyles.size16.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: AppSpacing.s2),
                            Text(
                              UserStorage.l10n.checkForUpdatesDesc,
                              style: AppTextStyles.size13
                                  .copyWith(color: AppColors.textTertiary),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: AppColors.textTertiary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          // Privacy Policy
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                ToastHelper.showInfo(
                  context,
                  UserStorage.l10n.featureNotAvailableYet,
                );
              },
              borderRadius: BorderRadius.circular(AppRadius.s16),
              child: AppSurface(
                padding: const EdgeInsets.all(AppSpacing.s20),
                color: AppColors.cardBackground,
                radius: BorderRadius.circular(AppRadius.s16),
                boxShadow: [
                    BoxShadow(
                      color: AppColors.textSecondary.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                child: Row(
                  children: [
                    Icon(
                      Icons.privacy_tip_outlined,
                      color: AppColors.primary,
                      size: AppControlSizes.s22,
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            UserStorage.l10n.privacyPolicy,
                            style: AppTextStyles.size16.copyWith(
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          Text(
                            UserStorage.l10n.privacyPolicyDesc,
                            style: AppTextStyles.size13
                                .copyWith(color: AppColors.textTertiary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.open_in_new,
                      color: AppColors.textTertiary,
                      size: AppControlSizes.iconMd,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s32),
          // Delete Account
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _showDeleteAccountDialog,
              borderRadius: BorderRadius.circular(AppRadius.s16),
              child: AppSurface(
                padding: const EdgeInsets.all(AppSpacing.s20),
                color: AppColors.cardBackground,
                radius: BorderRadius.circular(AppRadius.s16),
                boxShadow: [
                    BoxShadow(
                      color: AppColors.textSecondary.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_forever_outlined,
                      color: AppColors.danger,
                      size: AppControlSizes.s22,
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            UserStorage.l10n.deleteAccount,
                            style: AppTextStyles.size16.copyWith(
                                fontWeight: FontWeight.w500,
                                color: AppColors.danger),
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          Text(
                            UserStorage.l10n.deleteAccountDesc,
                            style: AppTextStyles.size13
                                .copyWith(color: AppColors.textTertiary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: AppColors.textTertiary),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeleteAccountDialog() async {
    final l10n = UserStorage.l10n;
    final userId = await UserStorage.getUserId();
    if (!mounted || userId == null || userId.trim().isEmpty) return;
    final controller = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isMatch = controller.text == userId;
            final showError = controller.text.isNotEmpty && !isMatch;
            return AlertDialog(
              title: Text(l10n.deleteAccountConfirmTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.deleteAccountConfirmMessage),
                  const SizedBox(height: AppSpacing.s16),
                  Text(
                    l10n.deleteAccountTypeName(userId),
                    style: AppTextStyles.size13
                        .copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: l10n.deleteAccountTypeHint,
                      border: const OutlineInputBorder(),
                      isDense: true,
                      errorText:
                          showError ? l10n.deleteAccountTypeName(userId) : null,
                    ),
                    onChanged: (_) => setDialogState(() {}),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(UserStorage.l10n.cancel),
                ),
                TextButton(
                  onPressed:
                      isMatch ? () => Navigator.pop(context, true) : null,
                  child: Text(
                    l10n.deleteAccount,
                    style: AppTextStyles.plain.copyWith(
                        color: isMatch
                            ? AppColors.danger
                            : AppColors.textTertiary),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed != true || !mounted) return;

    // Perform deletion
    try {
      await ColorRouter().deleteLocalAccount(userId);

      if (mounted) {
        // Pop settings page first so we're back at the main screen
        Navigator.of(context).popUntil((route) => route.isFirst);
        // Then tell RootShell to re-check — it will find no user and show setup
        rootShellKey.currentState?.resetAndRecheck();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(UserStorage.l10n.operationFailed('$e'))),
        );
      }
    }
  }

  Widget _buildLanguageValueRow() {
    return LanguageValueButton(
      localeTag: _currentLocaleTag,
      onTap: _showLanguagePicker,
      trailingIcon: Icons.chevron_right,
    );
  }
}

class _SwitchCard extends StatelessWidget {
  const _SwitchCard({required this.child});

  final SwitchListTile child;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.s20),
      color: AppColors.cardBackground,
      radius: BorderRadius.circular(AppRadius.s16),
      boxShadow: [
          BoxShadow(
            color: AppColors.textSecondary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}
