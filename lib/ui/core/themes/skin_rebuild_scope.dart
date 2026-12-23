import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/system_ui_style.dart';

/// Rebuilds the mounted widget tree in place when [AppColors.skinNotifier]
/// fires, so every widget re-reads the new palette without remounting routes
/// or losing state (scroll offsets, drafts, chat streams, open sheets).
class SkinRebuildScope extends StatefulWidget {
  const SkinRebuildScope({super.key, required this.builder});

  /// Builds the subtree that must follow the active skin. Re-invoked on every
  /// skin change so `MaterialApp` receives a freshly built theme.
  final WidgetBuilder builder;

  @override
  State<SkinRebuildScope> createState() => _SkinRebuildScopeState();
}

class _SkinRebuildScopeState extends State<SkinRebuildScope> {
  @override
  void initState() {
    super.initState();
    AppColors.skinNotifier.addListener(_handleSkinChanged);
  }

  @override
  void dispose() {
    AppColors.skinNotifier.removeListener(_handleSkinChanged);
    super.dispose();
  }

  void _handleSkinChanged() {
    if (!mounted) return;
    applyAppSystemUiOverlayStyle();
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _rebuildTree();
      });
      return;
    }
    _rebuildTree();
  }

  void _rebuildTree() {
    setState(() {});
    void markChildren(Element element) {
      element.visitChildren((child) {
        child.markNeedsBuild();
        markChildren(child);
      });
    }

    markChildren(context as Element);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
