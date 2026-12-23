import 'package:flutter/material.dart';

import 'package:color/domain/models/mood_models.dart';
import 'package:color/ui/core/themes/app_colors.dart';

/// Semantic colour used for a mood category across the picker and cards.
Color moodCategoryColor(MoodCategory category) {
  return switch (category) {
    MoodCategory.happy => AppColors.accentAmber,
    MoodCategory.calm => AppColors.accentTeal,
    MoodCategory.sad => AppColors.accentBlue,
    MoodCategory.angry => AppColors.danger,
    MoodCategory.fear => AppColors.accentPurple,
    MoodCategory.tired => AppColors.textTertiary,
  };
}
