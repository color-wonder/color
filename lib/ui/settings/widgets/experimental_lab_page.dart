import 'package:flutter/material.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

class ExperimentalLabPage extends StatelessWidget {
  const ExperimentalLabPage({
    super.key,
    required this.router,
  });

  final ColorRouter router;

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.experimentalLab),
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.s20, AppSpacing.s12, AppSpacing.s20, AppSpacing.s24),
          children: [
            Text(
              l10n.experimentalLabDescription,
              style: AppTextStyles.size14
                  .copyWith(height: 1.55, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
