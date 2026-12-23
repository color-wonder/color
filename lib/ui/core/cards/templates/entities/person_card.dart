import 'package:flutter/material.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class PersonCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const PersonCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final String name = data['name'] ?? 'Unknown';
    final String? avatarUrl = data['image_url'];
    final String? relation = data['relation'];
    final String? status = data['status']; // Online, Busy, etc.

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.border,
                backgroundImage:
                    avatarUrl != null ? NetworkImage(avatarUrl) : null,
                child: avatarUrl == null
                    ? Text(name.substring(0, 1).toUpperCase(),
                        style: AppTextStyles.size24
                            .copyWith(color: AppColors.textTertiary))
                    : null,
              ),
              if (status != null)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: _getStatusColor(status),
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: AppColors.cardBackground, width: 2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTextStyles.size18.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary),
                ),
                if (relation != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s4),
                    child: AppSurface(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s8, vertical: AppSpacing.s2),
                      color: AppColors.primary.withValues(alpha: 0.1),
                      radius: BorderRadius.circular(AppRadius.s12),
                      child: Text(
                        relation,
                        style: AppTextStyles.size12.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: AppColors.textTertiary),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'online':
        return AppColors.success;
      case 'busy':
        return AppColors.danger;
      case 'away':
        return AppColors.warning;
      default:
        return AppColors.textTertiary;
    }
  }
}
