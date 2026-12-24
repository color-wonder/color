<h1 align="center">C.O.L.O.R.</h1>

<p align="center">
  一款开源、本地优先的 AI 手账与个人知识工作区。<br/>
  不必坐下来写长篇日记，随时记下生活碎片，让协作的多智能体 AI 帮你整理为卡片、笔记、待办、情绪趋势与长期洞察。
</p>

<p align="center">
  <a href="https://color-wonder.github.io/color/">官网主页</a> ·
  <a href="README.md">English</a> | <a href="README_CN.md">简体中文</a>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0"></a>
  <img src="https://img.shields.io/badge/platform-Android%20%7C%20iOS-lightgrey?style=flat-square" alt="Platform: Android | iOS">
  <img src="https://img.shields.io/badge/storage-local--first-2e7d32?style=flat-square" alt="Local-First">
</p>

---

## 项目简介

**C.O.L.O.R.** 是一款基于 Flutter 构建的开源、本地优先（local-first）AI 手账与个人效率应用。它不要求你每天专门整理长篇文字，而是支持随时随地记下文字、照片和语音碎片；应用内的多 Agent 系统会自动将其归类为结构化时间线卡片、沉淀进知识库、管理待办与目标、生成情绪总结，并由可定制的 AI 陪伴角色与你互动。

**这里的“本地优先”意味着：** 你的所有记录、附件、日程与知识库均保存在手机本地（SQLite 数据库 + 明文 Markdown/YAML 文件）。C.O.L.O.R. 不设自有云端服务器存储你的日记。使用 AI 能力时，由你自行配置大模型服务商（OpenAI、Claude、Gemini、DeepSeek、本地 Ollama 或任意 OpenAI 兼容接口），请求从设备直连目标服务商。

## 核心特性

### 多 Agent 智能整理
- **协作编排系统**：由对话式主 Agent 协调多项专业 Skill 与子 Agent，分别负责时间线卡片、P.A.R.A. 知识归档、待办与目标、情绪总结、日程、诊断、角色评论及长期记忆。
- **结构化时间线卡片**：自动匹配合适的展示模板（片段、文章、引用、任务、事件、人物、地点、指标、图集等），同时保留你的原始内容不被覆盖。
- **原地富文本编辑**：随手记与卡片支持无缝原地编辑、防抖自动保存与可选的 AI 润色。
- **搜索、标签与周期总结**：支持自动打标与关联、关键词检索、折叠日历浏览，以及按任意时间范围手动或定时生成 AI 总结。

### 待办、目标与情绪日记
- **五栏统一底栏**：记录、待办、情绪日记、知识库、AI 五等宽导航，搭配悬浮随手记按钮。
- **单次与长期任务**：支持拖拽排序、归档视图、全部/待办/已完成筛选，以及可自定义的“一天开始时间”逻辑日边界。
- **目标与里程碑**：提供目标详情页、手动进度调整、里程碑记录与跟进卡片。
- **情绪日记**：支持搜索及按月/按年切换的情绪趋势图（固定按自然日划分）。

### 知识库与洞察
- **P.A.R.A. 知识组织**：以开放的 Markdown 文件按项目（Projects）、领域（Areas）、资源（Resources）、归档（Archives）管理知识。
- **跨记录洞察**：通过趋势图、柱状图、雷达图、构成比例、进度环、叙事摘要、地图路线与图集发现数据间的联系。

### AI 陪伴角色与技能资料
- **个性角色与私聊**：支持创建或导入 AI 角色（兼容 SillyTavern V2 JSON + PNG 角色卡），拥有独立人设与背景。
- **自动评论与长期记忆**：角色可对新记录发表评论，并在评论和私聊中持续积累记忆。
- **增强私聊体验**：支持消息搜索、长按复制与引用、发送图片，以及角色技能资料（`SKILL.md` / `.zip`）的查看、添加与删除。

### 皮肤、桌面小组件与数据自由
- **多套皮肤热切**：提供默认、护眼（缺省）、黑夜以及跟随系统四种模式，点选即刻生效。
- **Android 桌面小组件**：支持多实例“C.O.L.O.R. 卡片”，可直接展示便签、待办与目标。
- **可读导出无锁定**：可按任意日期区间导出包含 Markdown、CSV 与图片的 zip 压缩包并调用系统分享。
- **本地备份与恢复**：支持完整备份与恢复，提供设备本地开关控制是否在备份中可选携带 AI 配置（默认不携带凭证）。
- **生物识别应用锁**：通过系统级面容/指纹认证保护本地隐私。

