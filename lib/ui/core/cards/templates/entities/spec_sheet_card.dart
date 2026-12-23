import 'package:flutter/material.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:color/ui/core/widgets/local_image.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class SpecSheetCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const SpecSheetCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final String title = data['title'] ?? data['name'] ?? 'Item Details';
    final String? imageUrl = data['image_url'];
    final Map<String, dynamic> specs = data['specs'] ?? {};

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail
              AppSurface(
                width: 80,
                height: 80,
                clipBehavior: Clip.antiAlias,
                padding: EdgeInsets.zero,
                color: AppColors.background,
                radius: BorderRadius.circular(AppRadius.s12),
                border: Border.all(
                      color: AppColors.cardBackground.withValues(alpha: 0.5)),
                boxShadow: [
                    BoxShadow(
                      color: AppColors.shadowLight.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                child: imageUrl != null
                    ? LocalImage(url: imageUrl, fit: BoxFit.cover)
                    : Center(
                        child: Icon(Icons.inventory_2_outlined,
                            color: AppColors.textTertiary, size: AppControlSizes.s32)),
              ),
              const SizedBox(width: AppSpacing.s16),

              // Title & Main Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.size18.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                          height: 1.2),
                    ),
                    // Check if there's a primary subtitle or description
                    if (data['subtitle'] != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s4),
                        child: Text(
                          data['subtitle'],
                          style: AppTextStyles.size13
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (specs.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s16),
            Divider(height: 1, thickness: 0.5, color: AppColors.border),
            const SizedBox(height: AppSpacing.s16),

            // Spec Grid using Wrap for flexibility or GridView
            // Using Wrap with width constrained children to simulate a grid is often safer in ListViews
            LayoutBuilder(
              builder: (context, constraints) {
                final double itemWidth =
                    (constraints.maxWidth - 16) / 2; // 2 columns
                return Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  children: specs.entries.map((entry) {
                    return SizedBox(
                      width: itemWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.key.toString().toUpperCase(),
                            style: AppTextStyles.size11.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textTertiary,
                                letterSpacing: 0.5),
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          Text(
                            entry.value.toString(),
                            style: AppTextStyles.size15.copyWith(
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ]
        ],
      ),
    );
  }
}
