import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/data/services/backup_service.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/widgets/app_button.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/main.dart' show rootShellKey;
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/platform_utils.dart';
import 'package:color/utils/local_file_utils.dart';

/// Page to choose data storage.
/// Android: app storage or custom folder.
/// iOS: app storage or iCloud.
class DataStoragePage extends StatefulWidget {
  final bool onboardingMode;

  const DataStoragePage({
    super.key,
    this.onboardingMode = false,
  });

  @override
  State<DataStoragePage> createState() => _DataStoragePageState();
}

class _DataStoragePageState extends State<DataStoragePage> {
  StorageLocation _location = StorageLocation.app;
  String? _customPath;
  bool _icloudAvailable = false;
  bool _loading = true;
  bool _isSwitching = false;
  StorageLocation? _switchingTarget;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final userId = await UserStorage.getUserId();
    if (userId == null || userId.isEmpty) {
      if (mounted) {
        setState(() {
          _loading = false;
          _userId = null;
        });
      }
      return;
    }
    var location = await UserStorage.getWorkspaceStorageLocation(userId);
    if (PlatformUtils.isIOS && location == StorageLocation.custom) {
      location = StorageLocation.app;
    }
    final customPath = await UserStorage.getCustomDataRootPath(userId);
    final icloudAvailable = await UserStorage.isICloudAvailable();
    if (mounted) {
      setState(() {
        _userId = userId;
        _location = location;
        _customPath = customPath;
        _icloudAvailable = icloudAvailable;
        _loading = false;
      });
    }
  }

  Future<void> _pickFolder() async {
    final uid = _userId;
    if (uid == null) return;
    if (PlatformUtils.isIOS) {
      if (mounted) {
        ToastHelper.showInfo(
            context, UserStorage.l10n.customFolderAccessDenied);
      }
      return;
    }
    final path = await FilePicker.platform.getDirectoryPath();
    if (path == null || path.isEmpty || !mounted) return;
    final canWrite = await isDirectoryWritable(path);
    if (!canWrite && mounted) {
      ToastHelper.showInfo(context, UserStorage.l10n.customFolderAccessDenied);
      return;
    }
    if (!mounted) return;
    await _selectStorage(StorageLocation.custom, customPath: path);
  }

  Future<void> _selectApp() async {
    final uid = _userId;
    if (uid == null) return;
    await _selectStorage(StorageLocation.app);
  }

  Future<void> _selectICloud() async {
    final uid = _userId;
    if (uid == null) return;
    if (!_icloudAvailable) {
      ToastHelper.showInfo(context, UserStorage.l10n.icloudRequiresCapability);
      return;
    }
    await _selectStorage(StorageLocation.icloud);
  }

  Future<void> _selectStorage(StorageLocation location,
      {String? customPath}) async {
    if (_isSwitching) return;
    setState(() {
      _isSwitching = true;
      _switchingTarget = location;
    });
    try {
      if (!await _createSafetySnapshotBeforeSwitch()) return;
      if (widget.onboardingMode) {
        await UserStorage.setWorkspaceStorage(_userId!, location,
            customPath: customPath);
      } else {
        await ColorRouter().applyWorkspaceStorageChange(
            expectedUserId: _userId!,
            location: location,
            customPath: customPath);
      }
      if (!mounted) return;
      setState(() {
        _location = location;
        _customPath = customPath;
      });
      if (!widget.onboardingMode) rootShellKey.currentState?.resetAndRecheck();
    } catch (error) {
      if (mounted) {
        ToastHelper.showError(
            context, UserStorage.l10n.operationFailed(error.toString()));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSwitching = false;
          _switchingTarget = null;
        });
      }
    }
  }

  Future<bool> _createSafetySnapshotBeforeSwitch() async {
    if (widget.onboardingMode) return true;
    try {
      await BackupService.createSafetySnapshot(reason: 'before_storage_switch');
      return true;
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(
            context, UserStorage.l10n.backupFailed(e.toString()));
      }
      return false;
    }
  }

  String _locationLabel(StorageLocation loc) {
    switch (loc) {
      case StorageLocation.app:
        return UserStorage.l10n.storageLocationApp;
      case StorageLocation.custom:
        return UserStorage.l10n.storageLocationCustom;
      case StorageLocation.icloud:
        return UserStorage.l10n.storageLocationICloud;
    }
  }

  String get _dataStorageDescription => PlatformUtils.isIOS
      ? UserStorage.l10n.dataStorageDescriptionIOS
      : UserStorage.l10n.dataStorageDescriptionAndroid;

  List<Widget> _buildStorageOptions(dynamic l10n) {
    final items = <Widget>[];

    void add(Widget item) {
      if (items.isNotEmpty) {
        items.add(const SizedBox(height: AppSpacing.s12));
      }
      items.add(item);
    }

    // ignore: unused_local_variable
    final customCard = _buildOptionCard(
      title: l10n.storageLocationCustom,
      subtitle: l10n.storageLocationCustomDesc,
      icon: Icons.folder_outlined,
      selected: _location == StorageLocation.custom,
      onTap: () async {
        await _pickFolder();
      },
      trailing: _location == StorageLocation.custom && _customPath != null
          ? Text(
              _customPath!,
              style:
                  AppTextStyles.size11.copyWith(color: AppColors.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            )
          : null,
    );

    final appCard = _buildOptionCard(
      title: l10n.storageLocationApp,
      subtitle: l10n.storageLocationAppDesc,
      icon: Icons.phone_android,
      selected: _location == StorageLocation.app,
      onTap: _selectApp,
    );

    final iCloudCard = _buildOptionCard(
      title: l10n.storageLocationICloud,
      subtitle: _icloudAvailable
          ? l10n.storageLocationICloudDesc
          : l10n.icloudRequiresCapability,
      icon: Icons.cloud_outlined,
      selected: _location == StorageLocation.icloud,
      onTap: _selectICloud,
      enabled: _icloudAvailable,
    );

    if (PlatformUtils.isIOS) {
      // iOS priority: iCloud -> app storage
      add(iCloudCard);
      add(appCard);
    } else {
      // Android: only app storage (custom folder removed for Google Play policy compliance)
      add(appCard);
    }

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dataStorage),
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
      ),
      bottomNavigationBar: widget.onboardingMode
          ? Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.s16, AppSpacing.s8,
                  AppSpacing.s16, MediaQuery.of(context).padding.bottom + 16),
              child: AppButton(
                label: UserStorage.l10n.startUsing,
                onPressed: () => Navigator.of(context).pop(true),
                expand: true,
              ),
            )
          : null,
      body: _loading
          ? const Center(child: AgentLogoLoading())
          : _userId == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.s24),
                    child: Text(
                      _dataStorageDescription,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.size14
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                )
              : Stack(
                  children: [
                    ListView(
                      padding: const EdgeInsets.all(AppSpacing.s16),
                      children: [
                        Text(
                          _dataStorageDescription,
                          style: AppTextStyles.size14
                              .copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: AppSpacing.s20),
                        // Current
                        Text(
                          l10n.storageLocationCurrent(
                              _locationLabel(_location)),
                          style: AppTextStyles.size13.copyWith(
                              fontWeight: FontWeight.w500,
                              color: AppColors.primary),
                        ),
                        if (!PlatformUtils.isIOS &&
                            _customPath != null &&
                            _customPath!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.s4),
                            child: Text(
                              _customPath!,
                              style: AppTextStyles.size12
                                  .copyWith(color: AppColors.textSecondary),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        const SizedBox(height: AppSpacing.s24),
                        ..._buildStorageOptions(l10n),
                      ],
                    ),
                    if (_isSwitching)
                      Positioned.fill(
                        child: ColoredBox(
                          color: AppColors.background.withValues(alpha: 0.53),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const AgentLogoLoading(),
                                const SizedBox(height: AppSpacing.s16),
                                Text(
                                  _switchingTarget == StorageLocation.icloud
                                      ? UserStorage.l10n.switchingToICloud
                                      : UserStorage.l10n.switchingStorage,
                                  style: AppTextStyles.size14.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }

  Widget _buildOptionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
    bool enabled = true,
    Widget? trailing,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.s16),
        child: AppSurface(
          padding: const EdgeInsets.all(AppSpacing.s16),
          color: AppColors.cardBackground,
          radius: BorderRadius.circular(AppRadius.s16),
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 2 : 1,
            ),
          boxShadow: [
              BoxShadow(
                color: AppColors.shadowLight,
                blurRadius: 16,
                offset: Offset(0, 2),
              ),
            ],
          child: Row(
            children: [
              Icon(
                icon,
                color: enabled
                    ? (selected ? AppColors.primary : AppColors.textSecondary)
                    : AppColors.textTertiary,
                size: AppControlSizes.iconLg,
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.size16.copyWith(
                          fontWeight: FontWeight.w500,
                          color: enabled
                              ? AppColors.textPrimary
                              : AppColors.textTertiary),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      subtitle,
                      style: AppTextStyles.size13
                          .copyWith(color: AppColors.textSecondary),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (trailing != null) ...[
                      const SizedBox(height: AppSpacing.s6),
                      trailing,
                    ],
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle, color: AppColors.primary, size: AppControlSizes.s22),
            ],
          ),
        ),
      ),
    );
  }
}
