import 'package:color/agent/prompt_registry.dart';
import 'package:color/agent/prompts.dart';
import 'package:color/agent/super_agent/prompts.dart';
import 'package:color/agent/color_skill_host_agent/prompts.dart';
import 'package:color/agent/pure_skill_host_agent/pure_skill_host_agent.dart';
import 'package:color/agent/comment_agent/prompts.dart';
import 'package:color/agent/super_agent/subagent/super_agent_child.dart';

const String quickNotePolishPrompt =
    '''你是一个中文写作润色助手。请把用户输入的随手记改写得更通顺、清晰、自然，修正语病、错字和标点，但必须保留原意、事实、语气和语言；不要添加原文没有的信息，不要解释过程，只输出润色后的正文。''';

const String scheduledSummarySystemPrompt = '你是 C.O.L.O.R. 的记录总结助手。你只总结用户提供的记录，'
    '不编造事实，不输出无关内容。';

const String scheduledSummaryUserTemplate = '''请为「{{ruleName}}」生成一份总结。
时间范围：{{rangeText}}（共 {{count}} 条记录）。

用户记录如下：
{{digest}}

情绪日记摘要（可能为空）：
{{moodDigest}}

待办与目标进展（可能为空）：
{{todoDigest}}

要求：
1. 只基于上面的记录、情绪日记摘要与待办/目标进展总结，不要编造没有出现的事实。
2. 先用一两句话总览这段时间，再用分点梳理重要事项、进展、待办或反复出现的主题。
3. 如果情绪日记或待办/目标有数据，用一两句话点出情绪状态与目标推进情况；没有数据就跳过，不要硬写。
4. 最后给出一小段下一步建议；如果记录很少，就简短一些。
5. 直接输出总结正文（可用简单 Markdown 标题和列表），不要输出代码块，不要输出“总结”之类的包装语。''';

