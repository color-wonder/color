import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/services/attachment_export_service.dart';
import 'package:color/data/services/file_system_service.dart';
import 'package:color/domain/models/card_detail_model.dart';
import 'package:color/utils/result.dart';
import 'package:color/utils/user_storage.dart';
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/workspace_test_paths.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const user = 'attachment-export-user';
  const channel = MethodChannel('com.colorlab.color/media_export');
  late Directory tempDir;
  late PathProviderPlatform originalPathProvider;
  late List<MethodCall> calls;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'language': 'en'});
    await UserStorage.initL10n();
    await UserStorage.saveUser(user);
    tempDir = await Directory.systemTemp.createTemp('color_attachment_export_');
    originalPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = WorkspaceTestPaths(tempDir.path);
    await FileSystemService.init(tempDir.path);
    final assetsDir = Directory(FileSystemService.instance.getAssetsPath(user));
    await assetsDir.create(recursive: true);
    await File(p.join(assetsDir.path, 'photo.png')).writeAsBytes([1, 2, 3]);
    await File(p.join(assetsDir.path, 'voice.m4a')).writeAsBytes([4, 5, 6]);
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      final args = call.arguments as Map<Object?, Object?>;
      return args['mediaType'] == 'audio'
          ? 'Music/C.O.L.O.R./voice.m4a'
          : 'Pictures/C.O.L.O.R./photo.png';
    });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    PathProviderPlatform.instance = originalPathProvider;
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('resolves MIME types for image and audio attachments', () {
    final image = AssetData(type: 'image', url: 'fs://photo.PNG');
    final audio = AssetData(type: 'audio', url: 'fs://voice.m4a');
    expect(AttachmentExportService.mimeTypeFor(image, 'photo.PNG'),
        'image/png');
    expect(AttachmentExportService.mimeTypeFor(audio, 'voice.m4a'),
        'audio/mp4');
    expect(AttachmentExportService.mimeTypeFor(audio, 'voice.unknown'),
        'application/octet-stream');
  });

  test('saveToDevice sends resolved path and media metadata to the device',
      () async {
    final image = AssetData(type: 'image', url: 'fs://photo.png');
    final result = await AttachmentExportService.saveToDevice(image);

    expect(result, isA<Ok<String>>());
    expect((result as Ok<String>).value, 'Pictures/C.O.L.O.R./photo.png');
    expect(calls, hasLength(1));
    expect(calls.single.method, 'saveToDevice');
    final args = Map<String, Object?>.from(calls.single.arguments as Map);
    expect(args['path'], endsWith(p.join('assets', 'photo.png')));
    expect(args['fileName'], 'photo.png');
    expect(args['mimeType'], 'image/png');
    expect(args['mediaType'], 'image');
  });

  test('saveToDevice reports missing attachment files as an error', () async {
    final missing = AssetData(type: 'image', url: 'fs://missing.png');
    final result = await AttachmentExportService.saveToDevice(missing);

    expect(result, isA<Error<String>>());
    expect(calls, isEmpty);
  });

  test('saveToDevice resolves local asset server URLs', () async {
    final image = AssetData(
      type: 'image',
      url: 'http://127.0.0.1:45678/assets/$user/photo.png?token=abc',
    );
    final result = await AttachmentExportService.saveToDevice(image);

    expect(result, isA<Ok<String>>());
    expect(calls, hasLength(1));
    final args = Map<String, Object?>.from(calls.single.arguments as Map);
    expect(args['fileName'], 'photo.png');
    expect(args['path'], endsWith(p.join('assets', 'photo.png')));
    expect(args['mimeType'], 'image/png');
  });
}
