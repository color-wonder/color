import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:color/data/services/app_lock_service.dart';
import 'package:color/utils/pref_keys.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DateTime now;
  late AppLockService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 12, 23, 12);
    service = AppLockService.forTesting(now: () => now, iterations: 100);
  });

  Future<SharedPreferences> prefs() => SharedPreferences.getInstance();

  test('setPin stores a salted hash instead of the plaintext PIN', () async {
    await service.setPin('1234');

    final stored = (await prefs()).getString(PrefKeys.appLockPassword);
    expect(stored, isNotNull);
    expect(stored, startsWith('pbkdf2-sha256\$'));
    expect(stored, isNot(contains('1234')));
    expect(await service.hasPin(), isTrue);
  });

  test('rejects malformed PINs', () async {
    expect(() => service.setPin('12'), throwsArgumentError);
    expect(() => service.setPin('abcd'), throwsArgumentError);
  });

  test('verifies the correct PIN and rejects a wrong one', () async {
    await service.setPin('1234');

    final wrong = await service.verifyPin('0000');
    expect(wrong.outcome, AppLockVerifyOutcome.wrongPin);
    expect(wrong.retryAfter, isNull);

    final ok = await service.verifyPin('1234');
    expect(ok.success, isTrue);
    expect(await service.remainingCooldown(), isNull);
  });

  test('upgrades a legacy plaintext PIN after a successful unlock', () async {
    final p = await prefs();
    await p.setString(PrefKeys.appLockPassword, '2468');

    final wrong = await service.verifyPin('0000');
    expect(wrong.outcome, AppLockVerifyOutcome.wrongPin);

    final ok = await service.verifyPin('2468');
    expect(ok.success, isTrue);
    await pumpEventQueue();

    final stored = p.getString(PrefKeys.appLockPassword);
    expect(stored, startsWith('pbkdf2-sha256\$'));
    expect(stored, isNot(contains('2468')));
    expect((await service.verifyPin('2468')).success, isTrue);
  });

  test('starts a cooldown on the fifth consecutive failure', () async {
    await service.setPin('1234');

    for (var i = 0; i < AppLockService.maxFreeAttempts - 1; i++) {
      final result = await service.verifyPin('0000');
      expect(result.outcome, AppLockVerifyOutcome.wrongPin);
    }

    final fifth = await service.verifyPin('0000');
    expect(fifth.outcome, AppLockVerifyOutcome.lockedOut);
    expect(fifth.retryAfter, AppLockService.baseCooldown);

    // Even the right PIN is rejected while cooling down.
    final blocked = await service.verifyPin('1234');
    expect(blocked.outcome, AppLockVerifyOutcome.lockedOut);
    expect(blocked.retryAfter, isNotNull);
    expect(await service.remainingCooldown(), isNotNull);
  });

  test('cooldown doubles after further failures and clears on success',
      () async {
    await service.setPin('1234');
    for (var i = 0; i < AppLockService.maxFreeAttempts; i++) {
      await service.verifyPin('0000');
    }
    expect(await service.remainingCooldown(), AppLockService.baseCooldown);

    now = now.add(const Duration(seconds: 31));
    expect(await service.remainingCooldown(), isNull);

    final sixth = await service.verifyPin('0000');
    expect(sixth.outcome, AppLockVerifyOutcome.lockedOut);
    expect(
      sixth.retryAfter,
      AppLockService.baseCooldown * 2,
    );

    now = now.add(const Duration(seconds: 61));
    final ok = await service.verifyPin('1234');
    expect(ok.success, isTrue);
    expect((await prefs()).getInt(PrefKeys.appLockFailedAttempts), isNull);
    expect((await prefs()).getInt(PrefKeys.appLockLockedUntilMs), isNull);
  });

  test('setting a new PIN clears previous failures', () async {
    await service.setPin('1234');
    for (var i = 0; i < AppLockService.maxFreeAttempts; i++) {
      await service.verifyPin('0000');
    }

    await service.setPin('4321');
    expect(await service.remainingCooldown(), isNull);
    expect((await service.verifyPin('4321')).success, isTrue);
  });

  test('an unset PIN still unlocks for backwards compatibility', () async {
    final result = await service.verifyPin('0000');
    expect(result.success, isTrue);
  });
}
