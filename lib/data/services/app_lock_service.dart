import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:color/utils/durations.dart';
import 'package:color/utils/pref_keys.dart';

/// Result of checking a PIN attempt against the stored app-lock secret.
enum AppLockVerifyOutcome { success, wrongPin, lockedOut }

/// Outcome of [AppLockService.verifyPin].
class AppLockVerifyResult {
  const AppLockVerifyResult._(this.outcome, {this.retryAfter});

  const AppLockVerifyResult.success() : this._(AppLockVerifyOutcome.success);

  final AppLockVerifyOutcome outcome;

  /// How long the user must wait when [outcome] is
  /// [AppLockVerifyOutcome.lockedOut].
  final Duration? retryAfter;

  bool get success => outcome == AppLockVerifyOutcome.success;
}

/// Owns the app-lock PIN secret, legacy plaintext upgrade and brute-force
/// cooldown.
///
/// The PIN is stored as a salted PBKDF2-HMAC-SHA256 hash. Older installs
/// stored the 4-digit PIN in plaintext; those are still accepted once and
/// upgraded in place after a successful unlock. Failure counters and cooldown
/// deadlines live in device-local preferences and never enter backups.
class AppLockService {
  AppLockService._({
    DateTime Function()? now,
    int iterations = defaultIterations,
    bool useIsolate = true,
  })  : _now = now ?? DateTime.now,
        _iterations = iterations,
        _useIsolate = useIsolate;

  @visibleForTesting
  factory AppLockService.forTesting({
    DateTime Function()? now,
    int iterations = 1000,
    bool useIsolate = false,
  }) =>
      AppLockService._(
        now: now,
        iterations: iterations,
        useIsolate: useIsolate,
      );

  static final AppLockService instance = AppLockService._();

  static const int pinLength = 4;
  static const String _scheme = 'pbkdf2-sha256';
  static const int defaultIterations = 60000;
  static const int _saltLength = 16;

  /// Failed attempts that are rejected without starting a cooldown.
  static const int maxFreeAttempts = 5;

  /// Cooldown for the fifth consecutive failure; each further failure doubles
  /// it, capped at [AppDurations.sec300].
  static const Duration baseCooldown = AppDurations.sec30;

  final DateTime Function() _now;
  final int _iterations;
  final bool _useIsolate;

  Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

  /// Whether a PIN has been stored (legacy plaintext or hashed).
  Future<bool> hasPin() async {
    final prefs = await _prefs();
    final stored = prefs.getString(PrefKeys.appLockPassword) ?? '';
    return stored.isNotEmpty;
  }

  Future<bool> isLockEnabled() async {
    final prefs = await _prefs();
    return prefs.getBool(PrefKeys.appLockEnabled) ?? false;
  }

  Future<void> setLockEnabled(bool enabled) async {
    final prefs = await _prefs();
    await prefs.setBool(PrefKeys.appLockEnabled, enabled);
  }

  Future<bool> isBiometricsEnabled() async {
    final prefs = await _prefs();
    return prefs.getBool(PrefKeys.appLockBiometricsEnabled) ?? false;
  }

  Future<void> setBiometricsEnabled(bool enabled) async {
    final prefs = await _prefs();
    await prefs.setBool(PrefKeys.appLockBiometricsEnabled, enabled);
  }

  /// Stores [pin] as a salted hash and clears any failure cooldown.
  Future<void> setPin(String pin) async {
    if (!RegExp('^\\d{$pinLength}\$').hasMatch(pin)) {
      throw ArgumentError.value(pin, 'pin', 'PIN must be $pinLength digits');
    }
    final prefs = await _prefs();
    final salt = _randomSalt();
    final hash = await _derive(pin, salt, _iterations);
    await prefs.setString(
      PrefKeys.appLockPassword,
      '$_scheme\$$_iterations\$${base64.encode(salt)}\$$hash',
    );
    await _clearFailures(prefs);
  }

  /// Remaining cooldown, or `null` when PIN entry is currently allowed.
  Future<Duration?> remainingCooldown() async {
    final prefs = await _prefs();
    final untilMs = prefs.getInt(PrefKeys.appLockLockedUntilMs);
    if (untilMs == null) return null;
    final remainingMs = untilMs - _now().millisecondsSinceEpoch;
    if (remainingMs <= 0) {
      await prefs.remove(PrefKeys.appLockLockedUntilMs);
      return null;
    }
    return Duration(milliseconds: remainingMs);
  }

