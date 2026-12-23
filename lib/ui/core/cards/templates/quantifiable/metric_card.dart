import 'package:flutter/material.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class MetricCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const MetricCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> items = [];
    final String cardTitle = data['title'] ?? '';

    if (data.containsKey('items') && data['items'] is List) {
      items = List<Map<String, dynamic>>.from(data['items']);
    } else {
      items = [data];
    }

    if (items.isEmpty) return const SizedBox.shrink();

    Widget content;
    final int count = items.length;

    if (count == 1) {
      content = _buildMetricRow(context, items[0]);
    } else {
      List<Widget> rows = [];
      for (int i = 0; i < count; i += 2) {
        if (i + 1 < count) {
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _buildGridItem(context, items[i])),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(child: _buildGridItem(context, items[i + 1])),
                ],
              ),
            ),
          );
        } else {
          rows.add(_buildWideItem(context, items[i]));
        }
      }

      List<Widget> spacedRows = [];
      for (int j = 0; j < rows.length; j++) {
        spacedRows.add(rows[j]);
        if (j < rows.length - 1) {
          spacedRows.add(const SizedBox(height: AppSpacing.s12));
        }
      }

      content = Column(
        children: spacedRows,
      );
    }

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s20, vertical: AppSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (cardTitle.isNotEmpty) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AppSurface(
                  width: 4,
                  height: 18,
                  padding: EdgeInsets.zero,
                  color: AppColors.primary,
                  radius: BorderRadius.circular(AppRadius.s2),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Text(
                    cardTitle,
                    style: AppTextStyles.size16.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: 0.2),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s20),
          ],
          content,
        ],
      ),
    );
  }

  Widget _buildWideItem(BuildContext context, Map<String, dynamic> itemData) {
    return AppSurface(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16, vertical: AppSpacing.s16),
      color: AppColors.background.withValues(alpha: 0.5),
      radius: BorderRadius.circular(AppRadius.s16),
      border: Border.all(
          color: AppColors.background, // Slate 100
          width: 1,
        ),
      child: _buildMetricRow(context, itemData),
    );
  }

  Widget _buildGridItem(BuildContext context, Map<String, dynamic> itemData) {
    final String title = itemData['title'] ?? 'Metric';

    final num valueNum = itemData['value'] as num? ?? 0.0;
    String valueStr = valueNum % 1 == 0
        ? valueNum.toInt().toString()
        : valueNum.toStringAsFixed(4);
    if (valueStr.contains('.')) {
      valueStr = valueStr
          .replaceAll(RegExp(r'0*$'), '')
          .replaceAll(RegExp(r'\.$'), '');
    }

    final String unit = itemData['unit'] ?? '';
    final String label = itemData['label'] ?? '';
    final String trend = itemData['trend'] ?? 'neutral';
    final String colorTheme = itemData['color'] ?? 'indigo';

    final Map<String, dynamic> theme = _getTheme(colorTheme);
    final Color primaryColor = theme['primary'];
    final Color bgColor = theme['bg'];

    IconData trendIcon;
    Color trendColor;
    bool hasTrend = false;

    if (trend == 'up') {
      trendIcon = Icons.trending_up_rounded;
      trendColor = AppColors.success; // Emerald 500
      hasTrend = true;
    } else if (trend == 'down') {
      trendIcon = Icons.trending_down_rounded;
      trendColor = AppColors.danger; // Red 500
      hasTrend = true;
    } else {
      trendIcon = Icons.horizontal_rule_rounded;
      trendColor = AppColors.textTertiary; // Slate 400
      hasTrend = false;
    }

    final IconData leadingIcon =
        hasTrend ? trendIcon : Icons.multiline_chart_rounded;
    final Color leadingIconColor = hasTrend ? trendColor : primaryColor;
    final Color leadingBgColor =
        hasTrend ? trendColor.withValues(alpha: 0.12) : bgColor;

    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.s16),
      color: AppColors.background.withValues(alpha: 0.5),
      radius: BorderRadius.circular(AppRadius.s16),
      border: Border.all(
          color: AppColors.background, // Slate 100
          width: 1,
        ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSurface(
                width: 32,
                height: 32,
                padding: EdgeInsets.zero,
                color: leadingBgColor,
                radius: BorderRadius.circular(AppRadius.s10),
                border: Border.all(
                    color: leadingIconColor.withValues(alpha: 0.08),
                    width: 1,
                  ),
                child: Center(
                  child: Icon(
                    leadingIcon,
                    size: AppControlSizes.iconSm,
                    color: leadingIconColor,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 32),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      style: AppTextStyles.size14.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                          color: AppColors.textSecondary,
                          letterSpacing: -0.2),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.s14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        valueStr,
                        style: AppTextStyles.size24.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.5),
                      ),
                    ),
                  ),
                  if (unit.isNotEmpty) ...[
                    const SizedBox(width: AppSpacing.s4),
                    Text(
                      unit,
                      style: AppTextStyles.size13.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textTertiary),
                    ),
                  ],
                ],
              ),
              if (label.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s4),
                Text(
                  label,
                  style: AppTextStyles.size12.copyWith(
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricRow(BuildContext context, Map<String, dynamic> itemData) {
    final String title = itemData['title'] ?? 'Metric';

    // Handle value formatting gracefully
    final num valueNum = itemData['value'] as num? ?? 0.0;
    String valueStr = valueNum % 1 == 0
        ? valueNum.toInt().toString()
        : valueNum.toStringAsFixed(4);

    // Trim trailing zeros for decimals
    if (valueStr.contains('.')) {
      valueStr = valueStr
          .replaceAll(RegExp(r'0*$'), '')
          .replaceAll(RegExp(r'\.$'), '');
    }

    final String unit = itemData['unit'] ?? '';
    final String label = itemData['label'] ?? '';
    final String trend = itemData['trend'] ?? 'neutral';
    final String colorTheme = itemData['color'] ?? 'indigo';

    final Map<String, dynamic> theme = _getTheme(colorTheme);
    final Color primaryColor = theme['primary'];
    final Color bgColor = theme['bg'];

    IconData trendIcon;
    Color trendColor;
    bool hasTrend = false;

    if (trend == 'up') {
      trendIcon = Icons.trending_up_rounded;
      trendColor = AppColors.success; // Emerald 500
      hasTrend = true;
    } else if (trend == 'down') {
      trendIcon = Icons.trending_down_rounded;
      trendColor = AppColors.danger; // Red 500
      hasTrend = true;
    } else {
      trendIcon = Icons.horizontal_rule_rounded;
      trendColor = AppColors.textTertiary; // Slate 400
      hasTrend = false;
    }

    final IconData leadingIcon =
        hasTrend ? trendIcon : Icons.multiline_chart_rounded;
    final Color leadingIconColor = hasTrend ? trendColor : primaryColor;
    final Color leadingBgColor =
        hasTrend ? trendColor.withValues(alpha: 0.12) : bgColor;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Premium Icon Container
        AppSurface(
          width: 44,
          height: 44,
          padding: EdgeInsets.zero,
          color: leadingBgColor,
          radius: BorderRadius.circular(AppRadius.s14),
          border: Border.all(
              color: leadingIconColor.withValues(alpha: 0.08),
              width: 1,
            ),
          child: Center(
            child: Icon(
              leadingIcon,
              size: AppControlSizes.s22,
              color: leadingIconColor,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s16),

        // Middle: Title and Label
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: AppTextStyles.size15.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.2),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (label.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s4),
                Text(
                  label,
                  style: AppTextStyles.size13.copyWith(
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),

        // Right: Value and Unit
        const SizedBox(width: AppSpacing.s16),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: RichText(
              textAlign: TextAlign.right,
              text: TextSpan(
                children: [
                  TextSpan(
                    text: valueStr,
                    style: AppTextStyles.size22.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.5),
                  ),
                  if (unit.isNotEmpty) ...[
                    TextSpan(
                      text: ' $unit',
                      style: AppTextStyles.size13.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textTertiary),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Map<String, dynamic> _getTheme(String color) {
    switch (color) {
      case 'emerald':
        return {
          'bg': AppColors.successContainer,
          'primary': AppColors.success,
        };
      case 'orange':
        return {
          'bg': AppColors.warningContainer,
          'primary': AppColors.accentOrange,
        };
      case 'purple':
        return {
          'bg': AppColors.surfaceMuted,
          'primary': AppColors.accentPurple,
        };
      case 'blue':
        return {
          'bg': AppColors.iconBgLight,
          'primary': AppColors.accentBlue,
        };
      default: // Indigo as default
        return {
          'bg': AppColors.iconBgLight,
          'primary': AppColors.primary,
        };
    }
  }
}
