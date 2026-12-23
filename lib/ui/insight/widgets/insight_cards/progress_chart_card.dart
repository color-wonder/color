import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/color_utils.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class ProgressItem {
  final String label;
  final double value;
  final String color;

  ProgressItem({
    required this.label,
    required this.value,
    required this.color,
  });

  factory ProgressItem.fromJson(Map<String, dynamic> json) {
    return ProgressItem(
      label: json['label'] as String? ?? '',
      value: (json['value'] as num? ?? 0).toDouble(),
      color: json['color'] as String? ?? '#E2E8F0',
    );
  }
}

class ProgressChartCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final double current;
  final double target;
  final String? centerText;
  final List<ProgressItem> items;
  final String? insight;
  final VoidCallback? onTap;

  const ProgressChartCard({
    super.key,
    required this.title,
    this.subtitle,
    this.current = 0,
    this.target = 100,
    this.centerText,
    this.items = const [],
    this.insight,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AppSurface(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16, AppSpacing.s24, AppSpacing.s24, AppSpacing.s24),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Left: Ring chart (100×100, offset left by -8)
                Transform.translate(
                  offset: const Offset(-8, 0),
                  child: SizedBox(
                    width: AppSpacing.s100,
                    height: AppSpacing.s100,
                    child: Stack(
                      children: [
                        PieChart(
                          PieChartData(
                            sectionsSpace: 0,
                            centerSpaceRadius: 32,
                            startDegreeOffset: -90,
                            sections: _buildSections(),
                          ),
                        ),
                        Center(
                          child: Text(
                            centerText ??
                                '${((current / target) * 100).toInt()}%',
                            style: GoogleFonts.inter(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              height: 36 / 24,
                              letterSpacing: 0.4,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s16),

                // Right: Title + subtitle + legend
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title
                      Text(
                        title,
                        style: AppTextStyles.size16.copyWith(
                            fontFamily: 'PingFang SC',
                            fontWeight: FontWeight.w500,
                            height: 24 / 16,
                            letterSpacing: -0.31,
                            color: AppColors.textPrimary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      // Subtitle
                      if (subtitle != null) ...[
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          subtitle!,
                          style: AppTextStyles.size14.copyWith(
                              fontFamily: 'PingFang SC',
                              fontWeight: FontWeight.w400,
                              height: 20 / 14,
                              letterSpacing: -0.15,
                              color: AppColors.textPrimary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],

                      // Legend items
                      if (items.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.s12),
                        ...items.map((item) => Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.s6),
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: parseHexColor(item.color,
                                          fallback: AppColors.border),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.s8),
                                  Expanded(
                                    child: Text(
                                      '${item.label} (${item.value.toInt()})',
                                      style: AppTextStyles.size12.copyWith(
                                          fontFamily: 'PingFang SC',
                                          fontWeight: FontWeight.w400,
                                          height: 16 / 12,
                                          letterSpacing: 0,
                                          color: AppColors.textTertiary),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ],
                  ),
                ),
              ], // end Row children
            ), // end Row
          ], // end Column children
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildSections() {
    if (items.isNotEmpty) {
      return items.map((item) {
        return PieChartSectionData(
          color: parseHexColor(item.color, fallback: AppColors.border),
          value: item.value,
          title: '',
          radius: 10,
          showTitle: false,
        );
      }).toList();
    }

    final remainder = target - current;
    return [
      PieChartSectionData(
        color: AppColors.primary,
        value: current,
        title: '',
        radius: 10,
        showTitle: false,
      ),
      if (remainder > 0)
        PieChartSectionData(
          color: AppColors.border,
          value: remainder,
          title: '',
          radius: 10,
          showTitle: false,
        ),
    ];
  }
}
