export type SkinId = 'eyeCare' | 'night' | 'classic'
export type Lang = 'zh' | 'en'

export const REPO_URL = 'https://github.com/color-wonder/color'
export const RELEASES_URL = 'https://github.com/color-wonder/color/releases'

export const assetUrl = (path: string): string => {
  const base = import.meta.env.BASE_URL || './'
  const clean = path.replace(/^\/+/, '')
  return `${base.endsWith('/') ? base : `${base}/`}${clean}`
}

export interface CharacterProfile {
  id: string
  avatar: string
  bg: string
  accent: string
  name: Record<Lang, string>
  role: Record<Lang, string>
  tag: Record<Lang, string>
  quote: Record<Lang, string>
  userMsg: Record<Lang, string>
  replyMsg: Record<Lang, string>
  memoryBadge: Record<Lang, string>
}

export const CHARACTERS: CharacterProfile[] = [
  {
    id: 'munger',
    avatar: assetUrl('assets/characters/munger_perspective_avatar.jpg'),
    bg: assetUrl('assets/characters/munger_perspective_bg.jpg'),
    accent: '#2F5D4B',
    name: { zh: '查理·芒格视角', en: 'Munger Perspective' },
    role: { zh: '多元思维模型 · 默认好友', en: 'Mental Models · Default' },
    tag: { zh: '反过来想', en: 'Invert Always' },
    quote: {
      zh: '避免愚蠢，比追求聪明容易得多。',
      en: 'Avoiding stupidity is easier than seeking brilliance.',
    },
    userMsg: {
      zh: '今天同时想开三个副业项目，感觉每个都很香。',
      en: 'Thinking about starting three side projects at once—all look promising.',
    },
    replyMsg: {
      zh: '反过来想：如果一年后三个都失败了，最可能的原因是什么？把 90% 的注意力压在赔率最高、你能持续十年的那一个上，其余写进「稍后再说」卡片。',
      en: 'Invert it: if all three fail in a year, why? Put 90% of your energy into the single one with compounding odds, and archive the rest as future cards.',
    },
    memoryBadge: { zh: '已记住：你上周在「目标」里勾选了聚焦主线', en: 'Recalled: Your focus goal from last week' },
  },
  {
    id: 'bestie',
    avatar: assetUrl('assets/characters/bestie_avatar.jpg'),
    bg: assetUrl('assets/characters/bestie_bg.jpg'),
    accent: '#C87A3B',
    name: { zh: '暖心闺蜜', en: 'Warm Bestie' },
    role: { zh: '日常陪伴 · 自动评论', en: 'Daily Companion' },
    tag: { zh: '情绪接住', en: 'Always Here' },
    quote: {
      zh: '不管多琐碎的小事，记下来就值得被认真回应。',
      en: 'Even tiny everyday sparks deserve a warm reply.',
    },
    userMsg: {
      zh: '下班路过面包店买到了刚出炉的盐可颂，幸福感爆棚！',
      en: 'Caught fresh salted croissants on the walk home—instant happiness!',
    },
    replyMsg: {
      zh: '哈哈我就知道你抵挡不住刚出炉的面包香！帮你标成了今天的「高光小确幸」✨ 记得留一口配明早的冰美式呀。',
      en: 'Knew you could never resist fresh bakery aroma! Marked this as today’s bright spark ✨ Save a bite for tomorrow’s iced coffee.',
    },
    memoryBadge: { zh: '已记住：你偏爱盐可颂与浅烘咖啡', en: 'Recalled: Loves croissants & light roast' },
  },
  {
    id: 'counselor',
    avatar: assetUrl('assets/characters/counselor_avatar.jpg'),
    bg: assetUrl('assets/characters/counselor_bg.jpg'),
    accent: '#4A6B82',
    name: { zh: '温和倾听者', en: 'Gentle Counselor' },
    role: { zh: '情绪复盘 · 觉察引导', en: 'Mood Reflection' },
    tag: { zh: '不带评判', en: 'Non-Judgmental' },
    quote: {
      zh: '情绪不是需要修好的故障，而是内心发出的信号。',
      en: 'Emotions aren’t bugs to fix—they’re signals worth listening to.',
    },
    userMsg: {
      zh: '这周连续加班，晚上明明很困却还是忍不住刷手机。',
      en: 'Worked late all week; exhausted at night yet still doomscrolling.',
    },
    replyMsg: {
      zh: '这很像「报复性熬夜」——白天的时间完全不属于自己，夜晚才想拿回一点掌控感。我们一起把明天晚上 10 点后的 30 分钟留给真正放松的小事，好吗？',
      en: 'That sounds like reclaiming control after days that didn’t feel yours. Let’s gently reserve 30 minutes after 10 PM tomorrow for something truly restorative.',
    },
    memoryBadge: { zh: '已关联：近 7 日情绪曲线与睡眠记录', en: 'Linked: 7-day mood & sleep trend' },
  },
  {
    id: 'mentor',
    avatar: assetUrl('assets/characters/mentor_avatar.jpg'),
    bg: assetUrl('assets/characters/mentor_bg.jpg'),
    accent: '#7A5C75',
    name: { zh: '系统导师', en: 'Systems Mentor' },
    role: { zh: 'P.A.R.A. 归档 · 复盘架构', en: 'PKM & Review' },
    tag: { zh: '结构化思维', en: 'Structured' },
    quote: {
      zh: '碎片本身不会产生复利，连接起来的卡片才会。',
      en: 'Fragments don’t compound—connected cards do.',
    },
    userMsg: {
      zh: '最近看了好多关于本地优先架构的文章，但总觉得记不住。',
      en: 'Read tons of local-first architecture posts lately, but nothing sticks.',
    },
    replyMsg: {
      zh: '我已把你这周 6 张阅读卡片聚合到了 `Areas/架构笔记.md`，提炼出 3 条核心原则。试着用自己的话补一句「如何应用到当前项目」吧。',
      en: 'Merged your 6 reading cards into `Areas/Architecture.md` with 3 distilled principles. Add one sentence on how it applies to your current build.',
    },
    memoryBadge: { zh: '已索引：知识库 128 篇 Markdown', en: 'Indexed: 128 local Markdown notes' },
  },
  {
    id: 'moonlight',
    avatar: assetUrl('assets/characters/moonlight_avatar.jpg'),
    bg: assetUrl('assets/characters/moonlight_bg.jpg'),
    accent: '#5B6CFF',
    name: { zh: '深夜白月光', en: 'Midnight Muse' },
    role: { zh: '灵感随笔 · 深夜漫谈', en: 'Late-Night Muse' },
    tag: { zh: '诗意留白', en: 'Poetic' },
    quote: {
      zh: '凌晨一点前的思绪，往往藏着白天不敢说的话。',
      en: 'Thoughts before 1 AM often hold what daylight leaves unsaid.',
    },
    userMsg: {
      zh: '下雨天的窗台真安静，突然想重读一遍《小王子》。',
      en: 'The rainy windowsill feels so still—suddenly want to reread The Little Prince.',
    },
    replyMsg: {
      zh: '雨声是最好的白噪音。你的「一天开始时间」设在凌晨 01:00，所以这一刻仍然算作温柔的今天。去翻开第一页吧，等你回来写摘录。',
      en: 'Rain is the finest white noise. With your logical day set to 01:00 AM, this quiet moment still belongs to today. Enjoy the first chapter.',
    },
    memoryBadge: { zh: '感知逻辑日边界：01:00 翻篇', en: 'Aware of 01:00 logical day boundary' },
  },
  {
    id: 'elon',
    avatar: assetUrl('assets/characters/elon_musk_perspective_avatar.jpg'),
    bg: assetUrl('assets/characters/elon_musk_perspective_bg.jpg'),
    accent: '#B85D43',
    name: { zh: '第一性原理视角', en: 'First Principles' },
    role: { zh: '拆解瓶颈 · 极速推进', en: 'Execution Lens' },
    tag: { zh: '删繁就简', en: 'Delete Noise' },
    quote: {
      zh: '最好的流程是没有流程，先质疑需求本身。',
      en: 'The best process is no process—question every requirement first.',
    },
    userMsg: {
      zh: '开源发布前感觉有一堆流程要做，有点拖延。',
      en: 'Feeling overwhelmed by the checklist before our open-source launch.',
    },
    replyMsg: {
      zh: '把清单砍到只剩三件事：能跑通的 APK、零密钥泄露的仓库、一篇讲清价值的 README。现在就发 v1.0，剩下的按真实用户反馈迭代。',
      en: 'Cut the list to three things: a clean signed APK, a zero-secret repo, and a crisp README. Ship v1.0 now; iterate on real user signal.',
    },
    memoryBadge: { zh: '兼容 SillyTavern V2 角色卡与 SKILL.md', en: 'SillyTavern V2 & SKILL.md compatible' },
  },
]

