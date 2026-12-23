import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class LinkCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const LinkCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final String url = data['url'] ?? '';
    final String domain = data['domain'] ?? Uri.tryParse(url)?.host ?? '';
    final String? title = data['title'];

    return GlassCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.size17.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                        height: 1.3),
                  ),
                const SizedBox(height: AppSpacing.s8),
                GestureDetector(
                  onTap: url.isNotEmpty ? () => _openUrl(url) : null,
                  child: Row(
                    children: [
                      AppSurface(
                        padding: const EdgeInsets.all(AppSpacing.s4),
                        color: AppColors.iconBgLight,
                        radius: BorderRadius.circular(AppRadius.s4),
                        child: Icon(Icons.link,
                            size: AppControlSizes.s12, color: AppColors.accentBlue),
                      ),
                      const SizedBox(width: AppSpacing.s6),
                      Text(
                        domain.toUpperCase(),
                        style: AppTextStyles.size12.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.accentBlue),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
