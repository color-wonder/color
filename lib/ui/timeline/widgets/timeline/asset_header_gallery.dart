import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:color/domain/models/card_detail_model.dart';
import 'package:color/ui/core/widgets/local_image.dart';
import 'package:color/ui/core/widgets/local_audio_source.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/formatters.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

const _assetHeaderSlate =
    Color(0xFF475569); // health-guard: allow 资产头图空态渐变固定石板色
const _galleryErrorBg = Color(0xFF212121); // health-guard: allow 媒体加载失败占位固定深色
const _galleryShadow = Color(0x1A000000); // health-guard: allow 媒体玻璃浮层固定黑阴影
const _galleryInk = Colors.white; // health-guard: allow 媒体覆盖层控件/文字固定白

/// Asset header gallery that supports:
/// 1. Swipeable image gallery
/// 2. Audio playback
/// 3. Pull-to-expand visualization (handled by parent SliverAppBar, this widget fits cover)
class AssetHeaderGallery extends StatefulWidget {
  final List<AssetData> assets;
  final VoidCallback? onTap;
  final bool isExpanded;
  final ValueChanged<bool>? onInteractionStateChanged;
  final ValueChanged<int>? onPageChanged;

  const AssetHeaderGallery({
    super.key,
    required this.assets,
    this.onTap,
    this.isExpanded = false,
    this.onInteractionStateChanged,
    this.onPageChanged,
  });

  @override
  State<AssetHeaderGallery> createState() => _AssetHeaderGalleryState();
}

class _AssetHeaderGalleryState extends State<AssetHeaderGallery> {
  late PageController _pageController;
  late TransformationController _transformationController;

  // Interaction States
  int _pointerCount = 0;
  bool _isZoomed = false;
  bool _isInteractingWithViewer = false;

  bool get _shouldBlockScroll =>
      _isZoomed || _pointerCount > 1 || _isInteractingWithViewer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _transformationController = TransformationController();

