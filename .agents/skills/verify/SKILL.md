---
name: verify
description: >-
  C.O.L.O.R. 本地 fork 的提交前自检流程。改完代码、提交前使用：按根目录 AGENTS.md 的
  「每批固定流程」跑 analyze、相关测试、模拟器真点，并核对文档是否同步。
---

# C.O.L.O.R. 自检流程（提交前）

规则与命令细节以根目录 `AGENTS.md` 为准，这里只列提交前要过一遍的清单。

1. **备份 tag 已打**：`backup-before-<name>-YYYYMMDD` 指向改动前的 HEAD。
2. **静态检查**：
   ```bash
   flutter analyze --no-pub
   python scripts/check_health_guard.py --base <改动前的备份 tag>
   ```
   要求 0 error / 0 warning（既有 info 可保留，但不要新增告警类型）；守卫脚本 0 error（裸色 / 内联 TextStyle / 数字边距、圆角、SizedBox 尺寸 / 对话框底色覆盖 / 弹层自带底色或圆角 / 危险文字按钮写法 / Duration 与 Icon size 裸数字 / 手写 Container+BoxDecoration 卡片 / 中英文 UI 字面量 / UI 层 dart:io / Painter 的 shouldRepaint 未感知皮肤 / 字段与顶层变量缓存 AppColors / 文档失效路径都会拦；警告项尽量处理，`--full` 还会查全量孤儿文件）。
3. **相关测试**：
   ```bash
   flutter test test/<相关测试>.dart
   ```
   行为变更要补测试（单测 / Widget 测试 / 回归测试）；修 bug 先写能复现的用例。
   ARB 改动跑 `flutter gen-l10n`，需要时 `python3 scripts/check_arb_key_parity.py`。
4. **模拟器真点**（涉及界面时，缺一不可）：
   ```bash
   flutter build apk --debug --flavor cnDev
   adb -s emulator-5554 install -r build/app/outputs/flutter-apk/app-cndev-debug.apk
   adb -s emulator-5554 shell am start -n com.colorlab.color.cn.dev/com.colorlab.color.MainActivity
   ```
   皮肤相关改动：默认 / 护眼 / 黑夜三套都回归；热切换点选即生效（不重启），切换时当前页 / 路由 / 滚动 / 草稿 / 已打开弹层要保留，无「build 期间 markNeedsBuild」断言，杀进程重开后保持上次选择。
5. **对照规范自查**：
   - 颜色只用 `AppColors.*`（`Color(0x...)` / `Colors.xxx` 仅限图片遮罩、透明、皮肤预览色等并留注释）；
   - 热切换相关：没有在 build 外缓存 `AppColors`（字段 / 顶层变量 / initState），自绘 `CustomPainter` 的 `shouldRepaint` 感知 `AppSkin`；
   - 没有复制已有的工具函数 / 组件（先搜 `lib/utils/`、`lib/ui/core/`）；
   - 被替换的旧代码、旧测试、旧文案、旧文档已一并删除；
   - 文档（`AGENTS.md`、`docs/`、工作区 `历史改动说明.html`、`开发交接手册.md`）与代码在同一提交里更新。
6. **如实记录**：没跑过的（真机、真模型、模拟器）不要写成已通过；测试证据、提交号、构建包名写进 `历史改动说明.html`。

> 上游的 `scripts/verify_pr.py` 是给上游 PR 用的，`--base` 不要用 `origin/main`（那是指向上游仓库的）；如果确实要跑，用 `--base main`（本地基线）。
