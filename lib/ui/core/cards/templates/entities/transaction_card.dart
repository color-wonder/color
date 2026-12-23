import 'package:flutter/material.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/user_storage.dart';

class TransactionCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const TransactionCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final String merchant = data['merchant'] ?? 'Merchant';
    final String amount = data['amount']?.toString() ?? '0.00';
    final String location = data['location'] ?? 'Online';
    final List<Map<String, dynamic>> items = (data['items'] as List<dynamic>?)
            ?.map((item) =>
                item is Map<String, dynamic> ? item : <String, dynamic>{})
            .toList() ??
        [];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
      child: Stack(
        children: [
          // Background simulation for receipt
          GlassCard(
            onTap: onTap,
            padding: EdgeInsets.zero,
            borderRadius: 20,
            child: Column(
              children: [
                // Top Half
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.s20),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Icon(Icons.shopping_bag_outlined,
                            color: AppColors.textSecondary,
                            size: AppControlSizes.iconMd),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              merchant,
                              style: AppTextStyles.size15.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            Text(
                              location,
                              style: AppTextStyles.size11
                                  .copyWith(color: AppColors.textTertiary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 130),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              UserStorage.l10n.cardTotalLabel,
                              style: AppTextStyles.size10.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textTertiary,
                                  letterSpacing: 1.0),
                            ),
                            Text(
                              amount,
                              textAlign: TextAlign.right,
                              style: AppTextStyles.size20.copyWith(
                                  fontWeight: FontWeight.w900,
                                  fontFamily: 'monospace',
                                  color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Separator
                _buildDashedLine(),
                // Items
                if (items.isNotEmpty)
                  Container(
                    width: double.infinity,
                    color: AppColors.background, // Slight offset color
                    padding: const EdgeInsets.all(AppSpacing.s20),
                    child: Column(
                      children: [
                        for (var i = 0; i < items.length; i++) ...[
                          if (i > 0) const SizedBox(height: AppSpacing.s8),
                          _buildLineItem(
                            items[i]['name'] as String? ?? 'Item ${i + 1}',
                            items[i]['amount']?.toString() ?? '0.00',
                          ),
                        ],
                      ],
                    ),
                  ),
                // Bottom
                Container(
                  height: 12,
                  color: AppColors.background,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineItem(String name, String price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            name,
            style:
                AppTextStyles.size13.copyWith(color: AppColors.textSecondary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Text(
          price,
          style: AppTextStyles.size13
              .copyWith(fontFamily: 'monospace', color: AppColors.textPrimary),
        ),
      ],
    );
  }

  Widget _buildDashedLine() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 5.0;
        final dashCount = (boxWidth / (2 * dashWidth)).floor();
        return Flex(
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: AppSpacing.s1,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.surfaceMuted),
              ),
            );
          }),
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: Axis.horizontal,
        );
      },
    );
  }
}
