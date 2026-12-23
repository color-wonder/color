import 'package:dart_agent_core/dart_agent_core.dart';
import 'package:color/agent/agent_controller.util.dart';
import 'package:color/agent/agent_system_prompt_helper.dart';
import 'package:color/agent/built_in_tools/file_tools.dart';
import 'package:color/agent/built_in_tools/search_event_logs_tool.dart';
import 'package:color/agent/common_tools.dart';
import 'package:color/agent/flutter_js_runtime.dart';
import 'package:color/agent/color_skill_host_agent/prompts.dart';
import 'package:color/agent/prompt_registry.dart';
import 'package:color/agent/security/file_permission_manager.dart';
import 'package:color/agent/state_util.dart';
import 'package:logging/logging.dart';
import 'package:color/utils/logger.dart';

/// A full-featured skill-host agent that reuses the SuperAgent system prompt.
/// Supports file-based skills (SKILL.md + RunJavaScript) and file operations.
/// Does NOT include memory management tools.
class ColorSkillHostAgent {
  static final Logger _logger = getLogger('ColorSkillHostAgent');

  static Future<StatefulAgent> createAgent({
    required LLMClient client,
    required ModelConfig modelConfig,
    required String userId,
    required String name,
    required AgentState state,
    required String skillDirectoryPath,
    required String workingDirectory,
    AgentController? controller,
    bool disableSubAgents = true,
    String? additionalSystemPrompt,
  }) async {
    controller = controller ?? AgentController();
    addAgentLogger(controller);
    addAgentActivityCollector(controller);

    final permissionManager = FilePermissionManager(userId, [
      PermissionRule(rootPath: workingDirectory, access: FileAccessType.write),
    ]);

    final fileToolFactory = FileToolFactory(
      permissionManager: permissionManager,
      workingDirectory: workingDirectory,
    );

    final tools = [
      fileToolFactory.buildLSTool(),
      fileToolFactory.buildGlobTool(),
      fileToolFactory.buildGrepTool(),
      fileToolFactory.buildReadTool(),
      fileToolFactory.buildBatchReadTool(),
      fileToolFactory.buildWriteTool(),
      fileToolFactory.buildMoveTool(),
      fileToolFactory.buildRemoveTool(),
      fileToolFactory.buildEditTool(),
      buildSearchEventLogsTool(),
      getCurrentTimeTool,
    ];

    final systemPrompts = <String>[
      PromptRegistry.instance.resolve(
        'color_skill_host_agent',
        colorSkillHostAgentSystemPrompt,
      ),
    ];
    if (additionalSystemPrompt != null) {
      systemPrompts.add(additionalSystemPrompt);
    }

    final agent = StatefulAgent(
      name: name,
      client: client,
      modelConfig: modelConfig,
      state: state,
      tools: tools,
      skillDirectoryPaths: [skillDirectoryPath],
      javaScriptRuntime: FlutterJavaScriptRuntime(),
      skills: null,
      systemPrompts: systemPrompts,
      disableSubAgents: disableSubAgents,
      controller: controller,
      withGeneralPrinciples: true,
      planMode: PlanMode.auto,
      autoSaveStateFunc: (state) async {
        await saveAgentState(state);
      },
      hooks: [
        createAgentPromptHookWithWorkingDirectory(userId, workingDirectory),
      ],
    );

    _logger.info(
        'ColorSkillHostAgent created, userId: $userId, sessionId: ${state.sessionId}');
    return agent;
  }
}
