import 'package:flutter/material.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class RatingCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const RatingCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final String subject = data['subject'] ?? 'Rating';
    final double score = (data['score'] as num?)?.toDouble() ?? 0.0;
    final double maxScore = (data['max_score'] as num?)?.toDouble() ?? 5.0;
    final String? comment = data['comment'];

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  subject,
                  style: AppTextStyles.size17.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              AppSurface(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8, vertical: AppSpacing.s4),
                color: AppColors.warning.withValues(alpha: 0.1),
                radius: BorderRadius.circular(AppRadius.s8),
                child: Text(
                  '$score / $maxScore',
                  style: AppTextStyles.size12.copyWith(
                      fontWeight: FontWeight.bold, color: AppColors.warning),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          // Star rating visualization
          Row(
            children: List.generate(5, (index) {
              // Normalize score to 5 stars
              final normalizedScore = (score / maxScore) * 5;
              if (index < normalizedScore.floor()) {
                return Icon(Icons.star,
                    color: AppColors.warning, size: AppControlSizes.iconMd);
              } else if (index < normalizedScore &&
                  (normalizedScore - index) >= 0.5) {
                return Icon(Icons.star_half,
                    color: AppColors.warning, size: AppControlSizes.iconMd);
              } else {
                return Icon(Icons.star_border,
                    color: AppColors.warning, size: AppControlSizes.iconMd);
              }
            }),
          ),
          if (comment != null) ...[
            const SizedBox(height: AppSpacing.s12),
            Text(
              comment,
              style: AppTextStyles.size15.copyWith(
                  color: AppColors.textSecondary, fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
    );
  }
}
