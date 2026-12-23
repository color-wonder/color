import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:color/l10n/app_localizations_ext.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_button.dart';
import 'package:color/ui/core/widgets/app_feedback.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/user_storage.dart';

/// Default quick-pick times shown by the shared time picker.
const List<TimeOfDay> kAppTimePickerDefaultPresets = <TimeOfDay>[
  TimeOfDay(hour: 8, minute: 0),
  TimeOfDay(hour: 12, minute: 0),
  TimeOfDay(hour: 18, minute: 0),
  TimeOfDay(hour: 21, minute: 0),
];

/// Parses free-form manual time input. Accepts `HH:mm`, `H:mm` and `HHmm`
/// (full-width colons and surrounding spaces are tolerated).
///
/// Returns `null` when the text is not a valid 24-hour time.
TimeOfDay? parseAppTimeInput(String raw) {
  var text = raw.trim().replaceAll('：', ':').replaceAll(' ', '');
  if (text.isEmpty) return null;

  String hourText;
  String minuteText;
  if (text.contains(':')) {
    final parts = text.split(':');
    if (parts.length != 2) return null;
    hourText = parts[0];
    minuteText = parts[1];
    if (minuteText.length != 2) return null;
  } else {
    if (!RegExp(r'^\d+$').hasMatch(text)) return null;
    if (text.length == 3) {
      text = text.padLeft(4, '0');
    }
    if (text.length != 4) return null;
    hourText = text.substring(0, 2);
    minuteText = text.substring(2);
  }

  if (!RegExp(r'^\d{1,2}$').hasMatch(hourText) ||
      !RegExp(r'^\d{2}$').hasMatch(minuteText)) {
    return null;
  }
  final hour = int.parse(hourText);
  final minute = int.parse(minuteText);
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
  return TimeOfDay(hour: hour, minute: minute);
}

