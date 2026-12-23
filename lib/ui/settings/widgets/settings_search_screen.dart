import 'package:flutter/material.dart';
import 'package:color/domain/models/settings_item.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/settings/view_models/settings_search_viewmodel.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

/// Full-screen settings search page.
class SettingsSearchScreen extends StatefulWidget {
  const SettingsSearchScreen({super.key, required this.viewModel});

  final SettingsSearchViewModel viewModel;

  @override
  State<SettingsSearchScreen> createState() => _SettingsSearchScreenState();
}

class _SettingsSearchScreenState extends State<SettingsSearchScreen> {
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Trigger initial load (empty query shows all items)
    widget.viewModel.updateQuery('');
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: _buildSearchField(),
      ),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          return _buildBody();
        },
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _textController,
      autofocus: true,
      decoration: InputDecoration(
        hintText: UserStorage.l10n.settingsSearchPlaceholder,
        hintStyle: AppTextStyles.size16.copyWith(color: AppColors.textTertiary),
        border: InputBorder.none,
        contentPadding: EdgeInsets.zero,
      ),
      style: AppTextStyles.size16.copyWith(color: AppColors.textPrimary),
      onChanged: widget.viewModel.updateQuery,
    );
  }

  Widget _buildBody() {
    final results = widget.viewModel.results;

    if (widget.viewModel.query.trim().isNotEmpty && results.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.s16),
      itemCount: results.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s12),
      itemBuilder: (context, index) {
        return _buildResultItem(results[index]);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search_off,
            size: AppControlSizes.s48,
            color: AppColors.textTertiary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            UserStorage.l10n.settingsSearchEmpty,
            style: AppTextStyles.size15.copyWith(color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem(SettingsSearchResult result) {
    final item = result.item;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => widget.viewModel.navigateToItem(context, item),
        borderRadius: BorderRadius.circular(AppRadius.s16),
        child: AppSurface(
          padding: const EdgeInsets.all(AppSpacing.s16),
          color: AppColors.cardBackground,
          radius: BorderRadius.circular(AppRadius.s16),
          boxShadow: [
              BoxShadow(
                color: AppColors.textSecondary.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          child: Row(
            children: [
              Icon(item.icon, color: AppColors.primary, size: AppControlSizes.s22),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: AppTextStyles.size16.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      item.breadcrumb,
                      style: AppTextStyles.size13
                          .copyWith(color: AppColors.textTertiary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}
