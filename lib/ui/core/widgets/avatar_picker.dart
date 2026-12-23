import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/widgets/character_avatar.dart';
import 'package:color/ui/core/widgets/dicebear_avatar.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

/// Default seed words used to generate random DiceBear avatars.
const _seedPool = [
  'Felix',
  'Luna',
  'Milo',
  'Aria',
  'Leo',
  'Nova',
  'Kai',
  'Zoe',
  'Finn',
  'Iris',
  'Sage',
  'Ember',
  'Atlas',
  'Cleo',
  'Orion',
  'Jade',
  'River',
  'Skye',
  'Wren',
  'Aspen',
  'Cedar',
  'Maple',
  'Storm',
  'Blaze',
  'Coral',
  'Dusk',
  'Echo',
  'Frost',
  'Glow',
  'Haze',
  'Ivy',
  'Jazz',
  'Kite',
  'Lark',
  'Moss',
  'Neon',
  'Opal',
  'Peak',
  'Quill',
  'Reed',
  'Star',
  'Tide',
  'Vale',
  'Wave',
  'Zen',
  'Bolt',
  'Dune',
  'Fern',
  'Hawk',
  'Lynx',
];

/// Picks [count] random seeds from the pool, optionally excluding [current].
List<String> _randomSeeds(int count, {String? current}) {
  final rng = Random();
  final pool = List<String>.from(_seedPool);
  if (current != null) pool.remove(current);
  pool.shuffle(rng);
  return pool.take(count).toList();
}

Future<String?> pickAvatarImageFromGallery() async {
  final picker = ImagePicker();
  final picked = await picker.pickImage(
    source: ImageSource.gallery,
    maxWidth: 512,
    maxHeight: 512,
    imageQuality: 85,
  );
  return picked?.path;
}

/// Shows a bottom sheet with 5 DiceBear avatar options and a gallery option.
/// Returns the selected seed string or saved local image path, or null if dismissed.
Future<String?> showAvatarPicker(
  BuildContext context,
  String currentAvatar, {
  Future<String?> Function()? onPickGallery,
}) {
  return showAppSheet<String>(
    context: context,
    isScrollControlled: false,
    builder: (context) => _AvatarPickerSheet(
      currentSeed: currentAvatar,
      onPickGallery: onPickGallery,
    ),
  );
}

class _AvatarPickerSheet extends StatefulWidget {
  const _AvatarPickerSheet({
    required this.currentSeed,
    this.onPickGallery,
  });
  final String currentSeed;
  final Future<String?> Function()? onPickGallery;

  @override
  State<_AvatarPickerSheet> createState() => _AvatarPickerSheetState();
}

class _AvatarPickerSheetState extends State<_AvatarPickerSheet> {
  late List<String> _seeds;
  String? _selected;

  @override
  void initState() {
    super.initState();
    _seeds = _randomSeeds(5, current: widget.currentSeed);
  }

  void _refresh() {
    setState(() {
      _seeds = _randomSeeds(5, current: widget.currentSeed);
      _selected = null;
    });
  }

  Future<void> _pickImageFromGallery() async {
    final onPickGallery = widget.onPickGallery;
    if (onPickGallery == null) return;

    try {
      final avatar = await onPickGallery();
      if (avatar != null && mounted) Navigator.pop(context, avatar);
    } catch (_) {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.s24, AppSpacing.s16, AppSpacing.s24, AppSpacing.s32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            AppSurface(
              width: 36,
              height: 4,
              padding: EdgeInsets.zero,
              color: AppColors.border,
              radius: BorderRadius.circular(AppRadius.s2),
            ),
            const SizedBox(height: AppSpacing.s16),

            // Title
            Text(
              UserStorage.l10n.chooseAvatar,
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s16),

            // Current avatar
            if (widget.currentSeed.isNotEmpty) ...[
              CharacterAvatar(
                avatar: widget.currentSeed,
                name: widget.currentSeed,
                size: 64,
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                UserStorage.l10n.avatarPicker.currentAvatar,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
            ],

            // Avatar row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _seeds.map((seed) {
                final isSelected = _selected == seed;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selected = seed);
                    Navigator.pop(context, seed);
                  },
                  child: AnimatedContainer(
                    duration: AppDurations.ms150,
                    padding: const EdgeInsets.all(AppSpacing.s3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: AppColors.primary, width: 2.5)
                          : Border.all(color: Colors.transparent, width: 2.5),
                    ),
                    child: DiceBearAvatar(
                      seed: seed,
                      size: 56,
                      backgroundColor: AppColors.surfaceMuted,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.s16),

            if (widget.onPickGallery != null) ...[
              ListTile(
                leading: Icon(Icons.photo_library, color: AppColors.primary),
                title: Text(UserStorage.l10n.selectFromAlbum),
                onTap: _pickImageFromGallery,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.s12),
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
            ],

            // Refresh button — directly below avatars so the association is clear
            GestureDetector(
              onTap: _refresh,
              child: AppSurface(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16, vertical: AppSpacing.s8),
                color: AppColors.primary.withValues(alpha: 0.08),
                radius: BorderRadius.circular(AppRadius.s20),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.refresh,
                      size: AppControlSizes.iconSm,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.s4),
                    Text(
                      UserStorage.l10n.avatarPicker.shuffle,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
