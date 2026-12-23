import 'package:flutter/material.dart';
import 'package:color/data/services/color_cloud_service.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

// 账号 / 充值区独立配色：对照设计稿的固定浅色，不随皮肤切换。
const _colorAuthBorder = Color(0xFFC6C5D8); // health-guard: allow 账号区独立配色
const _colorAuthSurface = Color(0xFFFFFFFF); // health-guard: allow 账号区独立配色
const _colorAuthSecondary = Color(0xFF006397); // health-guard: allow 账号区独立配色
Color get _colorPricingPurple => AppColors.accentPurple;
const _colorPricingAmber = Color(0xFFFFB800); // health-guard: allow 账号区独立配色
const _colorAuthInk = Color(0xFF1A1C1E); // health-guard: allow 账号区独立配色
const _colorAuthMuted = Color(0xFF757687); // health-guard: allow 账号区独立配色
const _colorAuthSubtle = Color(0xFF454655); // health-guard: allow 账号区独立配色
const _colorAuthLine = Color(0xFFE2E2E5); // health-guard: allow 账号区独立配色
const _colorAuthSoftBg = Color(0xFFF7F8FC); // health-guard: allow 账号区独立配色
const _colorAuthSheet = Color(0xFFF9F9FC); // health-guard: allow 账号区独立配色
const _colorAuthHandle = Color(0xFFD8D8E0); // health-guard: allow 账号区独立配色
const _colorAuthSkeleton = Color(0xFFEDEDF2); // health-guard: allow 账号区独立配色
const _colorAuthWarnBg = Color(0xFFFFF7ED); // health-guard: allow 账号区独立配色
const _colorAuthWarnBorder = Color(0xFFFED7AA); // health-guard: allow 账号区独立配色
const _colorAuthTrack = Color(0xFFE0E0E0); // health-guard: allow 账号区独立配色
const _colorAuthShadow = Color(0x06000000); // health-guard: allow 账号区独立配色
const _colorTopUpBg = Color(0xFFE8F5E9); // health-guard: allow 账号区独立配色
const _colorWithdrawBg = Color(0xFFE3F2FD); // health-guard: allow 账号区独立配色
const _colorTopUpInk = Color(0xFF4CAF50); // health-guard: allow 账号区独立配色
const _colorWithdrawInk = Color(0xFF2196F3); // health-guard: allow 账号区独立配色
const _colorTopUpAmounts = [5, 20, 100];

/// C.O.L.O.R. 认证区域 — 嵌入到模型配置页中
/// 当用户选择 "C.O.L.O.R. AI" 作为 provider 时显示
/// 提供注册/登录/余额显示/充值功能
/// 登录成功后回调 onCredentialsReady 传回 baseUrl + apiKey
class ColorAuthSection extends StatefulWidget {
  final void Function(String baseUrl, String apiKey, List<String> models)?
      onCredentialsReady;
  final ValueChanged<bool>? onLoginStateChanged;
  final VoidCallback? onLogout;
  final ColorTopUpConfig? topUpConfig;

  const ColorAuthSection({
    super.key,
    this.onCredentialsReady,
    this.onLoginStateChanged,
    this.onLogout,
    this.topUpConfig,
  });

  @override
  State<ColorAuthSection> createState() => _ColorAuthSectionState();
}

class _ColorAuthSectionState extends State<ColorAuthSection> {
  final _service = ColorCloudService.instance;

  bool _isLoading = true;
  bool _isLoggedIn = false;
  String? _username;
  UserInfo? _userInfo;

  // Auth form
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isAuthLoading = false;
  bool _isLoginMode = true;

  // Top up
  bool _isTopUpLoading = false;

  // Applied credentials display

  // Top up selection
  int? _selectedTopUpAmount;

  int get _activeTopUpAmount =>
      _selectedTopUpAmount ?? _colorTopUpAmounts.first;

  String _estimatedRecordsLabel(int amount) {
    final topUpConfig = widget.topUpConfig;
    if (topUpConfig == null) return '';
    final minPerUsd = topUpConfig.perUsdMinRecords;
    final maxPerUsd = topUpConfig.perUsdMaxRecords;
    final range = '${amount * minPerUsd}-${amount * maxPerUsd}';
    return UserStorage.l10n.colorTopUpEstimatedRecords(range);
  }

