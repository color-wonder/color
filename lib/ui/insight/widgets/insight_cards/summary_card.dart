import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:color/ui/core/widgets/local_image.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/color_utils.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class SummaryMetric {
  final String label;
  final String value;
  final String? color;
  final String? icon;

  SummaryMetric(
      {required this.label, required this.value, this.color, this.icon});

  factory SummaryMetric.fromJson(Map<String, dynamic> json) {
    return SummaryMetric(
      label: json['label'] as String? ?? '',
      value: (json['value'] ?? '').toString(),
      color: json['color'] as String?,
      icon: json['icon'] as String?,
    );
  }
}

class SummaryHighlight {
  final String url;
  final String? label;

  SummaryHighlight({required this.url, this.label});

  factory SummaryHighlight.fromJson(Map<String, dynamic> json) {
    return SummaryHighlight(
      url: json['url'] as String? ?? '',
      label: json['label'] as String?,
    );
  }
}

class SummaryCard extends StatelessWidget {
  final String tag;
  final String title;
  final String date;
  final Map<String, dynamic>? badge;
  final String insightTitle;
  final String insightContent;
  final List<SummaryMetric> metrics;
  final String highlightsTitle;
  final List<SummaryHighlight> highlights;
  final VoidCallback? onTap;

  const SummaryCard({
    super.key,
    required this.tag,
    required this.title,
    required this.date,
    this.badge,
    this.insightTitle = 'Agent Insight',
    required this.insightContent,
    this.metrics = const [],
    this.highlightsTitle = 'Highlights',
    this.highlights = const [],
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AppSurface(
        padding: const EdgeInsets.all(AppSpacing.s20),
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
          children: [
            // Tag + Badge row
            SizedBox(
              height: AppSpacing.s44,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    tag.toUpperCase(),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      height: 16 / 14,
                      letterSpacing: 0.6,
                      color: AppColors.textTertiary,
                    ),
                  ),
                  if (badge != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (badge!['icon'] != null)
                          SvgPicture.asset(
                            'assets/icons/icon_rocket.svg',
                            width: 16,
                            height: 16,
                          ),
                        if (badge!['icon'] != null) const SizedBox(width: AppSpacing.s4),
                        Text(
                          badge!['text'] ?? '',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            height: 16 / 14,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s16),

            // Title
            Text(
              title,
              style: AppTextStyles.size24.copyWith(
                  fontFamily: 'PingFang SC',
                  fontWeight: FontWeight.w600,
                  height: 32 / 24,
                  letterSpacing: 0.07,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.s12),

            // Date
            Text(
              date,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                height: 20 / 14,
                letterSpacing: -0.15,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: AppSpacing.s16),

            // Insight section
            AppSurface(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s14, vertical: AppSpacing.s10),
              color: AppColors.background,
              radius: BorderRadius.circular(AppRadius.s12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    'assets/icons/icon_agent_insight.svg',
                    width: 16,
                    height: 16,
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Flexible(
                    child: Text(
                      insightTitle,
                      style: AppTextStyles.size14.copyWith(
                          fontFamily: 'PingFang SC',
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s20),

            // Metrics row
            if (metrics.isNotEmpty) ...[
              Row(
                children: metrics.asMap().entries.map((entry) {
                  final index = entry.key;
                  final metric = entry.value;
                  final isLast = index == metrics.length - 1;

                  return Expanded(
                    child: AppSurface(
                      margin: EdgeInsetsDirectional.only(end: isLast ? 0 : 10),
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s14),
                      color: AppColors.background,
                      radius: BorderRadius.circular(AppRadius.s14),
                      child: Column(
                        children: [
                          Text(
                            metric.label,
                            style: AppTextStyles.size12.copyWith(
                                fontFamily: 'PingFang SC',
                                fontWeight: FontWeight.w400,
                                color: AppColors.textTertiary),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            metric.value,
                            style: GoogleFonts.inter(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              height: 32 / 24,
                              letterSpacing: 0.07,
                              color: metric.color != null
                                  ? parseHexColor(metric.color)
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.s24),
            ],

            // Highlights
            if (highlights.isNotEmpty) ...[
              Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: highlightsTitle.split('(').first.trim(),
                            style: AppTextStyles.size16.copyWith(
                                fontFamily: 'PingFang SC',
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary),
                          ),
                          if (highlightsTitle.contains('('))
                            TextSpan(
                              text: '  (${highlightsTitle.split('(').last}',
                              style: AppTextStyles.size13.copyWith(
                                  fontFamily: 'PingFang SC',
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textTertiary),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.background,
                    ),
                    child: Center(
                      child: Text(
                        '${highlights.length}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          height: 16 / 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              SizedBox(
                height: AppSpacing.s120,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: highlights.length,
                  separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.s10),
                  itemBuilder: (context, index) {
                    final item = highlights[index];
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.s12),
                      child: LocalImage(
                        url: item.url,
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 120,
                          height: 120,
                          color: AppColors.background,
                          child: Icon(Icons.broken_image,
                              color: AppColors.textTertiary),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
      );
  }
}
