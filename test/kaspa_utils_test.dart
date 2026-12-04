import 'package:flutter_test/flutter_test.dart';
import 'package:kaspium_wallet/kaspa/kaspa.dart';

void main() {
  group('bigIntToUint64Le', () {
    test('encodes values as 8 little-endian bytes', () {
      expect(bigIntToUint64Le(BigInt.zero), [0, 0, 0, 0, 0, 0, 0, 0]);
      expect(bigIntToUint64Le(BigInt.one), [1, 0, 0, 0, 0, 0, 0, 0]);
      expect(
        bigIntToUint64Le(BigInt.from(0x0102030405060708)),
        [0x08, 0x07, 0x06, 0x05, 0x04, 0x03, 0x02, 0x01],
      );
    });

    test('encodes one Kaspa (1e8 sompi) correctly', () {
      expect(
        bigIntToUint64Le(kSompiPerKaspa),
        [0x00, 0xE1, 0xF5, 0x05, 0x00, 0x00, 0x00, 0x00],
      );
    });

    test('is always 8 bytes, including for large amounts', () {
      final large = BigInt.parse('2870000000000000000'); // 28.7B KAS in sompi
      expect(bigIntToUint64Le(large).length, 8);
      expect(bigIntToUint64Le(kMaxUint64).length, 8);
      expect(bigIntToUint64Le(kMaxUint64), List.filled(8, 0xFF));
    });

    test('matches Int64.toBytes for the same value', () {
      for (final value in [
        BigInt.zero,
        BigInt.one,
        BigInt.from(255),
        BigInt.from(256),
        kSompiPerKaspa,
        BigInt.from(123456789012345),
      ]) {
        expect(bigIntToUint64Le(value), value.toInt64().toBytes(), reason: '$value');
      }
    });

    test('rejects negative amounts', () {
      expect(() => bigIntToUint64Le(BigInt.from(-1)), throwsRangeError);
    });

    test('rejects amounts above the uint64 range', () {
      expect(() => bigIntToUint64Le(kMaxUint64 + BigInt.one), throwsRangeError);
      expect(() => (kMaxUint64 + BigInt.one).toInt64(), throwsRangeError);
    });
  });
}