  /// Checks [pin] against the stored secret and applies the failure cooldown.
  Future<AppLockVerifyResult> verifyPin(String pin) async {
    final prefs = await _prefs();
    final now = _now();
    final lockedUntilMs = prefs.getInt(PrefKeys.appLockLockedUntilMs);
    if (lockedUntilMs != null && now.millisecondsSinceEpoch < lockedUntilMs) {
      return AppLockVerifyResult._(
        AppLockVerifyOutcome.lockedOut,
        retryAfter:
            Duration(milliseconds: lockedUntilMs - now.millisecondsSinceEpoch),
      );
    }

    final stored = prefs.getString(PrefKeys.appLockPassword) ?? '';
    if (stored.isEmpty) {
      await _clearFailures(prefs);
      return const AppLockVerifyResult.success();
    }

    if (await _matchesPin(pin, stored)) {
      if (!_isHashed(stored)) {
        // Legacy plaintext PIN: upgrade it in place after a successful unlock.
        // The unlock must not wait for the key derivation.
        unawaited(_upgradeLegacyPin(pin));
      } else {
        await _clearFailures(prefs);
      }
      return const AppLockVerifyResult.success();
    }

    final attempts = (prefs.getInt(PrefKeys.appLockFailedAttempts) ?? 0) + 1;
    await prefs.setInt(PrefKeys.appLockFailedAttempts, attempts);
    if (attempts < maxFreeAttempts) {
      return const AppLockVerifyResult._(AppLockVerifyOutcome.wrongPin);
    }
    final cooldown = _cooldownFor(attempts);
    await prefs.setInt(
      PrefKeys.appLockLockedUntilMs,
      now.add(cooldown).millisecondsSinceEpoch,
    );
    return AppLockVerifyResult._(
      AppLockVerifyOutcome.lockedOut,
      retryAfter: cooldown,
    );
  }

  Future<void> _clearFailures(SharedPreferences prefs) async {
    await prefs.remove(PrefKeys.appLockFailedAttempts);
    await prefs.remove(PrefKeys.appLockLockedUntilMs);
  }

  Future<void> _upgradeLegacyPin(String pin) async {
    try {
      await setPin(pin);
    } catch (_) {
      // The legacy PIN still unlocks; the next successful unlock retries.
    }
  }

  bool _isHashed(String stored) => stored.startsWith('$_scheme\$');

  Future<bool> _matchesPin(String pin, String stored) async {
    if (!_isHashed(stored)) {
      return _constantTimeEquals(utf8.encode(pin), utf8.encode(stored));
    }
    final parts = stored.split(r'$');
    if (parts.length != 4) return false;
    final iterations = int.tryParse(parts[1]);
    if (iterations == null || iterations <= 0) return false;
    final List<int> salt;
    final List<int> expected;
    try {
      salt = base64.decode(parts[2]);
      expected = base64.decode(parts[3]);
    } catch (_) {
      return false;
    }
    final actual = base64.decode(
      await _derive(pin, salt, iterations, useIsolate: _useIsolate),
    );
    return _constantTimeEquals(actual, expected);
  }

  Duration _cooldownFor(int failedAttempts) {
    final extra = failedAttempts - maxFreeAttempts;
    var cooldown = baseCooldown;
    for (var i = 0; i < extra && cooldown < AppDurations.sec300; i++) {
      cooldown *= 2;
    }
    return cooldown > AppDurations.sec300 ? AppDurations.sec300 : cooldown;
  }

  Future<String> _derive(
    String pin,
    List<int> salt,
    int iterations, {
    bool? useIsolate,
  }) async {
    final input = _PinDerivation(
      pin: pin,
      salt: salt,
      iterations: iterations,
    );
    if (useIsolate ?? _useIsolate) {
      return compute(_derivePinHash, input);
    }
    return _derivePinHash(input);
  }

  static List<int> _randomSalt() {
    final random = Random.secure();
    return List<int>.generate(_saltLength, (_) => random.nextInt(256));
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}

class _PinDerivation {
  const _PinDerivation({
    required this.pin,
    required this.salt,
    required this.iterations,
  });

  final String pin;
  final List<int> salt;
  final int iterations;
}

/// PBKDF2-HMAC-SHA256 (one 32-byte block) returning base64.
String _derivePinHash(_PinDerivation input) {
  final hmac = Hmac(sha256, utf8.encode(input.pin));
  final salt = input.salt;
  var u = hmac
      .convert(<int>[...salt, 0, 0, 0, 1])
      .bytes;
  final result = Uint8List.fromList(u);
  for (var i = 1; i < input.iterations; i++) {
    u = hmac.convert(u).bytes;
    for (var j = 0; j < result.length; j++) {
      result[j] ^= u[j];
    }
  }
  return base64.encode(result);
}
