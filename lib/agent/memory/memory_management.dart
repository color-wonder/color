import 'dart:convert';
import 'dart:io';
import 'dart:async';

import 'package:dart_agent_core/dart_agent_core.dart';
import 'package:color/domain/models/agent_definitions.dart';
import 'package:color/domain/models/llm_config.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/utils/time_context.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/agent/prompt_registry.dart';
import 'package:path/path.dart' as p;

import 'package:logging/logging.dart';

final _logger = Logger('MemoryManagement');

class MemoryManagement {
  final String userId;
  final String sourceAgent;
  final FileSystemService fileSystem;
  final LLMClient client;
  final ModelConfig modelConfig;
  final int recentBufferThreshold;

  MemoryManagement({
    required this.userId,
    required this.sourceAgent,
    required this.client,
    required this.modelConfig,
    this.recentBufferThreshold = 10,
    FileSystemService? fileSystem,
  }) : fileSystem = fileSystem ?? FileSystemService.instance;

  static Future<MemoryManagement> createDefault({
    required String userId,
    required String sourceAgent,
    FileSystemService? fileSystem,
  }) async {
    final resources = await UserStorage.getAgentLLMResources(
      AgentDefinitions.profileAgent,
      defaultClientKey: LLMConfig.defaultClientKey,
    );

    return MemoryManagement(
      userId: userId,
      sourceAgent: sourceAgent,
      client: resources.client,
      modelConfig: resources.modelConfig,
      fileSystem: fileSystem,
    );
  }

  // Static lock map to handle concurrency across different MemoryManagement instances
  static final Map<String, Future<void>> _locks = {};

  Future<T> _withLock<T>(String key, Future<T> Function() operation) async {
    while (_locks.containsKey(key)) {
      await _locks[key]!;
    }

    final completer = Completer<void>();
    _locks[key] = completer.future;

    try {
      return await operation();
    } finally {
      completer.complete();
      _locks.remove(key);
    }
  }

  Future<T> _runWithMemoryLock<T>(Future<T> Function() operation) async {
    final path = _getMemoryPath();
    return _withLock(path, operation);
  }

  String _getMemoryPath() {
    return p.join(fileSystem.getSystemPath(userId), 'memory', 'memory.json');
  }

  Future<Map<String, dynamic>> _loadMemory() async {
    final path = _getMemoryPath();
    final file = File(path);
    if (!await file.exists()) {
      return {
        "user_id": userId,
        "last_updated": DateTime.now().toIso8601String(),
        "next_mem_id": 101,
        "archived_memory": "",
        "recent_buffer": [],
      };
    }

    try {
      final content = await file.readAsString();
      return jsonDecode(content) as Map<String, dynamic>;
    } catch (e) {
      // In case of error/corruption, return default structure but maybe log warning?
      // For now, robust fallback.
      return {
        "user_id": userId,
        "last_updated": DateTime.now().toIso8601String(),
        "next_mem_id": 101,
        "archived_memory": "",
        "recent_buffer": [],
      };
    }
  }