void registerBuiltInPrompts() {
  final registry = PromptRegistry.instance;
  registry.register(
    const PromptDescriptor(
      id: 'quick_note_polish',
      title: '随手记 AI 润色',
      category: '内容整理',
      description: '对随手记文字进行润色，保留原意与语言。',
      defaultText: quickNotePolishPrompt,
    ),
  );
  registry.register(
    const PromptDescriptor(
      id: 'scheduled_summary_system',
      title: '定时总结 · 系统提示词',
      category: '总结与润色',
      description: '定义总结助手的角色与总体约束。',
      defaultText: scheduledSummarySystemPrompt,
    ),
  );
  registry.register(
    const PromptDescriptor(
      id: 'scheduled_summary_user',
      title: '定时总结 · 用户提示词',
      category: '总结与润色',
      description:
          '定义总结的结构与风格。可用占位符：{{ruleName}}、{{rangeText}}、{{count}}、{{digest}}、{{moodDigest}}、{{todoDigest}}。',
      defaultText: scheduledSummaryUserTemplate,
      dynamic: true,
    ),
  );
  registry.register(
    PromptDescriptor(
      id: 'timeline_card_skill',
      title: '卡片整理与模板选择',
      category: '内容整理',
      description:
          '把原始记录整理成时间线卡片时的提示词。可用占位符：{{templatesSection}}、{{instruction}}。',
      defaultText: Prompts.timelineCardSkillSystemPrompt(
        '{{templatesSection}}',
        '{{instruction}}',
      ),
      dynamic: true,
    ),
  );
  registry.register(
    PromptDescriptor(
      id: 'pkm_skill',
      title: 'PKM / 知识库整理',
      category: '内容整理',
      description:
          '把记录整理到 P.A.R.A. 知识库的提示词。可用占位符：{{workingDirectory}}、{{pkmPARAStructureExample}}、{{fileLanguageInstruction}}、{{insightLanguageInstruction}}。',
      defaultText: Prompts.pkmSkillSystemPrompt(
        '{{workingDirectory}}',
        '{{pkmPARAStructureExample}}',
        '{{fileLanguageInstruction}}',
        '{{insightLanguageInstruction}}',
      ),
      dynamic: true,
    ),
  );
  registry.register(
    PromptDescriptor(
      id: 'comment_skill',
      title: '角色评论',
      category: '角色对话',
      description: '生成角色点评时的提示词。可用占位符：{{identity}}、{{instruction}}。',
      defaultText: Prompts.commentSkillSystemPrompt(
        '{{identity}}',
        '{{instruction}}',
      ),
      dynamic: true,
    ),
  );
  registry.register(
    PromptDescriptor(
      id: 'knowledge_insight',
      title: '知识洞察',
      category: '内容整理',
      description: '生成知识库洞察时的提示词。可用占位符：{{instruction}}。',
      defaultText: Prompts.knowledgeInsightSkillPrompt('{{instruction}}'),
      dynamic: true,
    ),
  );
  registry.register(
    PromptDescriptor(
      id: 'asset_analysis',
      title: '图片/附件分析',
      category: '内容整理',
      description: '分析图片或附件时的提示词。可用占位符：{{instruction}}。',
      defaultText: Prompts.assetAnalysisPrompt('{{instruction}}'),
      dynamic: true,
    ),
  );
  registry.register(
    const PromptDescriptor(
      id: 'super_agent',
      title: 'Super Agent 主提示词',
      category: 'AI 对话与记忆',
      description: 'AI 标签页与主对话的系统提示词。',
      defaultText: superAgentSystemPrompt,
    ),
  );
  registry.register(
    PromptDescriptor(
      id: 'super_agent_child',
      title: 'Super Agent 子代理',
      category: 'AI 对话与记忆',
      description: '子代理执行单项任务时使用的基础提示词。',
      defaultText: buildChildBasePrompt(),
    ),
  );
  registry.register(
    const PromptDescriptor(
      id: 'color_skill_host_agent',
      title: '技能宿主代理',
      category: 'AI 对话与记忆',
      description: '技能宿主代理系统提示词。',
      defaultText: colorSkillHostAgentSystemPrompt,
    ),
  );
  registry.register(
    const PromptDescriptor(
      id: 'pure_skill_host_agent',
      title: '纯技能宿主代理',
      category: 'AI 对话与记忆',
      description: '纯技能宿主代理系统提示词。',
      defaultText: pureSkillHostAgentSystemPrompt,
    ),
  );
  registry.register(
    const PromptDescriptor(
      id: 'comment_agent',
      title: '评论代理',
      category: '角色对话',
      description: '自动评论代理的系统提示词。',
      defaultText: commentAgentSystemPrompt,
    ),
  );
  registry.register(
    const PromptDescriptor(
      id: 'memory_agent',
      title: '记忆筛选 Agent',
      category: 'AI 对话与记忆',
      description: '从记录中筛选长期记忆的提示词。',
      dynamic: true,
    ),
  );
  registry.register(
    const PromptDescriptor(
      id: 'memory_management',
      title: '记忆管理',
      category: 'AI 对话与记忆',
      description: '记忆管理代理的提示词（运行时附带记忆上下文）。',
      dynamic: true,
    ),
  );
  registry.register(
    const PromptDescriptor(
      id: 'memory_readonly',
      title: '记忆只读查询',
      category: 'AI 对话与记忆',
      description: 'AI 查询记忆时使用的只读提示词。',
      dynamic: true,
    ),
  );
  registry.register(
    const PromptDescriptor(
      id: 'memory_combined',
      title: '记忆注入',
      category: 'AI 对话与记忆',
      description: '把已有记忆注入对话上下文的提示词。可用占位符：{{memoryContext}}。',
      defaultText: '{{memoryContext}}',
      dynamic: true,
    ),
  );
  registry.register(
    const PromptDescriptor(
      id: 'character_conversation',
      title: '角色对话',
      category: '角色对话',
      description: '角色对话系统提示词（运行时附带角色资料）。',
      dynamic: true,
    ),
  );
  registry.register(
    const PromptDescriptor(
      id: 'character_perception',
      title: '角色感知',
      category: '角色对话',
      description: '角色感知与观察提示词（运行时附带角色资料）。',
      dynamic: true,
    ),
  );
  registry.register(
    const PromptDescriptor(
      id: 'character_initiative',
      title: '角色主动发言',
      category: '角色对话',
      description: '角色主动发起对话的提示词（运行时附带角色资料）。',
      dynamic: true,
    ),
  );
  registry.register(
    const PromptDescriptor(
      id: 'character_history',
      title: '角色历史关系',
      category: '角色对话',
      description: '角色历史熟识度提示词（运行时附带角色资料）。',
      dynamic: true,
    ),
  );
  registry.register(
    const PromptDescriptor(
      id: 'character_selection',
      title: '角色选择',
      category: '角色对话',
      description: '为一条记录选择合适角色时的提示词。',
      dynamic: true,
    ),
  );
  registry.register(
    const PromptDescriptor(
      id: 'system_action_skill',
      title: '日程与提醒动作',
      category: '技能与工具',
      description: '让 SuperAgent 准备日历事件 / 提醒的系统提示词（运行时由 SystemActionSkill 使用）。',
      dynamic: true,
    ),
  );
}
