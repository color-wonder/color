import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:color/utils/day_boundary.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/utils/user_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    LogicalDay.resetToDefault();
    UserStorage.resetPrefsCache();
    SharedPreferences.setMockInitialValues({'language': 'en'});
  });

  tearDown(LogicalDay.resetToDefault);

  test('loads the default 01:00 boundary when nothing is saved', () async {
    await DayBoundary.load();
    expect(DayBoundary.startMinutes, 60);
    expect(DayBoundary.notifier.value, 60);
  });

  test('persists a new boundary and updates LogicalDay + notifier', () async {
    await DayBoundary.load();
    final seen = <int>[];
    void listener() => seen.add(DayBoundary.notifier.value);
    DayBoundary.notifier.addListener(listener);
    addTearDown(() => DayBoundary.notifier.removeListener(listener));

    await DayBoundary.setStartMinutes(4 * 60 + 30);
    expect(DayBoundary.startMinutes, 270);
    expect(LogicalDay.startMinutes, 270);
    expect(DayBoundary.notifier.value, 270);
    expect(seen, [270]);
    expect(await UserStorage.getDayStartMinutes(), 270);

    // A fresh load reads the persisted value.
    LogicalDay.resetToDefault();
    await DayBoundary.load();
    expect(DayBoundary.startMinutes, 270);
  });

  test('clamps out-of-range values before persisting', () async {
    await DayBoundary.setStartMinutes(5000);
    expect(await UserStorage.getDayStartMinutes(), 1439);
    await DayBoundary.setStartMinutes(-10);
    expect(await UserStorage.getDayStartMinutes(), 0);
  });
}
