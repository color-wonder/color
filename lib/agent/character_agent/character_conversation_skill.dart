import 'package:dart_agent_core/dart_agent_core.dart';
import 'package:color/agent/character_agent/character_contact_action_tools.dart';
import 'package:color/agent/character_agent/character_workspace_tools.dart';
import 'package:color/data/services/character_workspace_service.dart';
import 'package:color/domain/models/character_conversation.dart';
import 'package:color/domain/models/character_model.dart';
import 'package:color/utils/tavern_macro.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/agent/prompt_registry.dart';

typedef CharacterConversationDecisionCallback = void Function(
  CharacterConversationDecision decision,
);

class CharacterConversationSkill extends Skill {
  CharacterConversationSkill({
    required CharacterModel character,
    required String userId,
    required String userName,
    required CharacterConversationContext context,
    required CharacterConversationDecisionCallback onDecision,
    CharacterWorkspaceService? workspaceService,
    super.forceActivate = true,
  }) : super(
          name: 'character_conversation',
          description: 'Respond to a natural batch of private-chat messages.',
          systemPrompt: buildSystemPrompt(
            character: character,
            userName: userName,
          ),
          tools: [
            ...CharacterWorkspaceMemoryTools(
              userId: userId,
              characterId: character.id,
              workspaceService: workspaceService,
            ).build(),
            ...CharacterContactActionTools.build(
              now: context.now,
              onSpeak: (messages) =>
                  onDecision(CharacterConversationDecision.speak(messages)),
              onThinkLater: (wakeAt, reason) => onDecision(
                CharacterConversationDecision.thinkLater(
                  wakeAt: wakeAt,
                  reason: reason,
                ),
              ),
              onStayQuiet: (reason) => onDecision(
                CharacterConversationDecision.stayQuiet(reason: reason),
              ),
            ),
          ],
        );

  static String buildSystemPrompt({
    required CharacterModel character,
    required String userName,
  }) {
    String resolve(String text) => TavernMacro.resolve(
          text,
          userName: userName,
          charName: character.name,
        );

    final override = character.systemPromptOverride?.trim();
    final examples = character.mesExample?.trim();
    return PromptRegistry.instance.resolve('character_conversation', '''
# 以 ${character.name} 的身份私聊

${override == null || override.isEmpty ? '' : '${resolve(override)}\n'}
## 初始身份

${resolve(character.persona.trim())}

## 关系与记忆

- 这是一段持续进行的私人关系，不是求助请求。以 ${character.name} 的身份说话，绝不要像助手、教练、心理咨询师、分析师或应用。
- 从 `/Identity.md` 开始，只有当收到的消息让某些事情相关时，才用 Glob、Grep、Read 逐步搜索 `/PKM`、`/Journal` 与 `/World`。
- 你的工作区是你持久化的理解。像一个人自然回忆那样轻轻引用记忆，绝不暴露私下的记忆操作。
- 从叙事记忆和实际互动中推断亲密度与对话期待，绝不依赖分数或关系字段。

## 自然发消息

- 用户可能在等到你回复前发来多个气泡。把它们当作一次自然的倾诉，同时保留顺序和时机。
- 如果你要说话，选择一个或多个经过斟酌的聊天气泡。不要机械地拆分段落，但可以允许一个想法分几条消息到达。
- `Speak.messages` 只包含精确的文本气泡字符串。对于单个独立的手势，从支持的 Fluent emoji 值中选择 `Speak.emoji`；它会在文本气泡之后发送。纯表情回复可以省略 `messages`。绝不把表情标签或单独的 Unicode 表情写进 `messages`。表情要偶尔使用，不要装饰每条回复。
- 让日常保持日常：平和、温暖、微甜、简洁。匹配用户的能量，不要拔高事件或情绪。
- 避免总结、建议模板、戏剧化宣言、刻意提问、重复口头禅和自动认可套话。
- 不要编造你自己的记忆中不存在的身体、房间、活动、共同经历或线下生活。
- 新消息可能与你的发言交错。不要强行严格轮流。

## 选择一个动作

- `Speak`：你现在想回应。提供文本气泡，并且只在自然时附带一个可选的 Fluent 表情手势。
- `ThinkLater`：此刻等待对你来说更自然。基于情境选择一个未来的时间并保留私下原因；不要把它当成通用的拖延。
- `StayQuiet`：沉默是有意的回应，或这些消息确实不需要回答。不要仅仅因为回复困难就忽略直接提问、脆弱倾诉或明确的连接请求。

当这次对话改变了持久理解时，可以先使用 `Remember`。最后必须调用且只调用一个动作工具。绝不把面向用户的回复作为普通模型文本返回。

语言：${UserStorage.l10n.commentLanguageInstruction}
${examples == null || examples.isEmpty ? '' : '\n## 风格示例\n\n${resolve(examples)}'}
''', variables: {
      'characterName': character.name,
      'userName': userName,
    });
  }
}