## 支持的模型服务商

C.O.L.O.R. 采用自带模型（BYO LLM）模式，不同 Agent 可分别指定模型：

| 服务商 | 接口类型 | 备注 |
| --- | --- | --- |
| OpenAI | Chat Completions / Responses API | 官方或自定义地址 |
| Anthropic Claude | Claude API | 官方或兼容接口 |
| Google Gemini | Gemini API | 官方接口 |
| DeepSeek | OpenAI 兼容 | 云端 API |
| Kimi、通义千问、豆包、智谱 GLM | OpenAI 兼容 | 国内主流模型 |
| MiniMax、小米 MIMO | Anthropic 兼容 | 兼容接口 |
| OpenRouter | OpenAI 兼容 | 统一接入多模型 |
| Ollama | OpenAI 兼容（本地） | 数据完全不离设备 |
| 自定义 OpenAI 兼容接口 | OpenAI 兼容 | 可选允许自签名 HTTPS |

## 快速上手

### 配置模型
1. 进入个人中心 → **模型配置**。
2. 选择服务商，填写 API Key、Base URL 与模型名称。
3. 可按需为不同 Agent 单独指定模型。
4. 若暂时不想配置 AI，也可以直接先在本地记录，后续再从欢迎卡或设置中启用。

### 可选：位置上下文
你可以选择性地将当前城市、区县或街区信息附加到 AI 对话中（仅使用设备 GPS，不使用 IP 定位）：
1. 打开 **个人中心 → 设置 → 定位**。
2. 开启位置上下文并选择逆地理编码服务（OpenStreetMap / Nominatim 无需 Key；高德地图需自备 Web 服务 Key）。

### 自定义 Agent 与 Skill
C.O.L.O.R. 兼容开放的 [Agent Skills](https://agentskills.io) 标准（`SKILL.md`）。你可以基于同一套事件总线与工具系统创建自定义 Agent，独立配置提示词、模型、工作目录及 JS 脚本，并选择同步执行或支持重试的后台异步任务。

## 本地开发

各渠道 Flavor、签名配置与发布命令请参阅 [BUILD.md](BUILD.md)。

### 环境要求
- Flutter SDK（`>=3.6.0 <4.0.0`，当前已验证 3.41.9）
- JDK 17 与 Android Studio（Android 构建）
- Xcode 15+（iOS 构建）

### 安装与运行

```bash
git clone https://github.com/color-wonder/color.git
cd color
flutter pub get
flutter run --flavor cnDev
```

Android 本地开发建议使用 `globalDev` 或 `cnDev`，其包名与应用数据与正式包隔离。

### 目录结构

```text
lib/
├── agent/          # 主 Agent、子 Agent、角色对话、Skills 与提示词注册表
├── config/         # 应用配置、Flavor 识别与依赖注入
├── data/           # 数据仓库、服务与 ColorRouter 统一门面
├── db/             # Drift（SQLite）表结构与生成代码
├── domain/         # 领域模型
├── l10n/           # 18 种语言的 ARB 本地化文件与生成代码
├── llm_client/     # 多模型客户端抽象层
├── routing/        # GoRouter 路由配置
├── ui/             # 展示层（MVVM + Provider）
└── utils/          # 公共工具（Result、Command、日志等）
plugins/
└── agent_background_android/  # Android 后台执行原生插件
```

### 常用校验命令

```bash
flutter analyze
flutter test
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
```

## 参与贡献

欢迎提交 Bug 反馈、文档完善、多语言翻译、测试补充以及聚焦的 Pull Request。发起较大改动前，请先阅读 [CONTRIBUTING_CN.md](CONTRIBUTING_CN.md)。

## 隐私保护

C.O.L.O.R. 将你的日记数据保存在本地，不包含任何统计、追踪或广告 SDK。完整说明请参阅 [PRIVACY_POLICY_CN.md](PRIVACY_POLICY_CN.md)（英文版：[PRIVACY_POLICY.md](PRIVACY_POLICY.md)）。

## 许可证

本项目基于 **GPL-3.0 许可证** 开源，详情见 [LICENSE](LICENSE) 文件。
