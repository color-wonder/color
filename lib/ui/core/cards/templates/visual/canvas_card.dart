import 'package:flutter/material.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:color/ui/core/widgets/local_image.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/domain/models/app_skin.dart';

class CanvasCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const CanvasCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final String title = data['title'] ?? 'Canvas';
    final String? imageUrl = data['image_url'];

    return GlassCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          // Background Grid Pattern
          Positioned.fill(
            child: CustomPaint(
              painter: DotGridPainter(AppColors.skin),
            ),
          ),
          // Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Toolbar simulation
              AppSurface(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16, vertical: AppSpacing.s8),
                color: AppColors.background,
                radius: BorderRadius.zero,
                border: Border(bottom: BorderSide(color: AppColors.border)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.gesture,
                            size: AppControlSizes.s14,
                            color: AppColors.textSecondary),
                        const SizedBox(width: AppSpacing.s8),
                        Text(title,
                            style: AppTextStyles.size12.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary)),
                      ],
                    ),
                    Row(
                      // Fake tools
                      children: [
                        _buildTool(AppColors.textPrimary),
                        _buildTool(AppColors.danger),
                        _buildTool(AppColors.primary),
                      ],
                    )
                  ],
                ),
              ),
              // Canvas Area
              Container(
                height: 180,
                width: double.infinity,
                color: AppColors.cardBackground
                    .withValues(alpha: 0.5), // Translucent to show grid
                child: imageUrl != null
                    ? LocalImage(url: imageUrl, fit: BoxFit.contain)
                    : Center(
                        child: AppSurface(
                          padding: const EdgeInsets.all(AppSpacing.s16),
                          color: Colors.transparent,
                          radius: BorderRadius.circular(AppRadius.s12),
                          border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.2),
                              width: 2),
                          child: Text(UserStorage.l10n.sketchContent,
                              style: AppTextStyles.size12
                                  .copyWith(color: AppColors.textSecondary)),
                        ),
                      ),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildTool(Color color) {
    return Container(
      width: 12,
      height: 12,
      margin: const EdgeInsets.only(left: AppSpacing.s6),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class DotGridPainter extends CustomPainter {
  const DotGridPainter(this.skin);

  final AppSkin skin;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textTertiary.withValues(alpha: 0.2);
    const spacing = 20.0;
    for (var x = 0.0; x < size.width; x += spacing) {
      for (var y = 0.0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant DotGridPainter oldDelegate) =>
      oldDelegate.skin != skin;
}
