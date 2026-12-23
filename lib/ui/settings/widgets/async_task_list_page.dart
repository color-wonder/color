import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:color/db/app_database.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

@visibleForTesting
String asyncTaskLoadErrorMessage(Object error) =>
    UserStorage.l10n.operationFailed('$error');

/// 任务时间戳（秒）→ `yyyy-MM-dd HH:mm:ss`；列表页与详情弹窗共用一份。
String _formatTaskTimestamp(int? timestamp) {
  if (timestamp == null) return '-';
  return DateFormat('yyyy-MM-dd HH:mm:ss').format(
    DateTime.fromMillisecondsSinceEpoch(timestamp * 1000),
  );
}

class AsyncTaskListPage extends StatefulWidget {
  const AsyncTaskListPage({super.key});

  @override
  State<AsyncTaskListPage> createState() => _AsyncTaskListPageState();
}

class _AsyncTaskListPageState extends State<AsyncTaskListPage> {
  final List<Task> _tasks = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _offset = 0;
  static const int _limit = 10;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadTasks(refresh: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      if (!_isLoading && _hasMore) {
        _loadTasks();
      }
    }
  }

  Future<void> _loadTasks({bool refresh = false}) async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
    });

    try {
      if (refresh) {
        _offset = 0;
        _tasks.clear();
        _hasMore = true;
      }

      final newTasks = await ColorRouter().getTasks(
        limit: _limit,
        offset: _offset,
      );

      setState(() {
        _tasks.addAll(newTasks);
        _offset += newTasks.length;
        if (newTasks.length < _limit) {
          _hasMore = false;
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(asyncTaskLoadErrorMessage(e))),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return AppColors.success;
      case 'processing':
        return AppColors.accentBlue;
      case 'failed':
        return AppColors.danger;
      case 'retrying':
        return AppColors.warning;
      case 'pending':
      default:
        return AppColors.textTertiary;
    }
  }

  void _showTaskDetail(Task task) {
    showDialog(
      context: context,
      builder: (context) => AsyncTaskDetailDialog(task: task),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(UserStorage.l10n.asyncTaskList),
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
      ),
      body: RefreshIndicator(
        onRefresh: () => _loadTasks(refresh: true),
        child: _tasks.isEmpty && !_isLoading
            ? ListView(
                children: [
                  const SizedBox(height: AppSpacing.s100),
                  Center(child: Text(UserStorage.l10n.noTaskData)),
                ],
              )
            : ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.all(AppSpacing.s16),
                itemCount: _tasks.length + (_hasMore ? 1 : 0),
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.s12),
                itemBuilder: (context, index) {
                  if (index == _tasks.length) {
                    return const Padding(
                      padding: EdgeInsets.all(AppSpacing.s16),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final task = _tasks[index];
                  // Only show error if status is failed
                  final hasError = task.status == 'failed' &&
                      task.error != null &&
                      task.error!.isNotEmpty;

                  // Calculate duration
                  String? durationStr;
                  if ((task.status == 'completed' || task.status == 'failed') &&
                      task.completedAt != null) {
                    final start = task.scheduledAt ?? task.createdAt;
                    if (start != null) {
                      final duration = task.completedAt! - start;
                      durationStr = '${duration}s';
                    }
                  }

                  return InkWell(
                    onTap: () => _showTaskDetail(task),
                    child: AppSurface(
                      padding: const EdgeInsets.all(AppSpacing.s16),
                      color: AppColors.cardBackground,
                      radius: BorderRadius.circular(AppRadius.s12),
                      border: Border.all(
                            color: hasError
                                ? AppColors.danger.withValues(alpha: 0.3)
                                : AppColors.textTertiary
                                    .withValues(alpha: 0.2)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  task.type,
                                  style: AppTextStyles.size16
                                      .copyWith(fontWeight: FontWeight.bold),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              AppSurface(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.s8,
                                    vertical: AppSpacing.s4),
                                color: _getStatusColor(task.status)
                                      .withValues(alpha: 0.1),
                                radius: BorderRadius.circular(AppRadius.s4),
                                child: Text(
                                  task.status,
                                  style: AppTextStyles.size12.copyWith(
                                      color: _getStatusColor(task.status),
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          if (task.bizId != null) ...[
                            Text(
                              UserStorage.l10n.taskBizIdLabel(task.bizId!),
                              style: AppTextStyles.size13
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: AppSpacing.s4),
                          ],
                          Text(
                            UserStorage.l10n.taskIdLabel(task.id),
                            style: AppTextStyles.size12
                                .copyWith(color: AppColors.textTertiary),
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.access_time,
                                      size: AppControlSizes.s14, color: AppColors.textTertiary),
                                  const SizedBox(width: AppSpacing.s4),
                                  Text(
                                    UserStorage.l10n.createdAtDate(
                                        _formatTaskTimestamp(task.createdAt)),
                                    style: AppTextStyles.size12.copyWith(
                                        color: AppColors.textTertiary),
                                  ),
                                ],
                              ),
                              if (task.updatedAt != null) ...[
                                const SizedBox(height: AppSpacing.s4),
                                Row(
                                  children: [
                                    Icon(Icons.update,
                                        size: AppControlSizes.s14,
                                        color: AppColors.textTertiary),
                                    const SizedBox(width: AppSpacing.s4),
                                    Text(
                                      UserStorage.l10n.updatedAtDate(
                                          _formatTaskTimestamp(task.updatedAt)),
                                      style: AppTextStyles.size12.copyWith(
                                          color: AppColors.textTertiary),
                                    ),
                                  ],
                                ),
                              ],
                              if (durationStr != null ||
                                  task.retryCount > 0) ...[
                                const SizedBox(height: AppSpacing.s4),
                                Row(
                                  children: [
                                    if (durationStr != null) ...[
                                      Icon(Icons.timer_outlined,
                                          size: AppControlSizes.s14,
                                          color: AppColors.textTertiary),
                                      const SizedBox(width: AppSpacing.s4),
                                      Text(
                                        UserStorage.l10n
                                            .durationLabel(durationStr),
                                        style: AppTextStyles.size12.copyWith(
                                            color: AppColors.textTertiary),
                                      ),
                                      if (task.retryCount > 0)
                                        const SizedBox(width: AppSpacing.s12),
                                    ],
                                    if (task.retryCount > 0) ...[
                                      Icon(Icons.refresh,
                                          size: AppControlSizes.s14,
                                          color: AppColors.textTertiary),
                                      const SizedBox(width: AppSpacing.s4),
                                      Text(
                                        UserStorage.l10n
                                            .retryCount(task.retryCount),
                                        style: AppTextStyles.size12.copyWith(
                                            color: AppColors.textTertiary),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ],
                          ),
                          if (hasError) ...[
                            const SizedBox(height: AppSpacing.s8),
                            Row(
                              children: [
                                Icon(Icons.error_outline,
                                    size: AppControlSizes.iconSm, color: AppColors.danger),
                                const SizedBox(width: AppSpacing.s4),
                                Text(
                                  UserStorage.l10n.asyncTaskFailedHint,
                                  style: AppTextStyles.size12.copyWith(
                                      color: AppColors.danger,
                                      fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class AsyncTaskDetailDialog extends StatelessWidget {
  const AsyncTaskDetailDialog({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(UserStorage.l10n.asyncTaskDetailsTitle(task.type)),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            SelectableText(UserStorage.l10n.taskIdLabel(task.id)),
            const SizedBox(height: AppSpacing.s8),
            SelectableText(
              UserStorage.l10n.taskBizIdLabel(task.bizId ?? 'N/A'),
            ),
            const SizedBox(height: AppSpacing.s8),
            SelectableText(UserStorage.l10n.taskStatusLabel(task.status)),
            const SizedBox(height: AppSpacing.s8),
            SelectableText(
              UserStorage.l10n
                  .createdAtDate(_formatTaskTimestamp(task.createdAt)),
            ),
            SelectableText(
              UserStorage.l10n
                  .taskScheduledLabel(_formatTaskTimestamp(task.scheduledAt)),
            ),
            SelectableText(
              UserStorage.l10n
                  .updatedAtDate(_formatTaskTimestamp(task.updatedAt)),
            ),
            SelectableText(
              UserStorage.l10n
                  .taskCompletedLabel(_formatTaskTimestamp(task.completedAt)),
            ),
            const SizedBox(height: AppSpacing.s12),
            Text(
              UserStorage.l10n.asyncTaskPayloadLabel,
              style: AppTextStyles.weightBold,
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.s8),
              color: AppColors.surfaceMuted,
              child: SelectableText(task.payload ?? 'null'),
            ),
            if (task.error != null && task.error!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s12),
              Text(
                UserStorage.l10n.asyncTaskLastErrorLabel,
                style:
                    AppTextStyles.weightBold.copyWith(color: AppColors.danger),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.s8),
                color: AppColors.dangerContainer,
                child: SelectableText(
                  task.error!,
                  style: AppTextStyles.plain.copyWith(color: AppColors.danger),
                ),
              ),
            ],
            if (task.result != null && task.result!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s12),
              Text(
                UserStorage.l10n.asyncTaskResultLabel,
                style: AppTextStyles.weightBold,
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.s8),
                color: AppColors.successContainer,
                child: SelectableText(task.result!),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(UserStorage.l10n.close),
        ),
      ],
    );
  }
}
