import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' as fq;
import 'package:flutter_quill/src/packages/quill_markdown/delta_to_markdown.dart';
import 'package:flutter_quill/src/packages/quill_markdown/markdown_to_delta.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:photo_view/photo_view.dart';

import 'package:color/data/services/attachment_export_service.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/domain/models/card_detail_model.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/widgets/local_image.dart';
import 'package:color/ui/core/widgets/local_video.dart';
import 'package:color/utils/result.dart';
import 'package:color/utils/toast_helper.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_text_styles.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

const _viewerBackdrop = Colors.black; // health-guard: allow 全屏图片/视频查看器固定黑底
const _viewerToolBg = Colors.black54; // health-guard: allow 查看器圆形工具按钮固定半透明黑
const _viewerButtonBg = Colors.black38; // health-guard: allow 查看器工具按钮固定半透明黑
const _viewerInk = Colors.white; // health-guard: allow 查看器图标固定白

/// One embedded media item in a rich note.
class RichNoteMedia {
  const RichNoteMedia({required this.path, required this.isVideo});

  final String path;
  final bool isVideo;
}

/// Codec between the Quill Delta used for editing/display and the Markdown
/// stored for search/AI/compatibility.
class RichNoteCodec {
  RichNoteCodec._();

  static const String _videoPrefix = 'video://';

  static fq.Document documentFromMarkdown(String markdown) {
    final normalized = markdown.replaceAll('\r\n', '\n');
    if (normalized.trim().isEmpty) {
      // Document() is a single empty line; inserting another newline would
      // make isEmpty() false and suppress the placeholder.
      return fq.Document();
    }
    final converter = MarkdownToDelta(
      markdownDocument: md.Document(
        extensionSet: md.ExtensionSet.gitHubFlavored,
        encodeHtml: false,
      ),
    );
    final delta = converter.convert(normalized);
    final ops = delta.toJson();
    for (final op in ops) {
      final insert = op['insert'];
      if (insert is Map && insert['image'] is String) {
        final value = insert['image'] as String;
        if (value.startsWith(_videoPrefix)) {
          final encoded = value.substring(_videoPrefix.length);
          insert.remove('image');
          insert['video'] = Uri.decodeComponent(encoded);
        }
      }
    }
    return fq.Document.fromJson(ops);
  }

  static fq.Document documentFromJson(String? jsonText) {
    if (jsonText == null || jsonText.trim().isEmpty) {
      return fq.Document();
    }
    try {
      final decoded = jsonDecode(jsonText);
      if (decoded is List) {
        return fq.Document.fromJson(decoded);
      }
    } catch (_) {}
    return fq.Document();
  }

  static String toMarkdown(fq.Document document) {
    // A plain document (only unstyled text) should stay line-per-line. The
    // package converter emits a blank line after every plain line, which made
    // saved card text grow a paragraph gap between every line; plain notes now
    // serialize exactly as typed.
    if (_isPlainDocument(document)) {
      return document.toPlainText().replaceAll('\uFFFC', '').trimRight();
    }
    final converter = DeltaToMarkdown(
      customEmbedHandlers: {
        fq.BlockEmbed.videoType: (embed, out) {
          final value = embed.value.data.toString();
          out.write(
            '![video]($_videoPrefix${Uri.encodeComponent(value)})',
          );
        },
        fq.BlockEmbed.imageType: (embed, out) {
          final value = embed.value.data.toString();
          out.write('![image]($value)');
        },
      },
    );
    return converter.convert(document.toDelta()).trimRight();
  }

  static String toMarkdownWithoutMedia(fq.Document document) {
    final ops = document.toDelta().toJson().where((op) {
      final insert = op['insert'];
      if (insert is Map &&
          (insert.containsKey('image') || insert.containsKey('video'))) {
        return false;
      }
      return true;
    }).toList();
    try {
      return toMarkdown(fq.Document.fromJson(ops));
    } catch (_) {
      return plainText(document);
    }
  }

  static String toJson(fq.Document document) {
    return jsonEncode(document.toDelta().toJson());
  }

  static List<RichNoteMedia> extractMedia(fq.Document document) {
    final result = <RichNoteMedia>[];
    for (final op in document.toDelta().toJson()) {
      final insert = op['insert'];
      if (insert is! Map) continue;
      if (insert['image'] is String) {
        result.add(
          RichNoteMedia(path: insert['image'] as String, isVideo: false),
        );
      } else if (insert['video'] is String) {
        result.add(
          RichNoteMedia(path: insert['video'] as String, isVideo: true),
        );
      }
    }
    return result;
  }

  static bool _isPlainDocument(fq.Document document) {
    for (final op in document.toDelta().toList()) {
      if (op.data is! String) return false;
      final attributes = op.attributes;
      if (attributes != null && attributes.isNotEmpty) return false;
    }
    return true;
  }

  static String plainText(fq.Document document) {
    return document.toPlainText().replaceAll('\uFFFC', '').trim();
  }
}

/// Editing controller around a QuillController.
class RichNoteController {
  RichNoteController._(this.quill);

  factory RichNoteController.fromMarkdown({
    String initialMarkdown = '',
    String? initialJson,
  }) {
    final document = (initialJson != null && initialJson.trim().isNotEmpty)
        ? RichNoteCodec.documentFromJson(initialJson)
        : RichNoteCodec.documentFromMarkdown(initialMarkdown);
    return RichNoteController._(
      fq.QuillController(
        document: document,
        selection: const TextSelection.collapsed(offset: 0),
      ),
    );
  }

  /// Builds a plain-text document without markdown parsing, preserving every
  /// character (markdown parsing trims trailing spaces at line ends, which
  /// would drop a `HH:mm ` prompt prefix).
  factory RichNoteController.fromPlainText(String text) {
    final normalized = text.replaceAll('\r\n', '\n');
    final body = normalized.endsWith('\n') ? normalized : '$normalized\n';
    final document = fq.Document.fromJson([
      {'insert': body},
    ]);
    return RichNoteController._(
      fq.QuillController(
        document: document,
        selection: const TextSelection.collapsed(offset: 0),
      ),
    );
  }

  final fq.QuillController quill;

  String get markdown => RichNoteCodec.toMarkdown(quill.document);
  String get markdownWithoutMedia =>
      RichNoteCodec.toMarkdownWithoutMedia(quill.document);
  String get plainText => RichNoteCodec.plainText(quill.document);
  String get richJson => RichNoteCodec.toJson(quill.document);
  List<RichNoteMedia> get media => RichNoteCodec.extractMedia(quill.document);

