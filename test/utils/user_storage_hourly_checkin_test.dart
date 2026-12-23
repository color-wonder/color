import 'package:flutter_test/flutter_test.dart';
import 'package:color/domain/models/hourly_checkin_config.dart';
import 'package:color/utils/user_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('defaults keep both reminder types off with sane times', () async {
    final config = await UserStorage.getHourlyCheckInConfig();

    expect(config.enabled, isFalse);
    expect(config.startHour, 8);
    expect(config.endHour, 22);
    expect(config.reviewEnabled, isFalse);
    expect(config.reviewHour, 22);
    expect(config.reviewMinute, 30);
  });

  test('save returns true and persists the sanitized config', () async {
    const requested = HourlyCheckInConfig(
      enabled: true,
      startHour: 30,
      endHour: -1,
      reviewHour: 99,
      reviewMinute: 99,
      reviewEnabled: true,
    );

    final ok = await UserStorage.saveHourlyCheckInConfig(requested);
    final loaded = await UserStorage.getHourlyCheckInConfig();

    expect(ok, isTrue);
    expect(loaded, requested.sanitized());
    expect(loaded.endNextDay, isFalse);
  });

  test('persists a next-day end hour', () async {
    const requested = HourlyCheckInConfig(
      enabled: true,
      startHour: 20,
      endHour: 6,
      endNextDay: true,
      reviewHour: 22,
      reviewMinute: 30,
      reviewEnabled: true,
      intervalHours: 2,
    );

    final ok = await UserStorage.saveHourlyCheckInConfig(requested);
    final loaded = await UserStorage.getHourlyCheckInConfig();

    expect(ok, isTrue);
    expect(loaded, requested);
    expect(loaded.endNextDay, isTrue);
    expect(loaded.endHour, 6);
    expect(loaded.activeHours, [20, 22, 0, 2, 4, 6]);
  });
}
