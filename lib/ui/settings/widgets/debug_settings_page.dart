import 'package:flutter/material.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/settings/widgets/model_stats_page.dart';
import 'package:color/ui/insight/widgets/insight_template_gallery_page.dart';
import 'package:color/ui/timeline/widgets/timeline_template_gallery_page.dart';
import 'package:color/ui/settings/widgets/log_viewer_page.dart';
import 'package:color/ui/settings/widgets/agent_state_viewer_page.dart';
import 'package:color/ui/settings/widgets/async_task_list_page.dart';
import 'package:color/ui/settings/widgets/agent_config_list_page.dart';
import 'package:color/ui/settings/widgets/custom_agent_config_page.dart';
import 'package:color/ui/settings/widgets/skills_management_page.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class DebugSettingsPage extends StatelessWidget {
  final Future<void> Function() onClearToken;
  final Future<void> Function() onClearData;
  final Future<void> Function() onClearFailedAgentContexts;
  final Future<void> Function() onCloneToTestUser;
  final Future<void> Function() onReprocessCards;
  final Future<void> Function() onReprocessComments;
  final Future<void> Function() onRebuildSearchIndex;
  final bool isClearingData;
  final bool isClearingFailedAgentContexts;
  final bool isCloningTestUser;
  final bool isReprocessingCards;
  final bool isReprocessingComments;
  final bool isRebuildingSearchIndex;

  const DebugSettingsPage({
    super.key,
    required this.onClearToken,
    required this.onClearData,
    required this.onClearFailedAgentContexts,
    required this.onCloneToTestUser,
    required this.onReprocessCards,
    required this.onReprocessComments,
    required this.onRebuildSearchIndex,
    required this.isClearingData,
    required this.isClearingFailedAgentContexts,
    required this.isCloningTestUser,
    required this.isReprocessingCards,
    required this.isReprocessingComments,
    required this.isRebuildingSearchIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(UserStorage.l10n.debugging),
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0.5,
      ),
      backgroundColor: AppColors.background,
      body: ListView(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s20, vertical: AppSpacing.s24),
        children: [
          _buildFunctionTab(
            context: context,
            icon: Icons.bar_chart_outlined,
            title: UserStorage.l10n.modelUsageStats,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ModelStatsPage(),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.s12),
          _buildFunctionTab(
            context: context,
            icon: Icons.list_alt,
            title: UserStorage.l10n.asyncTaskList,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AsyncTaskListPage(),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.s12),
          _buildFunctionTab(
            context: context,
            icon: Icons.extension_outlined,
            title: UserStorage.l10n.customAgents,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CustomAgentConfigPage(),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.s12),
          _buildFunctionTab(
            context: context,
            icon: Icons.people_outline,
            title: UserStorage.l10n.agentConfig,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AgentConfigListPage(),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.s12),
          _buildFunctionTab(
            context: context,
            icon: Icons.folder_special_outlined,
            title: UserStorage.l10n.skillsManagement,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SkillsManagementPage(),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.s12),
          _buildFunctionTab(
            context: context,
            icon: Icons.dashboard_customize_outlined,
            title: UserStorage.l10n.insightCardTemplates,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const InsightTemplateGalleryPage(),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.s12),
          _buildFunctionTab(
            context: context,
            icon: Icons.view_timeline_outlined,
            title: UserStorage.l10n.timelineCardTemplates,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TimelineTemplateGalleryPage(),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.s12),
          _buildFunctionTab(
            context: context,
            icon: Icons.delete_outline,
            title: UserStorage.l10n.clearLocalToken,
            onTap: onClearToken,
          ),
          const SizedBox(height: AppSpacing.s12),
          _buildFunctionTab(
            context: context,
            icon: Icons.copy_all_outlined,
            title: UserStorage.l10n.cloneToTestUser,
            onTap: onCloneToTestUser,
            isLoading: isCloningTestUser,
          ),
          const SizedBox(height: AppSpacing.s12),
          _buildFunctionTab(
            context: context,
            icon: Icons.cleaning_services_outlined,
            title: UserStorage.l10n.clearData,
            onTap: onClearData,
            isLoading: isClearingData,
          ),
          const SizedBox(height: AppSpacing.s12),
          _buildFunctionTab(
            context: context,
            icon: Icons.psychology_alt_outlined,
            title: UserStorage.l10n.clearFailedAgentContexts,
            onTap: onClearFailedAgentContexts,
            isLoading: isClearingFailedAgentContexts,
          ),
          const SizedBox(height: AppSpacing.s12),
          _buildFunctionTab(
            context: context,
            icon: Icons.credit_card_outlined,
            title: UserStorage.l10n.reprocessCards,
            onTap: onReprocessCards,
            isLoading: isReprocessingCards,
          ),
          const SizedBox(height: AppSpacing.s12),
          _buildFunctionTab(
            context: context,
            icon: Icons.chat_bubble_outline,
            title: UserStorage.l10n.regenerateComments,
            onTap: onReprocessComments,
            isLoading: isReprocessingComments,
          ),
          const SizedBox(height: AppSpacing.s12),
          _buildFunctionTab(
            context: context,
            icon: Icons.article_outlined,
            title: UserStorage.l10n.viewLogs,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LogViewerPage(),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.s12),
          _buildFunctionTab(
            context: context,
            icon: Icons.psychology_alt_outlined,
            title: UserStorage.l10n.agentStates,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AgentStateViewerPage(),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.s12),
          _buildFunctionTab(
            context: context,
            icon: Icons.search_outlined,
            title: UserStorage.l10n.rebuildSearchIndex,
            onTap: onRebuildSearchIndex,
            isLoading: isRebuildingSearchIndex,
          ),
        ],
      ),
    );
  }

  Widget _buildFunctionTab({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isLoading = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(AppRadius.s16),
        child: AppSurface(
          padding: const EdgeInsets.all(AppSpacing.s20),
          color: AppColors.cardBackground,
          radius: BorderRadius.circular(AppRadius.s16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
              BoxShadow(
                color: AppColors.textSecondary.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          child: Row(
            children: [
              Icon(
                icon,
                color: AppColors.primary,
                size: AppControlSizes.iconLg,
              ),
              const SizedBox(width: AppSpacing.s16),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.size16.copyWith(
                      color: isLoading
                          ? AppColors.textTertiary
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w500),
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: AppSpacing.s20,
                  height: AppSpacing.s20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              else
                Icon(
                  Icons.chevron_right,
                  color: AppColors.textTertiary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