  /// Text content without media placeholders, for AI features.
  String get editableText {
    final buffer = StringBuffer();
    for (final op in quill.document.toDelta().toList()) {
      final data = op.data;
      if (data is String) buffer.write(data);
    }
    return buffer.toString().trim();
  }

  void insertMedia(
    String path, {
    required bool video,
    bool recordHistory = true,
  }) {
    final selection = quill.selection;
    final rawIndex =
        selection.isValid ? selection.end : quill.document.length - 1;
    final index = rawIndex.clamp(0, quill.document.length - 1);
    final embed = video ? fq.BlockEmbed.video(path) : fq.BlockEmbed.image(path);
    if (recordHistory) {
      quill.replaceText(
        index,
        0,
        embed,
        TextSelection.collapsed(offset: index + 1),
      );
    } else {
      quill.document.insert(index, embed);
      quill.updateSelection(
        TextSelection.collapsed(offset: index + 1),
        fq.ChangeSource.local,
      );
    }
  }

  /// Inserts plain [text] at the caret (or at the end when unfocused),
  /// adding a leading space when needed so hashtags stay separated.
  void insertPlainText(String text) {
    if (text.isEmpty) return;
    final doc = quill.document;
    final selection = quill.selection;
    final rawIndex = selection.isValid ? selection.end : doc.length - 1;
    final plain = doc.toPlainText();
    final index = rawIndex.clamp(0, plain.length);
    final needsSpace = index > 0 &&
        index <= plain.length &&
        !plain[index - 1].trim().isEmpty;
    final insertion = needsSpace ? ' $text' : text;
    quill.replaceText(
      index,
      0,
      insertion,
      TextSelection.collapsed(offset: index + insertion.length),
    );
  }

  void setMarkdown(String markdown) {
    quill.document = RichNoteCodec.documentFromMarkdown(markdown);
    quill.updateSelection(
      TextSelection.collapsed(offset: quill.document.length - 1),
      fq.ChangeSource.local,
    );
  }

  void restoreRichJson(
    String jsonText, {
    List<RichNoteMedia>? media,
    bool preserveSelection = true,
  }) {
    final previousSelection = quill.selection;
    final document = RichNoteCodec.documentFromJson(jsonText);
    if (media != null && media.isNotEmpty) {
      for (final item in media) {
        document.insert(
          document.length - 1,
          item.isVideo
              ? fq.BlockEmbed.video(item.path)
              : fq.BlockEmbed.image(item.path),
        );
      }
    }
    quill.document = document;
    final maxOffset = document.length - 1;
    if (preserveSelection && previousSelection.isValid) {
      final base = previousSelection.baseOffset.clamp(0, maxOffset);
      final extent = previousSelection.extentOffset.clamp(0, maxOffset);
      quill.updateSelection(
        TextSelection(baseOffset: base, extentOffset: extent),
        fq.ChangeSource.local,
      );
    } else {
      quill.updateSelection(
        TextSelection.collapsed(offset: maxOffset),
        fq.ChangeSource.local,
      );
    }
  }

  /// Replace text with polished text while appending existing media embeds.
  void applyPolishedText(String polished) {
    final media = this.media;
    final doc = RichNoteCodec.documentFromMarkdown(polished);
    for (final item in media) {
      final index = doc.length - 1;
      doc.insert(
        index,
        item.isVideo
            ? fq.BlockEmbed.video(item.path)
            : fq.BlockEmbed.image(item.path),
      );
    }
    quill.document = doc;
    quill.updateSelection(
      TextSelection.collapsed(offset: doc.length - 1),
      fq.ChangeSource.local,
    );
  }

  /// Moves the collapsed caret to [offset], clamped to the document.
  void setCaretOffset(int offset) {
    final maxOffset = quill.document.length - 1;
    final clamped = offset.clamp(0, maxOffset);
    quill.updateSelection(
      TextSelection.collapsed(offset: clamped),
      fq.ChangeSource.local,
    );
  }

  /// Appends a single-line prompt (e.g. the current `HH:mm ` stamp of an
  /// hourly check-in) and puts the caret right after it so the user can start
  /// writing without moving the cursor.
  ///
  /// Normally the prompt is added after a blank line at the very end. When
  /// [shouldKeepLastLine] matches the document's last non-empty line, the
  /// prompt is inserted right before that line instead, keeping it at the
  /// bottom (used to keep a trailing standalone `#每时统计` tag last).
  /// Returns the resulting caret offset in the Quill document.
  int appendPrompt(
    String prompt, {
    bool Function(String line)? shouldKeepLastLine,
  }) {
    final doc = quill.document;
    final plain = doc.toPlainText();
    final bodyEnd = plain.endsWith('\n') ? plain.length - 1 : plain.length;
    final bodyText = plain.substring(0, bodyEnd);
    int insertIndex;
    String insertion;
    int caret;
    if (bodyText.trim().isEmpty) {
      insertIndex = 0;
      insertion = prompt;
      caret = prompt.length;
    } else {
      final lineStart = bodyText.lastIndexOf('\n') + 1;
      final lastLine = bodyText.substring(lineStart).trim();
      if (lastLine.isNotEmpty &&
          shouldKeepLastLine != null &&
          shouldKeepLastLine(lastLine)) {
        insertIndex = lineStart;
        final lead = lineStart == 0 ? '' : '\n';
        insertion = '$lead$prompt\n';
        // Caret sits right after the prompt, before the newline that ends the
        // prompt line (the kept line follows below it).
        caret = insertIndex + lead.length + prompt.length;
      } else {
        insertIndex = bodyEnd;
        insertion = '\n\n$prompt';
        caret = insertIndex + insertion.length;
      }
    }
    quill.replaceText(
      insertIndex,
      0,
      insertion,
      TextSelection.collapsed(offset: caret),
    );
    return caret;
  }

  void dispose() {
    quill.dispose();
  }
}

/// Embed builder rendering images inside the Quill editor or view.
class RichNoteImageEmbedBuilder extends fq.EmbedBuilder {
  const RichNoteImageEmbedBuilder({this.editable = false, this.onRemove});

  final bool editable;
  final void Function(RichNoteMedia media)? onRemove;

  @override
  String get key => fq.BlockEmbed.imageType;

  @override
  Widget build(BuildContext context, fq.EmbedContext embedContext) {
    final value = embedContext.node.value.data.toString();
    return _RichNoteMediaWidget(
      value: value,
      isVideo: false,
      editable: editable,
      onRemove: editable
          ? () {
              onRemove?.call(RichNoteMedia(path: value, isVideo: false));
              final controller = embedContext.controller;
              final index = embedContext.node.documentOffset;
              if (index >= 0 && index < controller.document.length) {
                controller.replaceText(
                  index,
                  1,
                  '',
                  TextSelection.collapsed(offset: index),
                );
              }
            }
          : null,
    );
  }
}

