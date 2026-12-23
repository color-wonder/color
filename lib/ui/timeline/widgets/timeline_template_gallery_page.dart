import 'package:flutter/material.dart';
import 'package:color/domain/models/tag_model.dart';
import 'package:color/l10n/template_gallery_l10n.dart';
import 'package:color/ui/core/cards/native_card_factory.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/widgets/back_button.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

/// Timeline 卡片模板展示页面
/// 展示所有支持的 Timeline 卡片模板及示例数据
class TimelineTemplateGalleryPage extends StatelessWidget {
  const TimelineTemplateGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sections = UserStorage.l10n.timelineTemplateGallerySections;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          UserStorage.l10n.timelineTemplateGalleryTitle,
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
          for (final section in sections) ...[
            _buildCategoryHeader(section.title),
            for (final item in section.items) _buildTemplateItem(context, item),
          ],
          const SizedBox(height: AppSpacing.s24),
        ],
      ),
    );
  }

  Widget _buildTemplateItem(BuildContext context, TemplateGalleryItem item) {
    if (item.wrapped) {
      return _buildWrappedSection(
        context,
        item.label,
        item.templateId,
        item.data,
        title: item.title,
      );
    }
    return _buildSection(
      context,
      item.label,
      item.templateId,
      item.data,
      title: item.title,
    );
  }

  /// 分类标题
  Widget _buildCategoryHeader(String title) {
    return Padding(
      padding:
          const EdgeInsets.only(top: AppSpacing.s32, bottom: AppSpacing.s8),
      child: Row(
        children: [
          AppSurface(
            width: 4,
            height: 16,
            padding: EdgeInsets.zero,
            color: AppColors.primary,
            radius: BorderRadius.circular(AppRadius.s2),
          ),
          const SizedBox(width: AppSpacing.s8),
          Text(
            title,
            style: AppTextStyles.size16.copyWith(
                fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }

  /// 普通卡片区块
  Widget _buildSection(
    BuildContext context,
    String label,
    String templateId,
    Map<String, dynamic> data, {
    required String title,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(
              top: AppSpacing.s24, bottom: AppSpacing.s12),
          child: Text(
            label,
            style: AppTextStyles.size14.copyWith(
                fontWeight: FontWeight.bold, color: AppColors.textSecondary),
          ),
        ),
        NativeCardFactory.build(
          templateId: templateId,
          data: data,
          title: title,
          status: 'completed',
          onTap: () => _openPreview(context, templateId, data, title),
        ),
      ],
    );
  }

  /// 带背景包装的卡片区块（用于自身没有背景的 compact_card 等）
  Widget _buildWrappedSection(
    BuildContext context,
    String label,
    String templateId,
    Map<String, dynamic> data, {
    required String title,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(
              top: AppSpacing.s24, bottom: AppSpacing.s12),
          child: Text(
            label,
            style: AppTextStyles.size14.copyWith(
                fontWeight: FontWeight.bold, color: AppColors.textSecondary),
          ),
        ),
        GestureDetector(
          onTap: () => _openPreview(context, templateId, data, title),
          child: AppSurface(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s20, vertical: AppSpacing.s16),
            color: AppColors.cardBackground,
            radius: BorderRadius.circular(AppRadius.s20),
            boxShadow: [
                BoxShadow(
                  color: AppColors.shadowCard,
                  blurRadius: 16,
                  offset: const Offset(0, 2),
                ),
              ],
            child: NativeCardFactory.build(
              templateId: templateId,
              data: data,
              title: title,
              status: 'completed',
            ),
          ),
        ),
      ],
    );
  }

  void _openPreview(BuildContext context, String templateId,
      Map<String, dynamic> data, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _TemplatePreviewPage(
          templateId: templateId,
          data: data,
          title: title,
        ),
      ),
    );
  }
}

/// 卡片模板预览详情页 — 模拟详情页布局
class _TemplatePreviewPage extends StatelessWidget {
  final String templateId;
  final Map<String, dynamic> data;
  final String title;

  const _TemplatePreviewPage({
    required this.templateId,
    required this.data,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final tags = (data['tags'] as List<dynamic>?)?.cast<String>() ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s16, vertical: AppSpacing.s8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AppBackButton(),
                  Text(
                    templateId,
                    style: AppTextStyles.size12.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.textTertiary),
                  ),
                  const SizedBox(width: AppSpacing.s32),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.s20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    if (title.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s16),
                        child: Text(
                          title,
                          style: AppTextStyles.size24.copyWith(
                              fontFamily: 'PingFang SC',
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                              height: 1.375,
                              letterSpacing: -0.45),
                        ),
                      ),
                    // Tags
                    if (tags.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s16),
                        child: Wrap(
                          spacing: 8,
                          children: tags
                              .map((t) => Text(
                                    displayTagName(t),
                                    style: AppTextStyles.size16.copyWith(
                                        fontFamily: 'PingFang SC',
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.primary),
                                  ))
                              .toList(),
                        ),
                      ),
                    // Card
                    NativeCardFactory.build(
                      templateId: templateId,
                      data: data,
                      title: title,
                      status: 'completed',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
