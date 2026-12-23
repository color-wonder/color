import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:color/data/services/quick_note_service.dart';
import 'package:color/ui/chat/widgets/open_super_agent_dialog.dart';
import 'package:color/ui/core/widgets/rich_note_editor.dart';
import 'package:color/ui/core/widgets/rich_note_media.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/knowledge/view_models/knowledge_base_viewmodel.dart';
import 'package:color/ui/knowledge/widgets/knowledge/knowledge_move_dialog.dart';
import 'package:provider/provider.dart';
import 'package:color/utils/result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/domain/models/timeline_card_model.dart';
import 'package:color/ui/timeline/widgets/timeline_card_detail_screen.dart';
import 'package:color/ui/core/cards/templates/classic_card.dart';
import 'package:path/path.dart' as path;
import 'package:color/utils/logger.dart';
import 'package:color/utils/share_service.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/ui/core/widgets/back_button.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/durations.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/local_file_utils.dart';

final _logger = getLogger('KnowledgeFilePage');

enum _KbAttachmentKind { image, video }

enum _KbSourceKind { camera, gallery, file }

class KnowledgeFilePage extends StatefulWidget {
  final String filePath;
  final bool initialEdit;

  const KnowledgeFilePage({
    super.key,
    required this.filePath,
    this.initialEdit = false,
  });

  @override
  State<KnowledgeFilePage> createState() => _KnowledgeFilePageState();
}

class _KnowledgeFilePageState extends State<KnowledgeFilePage> {
  final ColorRouter _colorRouter = ColorRouter();
  late String _documentPath = widget.filePath;
  String _content = '';
  List<String> _factIds = [];
  List<TimelineCardModel> _sourceCards = [];
  bool _isLoading = true;
  bool _isLoadingCards = false;
  bool _isDownloading = false;
  bool _isEditing = false;
  bool _isSavingEdit = false;
  bool _isPolishing = false;
  String? _undoPolishRichJson;
  RichNoteController? _editorController;
  List<String> _preservedFactTags = const [];
  final ImagePicker _picker = ImagePicker();
  static const int _maxVideoBytes = 100 * 1024 * 1024;

  @override
  void initState() {
    super.initState();
    _loadFile();
  }

  @override
  void dispose() {
    _editorController?.dispose();
    super.dispose();
  }

  Future<void> _loadFile() async {
    setState(() => _isLoading = true);
    try {
      // 1. Read file content
      final response = await _colorRouter.readPkmFile(_documentPath);
      final content = response['content'] as String? ?? '';

      // 2. Parse fact_ids
      final ids = _extractFactIds(content);

      if (mounted) {
        context.read<KnowledgeBaseViewModel?>()?.opened(_documentPath);
        setState(() {
          _content = content;
          _factIds = ids;
          _isLoading = false;
        });
        if (widget.initialEdit && !_isEditing) {
          _startEditing();
        }
      }

      // 3. Fetch cards if any
      if (ids.isNotEmpty) {
        _fetchSourceCards(ids);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        // ToastHelper.showError(context, e);
      }
    }
  }

  List<String> _extractFactIds(String content) {
    final regex = RegExp(r'<!--\s*fact_id:\s*(.*?)\s*-->');
    return regex
        .allMatches(content)
        .map((m) => m.group(1)!.trim())
        .where((id) => id.isNotEmpty)
        .toList();
  }

