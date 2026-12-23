import 'package:color/domain/models/mood_models.dart';
import 'package:color/l10n/app_localizations_ext.dart';

/// A selectable mood shown in the picker (default or custom).
class MoodOption {
  const MoodOption({
    required this.id,
    required this.name,
    required this.emoji,
    required this.category,
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String emoji;
  final MoodCategory category;
  final bool isCustom;
}

const Map<MoodCategory, List<String>> _defaultEmojis = {
  MoodCategory.happy: ['😊', '🤩', '😋', '🥹'],
  MoodCategory.calm: ['😌', '😇', '🙂', '🤗'],
  MoodCategory.sad: ['😢', '😞', '🥺', '😔'],
  MoodCategory.angry: ['😠', '😤', '😒', '😖'],
  MoodCategory.fear: ['😨', '😰', '😬', '😟'],
  MoodCategory.tired: ['😩', '😪', '🥱', '🫠'],
};

List<String> _splitNames(String raw) {
  return raw
      .split(RegExp(r'[,，]'))
      .map((name) => name.trim())
      .where((name) => name.isNotEmpty)
      .toList(growable: false);
}

/// Builds the six default mood groups (four moods each) in the active locale.
List<MoodOption> defaultMoodOptions(AppLocalizationsExt l10n) {
  final rawByCategory = <MoodCategory, String>{
    MoodCategory.happy: l10n.moodDefaultHappy,
    MoodCategory.calm: l10n.moodDefaultCalm,
    MoodCategory.sad: l10n.moodDefaultSad,
    MoodCategory.angry: l10n.moodDefaultAngry,
    MoodCategory.fear: l10n.moodDefaultFear,
    MoodCategory.tired: l10n.moodDefaultTired,
  };
  final result = <MoodOption>[];
  for (final category in MoodCategory.values) {
    final names = _splitNames(rawByCategory[category] ?? '');
    final emojis = _defaultEmojis[category] ?? const ['🙂'];
    final count = names.length;
    for (var i = 0; i < count; i++) {
      result.add(
        MoodOption(
          id: 'default_${category.name}_$i',
          name: names[i],
          emoji: emojis[i % emojis.length],
          category: category,
        ),
      );
    }
  }
  return result;
}

List<MoodOption> customMoodOptions(List<CustomMood> customs) {
  return [
    for (final mood in customs)
      MoodOption(
        id: mood.id,
        name: mood.name,
        emoji: mood.emoji,
        category: mood.category,
        isCustom: true,
      ),
  ];
}

String moodWeekdayShort(AppLocalizationsExt l10n, int weekday) {
  return switch (weekday) {
    DateTime.monday => l10n.calendarShortMon,
    DateTime.tuesday => l10n.calendarShortTue,
    DateTime.wednesday => l10n.calendarShortWed,
    DateTime.thursday => l10n.calendarShortThu,
    DateTime.friday => l10n.calendarShortFri,
    DateTime.saturday => l10n.calendarShortSat,
    _ => l10n.calendarShortSun,
  };
}

String moodCategoryLabel(AppLocalizationsExt l10n, MoodCategory category) {
  return switch (category) {
    MoodCategory.happy => l10n.moodCategoryHappy,
    MoodCategory.calm => l10n.moodCategoryCalm,
    MoodCategory.sad => l10n.moodCategorySad,
    MoodCategory.angry => l10n.moodCategoryAngry,
    MoodCategory.fear => l10n.moodCategoryFear,
    MoodCategory.tired => l10n.moodCategoryTired,
  };
}

/// Emoji choices offered when creating a custom mood.
const List<String> moodCustomEmojiChoices = [
  '😊', '😄', '😁', '🥰', '😍', '🤩', '😎', '🙂', '😌', '😇',
  '🤗', '🤔', '😐', '😶', '🙃', '😴', '🥱', '😪', '😢', '😭',
  '😞', '😔', '😟', '😕', '😣', '😖', '😫', '😩', '😤', '😠',
  '😡', '🤬', '😰', '😨', '😱', '😬', '🫠', '🫥', '🥹', '🤯',
];
