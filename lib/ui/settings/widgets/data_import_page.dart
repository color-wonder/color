import 'package:flutter/material.dart';
import 'package:color/data/services/file_import_service.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/settings/view_models/data_import_viewmodel.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class DataImportPage extends StatefulWidget {
  const DataImportPage({
    super.key,
    required this.viewModel,
  });

  final DataImportViewModel viewModel;

  @override
  State<DataImportPage> createState() => _DataImportPageState();
}

class _DataImportPageState extends State<DataImportPage> {
  Future<void> _pickAndImport() async {
    final result = await widget.viewModel.pickAndImport();
    if (!mounted) return;

    if (result == null) {
      final error = widget.viewModel.errorMessage;
      if (error != null) {
        ToastHelper.showError(context, UserStorage.l10n.operationFailed(error));
      }
      return;
    }

    ToastHelper.showSuccess(context, UserStorage.l10n.dataImportSuccess);
    final options = await showDialog<ImportProcessingOptions>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ImportProcessingOptionsDialog(result: result),
    );
    if (!mounted || options == null) return;

    if (!options.hasProcessing) {
      ToastHelper.showSuccess(context, UserStorage.l10n.dataImportOnlyStored);
      return;
    }

    final queued =
        await widget.viewModel.startSuperAgentProcessing(result, options);
    if (!mounted) return;
    if (queued) {
      ToastHelper.showSuccess(context, UserStorage.l10n.dataImportQueued);
    } else {
      ToastHelper.showError(
        context,
        UserStorage.l10n.operationFailed(
          widget.viewModel.errorMessage ?? UserStorage.l10n.unknownError,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(UserStorage.l10n.dataImportTitle),
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
      ),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.s16),
            children: [
              AppSurface(
                padding: const EdgeInsets.all(AppSpacing.s20),
                color: AppColors.cardBackground,
                radius: BorderRadius.circular(AppRadius.s16),
                boxShadow: [
                    BoxShadow(
                      color: AppColors.textSecondary.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.upload_file_outlined,
                          color: AppColors.primary,
                          size: AppControlSizes.iconLg,
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                UserStorage.l10n.dataImportTitle,
                                style: AppTextStyles.size16.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              Text(
                                UserStorage.l10n.dataImportDescription,
                                style: AppTextStyles.size13.copyWith(
                                    color: AppColors.textSecondary,
                                    height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: widget.viewModel.isImporting
                            ? null
                            : _pickAndImport,
                        icon: widget.viewModel.isImporting
                            ? const SizedBox(
                                width: AppSpacing.s16,
                                height: AppSpacing.s16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.add),
                        label: Text(
                          widget.viewModel.isImporting
                              ? (widget.viewModel.statusText.isEmpty
                                  ? UserStorage.l10n.dataImportImporting
                                  : widget.viewModel.statusText)
                              : UserStorage.l10n.dataImportSelectFiles,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ImportProcessingOptionsDialog extends StatefulWidget {
  const ImportProcessingOptionsDialog({
    super.key,
    required this.result,
  });

  final FileImportResult result;

  @override
  State<ImportProcessingOptionsDialog> createState() =>
      _ImportProcessingOptionsDialogState();
}

class _ImportProcessingOptionsDialogState
    extends State<ImportProcessingOptionsDialog> {
  ImportProcessingOptions _options = const ImportProcessingOptions();

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return AlertDialog(
      title: Text(l10n.dataImportProcessTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.dataImportProcessPrompt(widget.result.importedFileCount),
              style: AppTextStyles.size13
                  .copyWith(color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: AppSpacing.s12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _options.processKnowledgeBase,
              onChanged: (value) {
                setState(() {
                  _options = _options.copyWith(
                    processKnowledgeBase: value ?? false,
                  );
                });
              },
              title: Text(l10n.dataImportProcessKnowledgeBase),
              subtitle: Text(l10n.dataImportProcessKnowledgeBaseDesc),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _options.processTimelineCards,
              onChanged: (value) {
                setState(() {
                  _options = _options.copyWith(
                    processTimelineCards: value ?? false,
                  );
                });
              },
              title: Text(l10n.dataImportProcessTimelineCards),
              subtitle: Text(l10n.dataImportProcessTimelineCardsDesc),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: AppSpacing.s8),
            AppSurface(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.s12),
              color: AppColors.primary.withValues(alpha: 0.08),
              radius: BorderRadius.circular(AppRadius.s8),
              child: Text(
                dataImportImpactText(_options),
                key: const ValueKey('data-import-impact-text'),
                style: AppTextStyles.size13
                    .copyWith(color: AppColors.textPrimary, height: 1.4),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _options),
          child: Text(
            _options.hasProcessing
                ? l10n.startProcessing
                : l10n.dataImportFinish,
          ),
        ),
      ],
    );
  }
}

String dataImportImpactText(ImportProcessingOptions options) {
  final l10n = UserStorage.l10n;
  if (options.processKnowledgeBase && options.processTimelineCards) {
    return l10n.dataImportImpactBoth;
  }
  if (options.processKnowledgeBase) {
    return l10n.dataImportImpactKnowledgeBase;
  }
  if (options.processTimelineCards) {
    return l10n.dataImportImpactTimelineCards;
  }
  return l10n.dataImportImpactNone;
}
