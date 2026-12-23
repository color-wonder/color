import 'package:flutter/services.dart';
import 'package:logging/logging.dart';

import 'package:color/utils/logger.dart';
import 'package:color/utils/platform_utils.dart';

/// Toggles Android's `FLAG_SECURE` so the app-lock-protected content stays out
/// of the recents preview and screenshots.
///
/// No-op on iOS and on platforms without the native channel (tests).
class SecureScreenService {
  SecureScreenService._();

  static const MethodChannel _channel =
      MethodChannel('com.colorlab.color/secure_screen');

  static final Logger _logger = getLogger('SecureScreenService');

  static Future<void> setEnabled(bool enabled) async {
    if (!PlatformUtils.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('setEnabled', enabled);
    } on MissingPluginException {
      // Channel is unavailable in unit tests and non-Android builds.
    } catch (error, stackTrace) {
      _logger.warning(
        'Failed to toggle secure screen: $error',
        error,
        stackTrace,
      );
    }
  }
}
