import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import 'package:share_plus/share_plus.dart';
import 'package:color/data/services/backup_service.dart';
import 'package:color/data/services/restore_coordinator.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/widgets/app_button.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/settings/widgets/backup_restore_confirm_dialog.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/utils/formatters.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/platform_utils.dart';

typedef AutoBackupCreator = Future<BackupSnapshot?> Function({
  String trigger,
  bool force,
  void Function(String status)? onProgress,
});

typedef StoredBackupDeleter = Future<void> Function(BackupSnapshot snapshot);

class BackupRestorePage extends StatefulWidget {
  final bool? isAndroidOverride;
  final Future<int> Function()? estimateBackupSize;
  final Future<BackupLocationInfo> Function()? currentBackupLocationInfo;
  final Future<String> Function()? currentBackupLocationLabel;
  final Future<List<BackupSnapshot>> Function()? listStoredBackups;
  final AutoBackupCreator? createAutoBackup;
  final StoredBackupDeleter? deleteStoredBackup;
  final Future<void> Function()? pruneAutoBackups;
  final Future<void> Function()? useDefaultBackupDirectory;
  final Future<AndroidBackupDirectory?> Function()? pickAndroidBackupDirectory;

  const BackupRestorePage({
    super.key,
    this.isAndroidOverride,
    this.estimateBackupSize,
    this.currentBackupLocationInfo,
    this.currentBackupLocationLabel,
    this.listStoredBackups,
    this.createAutoBackup,
    this.deleteStoredBackup,
    this.pruneAutoBackups,
    this.useDefaultBackupDirectory,
    this.pickAndroidBackupDirectory,
  });

  bool get isAndroid => isAndroidOverride ?? PlatformUtils.isAndroid;

  @override
  State<BackupRestorePage> createState() => _BackupRestorePageState();
}

class _BackupRestorePageState extends State<BackupRestorePage> {
  final Logger _logger = getLogger('BackupRestorePage');
  bool _isBackingUp = false;
  bool _isRestoring = false;
  bool _isCreatingSnapshot = false;
  bool _isPickingLocation = false;
  bool _isUpdatingRetention = false;
  String? _deletingBackupId;
  bool _autoBackupEnabled = false;
  String _statusText = '';
  String _estimatedSize = '';
  BackupLocationInfo? _backupLocationInfo;
  DateTime? _lastAutoBackupAt;
  int? _autoBackupRetentionDays = UserStorage.defaultAutoBackupRetentionDays;
  int _autoBackupMaxBytes = UserStorage.defaultAutoBackupMaxBytes;
  bool _backupIncludeAiConfig = false;
  List<BackupSnapshot> _storedBackups = const [];

  @override
  void initState() {
    super.initState();
    EventBusService.instance.addHandler(
      EventBusMessageType.backupSnapshotsChanged,
      _handleBackupDataChanged,
    );
    EventBusService.instance.addHandler(
      EventBusMessageType.backupRestored,
      _handleBackupDataChanged,
    );
    _loadPageData();
  }

  @override
  void dispose() {
    EventBusService.instance.removeHandler(
      EventBusMessageType.backupSnapshotsChanged,
      _handleBackupDataChanged,
    );
    EventBusService.instance.removeHandler(
      EventBusMessageType.backupRestored,
      _handleBackupDataChanged,
    );
    super.dispose();
  }

  bool get _isBusy =>
      _isBackingUp ||
      _isRestoring ||
      _isCreatingSnapshot ||
      _isPickingLocation ||
      _isUpdatingRetention ||
      _deletingBackupId != null;

  void _handleBackupDataChanged(EventBusMessage message) {
    if (!mounted || _isBusy) return;
    unawaited(_loadPageData(includeEstimatedSize: false));
  }