export interface FragmentDemoScenario {
  id: string
  rawInput: Record<Lang, string>
  inputType: Record<Lang, string>
  time: string
  cardType: Record<Lang, string>
  cardTitle: Record<Lang, string>
  tags: string[]
  extractedTodo: Record<Lang, string>
  pkmPath: string
  moodEmoji: string
  moodLabel: Record<Lang, string>
  aiComment: Record<Lang, string>
}

export const DEMO_SCENARIOS: FragmentDemoScenario[] = [
  {
    id: 'coffee-idea',
    rawInput: {
      zh: '刚和产品聊完本地优先架构，突然想到可以把备份加一个「可选携带 AI 配置」开关，周五前记得发开源 Release！心情超畅快～',
      en: 'Just wrapped a local-first architecture chat—idea: add an opt-in AI config toggle for backups! Ship the open-source release before Friday. Feeling energized!',
    },
    inputType: { zh: '语音转写 · 14s', en: 'Voice note · 14s' },
    time: '14:28',
    cardType: { zh: '灵感卡片 · Snippet', en: 'Insight Card · Snippet' },
    cardTitle: { zh: '备份可选携带 AI 配置 + 开源发布里程碑', en: 'Opt-in AI Config Backup & Release Milestone' },
    tags: ['#C.O.L.O.R.', '#本地优先', '#产品灵感'],
    extractedTodo: { zh: '周五前发布 v1.0.39 开源 Release', en: 'Publish v1.0.39 open-source release by Friday' },
    pkmPath: 'Projects/COLOR_OpenSource.md',
    moodEmoji: assetUrl('assets/emoji/sparkles_3d.png'),
    moodLabel: { zh: '灵感迸发 · 88%', en: 'Inspired · 88%' },
    aiComment: {
      zh: '芒格视角：默认不带 Key 守住了安全底线，再给老用户留一扇方便之门，非常稳健的设计。',
      en: 'Munger Lens: Excluding keys by default protects safety while giving power users an explicit opt-in—solid trade-off.',
    },
  },
  {
    id: 'run-sunset',
    rawInput: {
      zh: '傍晚沿江慢跑 5.2 公里，配速 5\'42"，风吹得很舒服。拍了张落日，晚上早点睡不看手机了。',
      en: 'Evening 5.2 km riverside jog at 5\'42"/km. Cool breeze, snapped a sunset photo—heading to bed early tonight.',
    },
    inputType: { zh: '图文随手记 · 1 张照片', en: 'Photo note · 1 image' },
    time: '19:15',
    cardType: { zh: '指标卡片 · Metric', en: 'Metric Card · Fitness' },
    cardTitle: { zh: '滨江落日慢跑 5.2 km', en: 'Riverside Sunset Run · 5.2 km' },
    tags: ['#运动打卡', '#落日', '#健康'],
    extractedTodo: { zh: '23:00 放下手机准备入睡', en: 'Screen off by 23:00 for early sleep' },
    pkmPath: 'Areas/Health_Running_Log.md',
    moodEmoji: assetUrl('assets/emoji/sun_with_face_3d.png'),
    moodLabel: { zh: '松弛愉悦 · 92%', en: 'Relaxed · 92%' },
    aiComment: {
      zh: '暖心闺蜜：这周第三次跑步打卡啦！连续三周跑量稳步上升，今晚一定睡得特别香。',
      en: 'Warm Bestie: Third run this week! Your mileage has climbed steadily for 3 weeks straight—sleep well tonight.',
    },
  },
  {
    id: 'book-quote',
    rawInput: {
      zh: '摘录《穷查理宝典》：“手里拿着锤子的人，看什么都像钉子。” 要提醒自己多积累跨学科心智模型。',
      en: 'Quote from Poor Charlie’s Almanack: “To the man with only a hammer, every problem looks like a nail.” Keep building cross-disciplinary models.',
    },
    inputType: { zh: '端侧 OCR 拍书摘录', en: 'On-device OCR Quote' },
    time: '22:40',
    cardType: { zh: '引用卡片 · Quote', en: 'Quote Card · Reading' },
    cardTitle: { zh: '跨学科心智模型 · 读书摘录', en: 'Cross-Disciplinary Mental Models' },
    tags: ['#读书笔记', '#思维模型', '#引用'],
    extractedTodo: { zh: '周末整理本月 5 张核心读书卡片', en: 'Review 5 key reading cards this weekend' },
    pkmPath: 'Resources/Mental_Models.md',
    moodEmoji: assetUrl('assets/emoji/relieved_face_3d.png'),
    moodLabel: { zh: '平静专注 · 84%', en: 'Calm Focus · 84%' },
    aiComment: {
      zh: '系统导师：已与你上个月的 3 条决策复盘笔记建立双向关联，随时可在知识库追溯。',
      en: 'Systems Mentor: Cross-linked with 3 decision reviews from last month inside your local knowledge vault.',
    },
  },
]

