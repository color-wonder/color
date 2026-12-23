import 'package:flutter/material.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/color_utils.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

const _unsetColor = Color(0xFF000000); // health-guard: allow 判断数据默认黑色占位哨兵

class CompositionItem {
  final String label;
  final double percentage;
  final Color color;

  CompositionItem({
    required this.label,
    required this.percentage,
    required this.color,
  });

  factory CompositionItem.fromJson(Map<String, dynamic> json) {
    return CompositionItem(
      label: json['label'] as String? ?? 'Unknown',
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
      color: parseHexColor(json['color'], fallback: AppColors.textTertiary),
    );
  }
}

class HeadlineItem {
  final String text;
  final Color? color;

  HeadlineItem({required this.text, this.color});

  factory HeadlineItem.fromJson(Map<String, dynamic> json) {
    // Support both {"text": "..."} and {"label": "...", "value": "..."}
    final text = json['text'] as String? ??
        (json['label'] != null && json['value'] != null
            ? '${json['label']}: ${json['value']}'
            : json['label'] as String? ?? '');
    return HeadlineItem(
      text: text,
      color: json['color'] != null
          ? parseHexColor(json['color'], fallback: AppColors.textTertiary)
          : null,
    );
  }
}

class CompositionCard extends StatelessWidget {
  final String title;
  final String? badge;
  final List<HeadlineItem> headlineItems;
  final List<CompositionItem> items;
  final String? footer;
  final String? insight;
  final VoidCallback? onTap;

  const CompositionCard({
    super.key,
    required this.title,
    this.badge,
    this.headlineItems = const [],
    this.items = const [],
    this.footer,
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
              color: AppColors.shadowCard, // subtle shadow
              blurRadius: 16,
              offset: const Offset(0, 2),
            ),
          ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header Row
            SizedBox(
              height: AppSpacing.s20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: AppTextStyles.size14.copyWith(
                          fontFamily: 'PingFang SC',
                          fontWeight: FontWeight.w500,
                          height: 20 / 14,
                          letterSpacing: -0.15,
                          color: AppColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (badge != null)
                    Text(
                      badge!,
                      style: AppTextStyles.size14.copyWith(
                          fontFamily: 'PingFang SC',
                          fontWeight: FontWeight.w400,
                          height: 20 / 14,
                          letterSpacing: -0.15,
                          color: AppColors.textPrimary),
                    ),
                ],
              ),
            ),

            // Headline
            if (headlineItems.isNotEmpty &&
                headlineItems.any((h) => h.text.isNotEmpty)) ...[
              RichText(
                text: TextSpan(
                  style: AppTextStyles.size22.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      height: 1.3),
                  children: headlineItems
                      .where((item) => item.text.isNotEmpty)
                      .map((item) {
                    return TextSpan(
                      text: item.text,
                      style: AppTextStyles.plain.copyWith(
                        color: item.color ?? AppColors.textPrimary,
                        fontWeight:
                            item.color != null && item.color != _unsetColor
                                ? FontWeight.bold
                                : FontWeight.w600,
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.s6),
            ],

            // Progress Bar
            const SizedBox(height: AppSpacing.s12),
            _buildProgressBar(),

            const SizedBox(height: AppSpacing.s16),

            // Items Legend
            _buildLegendGrid(),

            // Footer
            if (footer != null) ...[
              const SizedBox(height: AppSpacing.s16),
              SizedBox(
                height: AppSpacing.s20,
                child: Row(
                  children: [
                    const Text('🔥', style: AppTextStyles.size18),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(
                      child: Text(
                        footer!,
                        style: AppTextStyles.size14.copyWith(
                            fontFamily: 'PingFang SC',
                            fontWeight: FontWeight.w400,
                            height: 20 / 14,
                            letterSpacing: -0.15,
                            color: AppColors.textTertiary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    if (items.isEmpty) return const SizedBox.shrink();

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.s12),
      child: Container(
        height: 24, // Thicker bar
        color: AppColors.background, // Background track
        child: Row(
          children: items.map((item) {
            final flex = (item.percentage * 10).round();
            if (flex <= 0) return const SizedBox.shrink();
            return Flexible(
              flex: flex,
              child: Container(
                color: item.color,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildLegendGrid() {
    if (items.isEmpty) return const SizedBox.shrink();

    // Responsive 2-column layout usually works best for mobile
    return Wrap(
      spacing: 16,
      runSpacing: 12,
      children: items.map((item) {
        // approx 45% width for 2 columns with spacing
        return FractionallySizedBox(
          widthFactor: 0.45,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: item.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Text(
                  '${item.label} (${item.percentage.toInt()}%)',
                  style: AppTextStyles.size13.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
