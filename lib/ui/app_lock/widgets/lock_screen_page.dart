import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:color/data/services/app_lock_service.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/app_lock/widgets/app_lock_key.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';

class LockScreen extends StatefulWidget {
  final VoidCallback onUnlock;

  const LockScreen({super.key, required this.onUnlock});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _input = '';
  static const int _codeLength = AppLockService.pinLength;
  final LocalAuthentication auth = LocalAuthentication();
  final AppLockService _lockService = AppLockService.instance;
  bool _isBiometricsEnabled = false;
  bool _verifying = false;
  Duration _cooldownRemaining = Duration.zero;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _initValues();
    _refreshCooldown();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  Future<void> _initValues() async {
    final isBiometricsEnabled = await _lockService.isBiometricsEnabled();
    if (mounted) {
      setState(() {
        _isBiometricsEnabled = isBiometricsEnabled;
      });
      if (_isBiometricsEnabled) {
        _authenticate();
      }
    }
  }

  Future<void> _refreshCooldown() async {
    final remaining = await _lockService.remainingCooldown();
    if (!mounted) return;
    setState(() => _cooldownRemaining = remaining ?? Duration.zero);
    if (_cooldownRemaining > Duration.zero) {
      _startCooldownTicker();
    }
  }

  void _startCooldownTicker() {
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(AppDurations.sec1, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final next = _cooldownRemaining - AppDurations.sec1;
      if (next <= Duration.zero) {
        timer.cancel();
        setState(() => _cooldownRemaining = Duration.zero);
      } else {
        setState(() => _cooldownRemaining = next);
      }
    });
  }

  Future<void> _authenticate() async {
    try {
      final bool didAuthenticate = await auth.authenticate(
        localizedReason: UserStorage.l10n.useFingerprintToUnlock,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
        authMessages: <AuthMessages>[
          AndroidAuthMessages(
            signInTitle: UserStorage.l10n.locked,
            biometricHint: '',
            cancelButton: UserStorage.l10n.cancel,
          ),
        ],
      );

      if (didAuthenticate && mounted) {
        widget.onUnlock();
      }
    } on PlatformException catch (_) {
      // Handle error or cancellation
    }
  }

  void _onKeyPress(String value) {
    if (_cooldownRemaining > Duration.zero || _verifying) return;
    if (_input.length < _codeLength) {
      setState(() {
        _input += value;
      });
      HapticFeedback.lightImpact();

      if (_input.length == _codeLength) {
        _checkPassword();
      }
    }
  }

  Future<void> _checkPassword() async {
    if (_verifying) return;
    _verifying = true;
    final result = await _lockService.verifyPin(_input);
    _verifying = false;
    if (!mounted) return;

    switch (result.outcome) {
      case AppLockVerifyOutcome.success:
        Future.delayed(AppDurations.ms200, () {
          if (!mounted) return;
          widget.onUnlock();
          setState(() {
            _input = '';
          });
        });
      case AppLockVerifyOutcome.wrongPin:
        _handleFailedAttempt(showMessage: true);
      case AppLockVerifyOutcome.lockedOut:
        _handleFailedAttempt(showMessage: false);
        final retryAfter = result.retryAfter;
        if (retryAfter != null) {
          setState(() => _cooldownRemaining = retryAfter);
          _startCooldownTicker();
        }
    }
  }

  void _handleFailedAttempt({required bool showMessage}) {
    final messenger = ScaffoldMessenger.of(context);
    HapticFeedback.heavyImpact();
    setState(() {
      _input = ''; // Clear input on failure
    });
    if (!showMessage) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(UserStorage.l10n.wrongPassword),
        duration: AppDurations.ms500,
        backgroundColor: AppColors.danger,
      ),
    );
  }

  void _onDelete() {
    if (_input.isNotEmpty) {
      setState(() {
        _input = _input.substring(0, _input.length - 1);
      });
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 3),
            // Header
            Icon(
              Icons.lock_outline,
              size: AppControlSizes.s48,
              color: AppColors.primary,
            ),
            const SizedBox(height: AppSpacing.s24),
            Text(
              UserStorage.l10n.enterPassword,
              style: AppTextStyles.size20.copyWith(
                  fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.s8),
            // Dots
            SizedBox(
              height: AppSpacing.s48,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_codeLength, (index) {
                  final isFilled = index < _input.length;
                  return AnimatedContainer(
                    duration: AppDurations.ms200,
                    margin:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isFilled ? AppColors.primary : AppColors.border,
                      border: isFilled
                          ? null
                          : Border.all(
                              color: AppColors.textTertiary,
                              width: 1,
                            ),
                    ),
                  );
                }),
              ),
            ),
            if (_cooldownRemaining > Duration.zero)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s32,
                  vertical: AppSpacing.s8,
                ),
                child: Text(
                  UserStorage.l10n.appLockCooldown(
                    _cooldownRemaining.inSeconds.clamp(1, 300),
                  ),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.size14.copyWith(color: AppColors.danger),
                ),
              ),
            const Spacer(flex: 2),
            // Keypad
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s48),
              child: Column(
                children: [
                  AppLockKeyRow(
                      keys: const ['1', '2', '3'], onTap: _onKeyPress),
                  const SizedBox(height: AppSpacing.s24),
                  AppLockKeyRow(
                      keys: const ['4', '5', '6'], onTap: _onKeyPress),
                  const SizedBox(height: AppSpacing.s24),
                  AppLockKeyRow(
                      keys: const ['7', '8', '9'], onTap: _onKeyPress),
                  const SizedBox(height: AppSpacing.s24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(
                          width: AppLockKey.size), // Empty placeholder
                      AppLockKey(value: '0', onTap: _onKeyPress),
                      SizedBox(
                        width: AppSpacing.s72,
                        child: GestureDetector(
                          onTap: _onDelete,
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            alignment: Alignment.center,
                            child: Text(
                              UserStorage.l10n.cancel,
                              style: AppTextStyles.size16.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(flex: 2),
            // Biometric Icon
            if (_isBiometricsEnabled)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s32),
                child: GestureDetector(
                  onTap: _authenticate,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.s16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.textSecondary.withValues(alpha: 0.1),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.fingerprint,
                      size: AppControlSizes.s32,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              )
            else
              const SizedBox(height: AppSpacing.s64), // Placeholder to keep spacing
          ],
        ),
      ),
    );
  }
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: AppControlSizes.s64,
              color: AppColors.primary,
            ),
            const SizedBox(height: AppSpacing.s24),
            Text(
              UserStorage.l10n.colorLocked,
              style: AppTextStyles.lockMessage,
            ),
          ],
        ),
      ),
    );
  }
}