  String _topUpPlanTitle(int amount) {
    switch (amount) {
      case 5:
        return UserStorage.l10n.colorTopUpPlanStarter;
      case 20:
        return UserStorage.l10n.colorTopUpPlanEveryday;
      case 100:
        return UserStorage.l10n.colorTopUpPlanHighVolume;
    }
    return UserStorage.l10n.colorTopUpPlanCustom;
  }

  String _topUpPlanSubtitle(int amount) {
    switch (amount) {
      case 5:
        return UserStorage.l10n.colorTopUpPlanStarterSubtitle;
      case 20:
        return UserStorage.l10n.colorTopUpPlanEverydaySubtitle;
      case 100:
        return UserStorage.l10n.colorTopUpPlanHighVolumeSubtitle;
    }
    return UserStorage.l10n.colorTopUpPlanCustomSubtitle;
  }

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _service.init();
    _isLoggedIn = _service.isLoggedIn;
    _username = await _service.getUsername();

    if (_isLoggedIn) {
      await _loadUserInfo();
      if ((_userInfo?.quota ?? 0) > 0) {
        _fetchAndNotifyCredentials();
      }
    }

    widget.onLoginStateChanged?.call(_isLoggedIn);
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _loadUserInfo() async {
    _userInfo = await _service.getUserInfo();
  }

  Future<void> _fetchAndNotifyCredentials() async {
    final credentials = await _service.getCredentials();
    if (credentials != null && widget.onCredentialsReady != null && mounted) {
      widget.onCredentialsReady!(
        credentials.baseUrl,
        credentials.apiKey,
        credentials.models ?? [],
      );
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingPlaceholder();
    }

    return _isLoggedIn ? _buildLoggedInSection() : _buildAuthForm();
  }

  Widget _buildLoadingPlaceholder() {
    return Column(
      children: [
        _buildSkeletonBox(height: 48),
        const SizedBox(height: AppSpacing.s8),
        _buildSkeletonBox(height: 48),
        const SizedBox(height: AppSpacing.s12),
        _buildSkeletonBox(height: 48, color: AppColors.primary),
        const SizedBox(height: AppSpacing.s14),
        Align(
          alignment: Alignment.center,
          child: _buildSkeletonBox(width: 134, height: 18),
        ),
        const SizedBox(height: AppSpacing.s8),
        Align(
          alignment: Alignment.center,
          child: _buildSkeletonBox(width: 210, height: 14),
        ),
      ],
    );
  }

  Widget _buildSkeletonBox({
    double? width,
    required double height,
    Color color = _colorAuthSkeleton,
  }) {
    return AppSurface(
      width: width ?? double.infinity,
      height: height,
      padding: EdgeInsets.zero,
      color: color.withValues(alpha: color == AppColors.primary ? 0.16 : 1),
      radius: BorderRadius.circular(AppRadius.s10),
      border: Border.all(color: _colorAuthLine),
    );
  }

  // ============================================================
  // Auth Form
  // ============================================================

