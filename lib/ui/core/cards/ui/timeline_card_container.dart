import 'package:flutter/material.dart';
import 'package:color/ui/core/cards/style/timeline_theme.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/domain/models/app_skin.dart';

enum TimelineCardVariant {
  glass,
  immersive,
  canvas,
  receipt,
  outline,
}

class TimelineCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final TimelineCardVariant variant;
  final EdgeInsetsGeometry padding;
  final Color? customBackgroundColor;

  const TimelineCard({
    super.key,
    required this.child,
    this.onTap,
    this.variant = TimelineCardVariant.glass,
    this.padding = const EdgeInsets.all(AppSpacing.s20),
    this.customBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.zero,
      decoration: _buildDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: _buildContent(),
        ),
      ),
    );
  }

  BoxDecoration _buildDecoration() {
    switch (variant) {
      case TimelineCardVariant.receipt:
        return BoxDecoration(
          color: customBackgroundColor ?? AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppRadius.s24),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.85)),
          boxShadow: [TimelineTheme.shadows.card],
        );
      case TimelineCardVariant.immersive:
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.inverseSurface,
              AppColors.inverseSurface,
            ],
          ),
          borderRadius: BorderRadius.circular(AppRadius.s24),
          boxShadow: [TimelineTheme.shadows.float],
        );
      case TimelineCardVariant.outline:
        return BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.s24),
          border: Border.all(
              color: TimelineTheme.colors.textTertiary.withValues(alpha: 0.3)),
        );
      case TimelineCardVariant.canvas:
        return BoxDecoration(
          color: customBackgroundColor ?? AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppRadius.s24),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.80)),
          boxShadow: [TimelineTheme.shadows.card],
        );
      case TimelineCardVariant.glass:
        return BoxDecoration(
          color: customBackgroundColor ?? AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppRadius.s20),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.72)),
          boxShadow: [TimelineTheme.shadows.card],
        );
    }
  }

  Widget _buildContent() {
    Widget content = Padding(padding: padding, child: child);

    if (variant == TimelineCardVariant.glass) {
      // Simple white card — no backdrop blur
      return content;
    }

    if (variant == TimelineCardVariant.canvas) {
      return Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _DotGridPainter(AppColors.skin)),
          ),
          content,
        ],
      );
    }

    return content;
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter(this.skin);

  final AppSkin skin;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = TimelineTheme.colors.textTertiary.withValues(alpha: 0.15);
    const spacing = 20.0;
    for (var x = 0.0; x < size.width; x += spacing) {
      for (var y = 0.0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) =>
      oldDelegate.skin != skin;
}