  Future<void> _fetchSourceCards(List<String> ids) async {
    if (mounted) setState(() => _isLoadingCards = true);
    try {
      final cards = await _colorRouter.fetchCardByIds(ids);
      if (mounted) {
        setState(() {
          _sourceCards = _dedupeSourceCards(cards);
          _isLoadingCards = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingCards = false);
      _logger.warning('Error fetching source cards: $e');
    }
  }

  List<TimelineCardModel> _dedupeSourceCards(List<TimelineCardModel> cards) {
    final seen = <String>{};
    return cards.where((card) => seen.add(card.id)).toList();
  }

  int get _uniqueFactIdCount => _factIds.toSet().length;

  Future<void> _downloadFile() async {
    if (_isLoading || _isDownloading) return;

    setState(() => _isDownloading = true);
    try {
      await ShareService.shareTextAsFile(
        context,
        fileName: path.basename(_documentPath),
        content: _content.replaceAll(_richJsonCommentRegex, '').trimRight(),
        mimeType: 'text/markdown',
        text: UserStorage.l10n.sharedFromColor,
      );
    } catch (e, stackTrace) {
      _logger.severe('Failed to download knowledge file: $e', e, stackTrace);
      if (mounted) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.downloadFailed(e.toString()),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  String _preprocessMarkdown(String content) {
    // Replace <!-- fact_id: ... --> with a visible link/badge format that we can intercept
    // We use a custom scheme 'fact:' to identify these links
    return content.replaceAllMapped(RegExp(r'<!--\s*fact_id:\s*(.*?)\s*-->'),
        (match) {
      final id = match.group(1);
      return '[source 🔗](fact:$id)';
    });
  }

  static final RegExp _factTagRegex = RegExp(r'<!--\s*fact_id:\s*.*?\s*-->');
  static final RegExp _richJsonCommentRegex =
      RegExp(r'<!--\s*color_rich_json:\s*([A-Za-z0-9+/=_-]+)\s*-->');

  ({String body, String? richJson, List<String> factTags, bool hasMedia})
      _parseStoredDocument(String raw) {
    final factTags =
        _factTagRegex.allMatches(raw).map((m) => m.group(0)!).toList();
    String? richJson;
    final richMatch = _richJsonCommentRegex.firstMatch(raw);
    if (richMatch != null) {
      try {
        final decodedBytes =
            base64Url.decode(base64Url.normalize(richMatch.group(1)!));
        richJson = utf8.decode(decodedBytes);
      } catch (_) {
        richJson = null;
      }
    }
    final cleanBody = raw
        .replaceAll(_factTagRegex, '')
        .replaceAll(_richJsonCommentRegex, '')
        .trimRight();
    if (richJson != null) {
      try {
        final fromJsonMd =
            RichNoteCodec.toMarkdown(RichNoteCodec.documentFromJson(richJson))
                .trim();
        if (fromJsonMd != cleanBody.trim()) {
          // Markdown was updated externally (e.g. by AI); trust Markdown body.
          richJson = null;
        }
      } catch (_) {
        richJson = null;
      }
    }
    final hasMedia =
        cleanBody.contains('fs://') || cleanBody.contains('video://');
    return (
      body: cleanBody,
      richJson: richJson,
      factTags: factTags,
      hasMedia: hasMedia,
    );
  }

  void _startEditing() {
    if (_isLoading || _isEditing) return;
    final parsed = _parseStoredDocument(_content);
    _editorController?.dispose();
    _editorController = RichNoteController.fromMarkdown(
      initialMarkdown: parsed.body,
      initialJson: parsed.richJson,
    );
    setState(() {
      _preservedFactTags = parsed.factTags;
      _undoPolishRichJson = null;
      _isEditing = true;
    });
  }

  void _cancelEditing() {
    _editorController?.dispose();
    _editorController = null;
    setState(() {
      _isEditing = false;
      _isPolishing = false;
      _undoPolishRichJson = null;
      _preservedFactTags = const [];
    });
  }

  Future<void> _polish() async {
    final controller = _editorController;
    final l10n = UserStorage.l10n;
    if (controller == null || _isPolishing || _isSavingEdit) return;
    final text = controller.editableText.trim();
    if (text.isEmpty) {
      ToastHelper.showInfo(context, l10n.quickNotePolishNoText);
      return;
    }
    setState(() => _isPolishing = true);
    try {
      final polished = await QuickNoteService.instance.polish(text);
      if (!mounted || _editorController == null) return;
      setState(() {
        _undoPolishRichJson = _editorController!.richJson;
        _editorController!.applyPolishedText(polished);
      });
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(context, l10n.quickNotePolishFailed('$e'));
      }
    } finally {
      if (mounted) setState(() => _isPolishing = false);
    }
  }

  void _undoPolish() {
    final previous = _undoPolishRichJson;
    if (previous == null || _editorController == null) return;
    setState(() {
      _editorController!.restoreRichJson(previous);
      _undoPolishRichJson = null;
    });
  }

  Future<void> _pickAttachment({required _KbAttachmentKind kind}) async {
    if (_editorController == null || !mounted) return;
    final l10n = UserStorage.l10n;
    final source = await showAppSheet<_KbSourceKind>(
      context: context,
      isScrollControlled: false,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(l10n.quickNoteCamera),
              onTap: () => Navigator.pop(ctx, _KbSourceKind.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.quickNoteGallery),
              onTap: () => Navigator.pop(ctx, _KbSourceKind.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.folder_open_outlined),
              title: Text(l10n.quickNoteFile),
              onTap: () => Navigator.pop(ctx, _KbSourceKind.file),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    if (source == _KbSourceKind.file) {
      await _pickMediaFiles(kind: kind);
      return;
    }
    final imageSource = source == _KbSourceKind.camera
        ? ImageSource.camera
        : ImageSource.gallery;
    final picked = <XFile>[];
    try {
      if (kind == _KbAttachmentKind.image) {
        if (imageSource == ImageSource.camera) {
          final img = await _picker.pickImage(source: ImageSource.camera);
          if (img != null) picked.add(img);
        } else {
          picked.addAll(await _picker.pickMultiImage());
        }
      } else {
        final vid = await _picker.pickVideo(
          source: imageSource,
          maxDuration: imageSource == ImageSource.camera
              ? AppDurations.sec60
              : null,
        );
        if (vid != null) picked.add(vid);
      }
    } catch (e) {
      if (mounted) ToastHelper.showError(context, l10n.operationFailed('$e'));
      return;
    }
    await _insertPickedFiles(
      picked.map((f) => f.path),
      isVideo: kind == _KbAttachmentKind.video,
    );
  }

  Future<void> _pickMediaFiles({required _KbAttachmentKind kind}) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: kind == _KbAttachmentKind.video
          ? ['mp4', 'mov', 'm4v', 'webm', 'mkv', '3gp', 'avi']
          : ['jpg', 'jpeg', 'png', 'gif', 'webp', 'heic', 'heif'],
    );
    if (result == null || !mounted) return;
    await _insertPickedFiles(
      result.files.map((f) => f.path).whereType<String>(),
      isVideo: kind == _KbAttachmentKind.video,
    );
  }

  Future<void> _insertPickedFiles(
    Iterable<String> paths, {
    required bool isVideo,
  }) async {
    final l10n = UserStorage.l10n;
    for (final filePath in paths) {
      if (filePath.isEmpty) continue;
      if (isVideo) {
        try {
          final length = await localFileLength(filePath);
          if (length > _maxVideoBytes) {
            if (mounted) {
              ToastHelper.showError(context, l10n.quickNoteVideoTooLarge);
            }
            continue;
          }
        } catch (_) {}
      }
      if (!mounted || _editorController == null) return;
      setState(() {
        _editorController!.insertMedia(filePath, video: isVideo);
      });
    }
  }

  Future<void> _saveEdit() async {
    final controller = _editorController;
    if (controller == null || _isSavingEdit) return;
    setState(() => _isSavingEdit = true);
    try {
      final userId = await UserStorage.getUserId();
      var richJson = controller.richJson;
      if (userId != null && userId.isNotEmpty) {
        richJson = await persistRichNoteMedia(userId, richJson);
      }
      final persistedDoc = RichNoteCodec.documentFromJson(richJson);
      final body = RichNoteCodec.toMarkdown(persistedDoc).trimRight();
      final encodedRich = base64Url.encode(utf8.encode(richJson));
      final metadataLines = <String>[
        '<!-- color_rich_json: $encodedRich -->',
        ..._preservedFactTags,
      ];
      final updated = '$body\n\n${metadataLines.join('\n')}\n';
      final result =
          await _colorRouter.writeLibraryDocument(_documentPath, updated);
      if (!mounted) return;
      result.when(
        onOk: (_) {
          _editorController?.dispose();
          _editorController = null;
          final ids = _extractFactIds(updated);
          setState(() {
            _content = updated;
            _factIds = ids;
            _isEditing = false;
            _isSavingEdit = false;
            _isPolishing = false;
            _undoPolishRichJson = null;
            _preservedFactTags = const [];
          });
          context
              .read<KnowledgeBaseViewModel?>()
              ?.fetchData(forceRefresh: true);
          ToastHelper.showSuccess(context, UserStorage.l10n.saveSuccess);
        },
        onError: (e, _) {
          setState(() => _isSavingEdit = false);
          ToastHelper.showError(
            context,
            UserStorage.l10n.saveFailed(e.toString()),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSavingEdit = false);
      ToastHelper.showError(
        context,
        UserStorage.l10n.saveFailed(e.toString()),
      );
    }
  }

  Future<void> _move() async {
    final target = await moveKnowledgeDocumentWithDialog(
      context,
      currentPath: _documentPath,
      router: _colorRouter,
    );
    if (target != null && mounted) {
      setState(() => _documentPath = target);
    }
  }

  Future<void> _deleteDocument() async {
    final l = UserStorage.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l.libraryDeleteOrganizedCard,
      message: l.libraryDeleteOrganizedCardConfirm,
      confirmLabel: l.delete,
      cancelLabel: l.cancel,
      destructive: true,
      confirmKey: const ValueKey('knowledge_file_delete_confirm'),
    );
    if (confirmed != true || !mounted) return;
    final result = await _colorRouter.deleteLibraryDocument(_documentPath);
    if (!mounted) return;
    await result.when(
      onOk: (_) async {
        context.read<KnowledgeBaseViewModel?>()?.fetchData(forceRefresh: true);
        ToastHelper.showSuccess(context, l.deleteSuccess);
        Navigator.pop(context, true);
      },
      onError: (e, _) async =>
          ToastHelper.showError(context, l.operationFailed(e.toString())),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<KnowledgeBaseViewModel?>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(path.basename(_documentPath),
            style: AppTextStyles.size16.copyWith(
                color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const AppBackButton(),
        iconTheme: IconThemeData(color: AppColors.textSecondary),
        actions: _isEditing
            ? [
                if (_undoPolishRichJson != null)
                  TextButton(
                    onPressed: _isPolishing ? null : _undoPolish,
                    child: Text(UserStorage.l10n.undo),
                  ),
                TextButton.icon(
                  onPressed: (_isPolishing || _isSavingEdit) ? null : _polish,
                  icon: _isPolishing
                      ? const SizedBox(
                          width: AppSpacing.s14,
                          height: AppSpacing.s14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome, size: AppControlSizes.iconSm),
                  label: Text(
                    _isPolishing
                        ? UserStorage.l10n.quickNotePolishing
                        : UserStorage.l10n.quickNotePolish,
                  ),
                ),
                TextButton(
                  onPressed: _isSavingEdit ? null : _cancelEditing,
                  child: Text(UserStorage.l10n.cancel),
                ),
                TextButton(
                  key: const ValueKey('knowledge_file_save_button'),
                  onPressed: _isSavingEdit ? null : _saveEdit,
                  child: _isSavingEdit
                      ? const SizedBox(
                          width: AppSpacing.s16,
                          height: AppSpacing.s16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(UserStorage.l10n.save),
                ),
              ]
            : [
                IconButton(
                  key: const ValueKey('knowledge_file_edit_button'),
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: UserStorage.l10n.cardEditTitle,
                  onPressed: _isLoading ? null : _startEditing,
                ),
                PopupMenuButton<String>(
                    onSelected: (action) async {
                      if (action == "move") {
                        await _move();
                        return;
                      }
                      if (action == 'delete') {
                        await _deleteDocument();
                        return;
                      }
                      final currentVm = context.read<KnowledgeBaseViewModel?>();
                      if (currentVm == null) return;
                      if (!await currentVm.toggle(_documentPath,
                              pin: action == 'pin') &&
                          context.mounted) {
                        ToastHelper.showError(
                            context, UserStorage.l10n.dataLoadFailedRetry);
                      }
                    },
                    itemBuilder: (_) => [
                          PopupMenuItem(
                              value: "move",
                              child: Text(UserStorage.l10n.libraryMove)),
                          if (vm != null) ...[
                            PopupMenuItem(
                                value: 'pin',
                                child: Text(vm.pinned.contains(_documentPath)
                                    ? UserStorage.l10n.libraryUnpin
                                    : UserStorage.l10n.libraryPin)),
                            PopupMenuItem(
                                value: 'hide',
                                child: Text(vm.hidden.contains(_documentPath)
                                    ? UserStorage.l10n.libraryShow
                                    : UserStorage.l10n.libraryHide)),
                          ],
                          PopupMenuItem(
                              value: 'delete',
                              child: Text(
                                UserStorage.l10n.libraryDeleteOrganizedCard,
                                style: AppTextStyles.plain
                                    .copyWith(color: AppColors.danger),
                              ))
                        ]),
                IconButton(
                    icon: const Icon(Icons.auto_fix_high_outlined),
                    tooltip: UserStorage.l10n.libraryOrganize,
                    onPressed: () => openSuperAgentDialog(context,
                        initialDraftText:
                            '${UserStorage.l10n.libraryOrganizeDraft}\n/PKM/$_documentPath')),
                IconButton(
                  key: const ValueKey('knowledge_file_download_button'),
                  tooltip: UserStorage.l10n.downloadFile,
                  onPressed:
                      (_isLoading || _isDownloading) ? null : _downloadFile,
                  icon: _isDownloading
                      ? const SizedBox(
                          width: AppSpacing.s20,
                          height: AppSpacing.s20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download_rounded),
                ),
              ],
      ),
      body: _isLoading
          ? const Center(child: AgentLogoLoading())
          : _isEditing && _editorController != null
              ? SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.s16),
                    child: RichNoteEditor(
                      controller: _editorController!,
                      hintText: UserStorage.l10n.quickNoteHint,
                      autofocus: true,
                      onPickImage: () =>
                          _pickAttachment(kind: _KbAttachmentKind.image),
                      onPickVideo: () =>
                          _pickAttachment(kind: _KbAttachmentKind.video),
                    ),
                  ),
                )
              : Builder(
                  builder: (context) {
                    final parsed = _parseStoredDocument(_content);
                    final useRichView =
                        parsed.richJson != null || parsed.hasMedia;
                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // File Content
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s20,
                                vertical: AppSpacing.s16),
                            child: useRichView
                                ? RichNoteView(
                                    markdown: parsed.body,
                                    richJson: parsed.richJson,
                                  )
                                : MarkdownBody(
                                    data: _preprocessMarkdown(parsed.body),
                                    selectable: true,
                                    styleSheet: MarkdownStyleSheet(
                                      h1: AppTextStyles.size24.copyWith(
                                          fontWeight: FontWeight.w900,
                                          height: 1.5,
                                          letterSpacing: -0.5),
                                      h2: AppTextStyles.size20.copyWith(
                                          fontWeight: FontWeight.bold,
                                          height: 1.5),
                                      p: AppTextStyles.size15.copyWith(
                                          height: 1.8,
                                          color: AppColors.textPrimary),
                                      blockquote: AppTextStyles.plain.copyWith(
                                          color: AppColors.primary,
                                          fontStyle: FontStyle.italic),
                                      blockquoteDecoration: BoxDecoration(
                                        color: AppColors.iconBgLight,
                                        borderRadius:
                                            BorderRadius.circular(AppRadius.s8),
                                        border: Border(
                                            left: BorderSide(
                                                color: AppColors.primary,
                                                width: 4)),
                                      ),
                                    ),
                                    onTapLink: (text, href, title) {
                                      if (href != null &&
                                          href.startsWith('fact:')) {
                                        final id = href.substring(5);
                                        _scrollToCardOrOpen(id);
                                      }
                                    },
                                  ),
                          ),

                          // Source Trace Section (only if exists)
                          if (_factIds.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.s24),
                            AppSurface(
                              padding: EdgeInsets.zero,
                              color: AppColors.background,
                              radius: BorderRadius.vertical(
                                    top: Radius.circular(AppRadius.s24)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.s24,
                                        vertical: AppSpacing.s16),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            height: 1,
                                            color:
                                                AppColors.border, // Slate 200
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.s12),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.link,
                                                  size: AppControlSizes.s12,
                                                  color:
                                                      AppColors.textTertiary),
                                              const SizedBox(width: AppSpacing.s4),
                                              Text(
                                                  UserStorage.l10n
                                                      .sourceTraceWithCount(
                                                          _uniqueFactIdCount),
                                                  style: AppTextStyles.size10
                                                      .copyWith(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: AppColors
                                                              .textTertiary,
                                                          letterSpacing: 1.2)),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Container(
                                            height: 1,
                                            color:
                                                AppColors.border, // Slate 200
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _isLoadingCards
                                      ? const Center(
                                          child: Padding(
                                          padding:
                                              EdgeInsets.all(AppSpacing.s20),
                                          child: CircularProgressIndicator(),
                                        ))
                                      : ListView.separated(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.s16,
                                              vertical: 0),
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemCount: _sourceCards.length,
                                          separatorBuilder: (c, i) =>
                                              const SizedBox(height: AppSpacing.s12),
                                          itemBuilder: (context, index) {
                                            final card = _sourceCards[index];
                                            return _buildSourceCard(card);
                                          },
                                        ),
                                  const SizedBox(height: AppSpacing.s30), // Bottom padding
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildSourceCard(TimelineCardModel card) {
    // Map TimelineCardModel to ClassicCard data structure
    // Logic adapted from TimelinePage long-press Classic Mode
    final audioAssets = card.assets?.where((a) => a.isAudio).toList() ?? [];

    final classicData = <String, dynamic>{
      'content': card.rawText ?? '',
      'images':
          card.assets?.where((a) => a.isImage).map((a) => a.url).toList() ?? [],
      'audioUrl': audioAssets.isNotEmpty ? audioAssets.first.url : null,
      'tags': [], // Force text-only/clean look without tags for Source Trace
      'status': card.status,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header: Original Input • Time
        Padding(
          padding:
              const EdgeInsets.only(left: AppSpacing.s4, bottom: AppSpacing.s6),
          child: Row(
            children: [
              Text(
                UserStorage.l10n.originalInput,
                style: AppTextStyles.size10.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textTertiary,
                    letterSpacing: 1.5),
              ),
              const SizedBox(width: AppSpacing.s8),
              Icon(Icons.circle,
                  size: AppControlSizes.s4,
                  color: AppColors.border), // Slightly lighter separator
              const SizedBox(width: AppSpacing.s8),
              Text(
                card.displayTime(UserStorage.l10n),
                style: AppTextStyles.size10.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textTertiary,
                    letterSpacing: 1.5),
              ),
            ],
          ),
        ),
        // Card Content
        ClassicCard(
          data: classicData,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TimelineCardDetailScreen(cardId: card.id),
              ),
            );
          },
        ),
      ],
    );
  }

  void _scrollToCardOrOpen(String id) {
    // If card is already in the list at bottom, maybe highlight it?
    // Or just open detail page directly.
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TimelineCardDetailScreen(cardId: id),
      ),
    );
  }
}
