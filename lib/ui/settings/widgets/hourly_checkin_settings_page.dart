import 'package:flutter/material.dart';
import 'package:color/data/services/hourly_checkin_service.dart';
import 'package:color/domain/models/hourly_checkin_config.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_button.dart';
import 'package:color/ui/core/widgets/app_feedback.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/core/widgets/app_time_picker.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';

/// Local customization: lets the user decide how often the "#每时统计"
/// check-in reminder fires, and within which hours of the day.
class HourlyCheckInSettingsPage extends StatefulWidget {
  const HourlyCheckInSettingsPage({super.key});

  @override
  State<HourlyCheckInSettingsPage> createState() =>
      _HourlyCheckInSettingsPageState();
}

class _HourlyCheckInSettingsPageState extends State<HourlyCheckInSettingsPage> {
  HourlyCheckInConfig _config = HourlyCheckInConfig.disabled;
  bool _loading = true;
  bool _saving = false;

  static const List<int> _intervalOptions = [1, 2, 3, 4, 6];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final config = await UserStorage.getHourlyCheckInConfig();
    if (!mounted) return;
    setState(() {
      _config = config;
      _loading = false;
    });
  }

  void _setStartHour(int? value) {
    if (value == null) return;
    setState(() {
      final keepNextDay = _config.endNextDay &&
          value > HourlyCheckInConfig.nextDayMaxHour;
      var end = _config.endHour;
      if (!keepNextDay && end < value) end = value;
      _config = _config.copyWith(
        startHour: value,
        endHour: end,
        endNextDay: keepNextDay,
      );
    });
  }

  void _setEndValue(int? value) {
    if (value == null) return;
    setState(() {
      if (value >= 24) {
        _config = _config.copyWith(
          endHour: value - 24,
          endNextDay: true,
        );
      } else {
        _config = _config.copyWith(endHour: value, endNextDay: false);
      }
    });
  }

  int get _endValue => _config.endNextDay ? 24 + _config.endHour : _config.endHour;

  String get _reviewTimeLabel =>
      '${_config.reviewHour.toString().padLeft(2, '0')}:'
      '${_config.reviewMinute.toString().padLeft(2, '0')}';

  Future<void> _pickReviewTime() async {
    final picked = await showAppTimePicker(
      context,
      initialTime: TimeOfDay(
        hour: _config.reviewHour,
        minute: _config.reviewMinute,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _config = _config.copyWith(
        reviewHour: picked.hour,
        reviewMinute: picked.minute,
      );
    });
  }

  Future<void> _save() async {
    final l = UserStorage.l10n;
    setState(() => _saving = true);
    var saved = false;
    try {
      final config = _config.sanitized();
      saved = await UserStorage.saveHourlyCheckInConfig(config);
      if (!saved) {
        throw Exception(l.settingsWriteFailed);
      }
      final result = await HourlyCheckInService.instance.applyConfig(config);
      if (!mounted) return;
      setState(() {
        _config = config;
        _saving = false;
      });
      final String message;
      if (!result.supported) {
        message = l.hourlyCheckInUnsupported;
      } else if (result.hasPermissionWarning) {
        message = l.hourlyCheckInPermissionWarning;
      } else if (result.hasExactAlarmWarning) {
        message = l.hourlyCheckInExactAlarmWarning;
      } else {
        message = l.hourlyCheckInSaved;
      }
      ToastHelper.showInfo(context, message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ToastHelper.showErrorText(
        context,
        saved ? l.hourlyCheckInApplyFailed('$e') : l.hourlyCheckInSaveFailed('$e'),
      );
    }
  }

  Widget _card({required Widget child}) => AppSurface(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        child: child,
      );

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Text(text, style: AppTextStyles.title),
      );

  @override
  Widget build(BuildContext context) {
    final l = UserStorage.l10n;
    final activeTimes = _config.activeHourEntries
        .map(
          (entry) => entry.nextDay
              ? l.hourlyCheckInNextDayTime('${entry.hour}:00')
              : '${entry.hour}:00',
        )
        .join(l.hourlyCheckInTimeSeparator);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l.reminders)),
      body: _loading
          ? const AppLoading()
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: [
                _card(
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.hourlyCheckInEnableTitle),
                    subtitle: Text(l.hourlyCheckInEnableSubtitle),
                    value: _config.enabled,
                    onChanged: (v) =>
                        setState(() => _config = _config.copyWith(enabled: v)),
                  ),
                ),
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _title(l.hourlyCheckInIntervalTitle),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: _intervalOptions.map((hours) {
                          final selected = _config.intervalHours == hours;
                          return AppChip(
                            label: hours == 1
                                ? l.hourlyCheckInEveryHour
                                : l.hourlyCheckInEveryNHours(hours),
                            selected: selected,
                            onSelected: (_) => setState(
                              () => _config =
                                  _config.copyWith(intervalHours: hours),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _title(l.hourlyCheckInWindowTitle),
                      Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(l.hourlyCheckInFrom),
                              const SizedBox(width: AppSpacing.sm),
                              DropdownButton<int>(
                                key: const ValueKey<String>(
                                  'hourly_window_start',
                                ),
                                value: _config.startHour,
                                items: List.generate(
                                  24,
                                  (h) => DropdownMenuItem(
                                    value: h,
                                    child: Text('$h:00'),
                                  ),
                                ),
                                onChanged: _setStartHour,
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(l.hourlyCheckInTo),
                              const SizedBox(width: AppSpacing.sm),
                              DropdownButton<int>(
                                key: const ValueKey<String>(
                                  'hourly_window_end',
                                ),
                                value: _endValue,
                                items: [
                                  for (var h = _config.startHour;
                                      h <= 23;
                                      h++)
                                    DropdownMenuItem(
                                      value: h,
                                      child: Text('$h:00'),
                                    ),
                                  if (_config.startHour >
                                      HourlyCheckInConfig.nextDayMaxHour)
                                    for (var h = 0;
                                        h <= HourlyCheckInConfig.nextDayMaxHour;
                                        h++)
                                      DropdownMenuItem(
                                        value: 24 + h,
                                        child: Text(
                                          l.hourlyCheckInNextDayTime('$h:00'),
                                        ),
                                      ),
                                ],
                                onChanged: _setEndValue,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        l.hourlyCheckInActiveTimes(activeTimes),
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                _card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l.hourlyCheckInReviewTitle),
                        subtitle: Text(l.hourlyCheckInReviewSubtitle),
                        value: _config.reviewEnabled,
                        onChanged: (v) => setState(
                            () => _config = _config.copyWith(reviewEnabled: v)),
                      ),
                      if (_config.reviewEnabled)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(l.hourlyCheckInReviewTime),
                          trailing: Text(
                            _reviewTimeLabel,
                            style: AppTextStyles.title,
                          ),
                          onTap: _pickReviewTime,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: l.hourlyCheckInSave,
                  loading: _saving,
                  expand: true,
                  onPressed: _saving ? null : _save,
                ),
              ],
            ),
    );
  }
}