  Widget _buildAuthForm() {
    final l10n = UserStorage.l10n;
    return Column(
      children: [
        _buildAuthField(
          controller: _usernameController,
          icon: Icons.person_outline_rounded,
          label: l10n.colorUsername,
        ),
        const SizedBox(height: AppSpacing.s8),
        _buildAuthField(
          controller: _passwordController,
          icon: Icons.lock_outline_rounded,
          label: l10n.colorPassword,
          obscureText: true,
        ),
        if (!_isLoginMode) ...[
          const SizedBox(height: AppSpacing.s8),
          _buildAuthField(
            controller: _confirmPasswordController,
            icon: Icons.verified_user_outlined,
            label: l10n.colorConfirmPassword,
            obscureText: true,
          ),
        ],
        const SizedBox(height: AppSpacing.s12),
        SizedBox(
          width: double.infinity,
          height: AppSpacing.s48,
          child: FilledButton.icon(
            onPressed: _isAuthLoading ? null : _handleAuth,
            iconAlignment: IconAlignment.end,
            icon: _isAuthLoading
                ? const SizedBox(
                    width: AppSpacing.s16,
                    height: AppSpacing.s16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _colorAuthSurface,
                    ),
                  )
                : const Icon(Icons.arrow_forward_rounded,
                    size: AppControlSizes.s22),
            label: Text(
              _isLoginMode ? l10n.colorSignIn : l10n.colorCreateAccount,
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor: _colorAuthLine,
              disabledForegroundColor: _colorAuthMuted,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.s10),
              ),
              textStyle:
                  AppTextStyles.size15.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s10),
        Center(
          child: TextButton(
            onPressed: () => setState(() => _isLoginMode = !_isLoginMode),
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              foregroundColor: AppColors.primary,
            ),
            child: Text(
              _isLoginMode ? l10n.colorCreateAccountLink : l10n.colorSignInLink,
              style: AppTextStyles.weightExtraBold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAuthField({
    required TextEditingController controller,
    required IconData icon,
    required String label,
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        hintText: label,
        prefixIcon: Icon(icon, color: _colorAuthMuted),
        filled: true,
        fillColor: _colorAuthSurface,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s14, vertical: AppSpacing.s14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.s10),
          borderSide: const BorderSide(color: _colorAuthBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.s10),
          borderSide: BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
    );
  }

  Future<void> _handleAuth() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      ToastHelper.showError(context, UserStorage.l10n.colorFillAllFields);
      return;
    }
    if (username.length < 6) {
      ToastHelper.showError(context, UserStorage.l10n.colorUsernameTooShort);
      return;
    }
    if (!_isLoginMode && password != _confirmPasswordController.text) {
      ToastHelper.showError(context, UserStorage.l10n.colorPasswordMismatch);
      return;
    }

    setState(() => _isAuthLoading = true);

    AuthResult result;
    if (_isLoginMode) {
      result = await _service.login(username: username, password: password);
    } else {
      result = await _service.register(username: username, password: password);
    }

    if (!mounted) return;

    if (result.success) {
      _isLoggedIn = true;
      _username = username;
      widget.onLoginStateChanged?.call(true);
      await _loadUserInfo();
      if ((_userInfo?.quota ?? 0) > 0) {
        await _fetchAndNotifyCredentials();
      }
      setState(() => _isAuthLoading = false);
    } else {
      setState(() => _isAuthLoading = false);
      ToastHelper.showError(
          context, result.error ?? UserStorage.l10n.colorAuthFailed);
    }
  }

  // ============================================================
  // Logged In
  // ============================================================

  Widget _buildLoggedInSection() {
    final balance = _userInfo?.balanceUsd ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAccountSummary(balance),
        if (balance <= 0) ...[
          const SizedBox(height: AppSpacing.s12),
          _buildLowBalanceNotice(),
        ],
        const SizedBox(height: AppSpacing.s12),
        _buildTopUpEntryCard(),
      ],
    );
  }

  Widget _buildAccountSummary(double balance) {
    return AppSurface(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s12),
      color: _colorAuthSoftBg,
      radius: BorderRadius.circular(AppRadius.s12),
      border: Border.all(color: _colorAuthLine),
      child: Row(
        children: [
          AppSurface(
            width: 38,
            height: 38,
            padding: EdgeInsets.zero,
            color: balance > 0
                ? AppColors.success.withValues(alpha: 0.1)
                : _colorAuthWarnBg,
            radius: BorderRadius.circular(AppRadius.s11),
            child: Icon(
              balance > 0
                  ? Icons.check_circle_outline_rounded
                  : Icons.account_balance_wallet_outlined,
              color: balance > 0 ? AppColors.success : AppColors.warning,
              size: AppControlSizes.iconMd,
            ),
          ),
          const SizedBox(width: AppSpacing.s10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _username ?? 'C.O.L.O.R.',
                  style: AppTextStyles.size13.copyWith(
                      fontWeight: FontWeight.w800, color: _colorAuthInk),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  UserStorage.l10n
                      .colorBalanceLabel('\$${balance.toStringAsFixed(3)}'),
                  style: AppTextStyles.size12.copyWith(
                      color: _colorAuthMuted, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _showHistorySheet,
            icon: const Icon(Icons.receipt_long_rounded,
                size: AppControlSizes.s19),
            color: _colorAuthSecondary,
            tooltip: UserStorage.l10n.colorViewHistory,
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            onPressed: () async {
              await _service.logout();
              widget.onLoginStateChanged?.call(false);
              widget.onLogout?.call();
              setState(() {
                _isLoggedIn = false;
                _username = null;
                _userInfo = null;
              });
            },
            icon: const Icon(Icons.logout_rounded, size: AppControlSizes.s19),
            color: AppColors.danger,
            tooltip: UserStorage.l10n.colorLogout,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  Widget _buildLowBalanceNotice() {
    return AppSurface(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s12, vertical: AppSpacing.s10),
      color: _colorAuthWarnBg,
      radius: BorderRadius.circular(AppRadius.s10),
      border: Border.all(color: _colorAuthWarnBorder),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: AppControlSizes.s17,
            color: AppColors.accentAmber,
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(
              UserStorage.l10n.colorTopUp,
              style: AppTextStyles.size12.copyWith(
                  color: AppColors.accentAmber, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopUpEntryCard() {
    return SizedBox(
      width: double.infinity,
      height: AppSpacing.s44,
      child: FilledButton(
        onPressed: _isTopUpLoading ? null : _showPricingSheet,
        style: FilledButton.styleFrom(
          backgroundColor: _colorPricingPurple,
          foregroundColor: _colorAuthSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.s10),
          ),
          textStyle: AppTextStyles.size14.copyWith(fontWeight: FontWeight.w900),
        ),
        child: Text(UserStorage.l10n.colorTopUpButton),
      ),
    );
  }

  void _showPricingSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, refresh) {
            final maxHeight = MediaQuery.of(context).size.height * 0.9;
            return SafeArea(
              top: false,
              child: AppSurface(
                constraints: BoxConstraints(maxHeight: maxHeight),
                padding: const EdgeInsets.fromLTRB(AppSpacing.s16,
                    AppSpacing.s8, AppSpacing.s16, AppSpacing.s16),
                color: _colorAuthSheet,
                radius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.s20)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppSurface(
                      width: 42,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: AppSpacing.s12),
                      padding: EdgeInsets.zero,
                      color: _colorAuthHandle,
                      radius: BorderRadius.circular(AppRadius.s2),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            UserStorage.l10n.colorTopUpButton,
                            style: AppTextStyles.size18.copyWith(
                                fontWeight: FontWeight.w900,
                                color: _colorAuthInk),
                          ),
                        ),
                        IconButton(
                          onPressed: _isTopUpLoading
                              ? null
                              : () => Navigator.pop(sheetContext),
                          icon: const Icon(Icons.close_rounded),
                          color: _colorAuthMuted,
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Flexible(
                      child: SingleChildScrollView(
                        child: _buildPricingPanel(
                          refresh: () => refresh(() {}),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    _buildSheetPrimaryCta(
                      amount: _activeTopUpAmount,
                      onTopUp: (amount) async {
                        await _handleTopUpFromSheet(
                          amount,
                          sheetContext: sheetContext,
                          refreshSheet: refresh,
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPricingPanel({VoidCallback? refresh}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          UserStorage.l10n.colorTopUpChooseAmount,
          style: AppTextStyles.size13
              .copyWith(fontWeight: FontWeight.w900, color: _colorAuthInk),
        ),
        const SizedBox(height: AppSpacing.s8),
        _buildTopUpAmountGrid(refresh: refresh),
        const SizedBox(height: AppSpacing.s14),
        _buildPricingFeatureRows(),
      ],
    );
  }

  Widget _buildSheetPrimaryCta({
    required int amount,
    required Future<void> Function(int amount) onTopUp,
  }) {
    return SizedBox(
      width: double.infinity,
      height: AppSpacing.s50,
      child: FilledButton.icon(
        onPressed: _isTopUpLoading ? null : () => onTopUp(amount),
        iconAlignment: IconAlignment.end,
        icon: _isTopUpLoading
            ? const SizedBox(
                width: AppSpacing.s16,
                height: AppSpacing.s16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: _colorAuthSurface,
                ),
              )
            : const Icon(Icons.arrow_forward_rounded,
                size: AppControlSizes.s21),
        label: Text(UserStorage.l10n.colorPayAmount('\$$amount')),
        style: FilledButton.styleFrom(
          backgroundColor: _colorPricingAmber,
          foregroundColor: _colorAuthInk,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.s12),
          ),
          textStyle: AppTextStyles.size15.copyWith(fontWeight: FontWeight.w900),
        ),
      ),
    );
  }

  Widget _buildTopUpAmountGrid({VoidCallback? refresh}) {
    return Column(
      children: [
        ..._colorTopUpAmounts.map(
          (amount) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s8),
            child: _buildTopUpChip(amount, refresh: refresh),
          ),
        ),
        _buildCustomTopUpChip(refresh: refresh),
      ],
    );
  }

  Widget _buildTopUpChip(int amount, {VoidCallback? refresh}) {
    final isSelected = _activeTopUpAmount == amount;
    return _buildPlanTile(
      isSelected: isSelected,
      amountLabel: '\$$amount',
      title: _topUpPlanTitle(amount),
      subtitle: _topUpPlanSubtitle(amount),
      estimate: _estimatedRecordsLabel(amount),
      onPressed: _isTopUpLoading
          ? null
          : () {
              _selectedTopUpAmount = amount;
              if (refresh != null) {
                refresh();
              } else {
                setState(() {});
              }
            },
    );
  }

  Widget _buildCustomTopUpChip({VoidCallback? refresh}) {
    final isSelected = _selectedTopUpAmount != null &&
        !_colorTopUpAmounts.contains(_selectedTopUpAmount);
    return _buildPlanTile(
      isSelected: isSelected,
      amountLabel: isSelected ? '\$$_selectedTopUpAmount' : '...',
      title: UserStorage.l10n.colorTopUpPlanCustom,
      subtitle: _topUpPlanSubtitle(-1),
      estimate: widget.topUpConfig == null
          ? ''
          : UserStorage.l10n.colorTopUpCustomEstimate,
      onPressed:
          _isTopUpLoading ? null : () => _handleCustomTopUp(refresh: refresh),
    );
  }

  Widget _buildPlanTile({
    required bool isSelected,
    required String amountLabel,
    required String title,
    required String subtitle,
    required String estimate,
    required VoidCallback? onPressed,
  }) {
    final borderColor = isSelected ? _colorPricingPurple : _colorAuthLine;
    return Material(
      color: isSelected
          ? _colorPricingPurple.withValues(alpha: 0.07)
          : _colorAuthSurface,
      borderRadius: BorderRadius.circular(AppRadius.s12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.s12),
        child: AppSurface(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 74),
          padding: const EdgeInsets.all(AppSpacing.s12),
          color: Colors.transparent,
          radius: BorderRadius.circular(AppRadius.s12),
          border: Border.all(color: borderColor, width: isSelected ? 1.3 : 1),
          boxShadow: [
            if (!isSelected)
              const BoxShadow(
                color: _colorAuthShadow,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
          ],
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? _colorPricingPurple : _colorAuthBorder,
                    width: 1.6,
                  ),
                ),
                child: isSelected
                    ? Center(
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _colorPricingPurple,
                          ),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: AppSpacing.s10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: AppTextStyles.size14.copyWith(
                                fontWeight: FontWeight.w900,
                                color: _colorAuthInk),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      subtitle,
                      style: AppTextStyles.size11.copyWith(
                          color: _colorAuthMuted, fontWeight: FontWeight.w600),
                    ),
                    if (estimate.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.s5),
                      Text(
                        estimate,
                        style: AppTextStyles.size11.copyWith(
                            color: _colorAuthSubtle,
                            fontWeight: FontWeight.w800),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s10),
              Text(
                amountLabel,
                style: AppTextStyles.size18.copyWith(
                    fontWeight: FontWeight.w900,
                    color: isSelected ? _colorPricingPurple : _colorAuthInk),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPricingFeatureRows() {
    final rows = _buildConfiguredPricingRows();
    if (rows.isEmpty) return const SizedBox.shrink();

    return AppSurface(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s12, vertical: AppSpacing.s10),
      color: _colorAuthSurface,
      radius: BorderRadius.circular(AppRadius.s12),
      border: Border.all(color: _colorAuthLine),
      child: Column(
        children: rows
            .map(
              (row) => Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s5),
                child: Row(
                  children: [
                    Icon(row.$1,
                        size: AppControlSizes.s17, color: _colorPricingPurple),
                    const SizedBox(width: AppSpacing.s10),
                    Expanded(
                      child: Text(
                        row.$2,
                        style: AppTextStyles.size12.copyWith(
                            height: 1.35,
                            color: _colorAuthSubtle,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  List<(IconData, String)> _buildConfiguredPricingRows() {
    final lines = widget.topUpConfig?.descriptionLines ?? const [];
    if (lines.isEmpty) return const [];

    return [
      for (var i = 0; i < lines.length; i++)
        (
          i == 0
              ? Icons.payments_outlined
              : i == 1
                  ? Icons.bolt_rounded
                  : Icons.tune_rounded,
          lines[i],
        ),
    ];
  }

  void _showHistorySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (ctx, scrollController) => _ColorHistorySheet(
          service: _service,
          scrollController: scrollController,
        ),
      ),
    );
  }

  Future<void> _handleCustomTopUp({VoidCallback? refresh}) async {
    final amount = await showDialog<int>(
      context: context,
      builder: (ctx) {
        final controller = TextEditingController();
        return AlertDialog(
          title: Text(UserStorage.l10n.colorCustomAmount),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              prefixText: '\$ ',
              hintText: '1 - 10000',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(UserStorage.l10n.cancel),
            ),
            TextButton(
              onPressed: () {
                final val = int.tryParse(controller.text.trim());
                Navigator.pop(ctx, val);
              },
              child: Text(UserStorage.l10n.ok),
            ),
          ],
        );
      },
    );

    if (amount != null && amount >= 1 && amount <= 10000) {
      _selectedTopUpAmount = amount;
      if (refresh != null) {
        refresh();
      } else {
        setState(() {});
      }
    }
  }

  Future<void> _handleTopUpFromSheet(
    int amount, {
    required BuildContext sheetContext,
    required StateSetter refreshSheet,
  }) async {
    final sheetNavigator = Navigator.of(sheetContext);

    setState(() => _isTopUpLoading = true);
    refreshSheet(() {});

    final result = await _service.createStripePayment(amount);

    if (!mounted) return;

    if (result.success && result.checkoutUrl != null) {
      if (sheetNavigator.canPop()) {
        sheetNavigator.pop();
      }

      final paid = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) =>
              _ColorPaymentWebView(checkoutUrl: result.checkoutUrl!),
        ),
      );

      if (paid == true && mounted) {
        await _loadUserInfo();
        if ((_userInfo?.quota ?? 0) > 0 && mounted) {
          await _fetchAndNotifyCredentials();
        }
        if (mounted) {
          setState(() {});
          ToastHelper.showSuccess(context, UserStorage.l10n.colorTopUpSuccess);
        }
      }

      if (mounted) setState(() => _isTopUpLoading = false);
      return;
    }

    ToastHelper.showError(
        context, result.error ?? UserStorage.l10n.colorPaymentFailed);

    if (mounted) {
      setState(() => _isTopUpLoading = false);
      refreshSheet(() {});
    }
  }
}

/// 使用记录 BottomSheet
class _ColorHistorySheet extends StatefulWidget {
  final ColorCloudService service;
  final ScrollController scrollController;

  const _ColorHistorySheet({
    required this.service,
    required this.scrollController,
  });

  @override
  State<_ColorHistorySheet> createState() => _ColorHistorySheetState();
}

class _ColorHistorySheetState extends State<_ColorHistorySheet> {
  final List<LogEntry> _logs = [];
  bool _isLoading = true;
  bool _hasMore = true;
  int _page = 1;
  static const _pageSize = 20;

  @override
  void initState() {
    super.initState();
    _loadMore();
    widget.scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (widget.scrollController.position.pixels >=
            widget.scrollController.position.maxScrollExtent - 100 &&
        !_isLoading &&
        _hasMore) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    setState(() => _isLoading = true);
    final result =
        await widget.service.getLogs(page: _page, pageSize: _pageSize);
    if (mounted) {
      setState(() {
        _logs.addAll(result.items);
        _hasMore = _logs.length < result.total;
        _page++;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Handle bar
        AppSurface(
          width: 40,
          height: 4,
          margin:
              const EdgeInsets.only(top: AppSpacing.s8, bottom: AppSpacing.s12),
          padding: EdgeInsets.zero,
          color: _colorAuthTrack,
          radius: BorderRadius.circular(AppRadius.s2),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16, vertical: AppSpacing.s4),
          child: Row(
            children: [
              Text(
                UserStorage.l10n.colorViewHistory,
                style:
                    AppTextStyles.size16.copyWith(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Text(
                '${_logs.length} records',
                style: AppTextStyles.size12
                    .copyWith(color: AppColors.textTertiary),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: _logs.isEmpty && _isLoading
              ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
              : ListView.separated(
                  controller: widget.scrollController,
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16, vertical: AppSpacing.s8),
                  itemCount: _logs.length + (_hasMore ? 1 : 0),
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    if (index >= _logs.length) {
                      return const Padding(
                        padding: EdgeInsets.all(AppSpacing.s16),
                        child: Center(
                            child: CircularProgressIndicator(strokeWidth: 2)),
                      );
                    }
                    final log = _logs[index];
                    return _buildLogItem(log);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildLogItem(LogEntry log) {
    final isTopUp = log.type == 'Top Up';
    final time = log.createdTime;
    final timeStr =
        '${time.month}/${time.day} ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s10),
      child: Row(
        children: [
          // Icon
          AppSurface(
            width: 32,
            height: 32,
            padding: EdgeInsets.zero,
            color: isTopUp ? _colorTopUpBg : _colorWithdrawBg,
            radius: BorderRadius.circular(AppRadius.s6),
            child: Icon(
              isTopUp ? Icons.add_circle_outline : Icons.remove_circle_outline,
              size: AppControlSizes.s18,
              color: isTopUp ? _colorTopUpInk : _colorWithdrawInk,
            ),
          ),
          const SizedBox(width: AppSpacing.s10),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTopUp ? 'Top Up' : log.model,
                  style: AppTextStyles.size13
                      .copyWith(fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  isTopUp
                      ? timeStr
                      : '$timeStr · ${log.promptTokens}+${log.completionTokens} tokens',
                  style: AppTextStyles.size11
                      .copyWith(color: AppColors.textTertiary),
                ),
              ],
            ),
          ),
          // Amount
          Text(
            '${isTopUp ? '+' : '-'}\$${log.quotaUsd.abs().toStringAsFixed(4)}',
            style: AppTextStyles.size13.copyWith(
                fontWeight: FontWeight.w600,
                color: isTopUp ? AppColors.success : _colorAuthInk),
          ),
        ],
      ),
    );
  }
}

/// 内嵌支付 WebView
class _ColorPaymentWebView extends StatefulWidget {
  final String checkoutUrl;
  const _ColorPaymentWebView({required this.checkoutUrl});

  @override
  State<_ColorPaymentWebView> createState() => _ColorPaymentWebViewState();
}

class _ColorPaymentWebViewState extends State<_ColorPaymentWebView> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onUrlChange: (change) {
            final url = change.url ?? '';
            if (url.contains('/console/log') || url.contains('pay=success')) {
              Navigator.pop(context, true);
            } else if (url.contains('/console/topup') ||
                url.contains('pay=cancel') ||
                url.contains('pay=fail')) {
              Navigator.pop(context, false);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.checkoutUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(UserStorage.l10n.completePayment),
        backgroundColor: _colorAuthSurface,
        foregroundColor: Colors.black87,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context, false),
        ),
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}
