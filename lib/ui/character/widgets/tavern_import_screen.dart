import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';
import 'package:color/data/services/skill_character_import_service.dart';
import 'package:color/data/services/tavern_character_import_service.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/widgets/back_button.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';

/// Screen for importing SillyTavern character cards (PNG or JSON).
class TavernImportScreen extends StatefulWidget {
  const TavernImportScreen({super.key});

  @override
  State<TavernImportScreen> createState() => _TavernImportScreenState();
}

class _TavernImportScreenState extends State<TavernImportScreen> {
  String? _selectedFilePath;
  Map<String, dynamic>? _preview;
  Map<String, dynamic>? _conflicts;
  bool _isLoading = false;
  bool _isImporting = false;
  bool _setPrimaryCompanion = false;
  String? _errorMessage;

  bool get _isSkillFile {
    final path = _selectedFilePath?.toLowerCase() ?? '';
    return path.endsWith('.zip') || path.endsWith('.md');
  }

  bool get _isSkillPreview => _preview?['kind'] == 'skill';

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json', 'png', 'zip', 'md'],
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return;
    final path = result.files.single.path;
    if (path == null) return;
    await _loadPreview(path);
  }

  Future<void> _pickFromGallery() async {
    if (!mounted) return;
    final List<AssetEntity>? result = await AssetPicker.pickAssets(
      context,
      pickerConfig: const AssetPickerConfig(
        maxAssets: 1,
        requestType: RequestType.image,
      ),
    );
    if (result == null || result.isEmpty) return;
    final file = await result.first.file;
    if (file == null) return;
    await _loadPreview(file.path);
  }

  Future<void> _loadPreview(String path) async {
    setState(() {
      _selectedFilePath = path;
      _preview = null;
      _conflicts = null;
      _errorMessage = null;
      _isLoading = true;
    });

    try {
      final isSkill = _isSkillFile;
      final service = TavernCharacterImportService.instance;
      final skillService = SkillCharacterImportService.instance;
      final preview = isSkill
          ? await skillService.previewFromFile(filePath: path)
          : await service.previewFromFile(filePath: path);
      final userId = await UserStorage.getUserId();
      Map<String, dynamic>? conflicts;
      if (userId != null) {
        conflicts = isSkill
            ? await skillService.detectConflicts(userId: userId, filePath: path)
            : await service.detectConflicts(userId: userId, filePath: path);
      }
      if (mounted) {
        setState(() {
          _preview = preview;
          _conflicts = conflicts;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _doImport() async {
    if (_selectedFilePath == null) return;
    final userId = await UserStorage.getUserId();
    if (userId == null) return;

    setState(() => _isImporting = true);

    try {
      final character = _isSkillFile
          ? await SkillCharacterImportService.instance.importFromFile(
              userId: userId,
              filePath: _selectedFilePath!,
              setPrimaryCompanion: _setPrimaryCompanion,
            )
          : await TavernCharacterImportService.instance.importFromFile(
              userId: userId,
              filePath: _selectedFilePath!,
              setPrimaryCompanion: _setPrimaryCompanion,
            );
      if (mounted) {
        setState(() => _isImporting = false);
        ToastHelper.showSuccess(
          context,
          UserStorage.l10n.importSuccess(character.name),
        );
        Navigator.of(context).pop(character);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isImporting = false;
          _errorMessage = e.toString();
        });
        ToastHelper.showError(
            context, UserStorage.l10n.importFailed(e.toString()));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          UserStorage.l10n.importCharacterCard,
          style: AppTextStyles.size18.copyWith(
              fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: const AppBackButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.s24),
        children: [
          _buildDescription(),
          const SizedBox(height: AppSpacing.s24),
          _buildPickFileButton(),
          if (_isLoading) ...[
            const SizedBox(height: AppSpacing.s24),
            const Center(child: CircularProgressIndicator()),
          ],
          if (_errorMessage != null) ...[
            const SizedBox(height: AppSpacing.s16),
            _buildErrorCard(),
          ],
          if (_preview != null && !_isLoading) ...[
            const SizedBox(height: AppSpacing.s24),
            _buildPreviewCard(),
            if (_conflicts != null &&
                (_conflicts!['has_conflict'] as bool? ?? false)) ...[
              const SizedBox(height: AppSpacing.s16),
              _buildConflictWarning(),
            ],
            const SizedBox(height: AppSpacing.s16),
            _buildOptions(),
            const SizedBox(height: AppSpacing.s24),
            _buildImportButton(),
          ],
        ],
      ),
    );
  }

  Widget _buildDescription() {
    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.s16),
      color: AppColors.primary.withValues(alpha: 0.05),
      radius: BorderRadius.circular(AppRadius.s12),
      border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.15),
        ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline,
                  size: AppControlSizes.s18, color: AppColors.primary.withValues(alpha: 0.8)),
              const SizedBox(width: AppSpacing.s8),
              Text(
                UserStorage.l10n.supportedFormats,
                style: AppTextStyles.size14.copyWith(
                    fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            UserStorage.l10n.tavernImportDescription,
            style: AppTextStyles.size13
                .copyWith(color: AppColors.textSecondary, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildPickFileButton() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: AppSpacing.s52,
            child: OutlinedButton.icon(
              onPressed: _isImporting ? null : _pickFromGallery,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(UserStorage.l10n.selectFromAlbum),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: SizedBox(
            height: AppSpacing.s52,
            child: OutlinedButton.icon(
              onPressed: _isImporting ? null : _pickFile,
              icon: const Icon(Icons.file_upload_outlined),
              label: Text(
                _selectedFilePath == null
                    ? UserStorage.l10n.pickCharacterFile
                    : UserStorage.l10n.repickFile,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorCard() {
    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.s12),
      color: AppColors.danger.withValues(alpha: 0.05),
      radius: BorderRadius.circular(AppRadius.s8),
      border: Border.all(color: AppColors.danger.withValues(alpha: 0.2)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: AppControlSizes.s18, color: AppColors.danger),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(
              _errorMessage!,
              style: AppTextStyles.size13.copyWith(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCard() {
    final name = _preview!['name'] as String? ?? 'Unknown';
    final tags = (_preview!['tags'] as List?)?.cast<String>() ?? [];
    final personaPreview = _preview!['persona_preview'] as String? ?? '';
    final firstMessage = _preview!['first_message'] as String? ?? '';
    final systemPrompt = _preview!['system_prompt_override'] as String? ?? '';
    final postHistory = _preview!['post_history_instructions'] as String? ?? '';
    final mesExample = _preview!['mes_example'] as String? ?? '';
    final worldEntriesCount = (_preview!['world_entries_count'] as int?) ?? 0;
    final description = _preview!['description'] as String? ?? '';
    final referenceFiles =
        (_preview!['reference_files'] as List?)?.cast<String>() ?? const [];

    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.s16),
      color: AppColors.cardBackground,
      radius: BorderRadius.circular(AppRadius.s16),
      border: Border.all(color: AppColors.border),
      boxShadow: [
          BoxShadow(
            color: AppColors.textSecondary.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _isSkillPreview ? Icons.auto_awesome : Icons.person,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: AppTextStyles.size16.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary),
                    ),
                    if (tags.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s4),
                        child: Text(
                          tags.join(' · '),
                          style: AppTextStyles.size12
                              .copyWith(color: AppColors.textTertiary),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (_isSkillPreview) ...[
            if (description.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s12),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.s12),
              _buildPreviewSection(
                  UserStorage.l10n.skillDescriptionLabel, description),
            ],
            if (personaPreview.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s12),
              _buildPreviewSection(
                  UserStorage.l10n.personaSettingSection, personaPreview),
            ],
            if (referenceFiles.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s12),
              _buildPreviewSection(
                UserStorage.l10n.skillReferencesCount(referenceFiles.length),
                referenceFiles.join('\n'),
              ),
            ],
          ] else ...[
            if (personaPreview.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s12),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.s12),
              _buildPreviewSection(
                  UserStorage.l10n.personaSettingSection, personaPreview),
            ],
          ],
          if (!_isSkillPreview && firstMessage.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s12),
            _buildPreviewSection(
                UserStorage.l10n.firstMessageLabel, firstMessage),
          ],
          if (!_isSkillPreview && systemPrompt.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s12),
            _buildPreviewSection(
                UserStorage.l10n.systemPromptSection, systemPrompt),
          ],
          if (!_isSkillPreview && postHistory.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s12),
            _buildPreviewSection(
                UserStorage.l10n.postHistoryInstructionsLabel, postHistory),
          ],
          if (!_isSkillPreview && mesExample.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s12),
            _buildPreviewSection(UserStorage.l10n.mesExampleLabel, mesExample),
          ],
          if (worldEntriesCount > 0) ...[
            const SizedBox(height: AppSpacing.s12),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.s8),
            Row(
              children: [
                Icon(Icons.book_outlined,
                    size: AppControlSizes.iconSm, color: AppColors.textSecondary),
                const SizedBox(width: AppSpacing.s6),
                Text(
                  UserStorage.l10n.worldEntriesCount(worldEntriesCount),
                  style: AppTextStyles.size13.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
          // Show file path
          const SizedBox(height: AppSpacing.s12),
          Text(
            _selectedFilePath != null
                ? UserStorage.l10n.fileLabel(_selectedFilePath!.split('/').last)
                : '',
            style: AppTextStyles.size11.copyWith(color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.size12.copyWith(
              fontWeight: FontWeight.w600, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s6),
        Container(
          constraints: const BoxConstraints(maxHeight: 120),
          child: SingleChildScrollView(
            child: Text(
              content,
              style: AppTextStyles.size13
                  .copyWith(color: AppColors.textSecondary, height: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConflictWarning() {
    final sameNameChars = (_conflicts!['same_name_characters'] as List?) ?? [];
    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.s12),
      color: AppColors.warning.withValues(alpha: 0.05),
      radius: BorderRadius.circular(AppRadius.s8),
      border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, size: AppControlSizes.s18, color: AppColors.warning),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(
              UserStorage.l10n.conflictWarning(
                  sameNameChars.map((c) => c['name']).join(', ')),
              style:
                  AppTextStyles.size13.copyWith(color: AppColors.warningStrong),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptions() {
    return AppSurface(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16, vertical: AppSpacing.s8),
      color: AppColors.cardBackground,
      radius: BorderRadius.circular(AppRadius.s12),
      border: Border.all(color: AppColors.border),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          UserStorage.l10n.setPrimaryCompanionTitle,
          style: AppTextStyles.size14.copyWith(color: AppColors.textPrimary),
        ),
        subtitle: Text(
          UserStorage.l10n.setPrimaryCompanionSubtitle,
          style: AppTextStyles.size12.copyWith(color: AppColors.textTertiary),
        ),
        value: _setPrimaryCompanion,
        onChanged: (v) => setState(() => _setPrimaryCompanion = v),
        activeTrackColor: AppColors.primary,
      ),
    );
  }

  Widget _buildImportButton() {
    return SizedBox(
      width: double.infinity,
      height: AppSpacing.s52,
      child: ElevatedButton(
        onPressed: _isImporting ? null : _doImport,
        child: _isImporting
            ? SizedBox(
                width: AppSpacing.s20,
                height: AppSpacing.s20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.onPrimary,
                ),
              )
            : Text(
                UserStorage.l10n.confirmImport,
                style:
                    AppTextStyles.size16.copyWith(fontWeight: FontWeight.w600),
              ),
      ),
    );
  }
}
