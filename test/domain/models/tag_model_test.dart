import 'package:flutter_test/flutter_test.dart';
import 'package:color/domain/models/tag_model.dart';

void main() {
  group('normalizeTagName', () {
    test('trims whitespace and strips leading hashes', () {
      expect(normalizeTagName('  ##work  '), 'work');
      expect(normalizeTagName('#'), '');
      expect(normalizeTagName('  '), '');
    });

    test('keeps non-ASCII names intact', () {
      expect(normalizeTagName('#每时统计'), '每时统计');
    });
  });

  group('normalizeTagList', () {
    test('normalizes, drops empties and deduplicates case-insensitively', () {
      expect(
        normalizeTagList(['#work', ' Work ', 'TRIP', '#trip', '', '#']),
        ['work', 'TRIP'],
      );
    });

    test('handles null', () {
      expect(normalizeTagList(null), isEmpty);
    });
  });

  group('displayTagName', () {
    test('shows exactly one hash', () {
      expect(displayTagName('#work'), '#work');
      expect(displayTagName('work'), '#work');
      expect(displayTagName('每时统计'), '#每时统计');
      expect(displayTagName('#'), '');
    });
  });

  group('TagModel', () {
    test('normalizes name from constructor and JSON', () {
      expect(TagModel(name: ' #work ').name, 'work');
      expect(
        TagModel.fromJson({'name': '#每时统计', 'icon': '⏱'}),
        isA<TagModel>().having((tag) => tag.name, 'name', '每时统计'),
      );
    });
  });

  group('renameHashtagInText', () {
    test('renames only the exact hashtag token', () {
      const text = '今天#工作#工作台 和 ＃工作 还有 \\#工作';
      expect(
        renameHashtagInText(text, '工作', '项目'),
        '今天#项目#工作台 和 ＃项目 还有 \\#项目',
      );
      expect(renameHashtagInText('##工作', '工作', '项目'), '##工作');
      expect(renameHashtagInText('没有标签', '工作', '项目'), '没有标签');
    });
  });

  group('removeHashtagFromText', () {
    test('removes the exact hashtag token and keeps neighbours', () {
      expect(
        removeHashtagFromText('今天 #工作 完成 #工作台', '工作'),
        '今天  完成 #工作台',
      );
      expect(removeHashtagFromText('＃工作', '工作'), '');
      expect(removeHashtagFromText('##工作', '工作'), '##工作');
    });
  });
}
