# C.O.L.O.R. — 项目约定（唯一 AI 规则文件）

> 本仓库是开源、本地优先的 **C.O.L.O.R.** 应用代码库。
> 动手前先读完本文件，再读要改目录附近的代码；如存在本机私有环境配置，请参考被 `.gitignore` 忽略的 `AGENTS.local.md`。

## 环境与常用命令

| 项 | 值 |
|---|---|
| Flutter | 3.41.9 / Dart 3.11.5（`>=3.6.0 <4.0.0`，**不要**升级到 3.50+，与 AGP 8.11.1 / Gradle 8.14 冲突） |
| JDK | 17 |
| Android NDK | `28.2.13676358`（`minSdk` 26） |
| flavor / 包名 | `cnDev` / `com.colorlab.color.cn.dev`，启动 Activity `com.colorlab.color.MainActivity`（完整渠道见 `BUILD.md`） |

```bash
flutter analyze --no-pub
flutter test test/<相关测试>.dart
flutter build apk --debug --flavor cnDev
# 产物：build/app/outputs/flutter-apk/app-cndev-debug.apk
```

- 改 ARB 后必须 `flutter gen-l10n`（禁止手改 `lib/l10n/*.dart` 生成文件）；可跑 `python3 scripts/check_arb_key_parity.py` 校验。
- 改 Drift 表或 `*.g.dart` 源后必须 `dart run build_runner build --delete-conflicting-outputs`（禁止手改 `*.g.dart`）。

## 改动与验收流程

1. **改代码**：保持聚焦提交，一个需求一个 commit。
2. **验收**（缺一不可）：
   - `flutter analyze --no-pub`：0 error / 0 warning（既有 info 可保留）。
   - `python scripts/check_health_guard.py --base <基线 ref>`：0 error（守卫脚本见下）。
   - 跑相关测试：`flutter test <相关文件>`；新行为补测试。
   - 涉及界面时在模拟器/真机上回归默认 / 护眼 / 黑夜三套皮肤（热切换点选即生效）。

## 架构约定

- **MVVM + Provider**：View 不放业务逻辑；ViewModel 继承 `ChangeNotifier`，**不得依赖 `BuildContext` 或 widget**。
- `ColorRouter` 是薄门面：新功能加 repository / service 方法，再把业务逻辑放在那里面。
- 分层：`data/` 不得依赖 `ui/`；`domain/models/` 不依赖 Flutter / Repository / Service；`data/model/` 放传输 DTO。
- **托管文件一律走 `FileSystemService`**（以及 `CharacterService` / `ChatService` / `BackupService` 等各自 owning service）；UI 里不许直接拼 `workspace/_$userId/Facts/assets` 这类路径，也不要在 UI 直接 `dart:io` 读工作区文件。
- 字符串文案走 ARB（18 种语言同步）；不要在 UI 代码里写中文/英文硬编码提示。
- 日志用 `getLogger('ComponentName')`（`utils/logger.dart`），不要 `print`。
- 后台任务 / 跨模块事件走 `GlobalEventBus` / `LocalTaskExecutor`。
- 内置提示词统一 `PromptRegistry.instance.resolve('id', 默认值)`（`lib/agent/prompt_registry.dart`）。
- Drift 数据库在 `lib/db/`，DAO 在 `lib/db/daos/`；`*.g.dart` 只能由 `build_runner` 生成。

## UI 规范（三套皮肤之后的新规矩）

三套皮肤 **默认 classic / 护眼 eyeCare（缺省）/ 黑夜 night** 由 `AppPalettes` + `AppColors.apply(skin)` 驱动；切换是热切换：`AppColors.apply` 更新 `skinNotifier`，根 `SkinRebuildScope`（`lib/ui/core/themes/skin_rebuild_scope.dart`）就地重建整棵树，保留路由栈 / State / 滚动 / 草稿，不 remount。所有界面改动必须在三套皮肤下都成立，且点选后即时更新。

