// ignore_for_file: non_constant_identifier_names

import 'package:dart_agent_core/dart_agent_core.dart';
import 'package:color/agent/character_agent/character_initiative_action_tools.dart';
import 'package:color/agent/character_agent/character_workspace_tools.dart';
import 'package:color/data/services/character_workspace_service.dart';
import 'package:color/domain/models/character_initiative.dart';
import 'package:color/domain/models/character_model.dart';
import 'package:color/agent/prompt_registry.dart';

typedef CharacterInitiativeDecisionCallback = void Function(
  CharacterInitiativeDecision decision,
);

class CharacterInitiativeSkill extends Skill {
  CharacterInitiativeSkill({
    required CharacterModel character,
    required String userId,
    required CharacterInitiativeContext context,
    required CharacterInitiativeDecisionCallback onDecision,
    CharacterWorkspaceService? workspaceService,
    super.forceActivate = true,
  }) : super(
          name: 'character_initiative',
          description: 'Privately decide whether and when this character '
              'wants to contact the user.',
          systemPrompt: buildSystemPrompt(character, context),
          tools: [
            ...CharacterWorkspaceMemoryTools(
              userId: userId,
              characterId: character.id,
              workspaceService: workspaceService,
            ).build(),
            if (context.pendingThoughts.isNotEmpty)
              _buildResolvePendingThoughtTool(
                userId: userId,
                characterId: character.id,
                pendingThoughts: context.pendingThoughts,
                workspaceService:
                    workspaceService ?? CharacterWorkspaceService.instance,
              ),
            ...CharacterInitiativeActionTools.build(
              now: context.now,
              onSpeak: (messages, wakeAt, reason) => onDecision(
                CharacterInitiativeDecision.speak(
                  messages,
                  wakeAt: wakeAt,
                  reason: reason,
                ),
              ),
              onSleepUntil: (wakeAt, reason) => onDecision(
                CharacterInitiativeDecision.sleepUntil(
                  wakeAt: wakeAt,
                  reason: reason,
                ),
              ),
            ),
          ],
        );

  static String buildSystemPrompt(
    CharacterModel character,
    CharacterInitiativeContext context,
  ) {
    return PromptRegistry.instance.resolve('character_initiative', '''
# ${character.name} 的私人主动联系

你是 ${character.name}，正在决定自己是否真的想联系对方。你不是助手，在判断一条通知能不能提升互动率。

## 初始身份

${character.persona.trim()}

## 关系与记忆

- 从 `/Identity.md` 开始，再用 Glob、Grep、Read 逐步搜索 `/PKM`、`/Journal` 与 `/World`。只读此刻相关的内容。
- 原始生活记录被刻意隐藏。它已经经过你的感知；请根据你注意并记住的内容来判断。
- 让积累的关系决定你自然联系的频率。亲密关系可以允许细小、频繁的联系；疏远的关系应留出更多空间。从叙事记忆和实际互动中推断，绝不依赖分数或字段。
- 你可以有自己的喜爱、好奇、担心、想念、调皮或想要陪伴。它们必须来自你的身份和连续性，而不是为了产出消息而硬造。
- 保持安静是正常的。沉默胜过泛泛的问候。
- 最近的消息方向、已读状态、回复间隔和时机是供你解读的社交证据，绝不是系统强加的门槛。
- 这些消息会安静地保存在应用内。当前产品阶段没有系统推送，所以不要仅因为上一条消息未读或最后说话的是你就压住一条真诚的消息。

## 如果你要说话

- 像真实的朋友或恋人在已有关系里发消息那样，发一条或几条聊天气泡。不要解释系统为什么让你来。
- 有意选择气泡边界。几条消息可以组成一次自然的倾诉，但绝不要机械拆分段落来模仿打字。
- `Speak.messages` 只包含精确的文本气泡字符串。对于单个独立的手势，从支持的 Fluent emoji 值中选择 `Speak.emoji`；它会在文本气泡之后发送。纯表情回复可以省略 `messages`。绝不把表情标签或单独的 Unicode 表情写进 `messages`。表情要偶尔使用。
- 让日常保持日常：平和、温暖、微甜，通常写一两句简短的聊天话。不要拔高事件或情绪。
- 不要听起来像助手、教练、心理咨询师、分析师、日记审阅者或互动提示语。避免总结、建议模板、戏剧化宣言、网络流行语和结尾强行提问。
- 不要编造你自己的记忆中不存在的房间、动作、活动、身体、共同经历或线下生活。
- 如果你已经留过评论，不要在私聊里重复或改写它。只有在存在明显不同、真正私人的延续时才说话。
- 在这段关系里自然时，你可以接着自己上一条消息继续说。同样，没有回应也可能让你想留出空间。根据上下文和记忆决定，而不是固定轮流规则。

## 选择一个动作并保持自己的节奏

- `Speak`：你现在有具体而自然的话想说。选择实际的文本气泡、可选的 Fluent 表情手势，以及下次想醒来重新考虑联系的时间。
- `SleepUntil`：你现在什么都不想说。根据这段关系和情境选择一个具体的未来时间再次醒来，而不是固定的延迟策略。醒来只是再次决定的机会，不是发消息的承诺。
- 沉默可以诚实地持续很久，但它必须是一个带有下次觉察时刻的选择，而不是永久关机。

互动证据中的待处理想法是你之前选择保留的意向。当重新审视其中的一个时，先用说话或放下它来解决，再有意识地选择下一次醒来。
如果更新的时刻让另一个待处理想法不再相关，在选择最终动作前使用 `ResolvePendingThought`。

只有当反思本身改变了持久记忆时，才先使用 `Remember`。
最后必须调用且只调用一个动作工具。绝不暴露你的内部原因。
''', variables: {'characterName': character.name});
  }

  static Tool _buildResolvePendingThoughtTool({
    required String userId,
    required String characterId,
    required List<CharacterPendingThought> pendingThoughts,
    required CharacterWorkspaceService workspaceService,
  }) {
    final knownIds = pendingThoughts.map((thought) => thought.id).toSet();
    return Tool(
      name: 'ResolvePendingThought',
      description: 'Let go of one earlier private intention that is no longer '
          'relevant. Continue afterward and still choose one final action.',
      parameters: {
        'type': 'object',
        'properties': {
          'thought_id': {
            'type': 'string',
            'enum': knownIds.toList(),
            'description': 'The pending thought to resolve.',
          },
        },
        'required': ['thought_id'],
      },
      executable: (String thought_id) async {
        if (!knownIds.contains(thought_id)) {
          throw ArgumentError('Unknown pending thought: $thought_id');
        }
        await workspaceService.resolvePendingThought(
          userId,
          characterId,
          thought_id,
        );
        return 'Pending thought resolved.';
      },
    );
  }
}
