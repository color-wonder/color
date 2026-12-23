import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:color/ui/core/cards/ui/glass_card.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/formatters.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';

class DurationCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final VoidCallback? onTap;
  final String? cardId;
  final int? configIndex;
  final Function(String cardId, int configIndex, Map<String, dynamic> data)?
      onUpdate;

  const DurationCard({
    super.key,
    required this.data,
    this.onTap,
    this.cardId,
    this.configIndex,
    this.onUpdate,
  });

  @override
  State<DurationCard> createState() => _DurationCardState();
}

class _DurationCardState extends State<DurationCard>
    with WidgetsBindingObserver {
  late int _totalDuration;
  late int _remaining;
  late bool _isRunning;
  int _completionCount = 0;
  DateTime? _lastTick;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeState();
  }

  @override
  void didUpdateWidget(DurationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.data != oldWidget.data) {
      // Basic check, might need deeper comparison to avoid resetting active timer
      // For now, if external data updates, we re-sync but try to preserve running state if implied
    }
  }

  void _initializeState() {
    // 'elapsed' is used as the total duration to count down from
    _totalDuration = (widget.data['elapsed'] as num?)?.toInt() ?? 0;

    // 'remaining' is the current countdown value. If null, start from total.
    _remaining = (widget.data['remaining'] as num?)?.toInt() ?? _totalDuration;

    _completionCount = (widget.data['completion_count'] as num?)?.toInt() ?? 0;

    _isRunning = widget.data['is_running'] ?? false;
    final lastTickStr = widget.data['last_tick'] as String?;
    if (lastTickStr != null) {
      _lastTick = DateTime.tryParse(lastTickStr);
    }

    if (_isRunning && _lastTick != null) {
      // Calculate time passed while away/inactive
      final now = DateTime.now();
      final difference = now.difference(_lastTick!).inSeconds;
      if (difference > 0) {
        _remaining -= difference;
        if (_remaining < 0) _remaining = 0;
      }
      _startLocalTimer();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_isRunning && _lastTick != null) {
        final now = DateTime.now();
        final difference = now.difference(_lastTick!).inSeconds;
        if (difference > 0) {
          setState(() {
            _remaining -= difference;
            if (_remaining < 0) _remaining = 0;
            _lastTick = now;
          });
        }
      }
    }
  }

  void _startLocalTimer() {
    _timer?.cancel();
    _lastTick = DateTime.now();
    _timer = Timer.periodic(AppDurations.sec1, (timer) {
      if (_remaining <= 0) {
        // Timer finished
        _stopTimer();
        setState(() {
          // Reset to initial duration
          _remaining = _totalDuration;
          // Increment completion count
          _completionCount++;
          // Ensure it stops
          _isRunning = false;
          _lastTick = null;
        });

        // Persist completion count
        if (widget.cardId != null &&
            widget.configIndex != null &&
            widget.onUpdate != null) {
          widget.onUpdate!(widget.cardId!, widget.configIndex!, {
            'completion_count': _completionCount,
            'is_running': false,
            'last_tick': null,
          });
        }
        return;
      }
      setState(() {
        _remaining--;
        // _lastTick = DateTime.now();
      });
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _lastTick = null;
    });
  }

  void _toggleTimer() {
    if (_remaining <= 0) {
      setState(() {
        _remaining = _totalDuration;
      });
    }

    if (_isRunning) {
      _stopTimer();
    } else {
      setState(() {
        _isRunning = true;
      });
      _startLocalTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final String title = widget.data['title'] ?? 'Duration';
    final String durationStr = formatDuration(Duration(seconds: _remaining));

    return GlassCard(
      onTap: widget.onTap,
      backgroundColor: AppColors.cardBackground,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          // Decorative Blobs (Background) - Kept from original
          Positioned(
            top: -30,
            right: -20,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s20),
            child: Row(
              children: [
                // Icon + Duration
                Expanded(
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: _toggleTimer,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: _isRunning
                                    ? AppColors.success // Emerald
                                    : AppColors.border),
                          ),
                          child: Icon(
                              _isRunning ? Icons.timer : Icons.timer_outlined,
                              color: _isRunning
                                  ? AppColors.success // Emerald
                                  : AppColors.primary, // Indigo-200
                              size: AppControlSizes.iconMd),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.access_time,
                                    size: AppControlSizes.s12, color: AppColors.textSecondary),
                                const SizedBox(width: AppSpacing.s6),
                                Text(
                                  durationStr,
                                  style: AppTextStyles.size14.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s2),
                            Text(
                              title,
                              style: AppTextStyles.size12.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textTertiary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Completion Count
                if (_completionCount > 0)
                  Padding(
                    padding: const EdgeInsets.only(left: AppSpacing.s16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _completionCount.toString(),
                          style: AppTextStyles.size24.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.success,
                              height: 1.0),
                        ),
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          AppLocalizations.of(context)!.timesLabel,
                          style: AppTextStyles.size10.copyWith(
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                              color: AppColors.textTertiary),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
