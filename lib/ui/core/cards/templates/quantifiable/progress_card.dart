import 'dart:async';
import 'package:flutter/material.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';

class ProgressCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;
  final String? cardId;
  final int? configIndex;
  final Function(String cardId, int configIndex, Map<String, dynamic> data)?
      onUpdate;

  const ProgressCard({
    super.key,
    required this.data,
    this.onTap,
    this.cardId,
    this.configIndex,
    this.onUpdate,
  });

  @override
  State<ProgressCard> createState() => _ProgressCardState();
}

class _ProgressCardState extends State<ProgressCard> {
  late double _current;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _current = (widget.data['current'] as num?)?.toDouble() ?? 0.0;
  }

  @override
  void didUpdateWidget(ProgressCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.data['current'] != oldWidget.data['current']) {
      // Update local state if external data changes
      _current = (widget.data['current'] as num?)?.toDouble() ?? 0.0;
    }
  }

  void _updateProgress(double value) {
    setState(() {
      _current = value;
    });

    if (widget.cardId != null &&
        widget.configIndex != null &&
        widget.onUpdate != null) {
      _debounceTimer?.cancel();
      _debounceTimer = Timer(AppDurations.ms500, () {
        widget.onUpdate!(
          widget.cardId!,
          widget.configIndex!,
          {'current': _current},
        );
      });
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double total = (widget.data['total'] as num?)?.toDouble() ?? 100.0;
    final String unit = widget.data['unit'] ?? '%';
    final String label = widget.data['label'] ?? 'Progress';

    return GlassCard(
      onTap: widget.onTap,
      padding: const EdgeInsets.all(AppSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                flex: 3,
                child: ShaderMask(
                  shaderCallback: (Rect bounds) {
                    return LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        AppColors.cardBackground,
                        AppColors.cardBackground,
                        AppColors.cardBackground,
                        Colors.transparent
                      ],
                      stops: const [0.0, 0.8, 0.9, 1.0],
                    ).createShader(bounds);
                  },
                  blendMode: BlendMode.dstIn,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        Text(
                          label,
                          style: AppTextStyles.size17.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary),
                        ),
                        const SizedBox(width: AppSpacing.s16),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s16),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ShaderMask(
                    shaderCallback: (Rect bounds) {
                      return LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.transparent,
                          AppColors.cardBackground,
                          AppColors.cardBackground,
                          AppColors.cardBackground,
                        ],
                        stops: const [0.0, 0.1, 0.2, 1.0],
                      ).createShader(bounds);
                    },
                    blendMode: BlendMode.dstIn,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpacing.s2),
                      child: Row(
                        children: [
                          const SizedBox(width: AppSpacing.s16),
                          Text(
                            '${_current.toStringAsFixed(0)} / ${total.toStringAsFixed(0)} $unit',
                            style: AppTextStyles.size12.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16), // Restore spacing
          // Slider with compacted layout to match previous design
          SizedBox(
            height: AppSpacing.s16,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppColors.primary,
                inactiveTrackColor: AppColors.background,
                thumbColor: AppColors.cardBackground,
                trackHeight: 12,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                overlayShape: SliderComponentShape.noOverlay, // Remove ripple
                trackShape: _CustomTrackShape(),
              ),
              child: Slider(
                value: _current.clamp(0.0, total),
                min: 0.0,
                max: total,
                onChanged: (value) => _updateProgress(value),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomTrackShape extends RoundedRectSliderTrackShape {
  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final double trackHeight = sliderTheme.trackHeight!;
    final double trackLeft = offset.dx;
    final double trackTop =
        offset.dy + (parentBox.size.height - trackHeight) / 2;
    final double trackWidth = parentBox.size.width;
    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, trackHeight);
  }
}