    _transformationController.addListener(() {
      // Check if we are zoomed in (scale > 1.0 with a small epsilon for float precision)
      final scale = _transformationController.value.getMaxScaleOnAxis();
      final isZoomed = scale > 1.01;

      if (_isZoomed != isZoomed) {
        setState(() {
          _isZoomed = isZoomed;
        });
        _checkInteractionState();
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  void _checkInteractionState() {
    // Notify parent about scroll blocking requirement
    widget.onInteractionStateChanged?.call(_shouldBlockScroll);
  }

  void _handlePointerDown(_) {
    setState(() => _pointerCount++);
    _checkInteractionState();
  }

  void _handlePointerUp(_) {
    setState(() => _pointerCount--);
    _checkInteractionState();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.assets.isEmpty) {
      return AppSurface(
        padding: EdgeInsets.zero,
        radius: BorderRadius.zero,
        gradient: LinearGradient(
            colors: AppColors.isNight
                ? [AppColors.surfaceMuted, AppColors.background]
                : [_assetHeaderSlate, AppColors.textPrimary],
          ),
      );
    }

    // Determine physics locally for PageView
    // Always allow PageView to scroll horizontally, but disable when zoomed or multi-touch
    final ScrollPhysics pageViewPhysics = _shouldBlockScroll
        ? const NeverScrollableScrollPhysics()
        : const PageScrollPhysics(); // Use PageScrollPhysics for better swipe sensitivity

    return Stack(
      children: [
        // Main Gallery
        Listener(
          onPointerDown: _handlePointerDown,
          onPointerUp: _handlePointerUp,
          onPointerCancel: _handlePointerUp, // Treat cancel same as up
          child: PageView.builder(
            physics: pageViewPhysics,
            controller: _pageController,
            itemCount: widget.assets.length,
            onPageChanged: (index) {
              setState(() {
                // Reset zoom when page changes
                _isZoomed = false;
                _isInteractingWithViewer = false;
                _transformationController.value = Matrix4.identity();
              });
              widget.onPageChanged?.call(index);
            },
            itemBuilder: (context, index) {
              final asset = widget.assets[index];
              if (asset.isImage) {
                // When not expanded, use a simpler widget to avoid gesture conflicts
                if (!widget.isExpanded) {
                  return GestureDetector(
                    onTap: widget.onTap,
                    child: LocalImage(
                      url: asset.url,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      alignment: Alignment.center,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(color: _galleryErrorBg);
                      },
                    ),
                  );
                }

                // When expanded, use InteractiveViewer for zoom/pan
                return GestureDetector(
                  onTap: widget.onTap,
                  child: InteractiveViewer(
                    transformationController: _transformationController,
                    panEnabled: true,
                    scaleEnabled: true,
                    minScale: 1.0,
                    maxScale: 4.0,
                    onInteractionStart: (details) {
                      // Only block scroll if we're actually zooming/panning
                      // For quick swipes, we want PageView to handle it
                      if (details.pointerCount > 1 ||
                          _transformationController.value.getMaxScaleOnAxis() >
                              1.01) {
                        setState(() {
                          _isInteractingWithViewer = true;
                        });
                        _checkInteractionState();
                      }
                    },
                    onInteractionEnd: (details) {
                      // Check if we're still zoomed after interaction ends
                      final scale =
                          _transformationController.value.getMaxScaleOnAxis();
                      setState(() {
                        _isInteractingWithViewer = scale > 1.01;
                      });
                      _checkInteractionState();
                    },
                    onInteractionUpdate: (details) {
                      // Update interaction state during gesture
                      final scale =
                          _transformationController.value.getMaxScaleOnAxis();
                      if (_isInteractingWithViewer != (scale > 1.01)) {
                        setState(() {
                          _isInteractingWithViewer = scale > 1.01;
                        });
                        _checkInteractionState();
                      }
                    },
                    child: LocalImage(
                      url: asset.url,
                      fit: BoxFit.contain,
                      width: double.infinity,
                      height: double.infinity,
                      alignment: Alignment.center,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(color: _galleryErrorBg);
                      },
                    ),
                  ),
                );
              } else if (asset.isAudio) {
                return Container(
                  color: AppColors.inverseSurface, // Audio backdrop
                  child: Center(
                    child: AudioPlayerWidget(url: asset.url),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }
}

class AudioPlayerWidget extends StatefulWidget {
  final String url;

  const AudioPlayerWidget({
    super.key,
    required this.url,
  });

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  late AudioPlayer _player;
  PlayerState _playerState = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  bool get _isPlaying => _playerState == PlayerState.playing;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _player.setReleaseMode(ReleaseMode.stop);

    // Listen to state changes
    _player.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _playerState = state;
        });
      }
    });

    // Listen to duration changes
    _player.onDurationChanged.listen((newDuration) {
      if (mounted) {
        setState(() {
          _duration = newDuration;
        });
      }
    });

    // Listen to position changes
    _player.onPositionChanged.listen((newPosition) {
      if (mounted) {
        setState(() {
          _position = newPosition;
        });
      }
    });

    // Set source immediately to get duration metadata
    _player.setSource(LocalAudioSource.createSource(widget.url));
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _player.pause();
    } else {
      await _player.play(LocalAudioSource.createSource(widget.url));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s32),
      padding: const EdgeInsets.all(AppSpacing.s24),
      color: _galleryInk.withOpacity(0.1),
      radius: BorderRadius.circular(AppRadius.s24),
      border: Border.all(color: _galleryInk.withOpacity(0.2)),
      boxShadow: [
          BoxShadow(
            color: _galleryShadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon
          const Icon(
            Icons.music_note_rounded,
            size: AppControlSizes.s48,
            color: _galleryInk,
          ),
          const SizedBox(height: AppSpacing.s24),

          // Progress Bar
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
              activeTrackColor: _galleryInk,
              inactiveTrackColor: _galleryInk.withOpacity(0.3),
              thumbColor: _galleryInk,
              overlayColor: _galleryInk.withOpacity(0.1),
            ),
            child: Slider(
              value: _position.inMilliseconds.toDouble(),
              max: _duration.inMilliseconds.toDouble() > 0
                  ? _duration.inMilliseconds.toDouble()
                  : 1.0,
              onChanged: (value) async {
                final position = Duration(milliseconds: value.toInt());
                await _player.seek(position);
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatDuration(_position),
                  style: AppTextStyles.size12.copyWith(
                      color: _galleryInk.withOpacity(0.7),
                      fontFeatures: const [FontFeature.tabularFigures()]),
                ),
                Text(
                  formatDuration(_duration),
                  style: AppTextStyles.size12.copyWith(
                      color: _galleryInk.withOpacity(0.7),
                      fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.s16),

          // Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                iconSize: 56,
                icon: Icon(
                  _isPlaying
                      ? Icons.pause_circle_filled_rounded
                      : Icons.play_circle_fill_rounded,
                  color: _galleryInk,
                ),
                onPressed: _togglePlay,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