class RichNoteVideoEmbedBuilder extends fq.EmbedBuilder {
  const RichNoteVideoEmbedBuilder({this.editable = false, this.onRemove});

  final bool editable;
  final void Function(RichNoteMedia media)? onRemove;

  @override
  String get key => fq.BlockEmbed.videoType;

  @override
  Widget build(BuildContext context, fq.EmbedContext embedContext) {
    final value = embedContext.node.value.data.toString();
    return _RichNoteMediaWidget(
      value: value,
      isVideo: true,
      editable: editable,
      onRemove: editable
          ? () {
              onRemove?.call(RichNoteMedia(path: value, isVideo: true));
              final controller = embedContext.controller;
              final index = embedContext.node.documentOffset;
              if (index >= 0 && index < controller.document.length) {
                controller.replaceText(
                  index,
                  1,
                  '',
                  TextSelection.collapsed(offset: index),
                );
              }
            }
          : null,
    );
  }
}

class _RichNoteMediaWidget extends StatelessWidget {
  const _RichNoteMediaWidget({
    required this.value,
    required this.isVideo,
    this.editable = false,
    this.onRemove,
  });

  final String value;
  final bool isVideo;
  final bool editable;
  final VoidCallback? onRemove;

  AssetData get _asset =>
      AssetData(type: isVideo ? 'video' : 'image', url: value);

  Future<void> _saveToDevice(BuildContext context) async {
    final result = await AttachmentExportService.saveToDevice(_asset);
    if (!context.mounted) return;
    result.when(
      onOk: (_) =>
          ToastHelper.showSuccess(context, UserStorage.l10n.saveSuccess),
      onError: (e, _) => ToastHelper.showError(
        context,
        UserStorage.l10n.saveFailed(e.toString()),
      ),
    );
  }

  Future<void> _shareMedia(BuildContext context) async {
    final result = await AttachmentExportService.share(context, _asset);
    if (!context.mounted) return;
    result.when(
      onOk: (_) {},
      onError: (e, _) => ToastHelper.showError(
        context,
        UserStorage.l10n.operationFailed(e.toString()),
      ),
    );
  }

