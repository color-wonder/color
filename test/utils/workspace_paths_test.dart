import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:color/utils/collection_utils.dart';
import 'package:color/utils/date_util.dart';
import 'package:color/utils/workspace_paths.dart';

void main() {
  test('assetsDirForUser builds the workspace Facts/assets layout', () {
    expect(
      assetsDirForUser('/data', 'u1'),
      p.join('/data', 'workspace', '_u1', 'Facts', 'assets'),
    );
  });

  test('localAssetPathFromUrl resolves local asset server URLs', () {
    final path = localAssetPathFromUrl(
      'http://127.0.0.1:8080/assets/u1/photo.png?token=abc',
      dataRoot: '/data',
    );
    expect(
      path,
      p.join('/data', 'workspace', '_u1', 'Facts', 'assets', 'photo.png'),
    );
  });

  test('does not double-decode a literal percent in the filename', () {
    final path = localAssetPathFromUrl(
      'http://127.0.0.1:8080/assets/u1/100%25.png',
      dataRoot: '/data',
    );
    expect(path, isNotNull);
    expect(p.basename(path!), '100%.png');
  });

  test('rejects non-local, malformed or root-less URLs', () {
    expect(
      localAssetPathFromUrl(
        'https://example.com/assets/u1/a.png',
        dataRoot: '/data',
      ),
      isNull,
    );
    expect(
      localAssetPathFromUrl(
        'http://127.0.0.1:8080/files/u1/a.png',
        dataRoot: '/data',
      ),
      isNull,
    );
    expect(
      localAssetPathFromUrl(
        'http://127.0.0.1:8080/assets/u1/a.png',
        dataRoot: null,
      ),
      isNull,
    );
  });

  test('dateKey normalizes to yyyy-MM-dd', () {
    expect(dateKey(DateTime(2026, 3, 5, 23, 59)), '2026-03-05');
    expect(dateKey(DateTime(2026, 12, 18)), '2026-12-18');
  });

  test('dedupeList keeps first-seen order', () {
    expect(dedupeList(['a', 'b', 'a', 'c', 'b']), ['a', 'b', 'c']);
    expect(dedupeList(const <int>[]), isEmpty);
  });
}
