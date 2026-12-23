import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_models/knowledge_base_viewmodel.dart';
import 'package:color/utils/result.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/ui/knowledge/widgets/knowledge/knowledge_file_card.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/ui/core/widgets/back_button.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

class KnowledgeDirectoryPage extends StatefulWidget {
  final String path;

  const KnowledgeDirectoryPage({
    super.key,
    required this.path,
  });

  @override
  State<KnowledgeDirectoryPage> createState() => _KnowledgeDirectoryPageState();
}

class _KnowledgeDirectoryPageState extends State<KnowledgeDirectoryPage> {
  final ColorRouter _colorRouter = ColorRouter();
  bool _isLoading = true;
  List<Map<String, dynamic>> _files = [];
  List<Map<String, dynamic>> _folders = [];

  @override
  void initState() {
    super.initState();
    _fetchResult();
    if (widget.path.isNotEmpty) {
      context.read<KnowledgeBaseViewModel?>()?.opened('${widget.path}/');
    }
  }

  Future<void> _fetchResult() async {
    setState(() => _isLoading = true);
    final dataResult = await _colorRouter.listPkmDirectory(path: widget.path);
    final data = dataResult.when(
        onOk: (d) => d, onError: (_, __) => <String, dynamic>{});
    if (data.isEmpty && dataResult.isError) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    {
      // Data expected structure: {'files': [{'name':..., 'path':...}], 'folders': [{'name':..., 'path':...}]}
      // OR a map where key is filename.
      // Checking listPkmDirectory signature: Future<Map<String, dynamic>>
      // The implementation details of listPkmDirectory:
      // It usually returns a tree or a flat list?
      // If it returns a tree, we need to parse.
      // Let's assume for now it returns a map of entries.
      // If the backend isn't perfect, we might need to adjust.
      // Based on pkm_endpoint.dart logic (not visible but assumed standard),
      // standard directory listing usually separates files and folders.

      // Let's parse whatever comes back.
      // Inspecting prior assumptions in KnowledgeBasePage: it got a Map.

      final items = data['items'] as List<dynamic>? ?? [];
      final List<Map<String, dynamic>> files = [];
      final List<Map<String, dynamic>> folders = [];

      for (final item in items) {
        if (item is Map<String, dynamic>) {
          final isDirectory = item['is_directory'] == true;
          if (isDirectory) {
            folders.add(item);
          } else {
            files.add(item);
          }
        }
      }

      // Fetch counts for folders
      if (folders.isNotEmpty) {
        final folderPaths = folders.map((f) => f['path'] as String).toList();
        final countResult = await _colorRouter.countPkmItems(folderPaths);
        final counts = countResult.when(
            onOk: (c) => c, onError: (_, __) => <String, int>{});
        for (var f in folders) {
          f['item_count'] = counts[f['path']] ?? 0;
        }
      }

      if (mounted) {
        setState(() {
          _files = files;
          _folders = folders;
          _isLoading = false;
        });
      }
    }
    if (dataResult.isError && mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
            widget.path.isEmpty
                ? UserStorage.l10n.libraryOriginals
                : widget.path,
            style: AppTextStyles.size20.copyWith(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        centerTitle: false,
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const AppBackButton(),
      ),
      body: _isLoading
          ? Center(child: AgentLogoLoading())
          : KnowledgeDirectoryBody(
              folders: _folders,
              files: _files,
              folderBuilder: _buildFolderCard,
              onReturn: _fetchResult,
            ),
    );
  }

  Widget _buildFolderCard(Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => KnowledgeDirectoryPage(path: item['path']),
          ),
        );
      },
      child: AppSurface(
        margin: const EdgeInsets.only(bottom: AppSpacing.s12),
        padding: const EdgeInsets.all(AppSpacing.s20),
        color: AppColors.cardBackground,
        radius: BorderRadius.circular(AppRadius.s20),
        boxShadow: [
            BoxShadow(
                color: AppColors.textSecondary.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4)),
          ],
        child: Row(
          children: [
            AppSurface(
              width: 48,
              height: 48,
              padding: EdgeInsets.zero,
              color: AppColors.iconBgLight,
              radius: BorderRadius.circular(AppRadius.s12),
              child: Icon(Icons.folder_rounded,
                  color: AppColors.accentBlue, size: AppControlSizes.iconLg),
            ),
            const SizedBox(width: AppSpacing.s16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item['name'] ?? '',
                      style: AppTextStyles.size16.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: AppSpacing.s4),
                  Text('${item['item_count'] ?? 0} items',
                      style: AppTextStyles.size13
                          .copyWith(color: AppColors.textTertiary)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

class KnowledgeDirectoryBody extends StatelessWidget {
  const KnowledgeDirectoryBody({
    super.key,
    required this.folders,
    required this.files,
    required this.folderBuilder,
    this.onReturn,
  });

  final List<Map<String, dynamic>> folders;
  final List<Map<String, dynamic>> files;
  final VoidCallback? onReturn;
  final Widget Function(Map<String, dynamic> item) folderBuilder;

  @override
  Widget build(BuildContext context) {
    if (folders.isEmpty && files.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(AppSpacing.s20),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.s40),
            alignment: Alignment.center,
            child: Text(UserStorage.l10n.emptyFolder,
                style: AppTextStyles.plain
                    .copyWith(color: AppColors.textTertiary)),
          ),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.s20),
      itemCount: folders.length + files.length,
      itemBuilder: (context, index) {
        if (index < folders.length) {
          return folderBuilder(folders[index]);
        }
        return KnowledgeFileCard(
            item: files[index - folders.length], onReturn: onReturn);
      },
    );
  }
}
