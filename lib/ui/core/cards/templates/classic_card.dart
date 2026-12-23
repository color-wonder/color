import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:color/ui/core/cards/style/timeline_theme.dart';
import 'package:color/ui/core/cards/ui/timeline_card_container.dart';
import 'package:color/ui/core/cards/ui/timeline_common.dart';
import 'package:color/ui/core/widgets/local_image.dart';
import 'package:color/data/services/capture_card_status.dart';
import 'package:color/ui/core/widgets/local_audio_source.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/formatters.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/card_preview_text.dart';

const _classicPlayBg = Colors.black; // health-guard: allow 视频封面播放按钮固定深色控件
const _classicPlayShadow = Colors.black26; // health-guard: allow 视频封面播放按钮固定阴影
const _classicPlayInk = Colors.white; // health-guard: allow 视频封面播放按钮图标固定白

/// Classic Card Template
///
/// Standard layout for general content.
/// - Body: Text content
/// - Media: Optional image/video preview
/// - Footer: Tags, Date/Time
class ClassicCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  const ClassicCard({
    super.key,
    required this.data,
    this.onTap,
  });

  @override
  State<ClassicCard> createState() => _ClassicCardState();
}

class _ClassicCardState extends State<ClassicCard> {
  late AudioPlayer _audioPlayer;
  PlayerState _playerState = PlayerState.stopped;
  StreamSubscription? _playerStateSubscription;
  StreamSubscription? _completeSubscription;

