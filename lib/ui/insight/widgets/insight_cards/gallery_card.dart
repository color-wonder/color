import 'package:flutter/material.dart';
import 'package:color/ui/core/widgets/local_image.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

const _galleryScrim = Color(0x99000000); // health-guard: allow 图集卡片图片遮罩固定半透明黑
const _galleryInk = Colors.white; // health-guard: allow 图集卡片遮罩文字固定白

class ChronicleImage {
  final String url;
  final String label;

  ChronicleImage({required this.url, required this.label});

  factory ChronicleImage.fromJson(Map<String, dynamic> json) {
    return ChronicleImage(
      url: json['url'] as String? ?? '',
      label: json['label'] as String? ?? '',
    );
  }
}

class GalleryCard extends StatelessWidget {
  final String title;
  final String headline;
  final List<ChronicleImage> images;
  final String? content;
  final String? insight;
  final VoidCallback? onTap;

  const GalleryCard({
    super.key,
    required this.title,
    required this.headline,
    this.images = const [],
    this.content,
    this.insight,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AppSurface(
        padding: const EdgeInsets.all(AppSpacing.s24),
        color: AppColors.cardBackground,
        radius: BorderRadius.circular(AppRadius.s20),
        boxShadow: [
            BoxShadow(
              color: AppColors.shadowCard,
              blurRadius: 16,
              offset: const Offset(0, 2),
            ),
          ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            Text(
              title,
              style: AppTextStyles.size18.copyWith(
                  fontFamily: 'PingFang SC',
                  fontWeight: FontWeight.w500,
                  height: 28 / 18,
                  letterSpacing: -0.15,
                  color: AppColors.textPrimary),
            ),

            // Subtitle (headline)
            Text(
              headline,
              style: AppTextStyles.size14.copyWith(
                  fontFamily: 'PingFang SC',
                  fontWeight: FontWeight.w400,
                  height: 20 / 14,
                  letterSpacing: -0.15,
                  color: AppColors.textTertiary),
            ),
            const SizedBox(height: AppSpacing.s15),

            // Images Carousel
            if (images.isNotEmpty) ...[
              SizedBox(
                height: AppSpacing.s220,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: images.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: AppSpacing.s12),
                  itemBuilder: (context, index) {
                    return SizedBox(
                      width: AppSpacing.s280,
                      child: _buildImageItem(context, images[index]),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
            ],

            // Content
            if (content != null)
              Text(
                content!,
                style: AppTextStyles.size15
                    .copyWith(color: AppColors.textSecondary, height: 1.6),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageItem(BuildContext context, ChronicleImage image) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.s16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Image
          LocalImage(
            url: image.url,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: AppColors.background,
                padding: const EdgeInsets.all(AppSpacing.s4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.image_not_supported_outlined,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      error.toString(),
                      style: AppTextStyles.size8
                          .copyWith(color: AppColors.textTertiary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),

          // Gradient Overlay & Label
          Positioned(
            bottom: 12,
            left: 12,
            right: 12, // Constrain width
            child: AppSurface(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s10, vertical: AppSpacing.s6),
              color: _galleryScrim,
              radius: BorderRadius.circular(AppRadius.s8),
              child: Text(
                image.label,
                style: AppTextStyles.size12
                    .copyWith(color: _galleryInk, fontWeight: FontWeight.w500),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
