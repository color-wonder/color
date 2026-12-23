import 'package:flutter/material.dart';
import 'package:color/data/services/api_exception.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';

const _toastInfoBg = Color(0xFF1E88E5); // health-guard: allow 提示条固定状态配色
const _toastSuccessBg = Color(0xFF43A047); // health-guard: allow 提示条固定状态配色
const _toastErrorBg = Color(0xFF334155); // health-guard: allow 提示条固定状态配色
const _toastErrorIcon = Colors.red; // health-guard: allow 提示条固定状态配色
const _toastInk = Colors.white; // health-guard: allow 提示条固定状态配色

/// Helper class for showing toast notifications
class ToastHelper {
  /// Show error toast from exception
  static void showError(BuildContext? context, dynamic error) {
    if (context == null) return;

    ScaffoldMessenger.of(context).showSnackBar(_buildErrorSnackBar(error));
  }

  /// Show error toast from a plain message
  static void showErrorText(BuildContext? context, String message) {
    if (context == null) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(_buildErrorTextSnackBar(message));
  }

  /// Show success toast
  static void showSuccess(BuildContext? context, String message) {
    if (context == null) return;

    ScaffoldMessenger.of(context).showSnackBar(_buildSuccessSnackBar(message));
  }

  /// Show success toast using GlobalKey
  static void showSuccessWithKey(
    GlobalKey<ScaffoldMessengerState> key,
    String message,
  ) {
    key.currentState?.showSnackBar(_buildSuccessSnackBar(message));
  }

  /// Show error toast using GlobalKey
  static void showErrorWithKey(
    GlobalKey<ScaffoldMessengerState> key,
    dynamic error,
  ) {
    key.currentState?.showSnackBar(_buildErrorSnackBar(error));
  }

  /// Show info toast
  static void showInfo(BuildContext? context, String message) {
    if (context == null) return;

    ScaffoldMessenger.of(context).showSnackBar(_buildInfoSnackBar(message));
  }

  /// Show info toast using GlobalKey
  static void showInfoWithKey(
    GlobalKey<ScaffoldMessengerState> key,
    String message,
  ) {
    key.currentState?.showSnackBar(_buildInfoSnackBar(message));
  }

  static SnackBar _buildInfoSnackBar(String message) {
    return SnackBar(
      content: Text(message),
      duration: AppDurations.sec2,
      backgroundColor: _toastInfoBg,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(AppSpacing.s16),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.s8)),
    );
  }

  static SnackBar _buildSuccessSnackBar(String message) {
    return SnackBar(
      content: Text(message),
      duration: AppDurations.sec2,
      backgroundColor: _toastSuccessBg,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(AppSpacing.s16),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.s8)),
    );
  }

  static SnackBar _buildErrorSnackBar(dynamic error) {
    return _buildErrorTextSnackBar(formatErrorMessage(error));
  }

  static SnackBar _buildErrorTextSnackBar(String message) {
    return SnackBar(
      content: Row(
        children: [
          const Icon(Icons.error_outline, color: _toastErrorIcon, size: AppControlSizes.iconMd),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.size14.copyWith(color: _toastInk),
            ),
          ),
        ],
      ),
      duration: AppDurations.sec3,
      backgroundColor: _toastErrorBg, // dark blue-grey background
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.only(
          left: AppSpacing.s16, right: AppSpacing.s16, bottom: AppSpacing.s130),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.s8)),
    );
  }

  @visibleForTesting
  static String formatErrorMessage(dynamic error) {
    String errorMessage;
    if (error is ApiException) {
      errorMessage = error.message;
    } else if (error is Exception) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
    } else {
      errorMessage = error.toString();
    }
    if (errorMessage.trim().isEmpty) {
      return UserStorage.l10n.unknownError;
    }
    return errorMessage;
  }
}
