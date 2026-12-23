import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_shadows.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class EventCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const EventCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final startTime = parseLocalDateTime(data['start_time']);
    final endTime = parseLocalDateTime(data['end_time']);

    final String title =
        data['title'] ?? UserStorage.l10n.eventCardDefaultTitle;
    final String? location = data['location'];

    final localeName = UserStorage.l10n.localeName;
    final DateFormat timeFormat = DateFormat('HH:mm', localeName);
    final DateFormat monthFormat = DateFormat('MMM', localeName);
    final DateFormat dayFormat = DateFormat('dd', localeName);

    return GestureDetector(
      onTap: onTap,
      child: AppSurface(
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s20, vertical: AppSpacing.s20),
        color: AppColors.cardBackground,
        radius: BorderRadius.circular(AppRadius.s24),
        border: Border.all(
            color: AppColors.border,
            width: 1,
          ),
        boxShadow: [AppShadows.eventCard],
        child: Row(
          children: [
            // Date block
            AppSurface(
              width: 47,
              height: 50,
              padding: EdgeInsets.zero,
              color: AppColors.primary.withValues(alpha: 0.12),
              radius: BorderRadius.circular(AppRadius.s12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    startTime != null
                        ? monthFormat.format(startTime).toUpperCase()
                        : '---',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.45,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    startTime != null ? dayFormat.format(startTime) : '--',
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      height: 1.0,
                      letterSpacing: -0.45,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s16),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      height: 23 / 18,
                      letterSpacing: -0.45,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Row(
                    children: [
                      SizedBox(
                        width: AppSpacing.s14,
                        height: AppSpacing.s14,
                        child: SvgPicture.asset(
                          'assets/icons/time_clock.svg',
                          width: 13,
                          height: 13,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s4),
                      Text(
                        startTime != null
                            ? '${timeFormat.format(startTime)}-${endTime != null ? timeFormat.format(endTime) : '?'}'
                            : 'TBD',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          height: 23 / 14,
                          letterSpacing: -0.45,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                  if (location != null) ...[
                    const SizedBox(height: AppSpacing.s2),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: AppControlSizes.s14, color: AppColors.textTertiary),
                        const SizedBox(width: AppSpacing.s4),
                        Expanded(
                          child: Text(
                            location,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              height: 23 / 14,
                              letterSpacing: -0.45,
                              color: AppColors.textTertiary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
