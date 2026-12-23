import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/ui/core/widgets/color_brand_title.dart';
import 'package:color/ui/insight/view_models/insight_viewmodel.dart';
import 'package:color/ui/timeline/view_models/timeline_viewmodel.dart';
import 'package:color/ui/timeline/widgets/timeline_screen.dart';
import 'package:color/utils/user_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    EventBusService.instance.clearHandlers();
    SharedPreferences.setMockInitialValues({'language': 'en'});
    await UserStorage.initL10n();
  });

  tearDown(EventBusService.instance.clearHandlers);

  testWidgets('chrome header stays mounted when the timeline list notifies',
      (tester) async {
    final timeline = TimelineViewModel.forTest(autoLoad: false);
    final insight = InsightViewModel(router: ColorRouter());
    addTearDown(timeline.dispose);
    addTearDown(insight.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TimelineScreen(
            viewModel: timeline,
            insightViewModel: insight,
            onInputTap: () {},
          ),
        ),
      ),
    );

    final title = find.byType(ColorBrandTitle);
    final mountedTitle = tester.element(title);
    timeline.notifyListeners();
    await tester.pump();
    expect(tester.element(title), same(mountedTitle));
  });
}
