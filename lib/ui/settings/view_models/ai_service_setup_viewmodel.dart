import 'package:flutter/foundation.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/data/services/color_cloud_service.dart';
import 'package:color/data/services/model_role_config_service.dart';
import 'package:color/domain/models/llm_config.dart';
import 'package:color/utils/user_storage.dart';

typedef AppConfigFetcher = Future<AppConfigResult?> Function(
    {required String locale});

enum AiServiceConnectionMode {
  notConfigured,
  colorOfficial,
  customProvider,
}

class AiServiceSetupViewModel extends ChangeNotifier {
  AiServiceSetupViewModel({
    required ColorRouter router,
    AppConfigFetcher? appConfigFetcher,
  })  : _router = router,
        _appConfigFetcher = appConfigFetcher ??
            (({required locale}) =>
                ColorCloudService.instance.getAppConfig(locale: locale));

  final ColorRouter _router;
  final AppConfigFetcher _appConfigFetcher;
  bool _isDisposed = false;

  String baseUrl = '';
  String apiKey = '';
  List<String> models = const [];
  bool isSaving = false;
  bool isColorLoggedIn = false;
  bool showColorSetup = false;
  bool isColorConfigLoading = false;
  bool isRoleLoading = true;
  bool isUpdatingTextModel = false;
  List<LLMConfig> llmConfigs = const [];
  ModelRoleSelection? roleSelection;
  ColorTopUpConfig? colorTopUpConfig;

  bool get hasReadyCredentials =>
      baseUrl.trim().isNotEmpty && apiKey.trim().isNotEmpty;

  LLMConfig? get textConfig => ModelRoleConfigService.findConfig(
        llmConfigs,
        roleSelection?.textConfigKey,
      );

  bool get hasSelectableModels => llmConfigs.any((config) => config.isValid);

  bool get hasConfiguredModelOptions =>
      llmConfigs.any((config) => config.isValid);

  bool get isUsingColorOfficialService {
    final config = textConfig;
    return config != null &&
        config.isValid &&
        config.type == LLMConfig.typeColor;
  }

  bool get hasValidCustomProviderConfig => llmConfigs
      .any((config) => config.isValid && config.type != LLMConfig.typeColor);

  AiServiceConnectionMode get connectionMode {
    if (isUsingColorOfficialService) {
      return AiServiceConnectionMode.colorOfficial;
    }
    if (hasValidCustomProviderConfig || (textConfig?.isValid ?? false)) {
      return AiServiceConnectionMode.customProvider;
    }
    return AiServiceConnectionMode.notConfigured;
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  Future<void> loadModelRoles({bool showLoading = true}) async {
    if (showLoading) {
      isRoleLoading = true;
      _notify();
    }

    final configs = await _router.getLLMConfigs();
    final selection = await ModelRoleConfigService.loadSelection();
    if (_isDisposed) return;

    llmConfigs = configs;
    roleSelection = selection;
    isRoleLoading = false;
    _notify();
  }

  Future<bool> saveColorService() async {
    if (!hasReadyCredentials || isSaving) return false;

    isSaving = true;
    _notify();
    try {
      final configs = await _router.getLLMConfigs();
      final modelId = models.isNotEmpty
          ? models.first
          : LLMConfig.recommendedModels(LLMConfig.typeColor).firstOrNull ??
              'color-default';
      final colorConfig = LLMConfig(
        key: LLMConfig.defaultClientKey,
        type: LLMConfig.typeColor,
        modelId: modelId,
        apiKey: apiKey,
        baseUrl: baseUrl,
        maxTokens: 65536,
      );

      final nextConfigs = [...configs];
      final index = nextConfigs.indexWhere(
        (c) => c.key == LLMConfig.defaultClientKey,
      );
      if (index >= 0) {
        nextConfigs[index] = colorConfig;
      } else {
        nextConfigs.insert(0, colorConfig);
      }
      await _router.saveLLMConfigs(nextConfigs);
      await _router.setDefaultLLMConfigKey(LLMConfig.defaultClientKey);
      await loadModelRoles(showLoading: false);
      return true;
    } finally {
      if (!_isDisposed) {
        isSaving = false;
        _notify();
      }
    }
  }

  Future<void> clearColorService() async {
    baseUrl = '';
    apiKey = '';
    models = const [];
    isColorLoggedIn = false;
    _notify();

    final configs = await _router.getLLMConfigs();
    final nextConfigs = [...configs];
    final index = nextConfigs.indexWhere(
      (c) => c.key == LLMConfig.defaultClientKey,
    );
    if (index < 0 || nextConfigs[index].type != LLMConfig.typeColor) {
      return;
    }

    nextConfigs[index] = LLMConfig.createDefaultClientConfig();
    await _router.saveLLMConfigs(nextConfigs);

    final fallback = nextConfigs
        .where((c) => c.key != LLMConfig.defaultClientKey && c.isValid)
        .firstOrNull;
    if (fallback != null) {
      await _router.setDefaultLLMConfigKey(fallback.key);
    }
    await loadModelRoles(showLoading: false);
  }

  Future<void> showColorServiceSetup() async {
    if (isColorConfigLoading) return;

    isColorConfigLoading = true;
    _notify();
    try {
      final config = await _appConfigFetcher(
        locale: UserStorage.l10n.localeName,
      );
      colorTopUpConfig = config?.content.aiService.colorConnection.topUp;
      showColorSetup = true;
    } catch (_) {
      showColorSetup = true;
    } finally {
      if (!_isDisposed) {
        isColorConfigLoading = false;
        _notify();
      }
    }
  }

  void setColorCredentials(
    String nextBaseUrl,
    String nextApiKey,
    List<String> nextModels,
  ) {
    baseUrl = nextBaseUrl;
    apiKey = nextApiKey;
    models = nextModels;
    _notify();
  }

  void setColorLoginState(bool isLoggedIn) {
    isColorLoggedIn = isLoggedIn;
    _notify();
  }

  Future<void> setTextModel(String configKey) async {
    if (isUpdatingTextModel) return;
    isUpdatingTextModel = true;
    _notify();
    try {
      await ModelRoleConfigService.setTextModel(configKey);
      await loadModelRoles(showLoading: false);
    } finally {
      if (!_isDisposed) {
        isUpdatingTextModel = false;
        _notify();
      }
    }
  }

}
