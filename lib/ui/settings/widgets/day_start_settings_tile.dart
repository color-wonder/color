import 'package:flutter/material.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/ui/core/widgets/app_time_picker.dart';
import 'package:color/utils/day_boundary.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';

const List<TimeOfDay> _dayStartPresets = <TimeOfDay>[
  TimeOfDay(hour: 0, minute: 0),
  TimeOfDay(hour: 1, minute: 0),
  TimeOfDay(hour: 4, minute: 0),
  TimeOfDay(hour: 6, minute: 0),
];

/// Opens the shared time picker and persists the chosen day boundary.
Future<void> openDayStartPicker(BuildContext context) async {
  final l10n = UserStorage.l10n;
  final start = DayBoundary.startMinutes;
  final picked = await showAppTimePicker(
    context,
    initialTime: TimeOfDay(hour: start ~/ 60, minute: start % 60),
    title: l10n.dayStartSettingTitle,
    presets: _dayStartPresets,
  );
  if (picked == null) return;
  await DayBoundary.setStartMinutes(picked.hour * 60 + picked.minute);
  if (context.mounted) {
    ToastHelper.showSuccess(context, l10n.dayStartUpdated);
  }
}

/// Settings row that displays and edits the logical day start time.
class DayStartSettingTile extends StatelessWidget {
  const DayStartSettingTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return ValueListenableBuilder<int>(
      valueListenable: DayBoundary.notifier,
      builder: (context, minutes, _) {
        return AppSurface(
          padding: const EdgeInsets.all(AppSpacing.s20),
          color: AppColors.cardBackground,
          radius: BorderRadius.circular(AppRadius.s16),
          onTap: () => openDayStartPicker(context),
          child: Row(
            children: [
              Icon(
                Icons.schedule_outlined,
                color: AppColors.primary,
                size: AppControlSizes.s22,
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.dayStartSettingTitle,
                      style: AppTextStyles.size16.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      l10n.dayStartSettingSubtitle,
                      style: AppTextStyles.size13
                          .copyWith(color: AppColors.textTertiary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Text(
                LogicalDay.formatMinutes(minutes),
                key: const ValueKey<String>('day_start_value'),
                style: AppTextStyles.size16.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.chevron_right,
                color: AppColors.textTertiary,
                size: AppControlSizes.iconMd,
              ),
            ],
          ),
        );
      },
    );
  }
}
