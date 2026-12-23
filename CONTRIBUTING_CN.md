# 参与 C.O.L.O.R. 贡献

[English](CONTRIBUTING.md) | 简体中文

感谢你关注并参与改进 **C.O.L.O.R.**！由于这是一款本地优先的 AI 手账与个人知识工作区，我们对涉及本地存储、隐私边界、数据库迁移、Agent 编排及 LLM 服务商适配的改动会格外谨慎。

## 贡献方式

- 反馈可复现的 Bug，附上平台、版本号与复现步骤。
- 完善文档、界面文案或 `lib/l10n/` 下的 18 种语言翻译。
- 修复 Android / iOS 端布局、无障碍或平台兼容性问题。
- 补充单元、Widget 或集成测试。
- 新增或优化 LLM 服务商适配器、卡片模板与导入/导出流程。
- 提议新的 Agent Skill（`SKILL.md`）或角色陪伴能力。

如涉及较大规模的功能或架构变动，请先通过 Issue 或讨论确认方案，再开始编码。

## 需要先对齐设计的改动

发起大型 PR 前，请先与维护者确认以下领域的改动方向：

- Drift 数据库 Schema、迁移脚本或本地工作区存储结构。
- 多 Agent 编排、事件总线分发、后台任务调度或 Skill 执行机制。
- 应用锁、文件权限、备份/恢复凭证处理或隐私边界。
- `llm_client` 核心抽象或服务商鉴权流程。
- 主导航结构、时间线/卡片数据模型，以及待办/目标/情绪日记语义。
- 任何引入云端依赖、远程遥测或账号服务器的功能。

## Issue 分类与优先级

常用标签分类：

- **类型**：`type: bug`、`type: feature`、`type: enhancement`、`type: docs`、`type: question`
- **模块**：`area: timeline`、`area: todo-goals`、`area: mood`、`area: ai-agents`、`area: llm-provider`、`area: local-first`、`area: android`、`area: ios`、`area: i18n`、`area: ux`
- **优先级**：
  - `priority: p0`：数据丢失、隐私泄露、启动崩溃或核心记录流程阻断。
  - `priority: p1`：常用流程受阻（卡片生成、模型配置、备份/恢复、应用锁等）。
  - `priority: p2`：有明显价值的体验改进或常见平台 Bug。
  - `priority: p3`：锦上添花或长期探索方向。

常规流转：`new issue` → `triage` → `needs info` / `accepted` / `not planned` → `ready for contributor` → `in progress` → `done`。

## Pull Request 流程与规范

1. Fork 本仓库并基于主开发分支创建独立分支。
2. 每个 PR 聚焦一个主题，无关改动请拆分提交。
3. 遵循现有架构约定：
   - 使用 MVVM + `provider`，ViewModel（`ChangeNotifier`）在页面层级创建。
   - 在 `lib/config/dependencies.dart` 中注册 Repository 与 Service。
   - 通过 `ColorRouter` 统一门面访问共享数据能力。
   - 使用 `Result<T>` 和 `Command` 显式管理异步状态与错误。
   - 切勿手改生成的 `*.g.dart` 或自动生成的本地化代码。
4. 用户可见文案请同步维护在 `lib/l10n/` 下，并执行 `flutter gen-l10n`。
5. 涉及 UI 变动请附上截图或简短录屏，并写明清晰的测试验证计划。

## 测试要求

行为改动原则上应在同一个 PR 中配套测试：

- **单元测试**：覆盖领域模型、工具类、Repository、Service、Agent、数据库逻辑及非 UI ViewModel 逻辑。
- **Widget 测试**：覆盖界面渲染、交互、弹窗/弹层、空态/加载态/错误态与本地化文案。
- **集成/回归测试**：覆盖跨层关键链路，如随手记 → 卡片生成、备份/恢复或 LLM 配置。

请勿通过删除或放宽现有测试来让检查通过；若因环境限制未运行某项测试，请在 PR 中说明具体原因。

## 常用开发命令

各渠道构建与签名说明见 [BUILD.md](BUILD.md)。

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

iOS 依赖安装：

```bash
cd ios && pod install && cd ..
```

## 代码风格与安全红线

- 优先复用现有工具函数与公共组件，避免过度抽象。
- 除非用户主动配置外部模型接口，否则始终保持数据本地存储。
- 严禁加入隐藏统计、行为追踪或未经告知的外部网络请求。
- 严禁提交 API Key、签名密钥（`*.jks`）、`key-*.properties`、备份文件或个人数据库。

## 使用 AI 编程助手

如果你使用 Claude Code、Codex、Cursor、Gemini、GitHub Copilot 等 AI 助手参与开发，请先让其阅读仓库根目录的 `AGENTS.md`。该文件是本仓库唯一的架构约定、边界规范与验证流程说明。

## 安全漏洞上报

请**不要**公开提交可能暴露用户隐私数据、本地文件、API Key、备份内容或应用锁漏洞的 Issue。请先私下联系仓库维护者处理。
