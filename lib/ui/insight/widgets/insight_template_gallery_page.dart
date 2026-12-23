import 'package:flutter/material.dart';
import 'package:color/ui/core/cards/native_widget_factory.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/widgets/back_button.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

@visibleForTesting
String insightTemplateBuildError(String templateId) =>
    UserStorage.l10n.operationFailed(templateId);

class InsightTemplateGalleryPage extends StatelessWidget {
  const InsightTemplateGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = UserStorage.l10n.insightTemplateGalleryItems;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          UserStorage.l10n.insightTemplateGalleryTitle,
          style: AppTextStyles.size18.copyWith(
              fontFamily: 'PingFang SC',
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary),
        ),
        centerTitle: true,
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        elevation: 0,
        leading: const AppBackButton(),
      ),
      backgroundColor: AppColors.background,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.s20),
        children: [
          for (final item in items)
            _buildSection(item.label, item.templateId, item.data),
        ],
      ),
    );
  }

  Widget _buildSection(
      String label, String templateId, Map<String, dynamic> data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding:
              const EdgeInsets.only(bottom: AppSpacing.s8, top: AppSpacing.s22),
          child: Text(
            label,
            style: AppTextStyles.size14.copyWith(
                fontWeight: FontWeight.bold, color: AppColors.textSecondary),
          ),
        ),
        NativeWidgetFactory.build(templateId, data) ??
            Container(
              padding: const EdgeInsets.all(AppSpacing.s20),
              color: AppColors.dangerContainer,
              child: Text(insightTemplateBuildError(templateId)),
            ),
      ],
    );
  }
}
