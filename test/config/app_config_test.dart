import 'package:flutter_test/flutter_test.dart';
import 'package:color/config/app_config.dart';
import 'package:color/config/app_flavor.dart';
import 'package:color/domain/models/llm_config.dart';

void main() {
  group('AppConfig.availableProviders', () {
    test('includes DeepSeek in global flavor', () {
      AppFlavor.init('global');

      expect(AppConfig.availableProviders, contains(LLMConfig.typeDeepSeek));
      expect(AppConfig.availableProviders, contains(LLMConfig.typeCustom));
    });

    test('excludes C.O.L.O.R. proxy service from manual providers', () {
      AppFlavor.init('global');

      expect(
          AppConfig.availableProviders, isNot(contains(LLMConfig.typeColor)));
      expect(AppConfig.enableColorModelService, isTrue);
    });

    test('includes DeepSeek in CN flavor', () {
      AppFlavor.init('cn');

      expect(AppConfig.availableProviders, contains(LLMConfig.typeDeepSeek));
      expect(AppConfig.availableProviders, contains(LLMConfig.typeCustom));
    });
  });
}
