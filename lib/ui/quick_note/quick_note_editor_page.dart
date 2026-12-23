import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:color/data/services/direct_record_service.dart';
import 'package:color/data/services/quick_note_draft_service.dart';
import 'package:color/data/services/quick_note_service.dart';
import 'package:color/data/services/quick_note_settings_service.dart';
import 'package:color/data/services/quick_note_template_mapper.dart';
import 'package:color/data/repositories/get_tags.dart';
import 'package:color/l10n/template_gallery_l10n.dart';
import 'package:color/ui/core/widgets/app_time_picker.dart';
import 'package:color/domain/models/tag_model.dart';
import 'package:color/ui/core/widgets/rich_note_editor.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/utils/auto_save_scheduler.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/utils/durations.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/local_file_utils.dart';

enum _AttachmentKind { image, video }

enum _SourceKind { camera, gallery, file }

/// Payload handed to a custom [QuickNoteSubmitCallback] instead of the default
/// direct-record save path (used by goal follow-up cards).
class QuickNoteSubmission {
  const QuickNoteSubmission({
    required this.markdown,
    required this.richJson,
    required this.images,
    required this.imageOriginalFilenames,
    required this.videos,
    required this.videoOriginalFilenames,
    required this.tags,
  });

  final String markdown;
  final String richJson;
  final List<XFile> images;
  final Map<String, String> imageOriginalFilenames;
  final List<XFile> videos;
  final Map<String, String> videoOriginalFilenames;
  final List<String> tags;
}

typedef QuickNoteSubmitCallback = Future<void> Function(
  QuickNoteSubmission submission,
);

/// Unified capture editor for every "record" entry (home input, +, shortcuts,
/// clipboard, shared text/images, voice transcription). Saves immediately as
/// a plain classic card and lets the usual background PKM task organize it.
class QuickNoteEditorPage extends StatefulWidget {
  const QuickNoteEditorPage({
    super.key,
    this.initialDraftText,
    this.initialCaretOffset,
    this.autofocus,
    this.initialImages = const [],
    this.initialImageOriginalFilenames = const {},
    this.initialVideos = const [],
    this.initialVideoOriginalFilenames = const {},
    this.titleOverride,
    this.hintTextOverride,
    this.onSubmit,
  });

  final String? initialDraftText;

  /// Optional caret offset applied to the prefilled draft (e.g. after the
  /// leading `HH:mm ` stamp of an hourly check-in draft). When set, the draft
  /// is loaded as plain text so trailing spaces in the prefix survive.
  final int? initialCaretOffset;

  /// Whether to focus the editor and open the keyboard on open. Defaults to
  /// focusing only empty drafts without attachments.
  final bool? autofocus;
  final List<XFile> initialImages;
  final Map<String, String> initialImageOriginalFilenames;
  final List<XFile> initialVideos;
  final Map<String, String> initialVideoOriginalFilenames;

  /// Optional title / placeholder overrides and custom save callback used by
  /// goal follow-up logging. When omitted the page keeps its quick-note flow.
  final String? titleOverride;
  final String? hintTextOverride;
  final QuickNoteSubmitCallback? onSubmit;

  @override
  State<QuickNoteEditorPage> createState() => _QuickNoteEditorPageState();
}

class _QuickNoteEditorPageState extends State<QuickNoteEditorPage> {
  late RichNoteController _controller;
  final ImagePicker _picker = ImagePicker();

  bool _saving = false;
  bool _polishing = false;
  bool _restoringDraft = false;
  bool _allowPop = false;
  bool _closing = false;
  String? _undoRichJson;
  AutoSaveScheduler? _draftScheduler;

  /// Editor options: optional back-filled record time (null = now), whether
  /// background AI organization runs, whether AI may enrich the card
  /// template, and the manually picked template.
  DateTime? _recordedAt;
  bool _aiOrganize = true;
  bool _enrichTemplate = false;
  String _templateId = QuickNoteTemplateMapper.classicTemplateId;
  List<String> _quickTags = const [];
  late final Future<void> _settingsLoaded;