  Future<void> _loadPageData({bool includeEstimatedSize = true}) async {
    final userId = await UserStorage.getUserId();
    final size = includeEstimatedSize
        ? await (widget.estimateBackupSize ??
            BackupService.estimateBackupSize)()
        : null;
    final location = await _resolveBackupLocationInfo();
    final snapshots =
        await (widget.listStoredBackups ?? BackupService.listStoredBackups)();
    final autoEnabled = userId != null && userId.isNotEmpty
        ? await UserStorage.isAutoBackupEnabled(userId)
        : false;
    final lastAutoBackupAt = userId != null && userId.isNotEmpty
        ? await UserStorage.getLastAutoBackupAt(userId)
        : null;
    final retentionDays = userId != null && userId.isNotEmpty
        ? await UserStorage.getAutoBackupRetentionDays(userId)
        : UserStorage.defaultAutoBackupRetentionDays;
    final maxBytes = userId != null && userId.isNotEmpty
        ? await UserStorage.getAutoBackupMaxBytes(userId)
        : UserStorage.defaultAutoBackupMaxBytes;
    final includeAiConfig = await UserStorage.getBackupIncludeAiConfig();

    if (mounted) {
      setState(() {
        if (size != null) {
          _estimatedSize = formatBytes(size);
        }
        _backupLocationInfo = location;
        _storedBackups = snapshots;
        _autoBackupEnabled = autoEnabled;
        _lastAutoBackupAt = lastAutoBackupAt;
        _autoBackupRetentionDays = retentionDays;
        _autoBackupMaxBytes = maxBytes;
        _backupIncludeAiConfig = includeAiConfig;
      });
    }
  }

  Future<void> _toggleBackupIncludeAiConfig(bool enabled) async {
    await UserStorage.setBackupIncludeAiConfig(enabled);
    if (mounted) {
      setState(() => _backupIncludeAiConfig = enabled);
    }
  }

  int get _autoBackupRetentionMenuValue =>
      _autoBackupRetentionDays ?? UserStorage.autoBackupRetentionForever;

  String _formatAutoBackupRetention(int? days) {
    return days == null
        ? UserStorage.l10n.autoBackupRetentionForever
        : UserStorage.l10n.autoBackupRetentionDays(days);
  }

  String _backupTypeText(BackupSnapshot snapshot) {
    if (snapshot.isSafetySnapshot) {
      return UserStorage.l10n.backupTypeSafetySnapshot;
    }
    if (snapshot.isAutoSnapshot) {
      return UserStorage.l10n.backupTypeAutoSnapshot;
    }
    return UserStorage.l10n.backupTypeManualBackup;
  }

  Future<BackupLocationInfo> _resolveBackupLocationInfo() async {
    if (widget.currentBackupLocationInfo != null) {
      return widget.currentBackupLocationInfo!();
    }

    if (widget.currentBackupLocationLabel != null) {
      final label = await widget.currentBackupLocationLabel!();
      return BackupLocationInfo(
        kind: BackupLocationKind.fileSystem,
        label: label,
        detail: label,
      );
    }

    return BackupService.currentBackupLocationInfo();
  }

  Future<void> _createBackup() async {
    if (_isBackingUp) return;
    setState(() {
      _isBackingUp = true;
      _statusText = '';
    });

    try {
      final backupPath = await BackupService.createBackup(
        onProgress: (status) {
          if (mounted) setState(() => _statusText = status);
        },
      );

      if (!mounted) return;
      setState(() {
        _isBackingUp = false;
        _statusText = UserStorage.l10n.backupComplete;
      });

      // Share the file so user can save it anywhere
      final xFile = XFile(backupPath, mimeType: BackupService.backupMimeType);
      final box = context.findRenderObject() as RenderBox?;
      await Share.shareXFiles(
        [xFile],
        sharePositionOrigin: box != null
            ? box.localToGlobal(Offset.zero) & box.size
            : const Rect.fromLTWH(0, 0, 100, 100),
      );
    } catch (e, stack) {
      _logger.severe('Backup failed: $e', e, stack);
      if (mounted) {
        setState(() {
          _isBackingUp = false;
          _statusText = '';
        });
        ToastHelper.showError(
          context,
          UserStorage.l10n.backupFailed(e.toString()),
        );
      }
    }
  }

