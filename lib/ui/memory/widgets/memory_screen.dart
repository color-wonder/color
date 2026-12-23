import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/memory/view_models/memory_viewmodel.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

@visibleForTesting
String formatMemoryListDate(dynamic isoValue) {
  if (isoValue == null) return '';
  try {
    final date = DateTime.parse(isoValue.toString()).toLocal();
    return '${date.month}/${date.day} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  } catch (_) {
    return '';
  }
}

/// Memory screen. Receives [viewModel] from parent (Compass-style).
class MemoryScreen extends StatefulWidget {
  const MemoryScreen({super.key, required this.viewModel});

  final MemoryViewModel viewModel;

  @override
  State<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends State<MemoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.viewModel.loadMemory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              UserStorage.l10n.memoryTitle,
              style: AppTextStyles.weightBold
                  .copyWith(color: AppColors.textPrimary),
            ),
            backgroundColor: AppColors.background,
            surfaceTintColor: AppColors.background,
            elevation: 0,
            iconTheme: IconThemeData(color: AppColors.textPrimary),
          ),
          backgroundColor: AppColors.background,
          body: _buildBody(vm),
        );
      },
    );
  }

  Widget _buildBody(MemoryViewModel vm) {
    if (vm.isLoading) {
      return Center(child: AgentLogoLoading());
    }

    if (vm.error != null) {
      return Center(
        child: Text(
          UserStorage.l10n.errorLoadingMemory(vm.error!),
          style: AppTextStyles.plain.copyWith(color: AppColors.danger),
        ),
      );
    }

    final archived = vm.memoryData?['archived_memory'] as String? ?? '';
    final buffer = (vm.memoryData?['recent_buffer'] as List?)
            ?.cast<Map<String, dynamic>>() ??
        [];

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            color: AppColors.cardBackground,
            child: TabBar(
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textTertiary,
              indicatorColor: AppColors.primary,
              tabs: [
                Tab(text: UserStorage.l10n.longTermProfile),
                Tab(text: UserStorage.l10n.recentBuffer),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildArchivedView(archived),
                _buildRecentView(buffer),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArchivedView(String content) {
    if (content.isEmpty) {
      return Center(
        child: Text(
          UserStorage.l10n.memoryNoLongTermYet,
          style: AppTextStyles.plain.copyWith(color: AppColors.textTertiary),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: MarkdownBody(
        data: content,
        styleSheet: MarkdownStyleSheet(
          h1: AppTextStyles.size24.copyWith(
              fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          h2: AppTextStyles.size20.copyWith(
              fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          h3: AppTextStyles.size18.copyWith(
              fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          p: AppTextStyles.size15
              .copyWith(color: AppColors.textSecondary, height: 1.5),
          listBullet: AppTextStyles.plain.copyWith(color: AppColors.primary),
        ),
      ),
    );
  }

  Widget _buildRecentView(List<Map<String, dynamic>> buffer) {
    if (buffer.isEmpty) {
      return Center(
        child: Text(
          UserStorage.l10n.memoryNoRecentBuffer,
          style: AppTextStyles.plain.copyWith(color: AppColors.textTertiary),
        ),
      );
    }

    final reversedBuffer = buffer.reversed.toList();

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.s16),
      itemCount: reversedBuffer.length,
      itemBuilder: (context, index) {
        final item = reversedBuffer[index];
        return Card(
          margin: const EdgeInsets.only(bottom: AppSpacing.s12),
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.s12),
              side: BorderSide(color: AppColors.border)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppSurface(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s8, vertical: AppSpacing.s4),
                      color: AppColors.iconBgLight,
                      radius: BorderRadius.circular(AppRadius.s6),
                      child: Text(
                        item['subject'] ??
                            UserStorage.l10n.memoryGeneralSubject,
                        style: AppTextStyles.size12.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _formatDate(item['created_at']),
                      style: AppTextStyles.size12
                          .copyWith(color: AppColors.textTertiary),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  item['content'] ?? '',
                  style: AppTextStyles.size15
                      .copyWith(color: AppColors.textPrimary, height: 1.4),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDate(dynamic isoValue) => formatMemoryListDate(isoValue);
}
