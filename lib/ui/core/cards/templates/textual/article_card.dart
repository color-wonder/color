import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:color/ui/core/widgets/local_image.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

class ArticleCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const ArticleCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final String title = data['title'] ?? 'Article';
    final String body = data['body'] ?? '';
    final String? imageUrl = data['image_url'];

    return GlassCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Cover Image (if available) - Full width
          if (imageUrl != null && imageUrl.isNotEmpty)
            SizedBox(
              height: AppSpacing.s160,
              width: double.infinity,
              child: LocalImage(
                url: imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Container(color: AppColors.border),
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(AppSpacing.s20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 2. Title - Headline style
                Text(
                  title,
                  style: AppTextStyles.size18.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5),
                ),
                const SizedBox(height: AppSpacing.s12),

                // 3. Body - Long-form text style
                // 3. Body - Markdown content
                MarkdownBody(
                  data: body,
                  styleSheet: MarkdownStyleSheet(
                    p: AppTextStyles.size15
                        .copyWith(height: 1.6, color: AppColors.textSecondary),
                    // Add other styles as needed to match the app's theme
                    h1: AppTextStyles.size18.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary),
                    h2: AppTextStyles.size16.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary),
                    h3: AppTextStyles.size15.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary),
                    blockquote: AppTextStyles.plain.copyWith(
                        color: AppColors.textSecondary,
                        fontStyle: FontStyle.italic),
                    code: AppTextStyles.plain.copyWith(
                        backgroundColor: AppColors.background,
                        color: AppColors.textPrimary,
                        fontFamily: 'monospace'),
                    codeblockDecoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(AppRadius.s8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
