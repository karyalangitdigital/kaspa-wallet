// ignore_for_file: constant_identifier_names

import 'package:intl/intl.dart';

import 'vault.dart';

/// Failed PIN attempts tolerated before the lock screen starts enforcing a
/// cooldown. Shared with [PinScreen] so the two cannot drift apart.
const int kMaxPinAttempts = 5;

class PinLockout {
  static const _pin_attempts = 'fkaspium_pin_attempts';
  static const _pin_lock_until = 'fkaspium_lock_duraton';

  final Vault vault;
  PinLockout(this.vault);

  Future<int> getUnlockAttempts() async => int.tryParse(await vault.get(_pin_attempts) ?? '0') ?? 0;

  Future<int> incrementUnlockAttempts() async {
    final lockAtempts = await getUnlockAttempts() + 1;
    await vault.set(_pin_attempts, '$lockAtempts');
    return lockAtempts;
  }

  Future<void> resetUnlockAttempts() async {
    await vault.delete(_pin_attempts);
    await vault.delete(_pin_lock_until);
  }

  Future<bool> shouldLock() async {
    final lockUntil = await getLockDate();
    if (lockUntil == null) {
      return false;
    }
    return lockUntil.isAfter(DateTime.now().toUtc());
  }

  /// Lockout deadlines are stored as ISO-8601 UTC so they survive locale and
  /// timezone changes; the previous implementation used a locale-dependent
  /// `DateFormat` pattern and could fail to parse after the app language
  /// changed, leaving the user locked out with no countdown.
  String _getDateString(int minutes) =>
      DateTime.now().toUtc().add(Duration(minutes: minutes)).toIso8601String();

  Future<void> updateLockDate() async {
    final attempts = await getUnlockAttempts();
    if (attempts >= 20) {
      // 4+ failed attempts
      await vault.set(
        _pin_lock_until,
        _getDateString(24 * 60), // 24 hours
      );
    } else if (attempts >= 15) {
      // 3 failed attempts
      await vault.set(
        _pin_lock_until,
        _getDateString(15), // 15 minutes
      );
    } else if (attempts >= 10) {
      // 2 failed attempts
      await vault.set(
        _pin_lock_until,
        _getDateString(5), // 5 minutes
      );
    } else if (attempts >= 5) {
      await vault.set(
        _pin_lock_until,
        _getDateString(1), // 1 minute
      );
    }
  }

  Future<DateTime?> getLockDate() async {
    final lockDateStr = await vault.get(_pin_lock_until, defaultValue: null);
    if (lockDateStr == null) {
      return null;
    }
    final parsed = DateTime.tryParse(lockDateStr);
    if (parsed != null) {
      return parsed.toUtc();
    }
    // Legacy format written by earlier versions (locale-dependent pattern).
    try {
      return DateFormat.yMd().add_jms().parseUtc(lockDateStr);
    } on FormatException {
      return null;
    }
  }
}
