#!/usr/bin/env python3
"""C.O.L.O.R. 代码健康守卫（每批收尾与 analyze 并列跑）。

检查「本次改动新增 / 修改的行」（而不是全仓历史债，历史债留给后续批次）：

  ERROR  raw-color        新增行里出现 Color(0x...) 或 Colors.<预置色>
  ERROR  inline-text-style 新增行里出现 TextStyle(
  ERROR  magic-insets     新增行里出现带非零数字的 EdgeInsets.all/symmetric/only/fromLTRB
  ERROR  magic-radius     新增行里出现 BorderRadius.circular(N) 或 Radius.circular(N) 裸数字
  ERROR  magic-sizing     新增行里出现 SizedBox 的 width/height 裸数字
  ERROR  dialog-style     新增行在 AlertDialog 参数里覆盖 backgroundColor / surfaceTintColor（主题已统一）
  ERROR  sheet-raw-style  新增行在 showModalBottomSheet 参数里自带底色（非透明）/ shape（应走 showAppSheet）
  ERROR  danger-text-button 新增行在 TextButton.styleFrom 里重复写 danger 前景色（用 AppButton textDanger）
  ERROR  magic-duration   新增行里出现 Duration(milliseconds|seconds: 非零数字)（用 AppDurations.*）
  ERROR  magic-icon-size  新增行里 Icon 直接参数 size 写非零数字（用 AppControlSizes.*）
  ERROR  card-decoration   新增行在 Container 的 decoration 里手写 BoxDecoration 卡片（用 AppSurface）
  ERROR  cjk-literal      UI 层新增行里出现中文 UI 字面量（应走 ARB）
  ERROR  english-literal  UI 层新增行里 Text/tooltip/hintText/labelText/semanticLabel 出现英文字面量（应走 ARB）
  ERROR  ui-dart-io      UI 层新增行里直接 import dart:io（走 PlatformUtils / local_file_utils / service）
  ERROR  doc-path         docs / AGENTS / 规则文件里反引号路径不存在
  ERROR  painter-should-repaint  CustomPainter 的 paint 读 AppColors 且 shouldRepaint 固定返回 false（热切换皮肤后不重绘）
  ERROR  cached-app-color  字段 / 顶层变量直接缓存 AppColors（热切换后仍是旧色；改用 getter 或在 build 内读）
  WARN   orphan-file      没人 import 的 lib dart 文件（增量查新增文件，--full 查全量）
  WARN   duplicate-logic  本次改动的文件里出现与别的文件完全相同的函数体

用法：
  python scripts/check_health_guard.py                  # 相对 HEAD（工作区改动）
  python scripts/check_health_guard.py --base <git-ref> # 相对某次提交 / tag（整批改动）
  python scripts/check_health_guard.py --full           # 全仓扫描（仅用于出报告）

需要「有意保留」时，在对应行（或上一行）加注释： // health-guard: allow <原因>

退出码：有 ERROR 返回 1；只有 WARN 或 0 返回 0。
"""

from __future__ import annotations

import argparse
import os
import posixpath
import re
import subprocess
import sys
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# 样式规则豁免目录：令牌 / 主题定义与本地化生成代码本身就需要字面量。
STYLE_SKIP_PREFIXES = (
    "lib/l10n/",
    "lib/ui/core/themes/",
    "lib/utils/durations.dart",
)
# 中文 UI 字面量规则只约束 UI 层；数据 / 提示词默认值不在 UI 层。
CJK_SCOPE_PREFIXES = ("lib/ui/",)
CJK_ALLOW_FILES = {
    # 中文同义词表是匹配逻辑的数据，不是界面文案。
    "lib/ui/card_attachments/widgets/clarification_request_card.dart",
}
DOC_SCAN_FILES = (
    "AGENTS.md",
    ".agents/skills/verify/SKILL.md",
    ".github/copilot-instructions.md",
)
DOC_SCAN_GLOBS = (".cursor/rules", ".windsurf/rules", "docs")

ALLOW_MARK = "health-guard: allow"

STR_LITERAL_RE = re.compile(r"""'(?:\\.|[^'\\\n])*'|"(?:\\.|[^"\\\n])*" """.strip())
CJK_RE = re.compile(r"[\u3400-\u9fff]")
ENGLISH_LITERAL_RE = re.compile(
    r"\b(?:Text|tooltip|hintText|labelText|semanticLabel)\s*[:(]\s*"
    r"(?:const\s+)?['\"]([A-Za-z][^'\"]*)['\"]"
)

