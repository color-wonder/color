import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:color/data/services/avatar_media_service.dart';
import 'package:color/ui/core/themes/app_colors.dart';

/// Builds a DiceBear Notionists avatar URL from a seed string.
String dicebearUrl(String seed) => AvatarMediaService.diceBearUrl(seed);

/// Downloads and caches the avatar SVG for a given seed.
/// Returns the local file path, or null on failure.
Future<String?> cacheAvatarSvg(String seed) =>
    AvatarMediaService.cacheDiceBearSvg(seed);

/// Displays a DiceBear Notionists avatar as a circle.
///
/// [seed] is used to generate the avatar. If null, shows a placeholder icon.
/// Loads from local cache first, then fetches and stores the SVG if needed.
class DiceBearAvatar extends StatefulWidget {
  const DiceBearAvatar({
    super.key,
    required this.seed,
    this.size = 48,
    this.backgroundColor,
  });

  final String? seed;
  final double size;
  final Color? backgroundColor;

  @override
  State<DiceBearAvatar> createState() => _DiceBearAvatarState();
}

class _DiceBearAvatarState extends State<DiceBearAvatar> {
  Future<String?>? _avatarSvgFuture;

  @override
  void initState() {
    super.initState();
    _avatarSvgFuture = _futureForSeed(widget.seed);
  }

  @override
  void didUpdateWidget(covariant DiceBearAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seed != widget.seed) {
      _avatarSvgFuture = _futureForSeed(widget.seed);
    }
  }

  Future<String?>? _futureForSeed(String? seed) {
    final cleanSeed = seed?.trim();
    if (cleanSeed == null || cleanSeed.isEmpty) return null;
    return AvatarMediaService.loadDiceBearSvg(cleanSeed);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.seed == null || widget.seed!.isEmpty) {
      return _placeholder();
    }

    return ClipOval(
      child: Container(
        width: widget.size,
        height: widget.size,
        color: widget.backgroundColor ?? AppColors.avatarPaperBg,
        child: FutureBuilder<String?>(
          future: _avatarSvgFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _loadingIndicator();
            }

            if (snapshot.hasData && snapshot.data!.trim().isNotEmpty) {
              try {
                return SvgPicture.string(
                  snapshot.data!,
                  width: widget.size,
                  height: widget.size,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _placeholder(),
                );
              } catch (_) {
                return _placeholder();
              }
            }
            return _placeholder();
          },
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? AppColors.avatarPaperBg,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.person,
        size: widget.size * 0.5,
        color: AppColors.primary,
      ),
    );
  }

  Widget _loadingIndicator() {
    return Container(
      width: widget.size,
      height: widget.size,
      color: widget.backgroundColor ?? AppColors.iconBgLight,
      child: Center(
        child: SizedBox(
          width: widget.size * 0.3,
          height: widget.size * 0.3,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
