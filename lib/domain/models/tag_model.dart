/// Icon type for tags
enum TagIconType {
  svg, // Remote SVG URL
  emoji, // Emoji or character string
  flutter_icon, // Flutter built-in icon
}

/// Canonical tag name used for storage and comparisons.
///
/// Tags are stored without a leading `#`; the UI adds the `#` only for display.
/// Old data (and AI tool calls) may still include one or more leading `#`s or
/// stray whitespace, so every entry point normalizes through this function.
String normalizeTagName(String raw) {
  var name = raw.trim();
  while (name.startsWith('#') || name.startsWith('＃')) {
    name = name.substring(1).trim();
  }
  return name;
}

/// Normalizes a tag list and removes duplicates (case-insensitive), keeping
/// the first occurrence.
List<String> normalizeTagList(Iterable<dynamic>? raw) {
  final result = <String>[];
  final seen = <String>{};
  if (raw == null) return result;
  for (final item in raw) {
    if (item == null) continue;
    final name = normalizeTagName(item.toString());
    if (name.isEmpty) continue;
    if (seen.add(name.toLowerCase())) {
      result.add(name);
    }
  }
  return result;
}

/// Display form of a tag name, with exactly one leading `#`.
String displayTagName(String name) {
  final normalized = normalizeTagName(name);
  return normalized.isEmpty ? '' : '#$normalized';
}

final RegExp _fencedCodeBlockForTags = RegExp(r'```[\s\S]*?```|~~~[\s\S]*?~~~');
final RegExp _markdownLinkOrImageForTags = RegExp(r'!?\[[^\]]*\]\([^)]*\)');
final RegExp _rawUrlForTags = RegExp(r'https?://\S+');
final RegExp _inlineHashtagRegex = RegExp(
  r'(?:^|(?<![#＃&/A-Za-z0-9_＿]))[#＃]([\p{L}\p{N}_＿-]+)',
  unicode: true,
  multiLine: true,
);

/// Extracts inline `#标签` / `＃标签` tokens from plain text or Markdown while
/// ignoring Markdown headings (`# Heading`), URLs (`https://...#anchor`), and
/// fenced code blocks. Returns normalized, deduplicated tag names without `#`.
List<String> extractHashtagsFromText(String text) {
  if (text.trim().isEmpty) return const [];
  final unescaped = text.replaceAllMapped(
    RegExp(r'\\([#＃][^\s#＃])'),
    (m) => m.group(1)!,
  );
  final cleaned = unescaped
      .replaceAll(_fencedCodeBlockForTags, ' ')
      .replaceAll(_markdownLinkOrImageForTags, ' ')
      .replaceAll(_rawUrlForTags, ' ');
  final matches = _inlineHashtagRegex
      .allMatches(cleaned)
      .map((m) => m.group(1) ?? '')
      .where((t) => t.isNotEmpty);
  return normalizeTagList(matches);
}

RegExp _hashtagTokenPattern(String name) => RegExp(
      '(^|(?<![#＃&/A-Za-z0-9_＿]))([#＃])${RegExp.escape(name)}'
      '(?![\\p{L}\\p{N}_＿-])',
      unicode: true,
      multiLine: true,
    );

/// Replaces the inline `#oldName` hashtag token with `#newName` in card text
/// (including full-width `＃`), respecting tag-name boundaries. Used when a
/// tag is renamed.
String renameHashtagInText(String text, String oldName, String newName) {
  final oldNorm = normalizeTagName(oldName);
  final newNorm = normalizeTagName(newName);
  if (text.isEmpty || oldNorm.isEmpty || newNorm.isEmpty) return text;
  final pattern = _hashtagTokenPattern(oldNorm);
  return text.replaceAllMapped(pattern, (match) {
    final prefix = match.group(1) ?? '';
    final marker = match.group(2) ?? '#';
    return '$prefix$marker$newNorm';
  });
}

/// Removes the inline `#name` hashtag token from [text]. Used when a tag is
/// deleted so it does not come back from the card body.
String removeHashtagFromText(String text, String name) {
  final norm = normalizeTagName(name);
  if (text.isEmpty || norm.isEmpty) return text;
  return text.replaceAll(_hashtagTokenPattern(norm), '');
}

/// Represents a tag with name and optional icon
class TagModel {
  final String name;
  final String? icon; // Icon identifier (remote SVG URL or emoji)
  final TagIconType? iconType; // Type of icon from API

  TagModel({
    required String name,
    this.icon,
    this.iconType,
  }) : name = normalizeTagName(name);

  factory TagModel.fromJson(Map<String, dynamic> json) {
    final iconStr = json['icon'] as String?;
    TagIconType? iconType;

    if (json['icon_type'] != null) {
      final typeStr = json['icon_type'] as String;
      iconType = TagIconType.values.firstWhere(
        (e) => e.name == typeStr,
        orElse: () => TagIconType.emoji,
      );
    }

    return TagModel(
      name: json['name'] as String? ?? '',
      icon: iconStr,
      iconType: iconType,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      if (icon != null) 'icon': icon,
      if (iconType != null) 'icon_type': iconType!.name,
    };
  }
}
