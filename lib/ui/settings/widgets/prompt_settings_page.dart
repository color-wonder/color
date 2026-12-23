import 'package:flutter/material.dart';

import 'package:color/agent/prompt_registry.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

/// Lists every built-in AI prompt and lets the user view, edit and reset it.
class PromptSettingsPage extends StatefulWidget {
  const PromptSettingsPage({super.key});

  @override
  State<PromptSettingsPage> createState() => _PromptSettingsPageState();
}

class _PromptSettingsPageState extends State<PromptSettingsPage> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    PromptRegistry.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final registry = PromptRegistry.instance;
    final query = _query.trim().toLowerCase();
    final descriptors = registry.descriptors.where((item) {
      if (query.isEmpty) return true;
      return item.title.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
    }).toList();
    final categories = <String, List<PromptDescriptor>>{};
    for (final item in descriptors) {
      categories.putIfAbsent(item.category, () => []).add(item);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.aiPromptsTitle),
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16, AppSpacing.s8, AppSpacing.s16, AppSpacing.s8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.promptSearchHint,
              ),
            ),
          ),
          Expanded(
            child: categories.isEmpty
                ? Center(child: Text(l10n.promptNoResults))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.s16,
                        AppSpacing.s4, AppSpacing.s16, AppSpacing.s24),
                    children: [
                      for (final entry in categories.entries) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.s4,
                              AppSpacing.s16, AppSpacing.s4, AppSpacing.s8),
                          child: Text(
                            entry.key,
                            style: AppTextStyles.size14.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary),
                          ),
                        ),
                        for (final descriptor in entry.value) ...[
                          _PromptTile(
                            descriptor: descriptor,
                            overridden: registry.hasOverride(descriptor.id),
                            onTap: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      _PromptEditorPage(descriptor: descriptor),
                                ),
                              );
                              if (mounted) setState(() {});
                            },
                          ),
                          const SizedBox(height: AppSpacing.s8),
                        ],
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _PromptTile extends StatelessWidget {
  const _PromptTile({
    required this.descriptor,
    required this.overridden,
    required this.onTap,
  });

  final PromptDescriptor descriptor;
  final bool overridden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(AppRadius.s14),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.s14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            descriptor.title,
                            style: AppTextStyles.size16.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary),
                          ),
                        ),
                        if (overridden)
                          AppSurface(
                            padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s8,
                                vertical: AppSpacing.s2),
                            color: AppColors.primary.withValues(alpha: 0.1),
                            radius: BorderRadius.circular(AppRadius.s8),
                            child: Text(
                              UserStorage.l10n.promptCustomized,
                              style: AppTextStyles.size11
                                  .copyWith(color: AppColors.primary),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s6),
                    Text(
                      descriptor.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.size13
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Icon(Icons.chevron_right, color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromptEditorPage extends StatefulWidget {
  const _PromptEditorPage({required this.descriptor});

  final PromptDescriptor descriptor;

  @override
  State<_PromptEditorPage> createState() => _PromptEditorPageState();
}

class _PromptEditorPageState extends State<_PromptEditorPage> {
  late final TextEditingController _controller;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final registry = PromptRegistry.instance;
    _controller = TextEditingController(
      text: registry.overrideFor(widget.descriptor.id) ??
          registry.defaultTextFor(widget.descriptor.id),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await PromptRegistry.instance.setOverride(
        widget.descriptor.id,
        _controller.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(UserStorage.l10n.promptSaved)),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(UserStorage.l10n.saveFailed(e.toString()))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _reset() async {
    final l10n = UserStorage.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.resetButton,
      message: widget.descriptor.title,
      confirmLabel: l10n.resetButton,
      cancelLabel: l10n.cancel,
    );
    if (confirmed != true) return;
    await PromptRegistry.instance.reset(widget.descriptor.id);
    if (!mounted) return;
    setState(() {
      _controller.text =
          PromptRegistry.instance.defaultTextFor(widget.descriptor.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.promptResetDone)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final defaultText =
        PromptRegistry.instance.defaultTextFor(widget.descriptor.id);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.descriptor.title),
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        actions: [
          IconButton(
            tooltip: l10n.resetButton,
            onPressed: _saving ? null : _reset,
            icon: const Icon(Icons.restore),
          ),
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.save),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.s16),
        children: [
          Text(
            widget.descriptor.description,
            style:
                AppTextStyles.size13.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            l10n.promptEditorHint,
            style: AppTextStyles.size12.copyWith(color: AppColors.textTertiary),
          ),
          if (widget.descriptor.dynamic && defaultText.trim().isEmpty) ...[
            const SizedBox(height: AppSpacing.s12),
            AppSurface(
              padding: const EdgeInsets.all(AppSpacing.s12),
              color: AppColors.warning.withValues(alpha: 0.08),
              radius: BorderRadius.circular(AppRadius.s10),
              child: Text(
                l10n.promptDynamicNotice,
                style: AppTextStyles.size12,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          TextField(
            controller: _controller,
            minLines: 10,
            maxLines: null,
            maxLength: 20000,
            style: AppTextStyles.size14.copyWith(height: 1.5),
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }
}
