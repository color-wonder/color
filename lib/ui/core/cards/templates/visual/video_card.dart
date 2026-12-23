import 'package:flutter/material.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';

import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/utils/local_video_controller.dart';

const _videoBackdrop = Colors.black; // health-guard: allow 视频卡片封面底固定黑
const _videoInk = Colors.white; // health-guard: allow 视频卡片封面图标/文字固定白

class VideoCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const VideoCard({super.key, required this.data, this.onTap});

  @override
  State<VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<VideoCard> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    final String? videoUrl = widget.data['video_url'];
    if (videoUrl == null || videoUrl.isEmpty) {
      if (mounted) setState(() => _isError = true);
      return;
    }

    try {
      _videoPlayerController = createVideoControllerForUrl(videoUrl);

      await _videoPlayerController.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: false,
        looping: false,
        aspectRatio: _videoPlayerController.value.aspectRatio,
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Text(
              errorMessage,
              style: AppTextStyles.plain.copyWith(color: _videoInk),
            ),
          );
        },
      );

      if (mounted) setState(() {});
    } catch (e) {
      debugPrint("Video init error: $e");
      if (mounted) setState(() => _isError = true);
    }
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String title =
        widget.data['title'] ?? UserStorage.l10n.videoDefaultTitle;
    final String duration = widget.data['duration'] ?? '';

    return GlassCard(
      onTap: widget.onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: _videoPlayerController.value.isInitialized
                ? _videoPlayerController.value.aspectRatio
                : 16 / 9,
            child: _isError
                ? Container(
                    color: _videoBackdrop,
                    child: const Center(
                        child: Icon(Icons.error, color: _videoInk, size: AppControlSizes.s40)))
                : _chewieController != null &&
                        _chewieController!
                            .videoPlayerController.value.isInitialized
                    ? Chewie(controller: _chewieController!)
                    : Container(
                        color: _videoBackdrop,
                        child: const Center(
                          child: CircularProgressIndicator(color: _videoInk),
                        ),
                      ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.weightSemiBold
                        .copyWith(color: AppColors.textPrimary),
                  ),
                ),
                if (duration.isNotEmpty)
                  Text(duration,
                      style: AppTextStyles.size12
                          .copyWith(color: AppColors.textTertiary))
              ],
            ),
          ),
        ],
      ),
    );
  }
}