  void _openPreview(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _RichNoteMediaPreviewPage(
          value: value,
          isVideo: isVideo,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget media = ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.s12),
      child: _ResolvedMedia(
        value: value,
        isVideo: isVideo,
      ),
    );
    if (!isVideo) {
      media = GestureDetector(
        onTap: () => _openPreview(context),
        child: media,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
      child: Stack(
        children: [
          media,
          Positioned(
            top: 6,
            right: 6,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MediaOverlayButton(
                  icon: Icons.download_rounded,
                  tooltip: UserStorage.l10n.save,
                  onTap: () => _saveToDevice(context),
                ),
                const SizedBox(width: AppSpacing.s6),
                Builder(
                  builder: (btnCtx) => _MediaOverlayButton(
                    icon: Icons.share_outlined,
                    tooltip: UserStorage.l10n.shareAttachment,
                    onTap: () => _shareMedia(btnCtx),
                  ),
                ),
                if (editable && onRemove != null) ...[
                  const SizedBox(width: AppSpacing.s6),
                  _MediaOverlayButton(
                    icon: Icons.close,
                    tooltip: UserStorage.l10n.delete,
                    onTap: onRemove!,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MediaOverlayButton extends StatelessWidget {
  const _MediaOverlayButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.s6),
          decoration: const BoxDecoration(
            color: _viewerToolBg,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: AppControlSizes.iconSm,
            color: AppColors.cardBackground,
          ),
        ),
      ),
    );
  }
}

class _RichNoteMediaPreviewPage extends StatefulWidget {
  const _RichNoteMediaPreviewPage({
    required this.value,
    required this.isVideo,
  });

  final String value;
  final bool isVideo;

  @override
  State<_RichNoteMediaPreviewPage> createState() =>
      _RichNoteMediaPreviewPageState();
}

class _RichNoteMediaPreviewPageState extends State<_RichNoteMediaPreviewPage> {
  bool _exporting = false;
  late final Future<String> _resolvedUrlFuture =
      resolveRichNoteMediaUrl(widget.value);

  AssetData get _asset =>
      AssetData(type: widget.isVideo ? 'video' : 'image', url: widget.value);

  Future<void> _save() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    final result = await AttachmentExportService.saveToDevice(_asset);
    if (!mounted) return;
    result.when(
      onOk: (_) =>
          ToastHelper.showSuccess(context, UserStorage.l10n.saveSuccess),
      onError: (e, _) => ToastHelper.showError(
        context,
        UserStorage.l10n.saveFailed(e.toString()),
      ),
    );
    if (mounted) setState(() => _exporting = false);
  }

  Future<void> _share(BuildContext btnCtx) async {
    if (_exporting) return;
    final result = await AttachmentExportService.share(btnCtx, _asset);
    if (!mounted) return;
    result.when(
      onOk: (_) {},
      onError: (e, _) => ToastHelper.showError(
        context,
        UserStorage.l10n.operationFailed(e.toString()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _viewerBackdrop,
      body: FutureBuilder<String>(
        future: _resolvedUrlFuture,
        builder: (context, snapshot) {
          final resolvedUrl = snapshot.data ?? widget.value;
          return Stack(
            children: [
              Center(
                child: widget.isVideo
                    ? LocalVideo(url: resolvedUrl)
                    : PhotoView(
                        imageProvider:
                            LocalImage.provider(resolvedUrl, maxSide: 4096),
                        minScale: PhotoViewComputedScale.contained,
                        maxScale: PhotoViewComputedScale.covered * 4,
                        backgroundDecoration:
                            const BoxDecoration(color: _viewerBackdrop),
                      ),
              ),
              PositionedDirectional(
                top: 48,
                start: 16,
                child: IconButton(
                  style: IconButton.styleFrom(backgroundColor: _viewerButtonBg),
                  icon: const Icon(Icons.close, color: _viewerInk),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              PositionedDirectional(
                top: 48,
                end: 16,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      style: IconButton.styleFrom(
                          backgroundColor: _viewerButtonBg),
                      tooltip: UserStorage.l10n.save,
                      icon:
                          const Icon(Icons.download_rounded, color: _viewerInk),
                      onPressed: _exporting ? null : _save,
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Builder(
                      builder: (btnCtx) => IconButton(
                        style: IconButton.styleFrom(
                            backgroundColor: _viewerButtonBg),
                        tooltip: UserStorage.l10n.shareAttachment,
                        icon:
                            const Icon(Icons.share_outlined, color: _viewerInk),
                        onPressed: _exporting ? null : () => _share(btnCtx),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ResolvedMedia extends StatelessWidget {
  const _ResolvedMedia({required this.value, required this.isVideo});

  final String value;
  final bool isVideo;

  @override
  Widget build(BuildContext context) {
    if (!value.startsWith('fs://')) {
      return _mediaWidget(value);
    }
    return FutureBuilder<String>(
      future: () async {
        final userId = await UserStorage.getUserId();
        if (userId == null || userId.isEmpty) return value;
        return FileSystemService.convertFsToLocalHttp(value, userId);
      }(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(
            height: AppSpacing.s120,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }
        return _mediaWidget(snapshot.data!);
      },
    );
  }

  Widget _mediaWidget(String url) {
    if (isVideo) {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 260),
        child: LocalVideo(url: url),
      );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 320),
      child: LocalImage(
        url: url,
        fit: BoxFit.contain,
        width: double.infinity,
      ),
    );
  }
}

/// Builds the Quill style sheet from the current skin tokens so the read-only
/// view and the editor render the same typography.
fq.DefaultStyles buildRichNoteStyles(
  BuildContext context, {
  TextStyle? textStyle,
}) {
  final base = (textStyle ??
          AppTextStyles.size16.copyWith(
            color: AppColors.textPrimary,
            height: 1.6,
          ))
      .copyWith(decoration: TextDecoration.none);
  final baseColor = base.color ?? AppColors.textPrimary;
  const horizontal = fq.HorizontalSpacing(0, 0);

  fq.DefaultTextBlockStyle block(
    TextStyle style, {
    fq.VerticalSpacing gap = fq.VerticalSpacing.zero,
    fq.VerticalSpacing lineGap = fq.VerticalSpacing.zero,
    BoxDecoration? decoration,
  }) {
    return fq.DefaultTextBlockStyle(
      style,
      horizontal,
      gap,
      lineGap,
      decoration,
    );
  }

  final overrides = fq.DefaultStyles(
    paragraph: block(base),
    h1: block(
      AppTextStyles.size28.copyWith(
        color: baseColor,
        fontWeight: FontWeight.w700,
        height: 1.35,
      ),
      gap: const fq.VerticalSpacing(12, 4),
    ),
    h2: block(
      AppTextStyles.size24.copyWith(
        color: baseColor,
        fontWeight: FontWeight.w700,
        height: 1.35,
      ),
      gap: const fq.VerticalSpacing(10, 3),
    ),
    h3: block(
      AppTextStyles.size20.copyWith(
        color: baseColor,
        fontWeight: FontWeight.w700,
        height: 1.4,
      ),
      gap: const fq.VerticalSpacing(8, 2),
    ),
    h4: block(
      AppTextStyles.size18.copyWith(
        color: baseColor,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
    ),
    h5: block(
      AppTextStyles.size16.copyWith(
        color: baseColor,
        fontWeight: FontWeight.w600,
        height: 1.45,
      ),
    ),
    h6: block(
      AppTextStyles.size16.copyWith(
        color: baseColor,
        fontWeight: FontWeight.w600,
        height: 1.45,
      ),
    ),
    lineHeightNormal: block(base.copyWith(height: 1.4)),
    lineHeightTight: block(base.copyWith(height: 1.25)),
    lineHeightOneAndHalf: block(base.copyWith(height: 1.6)),
    lineHeightDouble: block(base.copyWith(height: 2)),
    bold: AppTextStyles.weightBold,
    italic: AppTextStyles.plain.copyWith(fontStyle: FontStyle.italic),
    underline:
        AppTextStyles.plain.copyWith(decoration: TextDecoration.underline),
    strikeThrough:
        AppTextStyles.plain.copyWith(decoration: TextDecoration.lineThrough),
    small: AppTextStyles.size12,
    sizeSmall: AppTextStyles.size10,
    sizeLarge: AppTextStyles.size18,
    sizeHuge: AppTextStyles.size22,
    inlineCode: fq.InlineCodeStyle(
      style: AppTextStyles.size14.copyWith(
        fontFamily: 'monospace',
        color: AppColors.primary,
      ),
      backgroundColor: AppColors.iconBgLight,
      radius: const Radius.circular(AppRadius.s4),
    ),
    link: AppTextStyles.plain.copyWith(
      color: AppColors.primary,
      decoration: TextDecoration.underline,
    ),
    placeHolder: block(base.copyWith(color: AppColors.textTertiary)),
    lists: fq.DefaultListBlockStyle(
      base,
      horizontal,
      const fq.VerticalSpacing(4, 0),
      const fq.VerticalSpacing(0, 4),
      null,
      null,
    ),
    quote: block(
      base.copyWith(
        color: AppColors.textSecondary,
        fontStyle: FontStyle.italic,
      ),
      gap: const fq.VerticalSpacing(6, 2),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: AppColors.primary, width: 3),
        ),
      ),
    ),
    code: block(
      AppTextStyles.size13.copyWith(
        fontFamily: 'monospace',
        color: baseColor,
        height: 1.45,
      ),
      gap: const fq.VerticalSpacing(6, 2),
      decoration: BoxDecoration(
        color: AppColors.iconBgLight,
        borderRadius: BorderRadius.circular(AppRadius.s8),
      ),
    ),
    indent: block(base, gap: const fq.VerticalSpacing(0, 4)),
    align: block(base),
    leading: block(base),
  );
  return fq.DefaultStyles.getInstance(context).merge(overrides);
}

bool _richSelectionHas(
  fq.QuillController controller,
  fq.Attribute attribute,
) {
  return controller.getSelectionStyle().attributes.containsKey(attribute.key);
}

void _toggleRichSelectionAttribute(
  fq.QuillController controller,
  fq.Attribute attribute,
) {
  final active = _richSelectionHas(controller, attribute);
  controller.formatSelection(
    active ? fq.Attribute.clone(attribute, null) : attribute,
  );
}

void _clearRichSelectionFormatting(fq.QuillController controller) {
  final attrs = <fq.Attribute>[
    fq.Attribute.clone(fq.Attribute.bold, null),
    fq.Attribute.clone(fq.Attribute.italic, null),
    fq.Attribute.clone(fq.Attribute.underline, null),
    fq.Attribute.clone(fq.Attribute.strikeThrough, null),
    fq.Attribute.clone(fq.Attribute.inlineCode, null),
    fq.Attribute.clone(fq.Attribute.color, null),
    fq.Attribute.clone(fq.Attribute.background, null),
    fq.Attribute.clone(fq.Attribute.link, null),
    fq.Attribute.clone(fq.Attribute.header, null),
    fq.Attribute.clone(fq.Attribute.list, null),
    fq.Attribute.clone(fq.Attribute.blockQuote, null),
    fq.Attribute.clone(fq.Attribute.codeBlock, null),
    fq.Attribute.clone(fq.Attribute.align, null),
    fq.Attribute.clone(fq.Attribute.indent, null),
  ];
  for (final attr in attrs) {
    controller.formatSelection(attr);
  }
}

/// Shared editable rich text widget used by quick notes, card editing and
/// summary editing. The body is borderless and uses the same typography as
/// [RichNoteView]; the formatting toolbar sits at the bottom of the editor
/// (or is rendered separately via [RichNoteToolbar] when the host needs it
/// fixed above the keyboard).
class RichNoteEditor extends StatefulWidget {
  const RichNoteEditor({
    super.key,
    required this.controller,
    this.hintText,
    this.autofocus = false,
    this.minHeight = 220,
    this.textStyle,
    this.showToolbar = true,
    this.onPickImage,
    this.onPickVideo,
    this.onChanged,
    this.onRemoveMedia,
  });

  final RichNoteController controller;
  final String? hintText;
  final bool autofocus;
  final double minHeight;
  final TextStyle? textStyle;
  final bool showToolbar;
  final VoidCallback? onPickImage;
  final VoidCallback? onPickVideo;
  final ValueChanged<String>? onChanged;
  final ValueChanged<RichNoteMedia>? onRemoveMedia;

  @override
  State<RichNoteEditor> createState() => _RichNoteEditorState();
}

class _RichNoteEditorState extends State<RichNoteEditor> {
  late final FocusNode _focusNode;
  late final ScrollController _scrollController;
  StreamSubscription<fq.DocChange>? _changeSubscription;
  fq.QuillController? _observedController;
  fq.Document? _observedDocument;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _scrollController = ScrollController();
    _attachListener();
  }

  void _attachListener() {
    final quill = widget.controller.quill;
    _observedController = quill;
    _observedDocument = quill.document;
    _changeSubscription = _observedDocument!.changes.listen((_) {
      widget.onChanged?.call(widget.controller.markdown);
    });
    quill.addListener(_handleControllerNotify);
  }

  void _detachListener() {
    _changeSubscription?.cancel();
    _changeSubscription = null;
    _observedController?.removeListener(_handleControllerNotify);
    _observedController = null;
    _observedDocument = null;
  }

  void _handleControllerNotify() {
    final doc = widget.controller.quill.document;
    if (identical(doc, _observedDocument)) return;
    // The whole document was swapped (e.g. media paths rewritten after save).
    // Re-subscribe to the new document without reporting a user edit.
    _changeSubscription?.cancel();
    _observedDocument = doc;
    _changeSubscription = doc.changes.listen((_) {
      widget.onChanged?.call(widget.controller.markdown);
    });
  }

  @override
  void didUpdateWidget(covariant RichNoteEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _detachListener();
      _attachListener();
    }
  }

  @override
  void dispose() {
    _detachListener();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Widget _selectionAction({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
    bool active = false,
  }) {
    return IconButton(
      tooltip: tooltip.isEmpty ? null : tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.all(AppSpacing.s6),
      constraints: const BoxConstraints(
        minWidth: AppSpacing.s36,
        minHeight: AppSpacing.s36,
      ),
      icon: Icon(
        icon,
        size: AppControlSizes.iconMd,
        color: active ? AppColors.primary : AppColors.textSecondary,
      ),
    );
  }

  Widget _buildSelectionToolbar(
    BuildContext context,
    fq.QuillRawEditorState rawEditorState,
  ) {
    final l10n = UserStorage.l10n;
    final controller = widget.controller.quill;
    final children = <Widget>[];
    final selection = controller.selection;
    final hasSelection = selection.isValid && !selection.isCollapsed;
    if (hasSelection) {
      children.addAll([
        _selectionAction(
          icon: Icons.format_bold,
          tooltip: l10n.cardEditBold,
          active: _richSelectionHas(controller, fq.Attribute.bold),
          onPressed: () =>
              _toggleRichSelectionAttribute(controller, fq.Attribute.bold),
        ),
        _selectionAction(
          icon: Icons.format_italic,
          tooltip: l10n.cardEditItalic,
          active: _richSelectionHas(controller, fq.Attribute.italic),
          onPressed: () =>
              _toggleRichSelectionAttribute(controller, fq.Attribute.italic),
        ),
        _selectionAction(
          icon: Icons.format_underlined,
          tooltip: l10n.richNoteUnderline,
          active: _richSelectionHas(controller, fq.Attribute.underline),
          onPressed: () =>
              _toggleRichSelectionAttribute(controller, fq.Attribute.underline),
        ),
        _selectionAction(
          icon: Icons.strikethrough_s,
          tooltip: l10n.cardEditStrike,
          active: _richSelectionHas(controller, fq.Attribute.strikeThrough),
          onPressed: () => _toggleRichSelectionAttribute(
            controller,
            fq.Attribute.strikeThrough,
          ),
        ),
        _selectionAction(
          icon: Icons.format_clear,
          tooltip: l10n.richNoteClearFormatting,
          onPressed: () => _clearRichSelectionFormatting(controller),
        ),
      ]);
    }
    for (final item in rawEditorState.contextMenuButtonItems) {
      final onPressed = item.onPressed;
      if (onPressed == null) continue;
      final icon = switch (item.type) {
        ContextMenuButtonType.cut => Icons.content_cut,
        ContextMenuButtonType.copy => Icons.content_copy,
        ContextMenuButtonType.paste => Icons.content_paste,
        ContextMenuButtonType.selectAll => Icons.select_all,
        ContextMenuButtonType.delete => Icons.delete_outline,
        ContextMenuButtonType.lookUp => Icons.search,
        ContextMenuButtonType.searchWeb => Icons.travel_explore,
        ContextMenuButtonType.share => Icons.share_outlined,
        _ => null,
      };
      if (icon != null) {
        children.add(
          _selectionAction(
            icon: icon,
            tooltip: item.label ?? '',
            onPressed: onPressed,
          ),
        );
      } else if (item.label != null && item.label!.isNotEmpty) {
        children.add(
          TextButton(onPressed: onPressed, child: Text(item.label!)),
        );
      }
    }
    if (children.isEmpty) return const SizedBox.shrink();
    return TextFieldTapRegion(
      child: AdaptiveTextSelectionToolbar(
        anchors: rawEditorState.contextMenuAnchors,
        children: children,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller.quill;
    return LayoutBuilder(
      builder: (context, constraints) {
        final boundedHeight = constraints.hasBoundedHeight;
        final editor = fq.QuillEditor(
          controller: controller,
          focusNode: _focusNode,
          scrollController: _scrollController,
          config: fq.QuillEditorConfig(
            scrollable: boundedHeight,
            expands: false,
            autoFocus: widget.autofocus,
            padding: EdgeInsets.zero,
            placeholder: widget.hintText,
            customStyles: buildRichNoteStyles(
              context,
              textStyle: widget.textStyle,
            ),
            // ignore: experimental_member_use
            characterShortcutEvents: fq.standardCharactersShortcutEvents,
            // ignore: experimental_member_use
            spaceShortcutEvents: fq.standardSpaceShorcutEvents,
            contextMenuBuilder: _buildSelectionToolbar,
            embedBuilders: [
              RichNoteImageEmbedBuilder(
                editable: true,
                onRemove: widget.onRemoveMedia,
              ),
              RichNoteVideoEmbedBuilder(
                editable: true,
                onRemove: widget.onRemoveMedia,
              ),
            ],
          ),
        );
        return Column(
          mainAxisSize: boundedHeight ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (boundedHeight)
              Expanded(child: editor)
            else
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: widget.minHeight),
                child: editor,
              ),
            if (widget.showToolbar) ...[
              Divider(height: 1, color: AppColors.border),
              RichNoteToolbar(
                controller: widget.controller,
                onPickImage: widget.onPickImage,
                onPickVideo: widget.onPickVideo,
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Bottom formatting bar for rich notes: a compact quick-action row plus an
/// expandable secondary panel with the remaining formatting options. Designed
/// to sit directly above the keyboard (or at the bottom of the screen).
class RichNoteToolbar extends StatefulWidget {
  const RichNoteToolbar({
    super.key,
    required this.controller,
    this.onPickImage,
    this.onPickVideo,
  });

  final RichNoteController controller;
  final VoidCallback? onPickImage;
  final VoidCallback? onPickVideo;

  @override
  State<RichNoteToolbar> createState() => _RichNoteToolbarState();
}

class _RichNoteToolbarState extends State<RichNoteToolbar> {
  bool _expanded = false;

  static const _textColors = <String?>[
    null,
    '#1F2937',
    '#DC2626',
    '#EA580C',
    '#16A34A',
    '#2563EB',
    '#7C3AED',
  ];

  static const _highlightColors = <String?>[
    null,
    '#FEF08A',
    '#FED7AA',
    '#BBF7D0',
    '#BFDBFE',
    '#E9D5FF',
    '#FECDD3',
  ];

  fq.QuillController get _quill => widget.controller.quill;

  void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  Widget _barButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
    bool active = false,
    double height = AppSpacing.s48,
  }) {
    final color = onPressed == null
        ? AppColors.textTertiary.withValues(alpha: 0.4)
        : (active ? AppColors.primary : AppColors.textSecondary);
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onPressed,
        radius: AppSpacing.s24,
        child: SizedBox(
          height: height,
          child: Center(
            child: Icon(icon, size: AppControlSizes.iconLg, color: color),
          ),
        ),
      ),
    );
  }

  Widget _panelButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
    bool active = false,
  }) {
    return SizedBox(
      width: AppSpacing.s40,
      child: _barButton(
        icon: icon,
        tooltip: tooltip,
        onPressed: onPressed,
        active: active,
        height: AppSpacing.s40,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = UserStorage.l10n;
    return AnimatedBuilder(
      animation: _quill,
      builder: (context, _) {
        final attributes = _quill.getSelectionStyle().attributes;
        final headerValue = attributes[fq.Attribute.header.key]?.value;
        final listValue = attributes[fq.Attribute.list.key]?.value;
        final checklistActive = listValue == fq.Attribute.unchecked.value ||
            listValue == fq.Attribute.checked.value;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_expanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s8,
                  AppSpacing.s8,
                  AppSpacing.s8,
                  0,
                ),
                child: Wrap(
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s4,
                  children: _buildMorePanel(attributes),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: _barButton(
                    icon: Icons.keyboard_arrow_down,
                    tooltip: l10n.richNoteHideKeyboard,
                    onPressed: _dismissKeyboard,
                  ),
                ),
                if (widget.onPickImage != null)
                  Expanded(
                    child: _barButton(
                      icon: Icons.image_outlined,
                      tooltip: l10n.quickNoteAddImage,
                      onPressed: widget.onPickImage,
                    ),
                  ),
                if (widget.onPickVideo != null)
                  Expanded(
                    child: _barButton(
                      icon: Icons.videocam_outlined,
                      tooltip: l10n.quickNoteAddVideo,
                      onPressed: widget.onPickVideo,
                    ),
                  ),
                Expanded(
                    child:
                        _buildHeadingMenu(headerValue, l10n.cardEditHeading)),
                Expanded(child: _buildListMenu(listValue, l10n.richNoteList)),
                Expanded(
                  child: _barButton(
                    icon: Icons.checklist,
                    tooltip: l10n.cardEditChecklist,
                    active: checklistActive,
                    onPressed: () => _toggleBlock(
                      fq.Attribute.unchecked,
                      active: checklistActive,
                    ),
                  ),
                ),
                Expanded(
                  child: _barButton(
                    icon: _expanded ? Icons.expand_more : Icons.more_horiz,
                    tooltip: l10n.richNoteMoreFormats,
                    active: _expanded,
                    onPressed: () => setState(() => _expanded = !_expanded),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  List<Widget> _buildMorePanel(Map<String, fq.Attribute> attributes) {
    final l10n = UserStorage.l10n;
    final alignValue = attributes[fq.Attribute.align.key]?.value;
    return [
      _panelButton(
        icon: Icons.undo,
        tooltip: l10n.cardEditUndo,
        onPressed: _quill.hasUndo ? _quill.undo : null,
      ),
      _panelButton(
        icon: Icons.redo,
        tooltip: l10n.cardEditRedo,
        onPressed: _quill.hasRedo ? _quill.redo : null,
      ),
      _panelButton(
        icon: Icons.format_bold,
        tooltip: l10n.cardEditBold,
        active: _richSelectionHas(_quill, fq.Attribute.bold),
        onPressed: () =>
            _toggleRichSelectionAttribute(_quill, fq.Attribute.bold),
      ),
      _panelButton(
        icon: Icons.format_italic,
        tooltip: l10n.cardEditItalic,
        active: _richSelectionHas(_quill, fq.Attribute.italic),
        onPressed: () =>
            _toggleRichSelectionAttribute(_quill, fq.Attribute.italic),
      ),
      _panelButton(
        icon: Icons.format_underlined,
        tooltip: l10n.richNoteUnderline,
        active: _richSelectionHas(_quill, fq.Attribute.underline),
        onPressed: () =>
            _toggleRichSelectionAttribute(_quill, fq.Attribute.underline),
      ),
      _panelButton(
        icon: Icons.strikethrough_s,
        tooltip: l10n.cardEditStrike,
        active: _richSelectionHas(_quill, fq.Attribute.strikeThrough),
        onPressed: () => _toggleRichSelectionAttribute(
          _quill,
          fq.Attribute.strikeThrough,
        ),
      ),
      _panelButton(
        icon: Icons.code,
        tooltip: l10n.richNoteInlineCode,
        active: _richSelectionHas(_quill, fq.Attribute.inlineCode),
        onPressed: () =>
            _toggleRichSelectionAttribute(_quill, fq.Attribute.inlineCode),
      ),
      _buildColorMenu(
        icon: Icons.format_color_text,
        tooltip: l10n.richNoteTextColor,
        active: attributes.containsKey(fq.Attribute.color.key),
        colors: _textColors,
        attributeFactory: (hex) => hex == null
            ? fq.Attribute.clone(fq.Attribute.color, null)
            : fq.ColorAttribute(hex),
      ),
      _buildColorMenu(
        icon: Icons.format_color_fill,
        tooltip: l10n.richNoteHighlight,
        active: attributes.containsKey(fq.Attribute.background.key),
        colors: _highlightColors,
        attributeFactory: (hex) => hex == null
            ? fq.Attribute.clone(fq.Attribute.background, null)
            : fq.BackgroundAttribute(hex),
      ),
      _panelButton(
        icon: Icons.link,
        tooltip: l10n.richNoteLink,
        active: attributes.containsKey(fq.Attribute.link.key),
        onPressed: () => _insertOrEditLink(attributes),
      ),
      _panelButton(
        icon: Icons.format_clear,
        tooltip: l10n.richNoteClearFormatting,
        onPressed: () => _clearRichSelectionFormatting(_quill),
      ),
      _panelButton(
        icon: Icons.format_quote,
        tooltip: l10n.cardEditQuote,
        active: attributes.containsKey(fq.Attribute.blockQuote.key),
        onPressed: () => _toggleBlock(
          fq.Attribute.blockQuote,
          active: attributes.containsKey(fq.Attribute.blockQuote.key),
        ),
      ),
      _panelButton(
        icon: Icons.integration_instructions_outlined,
        tooltip: l10n.richNoteCodeBlock,
        active: attributes.containsKey(fq.Attribute.codeBlock.key),
        onPressed: () => _toggleBlock(
          fq.Attribute.codeBlock,
          active: attributes.containsKey(fq.Attribute.codeBlock.key),
        ),
      ),
      _buildAlignMenu(alignValue),
      _panelButton(
        icon: Icons.format_indent_increase,
        tooltip: l10n.cardEditIndent,
        onPressed: () => _quill.indentSelection(true),
      ),
      _panelButton(
        icon: Icons.format_indent_decrease,
        tooltip: l10n.cardEditOutdent,
        onPressed: () => _quill.indentSelection(false),
      ),
    ];
  }

  Widget _buildHeadingMenu(dynamic headerValue, String tooltip) {
    final l10n = UserStorage.l10n;
    final current = headerValue is int ? headerValue : 0;
    return PopupMenuButton<int>(
      tooltip: tooltip,
      initialValue: current,
      onSelected: (level) {
        final attr = switch (level) {
          1 => fq.Attribute.h1,
          2 => fq.Attribute.h2,
          3 => fq.Attribute.h3,
          _ => fq.Attribute.clone(fq.Attribute.header, null),
        };
        _quill.formatSelection(attr);
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 0, child: Text(l10n.richNoteParagraphNormal)),
        const PopupMenuItem(
            value: 1, child: Text('H1')), // health-guard: allow 通用标题级别标记
        const PopupMenuItem(
            value: 2, child: Text('H2')), // health-guard: allow 通用标题级别标记
        const PopupMenuItem(
            value: 3, child: Text('H3')), // health-guard: allow 通用标题级别标记
      ],
      child: SizedBox(
        height: AppSpacing.s48,
        child: Center(
          child: Icon(
            Icons.title,
            size: AppControlSizes.iconLg,
            color: current > 0 ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildListMenu(dynamic listValue, String tooltip) {
    final l10n = UserStorage.l10n;
    final isBullet = listValue == fq.Attribute.ul.value;
    final isNumbered = listValue == fq.Attribute.ol.value;
    final active = isBullet || isNumbered;
    final icon =
        isNumbered ? Icons.format_list_numbered : Icons.format_list_bulleted;
    return PopupMenuButton<String>(
      tooltip: tooltip,
      onSelected: (value) {
        if (value == 'bullet') {
          _toggleBlock(fq.Attribute.ul, active: isBullet);
        } else if (value == 'numbered') {
          _toggleBlock(fq.Attribute.ol, active: isNumbered);
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'bullet',
          child: Row(
            children: [
              const Icon(Icons.format_list_bulleted, size: AppControlSizes.s18),
              const SizedBox(width: AppSpacing.s8),
              Text(l10n.cardEditBulletList),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'numbered',
          child: Row(
            children: [
              const Icon(Icons.format_list_numbered, size: AppControlSizes.s18),
              const SizedBox(width: AppSpacing.s8),
              Text(l10n.cardEditNumberedList),
            ],
          ),
        ),
      ],
      child: SizedBox(
        height: AppSpacing.s48,
        child: Center(
          child: Icon(
            icon,
            size: AppControlSizes.iconLg,
            color: active ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildAlignMenu(dynamic alignValue) {
    final l10n = UserStorage.l10n;
    final icon = switch (alignValue) {
      'center' => Icons.format_align_center,
      'right' => Icons.format_align_right,
      _ => Icons.format_align_left,
    };
    return PopupMenuButton<String>(
      tooltip: l10n.richNoteAlign,
      initialValue: alignValue is String ? alignValue : 'left',
      onSelected: (value) {
        final attr = switch (value) {
          'center' => fq.Attribute.centerAlignment,
          'right' => fq.Attribute.rightAlignment,
          _ => fq.Attribute.clone(fq.Attribute.align, null),
        };
        _quill.formatSelection(attr);
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'left',
          child: Row(
            children: [
              const Icon(Icons.format_align_left, size: AppControlSizes.s18),
              const SizedBox(width: AppSpacing.s8),
              Text(l10n.richNoteAlignLeft),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'center',
          child: Row(
            children: [
              const Icon(Icons.format_align_center, size: AppControlSizes.s18),
              const SizedBox(width: AppSpacing.s8),
              Text(l10n.richNoteAlignCenter),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'right',
          child: Row(
            children: [
              const Icon(Icons.format_align_right, size: AppControlSizes.s18),
              const SizedBox(width: AppSpacing.s8),
              Text(l10n.richNoteAlignRight),
            ],
          ),
        ),
      ],
      child: SizedBox(
        width: AppSpacing.s40,
        height: AppSpacing.s40,
        child: Icon(
          icon,
          size: AppControlSizes.iconLg,
          color:
              alignValue != null ? AppColors.primary : AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildColorMenu({
    required IconData icon,
    required String tooltip,
    required bool active,
    required List<String?> colors,
    required fq.Attribute Function(String? hex) attributeFactory,
  }) {
    return PopupMenuButton<String>(
      tooltip: tooltip,
      onSelected: (value) {
        _quill.formatSelection(
          attributeFactory(value.isEmpty ? null : value),
        );
      },
      itemBuilder: (_) => [
        PopupMenuItem<String>(
          value: '',
          child: Row(
            children: [
              const Icon(Icons.format_color_reset_outlined,
                  size: AppControlSizes.s18),
              const SizedBox(width: AppSpacing.s8),
              Text(UserStorage.l10n.resetButton),
            ],
          ),
        ),
        ...colors.whereType<String>().map((hex) {
          final color = Color(int.parse(hex.replaceFirst('#', '0xFF')));
          return PopupMenuItem<String>(
            value: hex,
            child: Row(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                ),
                const SizedBox(width: AppSpacing.s10),
                Text(hex),
              ],
            ),
          );
        }),
      ],
      child: SizedBox(
        width: AppSpacing.s40,
        height: AppSpacing.s40,
        child: Icon(
          icon,
          size: AppControlSizes.iconLg,
          color: active ? AppColors.primary : AppColors.textSecondary,
        ),
      ),
    );
  }

  Future<void> _insertOrEditLink(Map<String, fq.Attribute> attributes) async {
    final l10n = UserStorage.l10n;
    final selection = _quill.selection;
    final selectedText = selection.isValid && !selection.isCollapsed
        ? _quill.document.getPlainText(
            selection.start,
            selection.end - selection.start,
          )
        : '';
    final existingUrl = attributes[fq.Attribute.link.key]?.value?.toString();
    final textCtrl = TextEditingController(text: selectedText);
    final urlCtrl = TextEditingController(text: existingUrl ?? 'https://');
    final result = await showDialog<({String text, String url})>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.richNoteLink),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: textCtrl,
              decoration: InputDecoration(
                labelText: l10n.richNoteLinkTextLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.s12),
            TextField(
              controller: urlCtrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'URL', // health-guard: allow URL 通用缩写
                hintText: 'https://example.com', // health-guard: allow 链接示例，不翻译
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          if (existingUrl != null)
            TextButton(
              onPressed: () =>
                  Navigator.pop(ctx, (text: selectedText, url: '')),
              child: Text(UserStorage.l10n.delete),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(UserStorage.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              ctx,
              (text: textCtrl.text.trim(), url: urlCtrl.text.trim()),
            ),
            child: Text(UserStorage.l10n.save),
          ),
        ],
      ),
    );
    textCtrl.dispose();
    urlCtrl.dispose();
    if (result == null) return;
    if (result.url.isEmpty) {
      _quill.formatSelection(fq.Attribute.clone(fq.Attribute.link, null));
      return;
    }
    final display = result.text.isEmpty ? result.url : result.text;
    final start =
        selection.isValid ? selection.start : _quill.document.length - 1;
    final length = selection.isValid ? selection.end - selection.start : 0;
    _quill.replaceText(
      start,
      length,
      display,
      TextSelection(baseOffset: start, extentOffset: start + display.length),
    );
    _quill.formatText(
      start,
      display.length,
      fq.LinkAttribute(result.url),
    );
  }

  void _toggleBlock(
    fq.Attribute attribute, {
    required bool active,
  }) {
    _quill.formatSelection(
      active ? fq.Attribute.clone(attribute, null) : attribute,
    );
  }
}

/// Read-only rich view.
class RichNoteView extends StatefulWidget {
  const RichNoteView({
    super.key,
    required this.markdown,
    this.richJson,
    this.textStyle,
  });

  final String markdown;
  final String? richJson;
  final TextStyle? textStyle;

  @override
  State<RichNoteView> createState() => _RichNoteViewState();
}

class _RichNoteViewState extends State<RichNoteView> {
  late fq.QuillController _controller;
  late FocusNode _focusNode;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _scrollController = ScrollController();
    _controller = _buildController();
  }

  fq.QuillController _buildController() {
    final doc = (widget.richJson != null && widget.richJson!.trim().isNotEmpty)
        ? RichNoteCodec.documentFromJson(widget.richJson)
        : RichNoteCodec.documentFromMarkdown(widget.markdown);
    return fq.QuillController(
      document: doc,
      selection: const TextSelection.collapsed(offset: 0),
    )..readOnly = true;
  }

  @override
  void didUpdateWidget(covariant RichNoteView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.markdown != widget.markdown ||
        oldWidget.richJson != widget.richJson) {
      _controller.dispose();
      _controller = _buildController();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return fq.QuillEditor(
      controller: _controller,
      focusNode: _focusNode,
      scrollController: _scrollController,
      config: fq.QuillEditorConfig(
        scrollable: false,
        expands: false,
        padding: EdgeInsets.zero,
        customStyles: buildRichNoteStyles(
          context,
          textStyle: widget.textStyle,
        ),
        embedBuilders: const [
          RichNoteImageEmbedBuilder(),
          RichNoteVideoEmbedBuilder(),
        ],
      ),
    );
  }
}

/// Convenience helper to resolve a media reference for external callers.
Future<String> resolveRichNoteMediaUrl(String value) async {
  if (!value.startsWith('fs://')) return value;
  final userId = await UserStorage.getUserId();
  if (userId == null || userId.isEmpty) return value;
  return FileSystemService.convertFsToLocalHttp(value, userId);
}
