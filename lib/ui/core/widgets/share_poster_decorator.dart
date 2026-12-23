import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class SharePosterDecorator extends StatelessWidget {
  final Widget content;
  final bool showBranding;

  const SharePosterDecorator({
    super.key,
    required this.content,
    this.showBranding = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      padding: EdgeInsets.fromLTRB(AppSpacing.s24, AppSpacing.s40,
          AppSpacing.s24, showBranding ? 32 : AppSpacing.s24),
      radius: BorderRadius.zero,
      gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.background,
            AppColors.surfaceMuted,
          ],
        ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Archival Paper Card Sheet
          AppSurface(
            clipBehavior: Clip.antiAlias,
            padding: EdgeInsets.zero,
            color: AppColors.cardBackground,
            radius: BorderRadius.circular(AppRadius.s24),
            border: Border.all(color: AppColors.border, width: 1),
            boxShadow: [
                BoxShadow(
                  color: AppColors.shadowCard,
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            child: content,
          ),

          // 2. Editorial Seal Attribution Footer
          if (showBranding) ...[
            const SizedBox(height: AppSpacing.s28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
              child: Row(
                children: [
                  AppSurface(
                    padding: EdgeInsets.zero,
                    color: Colors.transparent,
                    radius: BorderRadius.circular(AppRadius.s14),
                    border: Border.all(color: AppColors.border, width: 1),
                    boxShadow: [
                        BoxShadow(
                          color: AppColors.shadowCard,
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.s13),
                      child: Image.asset(
                        'assets/icon.png',
                        width: 46,
                        height: 46,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'C.O.L.O.',
                              style: GoogleFonts.bricolageGrotesque(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            TextSpan(
                              text: 'R',
                              style: GoogleFonts.bricolageGrotesque(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                                color: AppColors.primary,
                              ),
                            ),
                            TextSpan(
                              text: '.',
                              style: GoogleFonts.bricolageGrotesque(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                                color: AppColors.brandDot,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        UserStorage.l10n.appTagline,
                        style: AppTextStyles.size12.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                            letterSpacing: 0.2),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
