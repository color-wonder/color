import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

class MoodCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const MoodCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final String moodName = data['mood_name'] ?? data['mood'] ?? 'Neutral';
    final int intensity = (data['intensity'] as num?)?.toInt() ?? 5;
    final IconData moodIcon = _getMoodIcon(moodName);

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.s20),
      child: Row(
        children: [
          // Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.background,
              shape: BoxShape.circle,
            ),
            child: Icon(moodIcon, color: AppColors.primary, size: AppControlSizes.s22),
          ),
          const SizedBox(width: AppSpacing.s14),

          // Name + trigger
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  moodName,
                  style: AppTextStyles.size16.copyWith(
                      fontFamily: 'PingFang SC',
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary),
                ),
                if (data.containsKey('trigger')) ...[
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    data['trigger'],
                    style: AppTextStyles.size13.copyWith(
                        fontFamily: 'PingFang SC',
                        fontWeight: FontWeight.w400,
                        color: AppColors.textTertiary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          // Score (mood intensity 1-10)
          const SizedBox(width: AppSpacing.s16),
          Column(
            children: [
              Text(
                '$intensity',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1.0,
                ),
              ),
              Text(
                '/10',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getMoodIcon(String mood) {
    final lower = mood.toLowerCase();
    if (['happy', 'excited', 'energetic'].contains(lower)) {
      return Icons.sentiment_very_satisfied;
    }
    if (['sad', 'tired'].contains(lower)) {
      return Icons.sentiment_dissatisfied;
    }
    if (['angry', 'stressed'].contains(lower)) {
      return Icons.mood_bad;
    }
    if (['creative', 'curious'].contains(lower)) {
      return Icons.auto_awesome;
    }
    if (['relaxed', 'calm'].contains(lower)) {
      return Icons.spa;
    }
    return Icons.sentiment_neutral;
  }
}
