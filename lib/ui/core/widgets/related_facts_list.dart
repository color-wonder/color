import 'package:flutter/material.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/domain/models/timeline_card_model.dart';
import 'package:color/ui/core/cards/native_card_factory.dart';
import 'package:color/ui/core/widgets/html_webview_card.dart';
import 'package:color/ui/timeline/widgets/timeline_card_detail_screen.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class RelatedFactsList extends StatefulWidget {
  final List<String> factIds;

  const RelatedFactsList({super.key, required this.factIds});

  @override
  State<RelatedFactsList> createState() => _RelatedFactsListState();
}

class _RelatedFactsListState extends State<RelatedFactsList> {
  final List<TimelineCardModel> _cards = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCards();
  }

  Future<void> _fetchCards() async {
    final api = ColorRouter();
    final cards = <TimelineCardModel>[];

    for (final id in widget.factIds) {
      try {
        // Assume id is fact_id directly
        final card = await api.fetchTimelineCard(id);
        if (card != null) {
          cards.add(card);
        }
      } catch (e) {
        debugPrint('Failed to fetch related fact $id: $e');
      }
    }

    if (mounted) {
      setState(() {
        _cards.addAll(cards);
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s20),
        child: Center(child: AgentLogoLoading()),
      );
    }

    if (_cards.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min, // Ensure it doesn't take infinite height
      children: [
        const SizedBox(height: AppSpacing.s16),
        Divider(height: 32, thickness: 1, color: AppColors.border),
        Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.s16),
          child: Text(
            UserStorage.l10n.relatedTimelines,
            style: AppTextStyles.size16.copyWith(
                fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
        ),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _cards.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s12),
          itemBuilder: (context, index) {
            return _buildCardItem(context, _cards[index]);
          },
        ),
        const SizedBox(height: AppSpacing.s32),
      ],
    );
  }

  Widget _buildCardItem(BuildContext context, TimelineCardModel card) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TimelineCardDetailScreen(cardId: card.id),
          ),
        );
      },
      child: AppSurface(
        padding: const EdgeInsets.all(AppSpacing.s12),
        color: AppColors.cardBackground,
        radius: BorderRadius.circular(AppRadius.s16),
        border: Border.all(color: AppColors.textTertiary),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Date Header
            Text(
              card.displayTime(UserStorage.l10n),
              style: AppTextStyles.size12.copyWith(
                  color: AppColors.textSecondary, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: AppSpacing.s8),

            // Content
            if (card.html != null)
              HtmlWebViewCard(
                html: card.html!,
                config: HtmlWebViewConfig.relatedCard(),
              )
            else if (card.uiConfigs.isNotEmpty)
              ...card.uiConfigs.asMap().entries.map((entry) {
                final index = entry.key;
                final config = entry.value;
                final isLast = index == card.uiConfigs.length - 1;

                if (config.templateId == 'legacy_html') {
                  final html = config.data['html'] as String?;
                  if (html != null && html.isNotEmpty) {
                    return Padding(
                      padding:
                          EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.s8),
                      child: HtmlWebViewCard(
                        html: html,
                        config: HtmlWebViewConfig.relatedCard(),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.s8),
                  child: NativeCardFactory.build(
                    status: card.status,
                    templateId: config.templateId,
                    data: config.data,
                    title: card.title ?? '',
                    tags: card.tags,
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
