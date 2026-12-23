import 'package:flutter/material.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/domain/models/library_document.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/utils/result.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

/// Lets the user add and remove top-level knowledge categories.
class KnowledgeCategoryPage extends StatefulWidget {
  const KnowledgeCategoryPage({super.key, this.router});

  final ColorRouter? router;

  @override
  State<KnowledgeCategoryPage> createState() => _KnowledgeCategoryPageState();
}

class _KnowledgeCategoryPageState extends State<KnowledgeCategoryPage> {
  static const _canonicalDefaults = <String>[
    'Projects',
    'Areas',
    'Resources',
    'Archives',
  ];

  late final ColorRouter _router;
  List<String> _customCategories = [];
  Set<String> _removedDefaults = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _router = widget.router ?? ColorRouter();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    final userId = await UserStorage.getUserId();
    final removed = userId == null
        ? <String>{}
        : await UserStorage.removedDefaultCategories(userId);
    final result = await _router.listPkmDirectory(path: '');
    if (!mounted) return;
    result.when(
      onOk: (data) {
        final items = data['items'] as List<dynamic>? ?? const [];
        final names = <String>[];
        for (final item in items) {
          if (item is! Map) continue;
          final name = item['name'] as String? ?? '';
          if (item['is_directory'] != true ||
              name.isEmpty ||
              name.startsWith('.') ||
              name.contains('/') ||
              paraRootCategories.contains(name)) {
            continue;
          }
          names.add(name);
        }
        setState(() {
          _removedDefaults = removed;
          _customCategories = names;
          _loading = false;
        });
      },
      onError: (_, __) => setState(() {
        _removedDefaults = removed;
        _loading = false;
      }),
    );
  }

  Future<void> _addCategory() async {
    final l = UserStorage.l10n;
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) {
        var value = '';
        return AlertDialog(
          title: Text(l.libraryAddCategory),
          content: TextField(
            key: const ValueKey('knowledge_category_name_field'),
            autofocus: true,
            maxLength: 50,
            decoration: InputDecoration(labelText: l.libraryCategoryName),
            onChanged: (v) => value = v,
            onSubmitted: (v) => Navigator.pop(ctx, v),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
            TextButton(
                key: const ValueKey('knowledge_category_name_confirm'),
                onPressed: () => Navigator.pop(ctx, value),
                child: Text(l.save)),
          ],
        );
      },
    );
    if (name == null || !mounted) return;
    final result = await _router.createPkmCategory(name);
    if (!mounted) return;
    result.when(
      onOk: (_) => _load(),
      onError: (e, _) => ToastHelper.showError(
          context, UserStorage.l10n.operationFailed(e.toString())),
    );
  }

  Future<void> _deleteCategory(String name, {String? displayName}) async {
    final l = UserStorage.l10n;
    final label = displayName ?? name;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l.libraryDeleteCategory,
      message: l.libraryDeleteCategoryConfirm(label),
      confirmLabel: l.delete,
      cancelLabel: l.cancel,
      destructive: true,
      confirmKey: const ValueKey('knowledge_category_delete_confirm'),
    );
    if (confirmed != true || !mounted) return;
    final result = await _router.deletePkmCategory(name);
    if (!mounted) return;
    result.when(
      onOk: (_) => _load(),
      onError: (e, _) => ToastHelper.showError(
          context, UserStorage.l10n.operationFailed(e.toString())),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = UserStorage.l10n;
    final defaultLabels = [
      l.pkmCategoryProject,
      l.pkmCategoryArea,
      l.pkmCategoryResource,
      l.pkmCategoryArchive,
    ];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(l.libraryManageCategories),
        actions: [
          IconButton(
            key: const ValueKey('knowledge_add_category_button'),
            tooltip: l.libraryAddCategory,
            onPressed: _addCategory,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
              children: [
                for (var i = 0; i < _canonicalDefaults.length; i++)
                  if (!_removedDefaults.contains(_canonicalDefaults[i]))
                    ListTile(
                      key: ValueKey(
                          'knowledge_category_${_canonicalDefaults[i]}'),
                      leading: const Icon(Icons.folder_outlined),
                      title: Text(defaultLabels[i]),
                      subtitle: Text(_canonicalDefaults[i]),
                      trailing: IconButton(
                        key: ValueKey(
                            'knowledge_category_delete_${_canonicalDefaults[i]}'),
                        tooltip: l.libraryDeleteCategory,
                        onPressed: () => _deleteCategory(
                          _canonicalDefaults[i],
                          displayName: defaultLabels[i],
                        ),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ),
                for (final name in _customCategories)
                  ListTile(
                    key: ValueKey('knowledge_category_$name'),
                    leading: const Icon(Icons.folder_outlined),
                    title: Text(name),
                    trailing: IconButton(
                      key: ValueKey('knowledge_category_delete_$name'),
                      tooltip: l.libraryDeleteCategory,
                      onPressed: () => _deleteCategory(name),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ),
              ],
            ),
    );
  }
}
