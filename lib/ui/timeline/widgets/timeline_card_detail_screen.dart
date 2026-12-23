import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:color/domain/models/card_model.dart';
import 'package:color/domain/models/tag_model.dart';
import 'package:color/routing/routes.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:color/ui/timeline/widgets/location_picker_page.dart';
import 'package:color/ui/calendar/view_models/calendar_viewmodel.dart';
import 'package:provider/provider.dart';

import 'package:color/domain/models/card_detail_model.dart';
import 'package:color/data/repositories/get_tags.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/data/services/capture_card_status.dart';
import 'package:color/data/services/attachment_export_service.dart';
import 'package:color/utils/result.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/time_context.dart';
import 'package:color/utils/user_storage.dart';
import 'package:latlong2/latlong.dart';
import 'package:color/ui/timeline/widgets/timeline/asset_header_gallery.dart';
import 'package:color/ui/core/widgets/local_image.dart';
import 'package:color/ui/core/widgets/local_video.dart';

import 'package:color/ui/chat/widgets/open_super_agent_dialog.dart';
import 'package:color/ui/chat/widgets/reference_asset_formatter.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:color/ui/core/widgets/character_avatar.dart';
import 'package:color/ui/core/cards/style/timeline_theme.dart';
import 'package:color/ui/core/themes/design_system.dart';
import 'package:color/ui/core/widgets/app_sheet.dart';
import 'package:color/ui/core/widgets/app_time_picker.dart';
import 'package:color/ui/core/widgets/app_dialog.dart';
import 'package:color/ui/core/widgets/agent_logo_loading.dart';
import 'package:color/ui/core/widgets/rich_note_editor.dart';
import 'package:color/ui/character/widgets/persona_chat_screen.dart';
import 'package:color/ui/character/view_models/persona_chat_viewmodel.dart';
import 'package:color/utils/share_service.dart';
import 'package:color/ui/core/cards/native_card_factory.dart';
import 'package:color/utils/durations.dart';
import 'package:color/ui/core/themes/app_tokens.dart';
import 'package:color/ui/core/widgets/app_surface.dart';
import 'package:color/utils/local_file_utils.dart';
import 'package:color/utils/auto_save_scheduler.dart';
import 'package:color/utils/hourly_stats_entry.dart';

const _mediaBackdrop = Colors.black; // health-guard: allow 媒体/大图查看器固定黑底
const _mediaBackdropInk = Colors.white; // health-guard: allow 媒体/大图查看器固定白控件

@visibleForTesting
bool shouldShowCardAddress(String address) =>
    address.isNotEmpty && address != 'Unknown';

/// Timeline card detail screen - plays full card detail
class TimelineCardDetailScreen extends StatefulWidget {
  final String cardId;

  /// Enter inline editing automatically once the detail has loaded (used by
  /// the hourly check-in notification entry).
  final bool autoStartEditing;

  const TimelineCardDetailScreen({
    super.key,
    required this.cardId,
    this.autoStartEditing = false,
  });

  @override
  State<TimelineCardDetailScreen> createState() =>
      _TimelineCardDetailScreenState();
}

class _TimelineCardDetailScreenState extends State<TimelineCardDetailScreen> {
  CardDetailModel? _detail;
  bool _isLoading = true;
  String? _errorMessage;
  late final ColorRouter _colorRouter;
  String _userName = '';
  String? _userAvatar;
  double? _firstImageAspectRatio;
  bool _showInsightText = true;
  String? _replyToCommentId;
  String? _replyToCommentName;

  // Inline card editing state.
  bool _isEditing = false;
  bool _editExiting = false;
  bool _editSelfSaving = false;
  bool _autoEditHandled = false;
  bool _focusEditBodyOnEnter = false;
  String? _editTitleError;
  String? _editSaveError;
  AutoSaveScheduler? _editSaver;
  String? _lastSavedSnapshot;
  TextEditingController? _editTitleController;
  final FocusNode _editTitleFocus = FocusNode();
  final ImagePicker _editImagePicker = ImagePicker();
  RichNoteController? _editRichController;
  List<String> _editTags = [];
  List<String> _editAvailableTags = [];
  List<AssetData> _editHeaderAssets = const [];
  List<AssetData> _preservedHeaderAssets = const [];

  bool get _editSaving => _editSaver?.isSaving ?? false;
  bool get _editDirty => _editSaver?.isDirty ?? false;
  bool get _editSavedOnce => _editSaver?.hasSaved ?? false;

  @override
  void initState() {
    super.initState();
    _colorRouter = ColorRouter();
    _colorRouter.registerCardDetailForeground(widget.cardId);
    _fetchDetail();
    _loadUserInfo();
    _setupEventBus();
  }

  void _setupEventBus() {
    EventBusService.instance.addHandler(
      EventBusMessageType.cardDetailUpdated,
      _handleCardDetailUpdated,
    );
    EventBusService.instance.addHandler(
      EventBusMessageType.cardUpdated,
      _handleCardUpdated,
    );
  }

  void _handleCardDetailUpdated(EventBusMessage message) {
    if (message is CardDetailUpdatedMessage &&
        message.cardId == widget.cardId &&
        !_isEditing &&
        mounted) {
      _fetchDetail();
    }
  }

  void _handleCardUpdated(EventBusMessage message) {
    if (message is CardUpdatedMessage &&
        message.id == widget.cardId &&
        !_isEditing &&
        !_editSelfSaving &&
        mounted) {
      _fetchDetail();
    }
  }

  Future<void> _loadUserInfo() async {
    final name = await UserStorage.getUserId();
    final avatar = await _colorRouter.getUserAvatar();
    final settings = await _colorRouter.getCommentSettings();
    if (mounted) {
      setState(() {
        _userName = name ?? UserStorage.l10n.commentAuthorUser;
        _userAvatar = avatar;
        _showInsightText = settings.showInsightText;
      });
    }
  }

  void _resolveFirstImageAspectRatio(CardDetailModel detail) {
    if (_firstImageAspectRatio != null) return;
    final imageAssets = detail.assets.where((a) => a.isImage).toList();
    if (imageAssets.isEmpty) return;

    final dims = LocalImage.extractDimensionsFromUrl(imageAssets.first.url);
    if (dims != null && dims.width > 0 && dims.height > 0) {
      setState(() {
        _firstImageAspectRatio = dims.width / dims.height;
      });
    }
  }

  @override
  void dispose() {
    _editSaver?.dispose();
    _editTitleController?.dispose();
    _editRichController?.dispose();
    _editTitleFocus.dispose();
    _colorRouter.unregisterCardDetailForeground(widget.cardId);
    EventBusService.instance.removeHandler(
      EventBusMessageType.cardDetailUpdated,
      _handleCardDetailUpdated,
    );
    EventBusService.instance.removeHandler(
      EventBusMessageType.cardUpdated,
      _handleCardUpdated,
    );
    super.dispose();
  }

