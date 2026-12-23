import 'package:flutter/material.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class ConversationCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const ConversationCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    final List<dynamic> rawMessages = data['messages'] ?? [];
    // Show last 3 messages
    final messages = rawMessages
        .take(3)
        .toList(); // Actually usually we want latest at bottom, but let's just show list.
    // If we want chronological, we might need to reverse if data is new->old. Assuming data is old->new (chat log).

    final String title = data['title'] ?? 'Conversation';

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.s16, horizontal: AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header (optional, maybe just title)
          Padding(
            padding: const EdgeInsets.only(
                left: AppSpacing.s4, bottom: AppSpacing.s12),
            child: Text(
              title,
              style: AppTextStyles.size12.copyWith(
                  fontWeight: FontWeight.w700, color: AppColors.textTertiary),
            ),
          ),

          if (messages.isEmpty)
            Center(
                child: Text(UserStorage.l10n.noMessages,
                    style: AppTextStyles.plain
                        .copyWith(color: AppColors.textTertiary))),

          // Chat Bubbles
          ...messages.map((m) {
            final String text = m['text'] ?? '';
            final String sender = m['sender'] ?? '';
            final bool isMe = m['isMe'] == true || sender == 'me';

            return Align(
              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
              child: AppSurface(
                constraints: const BoxConstraints(maxWidth: 240),
                margin: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12, vertical: AppSpacing.s8),
                color: isMe ? AppColors.accentBlue : AppColors.background,
                radius: BorderRadius.only(
                    topLeft: const Radius.circular(AppRadius.s12),
                    topRight: const Radius.circular(AppRadius.s12),
                    bottomLeft: isMe
                        ? const Radius.circular(AppRadius.s12)
                        : const Radius.circular(AppRadius.s2),
                    bottomRight: isMe
                        ? const Radius.circular(AppRadius.s2)
                        : const Radius.circular(AppRadius.s12),
                  ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isMe)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s2),
                        child: Text(sender,
                            style: AppTextStyles.size10.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary)),
                      ),
                    Text(
                      text,
                      style: AppTextStyles.size13.copyWith(
                          color: isMe
                              ? AppColors.onPrimary
                              : AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}