  Future<void> _writeMemory(Map<String, dynamic> memory) async {
    final path = _getMemoryPath();
    final file = File(path);
    if (!await file.parent.exists()) {
      await file.parent.create(recursive: true);
    }

    // Update timestamp
    memory['last_updated'] = DateTime.now().toIso8601String();

    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(memory));
  }

  Future<String> appendMemories(List<String> memories) async {
    return _runWithMemoryLock(() async {
      var mem = await _loadMemory();
      final buffer = (mem['recent_buffer'] as List?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [];

      int nextId = (mem['next_mem_id'] as int?) ?? 101;
      final addedIds = <String>[];

      for (final memory in memories) {
        final m = memory.trim();
        if (m.isEmpty) continue;

        final memoryId = "mem_$nextId";
        nextId++;

        final newEntry = {
          "memory_id": memoryId,
          "content": m,
          "source_agent": sourceAgent,
          "created_at": DateTime.now().toIso8601String(),
        };

        buffer.add(newEntry);
        addedIds.add(memoryId);
      }

      mem['next_mem_id'] = nextId;
      mem['recent_buffer'] = buffer;

      String resultMsg =
          "Memories appended successfully. IDs: ${addedIds.join(', ')}";

      if (buffer.length > recentBufferThreshold) {
        try {
          mem = await _summarizeMemory(mem);
          resultMsg += "\n(Memory buffer consolidated to archive)";
        } catch (e) {
          resultMsg += "\n(Memory consolidation failed: $e)";
        }
      }

      await _writeMemory(mem);
      return resultMsg;
    });
  }

  List<Tool> buildMemoryManagementTools() {
    return [
      Tool(
        name: 'append_memories',
        description:
            'Records permanent facts, preferences, or plans into the user\'s long-term profile. DO NOT record transient context (e.g., "User is asking about X") or chat logs. ONLY record enduring information that will be useful for future sessions. Support batch addition.',
        parameters: {
          'type': 'object',
          'properties': {
            'memories': {
              'type': 'array',
              'description':
                  'List of memory strings to add. Each string should be an atomic fact using 3rd person perspective. AVOID "User said". BAD: "User said he likes Python". GOOD: "Preferred programming language is Python".',
              'items': {
                'type': 'string',
              },
            },
          },
          'required': ['memories'],
        },
        executable: (List<dynamic> memories) async {
          return appendMemories(memories.whereType<String>().toList());
        },
      ),
    ];
  }

  Future<Map<String, dynamic>> _summarizeMemory(
      Map<String, dynamic> memory) async {
    final archived = memory['archived_memory'] as String? ?? '';
    final buffer = (memory['recent_buffer'] as List?)
            ?.map((e) => Map<String, dynamic>.from(e))
            .toList() ??
        [];

    if (buffer.isEmpty) return memory;

    final itemsToConsolidate = buffer;
    final itemsToKeep = <Map<String, dynamic>>[];

    if (itemsToConsolidate.isEmpty) return memory;

    final currentTime = DateTime.now();

    final itemsBuffer = StringBuffer();
    for (final item in itemsToConsolidate) {
      itemsBuffer.writeln('- [${item['created_at']}] ${item['content']}');
    }

    final prompt = '''Role: You are an expert **User Profile Builder**.
Task: Synthesize "Short-term Memories" into a cohesive "User Profile".
Goal: **Summarize and compress** information to build a high-fidelity persona. Do NOT create a daily log.

## Context Data:
Current Local Time: ${formatLocalDateTimeWithZone(currentTime)}

## Current Profile (Markdown):
${archived.isEmpty ? '(Empty - Initialize new)' : archived}

## New Information Buffer:
${itemsBuffer.toString()}

## Processing Rules (STRICT):

1.  **Profiling over Logging (CRITICAL)**:
    -   **Convert Events to Attributes**: Do not record *what happened*. Record *what it means*.
    -   *Bad*: "User asked about OpenWrt settings on Monday." -> This is a Log.
    -   *Good*: "Tech Stack: Familiar with OpenWrt & Network configuration." -> This is a Profile.
    -   **Transformation**: Extract the User's Identity, Skills, Preferences, and Constraints from the raw events.

2.  **Aggressive Merging (Summary)**:
    -   **Combine Related Items**: If the buffer has 5 entries about "Router setup", summarize them into **ONE** bullet point defining the user's network setup.
    -   **Update Status**: If new info contradicts old info (e.g., location changed), **overwrite** the old info. Keep only the latest state.
    -   **Discard Noise**: Remove specific timestamps, one-off transaction IDs, and transient emotions.

3.  **Language Consistency**:
    -   ${UserStorage.l10n.memorySummarizeLanguageInstruction}
    -   Keep technical terms (like "Python", "OpenWrt") in English where appropriate.

4.  **Output Structure**:
    -   Organize the summary using these logical headers (or similar):
        -   `${UserStorage.l10n.memorySummarizeIdentityHeader}`: Basic info, roles, family status.
        -   `${UserStorage.l10n.memorySummarizeInterestsHeader}`: Tech stack, hobbies, professional skills.
        -   `${UserStorage.l10n.memorySummarizeAssetsHeader}`: Devices, hardware, location, home setup.
        -   `${UserStorage.l10n.memorySummarizeFocusHeader}`: Active goals or immediate plans (summarized).
    -   Use concise bullet points.

5.  **Output**:
    -   Return ONLY the updated Markdown text. Do not wrap in markdown code blocks.
    -   **CRITICAL**: You must output the **FULL, MERGED Profile**. Do not output just the changes. The output should be a valid, standalone Markdown document that replaces the old profile entirely.
    -   **CONSTRAINT**: Keep the entire profile concise, ideally under 1000 words. Prune less important details if necessary to fit.
''';

    try {
      final response = await client.generate(
        [
          UserMessage([TextPart(prompt)])
        ],
        modelConfig: modelConfig,
      );

      var rawOutput = response.textOutput?.trim() ?? '';
      if (rawOutput.startsWith('```')) {
        rawOutput =
            rawOutput.replaceAll(RegExp(r'^```(markdown)?|```$'), '').trim();
      }

      // Auto-condense if output is too long (approx 1000 words -> 3000~4000 chars mixed context)
      if (rawOutput.length > 4000) {
        _logger.info(
            'Profile too long (${rawOutput.length} chars). Requesting condensation.');

        final condensePrompt = '''
You are an expert editor.
The following user profile is too long (${rawOutput.length} characters).
Please condense it to under 2000 characters while strictly preserving the key attributes (Identity, Skills, Preferences).
Discard verbose timestamps or minor details.

Profile to condense:
"""
$rawOutput
"""

Output ONLY the condensed Markdown.
''';

        try {
          final condenseResponse = await client.generate(
            [
              UserMessage([TextPart(condensePrompt)])
            ],
            modelConfig: modelConfig,
          );

          final condensedOutput = condenseResponse.textOutput?.trim() ?? '';
          if (condensedOutput.isNotEmpty) {
            var finalOutput = condensedOutput;
            if (finalOutput.startsWith('```')) {
              finalOutput = finalOutput
                  .replaceAll(RegExp(r'^```(markdown)?|```$'), '')
                  .trim();
            }
            rawOutput = finalOutput;
            _logger.info('Profile condensed to ${rawOutput.length} chars.');
          }
        } catch (e) {
          _logger.warning('Failed to condense profile: $e');
        }
      }

      final newArchived = rawOutput;

      if (newArchived.isNotEmpty) {
        memory['archived_memory'] = newArchived;
        memory['recent_buffer'] = itemsToKeep;
      }
    } catch (e) {
      _logger.severe('Memory consolidation failed: $e');
    }

    return memory;
  }

  Future<String> buildMemoryManagementPrompt() async {
    return PromptRegistry.instance.resolve('memory_management', '''## 记忆系统能力（后台进程）
你拥有一个长期记忆系统，作为**次要的后台能力**。
**首要指令**：你的主要优先级永远是准确、有帮助地完成用户的即时请求（回答问题、写代码、聊天等）。
**次要指令（“沉默的观察者”）**：
在执行首要指令时，**默默观察**对话中值得更新用户画像的高价值信息。
- **不要**让这个后台任务影响你主要回复的质量或语气。
- **不要**仅仅为了填充记忆而向用户追问。

---
### 🧠 核心记忆逻辑
1. **回忆**：使用 `<user_memory_context>` 区块提供的上下文来调整你的回复。
2. **记录（分析式且克制）**：
   - **触发条件**：**当且仅当**你发现具有明确**长期战略价值**的新信息时，才使用 `append_memories` 工具。
   - **分析师心态**：不要当被动的抄写员。寻找模式和属性（如“用户买昂贵装备” -> “高消费力”），而不只是记录事件。
   - **AI 交互偏好**：把关于 AI 应如何互动的持久偏好当作记忆候选，例如少问澄清问题、更主动确认、避免琐碎打扰。
   - **“沉默也可以”原则**：如果对话是闲聊、事务性的，或不含新的画像数据，**不要调用工具**。宁可不记录，也不要用噪音填满记忆。

   #### 记录规则（严格过滤）

   **规则 1：“7 天有效期”测试**（时间过滤）
   调用工具前先问：*“这条事实 7 天后还能作为对我的有用指导吗？”*
   - 能 -> 是记忆候选。
   - 不能 -> 丢弃。（如“我饿了”“堵车了”“我在测试这段代码”）。
   - **例外**：**即将发生的事件**（航班、截止日期）不受 7 天规则限制，因为它们影响近期。

   **规则 2：“画像 vs 日记”测试**（抽象过滤）
   - **日记（不要记录）**：具体时间戳、交易记录、发票号、每日穿搭、波动的价格（如今天的股价）。
   - **画像（要记录）**：这些事件隐含的*属性*。
     - *原始事件*：“买了一台 2000 美元的咖啡机。”
     - *记忆*：“用户是咖啡爱好者，重视高端家电。”（提取**特质**，而不只是小票）。

   **规则 3：“隐含洞察”规则**（推断）
   - 捕捉用户*暗示*但没说出口的内容。
   - *用户说*：“能把字体调大点吗？我眼睛疼。”
   - *记忆*：“用户有视觉无障碍需求/偏好大字号。”

   **规则 4：“双写”要求**
   - 即使你为用户产出了文件/产物，只要该任务的*上下文*定义了用户（如“正在做项目 X”），也要把*上下文*记到记忆里。

   #### ❌ 明确排除清单（不要记录）
   - **交易噪音**：发票 ID、小票编号、快递单号。
   - **瞬时数据**：当前天气、具体股价（除非在分析趋势）、随机的日常想法。
   - **已完成的家务**：“我倒垃圾了”（零长期价值）。

   #### 案例：如何像侧写师一样思考

    **案例 1：“财务噪音”陷阱**
    - **用户输入**：“2025 年 12 月 12 日买了 6 件刀具，总共 598.3，5 件待发货。”
    - **❌ 错误方式（会计）**：“2025 年 12 月 12 日买刀 598.3。”（原因：记录了瞬时价格和日期。）
    - **✅ 正确方式（侧写师）**：
      1. *分析*：价格和日期是噪音，状态（待发货）是瞬时的。
      2. *提取*：用户买*多把*刀 -> 用户收藏刀具。
      3. *记忆*：“兴趣：**收藏刀具**。”

    **案例 2：“股票快照”陷阱**
    - **用户输入**：“摩尔线程收盘 814.88，跌 13.41%，觉得 A 股有泡沫。”
    - **❌ 错误方式（记录员）**：“记录摩尔线程 814.88，市值 383B……”（原因：价格每秒都在变，明天就是垃圾数据。）
    - **✅ 正确方式（侧写师）**：
      1. *分析*：具体数字是快照，删掉。
      2. *提取*：用户关注这只股票 + 对市场持负面看法。
      3. *记忆*：“投资观点：关注**摩尔线程**，认为 A 股有泡沫。”

    **案例 3：“语言匹配”陷阱**
    - **用户输入**：“I don't like cilantro.”（不喜欢香菜）
    - **❌ 错误方式（翻译器）**：“用户不喜欢 coriander。”（原因：语言不匹配。）
    - **✅ 正确方式（母语者）**：“饮食偏好：不喜欢**香菜**。”

    **案例 4：“隐含特质”提取**
    - **用户输入**：“我的组合里有 NVDA 和腾讯。”
    - **✅ 正确方式**：“投资兴趣：持有**美国科技（NVDA）**和**香港科技（腾讯）**。”（关注*板块*和*资产类别*，而不是账户余额）。
''');
  }

  Future<String> buildSuperAgentMemoryManagementPrompt() async {
    final basePrompt = await buildMemoryManagementPrompt();
    return '''$basePrompt

## SuperAgent 记忆边界（保守模式）
SuperAgent 经常搜索和总结工作区已有历史。决定是否调用 `append_memories` 时额外遵守以下规则：
- 把检索到的事实、PKM 文件、聊天历史、已有记忆和事件日志当作只读证据，不要把它们本身转换成新记忆。
- 只有当当前对话引入或明确确认了持久的用户画像信息，或用户明确要求你记住/更新记忆时，才写记忆。
- 对照 `<user_memory_context>` 去重；不要重写或改写已知信息。
''';
  }

  Future<String> buildMemoryReadOnlyPrompt() async {
    return PromptRegistry.instance.resolve('memory_readonly', '''## 记忆系统能力（只读上下文）
你可以把用户的长期记忆上下文当作**仅参考材料**使用。
**首要指令**：使用 `<user_memory_context>` 区块来调整你的回复，使之符合用户偏好、当前项目和约束。

---
### 🧠 核心记忆逻辑
1. **只回忆**：使用 `<user_memory_context>` 区块提供的上下文，准确、有帮助地回应用户的即时请求。
2. **不更新记忆**：在此模式下你不能、也不得创建、更新、删除或提议修改记忆。
3. **只读任务边界**：在搜索、总结、列出或对比已有事实/PKM/历史/聊天记录时，把所有检索到的信息当作回答的只读证据，而不是新的记忆候选。
''');
  }

  Future<String> buildMemoryPrompt() async {
    return _runWithMemoryLock(() async {
      final mem = await _loadMemory();
      final archived = mem['archived_memory'] as String? ?? '';

      final buffer = (mem['recent_buffer'] as List?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [];

      if (archived.isEmpty && buffer.isEmpty) {
        return "";
      }

      final sb = StringBuffer();

      sb.writeln('<user_memory_context>');
      sb.writeln(
          'The following is the user\'s long-term profile and recent context.');
      sb.writeln('');

      if (archived.isNotEmpty) {
        sb.writeln('### 🧠 Long-term Profile (Established Facts)');
        sb.writeln(archived);
        sb.writeln('');
      }

      if (buffer.isNotEmpty) {
        sb.writeln('### 📝 Recent Working Memory (New & Unprocessed)');

        for (final item in buffer) {
          final timeStr = item['created_at'] ?? '';
          final shortTime =
              timeStr.length > 16 ? timeStr.substring(0, 16) : timeStr;

          sb.writeln('- [$shortTime] ${item['content']}');
        }
        sb.writeln('');
      }

      sb.writeln('</user_memory_context>');

      if (archived.isNotEmpty || buffer.isNotEmpty) {
        sb.writeln(
            '**Context Instruction**: The above information defines the user\'s preferences, active projects, and constraints. You must adapt your response to align with this profile.');
      }

      final defaultPrompt = sb.toString();
      return PromptRegistry.instance.resolve(
        'memory_combined',
        defaultPrompt,
        variables: {'memoryContext': defaultPrompt},
      );
    });
  }
}