RAW_COLOR_RE = re.compile(
    r"\bColor\(\s*0x|\bColors\.(?:white|black|grey|red|green|blue|orange|amber|purple|"
    r"teal|pink|indigo|cyan|yellow|lime|brown|deepOrange|lightBlue|deepPurple|"
    r"lightGreen|blueGrey)\b"
)
TEXT_STYLE_RE = re.compile(r"\bTextStyle\(")
# 数字前不能是标识符字符或点：AppSpacing.s16 / AppRadius.s12 这类令牌引用放行，
# 真正的魔数（EdgeInsets.all(16)、EdgeInsets.only(top: 4)）照旧拦下。
INSETS_RE = re.compile(
    r"\bEdgeInsets\.(?:all|symmetric|only|fromLTRB)\([^)]*(?<![\w.])[1-9]"
)
RADIUS_RE = re.compile(
    r"\b(?:BorderRadius|Radius)\.circular\(\s*(?:[1-9]\d*(?:\.\d+)?|0\.\d*[1-9]\d*)"
)
SIZED_GAP_RE = re.compile(
    r"\bSizedBox\([^()]*?\b(?:width|height)\s*:\s*(?:[1-9]\d*(?:\.\d+)?|0\.\d*[1-9]\d*)"
)
SIZED_LINE_RE = re.compile(
    r"^(?:width|height)\s*:\s*(?:[1-9]\d*(?:\.\d+)?|0\.\d*[1-9]\d*)\s*,?\s*$"
)
# 字段 / 顶层变量直接缓存一个 AppColors getter：热切换后该变量仍是旧皮肤的颜色。
# 只匹配「整行简单赋值」形态（无括号、无其他表达式），局部变量靠缩进（<=2）排除。
CACHED_APP_COLOR_RE = re.compile(
    r"^(?:static\s+)?(?:final|late\s+final|const|var)\s+"
    r"[^=;()]+=\s*AppColors\.[A-Za-z_]\w*\s*;"
)

DOC_PATH_RE = re.compile(
    r"`([A-Za-z0-9_./*<>\-]+\.(?:dart|md|py|yaml|yml|json|sh|kt|swift|arb|html))`"
)
MD_LINK_RE = re.compile(r"\]\(([^)#]+)\)")

RULES = {
    "raw-color": "用 AppColors.*（或补语义令牌），不要裸 Color(0x...)/Colors.xxx",
    "inline-text-style": "用 AppTextStyles.*，不要在页面里写内联 TextStyle(",
    "magic-insets": "用 AppSpacing.*，不要写数字 EdgeInsets",
    "magic-radius": "用 AppRadius.*，不要写 BorderRadius/Radius.circular(数字)",
    "magic-sizing": "用 AppSpacing.*，SizedBox 的 width/height 不要写裸数字",
    "dialog-style": "对话框底色/提示色由 dialogTheme 统一；简单确认用 showAppConfirmDialog，不要逐处覆盖 backgroundColor/surfaceTintColor",
    "sheet-raw-style": "标准弹层用 showAppSheet（圆角与底色走 bottomSheetTheme）；透明底自定义弹层不要自带非透明底色或 shape",
    "danger-text-button": "危险文字按钮用 AppButton(variant: AppButtonVariant.textDanger)，不要写 TextButton.styleFrom(foregroundColor: AppColors.danger)",
    "magic-duration": "用 AppDurations.*（lib/utils/durations.dart），不要写 Duration(milliseconds/seconds: 数字)",
    "magic-icon-size": "图标尺寸用 AppControlSizes.*（iconSm/iconMd/iconLg 或像素档位 sN），不要写裸数字",
    "card-decoration": "卡片 / 面板容器用 AppSurface，不要手写 Container + BoxDecoration（圆形/图片装饰可保留）",
    "cjk-literal": "UI 文案走 ARB（l10n），不要在代码里写中文串",
    "english-literal": "UI 文案走 ARB（l10n），不要在 Text/tooltip/hintText/labelText/semanticLabel 里写英文字面量（专有名词/示例值请标 health-guard: allow）",
    "ui-dart-io": "UI 层不要直接 import dart:io：平台判断用 PlatformUtils，本地文件检查用 local_file_utils / 对应 service",
    "doc-path": "文档里的反引号路径不存在（改名 / 删除后要同步文档）",
    "painter-should-repaint": "CustomPainter 的 paint 读取 AppColors 时，shouldRepaint 必须比较皮肤（不要固定返回 false），否则热切换后不重绘",
    "cached-app-color": "不要在字段 / 顶层变量里缓存 AppColors（改用 getter 或在 build 内读取），否则热切换后仍是旧颜色",
}


