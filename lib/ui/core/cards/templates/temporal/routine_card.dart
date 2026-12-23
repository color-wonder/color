import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class RoutineCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const RoutineCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final String habitName = data['habit_name'] ?? 'Routine';
    final int streak = (data['streak'] as num?)?.toInt() ?? 0;
    final List<bool> history =
        (data['history'] as List<dynamic>?)?.cast<bool>() ??
            List.filled(7, false);

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: streak label + icon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    UserStorage.l10n.cardCurrentStreakLabel,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textTertiary,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '$streak',
                        style: GoogleFonts.inter(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s4),
                      Text(
                        UserStorage.l10n.cardDaysLabel,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.background,
                ),
                child: Center(
                  child: Icon(Icons.replay, color: AppColors.primary, size: AppControlSizes.s22),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s20),

          // History bars
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: history.map((completed) {
              return AppSurface(
                width: 8,
                height: 28,
                padding: EdgeInsets.zero,
                color: completed ? AppColors.primary : AppColors.border,
                radius: BorderRadius.circular(AppRadius.s4),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.s14),

          // Habit name
          Text(
            habitName,
            style: AppTextStyles.size15.copyWith(
                fontFamily: 'PingFang SC',
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