- **颜色只用 `AppColors.*`**（`lib/ui/core/themes/app_colors.dart`）。不要写 `Color(0x...)`、`Colors.white/grey/red/...`；纯图片遮罩、`Colors.transparent`、皮肤预览色等确实需要独立色的地方要加注释说明。
- **不要在 build 外缓存 `AppColors.*`**：字段 / 顶层变量（如 `final _c = AppColors.primary;`）在热切换后仍是旧色，改用 getter 或在使用处读取。自绘 `CustomPainter` 的 `paint` 读取 `AppColors` 时，类里要存 `AppSkin` 字段并在 `shouldRepaint` 里比较新旧皮肤（不要固定返回 `false`，也不要只比较业务数据）。
- 卡片模板（`lib/ui/core/cards/templates/`）同理：底色/文字/描边走 `AppColors`，阴影走 `AppShadows.*`（`card` / `cardAccent` / `eventCard` / `backButton` / `floating`）。
- 间距 / 圆角 / 字号 / 控件尺寸优先用令牌：`AppSpacing`、`AppRadius`、`AppControlSizes`、`AppTextStyles`（`lib/ui/core/themes/app_tokens.dart`、`app_text_styles.dart`）；新代码不要新增"裸数字"样式。
- 通用能力先用共享组件（`lib/ui/core/widgets/`）：`AppButton`（primary / outline / text / danger / textDanger，支持 loading / expand）、`AppSurface`（卡片 / 面板容器：支持 color / border / boxShadow / gradient / padding / margin / width / height / alignment / constraints / clipBehavior；新卡片容器用它，不要手写 `Container + BoxDecoration`，圆形 / 图片装饰除外）、`showAppSheet`（底部弹层，圆角与底色走 `bottomSheetTheme`，支持 `showDragHandle`）、`AppConfirmDialog` / `showAppConfirmDialog`（二次确认，支持 `destructive` / `confirmKey` / `cancelKey`；「放弃未保存修改」用 `showDiscardChangesConfirmDialog`）、`AppEmptyState`、`AppLoading`、`AppChip`；提示条统一 `ToastHelper`（`showInfo` / `showSuccess` / `showError` / `showErrorText`）；文本样式用 `AppTextStyles`（`title` / `body` / `bodySmall` / `caption` / `emptyTitle` / `button` 等）。不要再在页面里另写一套 SnackBar / 底部弹层 / 对话框 / 按钮样式：对话框底色/标题样式由 `dialogTheme` 统一（不要在 `AlertDialog` 里覆盖 `backgroundColor` / `surfaceTintColor`）；标准列表型弹层用 `showAppSheet`（只有透明底自定义弹层才直接用 `showModalBottomSheet`）；危险文字按钮用 `AppButton(variant: AppButtonVariant.textDanger)`，不要写 `TextButton.styleFrom(foregroundColor: AppColors.danger)`。
- 时长用 `AppDurations.*`（`lib/utils/durations.dart`，msN / secN 像素档位 + fast/normal/slow 语义档位），不要写 `Duration(milliseconds/seconds: 数字)`；图标尺寸用 `AppControlSizes.*`（`iconSm` / `iconMd` / `iconLg` 或像素档位 `sN`），不要写裸数字。
- UI 文案全部走 ARB（含英文）：`Text` / `tooltip` / `hintText` / `labelText` / `semanticLabel` 不要写中英文硬编码；专有名词 / 示例值（如地图数据源、URL、区域示例）保留时在行尾标 `// health-guard: allow <原因>`。
- **UI 层（`lib/ui/`）不要直接 `import 'dart:io'`**：平台判断用 `PlatformUtils`（`lib/utils/platform_utils.dart`），本地文件存在/长度/目录可写校验用 `lib/utils/local_file_utils.dart`，视频控制器用 `createVideoControllerForUrl`（`lib/utils/local_video_controller.dart`），图片 provider 在 `lib/utils/local_image_providers.dart`，日志读写走 `FileLoggerService`，技能目录读写走 `SkillsFileService`，工作区文件仍走 `FileSystemService`。
- 修改或替换旧实现时：**删旧代码 + 旧测试 + 旧文案 + 旧文档**，不留死分支、不留没人 import 的文件。
- 提取公共逻辑前先搜 `lib/utils/`、`lib/ui/core/` 是否已有；同一件事只保留一份实现。