  Future<void> _createSnapshotNow() async {
    if (_isCreatingSnapshot) return;
    setState(() {
      _isCreatingSnapshot = true;
      _statusText = '';
    });

    try {
      final createAutoBackup =
          widget.createAutoBackup ?? BackupService.maybeCreateAutoBackup;
      final snapshot = await createAutoBackup(
        trigger: 'manual',
        force: true,
        onProgress: (status) {
          if (mounted) setState(() => _statusText = status);
        },
      );
      await _loadPageData(includeEstimatedSize: false);

      if (!mounted) return;
      setState(() {
        _isCreatingSnapshot = false;
        _statusText = snapshot == null
            ? ''
            : UserStorage.l10n.autoBackupCreated(snapshot.name);
      });
    } catch (e, stack) {
      _logger.severe('Auto backup failed: $e', e, stack);
      if (mounted) {
        setState(() {
          _isCreatingSnapshot = false;
          _statusText = '';
        });
        ToastHelper.showError(
          context,
          UserStorage.l10n.backupFailed(e.toString()),
        );
      }
    }
  }

  Future<void> _toggleAutoBackup(bool enabled) async {
    final userId = await UserStorage.getUserId();
    if (userId == null || userId.isEmpty) return;
    await UserStorage.setAutoBackupEnabled(userId, enabled);
    if (mounted) {
      setState(() => _autoBackupEnabled = enabled);
    }
  }

