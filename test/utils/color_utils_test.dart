import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:color/domain/models/app_skin.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/utils/color_utils.dart';

void main() {
  setUp(() => AppColors.apply(AppSkin.eyeCare));

  test('parses 3/6/8 digit hex with or without #', () {
    expect(parseHexColor('#FF0000'), const Color(0xFFFF0000));
    expect(parseHexColor('00FF00'), const Color(0xFF00FF00));
    expect(parseHexColor('#80FFFFFF'), const Color(0x80FFFFFF));
    expect(parseHexColor('#F0A'), const Color(0xFFFF00AA));
  });

  test('maps named colors to the active skin tokens', () {
    expect(parseHexColor('red'), AppColors.danger);
    expect(parseHexColor('grey'), AppColors.textTertiary);
    expect(parseHexColor('gray'), AppColors.textTertiary);
    expect(parseHexColor('purple'), AppColors.primary);
    expect(parseHexColor('blue'), AppColors.accentBlue);
    expect(parseHexColor('black'), Colors.black);
  });

  test('returns fallback for empty, invalid or null input', () {
    expect(parseHexColor(null), AppColors.primary);
    expect(parseHexColor('not-a-color'), AppColors.primary);
    expect(parseHexColor('', fallback: AppColors.border), AppColors.border);
    expect(parseHexColor('#12', fallback: AppColors.warning), AppColors.warning);
  });

  test('named colors follow the active skin', () {
    final eyeCareDanger = parseHexColor('red');
    AppColors.apply(AppSkin.night);
    expect(parseHexColor('red'), AppColors.danger);
    expect(parseHexColor('red'), isNot(eyeCareDanger));
    AppColors.apply(AppSkin.eyeCare);
  });
}
