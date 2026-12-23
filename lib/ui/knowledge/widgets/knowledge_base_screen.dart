import 'package:flutter/material.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/domain/models/library_document.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/widgets/color_brand_title.dart';
import 'package:color/ui/knowledge/view_models/knowledge_base_viewmodel.dart';
import 'package:color/ui/settings/view_models/data_import_viewmodel.dart';
import 'package:color/ui/settings/widgets/data_import_page.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/utils/result.dart';
import 'knowledge_directory_page.dart';
import 'knowledge_category_page.dart';
import 'knowledge_file_page.dart';
import 'knowledge/knowledge_move_dialog.dart';
import 'knowledge_folder_grid.dart';
import 'knowledge_search_delegate.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class KnowledgeBaseScreen extends StatefulWidget {
  const KnowledgeBaseScreen({super.key, required this.viewModel});
  final KnowledgeBaseViewModel viewModel;
  @override
  State<KnowledgeBaseScreen> createState() => KnowledgeBaseScreenState();
}

class KnowledgeBaseScreenState extends State<KnowledgeBaseScreen> {
  final _scroll = ScrollController();
  final _router = ColorRouter();
  List<String> _customCategories = [];
  Set<String> _removedDefaults = {};

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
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
          if (item['is_directory'] == true &&
              name.isNotEmpty &&
              !name.startsWith('.') &&
              !name.contains('/') &&
              !paraRootCategories.contains(name)) {
            names.add(name);
          }
        }
        setState(() {
          _removedDefaults = removed;
          _customCategories = names;
        });
      },
      onError: (_, __) => setState(() => _removedDefaults = removed),
    );
  }

  Future<void> _refreshAll() async {
    if (!mounted) return;
    await _loadCategories();
    if (!mounted) return;
    await widget.viewModel.fetchData(forceRefresh: true);
  }

  Future<void> _openCategories() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const KnowledgeCategoryPage()),
    );
    await _refreshAll();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void scrollToTopAndRefresh() {
    if (_scroll.hasClients) {
      _scroll.animateTo(0,
          duration: AppDurations.ms300, curve: Curves.easeOut);
    }
    widget.viewModel.fetchData(forceRefresh: true);
  }

  Future<void> _import() async {
    final vm = DataImportViewModel(router: ColorRouter());
    try {
      await Navigator.push(context,
          MaterialPageRoute(builder: (_) => DataImportPage(viewModel: vm)));
    } finally {
      vm.dispose();
    }
    if (mounted) await widget.viewModel.fetchData(forceRefresh: true);
    if (mounted) await _loadCategories();
  }

  Widget _group(List<Widget> children) => AppSurface(
    clipBehavior: Clip.antiAlias,
    padding: EdgeInsets.zero,
    color: AppColors.cardBackground,
    radius: BorderRadius.circular(AppRadius.s18),
    border: Border.all(color: AppColors.border.withValues(alpha: 0.72)),
    child: Material(
        color: Colors.transparent,
        child: Column(children: children),
      ),
  );
  Widget _heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s2, AppSpacing.s22, 0, AppSpacing.s10),
      child: Text(text,
          style: AppTextStyles.size18.copyWith(fontWeight: FontWeight.w700)));
  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel, l = UserStorage.l10n;
    return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
            backgroundColor: AppColors.background,
            title: const ColorBrandTitle(),
            centerTitle: false,
            actions: [
              IconButton(
                  key: const ValueKey('knowledge_manage_categories_button'),
                  tooltip: l.libraryManageCategories,
                  onPressed: _openCategories,
                  icon: const Icon(Icons.category_outlined)),
              TextButton.icon(
                  onPressed: _import,
                  icon: const Icon(Icons.file_upload_outlined),
                  label: Text(l.libraryImport))
            ]),
        body: ListenableBuilder(
            listenable: vm,
            builder: (context, _) {
              final topics = vm.topics, featured = vm.featured;
              return RefreshIndicator(
                  onRefresh: () => vm.fetchData(forceRefresh: true),
                  child: ListView(
                      controller: _scroll,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(AppSpacing.s20,
                          AppSpacing.s8, AppSpacing.s20, AppSpacing.s140),
                      children: [
                        _group([
                          ListTile(
                              leading: const Icon(Icons.search),
                              title: Text(l.searchKnowledgeBase),
                              onTap: () => showSearch(
                                  context: context,
                                  delegate: KnowledgeSearchDelegate()))
                        ]),
                        if (vm.isLoading && vm.documents.isEmpty)
                          const LinearProgressIndicator(),
                        if (vm.failed)
                          TextButton(
                              onPressed: () => vm.fetchData(forceRefresh: true),
                              child: Text(l.dataLoadFailedRetry)),
                        const SizedBox(height: AppSpacing.s16),
                        KnowledgeFolderGrid(
                            folders: vm.frequentFolders,
                            rootCounts: vm.rootCounts,
                            extraCategories: _customCategories,
                            removedDefaultCategories: _removedDefaults,
                            onReturn: _refreshAll),
                        if (featured.isNotEmpty) ...[
                          _heading(l.libraryImportant),
                          _group([
                            for (final doc in featured)
                              _LibraryRow(doc: doc, vm: vm),
                          ])
                        ],
                        if (topics.isNotEmpty) ...[
                          _heading(l.libraryTopics),
                          SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(children: [
                                for (final topic in topics.keys)
                                  Padding(
                                      padding: const EdgeInsets.only(
                                          right: AppSpacing.s8),
                                      child: Material(
                                          color: AppColors.cardBackground,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                                AppRadius.s14),
                                            side: BorderSide(
                                              color: AppColors.border
                                                  .withValues(alpha: 0.72),
                                            ),
                                          ),
                                          child: InkWell(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      AppRadius.s14),
                                              onTap: () => Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                      builder: (_) => Scaffold(
                                                          appBar: AppBar(
                                                              title:
                                                                  Text(topic)),
                                                          body:
                                                              ListenableBuilder(
                                                                  listenable:
                                                                      vm,
                                                                  builder:
                                                                      (_, __) {
                                                                    final docs =
                                                                        vm.topics[topic] ??
                                                                            [];
                                                                    return ListView.builder(
                                                                        itemCount:
                                                                            docs
                                                                                .length,
                                                                        itemBuilder: (_, i) => _LibraryRow(
                                                                            doc:
                                                                                docs[i],
                                                                            vm: vm));
                                                                  })))),
                                              child: Container(
                                                  width: 114,
                                                  padding: const EdgeInsets.all(
                                                      AppSpacing.s14),
                                                  child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Icon(
                                                            Icons
                                                                .bookmarks_outlined,
                                                            color: AppColors
                                                                .primary,
                                                            size: AppControlSizes.s19),
                                                        const SizedBox(
                                                            height: AppSpacing.s8),
                                                        Text(topic,
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: AppTextStyles
                                                                .weightSemiBold),
                                                        Text(
                                                            l.libraryTopicCount(
                                                                topics[topic]!
                                                                    .length),
                                                            style: Theme.of(
                                                                    context)
                                                                .textTheme
                                                                .bodySmall)
                                                      ])))))
                              ]))
                        ],
                        const SizedBox(height: AppSpacing.s22),
                        _group([
                          ListTile(
                              leading: const Icon(Icons.folder_open_outlined),
                              title: Text(l.libraryOriginals),
                              subtitle:
                                  Text(l.libraryDocCount(vm.documents.length)),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () async {
                                await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            const KnowledgeDirectoryPage(
                                                path: '')));
                                await _refreshAll();
                              })
                        ]),
                      ]));
            }));
  }
}

