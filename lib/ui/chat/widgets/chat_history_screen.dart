import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:color/ui/chat/view_models/chat_viewmodel.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/ui/core/widgets/back_button.dart';
import 'package:color/ui/chat/widgets/agent_chat_dialog.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

bool _isSameCalendarDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

@visibleForTesting
String formatChatHistoryDateTime(String? isoString, {DateTime? now}) {
  if (isoString == null) return '';
  final dateTime = parseLocalDateTime(isoString);
  if (dateTime == null) return isoString;
  final current = now ?? DateTime.now();
  final time = DateFormat('HH:mm').format(dateTime);

  if (_isSameCalendarDay(dateTime, current)) {
    return time;
  }
  if (_isSameCalendarDay(dateTime, current.subtract(const Duration(days: 1)))) {
    return UserStorage.l10n.yesterdayAt(time);
  }
  final daysAgo = DateTime(current.year, current.month, current.day)
      .difference(DateTime(dateTime.year, dateTime.month, dateTime.day))
      .inDays;
  if (daysAgo < 7) {
    return UserStorage.l10n.daysAgo(daysAgo);
  }
  return DateFormat('MM-dd HH:mm').format(dateTime);
}

/// Chat history list screen. Receives [viewModel] from parent (Compass-style).
class ChatHistoryScreen extends StatefulWidget {
  final ChatViewModel viewModel;
  final String? agentName;
  final String? title;

  const ChatHistoryScreen({
    super.key,
    required this.viewModel,
    this.agentName,
    this.title,
  });

  @override
  State<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends State<ChatHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.viewModel.loadSessions().catchError((e) {
        if (mounted)
          ToastHelper.showError(
              context, UserStorage.l10n.loadSessionListFailed(e.toString()));
      });
    });
  }

  Future<void> _deleteSession(
      ChatViewModel vm, String sessionId, int index) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: UserStorage.l10n.confirmDelete,
      message: UserStorage.l10n.confirmDeleteSessionMessage,
      confirmLabel: UserStorage.l10n.delete,
      cancelLabel: UserStorage.l10n.cancel,
      destructive: true,
    );

    if (confirmed == true) {
      try {
        await vm.deleteSession(sessionId, index);
        if (mounted)
          ToastHelper.showSuccess(context, UserStorage.l10n.deleteSuccess);
      } catch (e) {
        if (mounted)
          ToastHelper.showError(
              context, UserStorage.l10n.deleteFailed(e.toString()));
      }
    }
  }

  void _openSession(ChatViewModel vm, String sessionId) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.transparent,
      transitionDuration: AppDurations.ms500,
      pageBuilder: (context, animation, secondaryAnimation) {
        return AgentChatDialog(
          initialSessionId: sessionId,
        );
      },
    ).then((_) {
      if (mounted) vm.loadSessions();
    });
  }

  String _formatDateTime(String? isoString) =>
      formatChatHistoryDateTime(isoString);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(
              widget.title ?? UserStorage.l10n.chatHistory,
              style: AppTextStyles.size18.copyWith(
                  fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
            backgroundColor: AppColors.background,
            surfaceTintColor: AppColors.background,
            elevation: 0,
            centerTitle: true,
            leading: const AppBackButton(),
          ),
          body: vm.isLoading
              ? Center(child: AgentLogoLoading())
              : vm.sessions.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.chat_bubble_outline,
                              size: AppControlSizes.s48, color: AppColors.textTertiary),
                          const SizedBox(height: AppSpacing.s16),
                          Text(
                            UserStorage.l10n.noConversations,
                            style: AppTextStyles.plain
                                .copyWith(color: AppColors.textTertiary),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () => vm.loadSessions(),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(AppSpacing.s20),
                        itemCount: vm.sessions.length,
                        itemBuilder: (context, index) {
                          final session = vm.sessions[index];
                          final sessionId =
                              session['session_id'] as String? ?? '';
                          final title = session['title'] as String? ??
                              UserStorage.l10n.newChat;
                          final lastMessagePreview =
                              session['last_message_preview'] as String? ?? '';
                          final updatedAt = session['updated_at'] as String?;

                          return AppSurface(
                            margin: const EdgeInsets.only(bottom: AppSpacing.s12),
                            padding: EdgeInsets.zero,
                            color: AppColors.cardBackground,
                            radius: BorderRadius.circular(AppRadius.s16),
                            border: Border.all(color: AppColors.background),
                            boxShadow: [
                                BoxShadow(
                                  color: AppColors.textSecondary
                                      .withValues(alpha: 0.04),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.s16),
                                onTap: () => _openSession(vm, sessionId),
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.s16),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              title,
                                              style: AppTextStyles.size16
                                                  .copyWith(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: AppColors
                                                          .textPrimary),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: AppSpacing.s6),
                                            if (lastMessagePreview.isNotEmpty)
                                              Text(
                                                lastMessagePreview,
                                                style: AppTextStyles.size14
                                                    .copyWith(
                                                        color: AppColors
                                                            .textTertiary,
                                                        height: 1.4),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            const SizedBox(height: AppSpacing.s8),
                                            Wrap(
                                              spacing: 8,
                                              runSpacing: 4,
                                              crossAxisAlignment:
                                                  WrapCrossAlignment.center,
                                              children: [
                                                Text(
                                                  _formatDateTime(updatedAt),
                                                  style: AppTextStyles.size12
                                                      .copyWith(
                                                          color: AppColors
                                                              .textTertiary),
                                                ),
                                                if (session['is_quick_query'] ==
                                                    true) ...[
                                                  Text(
                                                    '•',
                                                    style: AppTextStyles.size12
                                                        .copyWith(
                                                            color: AppColors
                                                                .textTertiary),
                                                  ),
                                                  AppSurface(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 6,
                                                        vertical: 2),
                                                    color: AppColors.primary
                                                          .withValues(
                                                              alpha: 0.1),
                                                    radius: BorderRadius.circular(
                                                              AppRadius.s4),
                                                    child: Text(
                                                      UserStorage
                                                          .l10n.readOnlyBadge,
                                                      style: AppTextStyles
                                                          .size10
                                                          .copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color: AppColors
                                                                  .primary),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.s12),
                                      IconButton(
                                        icon: Icon(
                                          Icons.delete_outline,
                                          color: AppColors.danger,
                                        ),
                                        onPressed: () => _deleteSession(
                                            vm, sessionId, index),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
        );
      },
    );
  }
}
