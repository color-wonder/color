import 'package:flutter_test/flutter_test.dart';
import 'package:color/agent/prompt_catalog.dart';
import 'package:color/agent/prompt_registry.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PromptRegistry.instance.resetForTesting();
    await PromptRegistry.instance.load();
  });

  test('resolves variables from user overrides', () async {
    PromptRegistry.instance.register(
      const PromptDescriptor(
        id: 'test_prompt',
        title: 'Test',
        category: 'Test',
        description: 'Test prompt',
        defaultText: 'Default {{name}}',
      ),
    );

    expect(
      PromptRegistry.instance
          .resolve('test_prompt', 'Default {{name}}', variables: {'name': 'A'}),
      'Default A',
    );

    await PromptRegistry.instance.setOverride('test_prompt', 'Hello {{name}}!');
    expect(PromptRegistry.instance.hasOverride('test_prompt'), isTrue);
    expect(
      PromptRegistry.instance
          .resolve('test_prompt', 'Default {{name}}', variables: {'name': 'A'}),
      'Hello A!',
    );

    await PromptRegistry.instance.reset('test_prompt');
    expect(PromptRegistry.instance.hasOverride('test_prompt'), isFalse);
  });

  test('persists overrides and captures runtime defaults', () async {
    PromptRegistry.instance.register(
      const PromptDescriptor(
        id: 'dynamic_prompt',
        title: 'Dynamic',
        category: 'Test',
        description: 'Dynamic prompt',
        dynamic: true,
      ),
    );
    PromptRegistry.instance.captureDefault('dynamic_prompt', 'Runtime default');
    expect(
      PromptRegistry.instance.defaultTextFor('dynamic_prompt'),
      'Runtime default',
    );

    await PromptRegistry.instance.setOverride('dynamic_prompt', 'Custom');
    PromptRegistry.instance.resetForTesting();
    await PromptRegistry.instance.load();
    expect(PromptRegistry.instance.overrideFor('dynamic_prompt'), 'Custom');
  });

  test('blank override falls back to default', () async {
    await PromptRegistry.instance.setOverride('test_prompt', '  ');
    expect(PromptRegistry.instance.hasOverride('test_prompt'), isFalse);
  });

  test('default scheduled summary template substitutes all placeholders',
      () async {
    final resolved = PromptRegistry.instance.resolve(
      'scheduled_summary_user',
      scheduledSummaryUserTemplate,
      variables: {
        'ruleName': '每日总结',
        'rangeText': '2026-12-19 ~ 2026-12-20',
        'count': '3',
        'digest': '- 记录内容',
        'moodDigest': '开心 😊 ×2',
        'todoDigest': '待办：1/2',
      },
    );
    expect(resolved, contains('每日总结'));
    expect(resolved, contains('2026-12-19 ~ 2026-12-20'));
    expect(resolved, contains('共 3 条记录'));
    expect(resolved, contains('- 记录内容'));
    expect(resolved, contains('开心 😊 ×2'));
    expect(resolved, contains('待办：1/2'));
    expect(resolved, isNot(contains('{{')));
  });
}
