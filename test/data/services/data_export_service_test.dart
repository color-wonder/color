import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/services/data_export_service.dart';

void main() {
  test('encodeCsv adds a BOM and quotes only cells that need it', () {
    final csv = DataExportService.encodeCsv([
      ['标题', '备注'],
      ['a,b', 'say "hi"\nline2'],
      ['plain', ''],
    ]);

    expect(csv.startsWith('\ufeff'), isTrue);
    expect(
      csv,
      '\ufeff标题,备注\n"a,b","say ""hi""\nline2"\nplain,\n',
    );
  });
}
