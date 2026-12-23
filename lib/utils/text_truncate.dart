// 文本截断工具：多处摘要输出共用，不要在技能或服务里再写私有 `_truncate`。

/// 超过 [maxChars] 个字符时截断并在末尾补省略号 `…`。
String truncateText(String text, int maxChars) {
  if (text.length <= maxChars) return text;
  return '${text.substring(0, maxChars)}…';
}
