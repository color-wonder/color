/// 文本转义工具：HTML 模板与 XML 序列化共用，不要在服务里再写私有副本。

String _escape(String text, String apostrophe) {
  return text
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", apostrophe);
}

/// HTML 文本转义（单引号输出 `&#39;`）。
String escapeHtml(String text) => _escape(text, '&#39;');

/// XML 文本转义（单引号输出 `&apos;`）。
String escapeXml(String text) => _escape(text, '&apos;');
