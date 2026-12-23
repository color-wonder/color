import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:logging/logging.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/app_lock/widgets/app_lock_key.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/utils/logger.dart';
import 'package:color/data/services/app_lock_service.dart';
import 'package:color/data/services/secure_screen_service.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class AppLockSettingsPage extends StatefulWidget {
  const AppLockSettingsPage({super.key});

  @override
  State<AppLockSettingsPage> createState() => _AppLockSettingsPageState();
}

class _AppLockSettingsPageState extends State<AppLockSettingsPage> {
  bool _isLockEnabled = false;
  bool _isBiometricsEnabled = false;
  bool _canCheckBiometrics = false;
  bool _hasPin = false;
  bool _isLoading = true;
  final Logger _logger = getLogger('AppLockSettingsPage');
  final AppLockService _lockService = AppLockService.instance;

  final LocalAuthentication auth = LocalAuthentication();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    bool canCheckBio = false;
    try {
      canCheckBio =
          await auth.canCheckBiometrics && await auth.isDeviceSupported();
    } catch (e) {
      _logger.warning('Error checking biometrics: $e', e);
    }

    final isLockEnabled = await _lockService.isLockEnabled();
    final hasPin = await _lockService.hasPin();
    final isBiometricsEnabled = await _lockService.isBiometricsEnabled();
    if (!mounted) return;
    setState(() {
      _isLockEnabled = isLockEnabled;
      _hasPin = hasPin;
      _isBiometricsEnabled = isBiometricsEnabled;
      _canCheckBiometrics = canCheckBio;
      _isLoading = false;
    });
  }

  Future<void> _toggleLock(bool value) async {
    if (value && !_hasPin) {
      _showSetPasswordDialog();
      return;
    }

    setState(() => _isLoading = true);
    await _lockService.setLockEnabled(value);
    await SecureScreenService.setEnabled(value);

    if (mounted) {
      setState(() {
        _isLockEnabled = value;
        _isLoading = false;
      });
      ToastHelper.showSuccess(
        context,
        value ? UserStorage.l10n.appLockOn : UserStorage.l10n.appLockOff,
      );
    }
  }

  Future<void> _toggleBiometrics(bool value) async {
    if (value && !_isLockEnabled) {
      ToastHelper.showError(context, UserStorage.l10n.enableAppLockFirst);
      return;
    }

    setState(() => _isLoading = true);
    await _lockService.setBiometricsEnabled(value);

    if (mounted) {
      setState(() {
        _isBiometricsEnabled = value;
        _isLoading = false;
      });
    }
  }

  Future<void> _savePassword(String newPassword) async {
    if (newPassword.length != AppLockService.pinLength) {
      ToastHelper.showError(context, UserStorage.l10n.enterFourDigitPassword);
      return;
    }

    setState(() => _isLoading = true);
    await _lockService.setPin(newPassword);
    if (!_isLockEnabled) {
      await _lockService.setLockEnabled(true);
      await SecureScreenService.setEnabled(true);
    }

    if (mounted) {
      setState(() {
        _hasPin = true;
        _isLockEnabled = true;
        _isLoading = false;
      });
      ToastHelper.showSuccess(context, UserStorage.l10n.passwordSetAndLockOn);
    }
  }

  void _showSetPasswordDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SetPasswordSheet(
        onSave: (pwd) async {
          await _savePassword(pwd);
          if (context.mounted) Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          UserStorage.l10n.appLockSettings,
          style: AppTextStyles.size18.copyWith(
              color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),
      body: _isLoading
          ? const Center(child: AgentLogoLoading())
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.s20),
              children: [
                _buildSettingCard(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(
                          UserStorage.l10n.enableAppLock,
                          style: AppTextStyles.size16.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary),
                        ),
                        subtitle: Text(
                          UserStorage.l10n.enableAppLockSubtitle,
                          style: AppTextStyles.size12
                              .copyWith(color: AppColors.textSecondary),
                        ),
                        value: _isLockEnabled,
                        onChanged: _toggleLock,
                        activeThumbColor: AppColors.primary,
                      ),
                      if (_canCheckBiometrics && _isLockEnabled) ...[
                        const Divider(height: 1),
                        SwitchListTile(
                          title: Text(
                            UserStorage.l10n.enableBiometrics,
                            style: AppTextStyles.size16.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary),
                          ),
                          subtitle: Text(
                            UserStorage.l10n.biometricsSubtitle,
                            style: AppTextStyles.size12
                                .copyWith(color: AppColors.textSecondary),
                          ),
                          value: _isBiometricsEnabled,
                          onChanged: _toggleBiometrics,
                          activeThumbColor: AppColors.primary,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s20),
                if (_isLockEnabled || _hasPin)
                  _buildSettingCard(
                    child: ListTile(
                      title: Text(
                        UserStorage.l10n.changePassword,
                        style: AppTextStyles.size16.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _showSetPasswordDialog,
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildSettingCard({required Widget child}) {
    return AppSurface(
      padding: EdgeInsets.zero,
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
}

class _SetPasswordSheet extends StatefulWidget {
  final Future<void> Function(String) onSave;

  const _SetPasswordSheet({required this.onSave});

  @override
  State<_SetPasswordSheet> createState() => _SetPasswordSheetState();
}

class _SetPasswordSheetState extends State<_SetPasswordSheet> {
  String _input = '';
  String _firstInput = '';
  bool _isConfirming = false;
  static const int _codeLength = 4;
  late String _title;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _title = UserStorage.l10n.setFourDigitPassword;
  }

  void _onKeyPress(String value) {
    if (_input.length >= _codeLength) return;

    setState(() {
      _input += value;
      _errorMessage = '';
    });
    HapticFeedback.lightImpact();

    if (_input.length != _codeLength) return;

    if (!_isConfirming) {
      Future.delayed(AppDurations.ms200, () {
        if (!mounted) return;
        setState(() {
          _firstInput = _input;
          _input = '';
          _isConfirming = true;
          _title = UserStorage.l10n.reenterPasswordToConfirm;
        });
      });
      return;
    }

    if (_input == _firstInput) {
      Future.delayed(AppDurations.ms200, () {
        widget.onSave(_input);
      });
      return;
    }

    HapticFeedback.heavyImpact();
    setState(() {
      _errorMessage = UserStorage.l10n.passwordMismatch;
      _input = '';
      _firstInput = '';
      _isConfirming = false;
      _title = UserStorage.l10n.setFourDigitPassword;
    });
  }

  void _onDelete() {
    if (_input.isEmpty) return;

    setState(() {
      _input = _input.substring(0, _input.length - 1);
      _errorMessage = '';
    });
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: EdgeInsets.zero,
      color: AppColors.cardBackground,
      radius: BorderRadius.vertical(top: Radius.circular(AppRadius.s20)),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.s20),
          AppSurface(
            width: 40,
            height: 4,
            padding: EdgeInsets.zero,
            color: AppColors.border,
            radius: BorderRadius.circular(AppRadius.s2),
          ),
          const SizedBox(height: AppSpacing.s40),
          Text(
            _title,
            style: AppTextStyles.size20.copyWith(
                fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          if (_errorMessage.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s16),
            Text(
              _errorMessage,
              style: AppTextStyles.size14.copyWith(color: AppColors.danger),
            ),
          ],
          const SizedBox(height: AppSpacing.s40),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_codeLength, (index) {
              final isFilled = index < _input.length;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isFilled ? AppColors.primary : AppColors.border,
                ),
              );
            }),
          ),
          const Spacer(),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppLockKeyRow(
                      keys: const ['1', '2', '3'], onTap: _onKeyPress),
                  const SizedBox(height: AppSpacing.s16),
                  AppLockKeyRow(
                      keys: const ['4', '5', '6'], onTap: _onKeyPress),
                  const SizedBox(height: AppSpacing.s16),
                  AppLockKeyRow(
                      keys: const ['7', '8', '9'], onTap: _onKeyPress),
                  const SizedBox(height: AppSpacing.s16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: AppLockKey.size),
                      AppLockKey(value: '0', onTap: _onKeyPress),
                      SizedBox(
                        width: AppSpacing.s72,
                        child: GestureDetector(
                          onTap: _onDelete,
                          child: const Icon(Icons.backspace_outlined, size: AppControlSizes.s28),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
