import 'dart:async';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:color/data/services/memory_sync_service.dart';
import 'package:color/data/services/scheduled_summary_service.dart';
import 'package:color/data/services/summary_store.dart';
import 'package:color/domain/models/scheduled_summary_config.dart';
import 'package:color/domain/models/summary_record.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/widgets/rich_note_editor.dart';
import 'package:color/ui/core/widgets/rich_note_media.dart';
import 'package:color/ui/summary/summary_rule_name.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/error_message_util.dart';
import 'package:color/utils/local_file_utils.dart';

class SummaryDetailPage extends StatefulWidget {
  const SummaryDetailPage({super.key, required this.record});

  final SummaryRecord record;

  @override
  State<SummaryDetailPage> createState() => _SummaryDetailPageState();
}

class _SummaryDetailPageState extends State<SummaryDetailPage> {
  late SummaryRecord _record;
  RichNoteController? _richController;
  bool _editing = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _record = widget.record;
    _richController = RichNoteController.fromMarkdown(
      initialMarkdown: _record.content,
      initialJson: _record.richContent,
    );
  }

  @override
  void dispose() {
    _richController?.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = UserStorage.l10n;
    final rich = _richController;
    if (rich == null) return;
    final content = rich.markdownWithoutMedia.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.summaryEmptyContent)),
      );
      return;
    }
    final userId = await UserStorage.getUserId();
    if (userId == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final mediaResult = await persistRichNoteMedia(userId, rich.richJson);
      final updated = await SummaryStore.instance.updateSummaryContent(
        userId,
        _record.id,
        content,
        richContent: mediaResult,
      );
      if (updated != null) {
        try {
          await MemorySyncService.instance.enqueueSummary(userId, _record.id);
        } catch (_) {
          // Memory sync is best-effort; the edit itself is already saved.
        }
        if (!mounted) return;
        setState(() {
          _record = updated;
          _editing = false;
          _busy = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.summarySaved)),
        );
      } else {
        if (!mounted) return;
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.summarySaveFailed)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.summarySaveFailed)),
      );
    }
  }

  Future<void> _regenerate() async {
    final l = UserStorage.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: _record.title.isEmpty ? l.summaryDetailTitle : _record.title,
      message: l.summaryRegenerateConfirm,
      confirmLabel: l.summaryRegenerate,
      cancelLabel: l.cancel,
    );
    if (confirmed != true || !mounted) return;
    final userId = await UserStorage.getUserId();
    if (userId == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final rules = await UserStorage.getScheduledSummaryRules();
      ScheduledSummaryRule? rule;
      for (final candidate in rules) {
        if (candidate.id == _record.ruleId) {
          rule = candidate;
          break;
        }
      }
      if (rule == null) {
        throw StateError(l.summaryRuleDeleted);
      }
      final summaryId = await ScheduledSummaryService.instance.generateForRule(
        rule: rule,
        occurrence: _record.occurrence,
        userId: userId,
      );
      final updated =
          await SummaryStore.instance.readSummary(userId, summaryId);
      if (!mounted) return;
      setState(() {
        if (updated != null) {
          _record = updated;
          _richController?.dispose();
          _richController = RichNoteController.fromMarkdown(
            initialMarkdown: updated.content,
            initialJson: updated.richContent,
          );
          _editing = false;
        }
        _busy = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.summaryRegenerated)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.summaryGenerateFailed(errorMessageText(e)))),
      );
    }
  }

  Future<void> _delete() async {
    final l = UserStorage.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l.delete,
      message: l.summaryDeleteConfirm,
      confirmLabel: l.delete,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    final userId = await UserStorage.getUserId();
    if (userId == null) return;
    try {
      await SummaryStore.instance.deleteSummary(userId, _record.id);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessageText(e))),
      );
    }
  }

  Future<void> _addMedia(bool video) async {
    final l = UserStorage.l10n;
    final source = await showAppSheet<String>(
      context: context,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(
                video ? Icons.videocam_outlined : Icons.photo_camera_outlined),
            title: Text(l.quickNoteCamera),
            onTap: () => Navigator.pop(sheetContext, 'camera'),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l.quickNoteGallery),
            onTap: () => Navigator.pop(sheetContext, 'gallery'),
          ),
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: Text(l.quickNoteFile),
            onTap: () => Navigator.pop(sheetContext, 'file'),
          ),
        ],
      ),
    );
    if (source == null || !mounted) return;
    String? path;
    final picker = ImagePicker();
    if (source == 'file') {
      final result = await FilePicker.platform.pickFiles(
        type: video ? FileType.video : FileType.image,
      );
      path = result?.files.single.path;
    } else if (video) {
      final picked = await picker.pickVideo(
        source: source == 'camera' ? ImageSource.camera : ImageSource.gallery,
      );
      path = picked?.path;
    } else {
      final picked = await picker.pickImage(
        source: source == 'camera' ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 90,
      );
      path = picked?.path;
    }
    if (path == null || !mounted) return;
    if (video) {
      if (await localFileExists(path) &&
          await localFileLength(path) > 100 * 1024 * 1024) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.quickNoteVideoTooLarge)),
        );
        return;
      }
    }
    _richController?.insertMedia(path, video: video);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = UserStorage.l10n;
    final ruleName =
        localizedSummaryRuleName(l, _record.ruleId, _record.ruleName);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          l.summaryDetailTitle,
          style: AppTextStyles.size18.copyWith(fontWeight: FontWeight.w700),
        ),
        actions: [
          if (_editing)
            TextButton(
              onPressed: _busy ? null : _save,
              child: Text(l.save),
            )
          else ...[
            IconButton(
              tooltip: l.summaryEdit,
              onPressed: _busy ? null : () => setState(() => _editing = true),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: l.delete,
              onPressed: _busy ? null : _delete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s24),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppSurface(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s10, vertical: AppSpacing.s4),
                  color: AppColors.iconBgLight,
                  radius: BorderRadius.circular(AppRadius.pill),
                  child: Text(
                    ruleName,
                    style: AppTextStyles.size12.copyWith(
                        fontWeight: FontWeight.w600, color: AppColors.primary),
                  ),
                ),
                Text(
                  _record.periodLabel,
                  style: AppTextStyles.size12
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s10),
            Text(
              _record.title.isEmpty ? ruleName : _record.title,
              style: AppTextStyles.size21.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.s6),
            Text(
              _record.updatedAtLabel,
              style:
                  AppTextStyles.size12.copyWith(color: AppColors.textTertiary),
            ),
            const SizedBox(height: AppSpacing.s16),
            if (_editing)
              _richController != null
                  ? RichNoteEditor(
                      controller: _richController!,
                      hintText: l.summaryEditHint,
                      autofocus: true,
                      minHeight: 300,
                      textStyle: AppTextStyles.size15.copyWith(
                        height: 1.6,
                        color: AppColors.textPrimary,
                      ),
                      onPickImage: () => _addMedia(false),
                      onPickVideo: () => _addMedia(true),
                    )
                  : const SizedBox.shrink()
            else
              AppSurface(
                padding: const EdgeInsets.all(AppSpacing.s16),
                color: AppColors.cardBackground,
                radius: BorderRadius.circular(AppRadius.s16),
                child: RichNoteView(
                  markdown: _record.content,
                  richJson: _record.richContent,
                  textStyle: AppTextStyles.size15
                      .copyWith(height: 1.6, color: AppColors.textPrimary),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s12),
          child: OutlinedButton.icon(
            onPressed: (_busy || _editing) ? null : _regenerate,
            icon: _busy
                ? const SizedBox(
                    width: AppSpacing.s16,
                    height: AppSpacing.s16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh, size: AppControlSizes.s18),
            label: Text(_busy ? l.summaryGenerating : l.summaryRegenerate),
          ),
        ),
      ),
    );
  }
}
