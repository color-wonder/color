import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:color/ui/core/themes/app_colors.dart';

/// Applies the system status / navigation bar style for the active skin.
///
/// Called once at startup and again after a hot skin switch so the bar icons
/// keep enough contrast against the new background.
void applyAppSystemUiOverlayStyle() {
  final iconBrightness = AppColors.isNight ? Brightness.light : Brightness.dark;
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: iconBrightness,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: iconBrightness,
      systemNavigationBarContrastEnforced: false,
    ),
  );
}