  static const int _maxAttachments = 9;
  static const int _maxVideoBytes = 100 * 1024 * 1024;

  /// Goal follow-up logging passes a custom submit callback and keeps its own
  /// close semantics; only the default quick-note flow drafts unsaved text.
  bool get _usesDraft => widget.onSubmit == null;

  bool get _hasUnsavedContent =>
      _controller.editableText.trim().isNotEmpty ||
      _controller.media.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _controller = widget.initialCaretOffset != null
        ? RichNoteController.fromPlainText(widget.initialDraftText ?? '')
        : RichNoteController.fromMarkdown(
            initialMarkdown: widget.initialDraftText ?? '',
          );
    if (widget.initialCaretOffset != null) {
      _controller.setCaretOffset(widget.initialCaretOffset!);
    }
    for (final image in widget.initialImages) {
      _controller.insertMedia(image.path, video: false, recordHistory: false);
    }
    for (final video in widget.initialVideos) {
      _controller.insertMedia(video.path, video: true, recordHistory: false);
    }
    if (_usesDraft) {
      _settingsLoaded = _loadPreferences();
      _draftScheduler = AutoSaveScheduler(
        debounce: AppDurations.ms500,
        onSave: _saveDraft,
      );
      _controller.quill.addListener(_handleEditorChanged);
      unawaited(_restoreDraftIfAny());
      unawaited(_loadQuickTags());
    } else {
      _settingsLoaded = Future<void>.value();
    }
  }

  Future<void> _loadPreferences() async {
    final aiOrganize =
        await QuickNoteSettingsService.instance.loadAiOrganizeEnabled();
    final enrich =
        await QuickNoteSettingsService.instance.loadEnrichTemplateEnabled();
    if (!mounted) return;
    setState(() {
      _aiOrganize = aiOrganize;
      _enrichTemplate = enrich;
    });
  }

  Future<void> _loadQuickTags() async {
    try {
      final tags = await getTags();
      if (!mounted) return;
      setState(() {
        _quickTags = tags
            .map((tag) => tag.name)
            .where((name) => name.trim().isNotEmpty)
            .take(12)
            .toList();
      });
    } catch (_) {
      // Tag list is a convenience; a missing list never blocks the editor.
    }
  }

  @override
  void dispose() {
    if (_usesDraft) {
      _controller.quill.removeListener(_handleEditorChanged);
    }
    _draftScheduler?.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleEditorChanged() {
    if (_restoringDraft || _saving) return;
    _draftScheduler?.markDirty();
  }

  Future<bool> _saveDraft() async {
    if (!_usesDraft || _saving) return true;
    try {
      await QuickNoteDraftService.instance.save(
        richJson: _controller.richJson,
        text: _controller.editableText,
        hasMedia: _controller.media.isNotEmpty,
        recordedAtMs: _recordedAt?.millisecondsSinceEpoch,
        aiOrganize: _aiOrganize,
        enrichTemplate: _enrichTemplate,
        templateId: _templateId,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _restoreDraftIfAny() async {
    if (!_usesDraft) return;
    final hasInitialDraft =
        (widget.initialDraftText?.trim().isNotEmpty ?? false) ||
            widget.initialImages.isNotEmpty ||
            widget.initialVideos.isNotEmpty;
    if (hasInitialDraft) return;
    final draft = await QuickNoteDraftService.instance.load();
    await _settingsLoaded;
    if (!mounted || draft == null || _hasUnsavedContent) return;
    _restoringDraft = true;
    try {
      _controller.restoreRichJson(draft.richJson, preserveSelection: false);
    } catch (_) {
      if (draft.text.trim().isNotEmpty) {
        _controller.setMarkdown(draft.text);
      }
    } finally {
      _restoringDraft = false;
    }
    if (!mounted) return;
    setState(() {
      final recordedAtMs = draft.recordedAtMs;
      if (recordedAtMs != null) {
        _recordedAt = DateTime.fromMillisecondsSinceEpoch(recordedAtMs);
      }
      final aiOrganize = draft.aiOrganize;
      if (aiOrganize != null) _aiOrganize = aiOrganize;
      final enrichTemplate = draft.enrichTemplate;
      if (enrichTemplate != null) _enrichTemplate = enrichTemplate;
      final templateId = draft.templateId;
      if (templateId != null &&
          QuickNoteTemplateMapper.supportsManual(templateId)) {
        _templateId = templateId;
      }
    });
    ToastHelper.showInfo(context, UserStorage.l10n.quickNoteDraftRestored);
  }

  void _popWithResult(bool result) {
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).pop(result);
    });
  }

  Future<void> _attemptClose() async {
    if (_closing || _saving) return;
    _closing = true;
    try {
      if (_hasUnsavedContent) {
        final discard = await showDiscardChangesConfirmDialog(context);
        if (!discard || !mounted) return;
      }
      _draftScheduler?.dispose();
      await QuickNoteDraftService.instance.clear();
      if (!mounted) return;
      _popWithResult(false);
    } finally {
      _closing = false;
    }
  }

  void _handleCloseButton() {
    if (!_usesDraft) {
      Navigator.of(context).pop(false);
      return;
    }
    unawaited(_attemptClose());
  }

  Future<void> _polish() async {
    final l10n = UserStorage.l10n;
    if (_polishing || _saving) return;
    final text = _controller.editableText.trim();
    if (text.isEmpty) {
      ToastHelper.showInfo(context, l10n.quickNotePolishNoText);
      return;
    }
    setState(() => _polishing = true);
    try {
      final polished = await QuickNoteService.instance.polish(text);
      if (!mounted) return;
      setState(() {
        _undoRichJson = _controller.richJson;
        _controller.applyPolishedText(polished);
      });
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(context, l10n.quickNotePolishFailed('$e'));
      }
    } finally {
      if (mounted) setState(() => _polishing = false);
    }
  }

  void _undoPolish() {
    final previous = _undoRichJson;
    if (previous == null) return;
    setState(() {
      _controller.restoreRichJson(previous);
      _undoRichJson = null;
    });
  }

  Future<void> _save() async {
    final l10n = UserStorage.l10n;
    if (_saving) return;
    final text = _controller.markdownWithoutMedia.trim();
    final media = _controller.media;
    if (text.isEmpty && media.isEmpty) {
      ToastHelper.showInfo(context, l10n.quickNoteEmpty);
      return;
    }
    setState(() => _saving = true);
    try {
      final images = <XFile>[];
      final imageNames = <String, String>{};
      final videos = <XFile>[];
      final videoNames = <String, String>{};
      for (final item in media) {
        final name = p.basename(item.path);
        final file = XFile(item.path, name: name);
        if (!item.isVideo) {
          images.add(file);
          imageNames[item.path] = name;
        } else {
          videos.add(file);
          videoNames[item.path] = name;
        }
      }
      final detectedTags = extractHashtagsFromText(_controller.editableText);
      final customSubmit = widget.onSubmit;
      if (customSubmit != null) {
        await customSubmit(
          QuickNoteSubmission(
            markdown: text,
            richJson: _controller.richJson,
            images: images,
            imageOriginalFilenames: imageNames,
            videos: videos,
            videoOriginalFilenames: videoNames,
            tags: detectedTags,
          ),
        );
        if (!mounted) return;
        _draftScheduler?.dispose();
        await QuickNoteDraftService.instance.clear();
        if (!mounted) return;
        _popWithResult(true);
        return;
      }
      await DirectRecordService.instance.saveRawCard(
        message: text,
        images: images,
        imageOriginalFilenames: imageNames,
        videos: videos,
        videoOriginalFilenames: videoNames,
        richContent: _controller.richJson,
        tags: detectedTags,
        organizeWithAi: _aiOrganize,
        recordedAt: _recordedAt,
        templateId: _templateId,
        enqueueTemplateEnrich: _enrichTemplate && _aiOrganize,
      );
      if (!mounted) return;
      _draftScheduler?.dispose();
      await QuickNoteDraftService.instance.clear();
      if (!mounted) return;
      ToastHelper.showSuccess(context, l10n.directRecordSaved);
      _popWithResult(true);
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(context, l10n.saveFailed('$e'));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickAttachment({_AttachmentKind? kind}) async {
    final l10n = UserStorage.l10n;
    if (_controller.media.length >= _maxAttachments) {
      ToastHelper.showInfo(context, l10n.quickNoteMediaLimit(_maxAttachments));
      return;
    }
    final selectedKind = kind ??
        await showAppSheet<_AttachmentKind>(
          context: context,
          isScrollControlled: false,
          builder: (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.image_outlined),
                  title: Text(l10n.quickNoteAddImage),
                  onTap: () => Navigator.pop(ctx, _AttachmentKind.image),
                ),
                ListTile(
                  leading: const Icon(Icons.videocam_outlined),
                  title: Text(l10n.quickNoteAddVideo),
                  onTap: () => Navigator.pop(ctx, _AttachmentKind.video),
                ),
              ],
            ),
          ),
        );
    if (selectedKind == null ||
        !mounted ||
        _controller.media.length >= _maxAttachments) {
      return;
    }
    final source = await showAppSheet<_SourceKind>(
      context: context,
      isScrollControlled: false,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(l10n.quickNoteCamera),
              onTap: () => Navigator.pop(ctx, _SourceKind.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.quickNoteGallery),
              onTap: () => Navigator.pop(ctx, _SourceKind.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.folder_open_outlined),
              title: Text(l10n.quickNoteFile),
              onTap: () => Navigator.pop(ctx, _SourceKind.file),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    if (source == _SourceKind.file) {
      await _pickFile(kind: selectedKind);
      return;
    }
    await _pickBySource(
      kind: selectedKind,
      source: source == _SourceKind.camera
          ? ImageSource.camera
          : ImageSource.gallery,
    );
  }

  Future<void> _pickBySource({
    required _AttachmentKind kind,
    required ImageSource source,
  }) async {
    final l10n = UserStorage.l10n;
    final picked = <XFile>[];
    try {
      if (kind == _AttachmentKind.image) {
        if (source == ImageSource.camera) {
          final image = await _picker.pickImage(source: ImageSource.camera);
          if (image != null) picked.add(image);
        } else {
          picked.addAll(await _picker.pickMultiImage());
        }
      } else {
        if (source == ImageSource.camera) {
          final video = await _picker.pickVideo(
            source: ImageSource.camera,
            maxDuration: AppDurations.sec60,
          );
          if (video != null) picked.add(video);
        } else {
          final video = await _picker.pickVideo(source: ImageSource.gallery);
          if (video != null) picked.add(video);
        }
      }
    } catch (e) {
      if (mounted) ToastHelper.showError(context, l10n.operationFailed('$e'));
      return;
    }
    if (!mounted) return;
    for (final file in picked) {
      if (_controller.media.length >= _maxAttachments) {
        ToastHelper.showInfo(
          context,
          l10n.quickNoteMediaLimit(_maxAttachments),
        );
        break;
      }
      if (kind == _AttachmentKind.video) {
        try {
          final length = await localFileLength(file.path);
          if (length > _maxVideoBytes) {
            if (mounted) {
              ToastHelper.showError(context, l10n.quickNoteVideoTooLarge);
            }
            continue;
          }
        } catch (_) {}
      }
      if (mounted) {
        setState(() {
          _controller.insertMedia(
            file.path,
            video: kind == _AttachmentKind.video,
          );
        });
      }
    }
  }

  Future<void> _pickFile({required _AttachmentKind kind}) async {
    final l10n = UserStorage.l10n;
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: kind == _AttachmentKind.video
          ? ['mp4', 'mov', 'm4v', 'webm', 'mkv', '3gp', 'avi']
          : ['jpg', 'jpeg', 'png', 'gif', 'webp', 'heic', 'heif'],
    );
    if (result == null || !mounted) return;
    for (final platformFile in result.files) {
      final path = platformFile.path;
      if (path == null || path.isEmpty) continue;
      if (_controller.media.length >= _maxAttachments) {
        ToastHelper.showInfo(
            context, l10n.quickNoteMediaLimit(_maxAttachments));
        break;
      }
      if (kind == _AttachmentKind.video) {
        try {
          final length = await localFileLength(path);
          if (length > _maxVideoBytes) {
            if (mounted) {
              ToastHelper.showError(context, l10n.quickNoteVideoTooLarge);
            }
            continue;
          }
        } catch (_) {}
      }
      if (mounted) {
        setState(() {
          _controller.insertMedia(
            path,
            video: kind == _AttachmentKind.video,
          );
        });
      }
    }
  }

  void _insertQuickTag(String tag) {
    final label = displayTagName(tag);
    if (label.isEmpty) return;
    _controller.insertPlainText('$label ');
    _draftScheduler?.markDirty();
  }

  Future<void> _pickRecordedTime() async {
    final now = DateTime.now();
    final initial = _recordedAt ?? now;
    final date = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(now.year - 5, 1, 1),
      lastDate: now,
    );
    if (date == null || !mounted) return;
    final time = await showAppTimePicker(
      context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    var picked =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (picked.isAfter(now)) picked = now;
    setState(() => _recordedAt = picked);
    _draftScheduler?.markDirty();
  }

  Future<void> _setAiOrganize(bool value) async {
    setState(() {
      _aiOrganize = value;
      if (!value) _enrichTemplate = false;
    });
    await QuickNoteSettingsService.instance.saveAiOrganizeEnabled(value);
    if (!value) {
      await QuickNoteSettingsService.instance.saveEnrichTemplateEnabled(false);
    }
    _draftScheduler?.markDirty();
  }

  Future<void> _setEnrichTemplate(bool value) async {
    if (!_aiOrganize) return;
    setState(() => _enrichTemplate = value);
    await QuickNoteSettingsService.instance.saveEnrichTemplateEnabled(value);
    _draftScheduler?.markDirty();
  }

  List<({String templateId, String label})> _templateOptions() {
    final sections =
        lookupTemplateGallery(UserStorage.l10n.localeName).timelineSections;
    final seen = <String>{};
    final options = <({String templateId, String label})>[];
    for (final item in sections.expand((section) => section.items)) {
      if (!seen.add(item.templateId)) continue;
      options.add((templateId: item.templateId, label: item.label));
    }
    return options;
  }

  Future<void> _pickTemplate() async {
    final l10n = UserStorage.l10n;
    final options = _templateOptions();
    if (options.isEmpty) return;
    final picked = await showAppSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(l10n.quickNoteTemplate, style: AppTextStyles.title),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final option in options)
                    ListTile(
                      key: ValueKey('quickNoteTemplate_${option.templateId}'),
                      title: Text(option.label),
                      subtitle: QuickNoteTemplateMapper.supportsManual(
                        option.templateId,
                      )
                          ? null
                          : Text(l10n.quickNoteTemplateAiOnlyHint),
                      enabled: QuickNoteTemplateMapper.supportsManual(
                        option.templateId,
                      ),
                      trailing: option.templateId == _templateId
                          ? Icon(Icons.check, color: AppColors.primary)
                          : null,
                      onTap: () => Navigator.pop(ctx, option.templateId),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s12),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _templateId = picked);
    _draftScheduler?.markDirty();
  }

  Widget _buildOptionBar() {
    final l10n = UserStorage.l10n;
    final recordedAt = _recordedAt;
    final timeLabel = recordedAt == null
        ? l10n.quickNoteTimeNow
        : '${recordedAt.month}/${recordedAt.day} '
            '${formatAppTime24(TimeOfDay.fromDateTime(recordedAt))}';
    final options = _templateOptions();
    var templateLabel = l10n.quickNoteTemplate;
    for (final option in options) {
      if (option.templateId == _templateId) {
        templateLabel = option.label;
        break;
      }
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          ActionChip(
            key: const Key('quickNoteTimeChip'),
            avatar: Icon(
              Icons.schedule,
              size: AppControlSizes.iconSm,
              color: AppColors.textSecondary,
            ),
            label: Text(timeLabel),
            onPressed: _pickRecordedTime,
          ),
          const SizedBox(width: AppSpacing.s8),
          FilterChip(
            key: const Key('quickNoteAiOrganizeChip'),
            label: Text(l10n.quickNoteAiOrganize),
            selected: _aiOrganize,
            onSelected: _setAiOrganize,
          ),
          const SizedBox(width: AppSpacing.s8),
          FilterChip(
            key: const Key('quickNoteEnrichChip'),
            label: Text(l10n.quickNoteEnrichTemplate),
            selected: _enrichTemplate,
            onSelected: _aiOrganize ? _setEnrichTemplate : null,
          ),
          const SizedBox(width: AppSpacing.s8),
          ActionChip(
            key: const Key('quickNoteTemplateChip'),
            avatar: Icon(
              Icons.dashboard_customize_outlined,
              size: AppControlSizes.iconSm,
              color: AppColors.textSecondary,
            ),
            label: Text(templateLabel),
            onPressed: _pickTemplate,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickTagBar() {
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Row(
          children: [
            for (final tag in _quickTags)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.s6),
                child: ActionChip(
                  key: ValueKey('quickNoteQuickTag_$tag'),
                  label: Text(displayTagName(tag)),
                  onPressed: () => _insertQuickTag(tag),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    final editor = Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _handleCloseButton,
        ),
        title: Text(widget.titleOverride ?? l10n.quickNoteTitle),
        actions: [
          if (_undoRichJson != null)
            TextButton(
              onPressed: _polishing ? null : _undoPolish,
              child: Text(l10n.undo),
            ),
          TextButton.icon(
            onPressed: _polishing || _saving ? null : _polish,
            icon: _polishing
                ? const SizedBox(
                    width: AppSpacing.s16,
                    height: AppSpacing.s16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_awesome, size: AppControlSizes.s18),
            label: Text(
              _polishing ? l10n.quickNotePolishing : l10n.quickNotePolish,
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            if (_usesDraft) _buildOptionBar(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: RichNoteEditor(
                  controller: _controller,
                  hintText: widget.hintTextOverride ?? l10n.quickNoteHint,
                  autofocus: widget.autofocus ??
                      (widget.initialDraftText == null &&
                          widget.initialImages.isEmpty &&
                          widget.initialVideos.isEmpty),
                  onPickImage: () =>
                      _pickAttachment(kind: _AttachmentKind.image),
                  onPickVideo: () =>
                      _pickAttachment(kind: _AttachmentKind.video),
                ),
              ),
            ),
            if (_usesDraft && _quickTags.isNotEmpty) _buildQuickTagBar(),
            AppSurface(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              color: AppColors.cardBackground,
              radius: BorderRadius.zero,
              border: Border(top: BorderSide(color: AppColors.border)),
              child: Row(
                children: [
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _controller.quill,
                      builder: (context, _) {
                        final liveTags =
                            extractHashtagsFromText(_controller.editableText);
                        if (liveTags.isEmpty) {
                          return Text(
                            l10n.quickNoteAddAttachment,
                            style: AppTextStyles.bodySmall,
                          );
                        }
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final tag in liveTags)
                                AppSurface(
                                  margin: const EdgeInsets.only(
                                      right: AppSpacing.sm),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm + AppSpacing.xxs,
                                    vertical: AppSpacing.xs,
                                  ),
                                  color: AppColors.iconBgLight,
                                  radius: AppRadius.pillAll,
                                  child: Text(
                                    displayTagName(tag),
                                    style: AppTextStyles.caption.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? SizedBox(
                            width: AppSpacing.s18,
                            height: AppSpacing.s18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.onPrimary,
                            ),
                          )
                        : Text(l10n.save),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (!_usesDraft) return editor;
    return PopScope<bool>(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        unawaited(_attemptClose());
      },
      child: editor,
    );
  }
}
