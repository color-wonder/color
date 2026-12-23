import 'dart:io' show Platform;

/// Platform checks behind `dart:io` so UI code never imports `dart:io` directly.
abstract final class PlatformUtils {
  static bool get isAndroid => Platform.isAndroid;
  static bool get isIOS => Platform.isIOS;
  static bool get isWindows => Platform.isWindows;
}
