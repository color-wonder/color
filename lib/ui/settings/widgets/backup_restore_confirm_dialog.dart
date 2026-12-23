import 'package:flutter/material.dart';
import 'package:color/data/services/backup_service.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/widgets/app_button.dart';
import 'package:color/utils/formatters.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

class BackupRestoreConfirmDialog extends StatelessWidget {
  const BackupRestoreConfirmDialog({super.key, required this.backupInfo});

  final BackupFileInfo backupInfo;

  @override
  Widget build(BuildContext context) {
    final manifest = backupInfo.manifest;
    final createdAt = manifest?.createdAt.toLocal();

    return AlertDialog(
      title: Text(UserStorage.l10n.confirmRestore),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(UserStorage.l10n.confirmRestoreMessage),
            const SizedBox(height: AppSpacing.s16),
            if (manifest == null)
              _BackupInfoRow(
                label: UserStorage.l10n.backupImportSourceVersion,
                value: UserStorage.l10n.backupLegacyFormat,
              )
            else ...[
              if (createdAt != null)
                _BackupInfoRow(
                  label: UserStorage.l10n.backupImportCreatedAt,
                  value: _formatBackupDate(context, createdAt),
                ),
              _BackupInfoRow(
                label: UserStorage.l10n.backupImportSourceVersion,
                value: '${manifest.appVersion}+${manifest.buildNumber}',
              ),
              _BackupInfoRow(
                label: UserStorage.l10n.backupImportFlavor,
                value: manifest.flavor,
              ),
            ],
            _BackupInfoRow(
              label: UserStorage.l10n.estimatedSize,
              value: formatBytes(backupInfo.sizeBytes),
            ),
            if (backupInfo.includesAiConfig)
              _BackupInfoRow(
                label: UserStorage.l10n.backupIncludeAiConfigTitle,
                value: UserStorage.l10n.yes,
              ),
          ],
        ),
      ),
      actions: [
        AppButton(
          label: UserStorage.l10n.cancel,
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.pop(context, false),
        ),
        AppButton(
          label: UserStorage.l10n.confirm,
          variant: AppButtonVariant.textDanger,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
  }

  String _formatBackupDate(BuildContext context, DateTime dateTime) {
    final localizations = MaterialLocalizations.of(context);
    final date = localizations.formatMediumDate(dateTime);
    final time = TimeOfDay.fromDateTime(dateTime).format(context);
    return '$date $time';
  }
}

class _BackupInfoRow extends StatelessWidget {
  const _BackupInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: AppSpacing.s96,
            child: Text(
              label,
              style:
                  AppTextStyles.size13.copyWith(color: AppColors.textTertiary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.size13.copyWith(
                  color: AppColors.textPrimary, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
