import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/data/services/model_role_config_service.dart';
import 'package:color/domain/models/llm_config.dart';
import 'package:color/ui/settings/view_models/ai_service_setup_viewmodel.dart';
import 'package:color/utils/user_storage.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late PathProviderPlatform originalPathProvider;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('color_ai_setup_vm_');
    originalPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = FakePathProviderPlatform(tempDir.path);
    SharedPreferences.setMockInitialValues({'language': 'en'});
    await UserStorage.initL10n();
  });

  tearDown(() async {
    PathProviderPlatform.instance = originalPathProvider;
    try {
      await tempDir.delete(recursive: true);
    } on PathNotFoundException {
      // Some initialization paths can clean the fake root before tearDown.
    }
  });

  AiServiceSetupViewModel buildViewModel({
    AppConfigFetcher? appConfigFetcher,
  }) {
    final viewModel = AiServiceSetupViewModel(
      router: ColorRouter(),
      appConfigFetcher: appConfigFetcher,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  const textConfig = LLMConfig(
    key: 'text-main',
    type: LLMConfig.typeChatCompletion,
    modelId: 'gpt-5.4-mini',
    apiKey: 'sk-test',
    baseUrl: 'https://api.openai.com/v1',
  );

  const otherConfig = LLMConfig(
    key: 'other-main',
    type: LLMConfig.typeChatCompletion,
    modelId: 'gpt-5.4',
    apiKey: 'sk-test',
    baseUrl: 'https://api.openai.com/v1',
  );

  test('loadModelRoles hydrates role settings', () async {
    await UserStorage.saveLLMConfigs(const [textConfig, otherConfig]);
    await ModelRoleConfigService.setTextModel(textConfig.key);

    final viewModel = buildViewModel();
    await viewModel.loadModelRoles();

    expect(viewModel.isRoleLoading, isFalse);
    expect(viewModel.llmConfigs.map((config) => config.key),
        containsAll([textConfig.key, otherConfig.key]));
    expect(viewModel.roleSelection?.textConfigKey, textConfig.key);
    expect(viewModel.textConfig?.key, textConfig.key);
    expect(viewModel.connectionMode, AiServiceConnectionMode.customProvider);
  });

  test('connectionMode separates unconfigured official and custom states',
      () async {
    final emptyViewModel = buildViewModel();
    await emptyViewModel.loadModelRoles();
    expect(
        emptyViewModel.connectionMode, AiServiceConnectionMode.notConfigured);

    final colorViewModel = buildViewModel();
    colorViewModel.setColorCredentials(
      'https://color.example/v1',
      'color-key',
      const ['color-fast'],
    );
    await colorViewModel.saveColorService();
    expect(
      colorViewModel.connectionMode,
      AiServiceConnectionMode.colorOfficial,
    );

    await UserStorage.saveLLMConfigs(const [textConfig, otherConfig]);
    await UserStorage.setDefaultLLMConfigKey(textConfig.key);
    final customViewModel = buildViewModel();
    await customViewModel.loadModelRoles();
    expect(
      customViewModel.connectionMode,
      AiServiceConnectionMode.customProvider,
    );
  });

  test('saveColorService persists official provider and refreshes roles',
      () async {
    final viewModel = buildViewModel();
    viewModel.setColorCredentials(
      'https://color.example/v1',
      'color-key',
      const ['color-fast'],
    );

    final saved = await viewModel.saveColorService();

    final configs = await UserStorage.getLLMConfigs();
    final colorConfig = configs.firstWhere(
      (config) => config.key == LLMConfig.defaultClientKey,
    );

    expect(saved, isTrue);
    expect(colorConfig.type, LLMConfig.typeColor);
    expect(colorConfig.modelId, 'color-fast');
    expect(colorConfig.apiKey, 'color-key');
    expect(colorConfig.baseUrl, 'https://color.example/v1');
    expect(
        await UserStorage.getDefaultLLMConfigKey(), LLMConfig.defaultClientKey);
    expect(viewModel.isSaving, isFalse);
    expect(viewModel.roleSelection?.textConfigKey, LLMConfig.defaultClientKey);
  });

  test('clearColorService resets official provider and falls back', () async {
    const colorConfig = LLMConfig(
      key: LLMConfig.defaultClientKey,
      type: LLMConfig.typeColor,
      modelId: 'color-fast',
      apiKey: 'color-key',
      baseUrl: 'https://color.example/v1',
    );
    await UserStorage.saveLLMConfigs(const [colorConfig, textConfig]);
    await UserStorage.setDefaultLLMConfigKey(LLMConfig.defaultClientKey);

    final viewModel = buildViewModel();
    viewModel.setColorCredentials(
      colorConfig.baseUrl,
      colorConfig.apiKey,
      [colorConfig.modelId],
    );
    viewModel.setColorLoginState(true);

    await viewModel.clearColorService();

    final configs = await UserStorage.getLLMConfigs();
    final defaultConfig = configs.firstWhere(
      (config) => config.key == LLMConfig.defaultClientKey,
    );

    expect(defaultConfig.type, isNot(LLMConfig.typeColor));
    expect(await UserStorage.getDefaultLLMConfigKey(), textConfig.key);
    expect(viewModel.baseUrl, isEmpty);
    expect(viewModel.apiKey, isEmpty);
    expect(viewModel.models, isEmpty);
    expect(viewModel.isColorLoggedIn, isFalse);
    expect(viewModel.roleSelection?.textConfigKey, textConfig.key);
  });

  test('showColorServiceSetup opens setup even when config fetch fails',
      () async {
    String? fetchedLocale;
    final viewModel = buildViewModel(
      appConfigFetcher: ({required String locale}) async {
        fetchedLocale = locale;
        throw Exception('offline');
      },
    );

    await viewModel.showColorServiceSetup();

    expect(fetchedLocale, 'en');
    expect(viewModel.showColorSetup, isTrue);
    expect(viewModel.isColorConfigLoading, isFalse);
  });

  test('primary model updates persist and refresh ViewModel state', () async {
    await UserStorage.saveLLMConfigs(const [textConfig, otherConfig]);

    final viewModel = buildViewModel();
    await viewModel.loadModelRoles();

    await viewModel.setTextModel(' ${textConfig.key} ');
    expect(await UserStorage.getDefaultLLMConfigKey(), textConfig.key);
    expect(viewModel.roleSelection?.textConfigKey, textConfig.key);
  });
}

class FakePathProviderPlatform extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  final String rootPath;

  FakePathProviderPlatform(this.rootPath);

  @override
  Future<String?> getTemporaryPath() async => rootPath;

  @override
  Future<String?> getApplicationSupportPath() async => rootPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => rootPath;

  @override
  Future<String?> getExternalStoragePath() async => rootPath;
}
