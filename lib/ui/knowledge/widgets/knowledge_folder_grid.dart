import 'package:flutter/material.dart';
import 'package:color/domain/models/library_document.dart';
import 'package:color/utils/user_storage.dart';

import 'knowledge_directory_page.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

const _folderArchive = Color(0xFF6E655B); // health-guard: allow 知识库文件夹配色固定色板
const _folderTeal = Color(0xFF5A7D6C); // health-guard: allow 知识库文件夹配色固定色板
const _folderAmber = Color(0xFFB5893E); // health-guard: allow 知识库文件夹配色固定色板

class KnowledgeFolderGrid extends StatelessWidget {
  const KnowledgeFolderGrid({
    super.key,
    required this.folders,
    required this.rootCounts,
    this.extraCategories = const [],
    this.removedDefaultCategories = const {},
    this.onReturn,
  });

  final List<LibraryFolder> folders;
  final Map<String, int> rootCounts;
  final List<String> extraCategories;
  final Set<String> removedDefaultCategories;
  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context) {
    final l = UserStorage.l10n;
    final defaults = [
      (
        'Projects',
        l.pkmCategoryProject,
        l.pkmCategoryProjectSubtitle,
        AppColors.primary,
        Icons.track_changes_outlined
      ),
      (
        'Areas',
        l.pkmCategoryArea,
        l.pkmCategoryAreaSubtitle,
        AppColors.mineralBlue,
        Icons.grid_view_rounded
      ),
      (
        'Resources',
        l.pkmCategoryResource,
        l.pkmCategoryResourceSubtitle,
        AppColors.warmAmber,
        Icons.auto_stories_outlined
      ),
      (
        'Archives',
        l.pkmCategoryArchive,
        l.pkmCategoryArchiveSubtitle,
        _folderArchive,
        Icons.inventory_2_outlined
      ),
    ];
    final activeDefaults = defaults
        .where((entry) =>
            !removedDefaultCategories.contains(entry.$1) ||
            (rootCounts[entry.$1] ?? 0) > 0)
        .toList();
    final children = List.generate(activeDefaults.length, (index) {
      final (root, title, desc, color, icon) = activeDefaults[index];
      final folder = index < folders.length ? folders[index] : null;
      return _buildFolderRow(
        title: folder?.name ?? title,
        desc: folder?.latest.title ?? desc,
        count: folder?.documentCount ?? rootCounts[root] ?? 0,
        color: color,
        icon: icon,
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  KnowledgeDirectoryPage(path: folder?.path ?? root),
            ),
          );
          onReturn?.call();
        },
      );
    });
    final extraColors = [
      AppColors.terracotta,
      _folderTeal,
      _folderAmber,
      AppColors.accentPurple,
    ];
    for (var i = 0; i < extraCategories.length; i++) {
      final name = extraCategories[i];
      if (name.trim().isEmpty || defaults.any((entry) => entry.$1 == name)) {
        continue;
      }
      children.add(_buildFolderRow(
        title: name,
        desc: '',
        count: rootCounts[name] ?? 0,
        color: extraColors[i % extraColors.length],
        icon: Icons.folder_outlined,
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => KnowledgeDirectoryPage(path: name),
            ),
          );
          onReturn?.call();
        },
      ));
    }
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.s12),
          children[i],
        ],
      ],
    );
  }

  Widget _buildFolderRow({
    required String title,
    required String desc,
    required int count,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return AppSurface(
      key: ValueKey('knowledge_folder_row_$title'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s14,
      ),
      color: AppColors.cardBackground,
      radius: AppRadius.lgAll,
      border: Border.all(
        color: AppColors.border.withValues(alpha: 0.55),
      ),
      onTap: onTap,
      child: Row(
        children: [
          AppSurface(
            width: AppControlSizes.s44,
            height: AppControlSizes.s44,
            padding: EdgeInsets.zero,
            color: color.withValues(alpha: 0.14),
            radius: AppRadius.mdAll,
            alignment: Alignment.center,
            child: Icon(icon, color: color, size: AppControlSizes.iconMd),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.size16.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (desc.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    desc,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.size12.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          AppSurface(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s8,
              vertical: AppSpacing.s2,
            ),
            color: AppColors.iconBgLight,
            radius: BorderRadius.circular(AppRadius.pill),
            child: Text(
              '$count',
              style: AppTextStyles.size12.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s4),
          Icon(
            Icons.chevron_right_rounded,
            size: AppControlSizes.s21,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    );
  }
}
