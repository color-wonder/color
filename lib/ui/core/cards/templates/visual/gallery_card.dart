import 'package:flutter/material.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:color/ui/core/widgets/local_image.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

const _overlayScrim = Colors.black54; // health-guard: allow 图集 +N 遮罩固定半透明黑
const _overlayInk = Colors.white; // health-guard: allow 图集 +N 文字固定白

class GalleryCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const GalleryCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final List<String> imageUrls =
        (data['image_urls'] as List<dynamic>?)?.cast<String>() ?? [];
    final String? title =
        data['title'] is String && (data['title'] as String).isNotEmpty
            ? data['title'] as String
            : null;

    if (imageUrls.isEmpty) {
      return GlassCard(
        onTap: onTap,
        child: Center(child: Text(UserStorage.l10n.noImages)),
      );
    }

    return GlassCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGrid(imageUrls),
          if (title != null)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Text(
                title,
                style: AppTextStyles.size17.copyWith(
                    fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGrid(List<String> imageUrls) {
    int count = imageUrls.length;
    if (count == 1) {
      return SizedBox(
        height: AppSpacing.s180,
        width: double.infinity,
        child: _buildImage(imageUrls[0]),
      );
    }

    if (count == 2) {
      return SizedBox(
        height: AppSpacing.s180,
        child: Row(
          children: [
            Expanded(child: _buildImage(imageUrls[0])),
            const SizedBox(width: AppSpacing.s2),
            Expanded(child: _buildImage(imageUrls[1])),
          ],
        ),
      );
    }

    if (count == 3) {
      return SizedBox(
        height: AppSpacing.s320,
        child: Column(
          children: [
            Expanded(child: _buildImage(imageUrls[0])),
            const SizedBox(height: AppSpacing.s2),
            Expanded(
              child: Row(
                children: [
                  Expanded(child: _buildImage(imageUrls[1])),
                  const SizedBox(width: AppSpacing.s2),
                  Expanded(child: _buildImage(imageUrls[2])),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // 4+
    return SizedBox(
      height: AppSpacing.s240,
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(child: _buildImage(imageUrls[0])),
                const SizedBox(width: AppSpacing.s2),
                Expanded(child: _buildImage(imageUrls[1])),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          Expanded(
            child: Row(
              children: [
                Expanded(child: _buildImage(imageUrls[2])),
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildImage(
                          imageUrls[count > 3 ? 3 : 0]), // Safety check index
                      if (count > 4)
                        Container(
                          color: _overlayScrim,
                          child: Center(
                            child: Text(
                              '+${count - 4}',
                              style: AppTextStyles.size20.copyWith(
                                  color: _overlayInk,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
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

  Widget _buildImage(String url) {
    return Container(
      color: AppColors.background,
      child: LocalImage(
        url: url,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => Center(
            child: Icon(Icons.broken_image, color: AppColors.textTertiary)),
      ),
    );
  }
}