  Future<void> _setAutoBackupRetentionValue(int value) async {
    if (_isUpdatingRetention) return;
    final userId = await UserStorage.getUserId();
    if (userId == null || userId.isEmpty) return;

    final days = value == UserStorage.autoBackupRetentionForever ? null : value;
    setState(() => _isUpdatingRetention = true);

    try {
      await UserStorage.setAutoBackupRetentionDays(userId, days);
      await (widget.pruneAutoBackups ?? BackupService.pruneAutoBackups)();
      await _loadPageData(includeEstimatedSize: false);
    } catch (e, stack) {
      _logger.warning('Failed to update auto backup retention: $e', e, stack);
      if (mounted) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.backupFailed(e.toString()),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingRetention = false);
      }
    }
  }

  Future<void> _setAutoBackupMaxBytesValue(int bytes) async {
    if (_isUpdatingRetention) return;
    final userId = await UserStorage.getUserId();
    if (userId == null || userId.isEmpty) return;

    setState(() => _isUpdatingRetention = true);

    try {
      await UserStorage.setAutoBackupMaxBytes(userId, bytes);
      await (widget.pruneAutoBackups ?? BackupService.pruneAutoBackups)();
      await _loadPageData(includeEstimatedSize: false);
    } catch (e, stack) {
      _logger.warning('Failed to update auto backup max size: $e', e, stack);
      if (mounted) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.backupFailed(e.toString()),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingRetention = false);
      }
    }
  }

  Future<void> _showBackupLocationMenu() async {
    if (!widget.isAndroid) return;

    await showAppSheet<void>(
      context: context,
      isScrollControlled: false,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.folder_special_outlined),
              title: Text(UserStorage.l10n.defaultBackupLocation),
              subtitle: Text(UserStorage.l10n.defaultBackupLocationAndroidDesc),
              onTap: () async {
                Navigator.pop(context);
                await (widget.useDefaultBackupDirectory ??
                    BackupService.useDefaultBackupDirectory)();
                await _loadPageData();
              },
            ),
            ListTile(
              leading: const Icon(Icons.create_new_folder_outlined),
              title: Text(UserStorage.l10n.chooseBackupLocation),
              subtitle: Text(UserStorage.l10n.chooseBackupLocationAndroidDesc),
              onTap: () async {
                Navigator.pop(context);
                await _pickAndroidBackupLocation();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showBackupLocationDetails() async {
    final info = _backupLocationInfo;
    if (info == null) return;

    await showAppSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final bottomPadding = MediaQuery.viewInsetsOf(sheetContext).bottom;
        final detailLabel = info.kind == BackupLocationKind.androidTree
            ? UserStorage.l10n.backupLocationUri
            : UserStorage.l10n.backupLocationFullPath;

        return SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20,
                AppSpacing.s24 + bottomPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        UserStorage.l10n.backupLocationDetails,
                        style: AppTextStyles.size18.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary),
                      ),
                    ),
                    IconButton(
                      tooltip: UserStorage.l10n.close,
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s8),
                _detailLabel(UserStorage.l10n.backupLocationSummary),
                const SizedBox(height: AppSpacing.s6),
                Text(
                  _formatBackupLocationSummary(info),
                  style: AppTextStyles.size14
                      .copyWith(color: AppColors.textPrimary, height: 1.4),
                ),
                const SizedBox(height: AppSpacing.s18),
                _detailLabel(detailLabel),
                const SizedBox(height: AppSpacing.s6),
                AppSurface(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.s12),
                  color: AppColors.background,
                  radius: BorderRadius.circular(AppRadius.s8),
                  border: Border.all(
                      color: AppColors.textSecondary.withValues(alpha: 0.12),
                    ),
                  child: SelectableText(
                    info.detail,
                    key: const ValueKey('backup-location-detail-value'),
                    style: AppTextStyles.size13
                        .copyWith(color: AppColors.textPrimary, height: 1.4),
                  ),
                ),
                const SizedBox(height: AppSpacing.s20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _copyBackupLocation(info.detail),
                        icon: const Icon(Icons.copy_outlined, size: AppControlSizes.s18),
                        label: Text(UserStorage.l10n.copyBackupLocationPath),
                      ),
                    ),
                    if (widget.isAndroid) ...[
                      const SizedBox(width: AppSpacing.s10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            _showBackupLocationMenu();
                          },
                          icon: const Icon(
                            Icons.folder_open_outlined,
                            size: AppControlSizes.s18,
                          ),
                          label: Text(UserStorage.l10n.backupLocationMenu),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailLabel(String label) {
    return Text(
      label,
      style: AppTextStyles.size12.copyWith(
          fontWeight: FontWeight.w600, color: AppColors.textSecondary),
    );
  }

  Future<void> _copyBackupLocation(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ToastHelper.showSuccess(context, UserStorage.l10n.backupLocationCopied);
  }

  Future<void> _pickAndroidBackupLocation() async {
    if (_isPickingLocation) return;
    setState(() => _isPickingLocation = true);

    try {
      await (widget.pickAndroidBackupDirectory ??
          BackupService.pickAndroidBackupDirectory)();
      await _loadPageData();
    } catch (e, stack) {
      _logger.warning('Failed to pick backup location: $e', e, stack);
      if (mounted) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.backupLocationFailed(e.toString()),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingLocation = false);
      }
    }
  }

  Future<void> _restoreBackup() async {
    if (_isRestoring) return;

    // Pick file
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (result == null || result.files.isEmpty) return;

    final filePath = result.files.single.path;
    if (filePath == null) return;

    // Validate extension
    if (!BackupService.isSelectableBackupFile(filePath)) {
      if (mounted) {
        ToastHelper.showError(context, UserStorage.l10n.invalidBackupFile);
      }
      return;
    }

    BackupFileInfo backupInfo;
    try {
      backupInfo = await BackupService.inspectBackup(filePath);
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(context, UserStorage.l10n.restoreFailed(e));
      }
      return;
    }
    if (!mounted) return;

    final confirmed = await _confirmRestore(backupInfo: backupInfo);
    if (confirmed != true) return;

    await _performRestore(
      (onProgress) =>
          BackupService.restoreBackup(filePath, onProgress: onProgress),
    );
  }

  Future<void> _restoreStoredBackup(BackupSnapshot snapshot) async {
    if (_isRestoring) return;

    final confirmed = await _confirmRestore();
    if (confirmed != true) return;

    await _performRestore(
      (onProgress) =>
          BackupService.restoreStoredBackup(snapshot, onProgress: onProgress),
    );
  }

  Future<void> _deleteStoredBackup(BackupSnapshot snapshot) async {
    if (_deletingBackupId != null) return;

    final confirmed = await showAppConfirmDialog(
      context,
      title: UserStorage.l10n.confirmDeleteBackup,
      message: UserStorage.l10n.confirmDeleteBackupMessage(snapshot.name),
      confirmLabel: UserStorage.l10n.delete,
      cancelLabel: UserStorage.l10n.cancel,
      destructive: true,
    );
    if (confirmed != true) return;

    setState(() {
      _deletingBackupId = snapshot.id;
      _statusText = '';
    });

    try {
      await (widget.deleteStoredBackup ?? BackupService.deleteStoredBackup)(
        snapshot,
      );
      await _loadPageData(includeEstimatedSize: false);
      if (!mounted) return;
      setState(() {
        _deletingBackupId = null;
        _statusText = UserStorage.l10n.backupDeleted(snapshot.name);
      });
    } catch (e, stack) {
      _logger.warning('Failed to delete backup ${snapshot.name}: $e', e, stack);
      if (mounted) {
        setState(() {
          _deletingBackupId = null;
          _statusText = '';
        });
        ToastHelper.showError(
          context,
          UserStorage.l10n.backupDeleteFailed(e.toString()),
        );
      }
    }
  }

  Future<bool?> _confirmRestore({BackupFileInfo? backupInfo}) {
    if (backupInfo != null) {
      return showDialog<bool>(
        context: context,
        builder: (context) =>
            BackupRestoreConfirmDialog(backupInfo: backupInfo),
      );
    }
    return showAppConfirmDialog(
      context,
      title: UserStorage.l10n.confirmRestore,
      message: UserStorage.l10n.confirmRestoreMessage,
      confirmLabel: UserStorage.l10n.confirm,
      cancelLabel: UserStorage.l10n.cancel,
      destructive: true,
    );
  }

  Future<void> _performRestore(
    Future<bool> Function(void Function(String status) onProgress) restore,
  ) async {
    setState(() {
      _isRestoring = true;
      _statusText = UserStorage.l10n.creatingSafetySnapshot;
    });

    try {
      await BackupService.createSafetySnapshot(
        reason: 'before_restore',
        onProgress: (status) {
          if (mounted) setState(() => _statusText = status);
        },
      );
      await restore((status) {
        if (mounted) setState(() => _statusText = status);
      });
      await RestoreCoordinator.instance.reloadAfterRestore();
      await _loadPageData(includeEstimatedSize: false);

      if (!mounted) return;
      setState(() {
        _isRestoring = false;
        _statusText = UserStorage.l10n.restoreComplete;
      });

      // Refresh screens in place instead of asking for a manual restart.
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: Text(UserStorage.l10n.restoreComplete),
            content: Text(UserStorage.l10n.restoreAppliedHint),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Pop back to root
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: Text(UserStorage.l10n.ok),
              ),
            ],
          ),
        );
      }
    } catch (e, stack) {
      _logger.severe('Restore failed: $e', e, stack);
      if (mounted) {
        setState(() {
          _isRestoring = false;
          _statusText = '';
        });
        ToastHelper.showError(
          context,
          UserStorage.l10n.restoreFailed(e.toString()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = _isBusy;

    return Scaffold(
      appBar: AppBar(
        title: Text(UserStorage.l10n.backupAndRestore),
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.s20),
        children: [
          _buildAutoBackupCard(isBusy),

          const SizedBox(height: AppSpacing.s16),

          // Backup section
          _buildCard(
            icon: Icons.backup_outlined,
            title: UserStorage.l10n.createBackup,
            subtitle: _estimatedSize.isNotEmpty
                ? '${UserStorage.l10n.estimatedSize}: $_estimatedSize'
                : null,
            description: UserStorage.l10n.backupDescription,
            buttonText: UserStorage.l10n.createBackup,
            isLoading: _isBackingUp,
            onPressed: isBusy ? null : _createBackup,
          ),

          const SizedBox(height: AppSpacing.s16),

          // Restore section
          _buildCard(
            icon: Icons.restore_outlined,
            title: UserStorage.l10n.restoreBackup,
            description: UserStorage.l10n.restoreDescription,
            buttonText: UserStorage.l10n.selectBackupFile,
            isLoading: _isRestoring,
            onPressed: isBusy ? null : _restoreBackup,
          ),

          const SizedBox(height: AppSpacing.s16),
          _buildStoredBackupsCard(isBusy),

          // Status
          if (_statusText.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s20),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isBusy)
                    const Padding(
                      padding: EdgeInsets.only(right: AppSpacing.s8),
                      child: SizedBox(
                        width: AppSpacing.s16,
                        height: AppSpacing.s16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  Flexible(
                    child: Text(
                      _statusText,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.size14.copyWith(
                          color: isBusy
                              ? AppColors.textSecondary
                              : AppColors.accentGreen),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAutoBackupCard(bool isBusy) {
    final lastBackupText = _lastAutoBackupAt == null
        ? UserStorage.l10n.noAutoBackupYet
        : UserStorage.l10n.lastBackupAt(formatLocalizedDateTime(
            _lastAutoBackupAt!, UserStorage.l10n.localeName));

    return _settingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome_outlined,
                color: AppColors.primary,
                size: AppControlSizes.iconLg,
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Text(
                  UserStorage.l10n.automaticBackup,
                  style: AppTextStyles.size16.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary),
                ),
              ),
              Switch(
                key: const ValueKey('auto-backup-switch'),
                value: _autoBackupEnabled,
                activeThumbColor: AppColors.primary,
                onChanged: isBusy ? null : _toggleAutoBackup,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s10),
          Text(
            UserStorage.l10n.autoBackupDescription,
            style: AppTextStyles.size13
                .copyWith(color: AppColors.textTertiary, height: 1.5),
          ),
          const SizedBox(height: AppSpacing.s10),
          Text(
            UserStorage.l10n.backupSensitiveSettingsHint,
            style: AppTextStyles.size12
                .copyWith(color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: AppSpacing.s8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      UserStorage.l10n.backupIncludeAiConfigTitle,
                      style: AppTextStyles.size14.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      UserStorage.l10n.backupIncludeAiConfigSubtitle,
                      style: AppTextStyles.size12.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Switch(
                key: const ValueKey('backup-include-ai-config-switch'),
                value: _backupIncludeAiConfig,
                activeThumbColor: AppColors.primary,
                onChanged: isBusy ? null : _toggleBackupIncludeAiConfig,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s14),
          _backupLocationRow(),
          const SizedBox(height: AppSpacing.s8),
          _infoRow(UserStorage.l10n.autoBackupStatus, lastBackupText),
          const SizedBox(height: AppSpacing.s8),
          if (_estimatedSize.isNotEmpty)
            _infoRow(UserStorage.l10n.estimatedSize, _estimatedSize),
          if (_estimatedSize.isNotEmpty) const SizedBox(height: AppSpacing.s8),
          _retentionRow(isBusy),
          const SizedBox(height: AppSpacing.s8),
          _maxSizeRow(isBusy),
          const SizedBox(height: AppSpacing.s8),
          Text(
            UserStorage.l10n.autoBackupRetentionLimitHint(
              formatBytes(_autoBackupMaxBytes),
            ),
            style: AppTextStyles.size12
                .copyWith(color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: AppSpacing.s16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isBusy ? null : _createSnapshotNow,
                  icon: _isCreatingSnapshot
                      ? const SizedBox(
                          width: AppSpacing.s16,
                          height: AppSpacing.s16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.camera_outlined, size: AppControlSizes.s18),
                  label: Text(UserStorage.l10n.createSnapshotNow),
                ),
              ),
              if (widget.isAndroid) ...[
                const SizedBox(width: AppSpacing.s10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isBusy ? null : _showBackupLocationMenu,
                    icon: _isPickingLocation
                        ? const SizedBox(
                            width: AppSpacing.s16,
                            height: AppSpacing.s16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.folder_open_outlined, size: AppControlSizes.s18),
                    label: Text(UserStorage.l10n.backupLocationMenu),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _retentionRow(bool isBusy) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: AppSpacing.s96,
          child: Text(
            UserStorage.l10n.autoBackupRetention,
            style:
                AppTextStyles.size12.copyWith(color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: PopupMenuButton<int>(
              key: const ValueKey('auto-backup-retention-menu'),
              enabled: !isBusy,
              tooltip: UserStorage.l10n.autoBackupRetention,
              initialValue: _autoBackupRetentionMenuValue,
              onSelected: _setAutoBackupRetentionValue,
              itemBuilder: (context) => [
                for (final days in UserStorage.autoBackupRetentionDayOptions)
                  PopupMenuItem<int>(
                    value: days,
                    child: Text(UserStorage.l10n.autoBackupRetentionDays(days)),
                  ),
                PopupMenuItem<int>(
                  value: UserStorage.autoBackupRetentionForever,
                  child: Text(UserStorage.l10n.autoBackupRetentionForever),
                ),
              ],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      _formatAutoBackupRetention(_autoBackupRetentionDays),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.size12
                          .copyWith(color: AppColors.textPrimary),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s4),
                  _isUpdatingRetention
                      ? const SizedBox(
                          width: AppSpacing.s14,
                          height: AppSpacing.s14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.expand_more, size: AppControlSizes.iconSm),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _maxSizeRow(bool isBusy) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: AppSpacing.s96,
          child: Text(
            UserStorage.l10n.autoBackupMaxSize,
            style:
                AppTextStyles.size12.copyWith(color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: PopupMenuButton<int>(
              key: const ValueKey('auto-backup-max-size-menu'),
              enabled: !isBusy,
              tooltip: UserStorage.l10n.autoBackupMaxSize,
              initialValue: _autoBackupMaxBytes,
              onSelected: _setAutoBackupMaxBytesValue,
              itemBuilder: (context) => [
                for (final bytes in UserStorage.autoBackupMaxBytesOptions)
                  PopupMenuItem<int>(
                    value: bytes,
                    child: Text(formatBytes(bytes)),
                  ),
              ],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      formatBytes(_autoBackupMaxBytes),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.size12
                          .copyWith(color: AppColors.textPrimary),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s4),
                  _isUpdatingRetention
                      ? const SizedBox(
                          width: AppSpacing.s14,
                          height: AppSpacing.s14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.expand_more, size: AppControlSizes.iconSm),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStoredBackupsCard(bool isBusy) {
    return _settingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.history_outlined,
                color: AppColors.primary,
                size: AppControlSizes.iconLg,
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Text(
                  UserStorage.l10n.storedBackups,
                  style: AppTextStyles.size16.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary),
                ),
              ),
              IconButton(
                tooltip: UserStorage.l10n.refresh,
                onPressed: isBusy ? null : _loadPageData,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          if (_storedBackups.isEmpty)
            Text(
              UserStorage.l10n.noStoredBackups,
              style: AppTextStyles.size13
                  .copyWith(color: AppColors.textTertiary, height: 1.5),
            )
          else
            ..._storedBackups.map(
              (snapshot) => _StoredBackupTile(
                snapshot: snapshot,
                typeText: _backupTypeText(snapshot),
                dateText: formatLocalizedDateTime(
                    snapshot.createdAt, UserStorage.l10n.localeName),
                sizeText: formatBytes(snapshot.sizeBytes),
                isDeleting: _deletingBackupId == snapshot.id,
                onRestore: isBusy ? null : () => _restoreStoredBackup(snapshot),
                onDelete: isBusy ? null : () => _deleteStoredBackup(snapshot),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required String title,
    String? subtitle,
    required String description,
    required String buttonText,
    required bool isLoading,
    VoidCallback? onPressed,
  }) {
    return _settingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: AppControlSizes.iconLg),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.size16.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary),
                    ),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s2),
                        child: Text(
                          subtitle,
                          style: AppTextStyles.size13
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            description,
            style: AppTextStyles.size13
                .copyWith(color: AppColors.textTertiary, height: 1.5),
          ),
          const SizedBox(height: AppSpacing.s16),
          AppButton(
            label: buttonText,
            onPressed: onPressed,
            expand: true,
            loading: isLoading,
          ),
        ],
      ),
    );
  }

  Widget _settingsCard({required Widget child}) {
    return AppSurface(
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
      child: child,
    );
  }

  Widget _backupLocationRow() {
    final info = _backupLocationInfo;
    final summary = info == null ? '' : _formatBackupLocationSummary(info);

    return Semantics(
      button: info != null,
      child: InkWell(
        key: const ValueKey('backup-location-row'),
        onTap: info == null ? null : _showBackupLocationDetails,
        borderRadius: BorderRadius.circular(AppRadius.s8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: AppSpacing.s96,
                child: Text(
                  UserStorage.l10n.backupLocation,
                  style: AppTextStyles.size12
                      .copyWith(color: AppColors.textSecondary),
                ),
              ),
              Expanded(
                child: Text(
                  summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.size12
                      .copyWith(color: AppColors.textPrimary, height: 1.35),
                ),
              ),
              if (info != null) ...[
                const SizedBox(width: AppSpacing.s8),
                Icon(
                  Icons.info_outline,
                  size: AppControlSizes.iconSm,
                  color: AppColors.textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatBackupLocationSummary(BackupLocationInfo info) {
    switch (info.kind) {
      case BackupLocationKind.androidTree:
        return UserStorage.l10n.androidBackupLocationSelected(info.label);
      case BackupLocationKind.iosICloud:
        return UserStorage.l10n.iosICloudBackupLocation;
      case BackupLocationKind.iosAppDocuments:
        return UserStorage.l10n.iosAppDocumentsBackupLocation;
      case BackupLocationKind.fileSystem:
        return info.label;
    }
  }

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: AppSpacing.s96,
          child: Text(
            label,
            style:
                AppTextStyles.size12.copyWith(color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.size12.copyWith(color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}

class _StoredBackupTile extends StatelessWidget {
  final BackupSnapshot snapshot;
  final String typeText;
  final String dateText;
  final String sizeText;
  final bool isDeleting;
  final VoidCallback? onRestore;
  final VoidCallback? onDelete;

  const _StoredBackupTile({
    required this.snapshot,
    required this.typeText,
    required this.dateText,
    required this.sizeText,
    required this.isDeleting,
    required this.onRestore,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadius.s12),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s12, vertical: AppSpacing.s4),
          leading: Icon(
            snapshot.isSafetySnapshot
                ? Icons.health_and_safety_outlined
                : Icons.inventory_2_outlined,
            color: AppColors.primary,
          ),
          title: Text(
            snapshot.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.size13.copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            '$typeText - $dateText - $sizeText',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.size12,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                key: ValueKey('backup-restore-${snapshot.id}'),
                tooltip: l10n.restoreThisBackup,
                onPressed: onRestore,
                icon: const Icon(Icons.restore_outlined),
              ),
              IconButton(
                key: ValueKey('backup-delete-${snapshot.id}'),
                tooltip: l10n.deleteThisBackup,
                onPressed: onDelete,
                color: AppColors.danger,
                icon: isDeleting
                    ? const SizedBox(
                        width: AppSpacing.s18,
                        height: AppSpacing.s18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