# ── git helpers ─────────────────────────────────────────────────────────────

def git(*args: str) -> str:
    res = subprocess.run(
        ["git", "-C", ROOT, *args],
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    if res.returncode != 0:
        raise RuntimeError(f"git {' '.join(args)} failed: {res.stderr.strip()}")
    return res.stdout


def parse_added_lines(diff_text: str):
    """Return {posix_path: [(line_no, content), ...]} for added lines."""
    result: dict[str, list[tuple[int, str]]] = defaultdict(list)
    current = None
    new_line = 0
    for raw in diff_text.splitlines():
        if raw.startswith("+++ b/"):
            current = raw[6:].strip()
            continue
        if raw.startswith("+++ /dev/null"):
            current = None
            continue
        if current is None:
            continue
        if raw.startswith("@@"):
            m = re.search(r"\+(\d+)(?:,\d+)?\s*@@", raw)
            if m:
                new_line = int(m.group(1))
            continue
        if raw.startswith("+") and not raw.startswith("+++"):
            result[current].append((new_line, raw[1:]))
            new_line += 1
        elif raw.startswith(" "):
            new_line += 1
    return result


def untracked_lines(paths) -> dict[str, list[tuple[int, str]]]:
    out = {}
    for rel in paths:
        full = os.path.join(ROOT, rel)
        try:
            with open(full, encoding="utf-8") as f:
                out[rel] = list(enumerate(f.read().splitlines(), 1))
        except OSError:
            continue
    return out


def full_lib_lines() -> dict[str, list[tuple[int, str]]]:
    out = {}
    for dp, dn, fns in os.walk(os.path.join(ROOT, "lib")):
        for fn in fns:
            if not fn.endswith(".dart"):
                continue
            full = os.path.join(dp, fn)
            rel = os.path.relpath(full, ROOT).replace("\\", "/")
            with open(full, encoding="utf-8", errors="ignore") as f:
                out[rel] = list(enumerate(f.read().splitlines(), 1))
    return out


# ── line rules ──────────────────────────────────────────────────────────────

def is_generated(path: str) -> bool:
    return path.endswith((".g.dart", ".freezed.dart")) or path.startswith("lib/l10n/")


def check_added_lines(changed: dict[str, list[tuple[int, str]]]):
    errors: list[tuple[str, str, int, str]] = []  # rule, path, line, snippet
    for path in sorted(changed):
        if not path.startswith("lib/") or not path.endswith(".dart"):
            continue
        if is_generated(path):
            continue
        lines = [c for _, c in changed[path]]
        for idx, (lineno, content) in enumerate(changed[path]):
            stripped = content.strip()
            if not stripped or stripped.startswith("//"):
                continue
            allow = ALLOW_MARK in content
            if not allow and idx > 0 and ALLOW_MARK in lines[idx - 1]:
                allow = True
            if allow:
                continue
            if not path.startswith(STYLE_SKIP_PREFIXES):
                if RAW_COLOR_RE.search(content):
                    errors.append(("raw-color", path, lineno, stripped[:120]))
                if TEXT_STYLE_RE.search(content):
                    errors.append(("inline-text-style", path, lineno, stripped[:120]))
                if INSETS_RE.search(content):
                    errors.append(("magic-insets", path, lineno, stripped[:120]))
                if RADIUS_RE.search(content):
                    errors.append(("magic-radius", path, lineno, stripped[:120]))
                if SIZED_GAP_RE.search(content) or (
                    idx > 0
                    and SIZED_LINE_RE.match(stripped)
                    and lines[idx - 1].rstrip().endswith("SizedBox(")
                ):
                    errors.append(("magic-sizing", path, lineno, stripped[:120]))
                indent = len(content) - len(content.lstrip())
                if indent <= 2 and CACHED_APP_COLOR_RE.match(stripped):
                    errors.append(("cached-app-color", path, lineno, stripped[:120]))
            in_cjk_scope = (
                path.startswith(CJK_SCOPE_PREFIXES) or path == "lib/main.dart"
            ) and path not in CJK_ALLOW_FILES
            if in_cjk_scope:
                code = content.split("//", 1)[0]
                for m in STR_LITERAL_RE.finditer(code):
                    if CJK_RE.search(m.group(0)):
                        errors.append(("cjk-literal", path, lineno, stripped[:120]))
                        break
            if path.startswith("lib/ui/"):
                code = content.split("//", 1)[0]
                m = ENGLISH_LITERAL_RE.search(code)
                if m and "$" not in m.group(1):
                    errors.append(("english-literal", path, lineno, stripped[:120]))
                if re.match(r"\s*import\s+['\"]dart:io['\"]", content):
                    errors.append(("ui-dart-io", path, lineno, stripped[:120]))
    return errors


# ── block rules: call-argument level ────────────────────────────────────────

BLOCK_RULES = {
    "dialog-style": (
        r"\bAlertDialog\s*\(",
        lambda line: "backgroundColor:" in line or "surfaceTintColor:" in line,
    ),
    "sheet-raw-style": (
        r"\bshowModalBottomSheet\s*(?:<[^>]+>)?\s*\(",
        lambda line: "shape:" in line
        or ("backgroundColor:" in line and "Colors.transparent" not in line),
    ),
    "danger-text-button": (
        r"\bTextButton\.styleFrom\s*\(",
        lambda line: "AppColors.danger" in line,
    ),
    "magic-duration": (
        r"\bDuration\s*\(",
        lambda line: bool(re.search(r"\b(?:milliseconds|seconds)\s*:\s*[1-9]", line)),
    ),
    "magic-icon-size": (
        r"\bIcon\s*\(",
        lambda line: bool(re.search(r"\bsize\s*:\s*[1-9]\d*(?:\.\d+)?", line)),
    ),
}


def _skip_string(src: str, i: int) -> int:
    quote = src[i]
    j = i + 1
    while j < len(src):
        ch = src[j]
        if ch == "\\":
            j += 2
            continue
        if ch == quote:
            return j + 1
        j += 1
    return j


def _depth_between(src: str, start: int, end: int) -> int:
    depth = 0
    i = start
    while i < end:
        ch = src[i]
        if ch in "'\"":
            i = _skip_string(src, i)
            continue
        if ch == "/" and i + 1 < len(src) and src[i + 1] == "/":
            nl = src.find("\n", i)
            i = len(src) if nl < 0 else nl
            continue
        if ch == "/" and i + 1 < len(src) and src[i + 1] == "*":
            e = src.find("*/", i + 2)
            i = len(src) if e < 0 else e + 2
            continue
        if ch in "([{":
            depth += 1
        elif ch in ")]}":
            depth -= 1
        i += 1
    return depth


def _find_call_blocks(src: str, call_re: re.Pattern):
    """Yield (open_idx, close_idx, start_line, end_line) for call arg lists."""
    for m in call_re.finditer(src):
        open_idx = m.end() - 1 if src[m.end() - 1] == "(" else src.find("(", m.start())
        if open_idx < 0:
            continue
        depth = 0
        j = open_idx
        while j < len(src):
            ch = src[j]
            if ch in "'\"":
                j = _skip_string(src, j)
                continue
            if ch == "/" and j + 1 < len(src) and src[j + 1] == "/":
                nl = src.find("\n", j)
                j = len(src) if nl < 0 else nl
                continue
            if ch == "/" and j + 1 < len(src) and src[j + 1] == "*":
                e = src.find("*/", j + 2)
                j = len(src) if e < 0 else e + 2
                continue
            if ch in "([{":
                depth += 1
            elif ch in ")]}":
                depth -= 1
                if depth == 0:
                    break
            j += 1
        yield (
            open_idx,
            j,
            src.count("\n", 0, open_idx) + 1,
            src.count("\n", 0, j) + 1,
        )


def _has_allow(lineno: int, content: str, full_lines) -> bool:
    if ALLOW_MARK in content:
        return True
    if lineno >= 2 and lineno - 2 < len(full_lines) and ALLOW_MARK in full_lines[lineno - 2]:
        return True
    return False


def check_block_rules(changed, full_map):
    """Rules that need the full call expression (direct arguments only)."""
    errors: list[tuple[str, str, int, str]] = []
    for path in sorted(changed):
        if not path.startswith("lib/") or not path.endswith(".dart"):
            continue
        if is_generated(path) or path.startswith(STYLE_SKIP_PREFIXES):
            continue
        full_lines = full_map.get(path)
        if not full_lines:
            continue
        src = "\n".join(full_lines)
        offsets = [0]
        for i, ch in enumerate(src):
            if ch == "\n":
                offsets.append(i + 1)
        added = changed[path]
        seen = set()
        for rule, (call_pat, match) in BLOCK_RULES.items():
            call_re = re.compile(call_pat)
            for open_idx, close_idx, start_line, end_line in _find_call_blocks(src, call_re):
                for lineno, content in added:
                    if lineno < start_line or lineno > end_line:
                        continue
                    if (rule, lineno) in seen:
                        continue
                    stripped = content.strip()
                    if not stripped or stripped.startswith("//"):
                        continue
                    if _has_allow(lineno, content, full_lines):
                        continue
                    hit = False
                    if lineno == start_line:
                        hit = bool(match(content))
                    elif lineno - 1 < len(offsets):
                        off = offsets[lineno - 1]
                        if open_idx < off < close_idx:
                            hit = _depth_between(src, open_idx + 1, off) == 0 and bool(match(content))
                    if hit:
                        seen.add((rule, lineno))
                        errors.append((rule, path, lineno, stripped[:120]))
    return errors


CARD_CONTAINER_RE = re.compile(r"\bContainer\s*\(")
CARD_DECO_RE = re.compile(r"\s*(?:const\s+)?BoxDecoration\s*\(")


def _match_paren(src: str, open_idx: int) -> int:
    depth = 0
    j = open_idx
    while j < len(src):
        ch = src[j]
        if ch in "'\"":
            j = _skip_string(src, j)
            continue
        if ch == "/" and j + 1 < len(src) and src[j + 1] == "/":
            nl = src.find("\n", j)
            j = len(src) if nl < 0 else nl
            continue
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
            if depth == 0:
                return j
        j += 1
    return -1


def _top_level_args(src: str, open_idx: int, close_idx: int):
    """Return {name: raw_value} for top-level named args; None if positional."""
    args = {}
    seg_start = open_idx + 1
    depth = 0
    i = open_idx + 1
    segments = []
    while i < close_idx:
        ch = src[i]
        if ch in "'\"":
            i = _skip_string(src, i)
            continue
        if ch == "/" and i + 1 < len(src) and src[i + 1] == "/":
            nl = src.find("\n", i)
            i = len(src) if nl < 0 else nl
            continue
        if ch in "([{":
            depth += 1
        elif ch in ")]}":
            depth -= 1
        elif ch == "," and depth == 0:
            segments.append((seg_start, i))
            seg_start = i + 1
        i += 1
    segments.append((seg_start, close_idx))
    for s, e in segments:
        raw = src[s:e]
        if not raw.strip() or not re.sub(r"//[^\n]*", "", raw).strip():
            continue
        m = re.match(r"\s*(?://[^\n]*\n\s*)*(\w+)\s*:\s*", raw)
        if not m:
            return None
        args[m.group(1)] = raw[m.end():].strip()
    return args


def check_card_decorations(changed, full_map):
    """Container(decoration: BoxDecoration(color/…, radius/border/shadow)) -> AppSurface."""
    errors: list[tuple[str, str, int, str]] = []
    for path in sorted(changed):
        if not path.startswith("lib/") or not path.endswith(".dart"):
            continue
        if is_generated(path) or path.startswith(STYLE_SKIP_PREFIXES):
            continue
        if path == "lib/ui/core/widgets/app_surface.dart":
            continue
        full_lines = full_map.get(path)
        if not full_lines:
            continue
        src = "\n".join(full_lines)
        added = changed[path]
        added_lines = dict(added)
        seen = set()
        for m in CARD_CONTAINER_RE.finditer(src):
            o = m.end() - 1
            c = _match_paren(src, o)
            if c < 0:
                continue
            start_line = src.count("\n", 0, m.start()) + 1
            end_line = src.count("\n", 0, c) + 1
            hits = [ln for ln in added_lines if start_line <= ln <= end_line]
            if not hits:
                continue
            args = _top_level_args(src, o, c)
            if not args or "decoration" not in args:
                continue
            deco = args["decoration"]
            if not CARD_DECO_RE.match(deco):
                continue
            d_open = deco.find("(")
            d_close = _match_paren(deco, d_open)
            if d_close < 0:
                continue
            d_args = _top_level_args(deco, d_open, d_close)
            if not d_args:
                continue
            if "shape" in d_args or "image" in d_args:
                continue
            if not ({"color", "gradient"} & set(d_args)):
                continue
            if not ({"borderRadius", "border", "boxShadow"} & set(d_args)):
                continue
            deco_hits = [ln for ln in hits if "BoxDecoration" in added_lines[ln]]
            ln = deco_hits[0] if deco_hits else min(hits)
            if ln in seen:
                continue
            if _has_allow(ln, added_lines[ln], full_lines):
                continue
            seen.add(ln)
            errors.append(("card-decoration", path, ln, added_lines[ln].strip()[:120]))
    return errors


CUSTOM_PAINTER_RE = re.compile(r"\bclass\s+(\w+)\s+extends\s+CustomPainter\b")
PAINT_RE = re.compile(r"\bvoid\s+paint\s*\(")
SHOULD_REPAINT_RE = re.compile(r"\bbool\s+shouldRepaint\s*\(")
_COMMENT_RE = re.compile(r"//[^\n]*|/\*.*?\*/", re.S)


def _match_brace(src: str, open_idx: int) -> int:
    depth = 0
    j = open_idx
    while j < len(src):
        ch = src[j]
        if ch in "'\"":
            j = _skip_string(src, j)
            continue
        if ch == "/" and j + 1 < len(src) and src[j + 1] == "/":
            nl = src.find("\n", j)
            j = len(src) if nl < 0 else nl
            continue
        if ch == "/" and j + 1 < len(src) and src[j + 1] == "*":
            e = src.find("*/", j + 2)
            j = len(src) if e < 0 else e + 2
            continue
        if ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0:
                return j
        j += 1
    return -1


def _method_body(src: str, sig: re.Match):
    """Return (start, end, kind, body) for a method whose regex ended at '('."""
    open_paren = src.find("(", sig.end() - 1)
    if open_paren < 0:
        return None
    close_paren = _match_paren(src, open_paren)
    if close_paren < 0:
        return None
    i = close_paren + 1
    while i < len(src) and src[i] in " \t\r\n":
        i += 1
    m = re.match(r"(?:async\s*\*?|sync\s*\*)\s*", src[i:])
    if m:
        i += m.end()
    if src.startswith("=>", i):
        end = src.find(";", i + 2)
        if end < 0:
            return None
        return sig.start(), end, "arrow", src[i + 2:end]
    if i < len(src) and src[i] == "{":
        end = _match_brace(src, i)
        if end < 0:
            return None
        return sig.start(), end, "block", src[i + 1:end]
    return None


def _is_fixed_false(kind: str, body: str) -> bool:
    cleaned = _COMMENT_RE.sub("", body)
    cleaned = re.sub(r"\s+", " ", cleaned).strip().rstrip(";").strip()
    if kind == "arrow":
        return cleaned == "false"
    return cleaned == "return false"


def check_painter_should_repaint(changed, full_map):
    """Flag CustomPainters whose paint reads AppColors but never repaints on skin change."""
    errors: list[tuple[str, str, int, str]] = []
    for path in sorted(changed):
        if not path.startswith("lib/") or not path.endswith(".dart"):
            continue
        if is_generated(path) or path.startswith(STYLE_SKIP_PREFIXES):
            continue
        full_lines = full_map.get(path)
        if not full_lines:
            continue
        added_set = {ln for ln, _ in changed[path]}
        if not added_set:
            continue
        src = "\n".join(full_lines)
        for m in CUSTOM_PAINTER_RE.finditer(src):
            brace = src.find("{", m.end())
            if brace < 0:
                continue
            close = _match_brace(src, brace)
            if close < 0:
                continue
            start_line = src.count("\n", 0, brace) + 1
            end_line = src.count("\n", 0, close) + 1
            if not any(start_line <= ln <= end_line for ln in added_set):
                continue
            pm = PAINT_RE.search(src, brace, close)
            sm = SHOULD_REPAINT_RE.search(src, brace, close)
            if not pm or not sm:
                continue
            paint_span = _method_body(src, pm)
            if not paint_span or "AppColors." not in paint_span[3]:
                continue
            repaint_span = _method_body(src, sm)
            if not repaint_span or not _is_fixed_false(repaint_span[2], repaint_span[3]):
                continue
            line_no = src.count("\n", 0, repaint_span[0]) + 1
            if line_no - 1 < len(full_lines) and _has_allow(
                line_no, full_lines[line_no - 1], full_lines
            ):
                continue
            errors.append(
                (
                    "painter-should-repaint",
                    path,
                    line_no,
                    f"{m.group(1)}: shouldRepaint 固定 false 但 paint 使用 AppColors",
                )
            )
    return errors


# ── docs path check ─────────────────────────────────────────────────────────

def doc_files() -> list[str]:
    files = []
    for rel in DOC_SCAN_FILES:
        if os.path.exists(os.path.join(ROOT, rel)):
            files.append(rel)
    for base in DOC_SCAN_GLOBS:
        full = os.path.join(ROOT, base)
        if not os.path.exists(full):
            continue
        if os.path.isfile(full):
            files.append(base)
            continue
        for dp, dn, fns in os.walk(full):
            rel_dp = os.path.relpath(dp, ROOT).replace("\\", "/")
            if rel_dp.startswith("docs/archive"):
                continue
            for fn in fns:
                if fn.endswith((".md", ".mdc")):
                    files.append(posixpath.join(rel_dp, fn))
    return sorted(set(files))


_BASENAME_CACHE: set[str] | None = None


def _repo_basenames() -> set[str]:
    global _BASENAME_CACHE
    if _BASENAME_CACHE is None:
        names: set[str] = set()
        for dp, dn, fns in os.walk(ROOT):
            rel = os.path.relpath(dp, ROOT).replace("\\", "/")
            if rel.split("/")[0] in (".git", "build", ".dart_tool", "ios", "android") or rel.startswith("docs/archive"):
                dn[:] = []
                continue
            dn[:] = [d for d in dn if d not in (".git", "build", ".dart_tool")]
            for fn in fns:
                names.add(fn)
        _BASENAME_CACHE = names
    return _BASENAME_CACHE


def path_exists(token: str) -> bool:
    candidates = (
        os.path.join(ROOT, token),
        os.path.join(ROOT, "lib", token),
        os.path.join(ROOT, "docs", token),
    )
    if any(os.path.exists(c) for c in candidates):
        return True
    # 文档里常只写裸文件名（如 app_text_styles.dart）；只要仓库里有同名文件即视为可解析。
    if "/" not in token:
        return token in _repo_basenames()
    return False


def check_doc_paths():
    errors: list[tuple[str, str, int, str]] = []
    for rel in doc_files():
        full = os.path.join(ROOT, rel)
        with open(full, encoding="utf-8", errors="ignore") as f:
            lines = f.read().splitlines()
        for lineno, line in enumerate(lines, 1):
            if ALLOW_MARK in line:
                continue
            for m in DOC_PATH_RE.finditer(line):
                token = m.group(1).strip()
                if any(ch in token for ch in ("*", "<", ">", "{")):
                    continue
                if token.startswith(("http", "package:", "dart:", "/", "~")):
                    continue
                if not path_exists(token):
                    errors.append(("doc-path", rel, lineno, token))
            for m in MD_LINK_RE.finditer(line):
                target = m.group(1).strip().split("#")[0]
                if not target or target.startswith(("http", "mailto:", "/")):
                    continue
                if target.endswith((".png", ".jpg", ".svg", ".gif", ".pdf")):
                    continue
                resolved = posixpath.normpath(
                    posixpath.join(posixpath.dirname(rel), target)
                )
                if not os.path.exists(os.path.join(ROOT, resolved)):
                    errors.append(("doc-path", rel, lineno, target))
    return errors


# ── warnings: orphan files & duplicate bodies ───────────────────────────────

FUNC_DEF_RE = re.compile(
    r"^\s*(?:@\w+(?:\([^)]*\))?\s+)*"
    r"(?:static\s+|external\s+|abstract\s+)*"
    r"(?:[\w<>,?.\s]+\s+)?(\w+)\s*\([^;{}]*\)\s*(?:async\s*\*?\s*)?(?:=>|\{)"
)
NON_LOGIC_NAMES = {
    "build", "createState", "initState", "dispose", "didUpdateWidget",
    "didChangeDependencies", "deactivate", "toString", "fromJson", "toJson",
    "copyWith", "hashCode", "==", "operator",
}


def extract_functions(lines: list[str]):
    """Yield (name, start_line_no, normalized_body) for {...} functions."""
    n = len(lines)
    i = 0
    while i < n:
        line = lines[i]
        m = FUNC_DEF_RE.match(line)
        if not m or line.strip().startswith(("//", "*", "/*", "return ")):
            i += 1
            continue
        name = m.group(1)
        if name in ("if", "for", "while", "switch", "catch", "return"):
            i += 1
            continue
        # find opening brace
        j = i
        while j < n and "{" not in lines[j]:
            if "=>" in lines[j] or ";" in lines[j]:
                break
            j += 1
        if j >= n or "{" not in lines[j]:
            i += 1
            continue
        depth = 0
        body = []
        k = j
        started = False
        while k < n:
            body.append(lines[k])
            depth += lines[k].count("{") - lines[k].count("}")
            if "{" in lines[k]:
                started = True
            if started and depth <= 0:
                break
            k += 1
        norm = re.sub(r"\s+", " ", "\n".join(body)).strip()
        if len(norm) >= 40 and name not in NON_LOGIC_NAMES:
            yield name, i + 1, norm
        i = k + 1


def check_warnings(changed_files: set[str], changed_only: bool):
    warnings: list[tuple[str, str]] = []

    # 1) orphan new files
    lib_files = []
    lib_sources: dict[str, str] = {}
    for dp, dn, fns in os.walk(os.path.join(ROOT, "lib")):
        for fn in fns:
            if fn.endswith(".dart"):
                full = os.path.join(dp, fn)
                rel = os.path.relpath(full, ROOT).replace("\\", "/")
                lib_files.append(rel)
                with open(full, encoding="utf-8", errors="ignore") as f:
                    lib_sources[rel] = f.read()
    imported_stems = set()
    import_re = re.compile(r"""^\s*(?:import|export|part)\s+['"]([^'"]+)['"]""", re.M)
    for rel, src in lib_sources.items():
        for m in import_re.finditer(src):
            uri = m.group(1)
            stem = posixpath.basename(uri).replace(".dart", "")
            imported_stems.add(stem)
    new_files = set()
    if changed_only:
        for rel in changed_files:
            if rel.startswith("lib/") and rel.endswith(".dart"):
                new_files.add(rel)
    else:
        for rel in lib_files:
            if rel.startswith("lib/") and rel.endswith(".dart"):
                new_files.add(rel)
    for rel in sorted(new_files):
        if is_generated(rel) or rel == "lib/main.dart":
            continue
        stem = posixpath.basename(rel).replace(".dart", "")
        if stem not in imported_stems:
            warnings.append(("orphan-file", f"{rel} (no other lib file imports it)"))
        if rel.endswith("_test.dart"):
            continue

    # 2) duplicate function bodies (>= 5 lines) touching changed files
    body_map: dict[str, list[tuple[str, int, str]]] = defaultdict(list)
    for rel in lib_files:
        if is_generated(rel):
            continue
        with open(os.path.join(ROOT, rel), encoding="utf-8", errors="ignore") as f:
            lines = f.read().splitlines()
        for name, line_no, norm in extract_functions(lines):
            if norm.count(";") < 1 or len(norm) < 80:
                continue
            body_map[norm].append((rel, line_no, name))
    reported = 0
    for norm, entries in body_map.items():
        if len(entries) < 2 or reported >= 12:
            continue
        if not any(e[0] in changed_files for e in entries):
            continue
        names = {e[2] for e in entries}
        if len(names) == 1 and names.issubset({"build"}):
            continue
        first = entries[0]
        others = ", ".join(f"{r}:{ln} ({n})" for r, ln, n in entries[1:3])
        warnings.append(
            ("duplicate-logic", f"{first[0]}:{first[1]} ({first[2]}) same body as {others}")
        )
        reported += 1
    return warnings


# ── main ────────────────────────────────────────────────────────────────────

def main() -> int:
    parser = argparse.ArgumentParser(description="C.O.L.O.R. health guard")
    parser.add_argument("--base", help="git ref to diff against (default: HEAD)")
    parser.add_argument("--full", action="store_true", help="scan whole lib/")
    args = parser.parse_args()

    try:
        if args.full:
            changed = full_lib_lines()
            full_map = {rel: [c for _, c in lines] for rel, lines in changed.items()}
            base_desc = "full scan"
            changed_only = False
        else:
            base = args.base or "HEAD"
            diff = git("diff", "--unified=0", "--no-color", "--no-ext-diff", base, "--", "lib")
            changed = parse_added_lines(diff)
            untracked = git("ls-files", "--others", "--exclude-standard", "--", "lib").splitlines()
            for rel, lines in untracked_lines(untracked).items():
                changed.setdefault(rel, []).extend(lines)
            full_map = {}
            for rel in changed:
                try:
                    with open(os.path.join(ROOT, rel), encoding="utf-8", errors="ignore") as f:
                        full_map[rel] = f.read().splitlines()
                except OSError:
                    continue
            base_desc = base
            changed_only = True
    except RuntimeError as exc:
        print(f"[health-guard] {exc}", file=sys.stderr)
        return 2

    errors = check_added_lines(changed)
    errors += check_block_rules(changed, full_map)
    errors += check_card_decorations(changed, full_map)
    errors += check_painter_should_repaint(changed, full_map)
    errors += check_doc_paths()
    warnings = check_warnings(set(changed.keys()), changed_only)

    total_lines = sum(len(v) for v in changed.values())
    print(
        f"[health-guard] base={base_desc} | changed lines={total_lines} in {len(changed)} file(s)"
    )
    for rule, path, line, snippet in sorted(errors, key=lambda x: (x[0], x[1], x[2])):
        print(f"ERROR [{rule}] {path}:{line}  {snippet}  -> {RULES.get(rule, '')}")
    for kind, msg in warnings:
        print(f"WARN  [{kind}] {msg}")

    err_count = len(errors)
    print(f"[health-guard] errors={err_count} warnings={len(warnings)}")
    return 1 if err_count else 0


if __name__ == "__main__":
    raise SystemExit(main())
