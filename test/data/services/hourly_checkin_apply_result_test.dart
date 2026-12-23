import 'package:flutter_test/flutter_test.dart';
import 'package:color/data/services/hourly_checkin_service.dart';

void main() {
  test('permission warnings are only reported when applicable', () {
    const ok = HourlyCheckInApplyResult(
      supported: true,
      permissionRequested: true,
      notificationsGranted: true,
      exactAlarmsGranted: true,
      scheduled: true,
    );
    expect(ok.hasPermissionWarning, isFalse);
    expect(ok.hasExactAlarmWarning, isFalse);

    const noNotifications = HourlyCheckInApplyResult(
      supported: true,
      permissionRequested: true,
      notificationsGranted: false,
      exactAlarmsGranted: false,
      scheduled: true,
    );
    expect(noNotifications.hasPermissionWarning, isTrue);
    expect(noNotifications.hasExactAlarmWarning, isTrue);

    const disabled = HourlyCheckInApplyResult(
      supported: true,
      permissionRequested: false,
      notificationsGranted: false,
      exactAlarmsGranted: false,
      scheduled: false,
    );
    expect(disabled.hasPermissionWarning, isFalse);
    expect(disabled.hasExactAlarmWarning, isFalse);

    const unsupported = HourlyCheckInApplyResult(
      supported: false,
      permissionRequested: false,
      notificationsGranted: false,
      exactAlarmsGranted: false,
      scheduled: false,
    );
    expect(unsupported.hasPermissionWarning, isFalse);
  });
}
