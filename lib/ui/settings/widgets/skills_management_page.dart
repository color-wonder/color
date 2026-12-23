import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;

import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/skills_file_service.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/ui/core/widgets/back_button.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

/// Skills directory browser & downloader.
/// Root is `_UserSettings/skills/` under the user workspace.
class SkillsManagementPage extends StatefulWidget {
  const SkillsManagementPage({super.key});

  @override
  State<SkillsManagementPage> createState() => _SkillsManagementPageState();
}

class _SkillsManagementPageState extends State<SkillsManagementPage> {
  final List<String> _pathStack = [];
  List<SkillFileEntry> _entries = [];
  bool _isLoading = true;
  String? _skillsRoot;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final userId = await UserStorage.getUserId();
    if (userId == null) return;
    final settingsPath = FileSystemService.instance.getUserSettingsPath(userId);
    final root = path.join(settingsPath, 'skills');
    await SkillsFileService.instance.ensureDirectory(root);
    _skillsRoot = root;
    _pathStack.add(root);
    await _loadEntries();
  }

  String get _currentDir => _pathStack.last;

  Future<void> _loadEntries() async {
    setState(() => _isLoading = true);
    try {
      final list =
          await SkillsFileService.instance.listDirectory(_currentDir);
      if (mounted) {
        setState(() {
          _entries = list;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _entries = [];
          _isLoading = false;
        });
      }
    }
  }

  void _enterDirectory(String dirPath) {
    _pathStack.add(dirPath);
    _loadEntries();
  }

  bool get _canGoBack => _pathStack.length > 1;

  void _goBack() {
    if (!_canGoBack) return;
    _pathStack.removeLast();
    _loadEntries();
  }

  String get _displayPath {
    if (_skillsRoot == null) return '';
    final rel = path.relative(_currentDir, from: _skillsRoot!);
    return rel == '.' ? '/' : '/$rel';
  }

  // ── Delete ──────────────────────────────────────────────────────────────

  Future<void> _deleteEntry(SkillFileEntry entry) async {
    final l10n = UserStorage.l10n;
    final name = entry.name;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.deleteConfirm,
      message: l10n.deleteConfirmMessage(name),
      confirmLabel: l10n.deleteConfirm,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed != true) return;
    try {
      await SkillsFileService.instance.delete(entry.path);
      if (mounted) {
        ToastHelper.showSuccess(context, l10n.deleteSuccess);
      }
      await _loadEntries();
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(context, l10n.deleteFailed(e));
      }
    }
  }

  // ── New Folder ──────────────────────────────────────────────────────────

  Future<void> _showNewFolderDialog() async {
    final l10n = UserStorage.l10n;
    final ctrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.newFolder),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: ctrl,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.folderName,
              border: const OutlineInputBorder(),
            ),
            validator: (v) => _validateName(v, l10n),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, ctrl.text.trim());
              }
            },
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    try {
      await SkillsFileService.instance
          .createDirectory(path.join(_currentDir, name));
      if (mounted) ToastHelper.showSuccess(context, l10n.createSuccess);
      await _loadEntries();
    } catch (e) {
      if (mounted) ToastHelper.showError(context, l10n.createFailed(e));
    }
  }

  // ── New File ────────────────────────────────────────────────────────────

  Future<void> _showNewFileDialog() async {
    final l10n = UserStorage.l10n;
    final ctrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.newFile),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: ctrl,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.fileName,
              border: const OutlineInputBorder(),
            ),
            validator: (v) => _validateName(v, l10n),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, ctrl.text.trim());
              }
            },
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    try {
      final filePath = path.join(_currentDir, name);
      await SkillsFileService.instance.createFile(filePath);
      if (mounted) ToastHelper.showSuccess(context, l10n.createSuccess);
      await _loadEntries();
      // Open the newly created file for editing.
      if (mounted) _openFileEditor(filePath);
    } catch (e) {
      if (mounted) ToastHelper.showError(context, l10n.createFailed(e));
    }
  }

  String? _validateName(String? v, dynamic l10n) {
    if (v == null || v.trim().isEmpty) return l10n.nameRequired;
    if (v.contains('/') || v.contains('..')) return l10n.nameInvalid;
    return null;
  }

  // ── File View / Edit ────────────────────────────────────────────────────

  void _openFileEditor(String filePath) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FileEditorPage(filePath: filePath),
      ),
    );
  }

  // ── Download ────────────────────────────────────────────────────────────

  Future<void> _showDownloadDialog() async {
    final l10n = UserStorage.l10n;
    final urlCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final url = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.downloadSkill),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.downloadToCurrentDir(_displayPath),
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: urlCtrl,
                decoration: InputDecoration(
                  hintText: l10n.urlHint,
                  labelText: 'URL', // health-guard: allow URL 通用缩写
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return l10n.invalidUrl;
                  final uri = Uri.tryParse(v.trim());
                  if (uri == null || !uri.hasScheme) return l10n.invalidUrl;
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, urlCtrl.text.trim());
              }
            },
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (url == null || url.isEmpty) return;
    await _downloadAndExtract(url);
  }

  Future<void> _downloadAndExtract(String url) async {
    final l10n = UserStorage.l10n;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: AppSpacing.s16),
            Expanded(child: Text(l10n.downloading)),
          ],
        ),
      ),
    );

    try {
      await SkillsFileService.instance.downloadAndExtractZip(
        url: url,
        targetDir: _currentDir,
      );

      if (mounted) {
        Navigator.pop(context);
        ToastHelper.showSuccess(context, l10n.downloadSuccess);
      }
      await _loadEntries();
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ToastHelper.showError(context, l10n.downloadFailed(e));
      }
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return Scaffold(
      appBar: AppBar(
        leading: _canGoBack ? AppBackButton(onTap: _goBack) : null,
        title: Text(l10n.skillsManagement),
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        actions: [
          IconButton(
            icon: const Icon(Icons.create_new_folder_outlined),
            tooltip: l10n.newFolder,
            onPressed: _showNewFolderDialog,
          ),
          IconButton(
            icon: const Icon(Icons.note_add_outlined),
            tooltip: l10n.newFile,
            onPressed: _showNewFileDialog,
          ),
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: l10n.downloadSkill,
            onPressed: _showDownloadDialog,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumb path bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16, vertical: AppSpacing.s8),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Text(
              _displayPath,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? Center(child: AgentLogoLoading())
                : _entries.isEmpty
                    ? Center(child: Text(l10n.skillsManagementEmpty))
                    : ListView.builder(
                        itemCount: _entries.length,
                        itemBuilder: (context, index) {
                          final entry = _entries[index];
                          final isDir = entry.isDirectory;
                          final name = entry.name;
                          return ListTile(
                            leading: Icon(
                              isDir ? Icons.folder : Icons.insert_drive_file,
                              color: isDir
                                  ? AppColors.warning
                                  : AppColors.textTertiary,
                            ),
                            title: Text(name),
                            trailing: IconButton(
                              icon: Icon(Icons.delete,
                                  size: AppControlSizes.iconMd, color: AppColors.danger),
                              onPressed: () => _deleteEntry(entry),
                            ),
                            onTap: isDir
                                ? () => _enterDirectory(entry.path)
                                : () => _openFileEditor(entry.path),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// File editor page (view & edit)
// ─────────────────────────────────────────────────────────────────────────────

class _FileEditorPage extends StatefulWidget {
  final String filePath;
  const _FileEditorPage({required this.filePath});

  @override
  State<_FileEditorPage> createState() => _FileEditorPageState();
}

class _FileEditorPageState extends State<_FileEditorPage> {
  late TextEditingController _contentCtrl;
  bool _isLoading = true;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _contentCtrl = TextEditingController();
    _loadFile();
  }

  Future<void> _loadFile() async {
    try {
      final content =
          await SkillsFileService.instance.readFile(widget.filePath);
      _contentCtrl.text = content;
    } catch (_) {
      _contentCtrl.text = '';
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _save() async {
    final l10n = UserStorage.l10n;
    try {
      await SkillsFileService.instance
          .writeFile(widget.filePath, _contentCtrl.text);
      _hasChanges = false;
      if (mounted) ToastHelper.showSuccess(context, l10n.saveSuccess);
    } catch (e) {
      if (mounted) ToastHelper.showError(context, l10n.saveFailed(e));
    }
  }

  @override
  void dispose() {
    _contentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final fileName = path.basename(widget.filePath);
    return Scaffold(
      appBar: AppBar(
        title: Text(fileName),
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        actions: [
          TextButton(
            onPressed: _save,
            child: Text(l10n.save),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: AgentLogoLoading())
          : Padding(
              padding: const EdgeInsets.all(AppSpacing.s12),
              child: TextField(
                controller: _contentCtrl,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: AppTextStyles.size13.copyWith(fontFamily: 'monospace'),
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: l10n.fileContent,
                  alignLabelWithHint: true,
                ),
                onChanged: (_) {
                  if (!_hasChanges) setState(() => _hasChanges = true);
                },
              ),
            ),
    );
  }
}
