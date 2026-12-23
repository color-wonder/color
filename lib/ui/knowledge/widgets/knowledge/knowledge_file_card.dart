import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/ui/knowledge/widgets/knowledge/knowledge_move_dialog.dart';
import 'package:color/ui/knowledge/widgets/knowledge_file_page.dart';
import 'package:color/utils/user_storage.dart';
import 'package:path/path.dart' as path;
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class KnowledgeFileCard extends StatelessWidget {
  final Map<String, dynamic> item;

  final VoidCallback? onReturn;
  const KnowledgeFileCard({
    this.onReturn,
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final name = item['name'] ?? '';
    final isMd = path.extension(name).toLowerCase() == '.md';
    final bool isAiGenerated = item['is_ai_generated'] ?? true;

    return GestureDetector(
      onTap: () async {
        if (isMd) {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => KnowledgeFilePage(filePath: item['path']),
            ),
          );
          onReturn?.call();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(UserStorage.l10n.onlyMarkdownPreview)),
          );
        }
      },
      child: AppSurface(
        margin: const EdgeInsets.only(bottom: AppSpacing.s12),
        padding: const EdgeInsets.all(AppSpacing.s20),
        color: AppColors.cardBackground,
        radius: BorderRadius.circular(AppRadius.s20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.72)),
        boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        child: Row(
          children: [
            // File icon with background
            AppSurface(
              width: 40,
              height: 40,
              padding: EdgeInsets.zero,
              color: AppColors.iconBgLight,
              radius: BorderRadius.circular(AppRadius.s20),
              child: Center(
                child: SvgPicture.asset(
                  'assets/icons/file_doc.svg',
                  width: 26,
                  height: 26,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTextStyles.size14.copyWith(
                        fontWeight: FontWeight.w500,
                        height: 20 / 14,
                        letterSpacing: -0.15,
                        color: AppColors.textPrimary),
                  ),
                  if (isAiGenerated) ...[
                    const SizedBox(height: AppSpacing.s6),
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/ai_sparkle.svg',
                          width: 13,
                          height: 13,
                        ),
                        const SizedBox(width: AppSpacing.s4),
                        Text(
                          UserStorage.l10n.aiGeneratedLabel,
                          style: AppTextStyles.size10.copyWith(
                              fontWeight: FontWeight.w400,
                              height: 20 / 10,
                              letterSpacing: -0.15,
                              color: AppColors.warmAmber),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (isMd)
              PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_vert,
                  color: AppColors.textTertiary,
                  size: AppControlSizes.iconMd,
                ),
                onSelected: (action) async {
                  final filePath = item['path'] as String? ?? '';
                  if (filePath.isEmpty) return;
                  if (action == 'edit') {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => KnowledgeFilePage(
                          filePath: filePath,
                          initialEdit: true,
                        ),
                      ),
                    );
                    onReturn?.call();
                  } else if (action == 'move') {
                    final moved = await moveKnowledgeDocumentWithDialog(
                      context,
                      currentPath: filePath,
                      router: ColorRouter(),
                    );
                    if (moved != null) {
                      onReturn?.call();
                    }
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text(UserStorage.l10n.cardEditTitle),
                  ),
                  PopupMenuItem(
                    value: 'move',
                    child: Text(UserStorage.l10n.libraryMove),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
