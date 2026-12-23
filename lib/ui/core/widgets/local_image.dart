import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:shimmer/shimmer.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/image_preview_cache_service.dart';
import 'package:color/utils/logger.dart';
import 'package:color/utils/local_image_providers.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/durations.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

final Logger _logger = getLogger('LocalImage');

/// Converts a logical display extent to a bounded thumbnail size in pixels.
@visibleForTesting
int? localImageDecodePixels(double? logicalSize, double devicePixelRatio) {
  if (logicalSize == null || !logicalSize.isFinite || logicalSize <= 0) {
    return null;
  }
  final pixels = (logicalSize * devicePixelRatio).round();
  if (pixels < 1) return 1;
  if (pixels > 4096) return 4096;
  return pixels;
}

/// Image widget that handles local server URL and local file path
/// - If URL starts with http://127.0.0.1, parse as local file path and use Image.file
/// - If URL does not start with http (local path), use Image.file
/// - else use Image.network for remote images
class LocalImage extends StatelessWidget {
  /// Image URL
  final String url;

  @visibleForTesting
  final ImagePreviewCacheService? previewCacheService;

  /// Box fit
  final BoxFit? fit;

  /// Image width
  final double? width;

  /// Image height
  final double? height;

  /// Alignment
  final AlignmentGeometry alignment;

  /// Repeat mode
  final ImageRepeat repeat;

  /// Center slice (for nine-patch)
  final Rect? centerSlice;

  /// Match text direction
  final bool matchTextDirection;

  /// Gapless playback
  final bool gaplessPlayback;

  /// Anti-alias
  final bool isAntiAlias;

  /// Filter quality
  final FilterQuality filterQuality;

  /// Error builder
  final ImageErrorWidgetBuilder? errorBuilder;

  /// Frame builder
  final ImageFrameBuilder? frameBuilder;

  /// Semantic label
  final String? semanticLabel;

  /// Exclude from semantics
  final bool excludeFromSemantics;

  /// Cache width
  final int? cacheWidth;

  /// Cache height
  final int? cacheHeight;

  /// Color
  final Color? color;

  /// Color blend mode
  final BlendMode? colorBlendMode;

  const LocalImage({
    super.key,
    required this.url,
    this.previewCacheService,
    this.fit,
    this.width,
    this.height,
    this.alignment = Alignment.center,
    this.repeat = ImageRepeat.noRepeat,
    this.centerSlice,
    this.matchTextDirection = false,
    this.gaplessPlayback = false,
    this.isAntiAlias = false,
    this.filterQuality = FilterQuality.low,
    this.errorBuilder,
    this.frameBuilder,
    this.semanticLabel,
    this.excludeFromSemantics = false,
    this.cacheWidth,
    this.cacheHeight,
    this.color,
    this.colorBlendMode,
  });

  /// Get ImageProvider (for DecorationImage, CircleAvatar, etc.)
  static ImageProvider provider(String url,
      {Duration? timeout,
      int maxSide = ImagePreviewCacheService.maxPreviewSide}) {
    if (url.trim().startsWith('assets/')) {
      return AssetImage(url.trim());
    }

    // try parse local file path (from http://127.0.0.1 URL)
    final localFilePath = FileSystemService.resolveLocalAssetPath(url);

    // check if local file path
    final isLocalFile = localFilePath != null || !url.startsWith('http');

    if (isLocalFile) {
      final filePath = localFilePath ?? url;
      return SafeLocalFileImage(filePath, maxSide: maxSide);
    } else {
      return TimeoutNetworkImage(
        url,
        timeout: timeout ?? AppDurations.sec20,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (url.trim().startsWith('assets/')) {
      return Image.asset(
        url.trim(),
        fit: fit,
        width: width,
        height: height,
        alignment: alignment,
        repeat: repeat,
        centerSlice: centerSlice,
        matchTextDirection: matchTextDirection,
        gaplessPlayback: gaplessPlayback,
        isAntiAlias: isAntiAlias,
        filterQuality: filterQuality,
        errorBuilder: errorBuilder,
        frameBuilder: frameBuilder,
        semanticLabel: semanticLabel,
        excludeFromSemantics: excludeFromSemantics,
        color: color,
        colorBlendMode: colorBlendMode,
      );
    }

    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.constrainWidth(width ?? double.infinity);
      final h = constraints.constrainHeight(height ?? double.infinity);
      final side = math.max(cacheWidth ?? localImageDecodePixels(w, dpr) ?? 0,
          cacheHeight ?? localImageDecodePixels(h, dpr) ?? 0);
      // Nearby layouts (including intermediate animation frames) reuse a file.
      final pixels = side == 0
          ? ImagePreviewCacheService.maxPreviewSide
          : ImagePreviewCacheService.displayBucket(side);
      return _LocalImageView(options: this, pixels: pixels);
    });
  }

  /// Extract width/height from URL in _1920x1080 format; ignore suffix like _max768.jpg
  static Size? extractDimensionsFromUrl(String url) {
    // match _1920x1080_ followed by any chars or .png etc.
    final regex = RegExp(r'_(\d+)x(\d+)(?:_|\[|\.|$)');
    final match = regex.firstMatch(url);
    if (match != null) {
      final width = double.tryParse(match.group(1)!);
      final height = double.tryParse(match.group(2)!);
      if (width != null && height != null && height > 0) {
        return Size(width, height);
      }
    }
    return null;
  }
}

class _LocalImageView extends StatefulWidget {
  const _LocalImageView({required this.options, required this.pixels});
  final LocalImage options;
  final int pixels;

  @override
  State<_LocalImageView> createState() => _LocalImageState();
}

