
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/local_video_controller.dart';

const _videoInkSoft = Colors.white54; // health-guard: allow 视频占位图标固定白
const _videoInkMedium = Colors.white70; // health-guard: allow 视频加载指示器固定白
const _videoInk = Colors.white; // health-guard: allow 视频播放控件固定白
const _videoScrim = Colors.black45; // health-guard: allow 视频控件固定半透明黑底

/// Plays a video from a local file path or an http(s) URL (the app's local
/// asset server hands out such URLs for `fs://` references).
class LocalVideo extends StatefulWidget {
  const LocalVideo({
    super.key,
    required this.url,
    this.fit = BoxFit.contain,
  });

  final String url;
  final BoxFit fit;

  @override
  State<LocalVideo> createState() => _LocalVideoState();
}

class _LocalVideoState extends State<LocalVideo> {
  VideoPlayerController? _controller;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final controller = createVideoControllerForUrl(widget.url);
      _controller = controller;
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {});
    } catch (_) {
      if (mounted) setState(() => _error = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _toggle() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    setState(() {
      c.value.isPlaying ? c.pause() : c.play();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (_error) {
      return const Center(
        child: Icon(Icons.video_file_outlined, color: _videoInkSoft, size: AppControlSizes.s40),
      );
    }
    if (controller == null || !controller.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: _videoInkMedium),
      );
    }
    return GestureDetector(
      onTap: _toggle,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AspectRatio(
            aspectRatio: controller.value.aspectRatio == 0
                ? 16 / 9
                : controller.value.aspectRatio,
            child: FittedBox(
              fit: widget.fit,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: controller.value.size.width,
                height: controller.value.size.height,
                child: VideoPlayer(controller),
              ),
            ),
          ),
          if (!controller.value.isPlaying)
            const Icon(Icons.play_circle_fill, color: _videoInk, size: AppControlSizes.s56),
          Positioned(
            right: 10,
            bottom: 10,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _controlButton(
                  controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                  onTap: _toggle,
                ),
                const SizedBox(width: AppSpacing.s6),
                _controlButton(Icons.replay, onTap: () {
                  controller.seekTo(Duration.zero);
                  controller.play();
                  setState(() {});
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _controlButton(IconData icon, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: _videoScrim,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: _videoInk, size: AppControlSizes.s18),
      ),
    );
  }
}
