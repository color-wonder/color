import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:color/domain/models/tag_model.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

class SnippetCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const SnippetCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final String text = data['text'] ?? '';
    final String style = data['style'] ?? 'default';
    final List<String> tags =
        (data['tags'] as List<dynamic>?)?.cast<String>() ?? [];

    return SizedBox(
      width: double.infinity,
      child: GlassCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MarkdownBody(
              data: text,
              softLineBreak: true,
              styleSheet: MarkdownStyleSheet(
                p: _getTextStyle(style),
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
            if (tags.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s12),
              Wrap(
                spacing: 8,
                children: tags
                    .map((tag) => Text(
                          displayTagName(tag),
                          style: AppTextStyles.size14.copyWith(
                              fontFamily: 'PingFang SC',
                              fontWeight: FontWeight.w400,
                              color: AppColors.primary),
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  TextStyle _getTextStyle(String style) {
    switch (style) {
      case 'mono':
        return AppTextStyles.size15.copyWith(
            fontFamily: 'monospace',
            height: 1.5,
            color: AppColors.textSecondary);
      case 'handwritten':
        return AppTextStyles.size18.copyWith(
            fontStyle: FontStyle.italic,
            height: 1.4,
            color: AppColors.textPrimary);
      default:
        return AppTextStyles.size15.copyWith(
            fontFamily: 'PingFang SC',
            fontWeight: FontWeight.w400,
            height: 1.6,
            color: AppColors.textSecondary);
    }
  }
}
