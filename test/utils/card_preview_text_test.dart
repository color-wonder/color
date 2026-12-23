import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:color/utils/card_preview_text.dart';

void main() {
  test('keeps one blank line per paragraph and trims trailing spaces', () {
    const raw = '12:22 第一条\n\n\n\n18:01  ';

    expect(compactCardPreviewText(raw), '12:22 第一条\n\n18:01');
  });

  test('normalizes CRLF and collapses whitespace-only lines', () {
    expect(
      compactCardPreviewText('第一行\n  \n第二行\r\n'),
      '第一行\n\n第二行',
    );
    expect(
      compactCardPreviewText('第一行\r\n  \r\n\r\n第二行\r\n'),
      '第一行\n\n第二行',
    );
  });

  test('drops leading and trailing blank lines', () {
    expect(compactCardPreviewText('\n\n正文\n\n\n'), '正文');
  });

  test('prefers plain text from rich delta json', () {
    final rich = jsonEncode([
      {'insert': '第一行\n'},
      {'insert': '\n'},
      {'insert': '18:01\n'},
    ]);

    expect(richContentPreviewText(rich), '第一行\n\n18:01');
  });

  test('returns null for invalid rich content', () {
    expect(richContentPreviewText(null), isNull);
    expect(richContentPreviewText('not-json'), isNull);
    expect(richContentPreviewText('{}'), isNull);
  });
}
