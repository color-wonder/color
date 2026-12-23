/// A standalone AI-generated summary.
///
/// Summaries are stored outside the card timeline and are not tagged; they can
/// be viewed, edited, deleted and regenerated from the Summary tab.
class SummaryRecord {
  const SummaryRecord({
    required this.id,
    required this.ruleId,
    required this.ruleName,
    required this.title,
    required this.content,
    required this.periodStart,
    required this.periodEnd,
    required this.occurrence,
    required this.generatedAt,
    required this.updatedAt,
    this.richContent,
    this.sourceCount = 0,
    this.sourceCardIds = const [],
  });

  final String id;
  final String ruleId;
  final String ruleName;
  final String title;
  final String content;
  final String? richContent;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime occurrence;
  final DateTime generatedAt;
  final DateTime updatedAt;
  final int sourceCount;
  final List<String> sourceCardIds;

  String get periodLabel {
    String ymd(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final start = ymd(periodStart);
    final end = ymd(periodEnd);
    return start == end ? start : '$start ~ $end';
  }

  String get updatedAtLabel {
    final d = updatedAt.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }

  SummaryRecord copyWith({
    String? ruleName,
    String? title,
    String? content,
    String? richContent,
    DateTime? updatedAt,
    int? sourceCount,
    List<String>? sourceCardIds,
  }) {
    return SummaryRecord(
      id: id,
      ruleId: ruleId,
      ruleName: ruleName ?? this.ruleName,
      title: title ?? this.title,
      content: content ?? this.content,
      richContent: richContent ?? this.richContent,
      periodStart: periodStart,
      periodEnd: periodEnd,
      occurrence: occurrence,
      generatedAt: generatedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sourceCount: sourceCount ?? this.sourceCount,
      sourceCardIds: sourceCardIds ?? this.sourceCardIds,
    );
  }

  Map<String, dynamic> toJson() => {
        'version': 1,
        'id': id,
        'ruleId': ruleId,
        'ruleName': ruleName,
        'title': title,
        'content': content,
        if (richContent != null) 'richContent': richContent,
        'periodStart': periodStart.toIso8601String(),
        'periodEnd': periodEnd.toIso8601String(),
        'occurrence': occurrence.toIso8601String(),
        'generatedAt': generatedAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'sourceCount': sourceCount,
        'sourceCardIds': sourceCardIds,
      };

  static DateTime _parseDate(Object? value, {DateTime? fallback}) {
    if (value is DateTime) return value;
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
    }
    return fallback ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  static SummaryRecord? tryFromJson(Map<String, dynamic> json) {
    final id = json['id'] is String ? (json['id'] as String).trim() : '';
    if (id.isEmpty) return null;
    final now = DateTime.now();
    final generatedAt = _parseDate(json['generatedAt'], fallback: now);
    final occurrence = _parseDate(json['occurrence'], fallback: generatedAt);
    return SummaryRecord(
      id: id,
      ruleId: json['ruleId'] is String ? json['ruleId'] as String : 'custom',
      ruleName: json['ruleName'] is String ? json['ruleName'] as String : '',
      title: json['title'] is String ? json['title'] as String : '',
      content: json['content'] is String ? json['content'] as String : '',
      richContent:
          json['richContent'] is String ? json['richContent'] as String : null,
      periodStart: _parseDate(json['periodStart'], fallback: occurrence),
      periodEnd: _parseDate(json['periodEnd'], fallback: occurrence),
      occurrence: occurrence,
      generatedAt: generatedAt,
      updatedAt: _parseDate(json['updatedAt'], fallback: generatedAt),
      sourceCount: json['sourceCount'] is int ? json['sourceCount'] as int : 0,
      sourceCardIds: (json['sourceCardIds'] is List)
          ? (json['sourceCardIds'] as List)
              .whereType<String>()
              .toList(growable: false)
          : const [],
    );
  }
}
