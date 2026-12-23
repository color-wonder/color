import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' as fq;
import 'package:flutter_test/flutter_test.dart';
import 'package:color/ui/core/widgets/rich_note_editor.dart';
import 'package:color/utils/hourly_stats_entry.dart';

void main() {
  test('parses and serializes markdown', () {
    final controller = RichNoteController.fromMarkdown(
      initialMarkdown: '# Title\n\n**bold**\n\n- item',
    );
    final markdown = controller.markdown;
    expect(markdown, contains('# Title'));
    expect(markdown, contains('bold'));
    expect(markdown, contains('item'));
    expect(controller.plainText, contains('Title'));
  });

  test('inserts image and video embeds and roundtrips rich json', () {
    final controller = RichNoteController.fromMarkdown(initialMarkdown: 'Body');
    controller.insertMedia('fs://image.png', video: false);
    controller.insertMedia('fs://video.mp4', video: true);

    expect(controller.media.map((item) => item.path), [
      'fs://image.png',
      'fs://video.mp4',
    ]);
    expect(controller.media.map((item) => item.isVideo), [false, true]);
    expect(controller.markdown, contains('fs://image.png'));
    expect(controller.markdown, contains('video://'));
    expect(controller.markdownWithoutMedia, isNot(contains('fs://image.png')));
    expect(controller.markdownWithoutMedia, isNot(contains('video://')));

    final restored = RichNoteController.fromMarkdown(
      initialJson: controller.richJson,
    );
    expect(restored.media.length, 2);
    expect(restored.plainText, contains('Body'));
    restored.dispose();
    controller.dispose();
  });

  test('polishing keeps existing media embeds', () {
    final controller = RichNoteController.fromMarkdown(initialMarkdown: 'old');
    controller.insertMedia('fs://image.png', video: false);
    controller.insertMedia('fs://video.mp4', video: true);

    controller.applyPolishedText('new polished text');

    expect(controller.plainText, contains('new polished text'));
    expect(controller.media.length, 2);
    controller.dispose();
  });

  test('restoreRichJson keeps the caret when the document is rewritten', () {
    final controller = RichNoteController.fromMarkdown(
      initialMarkdown: 'first line\nsecond line',
    );
    final json = controller.richJson;
    controller.quill.updateSelection(
      const TextSelection.collapsed(offset: 3),
      fq.ChangeSource.local,
    );

    controller.restoreRichJson(json);

    expect(controller.quill.selection.baseOffset, 3);
    expect(controller.quill.selection.extentOffset, 3);
    controller.dispose();
  });

  testWidgets('renders Chinese markdown content in an unbounded list',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: RichNoteView(
              markdown: '**时间概览**\n\n当天仅有一条记录。',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final size = tester.getSize(find.byType(RichNoteView));
    expect(size.height, greaterThan(0));
  });

  test('undo and redo restore deleted media embeds', () {
    const initialJson =
        '[{"insert":"Note\\n"},{"insert":{"image":"/tmp/photo.jpg"}},{"insert":"\\n"},{"insert":{"video":"/tmp/clip.mp4"}},{"insert":"\\n"}]';
    final controller =
        RichNoteController.fromMarkdown(initialJson: initialJson);
    expect(controller.media.length, 2);

    // Simulate deleting the video embed via QuillController.replaceText.
    final deltaOps = controller.quill.document.toDelta().toJson();
    var videoOffset = 0;
    for (final op in deltaOps) {
      final insert = op['insert'];
      if (insert is Map && insert.containsKey(fq.BlockEmbed.videoType)) {
        break;
      }
      videoOffset += insert is String ? insert.length : 1;
    }
    controller.quill.replaceText(
      videoOffset,
      1,
      '',
      TextSelection.collapsed(offset: videoOffset),
    );
    expect(controller.media.length, 1);
    expect(controller.quill.hasUndo, isTrue);

    controller.quill.undo();
    expect(controller.media.length, 2);
    expect(controller.media.last.path, '/tmp/clip.mp4');

    controller.quill.redo();
    expect(controller.media.length, 1);
    controller.dispose();
  });

  test('appendPrompt adds a blank line then the time at the end with caret',
      () {
    final controller =
        RichNoteController.fromMarkdown(initialMarkdown: 'First line');
    final caret = controller.appendPrompt('10:02 ');
    expect(controller.quill.document.toPlainText(), 'First line\n\n10:02 \n');
    expect(caret, 'First line\n\n10:02 '.length);
    expect(controller.quill.selection.baseOffset, caret);
    expect(controller.quill.selection.isCollapsed, isTrue);

    controller.quill.replaceText(
      caret,
      0,
      '开会',
      TextSelection.collapsed(offset: caret + 2),
    );
    expect(
      controller.quill.document.toPlainText(),
      'First line\n\n10:02 开会\n',
    );
    controller.dispose();
  });

  test('appendPrompt keeps a trailing standalone tag line at the bottom', () {
    final controller = RichNoteController.fromMarkdown(
      initialMarkdown: '09:00 写周报\n#每时统计',
    );
    final caret = controller.appendPrompt(
      '10:02 ',
      shouldKeepLastLine: isStandaloneHourlyStatsTagLine,
    );
    expect(
      controller.quill.document.toPlainText(),
      '09:00 写周报\n\n10:02 \n#每时统计\n',
    );
    expect(caret, '09:00 写周报\n\n10:02 '.length);
    expect(controller.quill.selection.baseOffset, caret);

    controller.quill.replaceText(
      caret,
      0,
      '开会',
      TextSelection.collapsed(offset: caret + 2),
    );
    expect(
      controller.quill.document.toPlainText(),
      '09:00 写周报\n\n10:02 开会\n#每时统计\n',
    );
    controller.dispose();
  });

  test('appendPrompt keeps rich formatting', () {
    final controller = RichNoteController.fromMarkdown(
      initialMarkdown: '**bold** text\n#每时统计',
    );
    final caret = controller.appendPrompt(
      '10:02 ',
      shouldKeepLastLine: isStandaloneHourlyStatsTagLine,
    );
    final text = controller.quill.document.toPlainText();
    expect(text, contains('10:02 '));
    expect(text.trimRight(), endsWith('#每时统计'));
    expect(controller.markdownWithoutMedia, contains('**bold**'));
    expect(controller.markdownWithoutMedia, contains('#每时统计'));
    expect(controller.quill.selection.baseOffset, caret);
    controller.dispose();
  });

  test('appendPrompt keeps media embeds', () {
    final controller = RichNoteController.fromMarkdown(
      initialMarkdown: '09:00 写周报\n#每时统计',
    );
    controller.insertMedia('fs://image.png', video: false);
    final caret = controller.appendPrompt(
      '10:02 ',
      shouldKeepLastLine: isStandaloneHourlyStatsTagLine,
    );
    final text = controller.quill.document.toPlainText();
    expect(text, contains('10:02 '));
    expect(text.trimRight(), endsWith('#每时统计'));
    expect(controller.media.single.path, 'fs://image.png');
    expect(controller.richJson, contains('fs://image.png'));
    expect(controller.markdownWithoutMedia, contains('#每时统计'));
    expect(controller.quill.selection.baseOffset, caret);
    controller.dispose();
  });

  test('appendPrompt handles tag-only and empty documents', () {
    final onlyTag = RichNoteController.fromMarkdown(initialMarkdown: '#每时统计');
    final caret = onlyTag.appendPrompt(
      '10:02 ',
      shouldKeepLastLine: isStandaloneHourlyStatsTagLine,
    );
    expect(onlyTag.quill.document.toPlainText(), '10:02 \n#每时统计\n');
    expect(caret, 6);
    onlyTag.dispose();

    final empty = RichNoteController.fromMarkdown(initialMarkdown: '');
    final emptyCaret = empty.appendPrompt('10:02 ');
    expect(empty.quill.document.toPlainText(), '10:02 \n');
    expect(emptyCaret, 6);
    expect(empty.quill.selection.baseOffset, 6);
    empty.dispose();
  });

  test('fromPlainText keeps trailing spaces and line breaks exactly', () {
    final controller = RichNoteController.fromPlainText('09:05 \n#每时统计');
    expect(controller.quill.document.toPlainText(), '09:05 \n#每时统计\n');
    controller.setCaretOffset(6);
    expect(controller.quill.selection.baseOffset, 6);
    controller.quill.replaceText(
      6,
      0,
      '开会',
      const TextSelection.collapsed(offset: 8),
    );
    expect(controller.quill.document.toPlainText(), '09:05 开会\n#每时统计\n');
    controller.dispose();
  });

  test('plain lines serialize and roundtrip without adding blank lines', () {
    const source = '12:22 第一条\n18:01\n#每时统计';
    final doc = RichNoteCodec.documentFromMarkdown(source);
    final markdown = RichNoteCodec.toMarkdown(doc);
    expect(markdown, source);

    final again = RichNoteCodec.documentFromMarkdown(markdown);
    expect(RichNoteCodec.toMarkdown(again), source);
    expect(again.toPlainText().trimRight(), source);
  });

  test('setCaretOffset clamps to the document', () {
    final controller = RichNoteController.fromMarkdown(initialMarkdown: 'abc');
    controller.setCaretOffset(999);
    expect(
      controller.quill.selection.baseOffset,
      controller.quill.document.length - 1,
    );
    controller.setCaretOffset(-5);
    expect(controller.quill.selection.baseOffset, 0);
    controller.dispose();
  });
}
