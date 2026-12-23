/// Default visual asset bindings for built-in companion characters.
///
/// Centralizes bundled Flutter asset paths and legacy DiceBear seed mappings so
/// character seeding, upgrade migrations, and fallback styling stay consistent
/// across all locales.
class DefaultCharacterVisualSpec {
  const DefaultCharacterVisualSpec({
    required this.id,
    required this.legacyAvatarSeed,
    this.avatarAsset,
    this.chatBackgroundAsset,
  });

  final String id;
  final String legacyAvatarSeed;
  final String? avatarAsset;
  final String? chatBackgroundAsset;
}

abstract final class DefaultCharacterVisuals {
  static const String mentorId = '2';
  static const String auntieId = '3';
  static const String moonlightId = '4';
  static const String bestieId = '5';
  static const String counselorId = 'counselor';

  static const String elonMuskPerspectiveName = 'elon-musk-perspective';
  static const String mungerPerspectiveName = 'munger-perspective';

  /// Bundled watercolor visuals for imported skill characters, keyed by
  /// normalized skill name (slug). Imported skill characters get numeric IDs,
  /// so they cannot be keyed by [byId].
  static const Map<String, DefaultCharacterVisualSpec> skillVisualsByName = {
    elonMuskPerspectiveName: DefaultCharacterVisualSpec(
      id: elonMuskPerspectiveName,
      legacyAvatarSeed: 'skill-elon-musk-perspective',
      avatarAsset: 'assets/characters/elon_musk_perspective_avatar.jpg',
      chatBackgroundAsset: 'assets/characters/elon_musk_perspective_bg.jpg',
    ),
    mungerPerspectiveName: DefaultCharacterVisualSpec(
      id: mungerPerspectiveName,
      legacyAvatarSeed: 'skill-munger-perspective',
      avatarAsset: 'assets/characters/munger_perspective_avatar.jpg',
      chatBackgroundAsset: 'assets/characters/munger_perspective_bg.jpg',
    ),
  };

  static const Map<String, DefaultCharacterVisualSpec> byId = {
    mentorId: DefaultCharacterVisualSpec(
      id: mentorId,
      legacyAvatarSeed: '9',
      avatarAsset: 'assets/characters/mentor_avatar.jpg',
      chatBackgroundAsset: 'assets/characters/mentor_bg.jpg',
    ),
    auntieId: DefaultCharacterVisualSpec(
      id: auntieId,
      legacyAvatarSeed: '18',
      avatarAsset: 'assets/characters/auntie_avatar.jpg',
      chatBackgroundAsset: 'assets/characters/auntie_bg.jpg',
    ),
    moonlightId: DefaultCharacterVisualSpec(
      id: moonlightId,
      legacyAvatarSeed: '3',
      avatarAsset: 'assets/characters/moonlight_avatar.jpg',
      chatBackgroundAsset: 'assets/characters/moonlight_bg.jpg',
    ),
    bestieId: DefaultCharacterVisualSpec(
      id: bestieId,
      legacyAvatarSeed: '5',
      avatarAsset: 'assets/characters/bestie_avatar.jpg',
      chatBackgroundAsset: 'assets/characters/bestie_bg.jpg',
    ),
    counselorId: DefaultCharacterVisualSpec(
      id: counselorId,
      legacyAvatarSeed: '14',
      avatarAsset: 'assets/characters/counselor_avatar.jpg',
      chatBackgroundAsset: 'assets/characters/counselor_bg.jpg',
    ),
  };

  static DefaultCharacterVisualSpec? forId(String? id) {
    if (id == null) return null;
    return byId[id];
  }

  static DefaultCharacterVisualSpec? forSkillName(String? name) {
    if (name == null) return null;
    return skillVisualsByName[name.trim().toLowerCase()];
  }

  static String? avatarAssetFor(String? id) => forId(id)?.avatarAsset;

  static String? chatBackgroundAssetFor(String? id) =>
      forId(id)?.chatBackgroundAsset;

  static String? avatarAssetForSkillName(String? name) =>
      forSkillName(name)?.avatarAsset;

  static String? chatBackgroundAssetForSkillName(String? name) =>
      forSkillName(name)?.chatBackgroundAsset;

  static List<String> get bundledAssetPaths => [
        for (final spec in [...byId.values, ...skillVisualsByName.values]) ...[
          if (spec.avatarAsset != null) spec.avatarAsset!,
          if (spec.chatBackgroundAsset != null) spec.chatBackgroundAsset!,
        ],
      ];
}
