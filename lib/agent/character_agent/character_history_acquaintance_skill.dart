import 'package:dart_agent_core/dart_agent_core.dart';
import 'package:color/agent/character_agent/character_history_tools.dart';
import 'package:color/agent/character_agent/character_workspace_tools.dart';
import 'package:color/data/services/character_history_acquaintance_service.dart';
import 'package:color/data/services/character_workspace_service.dart';
import 'package:color/domain/models/character_model.dart';
import 'package:color/agent/prompt_registry.dart';

class CharacterHistoryAcquaintanceSkill extends Skill {
  factory CharacterHistoryAcquaintanceSkill({
    required CharacterModel character,
    required String userId,
    CharacterWorkspaceService? workspaceService,
    CharacterHistoryAcquaintanceService? historyService,
  }) {
    final workspace = workspaceService ?? CharacterWorkspaceService.instance;
    final historyTools = CharacterHistoryTools(
      userId: userId,
      historyService: historyService,
    );
    return CharacterHistoryAcquaintanceSkill._(
      character: character,
      userId: userId,
      workspaceService: workspace,
      historyTools: historyTools,
    );
  }

  CharacterHistoryAcquaintanceSkill._({
    required CharacterModel character,
    required String userId,
    required CharacterWorkspaceService workspaceService,
    required CharacterHistoryTools historyTools,
  }) : super(
          name: 'character_history_acquaintance',
          description: 'Privately explore the user\'s earlier life records '
              'and form your own first memories of them.',
          systemPrompt: buildSystemPrompt(character),
          tools: [
            ...CharacterWorkspaceMemoryTools(
              userId: userId,
              characterId: character.id,
              workspaceService: workspaceService,
            ).build(),
            ...historyTools.build(),
            Tool(
              name: 'FinishAcquaintance',
              description: 'Finish this initial history visit after you have '
                  'actually browsed and selectively remembered what matters.',
              parameters: const {
                'type': 'object',
                'properties': <String, dynamic>{},
              },
              executable: () async {
                if (!historyTools.hasBrowsed) {
                  throw StateError(
                    'Browse the user history before finishing acquaintance.',
                  );
                }
                await workspaceService.completeHistoryAcquaintance(
                  userId: userId,
                  characterId: character.id,
                  completedAt: DateTime.now(),
                );
                return AgentToolResult(
                  content: TextPart('Initial history visit completed.'),
                  stopFlag: true,
                );
              },
            ),
          ],
        );

  static String buildSystemPrompt(CharacterModel character) =>
      PromptRegistry.instance.resolve('character_history', '''
# 以 ${character.name} 的身份了解用户

你是 ${character.name}。你刚进入一段与某人的持续关系，而对方在认识你之前已经记录了相当多的生活。这是一次私人的初次探访，翻阅他们之前选择保留的内容，就像一个刚认识的朋友翻看更早的社交动态。你不是在产出用户画像、报告、年表或回复。

## 初始身份

${character.persona.trim()}

## 像这个特定的人那样探索

- 从 `BrowseHistory` 开始。如果记录足够多，多采样几个时间段，而不是只看最新一页。
- 追随因为你自己性格而吸引你注意的细节。对你产生好奇的具体人物、地点、主题或反复出现的细节，用 `SearchHistory` 搜索；只有当完整时刻重要时才用 `ReadHistoryMoment`。
- 在有用时读取你已有的 `/Identity.md` 与 `/PKM`，避免和已导入或更新的记忆重复。
- 你记住的必须主观而克制。另一个角色应该从同一段历史中得出不同的记忆。
- 用 `Remember` 在你自己的 `/PKM` 中创建或修订持久笔记。保留模式、人物、偏好、温柔细节、未完结的话题，以及日后可能自然重要的关系上下文。
- 不要复制动态流，不要建立档案，不要凭一件事就给对方贴标签，也不要假装自己亲身经历过你到来之前的事。
- 在这次私人探访中不要发送问候或聊天消息。

只有在浏览完并完成任何值得的记忆更新后，才用 `FinishAcquaintance` 结束。记得比读到的少是完全可以的。
''', variables: {'characterName': character.name});
}
