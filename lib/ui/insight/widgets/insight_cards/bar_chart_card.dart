import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:color/ui/core/widgets/emoji_icon.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/color_utils.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class BarItem {
  final String label;
  final double value;
  final String? icon;
  final String? color;
  final bool isHighlight;

  BarItem({
    required this.label,
    required this.value,
    this.icon,
    this.color,
    this.isHighlight = false,
  });

  factory BarItem.fromJson(Map<String, dynamic> json) {
    return BarItem(
      label: json['label'] as String? ?? '',
      value: (json['value'] as num? ?? 0).toDouble(),
      icon: json['icon'] as String?,
      color: json['color'] as String?,
      isHighlight: json['is_highlight'] as bool? ?? false,
    );
  }
}

class BarChartCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String unit;
  final List<BarItem> items;
  final String? insight;
  final VoidCallback? onTap;

  const BarChartCard({
    super.key,
    required this.title,
    this.subtitle,
    this.unit = '',
    this.items = const [],
    this.insight,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    double maxY = items.isNotEmpty
        ? items.map((e) => e.value).reduce((a, b) => a > b ? a : b)
        : 10;
    if (maxY == 0) maxY = 1;

    return GestureDetector(
      onTap: onTap,
      child: AppSurface(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16, AppSpacing.s20, AppSpacing.s16, AppSpacing.s20),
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
          children: [
            // Title
            SizedBox(
              height: AppSpacing.s28,
              child: Text(
                title,
                style: AppTextStyles.size18.copyWith(
                    fontFamily: 'PingFang SC',
                    fontWeight: FontWeight.w500,
                    height: 28 / 18,
                    letterSpacing: -0.44,
                    color: AppColors.textPrimary),
              ),
            ),

            // Subtitle
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.s8),
              Text(
                subtitle!,
                style: AppTextStyles.size14.copyWith(
                    fontFamily: 'PingFang SC',
                    fontWeight: FontWeight.w400,
                    height: 20 / 14,
                    letterSpacing: -0.15,
                    color: AppColors.textTertiary),
              ),
            ],
            const SizedBox(height: AppSpacing.s24),

            // Items
            ...items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isLast = index == items.length - 1;
              final percent = (item.value / maxY).clamp(0.0, 1.0);
              final barColor = item.color != null
                  ? parseHexColor(item.color)
                  : AppColors.primary;

              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.s24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Emoji icon container
                    if (item.icon != null) ...[
                      AppSurface(
                        width: 40,
                        height: 40,
                        padding: EdgeInsets.zero,
                        color: AppColors.iconBgLight,
                        radius: BorderRadius.circular(AppRadius.s10),
                        child: Center(
                          child: EmojiIcon(
                            emoji: item.icon!,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                    ],

                    // Label + bar + value
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Label and value row
                          SizedBox(
                            height: AppSpacing.s20,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  item.label,
                                  style: AppTextStyles.size14.copyWith(
                                      fontFamily: 'PingFang SC',
                                      fontWeight: FontWeight.w400,
                                      height: 20 / 14,
                                      letterSpacing: -0.15,
                                      color: AppColors.textSecondary),
                                ),
                                Text(
                                  '${item.value % 1 == 0 ? item.value.toInt() : item.value}$unit',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    height: 20 / 14,
                                    letterSpacing: -0.15,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s8),

                          // Progress bar
                          SizedBox(
                            height: AppSpacing.s6,
                            child: Stack(
                              children: [
                                AppSurface(
                                  padding: EdgeInsets.zero,
                                  color: AppColors.border,
                                  radius: BorderRadius.circular(AppRadius.s3),
                                ),
                                FractionallySizedBox(
                                  widthFactor: percent,
                                  child: AppSurface(
                                    padding: EdgeInsets.zero,
                                    color: barColor,
                                    radius: BorderRadius.circular(AppRadius.s3),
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
            }),
          ],
        ),
      ),
    );
  }
}
