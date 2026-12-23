import 'package:flutter/material.dart';
import 'package:color/l10n/supported_languages.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

Future<String?> showLanguagePickerSheet({
  required BuildContext context,
  required String selectedLocaleTag,
  required String title,
}) {
  return showAppSheet<String>(
    context: context,
    builder: (context) => LanguagePickerSheet(
      selectedLocaleTag: selectedLocaleTag,
      title: title,
    ),
  );
}

class LanguageValueButton extends StatelessWidget {
  const LanguageValueButton({
    super.key,
    required this.localeTag,
    required this.onTap,
    this.compact = false,
    this.trailingIcon = Icons.keyboard_arrow_down,
  });

  final String localeTag;
  final VoidCallback onTap;
  final bool compact;
  final IconData trailingIcon;

  @override
  Widget build(BuildContext context) {
    final language = supportedLanguageByTag(localeTag);
    if (compact) {
      return _CompactLanguageValueButton(
        language: language,
        onTap: onTap,
        trailingIcon: trailingIcon,
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.s12),
        onTap: onTap,
        child: AppSurface(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s14, vertical: AppSpacing.s12),
          color: AppColors.background,
          radius: BorderRadius.circular(AppRadius.s12),
          border: Border.all(color: AppColors.border),
          child: Row(
            children: [
              Icon(
                Icons.translate_outlined,
                size: AppControlSizes.iconMd,
                color: AppColors.textTertiary,
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      language.nativeName,
                      style: AppTextStyles.size15.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      language.englishName,
                      style: AppTextStyles.size12
                          .copyWith(color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Icon(
                trailingIcon,
                size: AppControlSizes.iconMd,
                color: AppColors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactLanguageValueButton extends StatelessWidget {
  const _CompactLanguageValueButton({
    required this.language,
    required this.onTap,
    required this.trailingIcon,
  });

  final SupportedLanguage language;
  final VoidCallback onTap;
  final IconData trailingIcon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.s10),
        onTap: onTap,
        child: AppSurface(
          constraints: const BoxConstraints(minHeight: 38, maxWidth: 176),
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s12, vertical: AppSpacing.s8),
          color: AppColors.primary.withValues(alpha: 0.08),
          radius: BorderRadius.circular(AppRadius.s10),
          border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.18),
            ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  language.nativeName,
                  style: AppTextStyles.size13.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.s4),
              Icon(
                trailingIcon,
                size: AppControlSizes.s18,
                color: AppColors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LanguagePickerSheet extends StatelessWidget {
  const LanguagePickerSheet({
    super.key,
    required this.selectedLocaleTag,
    required this.title,
  });

  final String selectedLocaleTag;
  final String title;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.72;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.s10),
            AppSurface(
              width: 36,
              height: 4,
              padding: EdgeInsets.zero,
              color: AppColors.border,
              radius: BorderRadius.circular(AppRadius.pill),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s18,
                  AppSpacing.s12, AppSpacing.s12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: AppTextStyles.size18.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary),
                    ),
                  ),
                  IconButton(
                    tooltip:
                        MaterialLocalizations.of(context).closeButtonTooltip,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s12, 0, AppSpacing.s12, AppSpacing.s16),
                itemCount: supportedLanguages.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s4),
                itemBuilder: (context, index) {
                  final language = supportedLanguages[index];
                  final selected = language.localeTag == selectedLocaleTag;

                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.s12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s16, vertical: AppSpacing.s4),
                    selected: selected,
                    selectedTileColor:
                        AppColors.primary.withValues(alpha: 0.08),
                    title: Text(
                      language.nativeName,
                      style: AppTextStyles.size15.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary),
                    ),
                    subtitle: Text(
                      language.englishName,
                      style: AppTextStyles.size13
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    trailing: selected
                        ? Icon(
                            Icons.check_rounded,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () => Navigator.pop(context, language.localeTag),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