  Future<void> _fetchDetail({bool silent = false}) async {
    if (_detail == null && !silent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final detail = await _colorRouter.fetchCardDetail(widget.cardId);
      if (!mounted) return;
      if (_isEditing) return;
      setState(() {
        _detail = detail;
      });
      _resolveFirstImageAspectRatio(detail);
      _maybeAutoStartEditing();

      // Dismiss any pending card-detail notification for this card.
      _colorRouter.dismissCardDetailOnViewed(widget.cardId);
    } catch (e) {
      if (!mounted || silent) return;
      setState(() {
        _errorMessage = UserStorage.l10n.loadDetailFailedRetryShort;
      });
      ToastHelper.showError(context, e);
    } finally {
      if (mounted && !silent) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _fileNameFromAssetUrl(String url) {
    if (url.startsWith('fs://')) {
      return p.basename(url.substring(5));
    }
    try {
      final uri = Uri.parse(url);
      if (uri.pathSegments.isNotEmpty) {
        return Uri.decodeComponent(uri.pathSegments.last);
      }
    } catch (_) {
      // Fall through to basename.
    }
    return p.basename(url);
  }

  String _editSnapshotKey({
    required String title,
    required String content,
    required String richJson,
    required List<String> tags,
  }) {
    return jsonEncode(<String, dynamic>{
      'title': title,
      'content': content,
      'rich': richJson,
      'tags': tags,
    });
  }

  void _maybeAutoStartEditing() {
    if (!widget.autoStartEditing || _autoEditHandled || _isEditing) return;
    _autoEditHandled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isEditing && _detail != null) {
        _startEditing();
      }
    });
  }

  /// Enter inline editing in place: the page keeps the reader layout and only
  /// swaps the title, body and tags into editable controls.
  Future<void> _startEditing() async {
    final detail = _detail;
    if (detail == null) return;
    if (detail.status != 'completed') {
      ToastHelper.showInfo(context, UserStorage.l10n.cardStillProcessing);
      return;
    }

    // Available tags come from the same tag file the timeline filter uses.
    final userId = await UserStorage.getUserId();
    final tagDefs = userId == null
        ? <Map<String, dynamic>>[]
        : await FileSystemService.instance.readTagsFile(userId);
    final available = normalizeTagList([
      ...tagDefs.map((e) => e['name']),
      ...detail.tags,
    ]);
    if (!mounted) return;

    _editTitleController?.dispose();
    _editRichController?.dispose();
    _editTitleController = TextEditingController(text: detail.title);
    final rich = RichNoteController.fromMarkdown(
      initialMarkdown: detail.rawContent,
    );
    if (detail.richContent != null && detail.richContent!.trim().isNotEmpty) {
      rich.restoreRichJson(detail.richContent!, preserveSelection: false);
    }
    // Any edit entry on an hourly check-in card starts a new entry: one blank
    // line, then the current time with the caret right after it (kept above a
    // trailing standalone tag). The baseline snapshot below is taken after
    // this prompt, so the untouched prompt never marks the card dirty.
    final hourlyStats = isHourlyStatsCard(
      tags: detail.tags,
      content: '${detail.rawContent}\n${rich.editableText}',
    );
    if (hourlyStats) {
      rich.appendPrompt(
        hourlyStatsTimePrefix(DateTime.now()),
        shouldKeepLastLine: isStandaloneHourlyStatsTagLine,
      );
    }
    _focusEditBodyOnEnter = hourlyStats;
    // Media embedded in the rich document stays editable in the body. Assets
    // that only live in the header gallery are kept as-is on save, so the edit
    // view matches the reader view without duplicating images.
    final embeddedNames =
        rich.media.map((m) => _fileNameFromAssetUrl(m.path)).toSet();
    final headerAssets = detail.assets
        .where((a) => a.type == 'image' || a.type == 'video')
        .toList(growable: false);
    final preserved = headerAssets.where((a) {
      final name = _fileNameFromAssetUrl(a.url);
      return name.isNotEmpty && !embeddedNames.contains(name);
    }).toList(growable: false);

    _editRichController = rich;
    _editTags = hourlyStats
        ? normalizeTagList([...detail.tags, hourlyStatsTagName])
        : normalizeTagList(detail.tags);
    _editAvailableTags = available;
    _editHeaderAssets = List<AssetData>.of(detail.assets);
    _preservedHeaderAssets = preserved;
    _lastSavedSnapshot = _editSnapshotKey(
      title: detail.title,
      content: rich.markdownWithoutMedia,
      richJson: rich.richJson,
      tags: _editTags,
    );
    _editSaver?.dispose();
    _editSaver = AutoSaveScheduler(
      debounce: AppDurations.ms500,
      onSave: _performCardSave,
      onChanged: () {
        if (mounted && _isEditing) setState(() {});
      },
    );
    setState(() {
      _isEditing = true;
      _editExiting = false;
      _editTitleError = null;
      _editSaveError = null;
    });
  }

  void _markEditDirty({bool immediate = false}) {
    if (!_isEditing) return;
    _editSaver?.markDirty(immediate: immediate);
  }

  /// Persists the latest edit snapshot. Returns `true` when the snapshot is
  /// saved, or when there is nothing new to write.
  Future<bool> _performCardSave() async {
    final titleCtrl = _editTitleController;
    final rich = _editRichController;
    if (!_isEditing || titleCtrl == null || rich == null) return false;
    final l10n = UserStorage.l10n;
    final title = titleCtrl.text.trim();
    final content = rich.markdownWithoutMedia;
    final richJson = rich.richJson;
    final tags = normalizeTagList(_editTags);
    if (title.isEmpty) {
      if (mounted) {
        setState(() {
          _editTitleError = l10n.cardEditTitleEmpty;
        });
      }
      return false;
    }
    final snapshot = _editSnapshotKey(
      title: title,
      content: content,
      richJson: richJson,
      tags: tags,
    );
    if (snapshot == _lastSavedSnapshot) {
      if (mounted && (_editSaveError != null || _editTitleError != null)) {
        setState(() {
          _editSaveError = null;
          _editTitleError = null;
        });
      }
      return true;
    }
    final userId = await UserStorage.getUserId();
    if (!mounted) return false;
    if (userId == null) {
      setState(() => _editSaveError = l10n.cardEditSaveFailed);
      return false;
    }
    if (tags.isNotEmpty) {
      await ensureUserTagsExist(userId, tags);
      if (!mounted) return false;
    }
    final oldAssetFiles = (_detail?.assets ?? const <AssetData>[])
        .where((asset) => asset.type == 'image' || asset.type == 'video')
        .map((asset) => _fileNameFromAssetUrl(asset.url))
        .where((name) => name.isNotEmpty)
        .toSet();
    if (mounted) {
      setState(() {
        _editTitleError = null;
        _editSaveError = null;
      });
    }

    final createdFileNames = <String>[];
    final replacements = <String, String>{};
    try {
      final fs = FileSystemService.instance;
      final refs = <String>[];
      final updatedAssets = <AssetData>[];
      final savedFileNames = <String>{};
      final mediaItems = rich.media.toList(growable: false);
      for (final item in mediaItems) {
        final path = item.path;
        if (path.startsWith('fs://')) {
          final fileName = path.substring(5);
          if (fileName.isEmpty) continue;
          refs.add('fs://$fileName');
          savedFileNames.add(fileName);
          updatedAssets.add(
            AssetData(
              type: item.isVideo ? 'video' : 'image',
              url: await FileSystemService.convertFsToLocalHttp(
                'fs://$fileName',
                userId,
              ),
            ),
          );
        } else if (path.startsWith('http://') || path.startsWith('https://')) {
          updatedAssets.add(
            AssetData(type: item.isVideo ? 'video' : 'image', url: path),
          );
          final name = _fileNameFromAssetUrl(path);
          if (name.isNotEmpty) savedFileNames.add(name);
        } else {
          final (fileName, _) = await fs.saveAssetFromFile(
            userId: userId,
            sourcePath: path,
            assetType: item.isVideo ? 'video' : 'img',
          );
          createdFileNames.add(fileName);
          replacements[path] = 'fs://$fileName';
          refs.add('fs://$fileName');
          savedFileNames.add(fileName);
          updatedAssets.add(
            AssetData(
              type: item.isVideo ? 'video' : 'image',
              url: await FileSystemService.convertFsToLocalHttp(
                'fs://$fileName',
                userId,
              ),
            ),
          );
        }
      }
      for (final asset in _preservedHeaderAssets) {
        final fileName = _fileNameFromAssetUrl(asset.url);
        if (fileName.isEmpty || savedFileNames.contains(fileName)) continue;
        refs.add('fs://$fileName');
        savedFileNames.add(fileName);
        updatedAssets.add(AssetData(type: asset.type, url: asset.url));
      }

      final rewrittenRich = _rewriteRichPaths(richJson, replacements);
      _editSelfSaving = true;
      String? error;
      try {
        error = await _colorRouter.updateCardContent(
          widget.cardId,
          title: title,
          fact: content,
          tags: tags,
          assets: refs,
          richContent: rewrittenRich,
        );
      } finally {
        _editSelfSaving = false;
      }
      if (error != null) {
        for (final fileName in createdFileNames) {
          await fs.deleteUnreferencedAsset(userId: userId, fileName: fileName);
        }
        if (!mounted) return false;
        setState(() {
          _editSaveError = error;
        });
        return false;
      }

      if (!mounted) return true;
      final currentRich = _editRichController?.richJson ?? richJson;
      final unchangedDuringSave =
          identical(_editRichController, rich) && currentRich == richJson;
      if (unchangedDuringSave && rewrittenRich != richJson) {
        rich.restoreRichJson(rewrittenRich);
      }
      _lastSavedSnapshot = _editSnapshotKey(
        title: title,
        content: content,
        richJson: unchangedDuringSave ? rewrittenRich : richJson,
        tags: tags,
      );
      setState(() {
        _editSaveError = null;
        _detail = _detail?.copyWith(
          title: title,
          rawContent: content,
          richContent: rewrittenRich,
          tags: tags,
          assets: updatedAssets,
        );
      });

      for (final oldFile in oldAssetFiles) {
        if (!savedFileNames.contains(oldFile)) {
          await fs.deleteUnreferencedAsset(userId: userId, fileName: oldFile);
        }
      }
      return true;
    } catch (e) {
      final fs = FileSystemService.instance;
      for (final fileName in createdFileNames) {
        await fs.deleteUnreferencedAsset(userId: userId, fileName: fileName);
      }
      if (mounted) {
        setState(() {
          _editSaveError = l10n.cardEditSaveFailed;
        });
      }
      return false;
    }
  }

  String _rewriteRichPaths(String richJson, Map<String, String> replacements) {
    if (replacements.isEmpty) return richJson;
    try {
      final decoded = jsonDecode(richJson);
      dynamic replace(dynamic value) {
        if (value is String) return replacements[value] ?? value;
        if (value is List) return value.map(replace).toList();
        if (value is Map) {
          return value.map(
            (key, item) => MapEntry(key, replace(item)),
          );
        }
        return value;
      }

      return jsonEncode(replace(decoded));
    } catch (_) {
      return richJson;
    }
  }

  void _mergeInlineHashtags() {
    if (!_isEditing) return;
    final rich = _editRichController;
    if (rich == null) return;
    final inlineTags = extractHashtagsFromText(rich.editableText);
    if (inlineTags.isEmpty) return;
    final merged = normalizeTagList([..._editTags, ...inlineTags]);
    if (merged.join('\u0000') == normalizeTagList(_editTags).join('\u0000')) {
      return;
    }
    setState(() {
      _editTags = merged;
    });
    _editSaver?.markDirty(immediate: true);
  }

  /// Flushes pending saves and returns to reading mode in place. Stays in edit
  /// mode when validation or persistence fails.
  Future<void> _finishEditing() async {
    if (!_isEditing || _editExiting) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final saver = _editSaver;
    if (saver == null) {
      _exitEditMode();
      return;
    }
    _mergeInlineHashtags();
    setState(() => _editExiting = true);
    final ok = await saver.flush();
    if (!mounted) return;
    if (!ok) {
      setState(() => _editExiting = false);
      ToastHelper.showError(
        context,
        _editTitleError ?? UserStorage.l10n.cardEditSaveFailed,
      );
      return;
    }
    _exitEditMode();
  }

  void _exitEditMode() {
    final saver = _editSaver;
    _editSaver = null;
    saver?.dispose();
    final titleCtrl = _editTitleController;
    final richCtrl = _editRichController;
    _editTitleController = null;
    _editRichController = null;
    setState(() {
      _isEditing = false;
      _editExiting = false;
      _focusEditBodyOnEnter = false;
      _editTitleError = null;
      _editSaveError = null;
      _editTags = [];
      _editAvailableTags = [];
      _editHeaderAssets = const [];
      _preservedHeaderAssets = const [];
      _lastSavedSnapshot = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      titleCtrl?.dispose();
      richCtrl?.dispose();
    });
    // The saved detail is already on screen; refresh quietly so derived configs
    // (e.g. share previews) match the file without blocking the transition.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fetchDetail(silent: true);
    });
  }

  Future<void> _handleEditBack() async {
    if (!_isEditing) {
      Navigator.pop(context);
      return;
    }
    if (_editExiting) return;
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      FocusManager.instance.primaryFocus?.unfocus();
      return;
    }
    await _finishEditing();
  }

  void _handleSystemBack(bool didPop, Object? result) {
    if (didPop || !_isEditing) return;
    _handleEditBack();
  }

  Future<_EditMediaSource?> _chooseEditMediaSource() {
    final l10n = UserStorage.l10n;
    return showAppSheet<_EditMediaSource>(
      context: context,
      isScrollControlled: false,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: Text(l10n.quickNoteCamera),
                  onTap: () =>
                      Navigator.pop(sheetContext, _EditMediaSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: Text(l10n.quickNoteGallery),
                  onTap: () =>
                      Navigator.pop(sheetContext, _EditMediaSource.gallery),
                ),
                ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(l10n.quickNoteFile),
                  onTap: () =>
                      Navigator.pop(sheetContext, _EditMediaSource.file),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<List<XFile>> _pickEditMediaFiles(
    String type,
    _EditMediaSource source,
  ) async {
    final isImage = type == 'image';
    final extensions = isImage
        ? const ['jpg', 'jpeg', 'png', 'gif', 'webp', 'heic', 'heif']
        : const ['mp4', 'mov', 'm4v', 'webm', 'mkv', '3gp', 'avi'];
    switch (source) {
      case _EditMediaSource.camera:
        if (isImage) {
          final picked = await _editImagePicker.pickImage(
            source: ImageSource.camera,
          );
          return picked == null ? const [] : [XFile(picked.path)];
        }
        final picked = await _editImagePicker.pickVideo(
          source: ImageSource.camera,
          maxDuration: AppDurations.sec60,
        );
        return picked == null ? const [] : [XFile(picked.path)];
      case _EditMediaSource.gallery:
        if (isImage) {
          final picked = await _editImagePicker.pickMultiImage();
          return picked;
        }
        final picked = await _editImagePicker.pickVideo(
          source: ImageSource.gallery,
        );
        return picked == null ? const [] : [XFile(picked.path)];
      case _EditMediaSource.file:
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: extensions,
          allowMultiple: true,
        );
        if (result == null) return const [];
        return result.files
            .where((file) => file.path != null)
            .map((file) => XFile(file.path!))
            .toList();
    }
  }

  Future<void> _addEditMedia(String type) async {
    if (!_isEditing || _editRichController == null) return;
    final l10n = UserStorage.l10n;
    final source = await _chooseEditMediaSource();
    if (source == null || !mounted) return;
    final files = await _pickEditMediaFiles(type, source);
    if (files.isEmpty || !mounted) return;
    final maxMedia = 9;
    final remaining = maxMedia - _editRichController!.media.length;
    if (remaining <= 0) {
      ToastHelper.showInfo(context, l10n.quickNoteMediaLimit(maxMedia));
      return;
    }
    var added = 0;
    for (final file in files) {
      if (added >= remaining) break;
      if (type == 'video') {
        final length = await localFileLength(file.path);
        if (length > 100 * 1024 * 1024) {
          if (mounted) {
            ToastHelper.showError(context, l10n.quickNoteVideoTooLarge);
          }
          continue;
        }
      }
      _editRichController!.insertMedia(file.path, video: type == 'video');
      added++;
    }
    if (added == 0) return;
    if (files.length > remaining) {
      ToastHelper.showInfo(context, l10n.quickNoteMediaLimit(maxMedia));
    }
    setState(() {});
    _markEditDirty(immediate: true);
  }

  Future<void> _openTagPicker() async {
    if (!_isEditing) return;
    final result = await showDialog<List<String>>(
      context: context,
      builder: (_) => _CardTagPickerDialog(
        selected: List<String>.of(_editTags),
        available: _editAvailableTags,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _editTags = normalizeTagList(result);
    });
    _markEditDirty(immediate: true);
  }

  void _removeEditTag(String tag) {
    if (!_isEditing) return;
    setState(() {
      _editTags = _editTags.where((t) => t != tag).toList();
    });
    _markEditDirty(immediate: true);
  }

  void _showChatDialog() {
    if (_detail == null) return;

    openSuperAgentDialog(
      context,
      sceneId: _detail!.id,
      initialRefs: [
        {
          'title': _detail!.title,
          'content': _buildCardReferenceContent(_detail!),
          'type': 'timeline_card',
        },
      ],
    );
  }

  String _buildCardReferenceContent(CardDetailModel detail) {
    final buffer = StringBuffer()
      ..writeln('Reference Type: timeline_card')
      ..writeln('Target Card ID: ${detail.id}')
      ..writeln(
          'Record Local Time: ${formatLocalDateTimeWithZone(detail.timestamp)}')
      ..writeln('Title: ${detail.title}')
      ..writeln('Status: ${detail.status}');

    if (detail.tags.isNotEmpty) {
      buffer.writeln('Tags: ${detail.tags.join(', ')}');
    }
    if (shouldShowCardAddress(detail.address)) {
      buffer.writeln('Location: ${detail.address}');
    }
    if (detail.rawContent.isNotEmpty) {
      buffer.writeln('Record Content:\n${detail.rawContent}');
    }
    if (detail.assets.isNotEmpty) {
      buffer.writeln('Assets:');
      for (final asset in detail.assets) {
        buffer.writeln(
          '- ${asset.type}: ${formatAssetReferenceForAgent(asset)}',
        );
      }
    }
    if (detail.insight.text.isNotEmpty) {
      buffer.writeln('Existing AI Insight:\n${detail.insight.text}');
    }
    if (detail.insight.comments.isNotEmpty) {
      buffer.writeln('Comments:');
      for (final comment in detail.insight.comments) {
        final authorName = comment.isAi
            ? (comment.character?.name ?? UserStorage.l10n.commentAuthorAi)
            : (comment.character?.name ?? UserStorage.l10n.commentAuthorUser);
        final time = formatLocalDateTimeWithZone(
          DateTime.fromMillisecondsSinceEpoch(comment.timestamp * 1000),
        );
        buffer.writeln('- [$time] $authorName: ${comment.content}');
      }
    }

    return buffer.toString();
  }

  void _openCalendar() {
    if (_detail == null) return;
    final initialDate = _detail!.timestamp;
    final vm = CalendarViewModel(
      router: context.read<ColorRouter>(),
      initialDate: initialDate,
    );
    vm.fetchMonthData(DateTime(initialDate.year, initialDate.month));
    context.push(AppRoutes.calendar, extra: initialDate);
  }

  Future<void> _editTime() async {
    if (_detail == null) return;

    final initialDate = _detail!.timestamp;
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: now.add(const Duration(days: 365)),
    );

    if (date == null) return;
    if (!mounted) return;

    final pickedTime = await showAppTimePicker(
      context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );
    if (pickedTime == null) return;
    if (!mounted) return;

    final newDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    // Optimistic Update
    final oldDetail = _detail;
    setState(() {
      _detail = _detail!.copyWith(timestamp: newDateTime);
    });

    try {
      // API call
      // Server expects unix timestamp in seconds
      final timestamp = newDateTime.millisecondsSinceEpoch ~/ 1000;
      await _colorRouter.updateCardTime(widget.cardId, timestamp);
      if (!mounted) return;
      ToastHelper.showSuccess(context, UserStorage.l10n.timeUpdated);
    } catch (e) {
      if (!mounted) return;
      // Revert
      setState(() {
        _detail = oldDetail;
      });
      ToastHelper.showError(
        context,
        UserStorage.l10n.updateFailed(e.toString()),
      );
    }
  }

  Future<void> _editLocation() async {
    if (_detail == null) return;

    final result = await Navigator.push<LocationPickerResult>(
      context,
      MaterialPageRoute(
        builder: (context) => LocationPickerPage(
          initialName: _detail!.address,
          initialPoint: (_detail!.lat != null && _detail!.lng != null)
              ? LatLng(_detail!.lat!, _detail!.lng!)
              : null,
        ),
      ),
    );

    if (result != null) {
      // Optimistic Update
      final oldDetail = _detail;
      setState(() {
        _detail = _detail!.copyWith(
          address: result.name ?? result.address,
          lat: result.point.latitude,
          lng: result.point.longitude,
        );
      });

      try {
        await _colorRouter.updateCardLocation(
          widget.cardId,
          result.point.latitude,
          result.point.longitude,
          result.name ?? result.address ?? '',
        );
        if (!mounted) return;
        ToastHelper.showSuccess(context, UserStorage.l10n.locationUpdated);
      } catch (e) {
        if (!mounted) return;
        // Revert
        setState(() {
          _detail = oldDetail;
        });
        ToastHelper.showError(
          context,
          UserStorage.l10n.updateFailed(e.toString()),
        );
      }
    }
  }

  Future<void> _deleteCard() async {
    if (_detail == null) return;

    // show confirmation dialog
    final confirmed = await showAppConfirmDialog(
      context,
      title: UserStorage.l10n.confirmDelete,
      message: UserStorage.l10n.confirmDeleteCardMessage,
      confirmLabel: UserStorage.l10n.delete,
      cancelLabel: UserStorage.l10n.cancel,
      destructive: true,
    );
    if (confirmed != true) return;

    try {
      // call delete API
      await _colorRouter.deleteCard(widget.cardId);

      if (mounted) {
        ToastHelper.showSuccess(context, UserStorage.l10n.deleteSuccess);
        // go back
        Navigator.of(context).pop(true); // true = deleted, refresh timeline
      }
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(
          context,
          UserStorage.l10n.deleteFailed(e.toString()),
        );
      }
    }
  }

  int _currentAssetIndex = 0;

  void _showFullScreenGallery() {
    if (_detail == null || _detail!.assets.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _FullScreenGallery(
          assets: _detail!.assets,
          initialIndex: _currentAssetIndex,
        ),
      ),
    );
  }

  Future<void> _shareCard() async {
    if (_detail == null) return;
    ToastHelper.showInfo(context, UserStorage.l10n.processingEllipsis);

    List<UiConfig> displayConfigs;
    if (_detail!.uiConfigs.isNotEmpty) {
      displayConfigs = _detail!.uiConfigs;
    } else {
      final audioAssets = _detail!.assets.where((a) => a.isAudio).toList();
      displayConfigs = [
        UiConfig(
          templateId: 'classic_card',
          data: <String, dynamic>{
            'content': _detail!.rawContent,
            'images': _detail!.assets
                .where((a) => a.isImage)
                .map((a) => a.url)
                .toList(),
            'audioUrl': audioAssets.isNotEmpty ? audioAssets.first.url : null,
            'tags': _detail!.tags,
          },
        ),
      ];
    }

    final shareWidget = Container(
      width: 400,
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s16, AppSpacing.s24, AppSpacing.s16, AppSpacing.s16),
      color: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Timestamp Header mimicking list view
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8, bottom: 12),
            child: Row(
              children: [
                Text(
                  DateFormat('MM/dd HH:mm').format(_detail!.timestamp),
                  style: AppTextStyles.size10.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textTertiary,
                      letterSpacing: 1.5),
                ),
                const SizedBox(width: AppSpacing.s16),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (shouldShowCardAddress(_detail!.address)) ...[
                        Icon(
                          Icons.location_on_outlined,
                          size: AppControlSizes.s14,
                          color: AppColors.textTertiary,
                        ),
                        const SizedBox(width: AppSpacing.s4),
                        Flexible(
                          child: Text(
                            _detail!.address.toUpperCase(),
                            style: AppTextStyles.size12.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textTertiary,
                                letterSpacing: 0.5),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Card content scaled to fit
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: AppSpacing.s390,
                child: Column(
                  children: displayConfigs.map((config) {
                    return NativeCardFactory.build(
                      templateId: config.templateId,
                      data: config.data,
                      title: _detail!.title,
                      status: 'completed',
                      tags: _detail!.tags,
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    // Build detail-style widget (long image with full content, images, comments)
    final detailWidget = _buildShareDetailWidget(_detail!);

    await ShareService.shareWidgetAsPoster(
      context,
      shareWidget,
      detailContent: detailWidget,
    );
  }

  /// Builds a long-form detail widget for the "detail style" share image.
  /// Mirrors the real detail page layout: images → title → content+tags →
  /// date/location → related memories → comments (insight as first comment).
  Widget _buildShareDetailWidget(CardDetailModel detail) {
    final imageAssets = detail.assets.where((a) => a.isImage).toList();

    return Container(
      width: 400,
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s16, AppSpacing.s24, AppSpacing.s16, AppSpacing.s20),
      color: AppColors.cardBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Images (same as header media)
          if (imageAssets.isNotEmpty) ...[
            for (final asset in imageAssets) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.s20),
                child: LocalImage(
                  url: asset.url,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
            ],
          ],

          const SizedBox(height: AppSpacing.s4),

          // 2. Title (same style as detail page)
          if (detail.title.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s12),
              child: Text(
                detail.title,
                style: AppTextStyles.size24.copyWith(
                    fontFamily: 'PingFang SC',
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.375,
                    letterSpacing: -0.45),
              ),
            ),

          // 3. Content with inline tags (same as detail page)
          if (detail.rawContent.isNotEmpty || detail.tags.isNotEmpty)
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: detail.rawContent,
                    style: AppTextStyles.size16
                        .copyWith(color: AppColors.textPrimary, height: 1.6),
                  ),
                  if (detail.rawContent.isNotEmpty && detail.tags.isNotEmpty)
                    const TextSpan(text: ' '),
                  ...detail.tags.map((tag) {
                    return TextSpan(
                      text: displayTagName(tag),
                      style: AppTextStyles.size16.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w400,
                          height: 1.25,
                          letterSpacing: 0),
                    );
                  }).expand((span) => [span, const TextSpan(text: ' ')]),
                ],
              ),
            ),

          const SizedBox(height: AppSpacing.s16),

          // 4. Date and Location (same as detail page)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                DateFormat('MM-dd').format(detail.timestamp),
                style: AppTextStyles.size13
                    .copyWith(color: AppColors.textTertiary),
              ),
              if (shouldShowCardAddress(detail.address)) ...[
                const SizedBox(width: AppSpacing.s6),
                Text(
                  detail.address,
                  style: AppTextStyles.size13
                      .copyWith(color: AppColors.textTertiary),
                ),
              ],
            ],
          ),

          const SizedBox(height: AppSpacing.s24),
          Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.s16),

          // 5. Related Memories (same as detail page)
          if (detail.insight.relatedCards.isNotEmpty) ...[
            _buildShareRelatedMemories(detail.insight.relatedCards),
            const SizedBox(height: AppSpacing.s24),
          ],

          // 6. Comments — insight as first comment, then other comments
          //    (mirrors _buildCommentsList logic)
          _buildShareCommentsList(detail),
        ],
      ),
    );
  }

  /// Builds the related memories section for the share detail widget.
  /// Compact vertical list for the long image (horizontal carousel doesn't
  /// work well in a static off-screen capture).
  Widget _buildShareRelatedMemories(List<RelatedCard> cards) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header (same as detail page)
        Row(
          children: [
            AppSurface(
              width: 4,
              height: 16,
              padding: EdgeInsets.zero,
              color: TimelineTheme.colors.primary,
              radius: BorderRadius.circular(AppRadius.s2),
            ),
            const SizedBox(width: AppSpacing.s8),
            Text(
              UserStorage.l10n.relatedMemories,
              style: AppTextStyles.size15.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                  letterSpacing: -0.15),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        // Render related cards as compact list items
        ...cards.take(5).map((card) {
          final hasImage = card.assets.isNotEmpty && card.assets.first.isImage;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (hasImage) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.s8),
                    child: SizedBox(
                      width: AppSpacing.s44,
                      height: AppSpacing.s44,
                      child: LocalImage(
                        url: card.assets.first.url,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.size14.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        card.date,
                        style: AppTextStyles.size11
                            .copyWith(color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  /// Builds the comments list for the share detail widget.
  /// Insight is rendered as the first "pinned" comment (same as detail page).
  Widget _buildShareCommentsList(CardDetailModel detail) {
    final List<Widget> commentWidgets = [];

    // Insight as first comment (same as _buildCommentsList)
    if (_showInsightText && detail.insight.character != null) {
      commentWidgets.add(
        _buildShareSingleComment(
          characterId: detail.insight.characterId,
          avatar: detail.insight.character!.avatar,
          name: detail.insight.character!.name,
          content: detail.insight.text,
          time: DateFormat('MM-dd').format(detail.timestamp),
          isAuthor: true,
        ),
      );
    }

    // Other comments
    for (var comment in detail.insight.comments) {
      final isUser = !comment.isAi;
      final displayUserName =
          _userName.isNotEmpty ? _userName : UserStorage.l10n.commentAuthorUser;
      final commentName = isUser
          ? displayUserName
          : (comment.character?.name ?? UserStorage.l10n.commentAuthorAi);
      commentWidgets.add(
        _buildShareSingleComment(
          characterId: isUser ? 'user' : comment.character?.id,
          avatar: isUser ? _userAvatar : comment.character?.avatar,
          name: commentName,
          content: comment.content,
          time: DateFormat('MM-dd').format(
            DateTime.fromMillisecondsSinceEpoch(comment.timestamp * 1000),
          ),
          isAi: comment.isAi,
          replyToName: comment.replyToName,
        ),
      );
    }

    return Column(
      children: commentWidgets
          .map(
            (w) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s24),
                child: w),
          )
          .toList(),
    );
  }

  /// Builds a single comment for the share detail widget.
  /// Static version of _buildSingleComment (no tap handlers, no navigation).
  Widget _buildShareSingleComment({
    String? characterId,
    String? avatar,
    required String name,
    required String content,
    required String time,
    bool isAuthor = false,
    bool isAi = false,
    String? replyToName,
  }) {
    // Avatar logic — same as _buildSingleComment
    Widget avatarWidget;
    final isColorSystem = (characterId == null || characterId == '0') && !isAi;
    final isUserComment = characterId == 'user';

    if (isUserComment) {
      avatarWidget = CharacterAvatar(
        avatar: avatar,
        name: name,
        size: 36,
        backgroundColor: AppColors.iconBgLight,
      );
    } else if (isColorSystem || (characterId == null || characterId == '0')) {
      avatarWidget = CircleAvatar(
        radius: 18,
        backgroundColor: AppColors.cardBackground,
        child: ClipOval(
          child: Image.asset(
            'assets/icon.png',
            width: 36,
            height: 36,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else {
      avatarWidget = CharacterAvatar(
        avatar: avatar,
        name: name,
        size: 36,
        backgroundColor: AppColors.iconBgLight,
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        avatarWidget,
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name row with optional reply chain indicator
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 0,
                children: [
                  Text(name, style: AppTextStyles.commentName),
                  if (replyToName != null) ...[
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
                      child: Icon(
                        Icons.subdirectory_arrow_right_rounded,
                        size: AppControlSizes.s14,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    Text(
                      replyToName,
                      style: AppTextStyles.commentName.copyWith(
                        color: AppColors.primary,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              // Use plain Text for share (MarkdownBody may not render well offscreen)
              Text(content, style: AppTextStyles.commentContent),
              const SizedBox(height: AppSpacing.s6),
              Text(time, style: AppTextStyles.commentDate),
            ],
          ),
        ),
      ],
    );
  }

  void _showInputModal(String cardId) {
    final replyId = _replyToCommentId;
    final replyName = _replyToCommentName;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.s16),
          color: AppColors.cardBackground,
          child: _CommentInputWidget(
            cardId: cardId,
            replyToId: replyId,
            replyToName: replyName,
            onCommentPosted: () {
              Navigator.pop(context);
              _fetchDetail();
            },
            autofocus: true,
          ),
        ),
      ),
    ).whenComplete(() {
      // Clear reply state when modal is dismissed
      if (mounted) {
        setState(() {
          _replyToCommentId = null;
          _replyToCommentName = null;
        });
      }
    });
  }

  Widget _buildTopBar(BuildContext context) {
    return Container(
      color: AppColors.cardBackground,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s12, vertical: AppSpacing.s8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                key: const ValueKey('card_detail_back'),
                onTap:
                    _isEditing ? _handleEditBack : () => Navigator.pop(context),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadowCard,
                        blurRadius: 9,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      Icons.chevron_left,
                      size: AppControlSizes.s22,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
              ),
              if (_isEditing)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildEditStatus(),
                    TextButton(
                      key: const ValueKey('card_detail_edit_done'),
                      onPressed: _editExiting ? null : _finishEditing,
                      child: Text(
                        UserStorage.l10n.cardEditDone,
                        style: AppTextStyles.weightSemiBold,
                      ),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    GestureDetector(
                      key: const ValueKey('card_detail_edit_button'),
                      onTap:
                          _detail?.status == 'completed' ? _startEditing : null,
                      child: SizedBox(
                        width: AppSpacing.s36,
                        height: AppSpacing.s36,
                        child: Center(
                          child: Icon(
                            Icons.edit_outlined,
                            size: AppControlSizes.s22,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s4),
                    GestureDetector(
                      onTap: _shareCard,
                      child: SvgPicture.asset(
                        'assets/icons/btn_share.svg',
                        width: 36,
                        height: 36,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s4),
                    GestureDetector(
                      onTap: _showChatDialog,
                      child: SizedBox(
                        width: AppSpacing.s36,
                        height: AppSpacing.s36,
                        child: Center(
                          child: SvgPicture.asset(
                            'assets/icons/chat_add.svg',
                            width: 22,
                            height: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s4),
                    GestureDetector(
                      onTap: _deleteCard,
                      child: SvgPicture.asset(
                        'assets/icons/btn_delete.svg',
                        width: 36,
                        height: 36,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditStatus() {
    final l10n = UserStorage.l10n;
    if (_editSaving) {
      return Padding(
        padding: const EdgeInsets.only(right: AppSpacing.s6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: AppSpacing.s14,
              height: AppSpacing.s14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: AppSpacing.s6),
            Text(
              l10n.cardEditSaving,
              style:
                  AppTextStyles.size12.copyWith(color: AppColors.textTertiary),
            ),
          ],
        ),
      );
    }
    if (_editTitleError != null || _editSaveError != null) {
      return Padding(
        padding: const EdgeInsets.only(right: AppSpacing.s6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.s160),
          child: Text(
            _editTitleError ?? l10n.cardEditSaveFailed,
            key: const ValueKey('card_detail_edit_error'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.size12.copyWith(color: AppColors.danger),
          ),
        ),
      );
    }
    if (_editDirty) {
      return Padding(
        padding: const EdgeInsets.only(right: AppSpacing.s6),
        child: Text(
          l10n.cardEditSaving,
          style: AppTextStyles.size12.copyWith(color: AppColors.textTertiary),
        ),
      );
    }
    if (_editSavedOnce) {
      return Padding(
        padding: const EdgeInsets.only(right: AppSpacing.s6),
        child: Text(
          l10n.cardEditSaved,
          key: const ValueKey('card_detail_edit_saved'),
          style: AppTextStyles.size12.copyWith(color: AppColors.success),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildTitle(CardDetailModel detail) {
    if (detail.title.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
      child: SelectionArea(
        child: Text(
          detail.title,
          style: AppTextStyles.size24.copyWith(
              fontFamily: 'PingFang SC',
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.375, // 33/24
              letterSpacing: -0.45),
        ),
      ),
    );
  }

  Widget _buildEditTitleField() {
    final l10n = UserStorage.l10n;
    final titleStyle = AppTextStyles.size24.copyWith(
      fontFamily: 'PingFang SC',
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
      height: 1.375, // 33/24
      letterSpacing: -0.45,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
      child: TextField(
        key: const ValueKey('card_detail_edit_title'),
        controller: _editTitleController,
        focusNode: _editTitleFocus,
        maxLines: null,
        textInputAction: TextInputAction.next,
        style: titleStyle,
        decoration: InputDecoration(
          filled: false,
          hintText: l10n.cardEditTitleHint,
          hintStyle: titleStyle.copyWith(color: AppColors.textTertiary),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: (_) {
          if (_editTitleError != null) {
            setState(() => _editTitleError = null);
          }
          _markEditDirty();
        },
      ),
    );
  }

  Widget _buildEditBodySection() {
    final l10n = UserStorage.l10n;
    final rich = _editRichController;
    if (rich == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichNoteEditor(
          key: const ValueKey('card_detail_edit_editor'),
          controller: rich,
          hintText: l10n.cardEditContentHint,
          autofocus: _focusEditBodyOnEnter,
          minHeight: 0,
          textStyle: AppTextStyles.size16.copyWith(
            color: AppColors.textPrimary,
            height: 1.6,
          ),
          showToolbar: false,
          onChanged: (_) => _markEditDirty(),
          onRemoveMedia: (_) => _markEditDirty(immediate: true),
        ),
        if (_editSaveError != null) ...[
          const SizedBox(height: AppSpacing.s10),
          Text(
            _editSaveError!,
            style: AppTextStyles.size12.copyWith(color: AppColors.danger),
          ),
        ],
        _buildEditTagsSection(),
      ],
    );
  }

  Widget _buildEditTagsSection() {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s8),
      child: Wrap(
        spacing: AppSpacing.s6,
        runSpacing: AppSpacing.s6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final tag in _editTags) _buildEditTagPill(tag),
          _buildAddTagButton(),
        ],
      ),
    );
  }

  Widget _buildEditTagPill(String tag) {
    return AppSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      color: AppColors.iconBgLight,
      radius: AppRadius.pillAll,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            displayTagName(tag),
            style: AppTextStyles.size14.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: AppSpacing.s4),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _removeEditTag(tag),
            child: Icon(
              Icons.close,
              size: AppControlSizes.s14,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddTagButton() {
    final l10n = UserStorage.l10n;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _openTagPicker,
      child: AppSurface(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s4,
        ),
        color: AppColors.background,
        radius: AppRadius.pillAll,
        border: Border.all(color: AppColors.border),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add,
              size: AppControlSizes.s14,
              color: AppColors.primary,
            ),
            const SizedBox(width: AppSpacing.s4),
            Text(
              l10n.cardEditAddTag,
              style: AppTextStyles.size14.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateLocationRow(CardDetailModel detail) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        GestureDetector(
          onTap: _isEditing ? null : _openCalendar,
          onLongPress: _isEditing ? null : _editTime,
          child: Text(
            DateFormat('MM-dd').format(detail.timestamp),
            style: AppTextStyles.size13.copyWith(color: AppColors.textTertiary),
          ),
        ),
        if (shouldShowCardAddress(detail.address)) ...[
          const SizedBox(width: AppSpacing.s6),
          GestureDetector(
            onLongPress: _isEditing ? null : _editLocation,
            child: Text(
              detail.address,
              style:
                  AppTextStyles.size13.copyWith(color: AppColors.textTertiary),
              maxLines: null,
              softWrap: true,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEditBottomDock() {
    final rich = _editRichController;
    if (rich == null) return const SizedBox.shrink();
    return AppSurface(
      padding: EdgeInsets.zero,
      color: AppColors.cardBackground,
      radius: BorderRadius.zero,
      border: Border(top: BorderSide(color: AppColors.border)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s8,
            vertical: AppSpacing.s4,
          ),
          child: RichNoteToolbar(
            key: const ValueKey('card_detail_edit_toolbar'),
            controller: rich,
            onPickImage: () => _addEditMedia('image'),
            onPickVideo: () => _addEditMedia('video'),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(body: Center(child: AgentLogoLoading()));
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: Text(UserStorage.l10n.detail)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_errorMessage!),
              const SizedBox(height: AppSpacing.s16),
              ElevatedButton(
                onPressed: _fetchDetail,
                child: Text(UserStorage.l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    if (_detail == null) {
      return Scaffold(
        body: Center(child: Text(UserStorage.l10n.cardDetailNotFound)),
      );
    }

    final detail = _detail!;
    // Keep the header gallery stable while editing; the saved detail picks up
    // the new asset list once editing ends.
    final headerDetail =
        _isEditing ? detail.copyWith(assets: _editHeaderAssets) : detail;

    return PopScope(
      canPop: !_isEditing,
      onPopInvokedWithResult: _handleSystemBack,
      child: Scaffold(
        backgroundColor: AppColors.cardBackground,
        body: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: Stack(
                children: [
                  CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      // 1. Media Area (Assets or Text-as-Image)
                      SliverToBoxAdapter(
                        child: _buildHeaderMedia(context, headerDetail),
                      ),
                      // 2. Content Area
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: AppSpacing.s16),
                              if (detail.status == 'processing') ...[
                                const CardProcessingBanner(),
                                const SizedBox(height: AppSpacing.s16),
                              ],
                              if (detail.status ==
                                      waitingForNetworkCardStatus ||
                                  detail.status == 'failed') ...[
                                CardHoldBanner(
                                  message: detail.status ==
                                          waitingForNetworkCardStatus
                                      ? UserStorage.l10n.waitingForNetworkStatus
                                      : (detail.failureReason ??
                                          UserStorage.l10n.failedStatus),
                                  onRetry: () async {
                                    await requeueCaptureCard(widget.cardId);
                                    await _fetchDetail();
                                  },
                                ),
                                const SizedBox(height: AppSpacing.s16),
                              ],
                              // Title
                              if (_isEditing)
                                _buildEditTitleField()
                              else
                                _buildTitle(detail),

                              if (_isEditing)
                                _buildEditBodySection()
                              else
                                TimelineCardDetailBodySection(
                                  detail: detail,
                                  onTagTap: (tag) {
                                    Navigator.pop(context, {
                                      'action': 'filter_tag',
                                      'tag': tag,
                                    });
                                  },
                                ),

                              const SizedBox(height: AppSpacing.s16),

                              // Date and Location
                              _buildDateLocationRow(detail),

                              const SizedBox(height: AppSpacing.s24),
                              Divider(
                                height: 1,
                                color: AppColors.border,
                              ),
                              const SizedBox(height: AppSpacing.s16),

                              // Related Records
                              // Related Records Bar Removed

                              // Comments Area
                              // Related Records Trigger (replacing comments count)
                              // AI Related Memories Section
                              if (!_isEditing &&
                                  detail.insight.relatedCards.isNotEmpty) ...[
                                _buildRelatedMemoriesSection(
                                  context,
                                  detail.insight.relatedCards,
                                ),
                                const SizedBox(height: AppSpacing.s24),
                              ],
                              const SizedBox(height: AppSpacing.s16),

                              // Display Comments
                              if (!_isEditing) _buildCommentsList(detail),

                              SizedBox(
                                height: _isEditing
                                    ? AppSpacing.s48
                                    : AppSpacing.s100,
                              ), // Bottom padding
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!_isEditing) _buildBottomBar(detail),
                ],
              ),
            ),
            if (_isEditing) _buildEditBottomDock(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderMedia(BuildContext context, CardDetailModel detail) {
    if (detail.assets.isNotEmpty) {
      final screenHeight = MediaQuery.of(context).size.height;
      final topPadding = MediaQuery.of(context).padding.top;
      final containerWidth = MediaQuery.of(context).size.width -
          32; // minus horizontal padding 16*2
      // Max: screen - status bar - nav bar(52) - bottom input bar(76) - title area(~60)
      final maxHeight = screenHeight - topPadding - 52 - 76 - 60;
      // Calculate height from first image aspect ratio
      final double imageHeight;
      if (_firstImageAspectRatio != null && _firstImageAspectRatio! > 0) {
        final naturalHeight = containerWidth / _firstImageAspectRatio!;
        imageHeight = naturalHeight.clamp(150.0, maxHeight);
      } else {
        imageHeight = (screenHeight * 0.55).clamp(150.0, maxHeight);
      }

      // Asset Gallery
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
        child: Column(
          children: [
            SizedBox(
              height: imageHeight,
              child: GestureDetector(
                onTap: _showFullScreenGallery,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.s20),
                  child: PageView.builder(
                    itemCount: detail.assets.length,
                    onPageChanged: (index) {
                      setState(() => _currentAssetIndex = index);
                    },
                    itemBuilder: (context, index) {
                      final asset = detail.assets[index];
                      if (asset.isImage) {
                        return Container(
                          color: AppColors.background,
                          child: LocalImage(
                            url: asset.url,
                            fit: BoxFit.contain,
                          ),
                        );
                      } else if (asset.isAudio) {
                        return Container(
                          color: AppColors.inverseSurface,
                          child: Center(
                            child: AudioPlayerWidget(url: asset.url),
                          ),
                        );
                      } else if (asset.isVideo) {
                        return Container(
                          color: _mediaBackdrop,
                          child: Center(
                            child: LocalVideo(url: asset.url),
                          ),
                        );
                      } else {
                        return const SizedBox.shrink();
                      }
                    },
                  ),
                ),
              ),
            ),
            if (detail.assets.length > 1)
              Padding(
                padding: const EdgeInsets.only(
                    top: AppSpacing.s10, bottom: AppSpacing.s10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(detail.assets.length, (index) {
                    final isSelected = _currentAssetIndex == index;
                    return Container(
                      width: isSelected ? 7 : 5,
                      height: isSelected ? 7 : 5,
                      margin:
                          const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textTertiary,
                      ),
                    );
                  }),
                ),
              ),
          ],
        ),
      );
    } else {
      // No assets — skip the large header, content area handles everything
      return const SizedBox.shrink();
    }
  }

  Widget _buildCommentsList(CardDetailModel detail) {
    final List<Widget> commentWidgets = [];

    // Add Insight as the first "Pinned" comment/description (if enabled)
    if (_showInsightText && detail.insight.character != null) {
      commentWidgets.add(
        _buildSingleComment(
          characterId: detail.insight.characterId,
          avatar: detail.insight.character!.avatar,
          name: detail.insight.character!.name,
          content: detail.insight.text,
          isAuthor: true,
          time: DateFormat('MM-dd').format(detail.timestamp),
        ),
      );
    }

    // Build a lookup map for comment names (for reply chain display)
    final commentNameMap = <String, String>{};
    // Add insight character as a possible reply target
    if (detail.insight.character != null) {
      commentNameMap['insight'] = detail.insight.character!.name;
    }
    final displayUserName =
        _userName.isNotEmpty ? _userName : UserStorage.l10n.commentAuthorUser;
    for (var comment in detail.insight.comments) {
      final isUser = !comment.isAi;
      final name = isUser
          ? displayUserName
          : (comment.character?.name ?? UserStorage.l10n.commentAuthorAi);
      commentNameMap[comment.id] = name;
    }

    // Add other comments
    for (var comment in detail.insight.comments) {
      final isUser = !comment.isAi;
      final displayUserName =
          _userName.isNotEmpty ? _userName : UserStorage.l10n.commentAuthorUser;
      final commentName = isUser
          ? displayUserName
          : (comment.character?.name ?? UserStorage.l10n.commentAuthorAi);
      commentWidgets.add(
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              // Tap a comment to reply to it
              setState(() {
                _replyToCommentId = comment.id;
                _replyToCommentName = commentName;
              });
              _showInputModal(detail.id);
            },
            borderRadius: BorderRadius.circular(AppRadius.s8),
            splashColor: AppColors.primary.withValues(alpha: 0.06),
            highlightColor: AppColors.primary.withValues(alpha: 0.03),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.s4, horizontal: AppSpacing.s2),
              child: _buildSingleComment(
                characterId: isUser ? 'user' : comment.character?.id,
                avatar: isUser ? _userAvatar : comment.character?.avatar,
                name: commentName,
                content: comment.content,
                time: DateFormat('MM-dd').format(
                  DateTime.fromMillisecondsSinceEpoch(comment.timestamp * 1000),
                ),
                isAi: comment.isAi,
                replyToName: comment.replyToName,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: commentWidgets
          .map(
            (w) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s24),
                child: w),
          )
          .toList(),
    );
  }

  Widget _buildSingleComment({
    String? characterId,
    String? avatar,
    required String name,
    required String content,
    required String time,
    bool isAuthor = false,
    bool isAi = false,
    String? replyToName,
  }) {
    // Determine avatar widget:
    // - characterId "0" or null = C.O.L.O.R. system → use logo
    // - characterId "user" = user comment → use DiceBear with user avatar
    // - Other characters → use CharacterAvatar (supports image files)
    Widget avatarWidget;
    final isColorSystem = (characterId == null || characterId == '0') && !isAi;
    final isUserComment = characterId == 'user';

    if (isUserComment) {
      avatarWidget = CharacterAvatar(
        avatar: avatar,
        name: name,
        size: 36,
        backgroundColor: AppColors.iconBgLight,
      );
    } else if (isColorSystem || (characterId == null || characterId == '0')) {
      // C.O.L.O.R. logo
      avatarWidget = CircleAvatar(
        radius: 18,
        backgroundColor: AppColors.cardBackground,
        child: ClipOval(
          child: Image.asset(
            'assets/icon.png',
            width: 36,
            height: 36,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else {
      // Character avatar — supports both image files and DiceBear seeds
      avatarWidget = CharacterAvatar(
        avatar: avatar,
        name: name,
        size: 36,
        backgroundColor: AppColors.iconBgLight,
      );
    }

    // Wrap avatar with tap-to-chat for AI characters
    final bool isCharacterAvatar = !isUserComment &&
        !isColorSystem &&
        characterId != null &&
        characterId != '0';
    final tappableAvatar = isCharacterAvatar
        ? GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PersonaChatScreen(
                    viewModel: PersonaChatViewModel(
                      router: _colorRouter,
                      initialCharacterId: characterId,
                    ),
                  ),
                ),
              );
            },
            child: avatarWidget,
          )
        : avatarWidget;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        tappableAvatar,
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name row with optional reply chain indicator
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 0,
                children: [
                  Text(name, style: AppTextStyles.commentName),
                  if (replyToName != null) ...[
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
                      child: Icon(
                        Icons.subdirectory_arrow_right_rounded,
                        size: AppControlSizes.s14,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    Text(
                      replyToName,
                      style: AppTextStyles.commentName.copyWith(
                        color: AppColors.primary,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              if (isAuthor || isAi)
                MarkdownBody(
                  data: content,
                  softLineBreak: true,
                  styleSheet: MarkdownStyleSheet(
                    p: AppTextStyles.commentContent,
                    strong: AppTextStyles.commentContent.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    em: AppTextStyles.plain
                        .copyWith(fontStyle: FontStyle.italic),
                    listBullet:
                        AppTextStyles.plain.copyWith(color: AppColors.primary),
                    code: AppTextStyles.size13.copyWith(
                        color: AppColors.textSecondary,
                        backgroundColor: AppColors.background,
                        fontFamily: 'monospace'),
                    codeblockDecoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(AppRadius.s8),
                    ),
                  ),
                )
              else
                Text(content, style: AppTextStyles.commentContent),
              const SizedBox(height: AppSpacing.s6),
              Row(
                children: [
                  Text(time, style: AppTextStyles.commentDate),
                  if (!isAuthor) ...[
                    const SizedBox(width: AppSpacing.s12),
                    Text(
                      UserStorage.l10n.reply,
                      style: AppTextStyles.commentDate.copyWith(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(CardDetailModel detail) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: AppSurface(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16, AppSpacing.s8, AppSpacing.s16, AppSpacing.s32),
        color: AppColors.cardBackground,
        radius: BorderRadius.zero,
        border: Border(
          top: BorderSide(
            color: AppColors.textTertiary.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _showInputModal(detail.id),
                child: AppSurface(
                  height: 36,
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                  color: AppColors.background,
                  radius: BorderRadius.circular(AppRadius.s18),
                  child: Row(
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        size: AppControlSizes.iconSm,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Text(
                        UserStorage.l10n.saySomething,
                        style: AppTextStyles.size14
                            .copyWith(color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRelatedMemoriesSection(
    BuildContext context,
    List<RelatedCard> cards,
  ) {
    if (cards.isEmpty) return const SizedBox.shrink();

    // Calculate how many cards fit on screen
    // card width 170 + separator 12, horizontal padding 20 each side
    final screenWidth = MediaQuery.of(context).size.width;
    final availableWidth = screenWidth - 40; // minus left+right padding
    final visibleCount = (availableWidth + 12) ~/
        (170 + 12); // +12 because last card has no separator
    final hasOverflow = cards.length > visibleCount;

    return Container(
      width: double.infinity,
      color: TimelineTheme.colors.backgroundSecondary,
      padding:
          const EdgeInsets.only(top: AppSpacing.s24, bottom: AppSpacing.s32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            child: Row(
              children: [
                AppSurface(
                  width: 4,
                  height: 16,
                  padding: EdgeInsets.zero,
                  color: TimelineTheme.colors.primary,
                  radius: BorderRadius.circular(AppRadius.s2),
                ),
                const SizedBox(width: AppSpacing.s8),
                Text(
                  UserStorage.l10n.relatedMemories,
                  style: AppTextStyles.size15.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                      letterSpacing: -0.15),
                ),
                const Spacer(),
                if (hasOverflow)
                  GestureDetector(
                    onTap: () => _showRelatedCards(context, cards),
                    child: Row(
                      children: [
                        Text(
                          UserStorage.l10n.viewMore,
                          style: TimelineTheme.typography.label.copyWith(
                            color: TimelineTheme.colors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s4),
                        Icon(
                          Icons.arrow_forward,
                          size: AppControlSizes.s14,
                          color: TimelineTheme.colors.textSecondary,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s16),

          // Horizontal Vertical-Poster Carousel
          SizedBox(
            height: AppSpacing.s270,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: cards.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: AppSpacing.s12),
              itemBuilder: (context, index) {
                final card = cards[index];
                return _buildRichRelatedCardItem(context, card);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRichRelatedCardItem(BuildContext context, RelatedCard card) {
    final hasImage = card.assets.isNotEmpty && card.assets.first.isImage;

    return AppSurface(
      width: 170,
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.zero,
      color: AppColors.cardBackground,
      radius: BorderRadius.circular(AppRadius.s12),
      border: Border.all(
        color: TimelineTheme.colors.textTertiary.withOpacity(0.05),
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.shadowCard,
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TimelineCardDetailScreen(cardId: card.id),
              ),
            );
          },
          child: hasImage
              ? _buildImageRelatedCard(card)
              : _buildTextRelatedCard(card),
        ),
      ),
    );
  }

  /// Related card with image: image top + compact title/date bottom
  Widget _buildImageRelatedCard(RelatedCard card) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: TimelineTheme.colors.backgroundSecondary,
              image: DecorationImage(
                image: LocalImage.provider(card.assets.first.url),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        Container(
          height: 85,
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.s10, AppSpacing.s8, AppSpacing.s10, AppSpacing.s10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                card.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TimelineTheme.typography.body.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  height: 1.3,
                ),
              ),
              Row(
                children: [
                  if (card.rawContent.isNotEmpty)
                    Expanded(
                      child: Text(
                        card.rawContent,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TimelineTheme.typography.small.copyWith(
                          color: TimelineTheme.colors.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  if (card.rawContent.isNotEmpty)
                    const SizedBox(width: AppSpacing.s4),
                  Text(
                    card.date.substring(5),
                    style: TimelineTheme.typography.small.copyWith(
                      color: TimelineTheme.colors.textTertiary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Text-only related card: same layout as image card, top area shows text content instead of image
  Widget _buildTextRelatedCard(RelatedCard card) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top area: text content replacing image, with quote decorations
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
            color: AppColors.background,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Opening quote
                Text(
                  '\u275D',
                  style: AppTextStyles.size36
                      .copyWith(color: AppColors.shadowCard, height: 1),
                ),
                // Text content, vertically centered in remaining space
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final style = AppTextStyles.size12.copyWith(
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                          height: 1.6);
                      final tp = TextPainter(
                        text: TextSpan(text: 'A', style: style),
                        textDirection: ui.TextDirection.ltr,
                      )..layout();
                      final maxLines = (constraints.maxHeight / tp.height)
                          .floor()
                          .clamp(1, 999);
                      return Center(
                        child: Text(
                          card.rawContent,
                          maxLines: maxLines,
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
                      );
                    },
                  ),
                ),
                // Closing quote
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '\u275E',
                    style: AppTextStyles.size36
                        .copyWith(color: AppColors.shadowCard, height: 1),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Bottom area: same structure as image card, rawContent already shown above
        Container(
          height: 85,
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.s10, AppSpacing.s8, AppSpacing.s10, AppSpacing.s10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                card.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TimelineTheme.typography.body.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  height: 1.3,
                ),
              ),
              Row(
                children: [
                  Text(
                    card.date.substring(5),
                    style: TimelineTheme.typography.small.copyWith(
                      color: TimelineTheme.colors.textTertiary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showRelatedCards(BuildContext context, List<RelatedCard> cards) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => AppSurface(
        height: MediaQuery.of(context).size.height * 0.6,
        padding: EdgeInsets.zero,
        color: AppColors.cardBackground,
        radius: BorderRadius.vertical(top: Radius.circular(AppRadius.s20)),
        child: Column(
          children: [
            AppSurface(
              padding: const EdgeInsets.all(AppSpacing.s16),
              color: Colors.transparent,
              radius: BorderRadius.zero,
              border: Border(bottom: BorderSide(color: AppColors.border)),
              child: Center(
                child: Text(
                  UserStorage.l10n.relatedRecords,
                  style: AppTextStyles.size16
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.s16),
                itemCount: cards.length,
                itemBuilder: (context, index) {
                  final card = cards[index];
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              TimelineCardDetailScreen(cardId: card.id),
                        ),
                      );
                    },
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpacing.s12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  card.title,
                                  style: AppTextStyles.size16.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: AppSpacing.s4),
                                Text(
                                  card.date,
                                  style: AppTextStyles.size12
                                      .copyWith(color: AppColors.textTertiary),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: AppControlSizes.s14,
                            color: AppColors.textTertiary,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TimelineCardDetailBodySection extends StatelessWidget {
  const TimelineCardDetailBodySection({
    super.key,
    required this.detail,
    this.onTagTap,
  });

  final CardDetailModel detail;
  final ValueChanged<String>? onTagTap;

  @override
  Widget build(BuildContext context) {
    if (detail.rawContent.isEmpty &&
        detail.richContent == null &&
        detail.tags.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (detail.rawContent.isNotEmpty || detail.richContent != null)
          RichNoteView(
            markdown: detail.rawContent,
            richJson: detail.richContent,
            textStyle: AppTextStyles.size16
                .copyWith(color: AppColors.textPrimary, height: 1.6),
          ),
        if (detail.tags.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: detail.tags
                  .map(
                    (tag) => GestureDetector(
                      onTap: onTagTap == null ? null : () => onTagTap!(tag),
                      child: Text(
                        displayTagName(tag),
                        style: AppTextStyles.size16.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w400,
                            height: 1.25),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
    );
  }
}

/// 全屏看图页（黑底）上的页码 / 图标固定前景色。
const _viewerForeground = Color(0xFFFFFFFF); // health-guard: allow 看图页固定前景

class _FullScreenGallery extends StatefulWidget {
  final List<AssetData> assets;
  final int initialIndex;

  const _FullScreenGallery({required this.assets, required this.initialIndex});

  @override
  State<_FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<_FullScreenGallery> {
  late PageController _pageController;
  late int _currentIndex;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _saveCurrent() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    final result = await AttachmentExportService.saveToDevice(
        widget.assets[_currentIndex]);
    if (!mounted) return;
    result.when(
      onOk: (_) =>
          ToastHelper.showSuccess(context, UserStorage.l10n.saveSuccess),
      onError: (e, _) => ToastHelper.showError(
          context, UserStorage.l10n.saveFailed(e.toString())),
    );
    if (mounted) setState(() => _isExporting = false);
  }

  Future<void> _shareCurrent() async {
    if (_isExporting) return;
    final result = await AttachmentExportService.share(
        context, widget.assets[_currentIndex]);
    if (!mounted) return;
    result.when(
      onOk: (_) {},
      onError: (e, _) => ToastHelper.showError(
          context, UserStorage.l10n.operationFailed(e.toString())),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _mediaBackdrop,
      body: Stack(
        children: [
          PhotoViewGallery.builder(
            scrollPhysics: const BouncingScrollPhysics(),
            builder: (BuildContext context, int index) {
              final asset = widget.assets[index];
              if (asset.isImage) {
                return PhotoViewGalleryPageOptions(
                  imageProvider: LocalImage.provider(asset.url, maxSide: 4096),
                  initialScale: PhotoViewComputedScale.contained,
                  heroAttributes: PhotoViewHeroAttributes(tag: asset.url),
                );
              } else {
                return PhotoViewGalleryPageOptions.customChild(
                  child: Container(
                    color: _mediaBackdrop,
                    child: Center(
                      child: asset.isVideo
                          ? LocalVideo(url: asset.url)
                          : AudioPlayerWidget(url: asset.url),
                    ),
                  ),
                  initialScale: PhotoViewComputedScale.contained,
                  heroAttributes: PhotoViewHeroAttributes(tag: asset.url),
                );
              }
            },
            itemCount: widget.assets.length,
            loadingBuilder: (context, event) => const Center(
              child: CircularProgressIndicator(color: _mediaBackdropInk),
            ),
            pageController: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
          ),
          PositionedDirectional(
            top: 50,
            start: 16,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.s8),
                decoration: const BoxDecoration(
                  color: Colors.black26,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close,
                    color: _mediaBackdropInk, size: AppControlSizes.iconLg),
              ),
            ),
          ),
          PositionedDirectional(
            top: 50,
            end: 16,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  key: const ValueKey('gallery_save_button'),
                  onTap: _isExporting ? null : _saveCurrent,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.s8),
                    decoration: const BoxDecoration(
                      color: Colors.black26,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.download_rounded,
                        color: _mediaBackdropInk, size: AppControlSizes.iconLg),
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                GestureDetector(
                  key: const ValueKey('gallery_share_button'),
                  onTap: _isExporting ? null : _shareCurrent,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.s8),
                    decoration: const BoxDecoration(
                      color: Colors.black26,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.share_outlined,
                        color: _mediaBackdropInk, size: AppControlSizes.iconLg),
                  ),
                ),
              ],
            ),
          ),
          if (widget.assets.length > 1)
            Positioned(
              top: 50,
              right: 0,
              left: 0,
              child: Center(
                child: Text(
                  '${_currentIndex + 1}/${widget.assets.length}',
                  style: AppTextStyles.size16.copyWith(
                    color: _viewerForeground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CommentInputWidget extends StatefulWidget {
  final String cardId;
  final VoidCallback onCommentPosted;
  final bool autofocus;
  final String? replyToId;
  final String? replyToName;

  const _CommentInputWidget({
    required this.cardId,
    required this.onCommentPosted,
    this.autofocus = false,
    this.replyToId,
    this.replyToName,
  });

  @override
  State<_CommentInputWidget> createState() => _CommentInputWidgetState();
}

class _CommentInputWidgetState extends State<_CommentInputWidget> {
  final TextEditingController _controller = TextEditingController();
  bool _isPosting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _postComment() async {
    final content = _controller.text.trim();
    if (content.isEmpty || _isPosting) return;

    setState(() {
      _isPosting = true;
    });

    try {
      final colorRouter = ColorRouter();
      await colorRouter.postComment(
        widget.cardId,
        content,
        replyToId: widget.replyToId,
      );

      _controller.clear();
      widget.onCommentPosted();

      if (mounted) {
        ToastHelper.showSuccess(context, UserStorage.l10n.replySent);
      }
    } catch (e) {
      if (mounted) {
        ToastHelper.showError(context, e);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPosting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Reply-to banner (WeChat-style)
        if (widget.replyToName != null)
          AppSurface(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16, vertical: AppSpacing.s8),
            color: AppColors.primary.withValues(alpha: 0.06),
            radius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.s12),
            ),
            child: Row(
              children: [
                Icon(Icons.reply_rounded,
                    size: AppControlSizes.iconSm, color: AppColors.primary),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Text(
                    UserStorage.l10n.replyTo(widget.replyToName!),
                    style: AppTextStyles.size13.copyWith(
                        color: AppColors.primary, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        // Input field
        AppSurface(
          padding: EdgeInsets.zero,
          color: AppColors.background,
          radius: BorderRadius.circular(
            widget.replyToName != null ? 0 : 20,
          ),
          border: widget.replyToName != null
              ? null
              : Border.all(
                  color: AppColors.primary.withValues(alpha: 0.0),
                  width: 1.5,
                ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  autofocus: widget.autofocus,
                  decoration: InputDecoration(
                    hintText: widget.replyToName != null
                        ? UserStorage.l10n.replyTo(widget.replyToName!)
                        : UserStorage.l10n.saySomething,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s16, vertical: AppSpacing.s12),
                    hintStyle: AppTextStyles.size14
                        .copyWith(color: AppColors.textTertiary),
                  ),
                  style: AppTextStyles.size14
                      .copyWith(color: AppColors.textPrimary),
                  maxLines: null,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _postComment(),
                ),
              ),
              IconButton(
                icon: _isPosting
                    ? SizedBox(
                        width: AppSpacing.s20,
                        height: AppSpacing.s20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      )
                    : Icon(
                        Icons.send_rounded,
                        color: AppColors.primary,
                        size: AppControlSizes.iconMd,
                      ),
                onPressed: _isPosting ? null : _postComment,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CardHoldBanner extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const CardHoldBanner({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s14),
      color: AppColors.warningContainer,
      radius: BorderRadius.circular(AppRadius.s14),
      border: Border.all(
        color: AppColors.accentOrange.withValues(alpha: 0.4),
        width: 0.8,
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, color: AppColors.accentOrange),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.size15.copyWith(
                  fontWeight: FontWeight.w600, color: AppColors.warningDark),
            ),
          ),
          TextButton(
            onPressed: () => onRetry(),
            child: Text(UserStorage.l10n.retry),
          ),
        ],
      ),
    );
  }
}

class CardProcessingBanner extends StatelessWidget {
  const CardProcessingBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s14),
      color: AppColors.iconBgLight,
      radius: BorderRadius.circular(AppRadius.s14),
      border: Border.all(
        color: AppColors.iconBgLight.withValues(alpha: 0.35),
        width: 0.8,
      ),
      child: Row(
        children: [
          const AgentLogoLoading(size: 24),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Text(
              UserStorage.l10n.processingStatus,
              style: AppTextStyles.size15.copyWith(
                  fontWeight: FontWeight.w700, color: AppColors.primaryDark),
            ),
          ),
        ],
      ),
    );
  }
}

enum _EditMediaSource { camera, gallery, file }

class _CardTagPickerDialog extends StatefulWidget {
  const _CardTagPickerDialog({
    required this.selected,
    required this.available,
  });

  final List<String> selected;
  final List<String> available;

  @override
  State<_CardTagPickerDialog> createState() => _CardTagPickerDialogState();
}

class _CardTagPickerDialogState extends State<_CardTagPickerDialog> {
  late final Set<String> _selected;
  late final List<String> _available;
  final TextEditingController _newTagController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selected = widget.selected.toSet();
    _available = normalizeTagList([
      ...widget.selected,
      ...widget.available,
    ]);
  }

  @override
  void dispose() {
    _newTagController.dispose();
    super.dispose();
  }

  void _save() {
    final raw = _newTagController.text.trim();
    if (raw.isNotEmpty) {
      final normalized = normalizeTagList([raw]).first;
      _selected.add(normalized);
      if (!_available.contains(normalized)) _available.add(normalized);
    }
    FocusScope.of(context).unfocus();
    Navigator.pop(context, normalizeTagList(_selected));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return AlertDialog(
      title: Text(l10n.cardEditAddTag),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _available.map((tag) {
                  final selected = _selected.contains(tag);
                  return FilterChip(
                    label: Text(displayTagName(tag)),
                    selected: selected,
                    onSelected: (_) => setState(() {
                      if (selected) {
                        _selected.remove(tag);
                      } else {
                        _selected.add(tag);
                      }
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.s12),
              TextField(
                controller: _newTagController,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  hintText: l10n.cardEditTagHint,
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => _save(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
