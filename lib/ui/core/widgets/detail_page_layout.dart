import 'package:flutter/material.dart';
import 'package:color/ui/core/widgets/back_button.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

class DetailPageLayout extends StatelessWidget {
  final String title;
  final String icon;
  final String? type;
  final Widget child;
  final String subTitle;
  final List<Widget>? actions;

  const DetailPageLayout({
    super.key,
    required this.title,
    required this.icon,
    this.type,
    required this.child,
    this.subTitle = '',
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Top spacing
              SliverToBoxAdapter(
                child: SizedBox(height: topPadding + 56),
              ),

              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s24, 0, AppSpacing.s24, AppSpacing.s120),
                  child: child,
                ),
              ),
            ],
          ),

          // Top bar: back + title + actions
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              color: AppColors.background,
              padding: EdgeInsets.fromLTRB(AppSpacing.s16,
                  topPadding + AppSpacing.s8, AppSpacing.s16, AppSpacing.s12),
              child: Row(
                children: [
                  const AppBackButton(),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Text(
                      UserStorage.l10n.aiInsightDetail,
                      style: AppTextStyles.size16.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary),
                    ),
                  ),
                  if (actions != null) ...actions!,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
