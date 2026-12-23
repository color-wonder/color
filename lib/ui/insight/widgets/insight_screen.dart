import 'dart:async';

import 'package:flutter/material.dart';

import 'package:color/domain/models/knowledge_insight_card.dart';
import 'package:color/ui/insight/view_models/insight_viewmodel.dart';
import 'insight_detail_page.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/ui/core/cards/native_widget_factory.dart';
import 'package:color/ui/core/widgets/html_webview_card.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/insight/widgets/insight_preview_data.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

const _insightActionScrim =
    Color(0x99000000); // health-guard: allow 洞察卡片操作层遮罩固定半透明黑

/// Insight screen - global knowledge analytics. Receives [viewModel] from parent (Compass-style).
class InsightScreen extends StatefulWidget {
  final InsightViewModel viewModel;
  final bool isEmbedded;

  const InsightScreen({
    super.key,
    required this.viewModel,
    this.isEmbedded = false,
  });

  @override
  State<InsightScreen> createState() => _InsightScreenState();
}

class _InsightScreenState extends State<InsightScreen> {
  Future<void> _onTogglePin(
    InsightViewModel vm,
    KnowledgeInsightCard item,
  ) async {
    try {
      final outcome = await vm.togglePin(item);
      if (!mounted) return;
      if (outcome == InsightActionOutcome.ignored) return;
      if (outcome == InsightActionOutcome.rejected) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.operationFailed(UserStorage.l10n.unknownError),
        );
        return;
      }
      ToastHelper.showSuccess(
        context,
        item.isPinned
            ? UserStorage.l10n.unpinned
            : UserStorage.l10n.pinnedStyle,
      );
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.operationFailed(e.toString()),
        );
      }
    }
  }

  Future<void> _saveSortOrder(InsightViewModel vm) async {
    try {
      final outcome = await vm.saveSortOrder();
      if (!mounted) return;
      if (outcome == InsightActionOutcome.ignored) return;
      if (outcome == InsightActionOutcome.rejected) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.sortSaveFailed(UserStorage.l10n.unknownError),
        );
        return;
      }
      ToastHelper.showSuccess(context, UserStorage.l10n.sortUpdated);
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.sortSaveFailed(e.toString()),
        );
      }
    }
  }

  Future<void> _onDeleteCard(
    InsightViewModel vm,
    KnowledgeInsightCard item,
  ) async {
    try {
      final outcome = await vm.deleteCard(item);
      if (!mounted) return;
      if (outcome == InsightActionOutcome.ignored) return;
      if (outcome == InsightActionOutcome.rejected) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.deleteFailedShort(UserStorage.l10n.unknownError),
        );
        return;
      }
      ToastHelper.showSuccess(context, UserStorage.l10n.insightCardDeleted);
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.deleteFailedShort(e.toString()),
        );
      }
    }
  }

  Widget _buildPinButton(InsightViewModel vm, KnowledgeInsightCard item) {
    final isPinning = vm.pinningIds.contains(item.id);
    return GestureDetector(
      onTap: isPinning ? null : () => _onTogglePin(vm, item),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s8),
        decoration: BoxDecoration(
          color: AppColors.cardBackground.withValues(alpha: 0.9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowCard,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: isPinning
            ? SizedBox(
                width: AppSpacing.s20,
                height: AppSpacing.s20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              )
            : Icon(
                item.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                size: AppControlSizes.iconMd,
                color:
                    item.isPinned ? AppColors.primary : AppColors.textTertiary,
              ),
      ),
    );
  }

  Widget _buildActionOverlay(InsightViewModel vm, KnowledgeInsightCard item) {
    return Positioned.fill(
      child: GestureDetector(
        onTap: () => vm.setActiveCardId(null),
        child: Container(
          color: _insightActionScrim,
          child: Stack(
            children: [
              // Center actions
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Sort Button
                    GestureDetector(
                      onTap: () {
                        vm.setActiveCardId(null);
                        vm.setReordering(true);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.s16),
                        decoration: BoxDecoration(
                          color: AppColors.warning,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.warning.withValues(alpha: 0.3),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.sort,
                          color: AppColors.onWarning,
                          size: AppControlSizes.s32,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s32), // Spacing between buttons
                    // Delete Button
                    GestureDetector(
                      onTap:
                          vm.isDeleting ? null : () => _onDeleteCard(vm, item),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.s16),
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.danger.withValues(alpha: 0.3),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: vm.isDeleting
                            ? SizedBox(
                                width: AppSpacing.s24,
                                height: AppSpacing.s24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColors.onDanger),
                                ),
                              )
                            : Icon(
                                Icons.delete,
                                color: AppColors.onDanger,
                                size: AppControlSizes.s32,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              // Top-right cancel button
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () => vm.setActiveCardId(null),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.s8),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      color: AppColors.textSecondary,
                      size: AppControlSizes.iconMd,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _insightListHeaderCount(InsightViewModel vm) {
    var count = 0;
    if (widget.isEmbedded) count += 1;
    if (!widget.isEmbedded || vm.isReordering) count += 2;
    return count;
  }

  int _insightListItemCount(InsightViewModel vm) {
    final headerCount = _insightListHeaderCount(vm);
    if (vm.isLoading || vm.errorMessage != null) return headerCount + 1;
    final insights = vm.insights;
    if (insights == null || insights.isEmpty) return headerCount + 1;
    return headerCount + insights.length;
  }

  Widget _buildInsightListItem(
    BuildContext context,
    InsightViewModel vm,
    int index,
  ) {
    final headerCount = _insightListHeaderCount(vm);
    var cursor = 0;
    if (widget.isEmbedded) {
      if (index == cursor) return const SizedBox(height: AppSpacing.s16);
      cursor += 1;
    }
    if (!widget.isEmbedded || vm.isReordering) {
      if (index == cursor) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (!widget.isEmbedded)
              Text(
                UserStorage.l10n.knowledgeInsight,
                style: AppTextStyles.size24.copyWith(
                    fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              )
            else if (vm.isReordering)
              const Spacer(),
            if (vm.isReordering)
              TextButton.icon(
                onPressed: () => _saveSortOrder(vm),
                icon: const Icon(Icons.check),
                label: Text(UserStorage.l10n.completeSort),
              ),
          ],
        );
      }
      cursor += 1;
      if (index == cursor) return const SizedBox(height: AppSpacing.s16);
      cursor += 1;
    }

    if (vm.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.s32),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (vm.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s32),
          child: Column(
            children: [
              Text(
                vm.errorMessage!,
                style: AppTextStyles.size14
                    .copyWith(color: AppColors.textTertiary),
              ),
              const SizedBox(height: AppSpacing.s16),
              ElevatedButton(
                onPressed: () => vm.loadData(),
                child: Text(UserStorage.l10n.reload),
              ),
            ],
          ),
        ),
      );
    }
    final insights = vm.insights;
    if (insights == null || insights.isEmpty) {
      return _buildPreviewCards();
    }
    final item = insights[index - headerCount];
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s16),
      child: GestureDetector(
        onLongPress: () => vm.setActiveCardId(item.id),
        child: Stack(
          children: [
            _buildItemCard(
              vm,
              item,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        InsightDetailPage.insight(insightId: item.id),
                  ),
                );
              },
            ),
            Positioned(top: 8, right: 8, child: _buildPinButton(vm, item)),
            if (vm.activeCardId == item.id) _buildActionOverlay(vm, item),
          ],
        ),
      ),
    );
  }

  Widget _buildItemCard(
    InsightViewModel vm,
    KnowledgeInsightCard item, {
    VoidCallback? onTap,
  }) {
    if (item.widgetType == 'native' && item.widgetTemplate != null) {
      final widget = NativeWidgetFactory.build(
        item.widgetTemplate!,
        item.mergedWidgetData,
      );
      if (widget != null) {
        return GestureDetector(
          onTap: onTap,
          child: AbsorbPointer(absorbing: vm.isReordering, child: widget),
        );
      }
    }
    if (item.widgetType == 'html') {
      if (item.html.isEmpty) {
        if (vm.hasHtmlRenderFailed(item.id)) {
          return SizedBox(
            height: AppSpacing.s160,
            child: Center(
              child: TextButton.icon(
                onPressed: () => vm.retryHtmlRendered(item),
                icon: const Icon(Icons.refresh),
                label: Text(UserStorage.l10n.reload),
              ),
            ),
          );
        }
        unawaited(vm.ensureHtmlRendered(item));
        return const SizedBox(
          height: AppSpacing.s160,
          child: Center(child: CircularProgressIndicator()),
        );
      }
      return HtmlWebViewCard(
        html: item.html,
        config: HtmlWebViewConfig.timeline(),
        onContentTap: onTap,
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return LayoutBuilder(
          builder: (context, constraints) {
            final content = Stack(
              children: [
                RefreshIndicator(
                  onRefresh: vm.loadData,
                  child: vm.isReordering
                      ? ReorderableListView(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.s20,
                              AppSpacing.s16, AppSpacing.s20, AppSpacing.s160),
                          onReorder: (oldIndex, newIndex) =>
                              vm.moveItem(oldIndex, newIndex),
                          header: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  if (!widget.isEmbedded)
                                    Text(
                                      UserStorage.l10n.knowledgeInsight,
                                      style: AppTextStyles.size24.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary),
                                    )
                                  else
                                    const SizedBox.shrink(),
                                  TextButton.icon(
                                    onPressed: () => _saveSortOrder(vm),
                                    icon: const Icon(Icons.check),
                                    label: Text(UserStorage.l10n.completeSort),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.s24),
                            ],
                          ),
                          children: (vm.insights ?? [])
                              .map(
                                (item) => Container(
                                  key: ValueKey(item.id),
                                  margin: const EdgeInsets.only(
                                      bottom: AppSpacing.s16),
                                  child: Stack(
                                    children: [
                                      _buildItemCard(vm, item),
                                      // Maybe drag handle?
                                      // ReorderableListView provides drag handle by default on long press or handle.
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0,
                              AppSpacing.s20, AppSpacing.s160),
                          itemCount: _insightListItemCount(vm),
                          itemBuilder: (context, index) =>
                              _buildInsightListItem(context, vm, index),
                        ),
                ),
              ],
            );

            // Wrap in Scaffold when not embedded
            final wrappedContent = widget.isEmbedded
                ? content
                : Scaffold(
                    backgroundColor: AppColors.background,
                    body: SafeArea(child: content),
                  );

            return wrappedContent;
          },
        );
      },
    );
  }

  /// Preview cards shown when the user has no real insights yet.
  /// Rendered with reduced opacity and a banner hint; non-interactive.
  Widget _buildPreviewCards() {
    final samples = InsightPreviewData.samples;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Banner hint
        AppSurface(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16, vertical: AppSpacing.s12),
          color: AppColors.primary.withValues(alpha: 0.08),
          radius: BorderRadius.circular(AppRadius.s12),
          border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.15),
            ),
          child: Row(
            children: [
              Icon(
                Icons.auto_awesome,
                size: AppControlSizes.s18,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.s10),
              Expanded(
                child: Text(
                  UserStorage.l10n.noKnowledgeInsight,
                  style: AppTextStyles.size13.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                      height: 1.4),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        // Sample cards — visual only, no interaction
        ...samples.map((s) {
          final card = NativeWidgetFactory.build(s.template, s.data);
          if (card == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s16),
            child: Opacity(opacity: 0.55, child: IgnorePointer(child: card)),
          );
        }),
      ],
    );
  }
}
