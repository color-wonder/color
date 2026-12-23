import 'package:flutter/material.dart';
import 'package:color/ui/core/widgets/adaptive_icon.dart';
import 'package:color/domain/models/tag_model.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

/// Compact Card Template
///
/// Minimalist design for lightweight logs (horizontal layout).
/// - Layout: Row(Icon, Title, Details)
/// - Good for: Habits, Water, Quick logs
class CompactCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const CompactCard({
    super.key,
    required this.data,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String title = data['title'] ?? '';
    final String? icon = data['icon'];
    // Support 'details' as List or String (if joined previously)
    final List<String> details = _getDetails();

    // Parse color
    Color themeColor = AppColors.accentBlue;
    if (data['color'] != null) {
      try {
        if (data['color'] is String) {
          themeColor = Color(
              int.parse((data['color'] as String).replaceAll('#', '0xFF')));
        }
      } catch (_) {}
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.s12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
        child: Row(
          mainAxisSize: MainAxisSize.min, // Compact
          children: [
            // Icon Container
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: themeColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: icon != null
                  ? AdaptiveIcon(
                      icon: icon,
                      iconType: TagIconType.flutter_icon,
                      size: 14,
                      color: themeColor,
                    )
                  : Icon(
                      Icons.notifications_none_rounded,
                      color: themeColor,
                      size: AppControlSizes.s14,
                    ),
            ),
            const SizedBox(width: AppSpacing.s8),
            // Content
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: title,
                      style: AppTextStyles.size15.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.2),
                    ),
                    if (details.isNotEmpty) ...[
                      const TextSpan(
                        text: '  ', // Slightly more space
                      ),
                      TextSpan(
                        text: details.join(' · '),
                        style: AppTextStyles.size13.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                            height: 1.2),
                      ),
                    ],
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _getDetails() {
    final rawParams = data['details'];
    if (rawParams == null) return [];
    if (rawParams is List) {
      return rawParams.map((e) => e.toString()).toList();
    }
    return [];
  }
}
