import 'package:flutter/material.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:color/ui/core/cards/card_action_notification.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

/// Insight Summary Card Template
///
/// Used for displaying updates to insight generation, e.g. "Produced 1 new insight".
class InsightSummaryCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const InsightSummaryCard({
    super.key,
    required this.data,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final List<dynamic> added = data['added_insight_cards'] ?? [];
    final List<dynamic> updated = data['updated_insight_cards'] ?? [];

    final l10n = UserStorage.l10n;
    String title = l10n
        .knowledgeNewDiscovery; //data['title'] ?? l10n.knowledgeNewDiscovery;

    String content = data['content'] ?? '';
    final List<String> parts = [];
    if (added.isNotEmpty) {
      parts.add(l10n.discoveredNewInsightsCount(added.length));
    }
    if (updated.isNotEmpty) {
      parts.add(l10n.updatedExistingInsightsCount(updated.length));
    }
    if (parts.isNotEmpty) {
      content = parts.join('，');
    }

    return GlassCard(
      onTap:
          () {}, // Consume tap to prevent it from navigating to TimelineCard details
      padding: const EdgeInsets.all(AppSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              const CardActionNotification(
                  {'action': 'filter_tag', 'tag': 'insight'}).dispatch(context);
            },
            borderRadius: BorderRadius.circular(AppRadius.s8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.s8),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      color: AppColors.warning,
                      size: AppControlSizes.iconMd,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTextStyles.size17.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary),
                        ),
                        if (content.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s2),
                          Text(
                            content,
                            style: AppTextStyles.size13
                                .copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (added.isNotEmpty || updated.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s16),
            Divider(height: 1, color: AppColors.border),
            const SizedBox(height: AppSpacing.s16),
          ],
          if (added.isNotEmpty)
            _buildListSection(
                context, l10n.sectionNewInsights, added, AppColors.success),
          if (updated.isNotEmpty)
            _buildListSection(context, l10n.sectionUpdatedInsights, updated,
                AppColors.accentBlue),
        ],
      ),
    );
  }

  Widget _buildListSection(BuildContext context, String title,
      List<dynamic> items, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.size12.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textTertiary,
                letterSpacing: 0.5),
          ),
          const SizedBox(height: AppSpacing.s8),
          ...items.map((item) {
            final String itemTitle =
                item['title'] ?? UserStorage.l10n.unnamedInsight;
            final String? itemId = item['id'];
            return InkWell(
              onTap: itemId != null
                  ? () {
                      CardActionNotification(
                              {'action': 'navigate_to_card', 'card_id': itemId})
                          .dispatch(context);
                    }
                  : null,
              borderRadius: BorderRadius.circular(AppRadius.s6),
              child: Padding(
                padding: const EdgeInsets.only(
                    bottom: AppSpacing.s8,
                    top: AppSpacing.s4,
                    left: AppSpacing.s4,
                    right: AppSpacing.s4),
                child: Row(
                  children: [
                    Icon(Icons.circle, size: AppControlSizes.s6, color: iconColor),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(
                      child: Text(
                        itemTitle,
                        style: AppTextStyles.size15
                            .copyWith(color: AppColors.textPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