## 工具函数与偏好键（先查这里，不要重复造）

| 用途 | 唯一实现 | 说明 |
|---|---|---|
| 富文本编辑 / 预览 | `lib/ui/core/widgets/rich_note_editor.dart` → `RichNoteEditor` / `RichNoteView` / `RichNoteToolbar` | 无边框、与阅读态同排版；底栏 + 展开面板 + 选区格式条；`textStyle` 由调用方传入；`buildRichNoteStyles` 统一 Quill 样式 |
| 编辑页自动保存 | `lib/utils/auto_save_scheduler.dart` → `AutoSaveScheduler` | 防抖 + 即时保存 + 串行队列；保存中再改不丢版本；退出 `flush()` 补齐最新版；不要在页面里手写 Timer + Future 缓存 |
| 每时统计入口 | `lib/utils/hourly_stats_entry.dart`（标签名 / `HH:mm` 格式 / 随手记草稿 / 卡片识别）；`lib/data/repositories/get_hourly_stats_card.dart` → `getLatestHourlyStatsCardIdForDay` | 通知分流、随手记预填与编辑页追加时间行统一走它；不要散落硬编码 `每时统计` 或时间格式 |
| 选时间 / 一天开始时间 | `lib/ui/core/widgets/app_time_picker.dart` → `showAppTimePicker` / `AppTimePickerSheet`（快捷芯片 + 循环双列滚轮 + 键盘输入）；`lib/utils/day_boundary.dart` → `DayBoundary`（读写 `day_start_minutes` + `notifier`）；纯计算在 `lib/utils/logical_day.dart` → `LogicalDay` | 定时总结、每时统计、卡片时间、待办提醒统一走共享选时间器；不在页面里再写 `showTimePicker` / Cupertino 滚轮；时间线“今天”、总结区间、每时统计与待办都按 `LogicalDay` 翻篇（默认 01:00） |
| 待办 / 目标 / 提醒 | `lib/domain/models/todo_models.dart`；`lib/utils/todo_schedule.dart`（周期键 / 提醒时刻 / 逻辑日物理时刻）；`lib/data/repositories/todo_repository.dart` → `TodoRepository.instance`；`lib/data/services/todo_reminder_service.dart`；`lib/ui/todo/todo_viewmodel.dart`；`lib/ui/todo/todo_screen.dart`；`lib/ui/todo/widgets/todo_calendar.dart` / `todo_calendar_jump_sheet.dart`（年月跳转面板）/ `todo_year_view.dart`（年视图）；`lib/ui/todo/goal_detail_page.dart` | 待办/目标读写走仓储（Drift 表 `todo_items` / `todo_completions` / `todo_goals` / `goal_cards`，schema 21：`todo_items` 含 `description` / `start_date_key` / `long_term`，无「仅一次」类型，非长期即单次）；编辑弹层与服务端统一 `TodoReminderService.instance.syncAll()`；通知插件只由 `lib/data/services/app_notification_host.dart` 初始化，点击/动作按钮经 `TodoActionService` 交给 `TodoScreen.handleIntent`；每周待办按 `startDateKey` 的星期几出现（长期每周一次，仅当日/周可见），`TodoViewModel.dayMarkersOn` 给日历标记（未完成主色点 / 已完成绿勾可并存）；提醒事项页的活跃时段跨午夜走 `HourlyCheckInConfig.endNextDay`（最多次日 06:00）；跟进卡片用 `GoalFollowUpService` 存为普通卡片并只在目标详情展示（`CardDao` 排除） |
| 颜色字符串解析 | `lib/utils/color_utils.dart` → `parseHexColor` | 图表 / agent 颜色：支持 `#RGB` / `#RRGGBB` / `#AARRGGBB`、颜色名，fallback 可传 |
| 字节 / 时长 / 日期时间格式化 | `lib/utils/formatters.dart` | `formatBytes`（`compact: true` 为 `1.5MB` 风格）、`formatDuration`、`formatDateTimeIso`、`formatDateTimeMinute`、`formatLocalizedDateTime` |
| 文本截断 / 情绪标签 | `lib/utils/text_truncate.dart` → `truncateText`；`MoodRecord.displayLabel`（`lib/domain/models/mood_models.dart`） | 摘要输出超长统一截断并补 `…`；情绪「名称 + emoji」展示只保留这一处实现，不要在各技能里另写 |
| 日键 / 列表去重 | `dateKey`（`lib/utils/date_util.dart`）、`dedupeList`（`lib/utils/collection_utils.dart`） | 按天聚合 / 保持顺序去重 |
| 随机串（PKCE 等） | `lib/utils/random_utils.dart` → `generateRandomString` | 不要在各 auth service 各写一份 |
| 时长 / 图标尺寸 | `lib/utils/durations.dart` → `AppDurations.*`；`lib/ui/core/themes/app_tokens.dart` → `AppControlSizes.*` | 动画 / 定时 / 图标尺寸不要写裸数字 |
| 平台判断 / 本地文件 / 视频控制器 | `lib/utils/platform_utils.dart` → `PlatformUtils`；`lib/utils/local_file_utils.dart`；`lib/utils/local_video_controller.dart` | UI 层不 import dart:io |
| 技能目录读写 | `lib/data/services/skills_file_service.dart` → `SkillsFileService` | 列表/新建/删除/读写/下载解压集中在 service |
| 日志文件读取 | `lib/data/services/file_logger_service.dart` → `getLogFilePaths` / `readLogFile` / `readLogFileUpdate` | 日志页只拿路径字符串与快照 |
| 图片 provider | `lib/utils/local_image_providers.dart` → `SafeLocalFileImage` / `TimeoutNetworkImage` / `localPreviewImageProvider` | LocalImage 内部使用 |
| 工作区 / 资产路径 | `lib/utils/workspace_paths.dart`（`workspaceDirForUser` / `assetsDirForUser`）+ `FileSystemService.resolveLocalAssetPath` | `LocalImage` / `LocalAudioSource` 已共用同一解析（`Uri.pathSegments` 已解码，禁止二次 `decodeComponent`） |
| SharedPreferences 键 | `UserStorage`（用户数据）+ `lib/utils/pref_keys.dart` → `PrefKeys`（设备本地 / 凭证 / 功能开关） | 不要在业务代码里手写 key 字符串 |

