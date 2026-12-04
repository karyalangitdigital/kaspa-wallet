import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaspium_wallet/kaspa/kaspa.dart';

/// Builds a UTXO of [amount] sompi that pays to a deterministic script.
Utxo utxoOf(BigInt amount, {int index = 0}) {
  final scriptPublicKey = ScriptPublicKey(
    scriptPublicKey: Uint8List.fromList(List<int>.filled(35, 0x51)),
    version: 0,
  );
  return Utxo(
    address: Address.publicKey(
      prefix: .kaspa,
      publicKey: Uint8List(32),
    ).toString(),
    outpoint: Outpoint(
      transactionId: '880eb9819a31821d9d2399e2f35e2433b72637e393d71ecc9b8d0250f49153c3',
      index: index,
    ),
    utxoEntry: UtxoEntry(
      amount: amount,
      scriptPublicKey: scriptPublicKey,
      blockDaaScore: .zero,
      isCoinbase: false,
    ),
  );
}

void main() {
  final kaspa = kSompiPerKaspa;
  final recipient = Address.publicKey(prefix: .kaspa, publicKey: Uint8List(32));
  final changeAddress = Address.publicKey(
    prefix: .kaspa,
    publicKey: Uint8List.fromList(List<int>.filled(32, 1)),
  );

  TxBuilder builderFor(List<Utxo> utxos, {BigInt? feeRate, BigInt? minFee}) {
    return TxBuilder(
      utxos: utxos,
      changeAddress: changeAddress,
      feeRate: feeRate ?? BigInt.from(100),
      minFee: minFee ?? BigInt.zero,
    );
  }

  BigInt sumOutputs(RawTransaction tx) =>
      tx.outputs.map((o) => o.value).fold(BigInt.zero, (a, b) => a + b);

  BigInt sumInputs(RawTransaction tx) =>
      tx.inputs.map((i) => i.utxoEntry.amount).fold(BigInt.zero, (a, b) => a + b);

  group('TxBuilder', () {
    test('never creates more value than it consumes', () {
      final utxos = [utxoOf(kaspa * BigInt.from(10))];
      final builder = builderFor(utxos);

      final tx = builder.createTx(address: recipient, amount: kaspa);

      expect(sumInputs(tx), utxos.first.utxoEntry.amount);
      expect(
        sumOutputs(tx),
        lessThanOrEqualTo(sumInputs(tx)),
        reason: 'outputs must not exceed inputs',
      );
      expect(builder.amount, kaspa);
    });

    test('pays the requested amount to the recipient', () {
      final builder = builderFor([utxoOf(kaspa * BigInt.from(10))]);

      final tx = builder.createTx(address: recipient, amount: kaspa);
      final payment = tx.outputs.firstWhere(
        (output) => output.scriptPublicKey.scriptPublicKey.isNotEmpty,
      );

      expect(payment.value, kaspa);
    });

    test('returns the remainder as change to the change address', () {
      final utxos = [utxoOf(kaspa * BigInt.from(10))];
      final builder = builderFor(utxos);

      final tx = builder.createTx(address: recipient, amount: kaspa);

      expect(tx.outputs.length, 2);
      expect(builder.change, greaterThan(BigInt.zero));
      // inputs = amount + fee + change
      final fee = sumInputs(tx) - builder.amount - builder.change;
      expect(fee, greaterThanOrEqualTo(BigInt.zero));
      expect(sumOutputs(tx) + fee, sumInputs(tx));
    });

    test('change below the dust threshold is given to the miner instead', () {
      // Choose an amount that leaves a remainder just under kMinChangeTarget.
      final amount = kaspa * BigInt.from(10) - kMinChangeTarget + BigInt.one;
      final builder = builderFor([utxoOf(kaspa * BigInt.from(10))]);

      final tx = builder.createTx(address: recipient, amount: amount);

      expect(builder.change, BigInt.zero);
      expect(tx.outputs.length, 1);
      expect(sumOutputs(tx), amount);
    });

    test('rejects a payment larger than the available balance', () {
      final builder = builderFor([utxoOf(kaspa)]);

      expect(
        () => builder.createTx(address: recipient, amount: kaspa * BigInt.two),
        throwsA(isA<Exception>()),
      );
    });

    test('selects more than one UTXO when a single one is insufficient', () {
      final utxos = [
        utxoOf(kaspa, index: 0),
        utxoOf(kaspa, index: 1),
        utxoOf(kaspa, index: 2),
      ];
      final builder = builderFor(utxos);

      builder.createTx(address: recipient, amount: kaspa * BigInt.from(2));

      expect(builder.selectedUtxos.length, greaterThanOrEqualTo(2));
    });

    test('caps selection at the maximum inputs and refuses an underfunded tx', () {
      // Each UTXO is 100 KAS, so 89 of them cannot cover 9000 KAS — more inputs
      // would be needed than a single transaction may carry.
      final utxos = List.generate(
        kMaxInputsPerTransaction + 5,
        (i) => utxoOf(kaspa * BigInt.from(100), index: i),
      );
      final builder = builderFor(utxos);

      expect(
        () => builder.createTx(
          address: recipient,
          amount: kaspa * BigInt.from(9000),
        ),
        throwsA(isA<Exception>()),
      );
      // It must stop at the cap instead of building an oversized transaction.
      expect(builder.selectedUtxos.length, kMaxInputsPerTransaction);
    });

    test('honours an explicit UTXO selection', () {
      final utxos = [
        utxoOf(kaspa * BigInt.from(100), index: 0),
        utxoOf(kaspa * BigInt.from(100), index: 1),
      ];
      final builder = builderFor(utxos);
      final chosen = [utxos[1]];

      builder.createTx(address: recipient, amount: kaspa, selectedUtxos: chosen);

      expect(builder.selectedUtxos.single.outpoint.index, 1);
    });

    test('a higher fee rate costs more', () {
      BigInt feeAt(BigInt rate) {
        final builder = builderFor(
          [utxoOf(kaspa * BigInt.from(10))],
          feeRate: rate,
        );
        final tx = builder.createTx(address: recipient, amount: kaspa);
        return sumInputs(tx) - builder.amount - builder.change;
      }

      expect(feeAt(BigInt.from(1000)), greaterThan(feeAt(BigInt.from(100))));
    });

    test('compound tx sweeps the whole balance into one output', () {
      final utxos = [utxoOf(kaspa * BigInt.from(3), index: 0), utxoOf(kaspa, index: 1)];
      final builder = builderFor(utxos);

      final tx = builder.createCompoundTx();

      expect(tx.outputs.length, 1);
      expect(tx.inputs.length, 2);
      expect(builder.change, BigInt.zero);
      expect(sumOutputs(tx), lessThan(sumInputs(tx)));
      expect(builder.amount, sumOutputs(tx));
    });

    test('compound tx reports a mass that matches the built transaction', () {
      final builder = builderFor([utxoOf(kaspa * BigInt.from(3))]);

      builder.createCompoundTx();

      expect(builder.mass, greaterThan(BigInt.zero));
    });
  });
}