/// Formats [time] as `HH:mm` on the 24-hour clock.
String formatAppTime24(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

/// Shared 24-hour time picker (wheel + quick presets + keyboard input).
///
/// Returns `null` when dismissed.
Future<TimeOfDay?> showAppTimePicker(
  BuildContext context, {
  required TimeOfDay initialTime,
  String? title,
  List<TimeOfDay> presets = kAppTimePickerDefaultPresets,
}) {
  return showAppSheet<TimeOfDay>(
    context: context,
    showDragHandle: true,
    builder: (_) => AppTimePickerSheet(
      initialTime: initialTime,
      title: title,
      presets: presets,
    ),
  );
}

/// Selectable wheel / keyboard time sheet. Used by every time-of-day entry
/// (scheduled summaries, hourly check-in, card time editing, todo reminders).
class AppTimePickerSheet extends StatefulWidget {
  const AppTimePickerSheet({
    super.key,
    required this.initialTime,
    this.title,
    this.presets = kAppTimePickerDefaultPresets,
  });

  final TimeOfDay initialTime;
  final String? title;
  final List<TimeOfDay> presets;

  @override
  State<AppTimePickerSheet> createState() => _AppTimePickerSheetState();
}

class _AppTimePickerSheetState extends State<AppTimePickerSheet> {
  late int _hour;
  late int _minute;
  late final FixedExtentScrollController _hourController;
  late final FixedExtentScrollController _minuteController;
  late final TextEditingController _manualController;
  final FocusNode _manualFocus = FocusNode();

  bool _manualInput = false;
  bool _showInvalid = false;

  @override
  void initState() {
    super.initState();
    _hour = widget.initialTime.hour;
    _minute = widget.initialTime.minute;
    _hourController =
        FixedExtentScrollController(initialItem: _hour);
    _minuteController =
        FixedExtentScrollController(initialItem: _minute);
    _manualController = TextEditingController(
      text: formatAppTime24(widget.initialTime),
    );
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    _manualController.dispose();
    _manualFocus.dispose();
    super.dispose();
  }

  TimeOfDay get _selectedTime => TimeOfDay(hour: _hour, minute: _minute);

  void _syncManualText() {
    _manualController.value = TextEditingValue(
      text: formatAppTime24(_selectedTime),
      selection: TextSelection.collapsed(
        offset: formatAppTime24(_selectedTime).length,
      ),
    );
  }

  void _applyPreset(TimeOfDay time) {
    setState(() {
      _hour = time.hour;
      _minute = time.minute;
      _manualInput = false;
      _showInvalid = false;
    });
    _syncManualText();
    if (_hourController.hasClients) _hourController.jumpToItem(_hour);
    if (_minuteController.hasClients) _minuteController.jumpToItem(_minute);
  }

  void _setManualMode(bool manual) {
    if (_manualInput == manual) return;
    if (!manual) {
      final parsed = parseAppTimeInput(_manualController.text);
      if (parsed == null) {
        setState(() => _showInvalid = true);
        return;
      }
      _hour = parsed.hour;
      _minute = parsed.minute;
    }
    setState(() {
      _manualInput = manual;
      _showInvalid = false;
    });
    if (manual) {
      _syncManualText();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _manualFocus.requestFocus();
      });
    } else {
      _manualFocus.unfocus();
      if (_hourController.hasClients) _hourController.jumpToItem(_hour);
      if (_minuteController.hasClients) _minuteController.jumpToItem(_minute);
    }
  }

  void _onManualChanged(String raw) {
    final parsed = parseAppTimeInput(raw);
    setState(() {
      if (parsed != null) {
        _hour = parsed.hour;
        _minute = parsed.minute;
        _showInvalid = false;
      }
    });
  }

  void _save() {
    if (_manualInput) {
      final parsed = parseAppTimeInput(_manualController.text);
      if (parsed == null) {
        setState(() => _showInvalid = true);
        return;
      }
      Navigator.of(context).pop(parsed);
      return;
    }
    Navigator.of(context).pop(_selectedTime);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final selectedLabel = formatAppTime24(_selectedTime);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s4,
        AppSpacing.s20,
        AppSpacing.s16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title ?? l10n.appTimePickerTitle,
                  style: AppTextStyles.title,
                ),
              ),
              Text(
                selectedLabel,
                key: const ValueKey<String>('app_time_picker_selected_label'),
                style: AppTextStyles.size20.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          if (widget.presets.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s12),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final preset in widget.presets)
                  AppChip(
                    key: ValueKey<String>(
                      'app_time_picker_preset_${formatAppTime24(preset)}',
                    ),
                    label: formatAppTime24(preset),
                    selected: !_manualInput &&
                        preset.hour == _hour &&
                        preset.minute == _minute,
                    onSelected: (_) => _applyPreset(preset),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.s12),
          if (_manualInput)
            _buildManualInput(l10n)
          else
            _buildWheels(),
          if (_showInvalid) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(
              l10n.appTimePickerInvalidTime,
              key: const ValueKey<String>('app_time_picker_error'),
              textAlign: TextAlign.center,
              style: AppTextStyles.size13.copyWith(color: AppColors.danger),
            ),
          ],
          const SizedBox(height: AppSpacing.s12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppChip(
                key: const ValueKey<String>('app_time_picker_wheel_mode'),
                label: l10n.appTimePickerWheelMode,
                selected: !_manualInput,
                onSelected: (_) => _setManualMode(false),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppChip(
                key: const ValueKey<String>('app_time_picker_keyboard_mode'),
                label: l10n.appTimePickerKeyboardMode,
                selected: _manualInput,
                onSelected: (_) => _setManualMode(true),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.cancel,
                  variant: AppButtonVariant.text,
                  expand: true,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                flex: 2,
                child: AppButton(
                  key: const ValueKey<String>('app_time_picker_save'),
                  label: l10n.save,
                  expand: true,
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildManualInput(AppLocalizationsExt l10n) {
    return Column(
      children: [
        TextField(
          key: const ValueKey<String>('app_time_picker_manual_field'),
          controller: _manualController,
          focusNode: _manualFocus,
          keyboardType: TextInputType.datetime,
          textAlign: TextAlign.center,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9:：]')),
          ],
          style: AppTextStyles.size32.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          decoration: InputDecoration(
            hintText: l10n.appTimePickerManualHint,
            counterText: '',
            errorText: _showInvalid ? l10n.appTimePickerInvalidTime : null,
          ),
          onChanged: _onManualChanged,
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: AppSpacing.s8),
      ],
    );
  }

  Widget _buildWheels() {
    return SizedBox(
      height: AppSpacing.s160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          IgnorePointer(
            child: SizedBox(
              height: AppSpacing.s40,
              width: double.infinity,
              child: AppSurface(
                padding: EdgeInsets.zero,
                color: AppColors.iconBgLight,
                radius: AppRadius.mdAll,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _WheelColumn(
                  key: const ValueKey<String>('app_time_picker_hour_wheel'),
                  controller: _hourController,
                  count: 24,
                  selectedValue: _hour,
                  onChanged: (value) {
                    setState(() {
                      _hour = value;
                      _showInvalid = false;
                    });
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                ),
                child: Text(
                  ':',
                  style: AppTextStyles.size22.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Expanded(
                child: _WheelColumn(
                  key: const ValueKey<String>('app_time_picker_minute_wheel'),
                  controller: _minuteController,
                  count: 60,
                  selectedValue: _minute,
                  onChanged: (value) {
                    setState(() {
                      _minute = value;
                      _showInvalid = false;
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WheelColumn extends StatelessWidget {
  const _WheelColumn({
    super.key,
    required this.controller,
    required this.count,
    required this.selectedValue,
    required this.onChanged,
  });

  final FixedExtentScrollController controller;
  final int count;
  final int selectedValue;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: AppSpacing.s40,
      physics: const FixedExtentScrollPhysics(),
      diameterRatio: 1.7,
      perspective: 0.002,
      onSelectedItemChanged: (index) => onChanged(index % count),
      childDelegate: ListWheelChildLoopingListDelegate(
        children: [
          for (var index = 0; index < count; index++)
            Center(
              child: Text(
                index.toString().padLeft(2, '0'),
                style: AppTextStyles.size22.copyWith(
                  fontWeight: index == selectedValue
                      ? FontWeight.w500
                      : FontWeight.w400,
                  color: index == selectedValue
                      ? AppColors.primary
                      : AppColors.textTertiary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
