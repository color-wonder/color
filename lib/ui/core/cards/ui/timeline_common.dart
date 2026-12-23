import 'package:flutter/material.dart';
import 'package:color/domain/models/tag_model.dart';
import 'package:color/ui/core/cards/style/timeline_theme.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

/// Standard Header for Timeline Cards
/// [Icon] [Title]           [Action/Date]
class TimelineHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final bool compact;

  const TimelineHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: compact ? AppSpacing.s8 : AppSpacing.s12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            AppSurface(
              padding: const EdgeInsets.all(AppSpacing.s8),
              color: TimelineTheme.colors.primary.withValues(alpha: 0.1),
              radius: BorderRadius.circular(AppRadius.s12),
              child: Icon(icon,
                  size: AppControlSizes.iconMd, color: TimelineTheme.colors.primary),
            ),
            const SizedBox(width: AppSpacing.s12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TimelineTheme.typography.title.copyWith(
                    color: TimelineTheme.colors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    subtitle!,
                    style: TimelineTheme.typography.small.copyWith(
                      color: TimelineTheme.colors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.s8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Standard Footer for Timeline Cards
/// [Tags...]               [Timestamp]
class TimelineFooter extends StatelessWidget {
  final List<String> tags;
  final String? timestamp;

  const TimelineFooter({
    super.key,
    this.tags = const [],
    this.timestamp,
  });

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty && timestamp == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: tags.map((t) => TimelineTag(label: t)).toList(),
            ),
          ),
          if (timestamp != null)
            Text(
              timestamp!,
              style: TimelineTheme.typography.label.copyWith(
                color: TimelineTheme.colors.textTertiary,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }
}

class TimelineTag extends StatelessWidget {
  final String label;

  const TimelineTag({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      displayTagName(label),
      style: AppTextStyles.size14.copyWith(
          fontFamily: 'PingFang SC',
          fontWeight: FontWeight.w400,
          color: TimelineTheme.colors.primary,
          height: 1.43),
    );
  }
}

class TimelineDivider extends StatelessWidget {
  final bool dashed;

  const TimelineDivider({super.key, this.dashed = false});

  @override
  Widget build(BuildContext context) {
    if (dashed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final boxWidth = constraints.constrainWidth();
            const dashWidth = 5.0;
            final dashCount = (boxWidth / (2 * dashWidth)).floor();
            return Flex(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              direction: Axis.horizontal,
              children: List.generate(dashCount, (_) {
                return SizedBox(
                  width: dashWidth,
                  height: AppSpacing.s1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                        color: TimelineTheme.colors.textTertiary
                            .withValues(alpha: 0.3)),
                  ),
                );
              }),
            );
          },
        ),
      );
    }
    return Divider(
      height: 32,
      thickness: 1,
      color: TimelineTheme.colors.textTertiary.withValues(alpha: 0.1),
    );
  }
}