class _LocalImageState extends State<_LocalImageView> {
  LocalImage get options => widget.options;
  String? _imagePath;
  bool _isLoading = true; // preload state for local images only
  int _loadGeneration = 0;
  bool _previewUnavailable = false;
  String? _previewUnavailableReason;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(covariant _LocalImageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pixels != widget.pixels ||
        oldWidget.options.url != options.url ||
        oldWidget.options.previewCacheService != options.previewCacheService) {
      _loadImage();
    }
  }

  Future<void> _loadImage() async {
    final watch = Stopwatch()..start();
    final generation = ++_loadGeneration;
    bool isCurrent() => mounted && generation == _loadGeneration;
    setState(() {
      _isLoading = _imagePath == null || !options.gaplessPlayback;
      _previewUnavailable = false;
      _previewUnavailableReason = null;
    });

    if (options.url.isEmpty) {
      if (isCurrent()) {
        setState(() {
          _imagePath = null;
          _isLoading = false;
          _previewUnavailable = false;
          _previewUnavailableReason = null;
        });
      }
      return;
    }

    final localFilePath = FileSystemService.resolveLocalAssetPath(options.url);
    final isLocalFile =
        localFilePath != null || !options.url.startsWith('http');
    final originalPath = localFilePath ?? options.url;

    try {
      final preview = await (options.previewCacheService ??
              ImagePreviewCacheService.instance)
          .getOrCreatePreview(
        source: originalPath,
        maxSide: widget.pixels,
        isLocalFile: isLocalFile,
      );

      if (isCurrent()) {
        _logger.info(
            'Preview ready for image: $originalPath (cacheHit: ${preview.cacheHit}, elapsed: ${watch.elapsedMilliseconds}ms)');
        setState(() {
          _imagePath = preview.file.path;
          _isLoading = false;
        });
      }
    } on ImagePreviewUnavailable catch (e) {
      _logger.warning('Image preview unavailable for $originalPath: $e');
      if (isCurrent()) {
        setState(() {
          _imagePath = null;
          _isLoading = false;
          _previewUnavailable = true;
          _previewUnavailableReason = e.reason;
        });
      }
    } catch (e) {
      _logger.severe('LocalImage processing error for image: $originalPath', e);
      if (isCurrent()) {
        setState(() {
          _imagePath = null;
          _isLoading = false;
          _previewUnavailable = true;
          _previewUnavailableReason = 'safe preview generation failed';
        });
      }
    }
  }

  /// Build skeleton placeholder
  Widget _buildSkeleton() {
    Widget skeleton = Shimmer.fromColors(
      baseColor: AppColors.iconBgLight,
      highlightColor: AppColors.surfaceMuted,
      child: Container(
        width: options.width ?? double.infinity,
        height: options.height ?? double.infinity,
        color: AppColors.iconBgLight,
      ),
    );

    // if width/height specified, return as-is (externally constrained)
    if (options.width != null && options.height != null) {
      return skeleton;
    }

    // try infer aspect ratio from filename
    final Size? dims = LocalImage.extractDimensionsFromUrl(options.url);
    if (dims != null && dims.height > 0) {
      return AspectRatio(
        aspectRatio: dims.width / dims.height,
        child: skeleton,
      );
    }

    return skeleton;
  }

  Widget _buildPreviewUnavailable() {
    if (options.errorBuilder != null) {
      return options.errorBuilder!(
        context,
        Exception(_previewUnavailableReason ?? 'Image preview unavailable'),
        StackTrace.current,
      );
    }

    return Container(
      width: options.width ?? double.infinity,
      height: options.height ?? double.infinity,
      color: AppColors.surfaceMuted,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.textTertiary,
        size: AppControlSizes.s28,
      ),
    );
  }

  /// Wrap user frameBuilder or provide default skeleton
  Widget Function(BuildContext, Widget, int?, bool)? _getFrameBuilder() {
    if (options.frameBuilder != null) return options.frameBuilder;

    // default: show skeleton until first frame loaded
    return (
      BuildContext context,
      Widget child,
      int? frame,
      bool wasSynchronouslyLoaded,
    ) {
      if (wasSynchronouslyLoaded || frame != null) {
        return child;
      }
      return _buildSkeleton();
    };
  }

  @override
  Widget build(BuildContext context) {
    if (options.url.isEmpty) {
      if (options.errorBuilder != null) {
        return options.errorBuilder!(
          context,
          Exception('Image url is empty'),
          StackTrace.current,
        );
      }
      return Center(
          child: Icon(Icons.broken_image, color: AppColors.textTertiary));
    }

    if (_isLoading) {
      // while loading or checking cache, show skeleton
      return _buildSkeleton();
    }

    if (_previewUnavailable) {
      return _buildPreviewUnavailable();
    }

    final previewPath = _imagePath!;
    // The disk thumbnail already bounds the decode. A second resize to the
    // widget box can discard pixels that BoxFit.cover needs when it crops.
    return Image(
      image: localPreviewImageProvider(previewPath),
      fit: options.fit,
      width: options.width,
      height: options.height,
      alignment: options.alignment,
      repeat: options.repeat,
      centerSlice: options.centerSlice,
      matchTextDirection: options.matchTextDirection,
      gaplessPlayback: options.gaplessPlayback,
      isAntiAlias: options.isAntiAlias,
      filterQuality: options.filterQuality,
      errorBuilder: (context, error, stackTrace) {
        _logger.severe(
            'Failed to load image preview: $previewPath', error, stackTrace);
        return options.errorBuilder?.call(context, error, stackTrace) ??
            Center(
                child: Icon(Icons.broken_image, color: AppColors.textTertiary));
      },
      frameBuilder: _getFrameBuilder(),
      semanticLabel: options.semanticLabel,
      excludeFromSemantics: options.excludeFromSemantics,
      color: options.color,
      colorBlendMode: options.colorBlendMode,
    );
  }
}
