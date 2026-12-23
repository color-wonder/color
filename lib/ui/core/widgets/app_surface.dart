import 'package:flutter/material.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

/// Unified card / panel container: card background, radius and padding all
/// come from design tokens. Use this instead of hand-rolled `Container +
/// BoxDecoration` blocks in pages.
class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    this.child,
    this.padding,
    this.margin,
    this.radius,
    this.color,
    this.border,
    this.boxShadow,
    this.gradient,
    this.onTap,
    this.width,
    this.height,
    this.alignment,
    this.constraints,
    this.clipBehavior,
  });

  final Widget? child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadiusGeometry? radius;
  final Color? color;
  final BoxBorder? border;
  final List<BoxShadow>? boxShadow;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;
  final BoxConstraints? constraints;
  final Clip? clipBehavior;

  @override
  Widget build(BuildContext context) {
    final BorderRadiusGeometry effectiveRadius = radius ?? AppRadius.lgAll;
    final EdgeInsetsGeometry effectivePadding =
        padding ?? const EdgeInsets.all(AppSpacing.lg);
    // Match Container's nesting (decoration -> padding -> alignment -> child).
    final Widget? content = child == null && alignment == null
        ? null
        : Padding(
            padding: effectivePadding,
            child: alignment == null
                ? child
                : Align(alignment: alignment!, child: child),
          );
    // A gradient-only surface must not fall back to the card background,
    // otherwise the fallback color would paint under transparent gradients.
    final Color? effectiveColor = gradient != null && color == null
        ? null
        : (color ?? AppColors.cardBackground);

    return Container(
      width: width,
      height: height,
      constraints: constraints,
      clipBehavior: clipBehavior ?? Clip.none,
      margin: margin,
      decoration: BoxDecoration(
        color: effectiveColor,
        gradient: gradient,
        borderRadius: effectiveRadius,
        border: border,
        boxShadow: boxShadow,
      ),
      child: onTap == null
          ? content
          : Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius:
                    effectiveRadius is BorderRadius ? effectiveRadius : null,
                onTap: onTap,
                child: content ?? const SizedBox.shrink(),
              ),
            ),
    );
  }
}
