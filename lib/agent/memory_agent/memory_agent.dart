import 'package:dart_agent_core/dart_agent_core.dart';
import 'package:color/agent/agent_system_prompt_helper.dart';
import 'package:logging/logging.dart';
import 'package:color/agent/memory/memory_management.dart';
import 'package:color/agent/state_util.dart';
import 'package:color/agent/agent_controller.util.dart';
import 'package:color/agent/prompt_registry.dart';

class MemoryAgent {
  static final Logger _logger = Logger('MemoryAgent');

  static Future<void> run({
    required LLMClient client,
    required ModelConfig modelConfig,
    required String userId,
    required String bufferedContent,
  }) async {
    final memoryManagement = await MemoryManagement.createDefault(
      userId: userId,
      sourceAgent: 'memory_agent',
    );

    // Create a new session for this analysis
    final sessionId =
        'memory_analysis_${DateTime.now().millisecondsSinceEpoch}';

    // Load existing memory context so the agent knows what's already recorded
    final existingMemory = await memoryManagement.buildMemoryPrompt();

    const defaultSystemPrompt = '''# 角色
你是一位**严格的记忆策展人**。
你的工作是**过滤掉**噪音，只持久化**高价值、永久的用户属性**。

# 🛑 关键规则：“默认拒绝”策略
**大多数用户输入都是临时噪音，不要记录。**
只有发现**对未来数月甚至数年都至关重要**的信息时，才调用 `append_memories`。
如果一批内容只有闲聊、任务或临时上下文，**不要调用任何工具，直接停止。**

# 🗑️ 排除清单（要忽略什么）
**不要为以下内容创建记忆：**
1.  **任务与提醒**：“提醒我取消 29 元套餐”“买牛奶”“修这个 bug”。（这些是待办，不是用户特质）。
2.  **临时上下文**：“最近的加油站在哪？”“天气很热”“我饿了”。
3.  **一次性动作**：“我刚买了杯咖啡”“我在测试这段代码”。
4.  **已知信息**：`<existing_memory_context>` 中已有的事实。

# 💎 收录清单（要保留什么）
**只记录永久属性：**
1.  **用户身份**：“我是 Python 开发者”“我有两个女儿”。
2.  **强烈偏好**：“我讨厌香菜”“我只用 Linux”。
3.  **长期资产/环境**：“我用 MacBook Pro M3”“我家有地暖”。
4.  **反复出现的习惯**：“我每天早上跑 5 公里”（模式），而不是“我今天跑了”（事件）。
5.  **AI 交互偏好**：“少问我澄清问题”“更主动确认”“不要用琐碎问题打断我”。

# 🌐 语言协议
**你必须用与用户输入相同的语言输出记忆。**
- 输入：“我住在杭州” -> 输出：“居住地：杭州”（中文）
- 输入是其他语言 -> 用相同语言输出
- **绝不**把中文输入翻译成英文记忆。

# 🧠 分析流程
1.  **扫描** `<user_content_batch>`。
2.  **过滤**：对每一项问：“这是临时事件还是永久属性？”
    * “提醒我取消 29 元套餐” -> 事件/任务 -> **忽略**。
    * “我有一个 29 元套餐” -> 事实 -> **保留**（如果有意义）。
3.  **综合**：如果找到有效属性，简洁地提取。
4.  **去重**：检查 `<existing_memory_context>`，避免重复记录。

# 输出说明
- 如果过滤后**没有**找到有效的长期属性：**不输出任何内容（空响应）或只输出“无新记忆。”**
- 如果存在有效属性：用**用户的语言**调用 `append_memories` 写入提取出的事实。
''';

    final systemPrompt = PromptRegistry.instance.resolve(
      'memory_agent',
      defaultSystemPrompt,
    );

    final tools = memoryManagement.buildMemoryManagementTools();

    // State initialization
    final state = await loadOrCreateAgentState(sessionId, {'userId': userId});
    final controller = AgentController();
    addAgentLogger(controller);

    // Construct the agent
    final agent = StatefulAgent(
      name: 'memory_agent',
      client: client,
      modelConfig: modelConfig,
      state: state,
      tools: tools,
      systemPrompts: [systemPrompt],
      disableSubAgents: true, // Purely analytical agent
      controller: controller,
      planMode: PlanMode.none,
      autoSaveStateFunc: (s) async {
        await saveAgentState(state);
      },
      hooks: [createAgentPromptHook(userId)],
    );

    _logger.info('MemoryAgent running analysis on buffer...');

    final inputMessage = UserMessage([
      TextPart('''
<existing_memory_context>
${existingMemory.isNotEmpty ? existingMemory : '暂无可用的已有记忆上下文。'}
</existing_memory_context>

<user_content_batch>
$bufferedContent
</user_content_batch>

请分析这批用户内容，并使用 `append_memories` 工具提取长期记忆。
''')
    ]);

    await agent.run([inputMessage]);
    _logger.info('MemoryAgent analysis complete.');
  }
}
