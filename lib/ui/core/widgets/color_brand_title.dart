import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:color/config/app_flavor.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class ColorBrandTitle extends StatelessWidget {
  const ColorBrandTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final badgeLabel = AppFlavor.homeBadgeLabel;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'C.O.L.O.',
                style: GoogleFonts.bricolageGrotesque(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                  height: 1,
                  color: AppColors.textPrimary,
                ),
              ),
              TextSpan(
                text: 'R',
                style: GoogleFonts.bricolageGrotesque(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                  height: 1,
                  color: AppColors.primary,
                ),
              ),
              TextSpan(
                text: '.',
                style: GoogleFonts.bricolageGrotesque(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                  height: 1,
                  color: AppColors.brandDot,
                ),
              ),
            ],
          ),
        ),
        if (badgeLabel != null) ...[
          const SizedBox(width: AppSpacing.s8),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s2),
            child: _ChannelBadge(label: badgeLabel),
          ),
        ],
      ],
    );
  }
}

class _ChannelBadge extends StatelessWidget {
  const _ChannelBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s6, vertical: AppSpacing.s2),
      color: AppColors.iconBgLight,
      radius: BorderRadius.circular(AppRadius.s6),
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.24)),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
          height: 1.1,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