class _LibraryRow extends StatelessWidget {
  const _LibraryRow({required this.doc, required this.vm});
  final LibraryDocument doc;
  final KnowledgeBaseViewModel vm;
  @override
  Widget build(BuildContext context) {
    final l = UserStorage.l10n;
    final pinned = vm.pinned.contains(doc.path),
        hidden = vm.hidden.contains(doc.path);
    final summary = doc.totalTasks > 0
        ? l.libraryTaskProgress(doc.totalTasks - doc.openTasks, doc.totalTasks)
        : doc.excerpt;
    Future<void> open({bool edit = false}) async {
      await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  KnowledgeFilePage(filePath: doc.path, initialEdit: edit)));
      await vm.fetchData(forceRefresh: true);
    }

    return ListTile(
        leading: Icon(
            pinned
                ? Icons.push_pin_outlined
                : doc.totalTasks > 0
                    ? Icons.checklist
                    : Icons.article_outlined,
            color: AppColors.primary),
        title: Text(doc.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: summary.isEmpty
            ? null
            : Text(summary, maxLines: 2, overflow: TextOverflow.ellipsis),
        onTap: open,
        trailing: PopupMenuButton<String>(
            onSelected: (action) async {
              if (action == 'open') {
                open();
                return;
              }
              if (action == 'edit') {
                open(edit: true);
                return;
              }
              if (action == 'move') {
                final moved = await moveKnowledgeDocumentWithDialog(
                  context,
                  currentPath: doc.path,
                  router: ColorRouter(),
                );
                if (moved != null) {
                  await vm.fetchData(forceRefresh: true);
                }
                return;
              }
              if (!await vm.toggle(doc.path, pin: action == 'pin') &&
                  context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l.dataLoadFailedRetry)));
              }
            },
            itemBuilder: (_) => [
                  PopupMenuItem(value: 'open', child: Text(l.libraryOpen)),
                  PopupMenuItem(value: 'edit', child: Text(l.cardEditTitle)),
                  PopupMenuItem(value: 'move', child: Text(l.libraryMove)),
                  PopupMenuItem(
                      value: 'pin',
                      child: Text(pinned ? l.libraryUnpin : l.libraryPin)),
                  PopupMenuItem(
                      value: 'hide',
                      child: Text(hidden ? l.libraryShow : l.libraryHide))
                ]));
  }
}
