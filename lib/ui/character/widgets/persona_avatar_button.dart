import 'dart:async';

import 'package:flutter/material.dart';
import 'package:color/domain/models/character_model.dart';
import 'package:color/ui/character/view_models/persona_avatar_viewmodel.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/widgets/character_avatar.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

const _avatarDotInk = Colors.white; // health-guard: allow 头像角落高光圆点固定白

/// Small avatar button in the timeline header.
/// Shows the user's primary companion character with an unread badge.
/// Tap to open chat.
class PersonaAvatarButton extends StatefulWidget {
  const PersonaAvatarButton({
    super.key,
    required this.viewModel,
    required this.onTap,
  });

  final PersonaAvatarViewModel viewModel;
  final ValueChanged<CharacterModel> onTap;

  @override
  State<PersonaAvatarButton> createState() => _PersonaAvatarButtonState();
}

class _PersonaAvatarButtonState extends State<PersonaAvatarButton> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(widget.viewModel.ensureLoaded());
    });
  }

  @override
  void didUpdateWidget(PersonaAvatarButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      unawaited(widget.viewModel.ensureLoaded());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final character = widget.viewModel.character;
        if (character == null) {
          return const SizedBox(width: AppSpacing.s36, height: AppSpacing.s36);
        }

        return GestureDetector(
          onTap: () => widget.onTap(character),
          child: SizedBox(
            width: AppSpacing.s36,
            height: AppSpacing.s36,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Center(
                  child: _CompanionAvatarFrame(character: character),
                ),
                if (widget.viewModel.unreadCount > 0)
                  _UnreadBadge(count: widget.viewModel.unreadCount),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CompanionAvatarFrame extends StatelessWidget {
  const _CompanionAvatarFrame({required this.character});

  final CharacterModel character;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      width: 36,
      height: 36,
      padding: EdgeInsets.zero,
      color: AppColors.primary,
      radius: BorderRadius.circular(AppRadius.s13),
      boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Center(
            child: Icon(
              Icons.forum_rounded,
              size: AppControlSizes.s19,
              color: AppColors.onPrimary,
            ),
          ),
          Positioned(
            left: -3,
            bottom: -3,
            child: Container(
              width: 18,
              height: 18,
              padding: const EdgeInsets.all(AppSpacing.s1_5),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.22),
                ),
              ),
              child: CharacterAvatar(
                avatar: character.avatar,
                name: character.name,
                size: 15,
                backgroundColor: AppColors.avatarPaperBg,
              ),
            ),
          ),
          Positioned(
            right: 4,
            bottom: 4,
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: _avatarDotInk.withValues(alpha: 0.82),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: -2,
      right: -3,
      child: AppSurface(
        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
        color: AppColors.danger,
        radius: BorderRadius.circular(AppRadius.s8),
        border: Border.all(color: AppColors.onDanger, width: 1),
        child: Center(
          child: Text(
            count > 99 ? '99+' : '$count',
            style: AppTextStyles.size10.copyWith(
                color: AppColors.onDanger,
                fontWeight: FontWeight.w600,
                height: 1),
          ),
        ),
      ),
    );
  }
}