## 健康守卫（防复发）

`python scripts/check_health_guard.py --base <备份 tag>` 只检查**本次改动新增 / 修改的行**（历史债不背），另外全量校验文档里的反引号路径。规则：

- `raw-color`：新增行出现 `Color(0x...)` 或 `Colors.<预置色>` → error（用 `AppColors.*`）。
- `inline-text-style`：新增行出现 `TextStyle(` → error（用 `AppTextStyles.*`）。
- `magic-insets` / `magic-radius`：新增行出现带非零数字的 `EdgeInsets.*(...)`、`BorderRadius.circular(数字)`、`Radius.circular(数字)` → error（用 `AppSpacing.*` / `AppRadius.*`）。
- `magic-sizing`：新增行出现带非零数字的 `SizedBox` 的 `width` / `height` → error（用 `AppSpacing.*`）。
- `dialog-style`：新增行在 `AlertDialog` 直接参数里覆盖 `backgroundColor` / `surfaceTintColor` → error（由 `dialogTheme` 统一；简单确认用 `showAppConfirmDialog`）。
- `sheet-raw-style`：新增行在 `showModalBottomSheet` 直接参数里写非透明 `backgroundColor` 或 `shape` → error（标准弹层用 `showAppSheet`，圆角/底色走 `bottomSheetTheme`；透明底自定义弹层可保留 `Colors.transparent`）。
- `danger-text-button`：新增行在 `TextButton.styleFrom(...)` 里写 `AppColors.danger` → error（用 `AppButton(variant: AppButtonVariant.textDanger)`）。
- `magic-duration`：新增行出现 `Duration(milliseconds/seconds: 非零数字)` → error（用 `AppDurations.*`）。
- `magic-icon-size`：新增行里 `Icon` 的 `size:` 写非零数字 → error（用 `AppControlSizes.*`）。
- `card-decoration`：新增行在 `Container(decoration: BoxDecoration(...))` 里手写卡片/面板容器（有 color/gradient + borderRadius/border/boxShadow，且非 shape/image）→ error（用 `AppSurface`）。
- `english-literal`：`lib/ui/` 新增行里 `Text/tooltip/hintText/labelText/semanticLabel` 出现英文字面量 → error（走 ARB；专有名词/示例值标 allow）。
- `ui-dart-io`：`lib/ui/` 新增行里 `import 'dart:io'` → error（走 PlatformUtils / local_file_utils / 各自 service）。
- `painter-should-repaint`：`CustomPainter` 的 `paint` 读 `AppColors` 且 `shouldRepaint` 固定 `false` → error（存 `AppSkin` 字段并在 `shouldRepaint` 比较皮肤）。
- `cached-app-color`：字段 / 顶层变量直接写 `final x = AppColors.y;` → error（热切换后仍是旧色；改 getter 或在使用处读取）。
- `cjk-literal`：`lib/ui/` 与 `lib/main.dart` 新增行出现中文 UI 字面量 → error（走 ARB + `flutter gen-l10n`）。
- `doc-path`：`AGENTS.md`、`docs/*.md`、规则文件里的反引号路径 / Markdown 链接不存在 → error。
- 警告（不拦提交）：没人 import 的 lib 文件（`orphan-file`，增量查新增文件、`--full` 查全量）、与别的文件函数体完全相同（`duplicate-logic`）。

