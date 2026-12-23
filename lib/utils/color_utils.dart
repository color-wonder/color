import 'package:flutter/material.dart';
import 'package:color/ui/core/themes/app_colors.dart';

/// 全项目唯一的颜色字符串解析工具。
///
/// 解析 agent / 图表数据里的颜色：支持 `#RGB`、`#RRGGBB`、`#AARRGGBB`
/// （`#` 可省略），以及常用颜色名（映射到当前皮肤的语义令牌）。
/// 解析失败或为空时返回 [fallback]（默认 `AppColors.primary`）。
Color parseHexColor(dynamic raw, {Color? fallback}) {
  final Color defaultColor = fallback ?? AppColors.primary;
  if (raw == null) return defaultColor;

  final String text = raw.toString().trim();
  if (text.isEmpty) return defaultColor;

  final String candidate = text.startsWith('#') ? text.substring(1) : text;
  final Color? hex = _parseHex(candidate);
  if (hex != null) return hex;

  final Color? named = _parseNamedColor(candidate.toLowerCase());
  if (named != null) return named;

  return defaultColor;
}

Color? _parseHex(String value) {
  if (value.isEmpty || !RegExp(r'^[0-9a-fA-F]+$').hasMatch(value)) {
    return null;
  }
  String hex = value;
  if (hex.length == 3) {
    hex = hex.split('').map((c) => '$c$c').join();
  }
  if (hex.length == 6) {
    return Color(int.parse('FF$hex', radix: 16));
  }
  if (hex.length == 8) {
    return Color(int.parse(hex, radix: 16));
  }
  return null;
}

Color? _parseNamedColor(String name) {
  switch (name) {
    case 'red':
      return AppColors.danger;
    case 'blue':
      return AppColors.accentBlue;
    case 'green':
      return AppColors.success;
    case 'orange':
      return AppColors.accentOrange;
    case 'purple':
      return AppColors.primary;
    case 'grey':
    case 'gray':
      return AppColors.textTertiary;
    case 'black':
      return Colors.black; // health-guard: allow 图表数据点需要纯黑
    case 'white':
      return Colors.white; // health-guard: allow 图表数据点需要纯白
    default:
      return null;
  }
}
