import 'dart:async';

import 'package:flutter/material.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/data/services/color_cloud_service.dart';
import 'package:color/domain/models/llm_config.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/settings/view_models/ai_service_setup_viewmodel.dart';
import 'package:color/ui/settings/widgets/color_auth_section.dart';
import 'package:color/ui/settings/widgets/model_config_list_page.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class AiServiceSetupPage extends StatefulWidget {
  const AiServiceSetupPage({
    super.key,
    this.onComplete,
    this.onboardingMode = false,
    this.viewModel,
  });

  final VoidCallback? onComplete;
  final bool onboardingMode;
  final AiServiceSetupViewModel? viewModel;

  @override
  State<AiServiceSetupPage> createState() => _AiServiceSetupPageState();
}

class _AiServiceSetupPageState extends State<AiServiceSetupPage> {
  late final AiServiceSetupViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel =
        widget.viewModel ?? AiServiceSetupViewModel(router: ColorRouter());
    unawaited(_viewModel.loadModelRoles(showLoading: _ownsViewModel));
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  Future<void> _openOfficialService() async {
    if (!ColorCloudService.isConfigured) {
      ToastHelper.showInfo(context, UserStorage.l10n.featureNotAvailableYet);
      return;
    }
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ColorOfficialServicePage(
          viewModel: _viewModel,
          onboardingMode: widget.onboardingMode,
          onComplete: _completeSetup,
        ),
      ),
    );
    if (mounted) {
      await _viewModel.loadModelRoles(showLoading: false);
    }
  }

  Future<void> _openCustomService() async {
    final validCustomConfigs = _viewModel.llmConfigs
        .where(
          (config) => config.type != LLMConfig.typeColor && config.isValid,
        )
        .toList();
    final savedConfigKey = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => ModelConfigListPage(
          autoOpenFirstConfig: true,
          simpleSetupMode: true,
          popOnConfigSaved:
              widget.onboardingMode || validCustomConfigs.length <= 1,
        ),
      ),
    );
    if (!mounted) return;

    await _viewModel.loadModelRoles(showLoading: false);
    if (savedConfigKey != null) {
      await _viewModel.setTextModel(savedConfigKey);
      if (widget.onboardingMode && mounted) {
        _completeSetup();
      }
    }
  }

  void _completeSetup() {
    widget.onComplete?.call();
    if (widget.onComplete == null && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  void _skip() {
    widget.onComplete?.call();
    if (widget.onComplete == null && Navigator.of(context).canPop()) {
      Navigator.of(context).pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return _AiServicePageScaffold(
          title: widget.onboardingMode ? null : l10n.aiModelHubTitle,
          automaticallyImplyLeading: !widget.onboardingMode,
          actions: [
            if (widget.onboardingMode)
              TextButton(
                onPressed: _viewModel.isSaving ? null : _skip,
                child: Text(l10n.skipForNow),
              ),
          ],
          children: [
            _AiServiceHeader(
              icon: Icons.auto_awesome_rounded,
              title: l10n.aiModelHubTitle,
              description: l10n.aiModelHubSubtitle,
            ),
            const SizedBox(height: AppSpacing.s18),
            _buildStatusCard(),
            const SizedBox(height: AppSpacing.s18),
            _AiServiceSectionHeader(
              title: l10n.aiSetupChooseConnectionTitle,
              description: l10n.aiSetupChooseConnectionDescription,
            ),
            const SizedBox(height: AppSpacing.s12),
            _AiServiceRouteCard(
              key: const ValueKey('ai-service-official-route-card'),
              icon: Icons.verified_outlined,
              iconColor: AppColors.primary,
              title: l10n.aiServiceColorRouteTitle,
              description: l10n.aiSetupOfficialRouteDescription,
              onTap: _openOfficialService,
            ),
            const SizedBox(height: AppSpacing.s12),
            _AiServiceRouteCard(
              key: const ValueKey('ai-service-custom-route-card'),
              icon: Icons.key_rounded,
              iconColor: AppColors.success,
              title: l10n.aiServiceCustomApiRouteTitle,
              description: l10n.aiSetupCustomRouteDescription,
              onTap: _openCustomService,
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatusCard() {
    final activeConfig = _viewModel.textConfig;
    final connectionMode = _viewModel.connectionMode;
    final hasConfiguredConnection =
        connectionMode != AiServiceConnectionMode.notConfigured;
    return _AiServiceOptionCard(
      icon: Icons.radio_button_checked_rounded,
      iconColor: _statusColor(connectionMode),
      title: UserStorage.l10n.aiSetupCurrentStatusTitle,
      description: connectionMode == AiServiceConnectionMode.colorOfficial
          ? _statusTitle(connectionMode)
          : activeConfig?.isValid == true
              ? activeConfig!.key
              : _statusTitle(connectionMode),
      child: hasConfiguredConnection
          ? const SizedBox.shrink()
          : Text(
              _statusDescription(connectionMode),
              style: AppTextStyles.size13
                  .copyWith(height: 1.45, color: AppColors.textSecondary),
            ),
    );
  }

  Color _statusColor(AiServiceConnectionMode mode) {
    switch (mode) {
      case AiServiceConnectionMode.colorOfficial:
        return AppColors.primary;
      case AiServiceConnectionMode.customProvider:
        return AppColors.success;
      case AiServiceConnectionMode.notConfigured:
        return AppColors.warning;
    }
  }

  String _statusTitle(AiServiceConnectionMode mode) {
    final l10n = UserStorage.l10n;
    switch (mode) {
      case AiServiceConnectionMode.colorOfficial:
        return l10n.aiSetupStatusColorTitle;
      case AiServiceConnectionMode.customProvider:
        return l10n.aiSetupStatusCustomTitle;
      case AiServiceConnectionMode.notConfigured:
        return l10n.aiSetupStatusNotConfiguredTitle;
    }
  }

  String _statusDescription(AiServiceConnectionMode mode) {
    final l10n = UserStorage.l10n;
    switch (mode) {
      case AiServiceConnectionMode.colorOfficial:
        return l10n.aiSetupStatusColorDescription;
      case AiServiceConnectionMode.customProvider:
        return l10n.aiSetupStatusCustomDescription;
      case AiServiceConnectionMode.notConfigured:
        return l10n.aiSetupStatusNotConfiguredDescription;
    }
  }
}

class ColorOfficialServicePage extends StatefulWidget {
  const ColorOfficialServicePage({
    super.key,
    this.onComplete,
    this.onboardingMode = false,
    this.viewModel,
  });

  final VoidCallback? onComplete;
  final bool onboardingMode;
  final AiServiceSetupViewModel? viewModel;

  @override
  State<ColorOfficialServicePage> createState() =>
      _ColorOfficialServicePageState();
}

class _ColorOfficialServicePageState extends State<ColorOfficialServicePage> {
  late final AiServiceSetupViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel =
        widget.viewModel ?? AiServiceSetupViewModel(router: ColorRouter());
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  Future<void> _saveColorService({
    bool finish = true,
    bool showToast = true,
  }) async {
    if (!_viewModel.hasReadyCredentials || _viewModel.isSaving) return;
    try {
      final saved = await _viewModel.saveColorService();
      if (!saved) return;
      if (!mounted) return;
      if (showToast) {
        ToastHelper.showSuccess(context, UserStorage.l10n.aiServiceReadyToast);
      }
      if (!finish) return;
      _finishSetup();
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(context, e);
      }
    }
  }

  Future<void> _clearColorService() async {
    try {
      await _viewModel.clearColorService();
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(context, e);
      }
    }
  }

  Future<void> _showColorServiceSetup() async {
    if (!ColorCloudService.isConfigured) {
      ToastHelper.showInfo(context, UserStorage.l10n.featureNotAvailableYet);
      return;
    }
    try {
      await _viewModel.showColorServiceSetup();
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(context, e);
      }
    }
  }

  void _finishSetup() {
    if (widget.onComplete != null) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(true);
      }
      widget.onComplete?.call();
      return;
    }
    Navigator.of(context).pop(true);
  }

  void _skip() {
    if (widget.onComplete != null) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(false);
      }
      widget.onComplete?.call();
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return _AiServicePageScaffold(
          title: l10n.aiServiceColorRouteTitle,
          actions: [
            if (widget.onboardingMode)
              TextButton(
                onPressed: _viewModel.isSaving ? null : _skip,
                child: Text(l10n.skipForNow),
              ),
          ],
          children: [
            _AiServiceHeader(
              icon: Icons.verified_outlined,
              title: l10n.aiServiceColorRouteTitle,
              description: l10n.aiServiceSettingsDescription,
            ),
            const SizedBox(height: AppSpacing.s18),
            _buildColorServiceCard(),
          ],
        );
      },
    );
  }

  Widget _buildColorServiceCard() {
    final l10n = UserStorage.l10n;
    return _AiServiceOptionCard(
      icon: Icons.auto_awesome_rounded,
      iconColor: AppColors.primary,
      title: l10n.aiServiceColorRouteTitle,
      description: l10n.aiServiceSettingsDescription,
      showIntro: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_viewModel.showColorSetup) ...[
            SizedBox(
              height: AppSpacing.s48,
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed:
                    (_viewModel.isSaving || _viewModel.isColorConfigLoading)
                        ? null
                        : _showColorServiceSetup,
                iconAlignment: IconAlignment.end,
                icon: _viewModel.isColorConfigLoading
                    ? const SizedBox(
                        width: AppSpacing.s18,
                        height: AppSpacing.s18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.arrow_forward_rounded, size: AppControlSizes.iconMd),
                label: Text(l10n.enableAiService),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.s10),
                  ),
                  textStyle: AppTextStyles.size15
                      .copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ] else ...[
            ColorAuthSection(
              topUpConfig: _viewModel.colorTopUpConfig,
              onCredentialsReady: (baseUrl, apiKey, models) {
                _viewModel.setColorCredentials(baseUrl, apiKey, models);
                unawaited(_saveColorService(finish: false, showToast: false));
              },
              onLoginStateChanged: (isLoggedIn) {
                _viewModel.setColorLoginState(isLoggedIn);
              },
              onLogout: _clearColorService,
            ),
            if (_viewModel.isColorLoggedIn ||
                _viewModel.hasReadyCredentials ||
                _viewModel.isSaving) ...[
              const SizedBox(height: AppSpacing.s12),
              SizedBox(
                height: AppSpacing.s50,
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed:
                      _viewModel.hasReadyCredentials && !_viewModel.isSaving
                          ? _saveColorService
                          : null,
                  iconAlignment: IconAlignment.end,
                  icon: _viewModel.isSaving
                      ? SizedBox(
                          width: AppSpacing.s16,
                          height: AppSpacing.s16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : const Icon(Icons.arrow_forward_rounded, size: AppControlSizes.s22),
                  label: Text(l10n.setupModelConfigComplete),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: AppColors.iconBgLight,
                    disabledForegroundColor: AppColors.textTertiary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.s10),
                    ),
                    textStyle: AppTextStyles.size15
                        .copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _AiServicePageScaffold extends StatelessWidget {
  const _AiServicePageScaffold({
    required this.children,
    this.title,
    this.automaticallyImplyLeading = true,
    this.actions,
  });

  final String? title;
  final bool automaticallyImplyLeading;
  final List<Widget>? actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        elevation: 0,
        automaticallyImplyLeading: automaticallyImplyLeading,
        title: title == null ? null : Text(title!),
        actions: actions,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.s18, AppSpacing.s18,
                  AppSpacing.s18, AppSpacing.s32),
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

class _AiServiceHeader extends StatelessWidget {
  const _AiServiceHeader({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSurface(
            width: 42,
            height: 42,
            padding: EdgeInsets.zero,
            color: AppColors.primary.withValues(alpha: 0.1),
            radius: BorderRadius.circular(AppRadius.s12),
            child: Icon(icon, color: AppColors.primary, size: AppControlSizes.iconLg),
          ),
          const SizedBox(height: AppSpacing.s18),
          Text(
            title,
            style: AppTextStyles.size28.copyWith(
                height: 1.15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.s10),
          Text(
            description,
            style: AppTextStyles.size15
                .copyWith(height: 1.55, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _AiServiceSectionHeader extends StatelessWidget {
  const _AiServiceSectionHeader({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.size17.copyWith(
                height: 1.25,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.s6),
          Text(
            description,
            style: AppTextStyles.size13
                .copyWith(height: 1.45, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _AiServiceRouteCard extends StatelessWidget {
  const _AiServiceRouteCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.s14),
        onTap: onTap,
        child: _AiServiceOptionCard(
          icon: icon,
          iconColor: iconColor,
          title: title,
          description: description,
          trailing: const Icon(Icons.chevron_right_rounded),
          child: const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _AiServiceOptionCard extends StatelessWidget {
  const _AiServiceOptionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.child,
    this.trailing,
    this.showIntro = true,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final Widget child;
  final Widget? trailing;
  final bool showIntro;

  @override
  Widget build(BuildContext context) {
    final hasChild = child is! SizedBox || (child as SizedBox).child != null;
    return AppSurface(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s20),
      color: AppColors.cardBackground,
      radius: BorderRadius.circular(AppRadius.s14),
      border: Border.all(color: AppColors.border),
      boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showIntro) ...[
            Row(
              children: [
                AppSurface(
                  width: 38,
                  height: 38,
                  padding: EdgeInsets.zero,
                  color: iconColor.withValues(alpha: 0.1),
                  radius: BorderRadius.circular(AppRadius.s10),
                  child: Icon(icon, color: iconColor, size: AppControlSizes.s21),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.size18.copyWith(
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: AppSpacing.s8),
                  trailing!,
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            Text(
              description,
              style: AppTextStyles.size14
                  .copyWith(height: 1.55, color: AppColors.textSecondary),
            ),
            if (hasChild) const SizedBox(height: AppSpacing.s16),
          ],
          if (hasChild) child,
        ],
      ),
    );
  }
}
