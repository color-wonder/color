import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import 'package:color/data/repositories/color_router.dart';
import 'package:color/data/repositories/pkm.dart'
    show canonicalDefaultCategories, canonicalDefaultCategoryName;
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/knowledge/view_models/knowledge_base_viewmodel.dart';
import 'package:color/utils/result.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

/// Shows a folder-browser dialog to pick a destination folder (and optional
/// new filename) for [currentPath], then moves the document and refreshes
/// [KnowledgeBaseViewModel] when present. Returns the new path on success.
Future<String?> moveKnowledgeDocumentWithDialog(
  BuildContext context, {
  required String currentPath,
  required ColorRouter router,
}) async {
  final target = await showDialog<String>(
    context: context,
    builder: (_) => _KnowledgeMoveDialog(
      currentPath: currentPath,
      router: router,
    ),
  );
  if (target == null || target == currentPath || !context.mounted) {
    return null;
  }
  final result = await router.moveLibraryDocument(currentPath, target);
  if (!context.mounted) return null;
  return result.when(
    onOk: (_) {
      context.read<KnowledgeBaseViewModel?>()?.fetchData(forceRefresh: true);
      ToastHelper.showSuccess(context, UserStorage.l10n.saveSuccess);
      return target;
    },
    onError: (e, _) {
      ToastHelper.showError(
        context,
        UserStorage.l10n.operationFailed(e.toString()),
      );
      return null;
    },
  );
}

class _KnowledgeMoveDialog extends StatefulWidget {
  const _KnowledgeMoveDialog({
    required this.currentPath,
    required this.router,
  });

  final String currentPath;
  final ColorRouter router;

  @override
  State<_KnowledgeMoveDialog> createState() => _KnowledgeMoveDialogState();
}

class _KnowledgeMoveDialogState extends State<_KnowledgeMoveDialog> {
  late final String _originDir;
  String _currentDir = '';
  late TextEditingController _nameController;
  List<Map<String, dynamic>> _folders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final dir = p.posix.dirname(widget.currentPath);
    _originDir = dir == '.' ? '' : dir;
    // Start at PKM root so all top-level categories (including empty default
    // categories) are immediately visible and selectable in one tap.
    _currentDir = '';
    _nameController = TextEditingController(
      text: p.posix.basename(widget.currentPath),
    );
    _loadFolders();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _displayFolderName(String name) {
    if (_currentDir.isNotEmpty) return name;
    final l = UserStorage.l10n;
    return switch (name) {
      'Projects' => '${l.pkmCategoryProject} (Projects)',
      'Areas' => '${l.pkmCategoryArea} (Areas)',
      'Resources' => '${l.pkmCategoryResource} (Resources)',
      'Archives' => '${l.pkmCategoryArchive} (Archives)',
      _ => name,
    };
  }

  Future<void> _loadFolders() async {
    setState(() => _loading = true);
    final userId = await UserStorage.getUserId();
    final removedDefaults = userId == null
        ? const <String>{}
        : await UserStorage.removedDefaultCategories(userId);
    final res = await widget.router.listPkmDirectory(path: _currentDir);
    if (!mounted) return;
    final items = res.when(
      onOk: (d) => (d['items'] as List<dynamic>? ?? const []),
      onError: (_, __) => const <dynamic>[],
    );
    final diskFolders = items
        .whereType<Map<String, dynamic>>()
        .where((item) => item['is_directory'] == true)
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    final merged = <Map<String, dynamic>>[];
    if (_currentDir.isEmpty) {
      final seenCanonical = <String>{};
      for (final def in canonicalDefaultCategories) {
        if (removedDefaults.contains(def)) continue;
        seenCanonical.add(def);
        merged.add({
          'name': def,
          'path': def,
          'is_directory': true,
        });
      }
      for (final folder in diskFolders) {
        final rawName = (folder['name'] as String? ?? '').trim();
        if (rawName.isEmpty) continue;
        final canonical = canonicalDefaultCategoryName(rawName);
        if (canonical != null) {
          if (seenCanonical.contains(canonical) ||
              removedDefaults.contains(canonical)) {
            continue;
          }
          seenCanonical.add(canonical);
          merged.add({
            'name': canonical,
            'path': canonical,
            'is_directory': true,
          });
        } else {
          merged.add({
            ...folder,
            'path':
                (folder['path'] as String? ?? rawName).replaceAll('\\', '/'),
          });
        }
      }
    } else {
      for (final folder in diskFolders) {
        final rawName = (folder['name'] as String? ?? '').trim();
        if (rawName.isEmpty) continue;
        merged.add({
          ...folder,
          'path': (folder['path'] as String? ?? '$_currentDir/$rawName')
              .replaceAll('\\', '/'),
        });
      }
      merged.sort((a, b) =>
          (a['name'] as String? ?? '').compareTo(b['name'] as String? ?? ''));
    }

    setState(() {
      _folders = merged;
      _loading = false;
    });
  }

