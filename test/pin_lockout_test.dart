import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaspium_wallet/util/pin_lockout.dart';
import 'package:kaspium_wallet/util/vault.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  group('PinLockout', () {
    test('starts unlocked with no attempts recorded', () async {
      final lockout = PinLockout(const Vault());

      expect(await lockout.getUnlockAttempts(), 0);
      expect(await lockout.getLockDate(), isNull);
      expect(await lockout.shouldLock(), isFalse);
    });

    test('counts failed attempts and resets them', () async {
      final lockout = PinLockout(const Vault());

      expect(await lockout.incrementUnlockAttempts(), 1);
      expect(await lockout.incrementUnlockAttempts(), 2);
      expect(await lockout.getUnlockAttempts(), 2);

      await lockout.resetUnlockAttempts();

      expect(await lockout.getUnlockAttempts(), 0);
      expect(await lockout.getLockDate(), isNull);
    });

    test('sets a lockout deadline once the attempt budget is spent', () async {
      final lockout = PinLockout(const Vault());
      final before = DateTime.now().toUtc();

      for (var i = 0; i < kMaxPinAttempts; i++) {
        await lockout.incrementUnlockAttempts();
      }
      await lockout.updateLockDate();

      final lockUntil = await lockout.getLockDate();
      expect(lockUntil, isNotNull);
      expect(lockUntil!.isAfter(before), isTrue);
      expect(await lockout.shouldLock(), isTrue);
    });

    test('escalates the cooldown as attempts keep failing', () async {
      final lockout = PinLockout(const Vault());

      Future<Duration> cooldownAfter(int attempts) async {
        await lockout.resetUnlockAttempts();
        for (var i = 0; i < attempts; i++) {
          await lockout.incrementUnlockAttempts();
        }
        await lockout.updateLockDate();
        final lockUntil = await lockout.getLockDate();
        return lockUntil!.difference(DateTime.now().toUtc());
      }

      final first = await cooldownAfter(5);
      final second = await cooldownAfter(10);
      final third = await cooldownAfter(15);
      final fourth = await cooldownAfter(20);

      expect(first.inMinutes, greaterThanOrEqualTo(0));
      expect(first.inMinutes, lessThanOrEqualTo(1));
      expect(second.inMinutes, greaterThan(first.inMinutes));
      expect(third.inMinutes, greaterThan(second.inMinutes));
      expect(fourth.inMinutes, greaterThan(third.inMinutes));
      expect(fourth.inHours, greaterThanOrEqualTo(23));
    });

    test('no deadline is written below the attempt threshold', () async {
      final lockout = PinLockout(const Vault());

      for (var i = 0; i < kMaxPinAttempts - 1; i++) {
        await lockout.incrementUnlockAttempts();
      }
      await lockout.updateLockDate();

      expect(await lockout.getLockDate(), isNull);
      expect(await lockout.shouldLock(), isFalse);
    });

    test('an expired deadline no longer locks the wallet', () async {
      final vault = const Vault();
      final lockout = PinLockout(vault);
      // Written directly as ISO-8601 UTC, the format current builds use.
      await vault.set(
        'fkaspium_lock_duraton',
        DateTime.now().toUtc().subtract(const Duration(minutes: 1)).toIso8601String(),
      );

      expect(await lockout.shouldLock(), isFalse);
    });

    test('an unparseable deadline is treated as no lockout', () async {
      final vault = const Vault();
      final lockout = PinLockout(vault);
      await vault.set('fkaspium_lock_duraton', 'not-a-timestamp');

      expect(await lockout.getLockDate(), isNull);
      expect(await lockout.shouldLock(), isFalse);
    });
  });
}
