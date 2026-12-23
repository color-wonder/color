import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:color/ui/core/widgets/local_image.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

const _snapshotBadgeBg = Color(0xCC000000); // health-guard: allow 快照徽标固定深色底
const _snapshotBadgeInk = Colors.white; // health-guard: allow 快照徽标文字固定白

class SnapshotCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const SnapshotCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final String imageUrl = data['image_url'] ?? '';
    final String caption = data['title'] ?? data['caption'] ?? '';

    return GestureDetector(
      onTap: onTap,
      child: AppSurface(
        padding: EdgeInsets.zero,
        color: AppColors.cardBackground,
        radius: BorderRadius.circular(AppRadius.s24),
        boxShadow: [
            BoxShadow(
              color: AppColors.shadowCard,
              blurRadius: 24,
            ),
          ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with SNAPSHOT badge
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s20),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.s18),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: LocalImage(
                        url: imageUrl,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppColors.background,
                          child: Center(
                            child: Icon(Icons.broken_image,
                                color: AppColors.textTertiary),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // SNAPSHOT badge
                  Positioned(
                    top: 10,
                    right: 10,
                    child: AppSurface(
                      height: 30,
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s12),
                      color: _snapshotBadgeBg,
                      radius: BorderRadius.circular(AppRadius.s15),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            'assets/icons/camera.svg',
                            width: 12,
                            height: 12,
                          ),
                          const SizedBox(width: AppSpacing.s4),
                          Text(
                            UserStorage.l10n.cardSnapshotLabel,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: _snapshotBadgeInk,
                              letterSpacing: 0,
                              height: 18 / 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Title
            if (caption.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s20),
                child: Text(
                  caption,
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    height: 23 / 20,
                    letterSpacing: -0.45,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
