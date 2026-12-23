/// Mood diary data model: daily cards composed of timestamped mood entries.
///
/// Each record stores a snapshot of the chosen mood (id / emoji / name /
/// category) so editing or deleting a custom mood never rewrites history.
enum MoodCategory { happy, calm, sad, angry, fear, tired }

MoodCategory moodCategoryFromName(String? raw) {
  for (final category in MoodCategory.values) {
    if (category.name == raw) return category;
  }
  return MoodCategory.calm;
}

class CustomMood {
  const CustomMood({
    required this.id,
    required this.name,
    required this.emoji,
    required this.category,
  });

  final String id;
  final String name;
  final String emoji;
  final MoodCategory category;

  factory CustomMood.fromJson(Map<String, dynamic> json) {
    return CustomMood(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      emoji: json['emoji']?.toString() ?? '🙂',
      category: moodCategoryFromName(json['category']?.toString()),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'category': category.name,
      };
}

class MoodRecord {
  const MoodRecord({
    required this.id,
    required this.dayKey,
    required this.timestampMs,
    required this.moodId,
    required this.name,
    required this.emoji,
    required this.category,
    this.content = '',
  });

  final String id;

  /// Natural local calendar day key (`yyyy-MM-dd`, starting at 00:00) this
  /// entry belongs to, unaffected by the custom day-start setting.
  final String dayKey;

  /// Physical local timestamp in milliseconds; drives time display and order.
  final int timestampMs;

  /// Default mood id (`default_<category>_<index>`) or custom mood id.
  final String moodId;
  final String name;
  final String emoji;
  final MoodCategory category;
  final String content;

  DateTime get time => DateTime.fromMillisecondsSinceEpoch(timestampMs);

  /// Display label joining the mood name and emoji (`开心 😄`).
  String get displayLabel {
    final emoji = this.emoji.trim();
    final name = this.name.trim();
    if (emoji.isEmpty) return name;
    return '$name $emoji';
  }

  MoodRecord copyWith({
    String? dayKey,
    int? timestampMs,
    String? moodId,
    String? name,
    String? emoji,
    MoodCategory? category,
    String? content,
  }) {
    return MoodRecord(
      id: id,
      dayKey: dayKey ?? this.dayKey,
      timestampMs: timestampMs ?? this.timestampMs,
      moodId: moodId ?? this.moodId,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      category: category ?? this.category,
      content: content ?? this.content,
    );
  }

  factory MoodRecord.fromJson(Map<String, dynamic> json) {
    return MoodRecord(
      id: json['id']?.toString() ?? '',
      dayKey: json['day_key']?.toString() ?? '',
      timestampMs: (json['timestamp_ms'] as num?)?.toInt() ?? 0,
      moodId: json['mood_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      emoji: json['emoji']?.toString() ?? '',
      category: moodCategoryFromName(json['category']?.toString()),
      content: json['content']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'day_key': dayKey,
        'timestamp_ms': timestampMs,
        'mood_id': moodId,
        'name': name,
        'emoji': emoji,
        'category': category.name,
        'content': content,
      };
}

class MoodDiaryData {
  const MoodDiaryData({
    this.customMoods = const [],
    this.records = const [],
  });

  final List<CustomMood> customMoods;
  final List<MoodRecord> records;

  factory MoodDiaryData.fromJson(Map<String, dynamic> json) {
    final customRaw = json['custom_moods'];
    final recordRaw = json['records'];
    return MoodDiaryData(
      customMoods: customRaw is List
          ? customRaw
              .whereType<Map>()
              .map(
                (e) => CustomMood.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .where((mood) => mood.id.isNotEmpty && mood.name.isNotEmpty)
              .toList()
          : const [],
      records: recordRaw is List
          ? recordRaw
              .whereType<Map>()
              .map(
                (e) => MoodRecord.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .where((record) => record.id.isNotEmpty && record.dayKey.isNotEmpty)
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'version': 1,
        'custom_moods': customMoods.map((mood) => mood.toJson()).toList(),
        'records': records.map((record) => record.toJson()).toList(),
      };
}
