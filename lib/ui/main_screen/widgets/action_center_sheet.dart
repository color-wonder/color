import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/db/app_database.dart';
import 'package:color/data/services/card_attachment_service.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/ui/card_attachments/card_attachment_data.dart';
import 'package:color/ui/card_attachments/card_attachment_factory.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class ActionCenterSheet extends StatefulWidget {
  const ActionCenterSheet({
    super.key,
    this.loadPendingAttachments,
  });

  final Future<List<CardAttachmentData>> Function()? loadPendingAttachments;

  @override
  State<ActionCenterSheet> createState() => _ActionCenterSheetState();
}

class _ActionCenterSheetState extends State<ActionCenterSheet>
    with SingleTickerProviderStateMixin {
  List<CardAttachmentData>? _items;
  bool _isLoading = true;
  bool _isDismissing = false;

  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: AppDurations.ms300,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _load();
    EventBusService.instance.addHandler(
      EventBusMessageType.attachmentsChanged,
      _onAttachmentsChanged,
    );
    EventBusService.instance.addHandler(
      EventBusMessageType.cardUpdated,
      _onCardUpdated,
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    EventBusService.instance.removeHandler(
      EventBusMessageType.attachmentsChanged,
      _onAttachmentsChanged,
    );
    EventBusService.instance.removeHandler(
      EventBusMessageType.cardUpdated,
      _onCardUpdated,
    );
    super.dispose();
  }

  void _onAttachmentsChanged(EventBusMessage message) {
    _load();
  }

  void _onCardUpdated(EventBusMessage message) {
    _load();
  }

  Future<void> _load() async {
    final loadAttachments = widget.loadPendingAttachments ??
        CardAttachmentService.instance.getPendingAttachments;
    final items = await loadAttachments();
    if (!mounted) return;
    setState(() {
      _items = items;
      _isLoading = false;
    });
    if ((_items ?? const []).isNotEmpty) {
      _fadeController.forward();
    }
  }

  /// Count items by type.
  Map<String, int> _countByType() {
    final items = _items ?? [];
    final counts = <String, int>{};
    for (final item in items) {
      counts[item.type] = (counts[item.type] ?? 0) + 1;
    }
    return counts;
  }

  /// Clear all — direct action.
  Future<void> _clearAll() async {
    await _performDismiss(null);
  }

  /// Show per-type options via dropdown.
  void _showTypeMenu() {
    final counts = _countByType();
    if (counts.isEmpty) return;

    final l10n = UserStorage.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _DismissOptionsSheet(
        counts: counts,
        l10n: l10n,
        colorScheme: colorScheme,
        onDismiss: (String? type) {
          Navigator.pop(ctx);
          _performDismiss(type);
        },
      ),
    );
  }

  Future<void> _performDismiss(String? type) async {
    if (_isDismissing) return;
    setState(() => _isDismissing = true);

    HapticFeedback.mediumImpact();

    final count = await CardAttachmentService.instance.dismissAllPending(
      type: type,
    );

    if (!mounted) return;

    setState(() => _isDismissing = false);

    if (count > 0) {
      final l10n = UserStorage.l10n;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.dismissedCount(count)),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.s12),
          ),
          margin: const EdgeInsets.fromLTRB(
              AppSpacing.s16, 0, AppSpacing.s16, AppSpacing.s16),
          duration: AppDurations.sec2,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AppDatabase.isInitialized) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;

    return AppSurface(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
        minHeight: MediaQuery.of(context).size.height * 0.5,
      ),
      padding: EdgeInsets.zero,
      color: colorScheme.surface,
      radius: const BorderRadius.vertical(top: Radius.circular(AppRadius.s28)),
      boxShadow: [
          BoxShadow(
            color: AppColors.shadowCard,
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: AppSurface(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(top: AppSpacing.s12),
              padding: EdgeInsets.zero,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.25),
              radius: BorderRadius.circular(AppRadius.s2),
            ),
          ),

          // Header
          _buildHeader(colorScheme),

          // Divider
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
            child: Divider(
              height: 1,
              color: colorScheme.outlineVariant.withValues(alpha: 0.3),
            ),
          ),

          // Content
          Expanded(child: _buildContent(colorScheme)),
        ],
      ),
    );
  }

  Widget _buildHeader(ColorScheme colorScheme) {
    final l10n = UserStorage.l10n;
    final attachmentCount = _items?.length ?? 0;
    final hasItems = attachmentCount > 0;
    final itemCount = attachmentCount;
    final hasMultipleTypes = _countByType().length > 1;
    final hasDismissibleItems = attachmentCount > 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s24, AppSpacing.s16, AppSpacing.s16, AppSpacing.s16),
      child: Row(
        children: [
          // Title + count badge
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    l10n.actionCenterTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.size18.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3),
                  ),
                ),
                if (hasItems) ...[
                  const SizedBox(width: AppSpacing.s8),
                  AppSurface(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s7, vertical: AppSpacing.s2),
                    color: AppColors.primary.withValues(alpha: 0.1),
                    radius: BorderRadius.circular(AppRadius.s10),
                    child: Text(
                      '$itemCount',
                      style: AppTextStyles.size12.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Clear button
          if (hasDismissibleItems) ...[
            const SizedBox(width: AppSpacing.s8),
            Flexible(
              child: Align(
                alignment: Alignment.centerRight,
                child: _ClearButtonGroup(
                  isDismissing: _isDismissing,
                  hasMultipleTypes: hasMultipleTypes,
                  onClearAll: _clearAll,
                  onShowTypeMenu: _showTypeMenu,
                ),
              ),
            ),
          ],
          const SizedBox(width: AppSpacing.s8),

          // Close button
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Icon(
              Icons.close_rounded,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
              size: AppControlSizes.s22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(ColorScheme colorScheme) {
    if (_isLoading) {
      return const Center(child: AgentLogoLoading());
    }

    final items = _items ?? const [];

    if (items.isEmpty) {
      return FadeTransition(
        opacity: _fadeAnimation,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s20),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.4,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.inbox_rounded,
                  size: AppControlSizes.s48,
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              Text(
                UserStorage.l10n.noPendingActions,
                style: AppTextStyles.size15.copyWith(
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(0, AppSpacing.s12, 0, AppSpacing.s24),
      itemCount: items.length,
      separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.s6),
      itemBuilder: (context, index) {
        final item = items[index];
        return KeyedSubtree(
          key: ValueKey(item.id),
          child: CardAttachmentFactory.build(item),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Clear button group: [Clear All] [▼]
// ---------------------------------------------------------------------------

class _ClearButtonGroup extends StatelessWidget {
  const _ClearButtonGroup({
    required this.isDismissing,
    required this.hasMultipleTypes,
    required this.onClearAll,
    required this.onShowTypeMenu,
  });

  final bool isDismissing;
  final bool hasMultipleTypes;
  final VoidCallback onClearAll;
  final VoidCallback onShowTypeMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 156),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Main clear text button
          Flexible(
            child: GestureDetector(
              onTap: isDismissing ? null : onClearAll,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isDismissing)
                    SizedBox(
                      width: AppSpacing.s13,
                      height: AppSpacing.s13,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.5,
                        color: AppColors.textTertiary,
                      ),
                    )
                  else
                    Icon(
                      Icons.clear_all_rounded,
                      size: AppControlSizes.iconSm,
                      color: AppColors.textSecondary,
                    ),
                  const SizedBox(width: AppSpacing.s3),
                  Flexible(
                    child: Text(
                      l10n.dismissAllNotifications,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.size13.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Dropdown arrow (only if multiple types)
          if (hasMultipleTypes) ...[
            const SizedBox(width: AppSpacing.s4),
            GestureDetector(
              onTap: isDismissing ? null : onShowTypeMenu,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8, vertical: AppSpacing.s8),
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: AppControlSizes.iconMd,
                  color: AppColors.textTertiary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Dismiss options bottom sheet (per-type selection)
// ---------------------------------------------------------------------------

class _DismissOptionsSheet extends StatelessWidget {
  const _DismissOptionsSheet({
    required this.counts,
    required this.l10n,
    required this.colorScheme,
    required this.onDismiss,
  });

  final Map<String, int> counts;
  final dynamic l10n;
  final ColorScheme colorScheme;
  final void Function(String? type) onDismiss;

  String _typeLabel(String type) {
    switch (type) {
      case CardAttachmentType.systemAction:
        return l10n.dismissTypeSystemAction;
      case CardAttachmentType.clarificationRequest:
        return l10n.dismissTypeClarification;
      case CardAttachmentType.cardDetailNotification:
        return l10n.dismissTypeCardUpdate;
      default:
        return type;
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case CardAttachmentType.systemAction:
        return Icons.event_note_rounded;
      case CardAttachmentType.clarificationRequest:
        return Icons.help_outline_rounded;
      case CardAttachmentType.cardDetailNotification:
        return Icons.article_outlined;
      default:
        return Icons.circle_outlined;
    }
  }

  Color _typeColor(String type) {
    switch (type) {
      case CardAttachmentType.systemAction:
        return AppColors.success;
      case CardAttachmentType.clarificationRequest:
        return AppColors.warning;
      case CardAttachmentType.cardDetailNotification:
        return AppColors.primary;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      margin: const EdgeInsets.all(AppSpacing.s12),
      padding: EdgeInsets.zero,
      color: colorScheme.surface,
      radius: BorderRadius.circular(AppRadius.s24),
      boxShadow: [
          BoxShadow(
            color: AppColors.shadowCard,
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.s24, AppSpacing.s20, AppSpacing.s24, AppSpacing.s12),
            child: Row(
              children: [
                Icon(
                  Icons.filter_list_rounded,
                  size: AppControlSizes.iconMd,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.s10),
                Text(
                  l10n.dismissByType,
                  style: AppTextStyles.size16.copyWith(
                      fontWeight: FontWeight.w700, letterSpacing: -0.3),
                ),
              ],
            ),
          ),

          Divider(
            height: 1,
            indent: 24,
            endIndent: 24,
            color: colorScheme.outlineVariant.withValues(alpha: 0.3),
          ),

          const SizedBox(height: AppSpacing.s8),

          // Per-type options
          ...counts.entries.map(
            (entry) => _DismissOptionTile(
              icon: _typeIcon(entry.key),
              iconColor: _typeColor(entry.key),
              label: _typeLabel(entry.key),
              count: entry.value,
              onTap: () => onDismiss(entry.key),
            ),
          ),

          const SizedBox(height: AppSpacing.s12),

          // Cancel
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16, 0, AppSpacing.s16, AppSpacing.s16),
            child: SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.s14),
                  ),
                  backgroundColor: colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.5),
                ),
                child: Text(
                  MaterialLocalizations.of(context).cancelButtonLabel,
                  style: AppTextStyles.size15.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurfaceVariant),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DismissOptionTile extends StatelessWidget {
  const _DismissOptionTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s24, vertical: AppSpacing.s12),
        child: Row(
          children: [
            AppSurface(
              padding: const EdgeInsets.all(AppSpacing.s8),
              color: iconColor.withValues(alpha: 0.1),
              radius: BorderRadius.circular(AppRadius.s10),
              child: Icon(icon, size: AppControlSizes.s18, color: iconColor),
            ),
            const SizedBox(width: AppSpacing.s14),
            Expanded(
              child: Text(
                label,
                style:
                    AppTextStyles.size15.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
            AppSurface(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s10, vertical: AppSpacing.s4),
              color: iconColor.withValues(alpha: 0.08),
              radius: BorderRadius.circular(AppRadius.s12),
              child: Text(
                '$count',
                style: AppTextStyles.size13
                    .copyWith(fontWeight: FontWeight.w600, color: iconColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
