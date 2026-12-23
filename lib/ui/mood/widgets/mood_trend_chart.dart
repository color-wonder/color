import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/mood_stats.dart';

/// Lightweight bar chart for [MoodTrendBucket] data. Bars grow from the bottom
/// and the tallest bucket fills the available height; empty buckets show a
/// short baseline so the rhythm of the range stays visible.
class MoodTrendChart extends StatelessWidget {
  const MoodTrendChart({super.key, required this.buckets});

  final List<MoodTrendBucket> buckets;

  @override
  Widget build(BuildContext context) {
    if (buckets.isEmpty) return const SizedBox.shrink();
    var maxCount = 0;
    for (final bucket in buckets) {
      if (bucket.count > maxCount) maxCount = bucket.count;
    }
    return SizedBox(
      height: AppSpacing.s96,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final bucket in buckets)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s1_5,
                ),
                child: Tooltip(
                  message: '${bucket.label} · ${bucket.count}',
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: FractionallySizedBox(
                      heightFactor: maxCount == 0
                          ? 0.04
                          : math.max(0.04, bucket.count / maxCount),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: bucket.count == 0
                              ? AppColors.border
                              : (bucket.isCurrent
                                  ? AppColors.primary
                                  : AppColors.primary.withValues(alpha: 0.55)),
                          borderRadius:
                              BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
