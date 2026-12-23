import 'package:flutter/material.dart';
import 'package:color/ui/core/widgets/app_button.dart';
import 'package:color/utils/user_storage.dart';

/// Unified confirmation dialog (delete / discard / overwrite / confirm). Uses
/// [AppButton] actions so typography and spacing follow the design tokens.
class AppConfirmDialog extends StatelessWidget {
  const AppConfirmDialog({
    super.key,
    required this.title,
    this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    this.destructive = false,
    this.confirmKey,
    this.cancelKey,
  });

  final String title;
  final String? message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;
  final Key? confirmKey;
  final Key? cancelKey;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: message == null ? null : Text(message!),
      actions: [
        AppButton(
          key: cancelKey,
          label: cancelLabel,
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.pop(context, false),
        ),
        AppButton(
          key: confirmKey,
          label: confirmLabel,
          variant: destructive
              ? AppButtonVariant.danger
              : AppButtonVariant.primary,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
  }
}

/// Shows [AppConfirmDialog] and resolves to `true` when confirmed.
Future<bool?> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  String? message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
  Key? confirmKey,
  Key? cancelKey,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => AppConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      destructive: destructive,
      confirmKey: confirmKey,
      cancelKey: cancelKey,
    ),
  );
}

/// Shared "discard unsaved changes?" confirmation used by edit pages
/// (character config / model config / location settings). Resolves to `false`
/// when dismissed.
Future<bool> showDiscardChangesConfirmDialog(BuildContext context) async {
  final l10n = UserStorage.l10n;
  final confirmed = await showAppConfirmDialog(
    context,
    title: l10n.discardChangesTitle,
    message: l10n.discardChangesMessage,
    confirmLabel: l10n.discardButton,
    cancelLabel: l10n.cancel,
    destructive: true,
  );
  return confirmed ?? false;
}
