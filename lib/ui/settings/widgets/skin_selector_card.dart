import 'package:flutter/material.dart';
import 'package:color/domain/models/app_skin.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/utils/durations.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

/// Preview colors for the skin capsules. These intentionally do not follow
/// [AppColors] so each capsule always shows what its skin looks like.
const Color _defaultSkinDotPrimary =
    Color(0xFF5B6CFF); // health-guard: allow 皮肤预览固定配色
const Color _defaultSkinDotAccent =
    Color(0xFFA5B4FC); // health-guard: allow 皮肤预览固定配色
const Color _eyeCareSkinDotPrimary =
    Color(0xFF2F5D4B); // health-guard: allow 皮肤预览固定配色
const Color _eyeCareSkinDotAccent =
    Color(0xFFC87A3B); // health-guard: allow 皮肤预览固定配色
const Color _nightSkinDotPrimary =
    Color(0xFF0B1020); // health-guard: allow 皮肤预览固定配色
const Color _nightSkinDotAccent =
    Color(0xFF93A4FF); // health-guard: allow 皮肤预览固定配色
const Color _nightSkinDotOutline =
    Color(0xFF5D70A0); // health-guard: allow 皮肤预览固定配色

/// Skin picker card shown at the top of the personal center sheet:
/// title + 默认 / 护眼 / 黑夜 capsules. Selecting a capsule applies the skin
/// immediately; the caller handles saving the preference.
///
/// Selecting a capsule only reports the choice through [onSelected]; saving
/// the preference and applying the palette are handled by the caller.
class SkinSelectorCard extends StatelessWidget {
  const SkinSelectorCard({
    super.key,
    required this.selectedSkin,
    required this.onSelected,
    this.followSystem = false,
    this.onFollowSystemSelected,
  });

  /// The currently active skin selection.
  final AppSkin selectedSkin;

  final ValueChanged<AppSkin> onSelected;

  /// Whether the "follow system" capsule is the active choice.
  final bool followSystem;

  /// Called when the user taps the "follow system" capsule. When null the
  /// capsule is still shown but does nothing.
  final VoidCallback? onFollowSystemSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return AppSurface(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20, AppSpacing.s18, AppSpacing.s20, AppSpacing.s18),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.palette_outlined,
                color: AppColors.primary,
                size: AppControlSizes.iconLg,
              ),
              const SizedBox(width: AppSpacing.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.skinSectionTitle,
                      style: AppTextStyles.size16.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _SkinOption(
                key: const Key('skin_option_follow_system'),
                label: l10n.skinFollowSystemName,
                selected: followSystem,
                dotPrimary: _nightSkinDotPrimary,
                dotAccent: _eyeCareSkinDotPrimary,
                dotOutline: _nightSkinDotOutline,
                onTap: () => onFollowSystemSelected?.call(),
              ),
              _SkinOption(
                label: l10n.skinDefaultName,
                selected: !followSystem && selectedSkin == AppSkin.classic,
                dotPrimary: _defaultSkinDotPrimary,
                dotAccent: _defaultSkinDotAccent,
                onTap: () => onSelected(AppSkin.classic),
              ),
              _SkinOption(
                label: l10n.skinEyeCareName,
                selected: !followSystem && selectedSkin == AppSkin.eyeCare,
                dotPrimary: _eyeCareSkinDotPrimary,
                dotAccent: _eyeCareSkinDotAccent,
                onTap: () => onSelected(AppSkin.eyeCare),
              ),
              _SkinOption(
                label: l10n.skinNightName,
                selected: !followSystem && selectedSkin == AppSkin.night,
                dotPrimary: _nightSkinDotPrimary,
                dotAccent: _nightSkinDotAccent,
                dotOutline: _nightSkinDotOutline,
                onTap: () => onSelected(AppSkin.night),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SkinOption extends StatelessWidget {
  const _SkinOption({
    super.key,
    required this.label,
    required this.selected,
    required this.dotPrimary,
    required this.dotAccent,
    required this.onTap,
    this.dotOutline,
  });

  final String label;
  final bool selected;
  final Color dotPrimary;
  final Color dotAccent;
  final Color? dotOutline;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final capsuleColor =
        selected ? AppColors.iconBgLight : AppColors.background;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: AnimatedContainer(
            duration: AppDurations.ms180,
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s11, vertical: AppSpacing.s9),
            decoration: BoxDecoration(
              color: capsuleColor,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
                width: selected ? 1.4 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SkinSwatch(
                  primary: dotPrimary,
                  accent: dotAccent,
                  ringColor: capsuleColor,
                  outlineColor: dotOutline,
                ),
                const SizedBox(width: AppSpacing.s6),
                Text(
                  label,
                  maxLines: 1,
                  style: AppTextStyles.size13.copyWith(
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary),
                ),
                const SizedBox(width: AppSpacing.s4),
                SizedBox(
                  width: AppSpacing.s15,
                  height: AppSpacing.s15,
                  child: selected
                      ? Icon(
                          Icons.check_circle_rounded,
                          size: AppControlSizes.s15,
                          color: AppColors.primary,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two-tone dot used inside a skin capsule: a main brand dot with a smaller
/// accent dot tucked into its lower-right corner. [outlineColor] adds a thin
/// rim so a very dark main dot stays visible on dark capsules.
class _SkinSwatch extends StatelessWidget {
  const _SkinSwatch({
    required this.primary,
    required this.accent,
    required this.ringColor,
    this.outlineColor,
  });

  final Color primary;
  final Color accent;
  final Color ringColor;
  final Color? outlineColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSpacing.s17,
      height: AppSpacing.s17,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 15,
            height: 15,
            decoration: BoxDecoration(
              color: primary,
              shape: BoxShape.circle,
              border: outlineColor == null
                  ? null
                  : Border.all(color: outlineColor!, width: 1.2),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 8.5,
              height: 8.5,
              decoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
                border: Border.all(color: ringColor, width: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
