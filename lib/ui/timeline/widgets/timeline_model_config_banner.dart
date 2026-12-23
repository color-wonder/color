import 'package:flutter/material.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class TimelineModelConfigBanner extends StatefulWidget {
  const TimelineModelConfigBanner({super.key, required this.onConfigureTap});

  final Future<void> Function() onConfigureTap;

  @override
  State<TimelineModelConfigBanner> createState() =>
      _TimelineModelConfigBannerState();
}

class _TimelineModelConfigBannerState extends State<TimelineModelConfigBanner>
    with WidgetsBindingObserver {
  bool _showBanner = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    EventBusService.instance.addHandler(
      EventBusMessageType.llmConfigChanged,
      _handleLLMConfigChanged,
    );
    _checkModelConfig();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    EventBusService.instance.removeHandler(
      EventBusMessageType.llmConfigChanged,
      _handleLLMConfigChanged,
    );
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkModelConfig();
    }
  }

  Future<void> _checkModelConfig() async {
    final configs = await UserStorage.getLLMConfigs();
    final hasValid = configs.any((c) => c.isValid);
    if (mounted && !hasValid != _showBanner) {
      setState(() => _showBanner = !hasValid);
    }
  }

  void _handleLLMConfigChanged(EventBusMessage message) {
    if (!mounted) return;
    if (message is LLMConfigChangedMessage) {
      final shouldShowBanner = !message.hasValidConfig;
      if (_showBanner != shouldShowBanner) {
        setState(() => _showBanner = shouldShowBanner);
      }
    }
    _checkModelConfig();
  }

  Future<void> _openModelConfig() async {
    await widget.onConfigureTap();
    await _checkModelConfig();
  }

  @override
  Widget build(BuildContext context) {
    if (!_showBanner) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s24, AppSpacing.s12, AppSpacing.s24, AppSpacing.s12),
      child: GestureDetector(
        onTap: _openModelConfig,
        child: AppSurface(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16, vertical: AppSpacing.s14),
          radius: BorderRadius.circular(AppRadius.s16),
          border: Border.all(
              color: AppColors.cardBackground.withValues(alpha: 0.6),
              width: 0.5,
            ),
          boxShadow: [
              BoxShadow(
                color: AppColors.shadowCard,
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 2),
              ),
            ],
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.cardBackground.withValues(alpha: 0.92),
                AppColors.cardBackground.withValues(alpha: 0.82),
              ],
            ),
          child: Row(
            children: [
              AppSurface(
                width: 36,
                height: 36,
                padding: EdgeInsets.zero,
                radius: BorderRadius.circular(AppRadius.s10),
                gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary,
                      AppColors.primaryDark,
                    ],
                  ),
                child: Icon(
                  Icons.auto_awesome,
                  size: AppControlSizes.s18,
                  color: AppColors.onPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      UserStorage.l10n.configureNow,
                      style: AppTextStyles.size14.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          letterSpacing: 0),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      UserStorage.l10n.modelNotConfiguredBanner,
                      style: AppTextStyles.size12.copyWith(
                          color: AppColors.textSecondary.withValues(alpha: 0.9),
                          height: 1.3),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              AppSurface(
                width: 28,
                height: 28,
                padding: EdgeInsets.zero,
                color: AppColors.primary.withValues(alpha: 0.1),
                radius: BorderRadius.circular(AppRadius.s8),
                child: Icon(
                  Icons.arrow_forward_ios,
                  size: AppControlSizes.s12,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
