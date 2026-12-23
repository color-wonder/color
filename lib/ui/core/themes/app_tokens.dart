import 'package:flutter/material.dart';

/// Shared layout tokens. Keep spacing, radii and control sizes in one place so
/// pages stay visually consistent without repeating magic numbers.
///
/// 两套写法共用同一份数值：
/// - **语义档位**（`sm` / `md` / `lg` …）：新代码优先用，含义稳定。
/// - **像素档位**（`s6` / `s14` …）：数字即像素，只用于把存量页面里的数字
///   1:1 收进令牌（迁移零视觉变化）；等后续按设计评审收敛档位时，只改这里。
abstract final class AppSpacing {
  // ── 像素档位（唯一数值来源）──
  static const double s1 = 1;
  static const double s1_5 = 1.5;
  static const double s2 = 2;
  static const double s3 = 3;
  static const double s4 = 4;
  static const double s5 = 5;
  static const double s6 = 6;
  static const double s7 = 7;
  static const double s8 = 8;
  static const double s9 = 9;
  static const double s10 = 10;
  static const double s11 = 11;
  static const double s12 = 12;
  static const double s13 = 13;
  static const double s14 = 14;
  static const double s15 = 15;
  static const double s16 = 16;
  static const double s17 = 17;
  static const double s18 = 18;
  static const double s20 = 20;
  static const double s22 = 22;
  static const double s24 = 24;
  static const double s26 = 26;
  static const double s28 = 28;
  static const double s30 = 30;
  static const double s32 = 32;
  static const double s36 = 36;
  static const double s40 = 40;
  static const double s44 = 44;
  static const double s46 = 46;
  static const double s48 = 48;
  static const double s50 = 50;
  static const double s52 = 52;
  static const double s54 = 54;
  static const double s56 = 56;
  static const double s64 = 64;
  static const double s72 = 72;
  static const double s80 = 80;
  static const double s96 = 96;
  static const double s100 = 100;
  static const double s120 = 120;
  static const double s130 = 130;
  static const double s140 = 140;
  static const double s160 = 160;
  static const double s180 = 180;
  static const double s190 = 190;
  static const double s200 = 200;
  static const double s220 = 220;
  static const double s240 = 240;
  static const double s270 = 270;
  static const double s280 = 280;
  static const double s300 = 300;
  static const double s310 = 310;
  static const double s320 = 320;
  static const double s340 = 340;
  static const double s390 = 390;

  // ── 语义档位 ──
  static const double xxs = s2;
  static const double xs = s4;
  static const double sm = s8;
  static const double md = s12;
  static const double lg = s16;
  static const double xl = s20;
  static const double xxl = s24;
  static const double xxxl = s32;
}

abstract final class AppRadius {
  // ── 像素档位（唯一数值来源）──
  static const double s2 = 2;
  static const double s3 = 3;
  static const double s4 = 4;
  static const double s6 = 6;
  static const double s7 = 7;
  static const double s8 = 8;
  static const double s10 = 10;
  static const double s11 = 11;
  static const double s12 = 12;
  static const double s13 = 13;
  static const double s14 = 14;
  static const double s15 = 15;
  static const double s16 = 16;
  static const double s18 = 18;
  static const double s20 = 20;
  static const double s21 = 21;
  static const double s22 = 22;
  static const double s24 = 24;
  static const double s28 = 28;
  static const double s30 = 30;
  static const double s32 = 32;
  static const double s99 = 99;

  // ── 语义档位 ──
  static const double xs = s8;
  static const double sm = s10;
  static const double md = s12;
  static const double lg = s16;
  static const double xl = s20;
  static const double xxl = s24;

  /// Fully rounded (pill) radius for chips / badges.
  static const double pill = 999;

  static const BorderRadius xsAll = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius xxlAll = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

abstract final class AppControlSizes {
  // ── 像素档位（唯一数值来源；图标尺寸等）──
  static const double s4 = 4;
  static const double s6 = 6;
  static const double s10 = 10;
  static const double s11 = 11;
  static const double s12 = 12;
  static const double s13 = 13;
  static const double s14 = 14;
  static const double s15 = 15;
  static const double s17 = 17;
  static const double s18 = 18;
  static const double s19 = 19;
  static const double s21 = 21;
  static const double s22 = 22;
  static const double s24 = 24;
  static const double s28 = 28;
  static const double s32 = 32;
  static const double s36 = 36;
  static const double s40 = 40;
  static const double s44 = 44;
  static const double s48 = 48;
  static const double s56 = 56;
  static const double s64 = 64;

  // ── 语义档位 ──
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double buttonHeight = 48;
  static const double inputHeight = 48;
}
