import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/color_utils.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

const _bubbleSolidInk = Colors.white; // health-guard: allow 气泡图实心气泡文字固定白

class InsightBubble {
  final String label;
  final num value;
  final String color;
  final String? subLabel;
  final bool isHighlight;

  InsightBubble({
    required this.label,
    required this.value,
    this.color = '#6366F1',
    this.subLabel,
    this.isHighlight = false,
  });

  factory InsightBubble.fromJson(Map<String, dynamic> json) {
    return InsightBubble(
      label: json['label'] as String? ?? '',
      value: json['value'] as num? ?? 1,
      color: json['color'] as String? ?? '#6366F1',
      subLabel: json['sub_label'] as String?,
      isHighlight: json['is_highlight'] as bool? ?? false,
    );
  }
}

class BubbleChartCard extends StatelessWidget {
  final String title;
  final List<InsightBubble> bubbles;
  final String? footer;
  final String? insight;
  final VoidCallback? onTap;

  const BubbleChartCard({
    super.key,
    required this.title,
    this.bubbles = const [],
    this.footer,
    this.insight,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Sort bubbles so highlight is first (or handle in layout)
    // Actually, for Wrap, having the big one in the middle is hard.
    // We will use a custom Flow or just Wrap for now.
    // If there is a highlight bubble, we might want to place it prominently.
    // Simple approach: Just Wrap centered.

    return GestureDetector(
      onTap: onTap,
      child: AppSurface(
        padding: const EdgeInsets.all(AppSpacing.s24),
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
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Text(
              title,
              style: AppTextStyles.size14.copyWith(
                  fontFamily: 'PingFang SC',
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                  height: 20 / 14,
                  letterSpacing: -0.08),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s24),

            // Bubbles Area — Figma exact positions
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final s = w / 330;

                final sorted = List<InsightBubble>.from(bubbles);
                sorted.sort((a, b) {
                  if (a.isHighlight && !b.isHighlight) return -1;
                  if (!a.isHighlight && b.isHighlight) return 1;
                  return b.value.compareTo(a.value);
                });

                // Figma: center, top-left, top-right, bottom-left, bottom-right
                final specs = <Map<String, double>>[
                  {'left': 95, 'top': 84, 'size': 140},
                  {'left': 10, 'top': 34, 'size': 90},
                  {'left': 206, 'top': 8, 'size': 100},
                  {'left': 32, 'top': 211, 'size': 100},
                  {'left': 216, 'top': 193, 'size': 100},
                ];

                return SizedBox(
                  height: AppSpacing.s310 * s,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (int i = 0;
                          i < sorted.length && i < specs.length;
                          i++)
                        Positioned(
                          left: specs[i]['left']! * s,
                          top: specs[i]['top']! * s,
                          child: _buildBubble(
                            sorted[i],
                            specs[i]['size']! * s,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: AppSpacing.s24),

            // Footer
            if (footer != null)
              Text(
                footer!,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textTertiary,
                  height: 18 / 12,
                  letterSpacing: 0,
                ),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBubble(InsightBubble bubble, double size) {
    final color = parseHexColor(bubble.color);
    final bgColor = color.withValues(alpha: 0.15);
    final bool isSolid = bubble.isHighlight;

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(AppSpacing.s8),
      decoration: BoxDecoration(
        color: isSolid ? color : bgColor,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          bubble.label,
          textAlign: TextAlign.center,
          style: AppTextStyles.plain.copyWith(
            color: isSolid ? _bubbleSolidInk : color,
            fontWeight: FontWeight.w600,
            fontSize: isSolid ? 18 : 14,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
