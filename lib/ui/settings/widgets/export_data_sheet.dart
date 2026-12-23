import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:color/data/services/data_export_service.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/utils/error_message_util.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';

/// Lets the user pick a time range and exports readable Markdown / CSV / images
/// through the system share sheet.
Future<void> showExportDataSheet(BuildContext context) async {
  final l10n = UserStorage.l10n;
  final choice = await showAppSheet<String>(
    context: context,
    isScrollControlled: false,
    builder: (sheetContext) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: AppSpacing.s12),
        ListTile(
          key: const Key('export_range_week'),
          leading: Icon(
            Icons.date_range_outlined,
            size: AppControlSizes.iconMd,
            color: AppColors.textSecondary,
          ),
          title: Text(
            l10n.exportRangeWeek,
            style: AppTextStyles.size15.copyWith(color: AppColors.textPrimary),
          ),
          onTap: () => Navigator.pop(sheetContext, 'week'),
        ),
        ListTile(
          key: const Key('export_range_month'),
          leading: Icon(
            Icons.calendar_month_outlined,
            size: AppControlSizes.iconMd,
            color: AppColors.textSecondary,
          ),
          title: Text(
            l10n.exportRangeMonth,
            style: AppTextStyles.size15.copyWith(color: AppColors.textPrimary),
          ),
          onTap: () => Navigator.pop(sheetContext, 'month'),
        ),
        ListTile(
          key: const Key('export_range_custom'),
          leading: Icon(
            Icons.edit_calendar_outlined,
            size: AppControlSizes.iconMd,
            color: AppColors.textSecondary,
          ),
          title: Text(
            l10n.exportRangeCustom,
            style: AppTextStyles.size15.copyWith(color: AppColors.textPrimary),
          ),
          onTap: () => Navigator.pop(sheetContext, 'custom'),
        ),
        const SizedBox(height: AppSpacing.s12),
      ],
    ),
  );
  if (!context.mounted || choice == null) return;

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  DateTime? start;
  DateTime? end;
  if (choice == 'week') {
    start = today.subtract(const Duration(days: 6));
    end = today;
  } else if (choice == 'month') {
    start = today.subtract(const Duration(days: 29));
    end = today;
  } else {
    final pickedStart = await showDatePicker(
      context: context,
      initialDate: today.subtract(const Duration(days: 6)),
      firstDate: DateTime(today.year - 5),
      lastDate: today,
      helpText: l10n.exportPickStart,
    );
    if (pickedStart == null || !context.mounted) return;
    final pickedEnd = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: pickedStart,
      lastDate: today,
      helpText: l10n.exportPickEnd,
    );
    if (pickedEnd == null || !context.mounted) return;
    start = pickedStart;
    end = pickedEnd;
  }

  final userId = await UserStorage.getUserId();
  if (userId == null || !context.mounted) return;

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );
  try {
    final summary = await DataExportService.instance.exportRange(
      userId: userId,
      start: start,
      end: end,
    );
    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    ToastHelper.showSuccess(context, l10n.exportDone);
    await Share.shareXFiles(
      [XFile(summary.zipPath, mimeType: 'application/zip')],
      subject: 'C.O.L.O.R. export',
    );
  } catch (e) {
    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    ToastHelper.showError(context, l10n.exportFailed(errorMessageText(e)));
  }
}
