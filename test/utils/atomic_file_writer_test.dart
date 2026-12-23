import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:color/utils/atomic_file_writer.dart';
import 'package:color/utils/keyed_serial_queue.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('color_atomic_io_');
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('writeString replaces existing content and leaves no temp file',
      () async {
    final path = p.join(tempDir.path, 'data.json');
    await AtomicFileWriter.writeString(path, 'first');
    await AtomicFileWriter.writeString(path, 'second');

    expect(await File(path).readAsString(), 'second');
    expect(await File('$path.tmp').exists(), isFalse);
  });

  test('readString promotes a leftover temp file when the target is missing',
      () async {
    final path = p.join(tempDir.path, 'data.json');
    await File('$path.tmp').writeAsString('from-temp');

    expect(await AtomicFileWriter.readString(path), 'from-temp');
    expect(await File(path).readAsString(), 'from-temp');
    expect(await File('$path.tmp').exists(), isFalse);
  });

  test('readString returns null when neither file exists', () async {
    expect(
      await AtomicFileWriter.readString(p.join(tempDir.path, 'missing.json')),
      isNull,
    );
  });

  test('KeyedSerialQueue serializes same-key tasks and isolates errors',
      () async {
    final queue = KeyedSerialQueue();
    final events = <String>[];
    final first = queue.run('a', () async {
      events.add('a1-start');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      events.add('a1-end');
      return 1;
    });
    final second = queue.run('a', () async {
      events.add('a2');
      throw StateError('boom');
    });
    final third = queue.run('a', () async {
      events.add('a3');
      return 3;
    });
    final other = queue.run('b', () async {
      events.add('b1');
      return 4;
    });

    expect(await first, 1);
    await expectLater(second, throwsStateError);
    expect(await third, 3);
    expect(await other, 4);
    expect(events.indexOf('a1-end'), lessThan(events.indexOf('a2')));
    expect(events.indexOf('a2'), lessThan(events.indexOf('a3')));
  });
}
