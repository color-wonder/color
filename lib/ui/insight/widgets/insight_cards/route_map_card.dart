import 'package:flutter/material.dart';
import 'package:color/utils/user_storage.dart';
import 'map_card.dart'; // For MapLocation
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/domain/models/app_skin.dart';

class RouteMapCard extends StatelessWidget {
  final String title;
  final List<MapLocation> locations;
  final bool isDetail;
  final String? insight;

  const RouteMapCard({
    super.key,
    required this.title,
    required this.locations,
    this.isDetail = false,
    this.insight,
  });

  @override
  Widget build(BuildContext context) {
    if (isDetail) {
      return _buildDetailCard(context);
    }
    return _buildListCard(context);
  }

  Widget _buildDetailCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Detailed Route View
        _buildContent(context, height: 300), // Taller for detail view
      ],
    );
  }

  Widget _buildListCard(BuildContext context) {
    return _buildContent(context, height: 240);
  }

  Widget _buildContent(BuildContext context, {required double height}) {
    return AppSurface(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.all(AppSpacing.s24),
      color: AppColors.cardBackground,
      radius: BorderRadius.circular(AppRadius.s24),
      border: Border.all(color: AppColors.background),
      boxShadow: [
        BoxShadow(
          color: AppColors.shadowCard,
          blurRadius: 16,
          offset: const Offset(0, 2),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              AppSurface(
                padding: const EdgeInsets.all(AppSpacing.s12),
                color: AppColors.iconBgLight,
                radius: BorderRadius.circular(AppRadius.s16),
                child: Icon(
                  Icons.near_me, // Or footprint icon
                  color: AppColors.primary,
                  size: AppControlSizes.iconLg,
                ),
              ),
              const SizedBox(width: AppSpacing.s16),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.size18.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Icon(
                Icons.chevron_right,
                color: AppColors.textTertiary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          // Route Visualization
          Expanded(
            child: AppSurface(
              padding: EdgeInsets.zero,
              color: AppColors.background,
              radius: BorderRadius.circular(AppRadius.s16),
              border: Border.all(color: AppColors.background),
              child: CustomPaint(
                painter: _RoutePainter(locations, AppColors.skin),
                size: Size.infinite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  final List<MapLocation> locations;
  final AppSkin skin;

  _RoutePainter(this.locations, this.skin);

  @override
  void paint(Canvas canvas, Size size) {
    if (locations.isEmpty) return;

    final paint = Paint()
      ..color = AppColors.primary // Route line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    final whitePaint = Paint()
      ..color = AppColors.cardBackground
      ..style = PaintingStyle.fill;

    // Define generic layout points
    // Start: Bottom Left (15%, 85%)
    // End: Top Right (85%, 30%)
    // Control points to make an S curve

    final startOffset = Offset(size.width * 0.15, size.height * 0.8);
    final endOffset = Offset(size.width * 0.85, size.height * 0.35);

    // Draw Dashed Path
    final path = Path();
    path.moveTo(startOffset.dx, startOffset.dy);

    // Simple cubic bezier from start to end
    // Using literal control points for a smooth S-curve
    path.cubicTo(
      size.width * 0.4, size.height * 0.2, // CP1: High up
      size.width * 0.6, size.height * 0.6, // CP2: Lower
      endOffset.dx, endOffset.dy,
    );

    // Draw dashed line
    _drawDashedPath(canvas, path, paint);

    // Draw Start Point
    canvas.drawCircle(startOffset, 6, dotPaint);
    canvas.drawCircle(startOffset, 3, whitePaint); // Hollow effect look

    // Draw labels
    _drawLabel(canvas, locations.first.name ?? UserStorage.l10n.startPoint,
        startOffset,
        isStart: true);

    // Draw End Point
    canvas.drawCircle(endOffset, 8, dotPaint);

    // Draw End Label (Bubble style)
    if (locations.length > 1) {
      _drawBubbleLabel(
          canvas, locations.last.name ?? UserStorage.l10n.endPoint, endOffset);
    }
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    const dashWidth = 6.0;
    const dashSpace = 6.0;
    double distance = 0.0;

    final pathMetrics = path.computeMetrics();
    for (var metric in pathMetrics) {
      while (distance < metric.length) {
        final extractPath = metric.extractPath(
          distance,
          distance + dashWidth,
        );
        canvas.drawPath(extractPath, paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  void _drawLabel(Canvas canvas, String text, Offset offset,
      {bool isStart = false}) {
    final textSpan = TextSpan(
      text: text,
      style: AppTextStyles.size12.copyWith(
          color: AppColors.textSecondary, fontWeight: FontWeight.bold),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    final x = offset.dx - (textPainter.width / 2);
    final y = offset.dy + 12; // Below the dot

    // Draw background pill
    final bgRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
          x - 8, y - 4, textPainter.width + 16, textPainter.height + 8),
      const Radius.circular(AppRadius.s12),
    );

    final bgPaint = Paint()..color = AppColors.cardBackground;
    final shadowPaint = Paint()
      ..color = AppColors.shadowLight
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    canvas.drawRRect(bgRect.shift(const Offset(0, 2)), shadowPaint);
    canvas.drawRRect(bgRect, bgPaint);

    textPainter.paint(canvas, Offset(x, y));
  }

  void _drawBubbleLabel(Canvas canvas, String text, Offset offset) {
    final textSpan = TextSpan(
      text: text,
      style: AppTextStyles.size12
          .copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.bold),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    // Position: Top Left relative to the point?
    // Image shows it to the left of the point

    final x = offset.dx - textPainter.width - 24;
    final y = offset.dy - 12;

    final bgRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y - 6, textPainter.width + 24, textPainter.height + 12),
      const Radius.circular(AppRadius.s8),
    );

    final bgPaint = Paint()..color = AppColors.primary; // Indigo bubble

    canvas.drawRRect(bgRect, bgPaint);

    // Draw little arrow
    final path = Path();
    path.moveTo(bgRect.right - 4,
        bgRect.bottom - 4); // Start near bottom right of bubble
    path.lineTo(
        bgRect.right + 4, bgRect.bottom + 4); // Point towards the connect node
    path.lineTo(bgRect.right - 8, bgRect.bottom + 4);
    path.close();
    // Simplified arrow just separate triangle?

    textPainter.paint(canvas, Offset(x + 12, y));
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) =>
      oldDelegate.skin != skin || oldDelegate.locations != locations;
}