确有需要保留的字面量（令牌定义、主题目录、图表纯黑白色等），在那一行或上一行加注释 `// health-guard: allow <原因>`。`lib/ui/core/themes/`、`lib/l10n/` 自动豁免样式规则。
- HTML 卡片（`design_pattern_library.dart` / `html_templates.dart`）是独立 CSS 体系，黑夜皮肤靠 `html_webview_card.dart` 的反色滤镜（`#cololor-night-mode`）处理，不要混用 App 令牌；热切换时只向已加载页面注入 / 移除该 style（`_syncNightModeToLoadedPage`），不重载页面。

## 文档约定

- `docs/` 只保留仍然有效的文档：`user-feature-map.zh.md`、`user-device-acceptance.zh.md`。
- 文档必须和代码在**同一个 commit** 里更新；过期段落直接删，不要越攒越多。
- 不再新增重复的规则文件：`.cursor/rules/color.mdc`、`.windsurf/rules/color.md`、`.github/copilot-instructions.md`、`.agents/skills/verify/SKILL.md` 都只是指向本文件的入口。

## 踩过的坑（别再踩）

- 不要用 Flutter 3.50（Gradle 对不上）；构建一律用 3.41.9。
- x86_64 模拟器**不要加 `--target-platform android-arm64`**（会报 `libflutter.so is for EM_AARCH64`）。
- 构建偶尔报 Kotlin daemon 临时文件 `NoSuchFileException`：停 daemon + 固定 TMP/TEMP 再试一次即可。
- 应用没配 LLM Key 启动会弹「配置未完成 / LLM API Key is empty」（每会话最多一次）——这是原有行为，不是 bug；AI 模型配置（`llm_client_configs` / `default_llm_config_key`，`UserStorage.aiConfigPreferenceKeys`）默认不进备份，只有开启 `PrefKeys.backupIncludeAiConfig`（设备本地开关，默认关）后，备份才会写入标记 `color_backup_includes_ai_config` 并携带它们，恢复时仅接受带该标记的备份。
- 中文路径在 Git Bash heredoc 里可能显示乱码，读文件用 Python / Read 工具确认 UTF-8。
- 备份扩展名 `.color`、深链 scheme `color://` 是当前应用协议，修改前需同步迁移既有备份。
- 自绘 `CustomPainter` 的 `shouldRepaint` 固定 `false` 时，热切换皮肤不会重绘（`lib/ui/main_screen/widgets/main_bottom_bar.dart`、`lib/ui/insight/widgets/insight_cards/route_map_card.dart`、`lib/ui/core/cards/templates/visual/canvas_card.dart`、`lib/ui/core/cards/ui/timeline_card_container.dart` 的 Painter 已改为比较 `AppSkin`）；`AppColors.apply` 现在会通知 `skinNotifier`，测试 tearDown 要复位皮肤。
