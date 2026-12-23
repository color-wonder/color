import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:color/ui/core/cards/style/timeline_theme.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

const _previewInk = Colors.white; // health-guard: allow 分享预览深色舞台固定白
const _previewShadow = Colors.black; // health-guard: allow 分享预览固定黑阴影
const _previewShadowSoft = Colors.black26; // health-guard: allow 分享预览固定浅黑阴影

class SharePreviewDialog extends StatelessWidget {
  final Uint8List imageBytes;
  final VoidCallback onShare;
  final VoidCallback onCancel;

  /// Callback to toggle between card style and detail style.
  /// If null, the toggle button is hidden.
  final VoidCallback? onToggleStyle;

  /// Whether the current preview is in detail (long image) style.
  final bool isDetailStyle;

  /// Callback to toggle branding (C.O.L.O.R. watermark).
  final VoidCallback? onToggleBranding;

  /// Whether branding is currently shown.
  final bool showBranding;

  const SharePreviewDialog({
    super.key,
    required this.imageBytes,
    required this.onShare,
    required this.onCancel,
    this.onToggleStyle,
    this.isDetailStyle = false,
    this.onToggleBranding,
    this.showBranding = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s24, vertical: AppSpacing.s40),
        child: TweenAnimationBuilder<double>(
          duration: AppDurations.ms500,
          curve: Curves.easeOutCubic,
          tween: Tween(begin: 0.0, end: 1.0),
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(0, 30 * (1 - value)),
              child: Opacity(
                opacity: value,
                child: child,
              ),
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Preview Title
              Container(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
                child: Text(
                  l10n.sharePreviewTitle,
                  style: TimelineTheme.typography.title.copyWith(
                    color: _previewInk,
                    fontSize: 20,
                    shadows: [
                      const Shadow(
                        color: _previewShadowSoft,
                        offset: Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),

              // Image Preview
              Flexible(
                child: AppSurface(
                  padding: EdgeInsets.zero,
                  color: Colors.transparent,
                  radius: BorderRadius.circular(AppRadius.s24),
                  boxShadow: [
                      BoxShadow(
                        color: _previewShadow.withValues(alpha: 0.3),
                        blurRadius: 30,
                        offset: const Offset(0, 15),
                      ),
                    ],
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.s24),
                    child: Image.memory(
                      imageBytes,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.s32),

              // Action Buttons — equal width distribution
              Row(
                children: [
                  Expanded(
                    child: _buildButton(
                      onTap: onCancel,
                      icon: Icons.close_rounded,
                      label: l10n.cancel,
                    ),
                  ),
                  if (onToggleStyle != null)
                    Expanded(
                      child: _buildButton(
                        onTap: onToggleStyle!,
                        icon: isDetailStyle
                            ? Icons.crop_square_rounded
                            : Icons.article_outlined,
                        label: isDetailStyle
                            ? l10n.shareCardStyle
                            : l10n.shareDetailStyle,
                      ),
                    ),
                  if (onToggleBranding != null)
                    Expanded(
                      child: _buildButton(
                        onTap: onToggleBranding!,
                        icon: showBranding
                            ? Icons.bookmark_remove_outlined
                            : Icons.bookmark_add_outlined,
                        label: showBranding
                            ? l10n.shareHideBranding
                            : l10n.shareShowBranding,
                      ),
                    ),
                  Expanded(
                    child: _buildButton(
                      onTap: onShare,
                      icon: Icons.share_rounded,
                      label: l10n.shareNow,
                      isPrimary: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton({
    required VoidCallback onTap,
    required IconData icon,
    required String label,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  isPrimary ? _previewInk : _previewInk.withValues(alpha: 0.15),
              border: isPrimary
                  ? null
                  : Border.all(
                      color: _previewInk.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
              boxShadow: isPrimary
                  ? [
                      BoxShadow(
                        color: _previewInk.withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            child: Icon(
              icon,
              color: isPrimary ? AppColors.primary : _previewInk,
              size: AppControlSizes.s22,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            label,
            style: AppTextStyles.size11.copyWith(
                color: _previewInk.withValues(alpha: 0.9),
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
