import 'dart:convert';

/// Collapses a card's stored text into a compact preview: normalizes line
/// endings, collapses runs of blank lines into one paragraph break, drops
/// leading/trailing blank lines and trims trailing spaces. Keeping one empty
/// line preserves paragraph separation without large empty gaps.
String compactCardPreviewText(String input) {
  final normalized = input.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final lines = <String>[];
  var pendingBlank = false;
  for (final rawLine in normalized.split('\n')) {
    if (rawLine.trim().isEmpty) {
      if (lines.isNotEmpty) pendingBlank = true;
      continue;
    }
    if (pendingBlank) {
      lines.add('');
      pendingBlank = false;
    }
    lines.add(rawLine.trimRight());
  }
  return lines.join('\n');
}

/// Extracts plain preview text from a stored Quill rich-content JSON string.
/// Returns null when the value is missing or not a valid delta list.
String? richContentPreviewText(String? richJson) {
  if (richJson == null || richJson.trim().isEmpty) return null;
  try {
    final decoded = jsonDecode(richJson);
    if (decoded is! List) return null;
    final buffer = StringBuffer();
    for (final op in decoded) {
      if (op is! Map) continue;
      final insert = op['insert'];
      if (insert is String) buffer.write(insert);
    }
    return compactCardPreviewText(
      buffer.toString().replaceAll('\uFFFC', ''),
    );
  } catch (_) {
    return null;
  }
}