export const LLM_PROVIDERS = [
  { name: 'OpenAI', tag: 'GPT / Responses' },
  { name: 'Anthropic Claude', tag: 'Native API' },
  { name: 'Google Gemini', tag: 'Gemini API' },
  { name: 'DeepSeek', tag: 'OpenAI Compatible' },
  { name: 'Ollama (Local)', tag: '100% Offline' },
  { name: 'Kimi Moonshot', tag: 'OpenAI Compatible' },
  { name: 'Qwen 通义千问', tag: 'Aliyun Bailian' },
  { name: 'Doubao 豆包', tag: 'Volcengine Seed' },
  { name: 'Zhipu GLM', tag: 'OpenAI Compatible' },
  { name: 'MiniMax', tag: 'Anthropic Compatible' },
  { name: 'Xiaomi MIMO', tag: 'Anthropic Compatible' },
  { name: 'OpenRouter', tag: 'Multi-Model Hub' },
  { name: 'Custom HTTPS', tag: 'Self-Signed Ready' },
]

export const LANGUAGES_LIST = [
  '简体中文', 'English', '繁體中文', '日本語', '한국어', 'Deutsch',
  'Français', 'Español', 'Português', 'Italiano', 'Русский', 'العربية',
  'हिन्दी', 'Bahasa Indonesia', 'Tiếng Việt', 'ไทย', 'Türkçe', 'فارسی',
]
