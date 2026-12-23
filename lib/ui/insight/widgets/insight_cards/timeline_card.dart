import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:color/ui/core/widgets/emoji_icon.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/color_utils.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class TimelineItem {
  final String time;
  final String? title;
  final String? content;
  final String? icon;
  final String? color;
  final bool isFilledDot;

  TimelineItem({
    required this.time,
    this.title,
    this.content,
    this.icon,
    this.color,
    this.isFilledDot = false,
  });

  factory TimelineItem.fromJson(Map<String, dynamic> json) {
    return TimelineItem(
      time: json['time'] as String? ?? '--:--',
      title: json['title'] as String?,
      content: json['content'] as String?,
      icon: json['icon'] as String?,
      color: json['color'] as String?,
      isFilledDot: json['is_filled_dot'] as bool? ?? false,
    );
  }
}

class TimelineCard extends StatelessWidget {
  final String title;
  final List<TimelineItem> items;
  final String? insight;
  final VoidCallback? onTap;

  const TimelineCard({
    super.key,
    required this.title,
    this.items = const [],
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
              color: AppColors.shadowCard,
              blurRadius: 16,
              offset: const Offset(0, 2),
            ),
          ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              title,
              style: AppTextStyles.size20.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1.3),
            ),
            const SizedBox(height: AppSpacing.s24),

            // Timeline items
            ...items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isLast = index == items.length - 1;
              final dotColor = parseHexColor(item.color ?? '#5B6CFF');

              return _buildTimelineItem(item, dotColor, isLast);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(TimelineItem item, Color dotColor, bool isLast) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: dot + line
          SizedBox(
            width: AppSpacing.s32,
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.s4),
                // Solid filled dot
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                // Vertical line
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      color: AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          // Right: content
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.s28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Time + icon row
                  SizedBox(
                    height: AppSpacing.s30,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.time,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textTertiary,
                            height: 19.5 / 13,
                            letterSpacing: -0.08,
                          ),
                        ),
                        if (item.icon != null)
                          EmojiIcon(emoji: item.icon!, size: 16),
                      ],
                    ),
                  ),
                  if (item.title != null) ...[
                    const SizedBox(height: AppSpacing.s6),
                    Text(
                      item.title!,
                      style: AppTextStyles.size16.copyWith(
                          fontWeight: FontWeight.w700,
                          color: item.isFilledDot
                              ? AppColors.textTertiary
                              : AppColors.textPrimary,
                          height: 1.4),
                    ),
                  ],
                  if (item.content != null) ...[
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      item.content!,
                      style: AppTextStyles.size14
                          .copyWith(color: AppColors.textTertiary, height: 1.5),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
