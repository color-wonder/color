import 'dart:async';
import 'package:flutter/material.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/ui/knowledge/widgets/knowledge_file_page.dart';
import 'package:color/utils/result.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/ui/core/widgets/back_button.dart';
import 'package:path/path.dart' as p;
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

/// Search delegate for knowledge base files.
/// Greps file names and content in the PKM directory.
class KnowledgeSearchDelegate extends SearchDelegate<String?> {
  KnowledgeSearchDelegate()
      : super(
          searchFieldLabel: UserStorage.l10n.searchKnowledgeBase,
          searchFieldStyle: AppTextStyles.size16,
        );

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return AppBackButton(onTap: () => close(context, null));
  }

  @override
  Widget buildResults(BuildContext context) =>
      _SearchResultsWidget(query: query);

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.trim().isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search, size: AppControlSizes.s48, color: AppColors.textTertiary),
            const SizedBox(height: AppSpacing.s12),
            Text(UserStorage.l10n.searchKnowledgeHint,
                style: AppTextStyles.size14
                    .copyWith(color: AppColors.textTertiary)),
          ],
        ),
      );
    }
    return _SearchResultsWidget(query: query);
  }
}

/// Stateful widget that performs the actual search with debounce.
class _SearchResultsWidget extends StatefulWidget {
  const _SearchResultsWidget({required this.query});
  final String query;

  @override
  State<_SearchResultsWidget> createState() => _SearchResultsWidgetState();
}

class _SearchResultsWidgetState extends State<_SearchResultsWidget> {
  Timer? _debounce;
  List<Map<String, dynamic>> _results = [];
  bool _isSearching = false;
  String _lastQuery = '';

  @override
  void initState() {
    super.initState();
    _triggerSearch();
  }

  @override
  void didUpdateWidget(_SearchResultsWidget old) {
    super.didUpdateWidget(old);
    if (old.query != widget.query) {
      _triggerSearch();
    }
  }

  void _triggerSearch() {
    _debounce?.cancel();
    final q = widget.query.trim();
    if (q.isEmpty) {
      setState(() {
        _results = [];
        _isSearching = false;
      });
      return;
    }
    _debounce = Timer(AppDurations.ms400, () => _doSearch(q));
  }

  Future<void> _doSearch(String q) async {
    if (!mounted) return;
    setState(() => _isSearching = true);
    final result = await ColorRouter().searchPkmFiles(q);
    if (!mounted) return;
    setState(() {
      _lastQuery = q;
      _results = result.when(
        onOk: (data) => data,
        onError: (_, __) => <Map<String, dynamic>>[],
      );
      _isSearching = false;
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isSearching && _results.isEmpty) {
      return Center(child: AgentLogoLoading());
    }

    if (!_isSearching && _results.isEmpty && _lastQuery.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: AppControlSizes.s48, color: AppColors.textTertiary),
            const SizedBox(height: AppSpacing.s12),
            Text(UserStorage.l10n.noSearchResults(_lastQuery),
                style: AppTextStyles.size14
                    .copyWith(color: AppColors.textTertiary)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16, vertical: AppSpacing.s8),
      itemCount: _results.length,
      itemBuilder: (context, index) => _buildResultItem(_results[index]),
    );
  }

  Widget _buildResultItem(Map<String, dynamic> item) {
    final name = item['name'] as String? ?? '';
    final filePath = item['path'] as String? ?? '';
    final snippet = item['snippet'] as String?;
    final isMd = p.extension(name).toLowerCase() == '.md';

    return AppSurface(
      margin: const EdgeInsets.only(bottom: AppSpacing.s8),
      padding: EdgeInsets.zero,
      color: AppColors.cardBackground,
      radius: BorderRadius.circular(AppRadius.s16),
      boxShadow: [
          BoxShadow(
            color: AppColors.textSecondary.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(AppRadius.s16),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16, vertical: AppSpacing.s8),
          leading: AppSurface(
            width: 40,
            height: 40,
            padding: EdgeInsets.zero,
            color: AppColors.background,
            radius: BorderRadius.circular(AppRadius.s10),
            child: Icon(Icons.description_outlined,
                color: AppColors.textSecondary, size: AppControlSizes.iconMd),
          ),
          title: Text(name,
              style: AppTextStyles.size15.copyWith(
                  fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.s4),
              Text(filePath,
                  style: AppTextStyles.size11
                      .copyWith(color: AppColors.textTertiary)),
              if (snippet != null) ...[
                const SizedBox(height: AppSpacing.s4),
                Text(snippet,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.size12
                        .copyWith(color: AppColors.textSecondary)),
              ],
            ],
          ),
          onTap: () {
            if (isMd) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => KnowledgeFilePage(filePath: filePath),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(UserStorage.l10n.onlyMarkdownPreview)));
            }
          },
        ),
      ),
    );
  }
}
