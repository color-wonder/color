/// Shared duration tokens for animations, timers and delays.
///
/// `msN` / `secN` mirror literal values 1:1 for mechanical migration of legacy
/// code; new code should prefer the semantic entries when one fits.
abstract final class AppDurations {
  static const Duration ms1 = Duration(milliseconds: 1);
  static const Duration ms16 = Duration(milliseconds: 16);
  static const Duration ms32 = Duration(milliseconds: 32);
  static const Duration ms100 = Duration(milliseconds: 100);
  static const Duration ms120 = Duration(milliseconds: 120);
  static const Duration ms150 = Duration(milliseconds: 150);
  static const Duration ms160 = Duration(milliseconds: 160);
  static const Duration ms180 = Duration(milliseconds: 180);
  static const Duration ms200 = Duration(milliseconds: 200);
  static const Duration ms220 = Duration(milliseconds: 220);
  static const Duration ms250 = Duration(milliseconds: 250);
  static const Duration ms260 = Duration(milliseconds: 260);
  static const Duration ms300 = Duration(milliseconds: 300);
  static const Duration ms350 = Duration(milliseconds: 350);
  static const Duration ms400 = Duration(milliseconds: 400);
  static const Duration ms500 = Duration(milliseconds: 500);
  static const Duration ms650 = Duration(milliseconds: 650);
  static const Duration ms700 = Duration(milliseconds: 700);
  static const Duration ms800 = Duration(milliseconds: 800);
  static const Duration ms900 = Duration(milliseconds: 900);
  static const Duration ms1200 = Duration(milliseconds: 1200);
  static const Duration ms1500 = Duration(milliseconds: 1500);

  static const Duration sec1 = Duration(seconds: 1);
  static const Duration sec2 = Duration(seconds: 2);
  static const Duration sec3 = Duration(seconds: 3);
  static const Duration sec4 = Duration(seconds: 4);
  static const Duration sec5 = Duration(seconds: 5);
  static const Duration sec6 = Duration(seconds: 6);
  static const Duration sec8 = Duration(seconds: 8);
  static const Duration sec10 = Duration(seconds: 10);
  static const Duration sec12 = Duration(seconds: 12);
  static const Duration sec15 = Duration(seconds: 15);
  static const Duration sec20 = Duration(seconds: 20);
  static const Duration sec25 = Duration(seconds: 25);
  static const Duration sec30 = Duration(seconds: 30);
  static const Duration sec45 = Duration(seconds: 45);
  static const Duration sec60 = Duration(seconds: 60);
  static const Duration sec90 = Duration(seconds: 90);
  static const Duration sec300 = Duration(seconds: 300);
  static const Duration sec600 = Duration(seconds: 600);

  // ── 语义档位（新代码优先）──
  static const Duration min10 = Duration(minutes: 10);
  static const Duration fast = ms150;
  static const Duration normal = ms250;
  static const Duration slow = ms400;
}