  String get content {
    final rawRich = widget.data['rich_content'];
    final richPreview =
        richContentPreviewText(rawRich is String ? rawRich : null);
    if (richPreview != null && richPreview.isNotEmpty) return richPreview;
    final rawContent = widget.data['content'];
    return compactCardPreviewText(rawContent is String ? rawContent : '');
  }
  List<String> get tags =>
      (widget.data['tags'] as List<dynamic>?)?.cast<String>() ?? [];
  List<String> get imageUrls =>
      (widget.data['images'] as List<dynamic>?)?.cast<String>() ?? [];
  List<String> get videoUrls =>
      (widget.data['videos'] as List<dynamic>?)?.cast<String>() ?? [];
  String? get audioUrl => widget.data['audioUrl'] as String?;
  String get status => widget.data['status'] as String? ?? 'completed';
  String? get cardId => widget.data['card_id'] as String?;
  String? get transcript => widget.data['transcript'] as String?;
  String? get failureReason => widget.data['failure_reason'] as String?;

  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  StreamSubscription? _durationSubscription;
  StreamSubscription? _positionSubscription;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _initAudioPlayer();
  }

  void _initAudioPlayer() {
    _playerStateSubscription =
        _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _playerState = state;
        });
      }
    });

    _durationSubscription =
        _audioPlayer.onDurationChanged.listen((newDuration) {
      if (mounted) {
        setState(() {
          _duration = newDuration;
        });
      }
    });

    _positionSubscription =
        _audioPlayer.onPositionChanged.listen((newPosition) {
      if (mounted) {
        setState(() {
          _position = newPosition;
        });
      }
    });

    _completeSubscription = _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          _playerState = PlayerState.stopped;
          _position = Duration.zero;
        });
      }
    });
  }

  @override
  void dispose() {
    _playerStateSubscription?.cancel();
    _durationSubscription?.cancel();
    _positionSubscription?.cancel();
    _completeSubscription?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (audioUrl == null) return;

    try {
      if (_playerState == PlayerState.playing) {
        await _audioPlayer.pause();
      } else {
        await _audioPlayer.play(LocalAudioSource.createSource(audioUrl!));
      }
    } catch (e) {
      debugPrint('Audio playback error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(UserStorage.l10n.operationFailed('$e'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isProcessing = status == 'processing';
    final isWaiting = status == waitingForNetworkCardStatus;
    final isFailed = status == 'failed';
    final showStatusHeader = isProcessing || isWaiting || isFailed;

    return TimelineCard(
      variant: TimelineCardVariant.glass,
      onTap: widget.onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status header
          if (showStatusHeader) ...[
            _buildStatusHeader(),
            const SizedBox(height: AppSpacing.s12),
          ],

          // Audio is primary content if present, but visual hierarchy often puts images first
          // preserving original order: Content -> Images -> Audio -> Tags

          // Content Body
          if (content.isNotEmpty) ...[
            Text(
              content,
              maxLines: 8,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.size15.copyWith(
                  fontFamily: 'PingFang SC',
                  fontWeight: FontWeight.w400,
                  height: 1.6,
                  color: AppColors.textSecondary),
            ),
            if (imageUrls.isNotEmpty ||
                videoUrls.isNotEmpty ||
                audioUrl != null ||
                tags.isNotEmpty)
              const SizedBox(height: AppSpacing.s16),
          ],

          // Images
          if (imageUrls.isNotEmpty) ...[
            _buildImageGrid(),
            if (videoUrls.isNotEmpty || audioUrl != null || tags.isNotEmpty)
              const SizedBox(height: AppSpacing.s16),
          ],

          // Videos
          if (videoUrls.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                videoUrls.length,
                (index) => GestureDetector(
                  onTap: widget.onTap,
                  child: AppSurface(
                    width: 88,
                    height: 88,
                    padding: EdgeInsets.zero,
                    color: AppColors.inverseSurface,
                    radius: BorderRadius.circular(AppRadius.s14),
                    child: Icon(
                      Icons.play_circle_fill,
                      color: AppColors.onInverseSurface,
                      size: AppControlSizes.s36,
                    ),
                  ),
                ),
              ),
            ),
            if (audioUrl != null || tags.isNotEmpty) const SizedBox(height: AppSpacing.s16),
          ],

          // Audio Player
          if (audioUrl != null && audioUrl!.isNotEmpty) ...[
            _buildAudioPlayer(),
          ],

          // Tags
          if (tags.isNotEmpty) TimelineFooter(tags: tags),
          const SizedBox(width: double.infinity),
        ],
      ),
    );
  }

  Widget _buildStatusHeader() {
    final isProcessing = status == 'processing';
    final isWaiting = status == waitingForNetworkCardStatus;

    if (isProcessing || isWaiting) {
      return AppSurface(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12, vertical: AppSpacing.s8),
        radius: BorderRadius.circular(AppRadius.s12),
        border: Border.all(
            color: AppColors.info.withValues(alpha: 0.15),
            width: 0.5,
          ),
        gradient: LinearGradient(
            colors: [
              AppColors.info.withValues(alpha: 0.08),
              AppColors.info.withValues(alpha: 0.04),
            ],
          ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: AppSpacing.s14,
              height: AppSpacing.s14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.info.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Text(
              isWaiting
                  ? UserStorage.l10n.waitingForNetworkStatus
                  : UserStorage.l10n.processingStatus,
              style: AppTextStyles.size12.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.info.withValues(alpha: 0.8)),
            ),
            if (isWaiting && cardId != null) ...[
              const SizedBox(width: AppSpacing.s8),
              GestureDetector(
                onTap: _retryCapture,
                child: Text(
                  UserStorage.l10n.retry,
                  style: AppTextStyles.size12.copyWith(
                      fontWeight: FontWeight.w600, color: AppColors.infoDark),
                ),
              ),
            ],
          ],
        ),
      );
    }

    // Failed state
    return GestureDetector(
      onTap: () => _showFailureSheet(context),
      child: AppSurface(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12, vertical: AppSpacing.s8),
        radius: BorderRadius.circular(AppRadius.s12),
        border: Border.all(
            color: AppColors.danger.withValues(alpha: 0.12),
            width: 0.5,
          ),
        gradient: LinearGradient(
            colors: [
              AppColors.danger.withValues(alpha: 0.06),
              AppColors.danger.withValues(alpha: 0.03),
            ],
          ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: AppSpacing.s2),
            Text(
              UserStorage.l10n.failedStatus,
              style: AppTextStyles.size12.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.danger.withValues(alpha: 0.8)),
            ),
            if (cardId != null) ...[
              const SizedBox(width: AppSpacing.s8),
              GestureDetector(
                onTap: _retryCapture,
                child: Text(
                  UserStorage.l10n.retry,
                  style: AppTextStyles.size12.copyWith(
                      fontWeight: FontWeight.w600, color: AppColors.danger),
                ),
              ),
            ],
            const SizedBox(width: AppSpacing.s6),
            Icon(Icons.chevron_right,
                size: AppControlSizes.s14, color: AppColors.danger.withValues(alpha: 0.5)),
          ],
        ),
      ),
    );
  }

  Future<void> _retryCapture() async {
    final id = cardId;
    if (id == null) return;
    try {
      await requeueCaptureCard(id);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(UserStorage.l10n.operationFailed('$e'))),
      );
    }
  }

  void _showFailureSheet(BuildContext context) {
    final reason = failureReason ?? UserStorage.l10n.unknownError;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        final bottomPadding = MediaQuery.of(ctx).viewPadding.bottom;
        return AppSurface(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.55,
          ),
          padding: EdgeInsets.zero,
          radius: const BorderRadius.vertical(top: Radius.circular(AppRadius.s24)),
          border: Border(
              top: BorderSide(
                color: AppColors.cardBackground.withValues(alpha: 0.6),
                width: 0.5,
              ),
            ),
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.background.withValues(alpha: 0.97),
                AppColors.cardBackground,
              ],
            ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Padding(
                padding: const EdgeInsets.only(
                    top: AppSpacing.s12, bottom: AppSpacing.s20),
                child: AppSurface(
                  width: 36,
                  height: 4,
                  padding: EdgeInsets.zero,
                  color: AppColors.textTertiary.withValues(alpha: 0.3),
                  radius: BorderRadius.circular(AppRadius.s2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
                child: Row(
                  children: [
                    AppSurface(
                      width: 36,
                      height: 36,
                      padding: EdgeInsets.zero,
                      radius: BorderRadius.circular(AppRadius.s10),
                      border: Border.all(
                          color: AppColors.danger.withValues(alpha: 0.1),
                          width: 0.5,
                        ),
                      gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.danger.withValues(alpha: 0.15),
                            AppColors.danger.withValues(alpha: 0.08),
                          ],
                        ),
                      child: Icon(Icons.warning_amber_rounded,
                          size: AppControlSizes.iconMd, color: AppColors.danger),
                    ),
                    const SizedBox(width: AppSpacing.s14),
                    Expanded(
                      child: Text(
                        UserStorage.l10n.failureReason,
                        style: AppTextStyles.size17.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.3),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.textTertiary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.close_rounded,
                            size: AppControlSizes.iconSm,
                            color:
                                AppColors.textSecondary.withValues(alpha: 0.8)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s20),
              // Error content
              Flexible(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
                  child: AppSurface(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.s16),
                    color: AppColors.textPrimary.withValues(alpha: 0.03),
                    radius: BorderRadius.circular(AppRadius.s14),
                    border: Border.all(
                        color: AppColors.textTertiary.withValues(alpha: 0.12),
                        width: 0.5,
                      ),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: SelectableText(
                        reason,
                        style: AppTextStyles.size13.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.6,
                            fontFamily: 'monospace',
                            letterSpacing: -0.2),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.s20 + bottomPadding),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAudioPlayer() {
    final isPlaying = _playerState == PlayerState.playing;
    final progress = _duration.inMilliseconds > 0
        ? _position.inMilliseconds / _duration.inMilliseconds
        : 0.0;

    return AppSurface(
      padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.s16, horizontal: AppSpacing.s20),
      color: AppColors.background,
      radius: BorderRadius.circular(AppRadius.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Play Button (Large, Black)
              GestureDetector(
                onTap: _togglePlay,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: _classicPlayBg,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _classicPlayShadow,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: _classicPlayInk,
                    size: AppControlSizes.s32,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s16),

              // Waveform
              Expanded(
                child: SizedBox(
                  height: AppSpacing.s48, // Taller waveform
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: AudioWaveformPainter(
                      progress: progress,
                      color: AppColors.info.withValues(alpha: 0.35),
                      activeColor: AppColors.info,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s16),

              // Duration Text
              Text(
                formatDuration(_position),
                style: TimelineTheme.typography.data.copyWith(
                  fontSize: 15,
                  color: TimelineTheme.colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          // Transcription Text (if present and audio-focused)
          if (transcript != null && transcript!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s16),
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.s4),
              child: Text(
                transcript!,
                style: TimelineTheme.typography.body.copyWith(
                  fontStyle: FontStyle.italic,
                  color: TimelineTheme.colors.textSecondary,
                  fontFamily: 'Serif', // Elegant transcript style
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildImageGrid() {
    if (imageUrls.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        for (int i = 0; i < imageUrls.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.s8),
          ClipRRect(
            borderRadius: BorderRadius.circular(
                AppRadius.s16), // Adjusted to 16 for new design
            child: _buildImageItem(i, fit: BoxFit.fitWidth),
          ),
        ],
      ],
    );
  }

  Widget _buildImageItem(int index, {BoxFit fit = BoxFit.cover}) {
    final url = imageUrls[index];

    return Container(
      color: TimelineTheme.colors.background,
      width: double.infinity,
      child: LocalImage(
        url: url,
        fit: fit,
        errorBuilder: (_, __, ___) => SizedBox(
          height: AppSpacing.s100,
          child: Center(
              child: Icon(Icons.broken_image,
                  color: TimelineTheme.colors.textTertiary.withOpacity(0.5))),
        ),
      ),
    );
  }
}

class AudioWaveformPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0
  final Color color;
  final Color activeColor;

  AudioWaveformPainter({
    required this.progress,
    required this.color,
    required this.activeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4.0; // Thicker bars

    final count = 24; // Less bars for chunkier look
    final spacing = size.width / count;

    for (int i = 0; i < count; i++) {
      // Simulate waveform data
      double heightPercent =
          0.4 + (0.6 * (i % 3 == 0 ? 0.8 : (i % 2 == 0 ? 0.5 : 0.3)));
      // Bump center bars
      if (i > count * 0.3 && i < count * 0.7)
        heightPercent = heightPercent * 1.2;
      if (heightPercent > 1.0) heightPercent = 1.0;

      final barHeight = size.height * heightPercent;
      final x = i * spacing + spacing / 2;
      final yStart = (size.height - barHeight) / 2;
      final yEnd = yStart + barHeight;

      if (i / count < progress) {
        paint.color = activeColor;
      } else {
        paint.color = color;
      }

      canvas.drawLine(
        Offset(x, yStart),
        Offset(x, yEnd),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant AudioWaveformPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.activeColor != activeColor;
  }
}
