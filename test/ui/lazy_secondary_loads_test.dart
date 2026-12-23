import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/data/services/event_bus_service.dart';
import 'package:color/ui/insight/view_models/insight_viewmodel.dart';
import 'package:color/ui/knowledge/view_models/knowledge_base_viewmodel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    EventBusService.instance.clearHandlers();
  });

  test('InsightViewModel does not start in a loading state', () {
    final vm = InsightViewModel(router: ColorRouter());
    addTearDown(vm.dispose);
    expect(vm.isLoading, isFalse);
    expect(vm.insights, isNull);
  });

  test('KnowledgeBaseViewModel does not start in a loading state', () {
    final vm = KnowledgeBaseViewModel(router: ColorRouter());
    addTearDown(vm.dispose);
    expect(vm.isLoading, isFalse);
    expect(vm.documents, isEmpty);
  });
}
