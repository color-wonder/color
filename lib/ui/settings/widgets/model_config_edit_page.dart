import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:color/domain/models/llm_config.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/data/services/openai_auth_service.dart';
import 'package:color/data/services/gemini_auth_service.dart';
import 'package:color/data/services/model_list_service.dart';
import 'package:color/data/services/model_test_service.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/widgets/searchable_dropdown.dart';
import 'package:color/config/app_config.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/settings/widgets/bottom_primary_action_bar.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/platform_utils.dart';

class ModelConfigEditPage extends StatefulWidget {
  final LLMConfig? config;
  final LLMConfig? duplicateSource;
  final bool isDefaultConfig;
  final bool simpleSetupMode;

  const ModelConfigEditPage({
    super.key,
    this.config,
    this.duplicateSource,
    this.isDefaultConfig = false,
    this.simpleSetupMode = false,
  });

  @override
  State<ModelConfigEditPage> createState() => _ModelConfigEditPageState();
}

class _ModelConfigEditPageState extends State<ModelConfigEditPage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _formKey = GlobalKey<FormState>();
  final _modelDropdownKey = GlobalKey<SearchableDropdownState>();

  late TextEditingController _keyController;
  late TextEditingController _modelIdController;
  late TextEditingController _apiKeyController;
  late TextEditingController _baseUrlController;
  late TextEditingController _proxyUrlController;
  late TextEditingController _temperatureController;
  late TextEditingController _maxTokensController;
  late TextEditingController _topPController;
  late TextEditingController _extraController;
  late TextEditingController _bedrockAccessKeyController;
  late TextEditingController _bedrockSecretKeyController;
  late TextEditingController _bedrockRegionController;

  String _selectedType = '';
  bool _isObscureApiKey = true;
  Map<String, dynamic>? _openAiTokens;
  Map<String, dynamic>? _geminiTokens;
  bool _isAuthDialogShowing = false;
  bool _authFlowCompleted = false;
  bool _appResumedDuringAuth = false;

  bool _hasChanges = false;
  bool _allowSelfSignedCert = false;
  late AnimationController _animationController;

  List<String> _fetchedModels = [];
  bool _isFetchingModels = false;

  // Model test state
  bool _isTesting = false;
  ModelTestResult? _testResult;
  ModelTestType _testType = ModelTestType.text;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final config = widget.config ?? widget.duplicateSource;
    _keyController = TextEditingController(text: config?.key ?? '');
    _modelIdController = TextEditingController(text: config?.modelId ?? '');
    _apiKeyController = TextEditingController(text: config?.apiKey ?? '');
    _baseUrlController = TextEditingController(text: config?.baseUrl ?? '');
    _allowSelfSignedCert = config?.allowSelfSignedCert ?? false;
    _proxyUrlController = TextEditingController(text: config?.proxyUrl ?? '');
    _temperatureController = TextEditingController(
      text: config?.temperature?.toString() ?? '',
    );
    _maxTokensController = TextEditingController(
      text: config?.maxTokens?.toString() ?? '',
    );
    _topPController = TextEditingController(
      text: config?.topP?.toString() ?? '',
    ); // Fixed line

    _bedrockAccessKeyController = TextEditingController(
      text: config?.extra['accessKeyId'] as String? ?? '',
    );
    _bedrockSecretKeyController = TextEditingController(
      text: config?.extra['secretAccessKey'] as String? ?? '',
    );
    _bedrockRegionController = TextEditingController(
      text: config?.extra['region'] as String? ?? 'us-west-2',
    );

    String extraJson = '{}';
    if (config != null && config.extra.isNotEmpty) {
      try {
        extraJson = const JsonEncoder.withIndent('  ').convert(config.extra);
      } catch (e) {
        extraJson = '{}';
      }
    }
    _extraController = TextEditingController(text: extraJson);

    if (config != null) {
      _selectedType =
          AppConfig.isProviderAvailable(config.type) ? config.type : '';
      if (_selectedType == LLMConfig.typeOpenAiOauth) {
        _loadOpenAiTokens();
      } else if (_selectedType == LLMConfig.typeGeminiOauth) {
        _loadGeminiTokens();
      }
      // Auto-fetch models if we have enough info
      if (LLMConfig.supportsModelListing(_selectedType) &&
          _baseUrlController.text.isNotEmpty &&
          (!LLMConfig.requiresApiKey(_selectedType) ||
              _apiKeyController.text.isNotEmpty)) {
        // Delay to after first frame
        WidgetsBinding.instance.addPostFrameCallback((_) => _fetchModels());
      }
    }

    _animationController = AnimationController(
      vsync: this,
      duration: AppDurations.ms800,
    );

    if (widget.duplicateSource != null) {
      _hasChanges = true;
      _animationController.repeat(reverse: true);
    }

    _keyController.addListener(_checkChanges);
    _modelIdController.addListener(_checkChanges);
    _apiKeyController.addListener(_checkChanges);
    _baseUrlController.addListener(_checkChanges);
    _proxyUrlController.addListener(_checkChanges);
    _temperatureController.addListener(_checkChanges);
    _maxTokensController.addListener(_checkChanges);
    _topPController.addListener(_checkChanges);
    _extraController.addListener(_checkChanges);
    _bedrockAccessKeyController.addListener(_checkChanges);
    _bedrockSecretKeyController.addListener(_checkChanges);
    _bedrockRegionController.addListener(_checkChanges);
  }

  void _checkChanges() {
    final config = widget.config;
    bool changed = false;
    if (config == null) {
      changed = _keyController.text.isNotEmpty ||
          _selectedType.isNotEmpty ||
          _modelIdController.text.isNotEmpty ||
          _apiKeyController.text.isNotEmpty ||
          _baseUrlController.text.isNotEmpty ||
          _proxyUrlController.text.isNotEmpty ||
          _temperatureController.text.isNotEmpty ||
          _maxTokensController.text.isNotEmpty ||
          _topPController.text.isNotEmpty ||
          _allowSelfSignedCert ||
          _extraController.text != '{}' ||
          _bedrockAccessKeyController.text.isNotEmpty ||
          _bedrockSecretKeyController.text.isNotEmpty ||
          (_bedrockRegionController.text.isNotEmpty &&
              _bedrockRegionController.text != 'us-west-2');
    } else {
      String extraJson = '{}';
      if (config.extra.isNotEmpty) {
        try {
          extraJson = const JsonEncoder.withIndent('  ').convert(config.extra);
        } catch (_) {}
      }

      changed = _keyController.text != config.key ||
          _selectedType != config.type ||
          _modelIdController.text != config.modelId ||
          _apiKeyController.text != config.apiKey ||
          _baseUrlController.text != config.baseUrl ||
          _proxyUrlController.text != (config.proxyUrl ?? '') ||
          _temperatureController.text !=
              (config.temperature?.toString() ?? '') ||
          _maxTokensController.text != (config.maxTokens?.toString() ?? '') ||
          _topPController.text != (config.topP?.toString() ?? '') ||
          _allowSelfSignedCert != config.allowSelfSignedCert ||
          _extraController.text != extraJson;
    }

    if (_hasChanges != changed) {
      setState(() {
        _hasChanges = changed;
        if (_hasChanges) {
          _animationController.repeat(reverse: true);
        } else {
          _animationController.reset();
          _animationController.stop();
        }
      });
    }
  }

  Future<void> _loadOpenAiTokens() async {
    final tokens = await OpenAiAuthService.getSavedTokens();
    if (mounted) {
      setState(() {
        _openAiTokens = tokens;
      });
    }
  }

  Future<void> _loadGeminiTokens() async {
    final tokens = await GeminiAuthService.getSavedTokens();
    if (mounted) {
      setState(() {
        _geminiTokens = tokens;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isAuthDialogShowing) {
      _appResumedDuringAuth = true;
      // Start a generous timeout — if auth callbacks don't fire within 10s
      // after resume, the user likely cancelled manually.
      Future.delayed(AppDurations.sec10, () {
        if (_isAuthDialogShowing &&
            !_authFlowCompleted &&
            _appResumedDuringAuth &&
            mounted) {
          _dismissAuthDialog();
          ToastHelper.showError(
            context,
            UserStorage.l10n
                .authFailed(UserStorage.l10n.authorizationCancelled),
          );
        }
      });
    }
  }

  void _dismissAuthDialog() {
    if (_isAuthDialogShowing && mounted) {
      _isAuthDialogShowing = false;
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  Future<bool> _confirmAndroidOAuthHint() async {
    if (!PlatformUtils.isAndroid) return true;
    final l10n = UserStorage.l10n;
    final result = await showAppConfirmDialog(
      context,
      title: l10n.oauthHintTitle,
      message: l10n.oauthHintMessage,
      confirmLabel: l10n.startUsing,
      cancelLabel: l10n.cancel,
    );
    return result ?? false;
  }

  void _startOpenAiAuth() async {
    if (!await _confirmAndroidOAuthHint()) return;
    _authFlowCompleted = false;
    _appResumedDuringAuth = false;
    OpenAiAuthService.startAuthFlow(
      onStart: () {
        _isAuthDialogShowing = true;
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => Center(
            child: AppSurface(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s24, vertical: AppSpacing.s20),
              color: AppColors.cardBackground,
              radius: BorderRadius.circular(AppRadius.s12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: AppSpacing.s16),
                  Text(
                    UserStorage.l10n.authorizing,
                    style: AppTextStyles.size14.copyWith(
                        color: AppColors.textPrimary,
                        decoration: TextDecoration.none,
                        fontWeight: FontWeight.normal),
                  ),
                ],
              ),
            ),
          ),
        ).then((_) {
          _isAuthDialogShowing = false;
        });
      },
      onSuccess: (accountId) {
        _authFlowCompleted = true;
        _dismissAuthDialog();
        if (mounted) {
          ToastHelper.showSuccess(
            context,
            UserStorage.l10n.authorizedSuccessfully,
          );
          _loadOpenAiTokens();
        }
      },
      onError: (error) {
        _authFlowCompleted = true;
        _dismissAuthDialog();
        if (mounted) {
          ToastHelper.showError(
            context,
            UserStorage.l10n.authFailed(error.toString()),
          );
        }
      },
    );
  }

  void _startGeminiAuth() async {
    if (!await _confirmAndroidOAuthHint()) return;
    _authFlowCompleted = false;
    _appResumedDuringAuth = false;
    GeminiAuthService.startAuthFlow(
      onStart: () {
        _isAuthDialogShowing = true;
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => Center(
            child: AppSurface(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s24, vertical: AppSpacing.s20),
              color: AppColors.cardBackground,
              radius: BorderRadius.circular(AppRadius.s12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: AppSpacing.s16),
                  Text(
                    UserStorage.l10n.authorizing,
                    style: AppTextStyles.size14.copyWith(
                        color: AppColors.textPrimary,
                        decoration: TextDecoration.none,
                        fontWeight: FontWeight.normal),
                  ),
                ],
              ),
            ),
          ),
        ).then((_) {
          _isAuthDialogShowing = false;
        });
      },
      onSuccess: (email) {
        _authFlowCompleted = true;
        _dismissAuthDialog();
        if (mounted) {
          ToastHelper.showSuccess(
            context,
            UserStorage.l10n.authorizedAs(email),
          );
          _loadGeminiTokens();
        }
      },
      onError: (error) {
        _authFlowCompleted = true;
        _dismissAuthDialog();
        if (mounted) {
          ToastHelper.showError(
            context,
            UserStorage.l10n.authFailed(error.toString()),
          );
        }
      },
    );
  }

  Widget _buildOpenAiAuthSection() {
    final l10n = UserStorage.l10n;
    final bool isAuthorized = _openAiTokens != null;

    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.s16),
      color: AppColors.surfaceMuted,
      radius: BorderRadius.circular(AppRadius.s8),
      border: Border.all(color: AppColors.border),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isAuthorized ? Icons.check_circle : Icons.info_outline,
                color: isAuthorized ? AppColors.success : AppColors.warning,
                size: AppControlSizes.iconMd,
              ),
              const SizedBox(width: AppSpacing.s8),
              Text(
                // OAuth status: reuse authorized / unauthorized
                isAuthorized ? l10n.authorized : l10n.unauthorized,
                style: AppTextStyles.weightBold.copyWith(
                    color:
                        isAuthorized ? AppColors.success : AppColors.warning),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _startOpenAiAuth,
              icon: const Icon(Icons.login),
              label: Text(
                isAuthorized ? l10n.reAuthorize : l10n.authorizeWithOpenAi,
              ),
            ),
          ),
          if (isAuthorized)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s8),
              child: SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () async {
                    await OpenAiAuthService.clearTokens();
                    _loadOpenAiTokens();
                  },
                  icon: Icon(Icons.logout, color: AppColors.danger),
                  label: Text(
                    UserStorage.l10n.clearAuth,
                    style:
                        AppTextStyles.plain.copyWith(color: AppColors.danger),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGeminiAuthSection() {
    final l10n = UserStorage.l10n;
    final bool isAuthorized = _geminiTokens != null;

    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.s16),
      color: AppColors.surfaceMuted,
      radius: BorderRadius.circular(AppRadius.s8),
      border: Border.all(color: AppColors.border),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isAuthorized ? Icons.check_circle : Icons.info_outline,
                color: isAuthorized ? AppColors.success : AppColors.warning,
                size: AppControlSizes.iconMd,
              ),
              const SizedBox(width: AppSpacing.s8),
              Text(
                // OAuth status: reuse authorized / unauthorized
                isAuthorized ? l10n.authorized : l10n.unauthorized,
                style: AppTextStyles.weightBold.copyWith(
                    color:
                        isAuthorized ? AppColors.success : AppColors.warning),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _startGeminiAuth,
              icon: const Icon(Icons.login),
              label: Text(
                isAuthorized ? l10n.reAuthorize : l10n.authorizeWithGoogle,
              ),
            ),
          ),
          if (isAuthorized)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s8),
              child: SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () async {
                    await GeminiAuthService.clearTokens();
                    _loadGeminiTokens();
                  },
                  icon: Icon(Icons.logout, color: AppColors.danger),
                  label: Text(
                    UserStorage.l10n.clearAuth,
                    style:
                        AppTextStyles.plain.copyWith(color: AppColors.danger),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  bool _isProModel(String model) => LLMConfig.isChatgptProModel(model);

  List<String> _getRecommendedModels(String type) =>
      LLMConfig.recommendedModels(type);

  /// Builds the provider dropdown items, filtered by [AppConfig.availableProviders].
  /// Groups with no available providers are omitted entirely.
  List<DropdownMenuItem<String>> _buildProviderDropdownItems() {
    final available = AppConfig.availableProviders;
    final l10n = UserStorage.l10n;

    final groups = <String, List<_ProviderEntry>>{
      l10n.providerGroupOpenAi: [
        _ProviderEntry(LLMConfig.typeChatCompletion, l10n.providerOpenAiApiKey),
        _ProviderEntry(LLMConfig.typeResponses, l10n.providerOpenAiResponses),
        _ProviderEntry(LLMConfig.typeOpenAiOauth, l10n.providerChatGptOauth),
      ],
      l10n.providerGroupAnthropic: [
        _ProviderEntry(LLMConfig.typeClaude, l10n.providerClaudeApiKey),
        _ProviderEntry(LLMConfig.typeBedrockClaude, l10n.providerBedrockSecret),
      ],
      l10n.providerGroupGoogle: [
        _ProviderEntry(LLMConfig.typeGemini, l10n.providerGemini),
        _ProviderEntry(LLMConfig.typeGeminiOauth, l10n.providerGeminiOauth),
      ],
      l10n.providerGroupOthers: [
        _ProviderEntry(LLMConfig.typeKimi, l10n.providerKimi),
        _ProviderEntry(LLMConfig.typeQwen, l10n.providerQwen),
        _ProviderEntry(LLMConfig.typeSeed, l10n.providerSeed),
        _ProviderEntry(LLMConfig.typeZhipu, l10n.providerZhipu),
        _ProviderEntry(LLMConfig.typeDeepSeek, l10n.providerDeepSeek),
        _ProviderEntry(LLMConfig.typeMimo, l10n.providerMimo),
        _ProviderEntry(LLMConfig.typeOpenRouter, l10n.providerOpenRouter),
        _ProviderEntry(LLMConfig.typeOllama, l10n.providerOllama),
      ],
      l10n.providerGroupCustom: [
        _ProviderEntry(LLMConfig.typeCustom, l10n.providerCustom),
      ],
    };

    final items = <DropdownMenuItem<String>>[];
    var groupIndex = 0;
    for (final entry in groups.entries) {
      final filtered =
          entry.value.where((p) => available.contains(p.type)).toList();
      if (filtered.isEmpty) continue;

      // Group header
      items.add(
        DropdownMenuItem<String>(
          enabled: false,
          value: '__header_${groupIndex}__',
          child: Padding(
            padding: EdgeInsets.only(
              top: groupIndex > 0 ? AppSpacing.s4 : 0,
            ),
            child: Text(
              entry.key,
              style: AppTextStyles.size12.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textTertiary,
                  letterSpacing: 0.5),
            ),
          ),
        ),
      );

      for (final provider in filtered) {
        items.add(
          DropdownMenuItem(
            value: provider.type,
            child: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.s12),
              child: Text(
                provider.label,
                style:
                    AppTextStyles.plain.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ),
        );
      }
      groupIndex++;
    }
    return items;
  }

  /// Returns the model options to show: fetched models if available, else recommended.
  /// Featured models are sorted to the top.
  /// Missing featured models are prepended even if not in the fetched list.
  List<String> _modelOptions() {
    final models = _fetchedModels.isNotEmpty
        ? _fetchedModels
        : _getRecommendedModels(_selectedType);
    final featured = LLMConfig.featuredModels(_selectedType);
    if (featured.isEmpty) return models;
    final missingFeatured = featured.where((m) => !models.contains(m)).toList();
    final top = [
      ...missingFeatured,
      ...models.where((m) => featured.contains(m)),
    ];
    final rest = models.where((m) => !featured.contains(m)).toList();
    return [...top, ...rest];
  }

  bool _isKnownMultimodalModel(String modelId) =>
      LLMConfig.isKnownMultimodal(_selectedType, modelId);

  String get _visionBadgeText => UserStorage.l10n.visionBadge;

  String get _notMultimodalHint => UserStorage.l10n.notMultimodalHint;

  /// Whether the model selector should be disabled (needs API key first).
  bool get _modelSelectorDisabled {
    if (!LLMConfig.requiresApiKey(_selectedType)) return false;
    return _apiKeyController.text.trim().isEmpty;
  }

  /// Fetch models from the provider's API, falling back to recommended list.
  Future<void> _fetchModels() async {
    if (_isFetchingModels) return;
    final baseUrl = _baseUrlController.text.trim();
    final apiKey = _apiKeyController.text.trim();
    if (baseUrl.isEmpty) return;

    setState(() => _isFetchingModels = true);
    try {
      final models = await ModelListService.fetchModels(
        type: _selectedType,
        baseUrl: baseUrl,
        apiKey: apiKey,
        extra: _buildExtraMapForRequest(),
      );
      if (mounted) {
        setState(() {
          _fetchedModels = models;
          _isFetchingModels = false;
        });
        // If we got results and current model is empty, pick the first
        if (models.isNotEmpty && _modelIdController.text.isEmpty) {
          _modelIdController.text = models.first;
          _modelDropdownKey.currentState?.setText(models.first);
        }
      }
    } catch (_) {
      if (mounted) setState(() => _isFetchingModels = false);
    }
  }

  /// Build a temporary LLMConfig from current form state and run a connectivity test.
  Future<void> _testConnection() async {
    if (_isTesting) return;

    // Build config from current form values
    Map<String, dynamic> extraMap = {};
    try {
      if (_extraController.text.isNotEmpty) {
        extraMap = jsonDecode(_extraController.text);
      }
    } catch (_) {}

    if (_selectedType == LLMConfig.typeBedrockClaude) {
      extraMap['accessKeyId'] = _bedrockAccessKeyController.text;
      extraMap['secretAccessKey'] = _bedrockSecretKeyController.text;
      extraMap['region'] = _bedrockRegionController.text.isNotEmpty
          ? _bedrockRegionController.text
          : 'us-west-2';
    }
    _applyCustomCertFlag(extraMap);

    final testConfig = LLMConfig(
      key: _keyController.text,
      type: _selectedType,
      modelId: _modelIdController.text,
      apiKey: _selectedType == LLMConfig.typeBedrockClaude
          ? ''
          : _apiKeyController.text,
      baseUrl:
          _selectedType == LLMConfig.typeBedrockClaude ? '' : _baseUrlValue,
      proxyUrl:
          _proxyUrlController.text.isEmpty ? null : _proxyUrlController.text,
      extra: extraMap,
      temperature: double.tryParse(_temperatureController.text),
      maxTokens: int.tryParse(_maxTokensController.text),
      topP: double.tryParse(_topPController.text),
    );

    setState(() {
      _isTesting = true;
      _testResult = null;
    });

    final result = await ModelTestService.testConfig(
      testConfig,
      testType: _testType,
    );

    if (mounted) {
      setState(() {
        _isTesting = false;
        _testResult = result;
      });
    }
  }

  Map<String, dynamic> _buildExtraMapForRequest() {
    Map<String, dynamic> extraMap = {};
    try {
      if (_extraController.text.isNotEmpty) {
        extraMap = jsonDecode(_extraController.text) as Map<String, dynamic>;
      }
    } catch (_) {}
    _applyCustomCertFlag(extraMap);
    return extraMap;
  }

  void _applyCustomCertFlag(Map<String, dynamic> extraMap) {
    if (_selectedType == LLMConfig.typeCustom && _allowSelfSignedCert) {
      extraMap['allowSelfSignedCert'] = true;
    } else {
      extraMap.remove('allowSelfSignedCert');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Dismiss auth dialog if still showing when page is disposed
    if (_isAuthDialogShowing) {
      _isAuthDialogShowing = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          Navigator.of(context, rootNavigator: true).pop();
        } catch (_) {}
      });
    }
    _keyController.dispose();
    _modelIdController.dispose();
    _apiKeyController.dispose();
    _baseUrlController.dispose();
    _proxyUrlController.dispose();
    _temperatureController.dispose();
    _maxTokensController.dispose();
    _topPController.dispose();
    _extraController.dispose();
    _bedrockAccessKeyController.dispose();
    _bedrockSecretKeyController.dispose();
    _bedrockRegionController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.simpleSetupMode && _keyController.text.trim().isEmpty) {
      _keyController.text = await _nextSimpleConfigKey();
      if (!mounted) return;
    }

    // Validate JSON
    Map<String, dynamic> extraMap = {};
    try {
      if (_extraController.text.isNotEmpty) {
        extraMap = jsonDecode(_extraController.text);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(UserStorage.l10n.invalidJsonInExtraField)),
      );
      return;
    }

    // For Bedrock, pack credentials into extra
    if (_selectedType == LLMConfig.typeBedrockClaude) {
      extraMap['accessKeyId'] = _bedrockAccessKeyController.text;
      extraMap['secretAccessKey'] = _bedrockSecretKeyController.text;
      extraMap['region'] = _bedrockRegionController.text.isNotEmpty
          ? _bedrockRegionController.text
          : 'us-west-2';
    }
    _applyCustomCertFlag(extraMap);

    // Check Key Uniqueness if new
    final keyExists =
        widget.config == null && await _isKeyExists(_keyController.text);
    if (!mounted) return;

    if (keyExists) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(UserStorage.l10n.keyAlreadyExists)),
      );
      return;
    }

    final newConfig = LLMConfig(
      key: _keyController.text,
      type: _selectedType,
      modelId: _modelIdController.text,
      apiKey: _selectedType == LLMConfig.typeBedrockClaude
          ? ''
          : _apiKeyController.text,
      baseUrl:
          _selectedType == LLMConfig.typeBedrockClaude ? '' : _baseUrlValue,
      proxyUrl:
          _proxyUrlController.text.isEmpty ? null : _proxyUrlController.text,
      extra: extraMap,
      temperature: double.tryParse(_temperatureController.text),
      maxTokens: int.tryParse(_maxTokensController.text),
      topP: double.tryParse(_topPController.text), // Fixed line
    );

    if (!newConfig.isValid) {
      final confirmed = await showAppConfirmDialog(
        context,
        title: UserStorage.l10n.warning,
        message: UserStorage.l10n.invalidConfigurationWarning,
        confirmLabel: UserStorage.l10n.confirm,
        cancelLabel: UserStorage.l10n.cancel,
      );

      if (confirmed != true) return;
    }

    final configs = await ColorRouter().getLLMConfigs();

    // Issue 3: Check LLM data sharing consent before saving a valid config
    if (newConfig.isValid) {
      final hasConsent = await UserStorage.hasLLMConsent(
        providerType: _selectedType,
      );
      if (!hasConsent && mounted) {
        final l10n = UserStorage.l10n;
        final providerName = _selectedType == LLMConfig.typeCustom
            ? l10n.providerCustom
            : _selectedType.isNotEmpty
                ? LLMConfig.providerDisplayName(_selectedType)
                : 'AI Provider';
        final consentGiven = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: Text(l10n.llmConsentTitle),
            content: SingleChildScrollView(
              child: Text(l10n.llmConsentMessage(providerName)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.llmConsentDecline),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.llmConsentAgree),
              ),
            ],
          ),
        );
        if (consentGiven != true) return;
        await UserStorage.saveLLMConsent(true, providerType: _selectedType);
      }
    }

    if (widget.config != null && widget.duplicateSource == null) {
      // Update
      final index = configs.indexWhere((c) => c.key == widget.config!.key);
      if (index != -1) {
        configs[index] = newConfig;
      }
    } else {
      // Add (new or duplicate)
      configs.add(newConfig);
    }

    await ColorRouter().saveLLMConfigs(configs);
    if (mounted) Navigator.pop(context, newConfig.key);
  }

  Future<String> _nextSimpleConfigKey() async {
    final configs = await ColorRouter().getLLMConfigs();
    final existingKeys = configs.map((config) => config.key).toSet();
    final baseKey = switch (_selectedType) {
      LLMConfig.typeChatCompletion => 'openai',
      LLMConfig.typeResponses => 'openai-responses',
      LLMConfig.typeOpenAiOauth => 'chatgpt',
      LLMConfig.typeClaude => 'claude',
      LLMConfig.typeBedrockClaude => 'bedrock',
      LLMConfig.typeGemini => 'gemini',
      LLMConfig.typeGeminiOauth => 'gemini-oauth',
      LLMConfig.typeKimi => 'kimi',
      LLMConfig.typeQwen => 'qwen',
      LLMConfig.typeSeed => 'doubao',
      LLMConfig.typeZhipu => 'zhipu',
      LLMConfig.typeDeepSeek => 'deepseek',
      LLMConfig.typeMinimax => 'minimax',
      LLMConfig.typeOpenRouter => 'openrouter',
      LLMConfig.typeOllama => 'ollama',
      LLMConfig.typeCustom => 'custom',
      _ => 'custom',
    };

    var candidate = baseKey;
    var suffix = 2;
    while (existingKeys.contains(candidate)) {
      candidate = '$baseKey-$suffix';
      suffix++;
    }
    return candidate;
  }

  Future<bool> _isKeyExists(String key) async {
    final configs = await ColorRouter().getLLMConfigs();
    return configs.any((c) => c.key == key);
  }

  Future<void> _resetToDefault() async {
    if (widget.config == null || !widget.config!.isDefault) {
      return;
    }

    final confirmed = await showAppConfirmDialog(
      context,
      title: UserStorage.l10n.resetConfigurationTitle,
      message: UserStorage.l10n.resetConfigurationMessage,
      confirmLabel: UserStorage.l10n.resetButton,
      cancelLabel: UserStorage.l10n.cancel,
      destructive: true,
    );

    if (confirmed != true) return;

    final defaultKey = widget.config!.key;
    final defaultType = widget.config!.type;
    final defaultLLMConfig = LLMConfig.createDefaultConfig(
      defaultKey,
      defaultType,
    );

    setState(() {
      _modelIdController.text = defaultLLMConfig.modelId;
      _modelDropdownKey.currentState?.setText(defaultLLMConfig.modelId);
      _apiKeyController.text = defaultLLMConfig.apiKey;
      _baseUrlController.text = defaultLLMConfig.baseUrl;
      _proxyUrlController.text = defaultLLMConfig.proxyUrl ?? '';
      _temperatureController.text =
          defaultLLMConfig.temperature?.toString() ?? '';
      _maxTokensController.text = defaultLLMConfig.maxTokens?.toString() ?? '';
      _topPController.text = defaultLLMConfig.topP?.toString() ?? '';
      _bedrockAccessKeyController.text =
          defaultLLMConfig.extra['accessKeyId'] as String? ?? '';
      _bedrockSecretKeyController.text =
          defaultLLMConfig.extra['secretAccessKey'] as String? ?? '';
      _bedrockRegionController.text =
          defaultLLMConfig.extra['region'] as String? ?? 'us-west-2';

      String extraJson = '{}';
      if (defaultLLMConfig.extra.isNotEmpty) {
        try {
          extraJson = const JsonEncoder.withIndent(
            '  ',
          ).convert(defaultLLMConfig.extra);
        } catch (e) {
          extraJson = '{}';
        }
      }
      _extraController.text = extraJson;
      _selectedType = AppConfig.isProviderAvailable(defaultLLMConfig.type)
          ? defaultLLMConfig.type
          : '';
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(UserStorage.l10n.configurationResetPressSave)),
      );
    }
  }

  Widget _buildTestConnectionSection() {
    final bool canTest =
        _selectedType.isNotEmpty && _modelIdController.text.trim().isNotEmpty;

    return AppSurface(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s14, vertical: AppSpacing.s12),
      color: _testResult == null
            ? AppColors.background
            : _testResult!.success
                ? AppColors.successContainer
                : AppColors.dangerContainer,
      radius: BorderRadius.circular(AppRadius.s10),
      border: Border.all(
          color: _testResult == null
              ? AppColors.border
              : _testResult!.success
                  ? AppColors.successBorder
                  : AppColors.dangerBorder,
        ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Single row: chips + test button
          Row(
            children: [
              _buildTestTypeChip(
                label: UserStorage.l10n.testTypeText,
                icon: Icons.text_fields_rounded,
                selected: _testType == ModelTestType.text,
                onTap: _isTesting
                    ? null
                    : () => setState(() {
                          _testType = ModelTestType.text;
                          _testResult = null;
                        }),
              ),
              const SizedBox(width: AppSpacing.s6),
              _buildTestTypeChip(
                label: UserStorage.l10n.testTypeVision,
                icon: Icons.image_rounded,
                selected: _testType == ModelTestType.vision,
                onTap: _isTesting
                    ? null
                    : () => setState(() {
                          _testType = ModelTestType.vision;
                          _testResult = null;
                        }),
              ),
              const Spacer(),
              SizedBox(
                height: AppSpacing.s32,
                child: FilledButton.icon(
                  onPressed: canTest && !_isTesting ? _testConnection : null,
                  icon: _isTesting
                      ? SizedBox(
                          width: AppSpacing.s12,
                          height: AppSpacing.s12,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : const Icon(Icons.play_arrow_rounded, size: AppControlSizes.iconSm),
                  label: Text(
                    _isTesting
                        ? UserStorage.l10n.testing
                        : UserStorage.l10n.testButton,
                    style: AppTextStyles.size12,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: AppColors.iconBgLight,
                    disabledForegroundColor: AppColors.textTertiary,
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.s8),
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Results
          if (_testResult != null) ...[
            const SizedBox(height: AppSpacing.s10),
            // Status + response time
            Row(
              children: [
                Icon(
                  _testResult!.success
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  size: AppControlSizes.s14,
                  color: _testResult!.success
                      ? AppColors.accentGreen
                      : AppColors.danger,
                ),
                const SizedBox(width: AppSpacing.s5),
                Text(
                  _testResult!.success
                      ? UserStorage.l10n.testConnectionSuccess
                      : UserStorage.l10n.testConnectionFailed,
                  style: AppTextStyles.size12.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _testResult!.success
                          ? AppColors.accentGreen
                          : AppColors.danger),
                ),
                const SizedBox(width: AppSpacing.s8),
                Icon(
                  Icons.timer_outlined,
                  size: AppControlSizes.s12,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(width: AppSpacing.s2),
                Text(
                  '${_testResult!.responseTime.inMilliseconds}ms',
                  style: AppTextStyles.size11
                      .copyWith(color: AppColors.textTertiary),
                ),
              ],
            ),
            // Response text or error
            if (_testResult!.success && _testResult!.responseText != null) ...[
              const SizedBox(height: AppSpacing.s8),
              AppSurface(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s10, vertical: AppSpacing.s8),
                color: AppColors.cardBackground,
                radius: BorderRadius.circular(AppRadius.s6),
                border: Border.all(color: AppColors.successBorderStrong),
                child: Text(
                  _testResult!.responseText!,
                  style: AppTextStyles.size12.copyWith(
                      color: AppColors.successOnContainer, height: 1.4),
                ),
              ),
            ],
            if (!_testResult!.success && _testResult!.error != null) ...[
              const SizedBox(height: AppSpacing.s8),
              AppSurface(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s10, vertical: AppSpacing.s8),
                color: AppColors.cardBackground,
                radius: BorderRadius.circular(AppRadius.s6),
                border: Border.all(color: AppColors.dangerBorderStrong),
                child: Text(
                  _testResult!.error!,
                  style: AppTextStyles.size12.copyWith(
                      color: AppColors.dangerOnContainer, height: 1.4),
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildTestTypeChip({
    required String label,
    required IconData icon,
    required bool selected,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.ms200,
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12, vertical: AppSpacing.s6),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppRadius.s20),
          border: Border.all(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.4)
                : AppColors.border,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: AppControlSizes.s14,
              color: selected ? AppColors.primary : AppColors.textTertiary,
            ),
            const SizedBox(width: AppSpacing.s4),
            Text(
              label,
              style: AppTextStyles.size12.copyWith(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color:
                      selected ? AppColors.primary : AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  bool get _showsBaseUrlField =>
      _selectedType != LLMConfig.typeBedrockClaude &&
      _selectedType != LLMConfig.typeOpenAiOauth &&
      _selectedType != LLMConfig.typeGeminiOauth;

  bool get _isCustomProvider => _selectedType == LLMConfig.typeCustom;

  String get _baseUrlValue {
    final value = _baseUrlController.text.trim();
    if (_isCustomProvider) {
      return value.replaceFirst(RegExp(r'/+$'), '');
    }
    return _baseUrlController.text;
  }

  Widget _buildBaseUrlField() {
    final isCustom = _isCustomProvider;
    return TextFormField(
      controller: _baseUrlController,
      decoration: InputDecoration(
        labelText: UserStorage.l10n.baseUrlLabel,
        helperText:
            isCustom ? UserStorage.l10n.customProviderBaseUrlHelper : null,
        helperMaxLines: 3,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        final trimmed = value?.trim() ?? '';
        if (trimmed.isEmpty) {
          return UserStorage.l10n.required;
        }
        if (isCustom) {
          final uri = Uri.tryParse(trimmed);
          if (uri == null ||
              (uri.scheme != 'http' && uri.scheme != 'https') ||
              uri.host.isEmpty) {
            return UserStorage.l10n.customProviderBaseUrlInvalid;
          }
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBuiltInDefault = widget.config?.isDefault ?? false;
    final locksKey = isBuiltInDefault || widget.isDefaultConfig;

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await showDiscardChangesConfirmDialog(context);
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop(result);
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          surfaceTintColor: AppColors.background,
          title: Text(
            widget.config == null
                ? (widget.duplicateSource != null
                    ? UserStorage.l10n.duplicateConfiguration
                    : UserStorage.l10n.addConfiguration)
                : UserStorage.l10n.editConfiguration,
          ),
          actions: widget.simpleSetupMode
              ? null
              : [
                  if (isBuiltInDefault)
                    IconButton(
                      icon: const Icon(Icons.restore),
                      tooltip: UserStorage.l10n.resetToDefaults,
                      onPressed: _resetToDefault,
                    ),
                  AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _hasChanges
                            ? 1.0 + (_animationController.value * 0.2)
                            : 1.0,
                        child: IconButton(
                          icon: Icon(
                            Icons.save,
                            color: _hasChanges ? AppColors.primary : null,
                          ),
                          onPressed: _save,
                        ),
                      );
                    },
                  ),
                ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(AppSpacing.s16),
            children: [
              // Provider
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _selectedType.isEmpty ? null : _selectedType,
                hint: Text(UserStorage.l10n.select),
                decoration: InputDecoration(
                  labelText: UserStorage.l10n.clientLabel,
                  border: const OutlineInputBorder(),
                ),
                selectedItemBuilder: (context) {
                  return _buildProviderDropdownItems().map((item) {
                    final value = item.value;
                    if (value == null || value.startsWith('__')) {
                      return const SizedBox.shrink();
                    }
                    if (value == LLMConfig.typeCustom) {
                      return Text(UserStorage.l10n.providerCustom);
                    }
                    return Text(LLMConfig.providerDisplayName(value));
                  }).toList();
                },
                items: _buildProviderDropdownItems(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return UserStorage.l10n.required;
                  }
                  return null;
                },
                onChanged: (value) {
                  setState(() => _selectedType = value ?? '');
                  _checkChanges();
                  _fetchedModels = [];
                  if (value != null && value.isNotEmpty) {
                    // Reset Model ID to first recommended
                    final recommended = _getRecommendedModels(value);
                    _modelIdController.text =
                        recommended.isNotEmpty ? recommended.first : '';
                    _modelDropdownKey.currentState?.setText(
                      _modelIdController.text,
                    );
                    // Reset API Key
                    _apiKeyController.text = '';

                    _baseUrlController.text = LLMConfig.defaultBaseUrl(value);

                    // Reset advanced settings when switching providers
                    _extraController.text = '{}';
                    _allowSelfSignedCert = false;
                    _bedrockAccessKeyController.text = '';
                    _bedrockSecretKeyController.text = '';
                    _bedrockRegionController.text = 'us-west-2';

                    if (value == LLMConfig.typeOpenAiOauth) {
                      _loadOpenAiTokens();
                    } else if (value == LLMConfig.typeGeminiOauth) {
                      _loadGeminiTokens();
                    }
                    // Auto-fetch models for providers that don't need API key
                    if (!LLMConfig.requiresApiKey(value)) {
                      _fetchModels();
                    }
                  }
                },
              ),
              const SizedBox(height: AppSpacing.s16),
              if (!locksKey && !widget.simpleSetupMode) ...[
                TextFormField(
                  controller: _keyController,
                  decoration: InputDecoration(
                    labelText: UserStorage.l10n.keyIdLabel,
                    helperText: UserStorage.l10n.keyIdHelper,
                    border: const OutlineInputBorder(),
                  ),
                  enabled: !locksKey,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return UserStorage.l10n.required;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.s16),
              ],

              if (_selectedType.isNotEmpty) ...[
                // API Key / Auth / Bedrock Section
                if (_selectedType == LLMConfig.typeOpenAiOauth) ...[
                  _buildOpenAiAuthSection(),
                  const SizedBox(height: AppSpacing.s16),
                ] else if (_selectedType == LLMConfig.typeGeminiOauth) ...[
                  _buildGeminiAuthSection(),
                  const SizedBox(height: AppSpacing.s16),
                ] else if (_selectedType == LLMConfig.typeBedrockClaude) ...[
                  // Bedrock-specific fields
                  TextFormField(
                    controller: _bedrockAccessKeyController,
                    decoration: InputDecoration(
                      labelText: UserStorage.l10n.modelConfigAccessKeyIdLabel,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return UserStorage.l10n.required;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  TextFormField(
                    controller: _bedrockSecretKeyController,
                    decoration: InputDecoration(
                      labelText: UserStorage.l10n.modelConfigSecretAccessKeyLabel,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isObscureApiKey
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () => setState(
                            () => _isObscureApiKey = !_isObscureApiKey),
                      ),
                    ),
                    obscureText: _isObscureApiKey,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return UserStorage.l10n.required;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  TextFormField(
                    controller: _bedrockRegionController,
                    decoration: InputDecoration(
                      labelText: UserStorage.l10n.modelConfigRegionLabel,
                      hintText: 'us-west-2', // health-guard: allow AWS 区域示例，不翻译
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                ] else if (_selectedType == LLMConfig.typeOllama) ...[
                  // Ollama doesn't need an API key — skip
                ] else ...[
                  TextFormField(
                    controller: _apiKeyController,
                    decoration: InputDecoration(
                      labelText: UserStorage.l10n.apiKeyLabel,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isObscureApiKey
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () => setState(
                            () => _isObscureApiKey = !_isObscureApiKey),
                      ),
                    ),
                    obscureText: _isObscureApiKey,
                    onChanged: (_) {
                      _checkChanges();
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: AppSpacing.s16),
                ],

                // Base URL
                if (_showsBaseUrlField &&
                    (!widget.simpleSetupMode || _isCustomProvider)) ...[
                  _buildBaseUrlField(),
                  const SizedBox(height: AppSpacing.s16),
                ],

                // Model ID
                if (_modelSelectorDisabled)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s4),
                    child: Text(
                      UserStorage.l10n.enterApiKeyFirst,
                      style: AppTextStyles.size12.copyWith(
                          color: AppColors.warningStrong, height: 1.3),
                    ),
                  ),
                AbsorbPointer(
                  absorbing: _modelSelectorDisabled,
                  child: Opacity(
                    opacity: _modelSelectorDisabled ? 0.5 : 1.0,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SearchableDropdown(
                            key: _modelDropdownKey,
                            options: _modelOptions(),
                            initialValue: _modelIdController.text,
                            onChanged: (value) {
                              _modelIdController.text = value;
                              _checkChanges();
                              setState(() {});
                            },
                            decoration: InputDecoration(
                              labelText: UserStorage.l10n.modelIdLabel,
                              helperText: _isFetchingModels
                                  ? UserStorage.l10n.fetchingModels
                                  : UserStorage.l10n.modelIdHelper,
                              border: const OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return UserStorage.l10n.required;
                              }
                              return null;
                            },
                            optionBuilder: (option, _) {
                              final isPro =
                                  _selectedType == LLMConfig.typeOpenAiOauth &&
                                      _isProModel(option);
                              final isFeatured = LLMConfig.featuredModels(
                                _selectedType,
                              ).contains(option);
                              final isVision = _isKnownMultimodalModel(option);
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.s16,
                                    vertical: AppSpacing.s12),
                                child: Row(
                                  children: [
                                    Expanded(child: Text(option)),
                                    if (isFeatured)
                                      AppSurface(
                                        margin: const EdgeInsets.only(
                                            left: AppSpacing.s8),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.s6,
                                            vertical: AppSpacing.s2),
                                        color: AppColors.primary.withValues(
                                            alpha: 0.1,
                                          ),
                                        radius: BorderRadius.circular(
                                              AppRadius.s4),
                                        child: Text(
                                          UserStorage.l10n.recommendedBadge,
                                          style: AppTextStyles.size10.copyWith(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    if (isVision)
                                      AppSurface(
                                        margin: const EdgeInsets.only(
                                            left: AppSpacing.s8),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.s6,
                                            vertical: AppSpacing.s2),
                                        color: AppColors.success.withValues(
                                            alpha: 0.1,
                                          ),
                                        radius: BorderRadius.circular(
                                              AppRadius.s4),
                                        child: Text(
                                          _visionBadgeText,
                                          style: AppTextStyles.size10.copyWith(
                                              color: AppColors.success,
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    if (isPro)
                                      AppSurface(
                                        margin: const EdgeInsets.only(
                                            left: AppSpacing.s8),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.s6,
                                            vertical: AppSpacing.s2),
                                        color: AppColors.warningContainer,
                                        radius: BorderRadius.circular(
                                              AppRadius.s4),
                                        border: Border.all(
                                            color: AppColors.warning,
                                            width: 0.5,
                                          ),
                                        child: Text(
                                          'Pro/Plus', // health-guard: allow 订阅版本专有名称
                                          style: AppTextStyles.size10.copyWith(
                                              color: AppColors.accentAmber,
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        if (LLMConfig.supportsModelListing(_selectedType) &&
                            !_modelSelectorDisabled)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.s8),
                            child: IconButton(
                              icon: _isFetchingModels
                                  ? const SizedBox(
                                      width: AppSpacing.s20,
                                      height: AppSpacing.s20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.refresh),
                              tooltip: UserStorage.l10n.fetchModelsButton,
                              onPressed:
                                  _isFetchingModels ? null : _fetchModels,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (_selectedType == LLMConfig.typeOpenAiOauth &&
                    _isProModel(_modelIdController.text))
                  Padding(
                    padding: const EdgeInsets.only(
                        top: AppSpacing.s6, left: AppSpacing.s4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: AppControlSizes.s14,
                          color: AppColors.accentAmber,
                        ),
                        const SizedBox(width: AppSpacing.s4),
                        Expanded(
                          child: Text(
                            UserStorage.l10n.proModelHint,
                            style: AppTextStyles.size12.copyWith(
                                color: AppColors.accentAmber, height: 1.3),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_selectedType.isNotEmpty &&
                    _modelIdController.text.trim().isNotEmpty &&
                    !_isKnownMultimodalModel(_modelIdController.text))
                  Padding(
                    padding: const EdgeInsets.only(
                        top: AppSpacing.s6, left: AppSpacing.s16),
                    child: Text(
                      _notMultimodalHint,
                      style: AppTextStyles.size12
                          .copyWith(color: AppColors.accentAmber, height: 1.3),
                    ),
                  ),
                const SizedBox(height: AppSpacing.s24),

                // Connection Test
                _buildTestConnectionSection(),
                const SizedBox(height: AppSpacing.s24),

                // Advanced Settings
                ExpansionTile(
                  title: Text(UserStorage.l10n.advancedSettings),
                  children: [
                    const SizedBox(height: AppSpacing.s8),
                    if (widget.simpleSetupMode &&
                        _showsBaseUrlField &&
                        !_isCustomProvider) ...[
                      _buildBaseUrlField(),
                      const SizedBox(height: AppSpacing.s16),
                    ],
                    TextFormField(
                      controller: _proxyUrlController,
                      decoration: InputDecoration(
                        labelText: UserStorage.l10n.proxyUrlOptional,
                        helperText: UserStorage.l10n.proxyUrlHelper,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    if (_isCustomProvider) ...[
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          UserStorage.l10n.allowSelfSignedCert,
                        ),
                        subtitle: Text(
                          UserStorage.l10n.allowSelfSignedCertHint,
                        ),
                        value: _allowSelfSignedCert,
                        onChanged: (value) {
                          setState(() => _allowSelfSignedCert = value);
                          _checkChanges();
                        },
                      ),
                      const SizedBox(height: AppSpacing.s16),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _temperatureController,
                            decoration: InputDecoration(
                              labelText: UserStorage.l10n.temperatureLabel,
                              border: const OutlineInputBorder(),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s16),
                        Expanded(
                          child: TextFormField(
                            controller: _topPController,
                            decoration: InputDecoration(
                              labelText: UserStorage.l10n.topPLabel,
                              border: const OutlineInputBorder(),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    TextFormField(
                      controller: _maxTokensController,
                      decoration: InputDecoration(
                        labelText: UserStorage.l10n.maxTokensLabel,
                        border: const OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    TextFormField(
                      controller: _extraController,
                      decoration: InputDecoration(
                        labelText: UserStorage.l10n.extraParamsJson,
                        helperText:
                            LLMConfig.extraParamsHint(_selectedType).isNotEmpty
                                ? LLMConfig.extraParamsHint(_selectedType)
                                : null,
                        helperMaxLines: 10,
                        border: const OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 5,
                      keyboardType: TextInputType.multiline,
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          try {
                            jsonDecode(value);
                          } catch (e) {
                            return UserStorage.l10n.invalidJson;
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.s16),
                  ],
                ),
              ],
            ],
          ),
        ),
        bottomNavigationBar: AnimatedPadding(
          duration: AppDurations.ms220,
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: _buildBottomSaveBar(),
        ),
      ),
    );
  }

  Widget _buildBottomSaveBar() {
    return BottomPrimaryActionBar(
      buttonKey: const ValueKey('model_config_bottom_save_button'),
      label: UserStorage.l10n.save,
      icon: Icons.save_rounded,
      onPressed: _save,
    );
  }
}

/// Simple pair of provider type constant and its localized label.
class _ProviderEntry {
  const _ProviderEntry(this.type, this.label);
  final String type;
  final String label;
}
