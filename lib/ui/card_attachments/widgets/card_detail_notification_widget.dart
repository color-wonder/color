import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/db/app_database.dart';
import 'package:color/domain/models/card_model.dart';
import 'package:color/ui/timeline/widgets/timeline_card_detail_screen.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

/// Renders a card-detail notification in the Action Center.
///
/// Shows a compact row indicating new comments/insight on a card.
/// Tapping dismisses the notification, closes the Action Center, and
/// navigates to the card detail screen.
class CardDetailNotificationWidget extends StatefulWidget {
  const CardDetailNotificationWidget({
    super.key,
    required this.notification,
  });

  final UserNotification notification;

  @override
  State<CardDetailNotificationWidget> createState() =>
      _CardDetailNotificationWidgetState();
}

class _CardDetailNotificationWidgetState
    extends State<CardDetailNotificationWidget> {
  late final ColorRouter _router;
  CardData? _cardData;
  bool _isLoading = true;
  bool _isStale = false;

  @override
  void initState() {
    super.initState();
    _router = ColorRouter();
    _resolveCard();
  }

  Future<void> _resolveCard() async {
    final cardData = await _router.resolveCardForNotification(
      widget.notification.subjectKey,
    );

    if (!mounted) return;

    if (cardData == null) {
      // Card no longer exists — dismiss the stale notification.
      await _router.dismissNotification(widget.notification.id);
      setState(() {
        _isLoading = false;
        _isStale = true;
      });
      return;
    }

    setState(() {
      _cardData = cardData;
      _isLoading = false;
    });
  }

  String _buildDescription() {
    final payload = widget.notification.payload;
    if (payload == null) return '';

    try {
      final decoded = jsonDecode(payload) as Map<String, dynamic>;
      final signals =
          (decoded['signals'] as List?)?.cast<String>().toSet() ?? {};

      final l10n = UserStorage.l10n;
      if (signals.contains('comments') && signals.contains('insight')) {
        return l10n.cdnSignalsBoth;
      } else if (signals.contains('comments')) {
        return l10n.cdnSignalsComments;
      } else if (signals.contains('insight')) {
        return l10n.cdnSignalsInsight;
      }
    } catch (_) {}
    return '';
  }

  String _relativeTime() {
    final updatedAt = widget.notification.updatedAt;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final diff = now - updatedAt;

    if (diff < 60) return '${diff}s';
    if (diff < 3600) return '${diff ~/ 60}m';
    if (diff < 86400) return '${diff ~/ 3600}h';
    return '${diff ~/ 86400}d';
  }

  Future<void> _handleTap() async {
    final factId = widget.notification.subjectKey;

    // Dismiss first.
    await _router.dismissNotification(widget.notification.id);

    if (!mounted) return;

    // Close the Action Center sheet.
    Navigator.pop(context);

    // Navigate to card detail.
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TimelineCardDetailScreen(cardId: factId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isStale) return const SizedBox.shrink();
    if (_isLoading) return _buildSkeleton(context);

    final title = _cardData?.title?.isNotEmpty == true
        ? _cardData!.title!
        : UserStorage.l10n.untitledCard;
    final description = _buildDescription();
    final colorScheme = Theme.of(context).colorScheme;

    return AppSurface(
      margin: const EdgeInsets.symmetric(
          vertical: AppSpacing.s4, horizontal: AppSpacing.s16),
      padding: EdgeInsets.zero,
      color: Theme.of(context).cardColor,
      radius: BorderRadius.circular(AppRadius.s16),
      border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.35),
        ),
      boxShadow: [
          BoxShadow(
            color: AppColors.shadowCard,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      child: InkWell(
        onTap: _handleTap,
        borderRadius: BorderRadius.circular(AppRadius.s16),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: AppControlSizes.s18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Text(
                _relativeTime(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color:
                          colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                      fontSize: 11,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    return AppSurface(
      margin: const EdgeInsets.symmetric(
          vertical: AppSpacing.s4, horizontal: AppSpacing.s16),
      padding: const EdgeInsets.all(AppSpacing.s16),
      color: Theme.of(context).cardColor,
      radius: BorderRadius.circular(AppRadius.s16),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSurface(
                  width: 120,
                  height: 12,
                  padding: EdgeInsets.zero,
                  color: AppColors.surfaceMuted,
                  radius: BorderRadius.circular(AppRadius.s4),
                ),
                const SizedBox(height: AppSpacing.s6),
                AppSurface(
                  width: 80,
                  height: 10,
                  padding: EdgeInsets.zero,
                  color: AppColors.surfaceMuted,
                  radius: BorderRadius.circular(AppRadius.s4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
