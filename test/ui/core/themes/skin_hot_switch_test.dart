import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:color/domain/models/app_skin.dart';
import 'package:color/ui/core/cards/templates/visual/canvas_card.dart';
import 'package:color/ui/core/themes/app_colors.dart';
import 'package:color/ui/core/themes/app_theme.dart';
import 'package:color/ui/core/themes/skin_rebuild_scope.dart';

String _colorHex(Color color) => color.toARGB32().toRadixString(16);

Widget _app(Widget home) => SkinRebuildScope(
      builder: (context) => MaterialApp(
        theme: AppTheme.lightTheme,
        home: home,
      ),
    );

class _ConstLeaf extends StatelessWidget {
  const _ConstLeaf();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('const-leaf'),
      color: AppColors.background,
      child: Text('leaf:${_colorHex(AppColors.background)}'),
    );
  }
}

class _ProbeScreen extends StatefulWidget {
  const _ProbeScreen();

  @override
  State<_ProbeScreen> createState() => _ProbeScreenState();
}

class _ProbeScreenState extends State<_ProbeScreen> {
  int _taps = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const _ConstLeaf(),
          Text('taps:$_taps', key: const Key('probe-taps')),
          TextButton(
            key: const Key('probe-inc'),
            onPressed: () => setState(() => _taps++),
            child: const Text('inc'),
          ),
          TextButton(
            key: const Key('probe-dialog'),
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (_) => AlertDialog(
                  key: const Key('probe-dialog-box'),
                  content: Text('dialog:${_colorHex(AppColors.background)}'),
                ),
              );
            },
            child: const Text('open'),
          ),
          TextButton(
            key: const Key('probe-push'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    key: const Key('probe-pushed-page'),
                    body: Text('pushed:${_colorHex(AppColors.background)}'),
                  ),
                ),
              );
            },
            child: const Text('push'),
          ),
          CustomPaint(
            key: const Key('probe-paint'),
            painter: _SkinProbePainter(AppColors.skin),
            child: const SizedBox(width: 24, height: 24),
          ),
        ],
      ),
    );
  }
}

class _SkinProbePainter extends CustomPainter {
  const _SkinProbePainter(this.skin);

  final AppSkin skin;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.primary);
  }

  @override
  bool shouldRepaint(covariant _SkinProbePainter oldDelegate) =>
      oldDelegate.skin != skin;
}

class _BuildTimeSkinSwitch extends StatelessWidget {
  const _BuildTimeSkinSwitch();

  @override
  Widget build(BuildContext context) {
    if (AppColors.skin == AppSkin.eyeCare) {
      AppColors.apply(AppSkin.classic);
    }
    return Text('built:${_colorHex(AppColors.background)}');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    AppColors.apply(AppSkin.eyeCare);
  });

  tearDown(() {
    AppColors.apply(AppSkin.eyeCare);
  });

  testWidgets('hot switch repaints const subtrees and keeps widget state',
      (tester) async {
    await tester.pumpWidget(_app(const _ProbeScreen()));

    final eyeBackground = _colorHex(AppColors.background);
    final leafElement = tester.element(find.byKey(const Key('const-leaf')));
    final screenElement = tester.element(find.byKey(const Key('probe-taps')));
    expect(find.text('leaf:$eyeBackground'), findsOneWidget);
    expect(find.text('taps:0'), findsOneWidget);

    await tester.tap(find.byKey(const Key('probe-inc')));
    await tester.pump();
    expect(find.text('taps:1'), findsOneWidget);

    AppColors.apply(AppSkin.night);
    await tester.pump();

    final nightBackground = _colorHex(AppColors.background);
    expect(nightBackground, isNot(eyeBackground));
    expect(find.text('leaf:$nightBackground'), findsOneWidget);
    expect(find.text('taps:1'), findsOneWidget);
    expect(
      identical(
          tester.element(find.byKey(const Key('const-leaf'))), leafElement),
      isTrue,
    );
    expect(
      identical(
        tester.element(find.byKey(const Key('probe-taps'))),
        screenElement,
      ),
      isTrue,
    );

    final painter = tester
        .widget<CustomPaint>(find.byKey(const Key('probe-paint')))
        .painter as _SkinProbePainter;
    expect(painter.skin, AppSkin.night);
  });

  testWidgets('open dialog and pushed route survive a hot switch',
      (tester) async {
    await tester.pumpWidget(_app(const _ProbeScreen()));
    final eyeBackground = _colorHex(AppColors.background);

    await tester.tap(find.byKey(const Key('probe-push')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('probe-pushed-page')), findsOneWidget);

    AppColors.apply(AppSkin.classic);
    await tester.pump();

    expect(find.byKey(const Key('probe-pushed-page')), findsOneWidget);
    expect(
      find.text('pushed:${_colorHex(AppColors.background)}'),
      findsOneWidget,
    );
    expect(_colorHex(AppColors.background), isNot(eyeBackground));

    final navigator =
        tester.state<NavigatorState>(find.byType(Navigator).first);
    navigator.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('probe-dialog')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('probe-dialog-box')), findsOneWidget);

    AppColors.apply(AppSkin.night);
    await tester.pump();

    expect(find.byKey(const Key('probe-dialog-box')), findsOneWidget);
    expect(
      find.text('dialog:${_colorHex(AppColors.background)}'),
      findsOneWidget,
    );
  });

  testWidgets('skin change requested during build is deferred without error',
      (tester) async {
    await tester.pumpWidget(_app(const _BuildTimeSkinSwitch()));
    expect(tester.takeException(), isNull);
    expect(AppColors.skin, AppSkin.classic);

    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(
        find.text('built:${_colorHex(AppColors.background)}'), findsOneWidget);
  });

  test('skin-aware DotGridPainter repaints when the skin changes', () {
    const eyeCare = DotGridPainter(AppSkin.eyeCare);
    const night = DotGridPainter(AppSkin.night);

    expect(eyeCare.shouldRepaint(night), isTrue);
    expect(
        eyeCare.shouldRepaint(const DotGridPainter(AppSkin.eyeCare)), isFalse);
  });
}
