import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class ContrastCard extends StatelessWidget {
  final String title;
  final String emotion;
  final Map<String, dynamic> oldPerspective;
  final Map<String, dynamic> newPerspective;
  final String? insight;
  final VoidCallback? onTap;

  const ContrastCard({
    super.key,
    required this.title,
    required this.emotion,
    required this.oldPerspective,
    required this.newPerspective,
    this.insight,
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
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            Text(
              title,
              style: AppTextStyles.size18.copyWith(
                  fontFamily: 'PingFang SC',
                  fontWeight: FontWeight.w500,
                  height: 28 / 18,
                  letterSpacing: -0.15,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.s4),

            // Old perspective (quoted)
            Text(
              '\u201C${oldPerspective['content'] ?? ''}\u201D',
              style: AppTextStyles.size14.copyWith(
                  fontFamily: 'PingFang SC',
                  fontWeight: FontWeight.w400,
                  height: 20 / 14,
                  letterSpacing: -0.15,
                  color: AppColors.textTertiary),
            ),
            const SizedBox(height: AppSpacing.s14),

            // New perspective box
            AppSurface(
              padding: const EdgeInsets.all(AppSpacing.s16),
              color: AppColors.iconBgLight,
              radius: BorderRadius.circular(AppRadius.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title row: emoji + text
                  SizedBox(
                    height: AppSpacing.s20,
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/icon_edit_pen.svg',
                          width: 16,
                          height: 16,
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: Text(
                            newPerspective['title'] ??
                                UserStorage.l10n.newPerspective,
                            style: AppTextStyles.size14.copyWith(
                                fontFamily: 'PingFang SC',
                                fontWeight: FontWeight.w500,
                                height: 20 / 14,
                                letterSpacing: -0.15,
                                color: AppColors.primary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),

                  // Content
                  Text(
                    newPerspective['content'] ?? '',
                    style: AppTextStyles.size14.copyWith(
                        fontFamily: 'PingFang SC',
                        fontWeight: FontWeight.w400,
                        height: 22.75 / 14,
                        letterSpacing: -0.15,
                        color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
