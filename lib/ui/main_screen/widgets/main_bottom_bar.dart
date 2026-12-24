import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/domain/models/app_skin.dart';
import 'package:color/utils/user_storage.dart';

/// Bottom navigation for the five main tabs:
/// Timeline / Todo / Mood Diary / Library / AI.
///
/// The old center capture button moved to a small floating quick-note button
/// above the AI tab.
class MainBottomBar extends StatelessWidget {
  const MainBottomBar({
    super.key,
    required this.currentTab,
    required this.onTimelineTap,
    this.onTodoTap,
    this.onMoodTap,
    this.onLibraryTap,
    this.onAiTap,
    this.onQuickNoteTap,
    this.quickNoteButtonKey,
    this.timelineTabKey,
    this.todoTabKey,
    this.moodTabKey,
    this.libraryTabKey,
    this.aiTabKey,
  });

  final int currentTab;
  final VoidCallback onTimelineTap;
  final VoidCallback? onTodoTap;
  final VoidCallback? onMoodTap;
  final VoidCallback? onLibraryTap;
  final VoidCallback? onAiTap;
  final VoidCallback? onQuickNoteTap;
  final Key? quickNoteButtonKey;
  final Key? timelineTabKey;
  final Key? todoTabKey;
  final Key? moodTabKey;
  final Key? libraryTabKey;
  final Key? aiTabKey;

  static const double designWidth = 393;
  static const double barHeight = 60;
  static const double designHeight = 116;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final l10n = UserStorage.l10n;
    final showQuickNoteButton = currentTab != 4;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FittedBox(
          fit: BoxFit.fitWidth,
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: designWidth,
            height: showQuickNoteButton ? designHeight : barHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: barHeight,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _NavBarPainter(AppColors.skin),
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: ColoredBox(color: AppColors.cardBackground),
                        ),
                      ),
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _NavBarBorderPainter(AppColors.skin),
                        ),
                      ),
                      Positioned.fill(
                        left: AppSpacing.s8,
                        right: AppSpacing.s8,
                        child: Row(
                          children: [
                            Expanded(
                              child: _BottomTab(
                                key: timelineTabKey,
                                selected: currentTab == 0,
                                label: l10n.bottomNavTimeline,
                                semanticLabel: l10n.bottomNavTimeline,
                                iconPath: 'assets/icons/tab_timeline_active.svg',
                                onTap: onTimelineTap,
                              ),
                            ),
                            Expanded(
                              child: _BottomTab(
                                key: todoTabKey,
                                selected: currentTab == 1,
                                label: l10n.bottomNavTodo,
                                semanticLabel: l10n.bottomNavTodo,
                                iconPath: 'assets/icons/tab_todo.svg',
                                onTap: onTodoTap ?? () {},
                              ),
                            ),
                            Expanded(
                              child: _BottomTab(
                                key: moodTabKey,
                                selected: currentTab == 2,
                                label: l10n.moodDiary,
                                semanticLabel: l10n.moodDiary,
                                iconPath: 'assets/icons/tab_mood.svg',
                                onTap: onMoodTap ?? () {},
                              ),
                            ),
                            Expanded(
                              child: _BottomTab(
                                key: libraryTabKey,
                                selected: currentTab == 3,
                                label: l10n.bottomNavLibrary,
                                semanticLabel: l10n.bottomNavLibrary,
                                iconPath: 'assets/icons/tab_library_inactive.svg',
                                onTap: onLibraryTap ?? () {},
                              ),
                            ),
                            Expanded(
                              child: _BottomTab(
                                key: aiTabKey,
                                selected: currentTab == 4,
                                label: l10n.bottomNavAi,
                                semanticLabel: l10n.bottomNavAi,
                                iconPath: 'assets/icons/tab_ai.svg',
                                onTap: onAiTap ?? () {},
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (showQuickNoteButton)
                  Positioned(
                    top: 0,
                    right: AppSpacing.s18,
                    width: AppControlSizes.s44,
                    height: AppControlSizes.s44,
                    child: _QuickNoteButton(
                      key: quickNoteButtonKey,
                      semanticLabel: l10n.quickNoteButtonTooltip,
                      onTap: onQuickNoteTap ?? () {},
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (bottomInset > 0)
          ColoredBox(
            color: AppColors.cardBackground,
            child: SizedBox(height: bottomInset),
          ),
      ],
    );
  }
}

class _BottomTab extends StatelessWidget {
  const _BottomTab({
    super.key,
    required this.selected,
    required this.label,
    required this.semanticLabel,
    required this.iconPath,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final String semanticLabel;
  final String iconPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.tabActive : AppColors.tabInactive;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              iconPath,
              width: AppControlSizes.s22,
              height: AppControlSizes.s22,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
            const SizedBox(height: AppSpacing.s5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bottomNavLabel.copyWith(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickNoteButton extends StatelessWidget {
  const _QuickNoteButton({
    super.key,
    required this.semanticLabel,
    required this.onTap,
  });

  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AppSurface(
          width: AppControlSizes.s44,
          height: AppControlSizes.s44,
          padding: EdgeInsets.zero,
          radius: AppRadius.pillAll,
          color: AppColors.cardBackground,
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
          alignment: Alignment.center,
          child: Icon(
            Icons.edit_outlined,
            size: AppControlSizes.iconSm,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _NavBarPainter extends CustomPainter {
  const _NavBarPainter(this.skin);

  final AppSkin skin;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _barPath(size);

    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(-50, -50, size.width + 100, size.height + 50),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.shadowCard
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10.0),
    );
    canvas.restore();

    canvas.drawPath(path, Paint()..color = AppColors.cardBackground);
  }

  @override
  bool shouldRepaint(covariant _NavBarPainter oldDelegate) =>
      oldDelegate.skin != skin;
}

class _NavBarBorderPainter extends CustomPainter {
  const _NavBarBorderPainter(this.skin);

  final AppSkin skin;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      _barPath(size),
      Paint()
        ..color = AppColors.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
  }

  @override
  bool shouldRepaint(covariant _NavBarBorderPainter oldDelegate) =>
      oldDelegate.skin != skin;
}

Path _barPath(Size size) {
  const radius = 24.0;
  final path = Path()
    ..moveTo(0, radius)
    ..quadraticBezierTo(0, 0, radius, 0)
    ..lineTo(size.width - radius, 0)
    ..quadraticBezierTo(size.width, 0, size.width, radius)
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();
  return path;
}