  void _enterFolder(String path) {
    _currentDir = path;
    // If the user previously typed a slash-path manually, keep just basename
    // when clicking into a folder visually.
    final typed = _nameController.text.trim();
    if (typed.contains('/')) {
      _nameController.text = p.posix.basename(typed);
    }
    _loadFolders();
  }

  void _goUp() {
    if (_currentDir.isEmpty) return;
    final parent = p.posix.dirname(_currentDir);
    _currentDir = parent == '.' ? '' : parent;
    _loadFolders();
  }

  String _normalizedTargetPath() {
    var name = _nameController.text.trim().replaceAll('\\', '/');
    if (name.isEmpty) {
      name = p.posix.basename(widget.currentPath);
    }
    if (!name.toLowerCase().endsWith('.md')) {
      name = '$name.md';
    }
    if (name.contains('/')) {
      return p.posix.normalize(name);
    }
    return _currentDir.isEmpty ? name : '$_currentDir/$name';
  }

  @override
  Widget build(BuildContext context) {
    final l = UserStorage.l10n;
    final segments =
        _currentDir.isEmpty ? const <String>[] : _currentDir.split('/');
    final targetPath = _normalizedTargetPath();
    final canSave = targetPath != widget.currentPath;
    return AlertDialog(
      title: Text(l.libraryMove),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                prefixText: 'PKM/',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.s12),
            Row(
              children: [
                if (_currentDir.isNotEmpty)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.arrow_back, size: AppControlSizes.s18),
                    onPressed: _goUp,
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => _enterFolder(''),
                          child: Text(
                            'PKM', // health-guard: allow 知识管理方法缩写
                            style: AppTextStyles.weightSemiBold.copyWith(
                                color: _currentDir.isEmpty
                                    ? AppColors.textPrimary
                                    : AppColors.primary),
                          ),
                        ),
                        for (var i = 0; i < segments.length; i++) ...[
                          const Text(' / '),
                          InkWell(
                            onTap: () => _enterFolder(
                              segments.sublist(0, i + 1).join('/'),
                            ),
                            child: Text(
                              segments[i],
                              style: AppTextStyles.weightSemiBold.copyWith(
                                  color: i == segments.length - 1
                                      ? AppColors.textPrimary
                                      : AppColors.primary),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(
                  top: AppSpacing.s4, bottom: AppSpacing.s4),
              child: Text(
                '→ PKM/$targetPath',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.size12.copyWith(
                    color: canSave ? AppColors.primary : AppColors.textTertiary,
                    fontWeight: canSave ? FontWeight.w600 : FontWeight.w400),
              ),
            ),
            const Divider(height: 12),
            SizedBox(
              height: AppSpacing.s220,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _folders.isEmpty
                      ? Center(
                          child: Text(
                            l.emptyFolder,
                            style: AppTextStyles.plain
                                .copyWith(color: AppColors.textTertiary),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _folders.length,
                          itemBuilder: (context, index) {
                            final folder = _folders[index];
                            final name = folder['name'] as String? ?? '';
                            final folderPath = folder['path'] as String? ?? '';
                            final isOrigin = folderPath == _originDir;
                            return ListTile(
                              dense: true,
                              leading: Icon(
                                isOrigin ? Icons.folder : Icons.folder_outlined,
                                color: AppColors.primary,
                              ),
                              title: Text(_displayFolderName(name)),
                              trailing: Icon(
                                Icons.chevron_right,
                                size: AppControlSizes.s18,
                                color: AppColors.textTertiary,
                              ),
                              onTap: () => _enterFolder(folderPath),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: canSave ? () => Navigator.pop(context, targetPath) : null,
          child: Text(l.save),
        ),
      ],
    );
  }
}
