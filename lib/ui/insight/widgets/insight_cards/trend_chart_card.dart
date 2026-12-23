import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class TrendPoint {
  final String label;
  final double value;
  final bool isHighlight;

  TrendPoint({
    required this.label,
    required this.value,
    this.isHighlight = false,
  });

  factory TrendPoint.fromJson(Map<String, dynamic> json) {
    return TrendPoint(
      label: json['label'] as String? ?? '',
      value: (json['value'] as num? ?? 0).toDouble(),
      isHighlight: json['is_highlight'] as bool? ?? false,
    );
  }
}

class TrendChartCard extends StatelessWidget {
  final String title;
  final String? topRightText;
  final List<TrendPoint> points;
  final Map<String, dynamic>? highlightInfo;
  final String color;
  final String? insight;
  final VoidCallback? onTap;

  const TrendChartCard({
    super.key,
    required this.title,
    this.topRightText,
    this.points = const [],
    this.highlightInfo,
    this.color = '#6366F1',
    this.insight,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lineColor = AppColors.primary;

    final spots = points.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.value);
    }).toList();

    double maxY = points.isNotEmpty
        ? points.map((p) => p.value).reduce((a, b) => a > b ? a : b)
        : 10;
    // Round up to nearest even number for clean grid
    maxY = ((maxY / 2).ceil() * 2).toDouble();
    if (maxY < 10) maxY = 10;
    const double minY = 0;
    final interval = maxY / 5;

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
            // Header: title + top right text
            SizedBox(
              height: AppSpacing.s28,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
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
                  if (topRightText != null)
                    Text(
                      topRightText!,
                      style: AppTextStyles.size14.copyWith(
                          fontFamily: 'PingFang SC',
                          fontWeight: FontWeight.w400,
                          height: 20 / 14,
                          letterSpacing: -0.15,
                          color: AppColors.textTertiary),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s20),

            // Chart
            AspectRatio(
              aspectRatio: 1.4,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: interval,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: AppColors.border,
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < points.length) {
                            return Padding(
                              padding:
                                  const EdgeInsets.only(top: AppSpacing.s10),
                              child: Text(
                                points[index].label,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textTertiary,
                                  height: 1.0,
                                ),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: interval,
                        reservedSize: 32,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textTertiary,
                              height: 1.0,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: (points.length - 1).toDouble(),
                  minY: minY,
                  maxY: maxY,
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      curveSmoothness: 0.35,
                      color: lineColor,
                      barWidth: 2.5,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 4,
                            color: lineColor,
                            strokeWidth: 2,
                            strokeColor: AppColors.cardBackground,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(show: false),
                    ),
                  ],
                  lineTouchData: const LineTouchData(enabled: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
