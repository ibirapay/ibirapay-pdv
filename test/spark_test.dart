import 'dart:convert';

import 'package:breez_sdk_spark_flutter/breez_sdk_spark.dart' as breez;
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/lightning.dart';
import 'package:ibirapay_pdv/spark.dart';

void main() {
  test('a sale above the cap is refused before anything is sent', () {
    sparkCapCheck(5000, 5000); // at the cap is fine
    expect(() => sparkCapCheck(5001, 5000), throwsA(isA<LnError>().having((e) => e.message, 'message', contains('limite'))));
  });

  // Why this exists: the old default of 5,000 sats (~R$ 18) refused an ordinary sale. A till's own cap may
  // still be lower (spark.max_sale_sats), but the default must never be. The default is sized in sats for
  // R$ 2.000 per sale with the price falling to ~R$ 307 mil/BTC, so these amounts are checked at the price
  // they were sized for (BTCBRL ~366 mil) AND at the floor of that band.
  test('the default cap takes an ordinary sale and refuses an absurd one', () {
    sparkCapCheck(53400, sparkMaxSaleSatsDefault); // R$ 200 in 2026-11
    sparkCapCheck(546000, sparkMaxSaleSatsDefault); // R$ 2.000 at BTCBRL 366 mil
    sparkCapCheck(650000, sparkMaxSaleSatsDefault); // R$ 2.000 at the floor of the band, BTCBRL ~307 mil
    expect(() => sparkCapCheck(sparkMaxSaleSatsDefault + 1, sparkMaxSaleSatsDefault), throwsA(isA<LnError>()));
  });

  group('invoice state', () {
    test('completed is SETTLED, failed is CANCELED', () {
      expect(sparkInvoiceState(breez.PaymentStatus.completed, ageSec: 0, windowSec: 300), 'SETTLED');
      expect(sparkInvoiceState(breez.PaymentStatus.failed, ageSec: 0, windowSec: 300), 'CANCELED');
    });

    test('pending is OPEN inside the QR window and CANCELED after it', () {
      expect(sparkInvoiceState(breez.PaymentStatus.pending, ageSec: 299, windowSec: 300), 'OPEN');
      expect(sparkInvoiceState(breez.PaymentStatus.pending, ageSec: 301, windowSec: 300), 'CANCELED');
    });
  });

  test('the deployment JSON is the shape the SDK reads: 3 operators, threshold 2, 66-hex identity keys', () {
    final d = jsonDecode(sparkDeploymentJson) as Map<String, dynamic>;
    final ops = (d['signing_operators'] as List).cast<Map<String, dynamic>>();
    expect(ops, hasLength(3));
    expect(d['threshold'], 2);
    for (final op in ops) {
      expect(op['identity_public_key'], matches(RegExp(r'^0[23][0-9a-f]{64}$')));
      expect((op['address'] as String).startsWith('https://'), isTrue);
    }
    final ssp = d['ssp_config'] as Map<String, dynamic>;
    expect(ssp['identity_public_key'], matches(RegExp(r'^0[23][0-9a-f]{64}$')));
  });

  group('one Spark connection per process', () {
    test('the same seed reuses the connection, even when asked at once', () async {
      var connects = 0;
      final c = OneConnection<String>((k) async {
        connects++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return 'sdk-$k';
      }, (_) async {});
      final got = await Future.wait([c.get('seed'), c.get('seed'), c.get('seed')]);
      expect(got, ['sdk-seed', 'sdk-seed', 'sdk-seed']);
      expect(connects, 1, reason: 'two SDK instances on one storage directory are forbidden');
    });

    test('another seed closes the old connection, and waits for it, before opening', () async {
      final log = <String>[];
      final c = OneConnection<String>((k) async {
        log.add('open $k');
        return k;
      }, (old) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        log.add('closed $old');
      });
      await c.get('a');
      await c.get('b');
      expect(log, ['open a', 'closed a', 'open b']);
    });

    test('a failed open does not block the next one', () async {
      var fail = true;
      final c = OneConnection<String>((k) async {
        if (fail) throw StateError('operators unreachable');
        return k;
      }, (_) async {});
      await expectLater(c.get('a'), throwsStateError);
      fail = false;
      expect(await c.get('a'), 'a');
    });
  });

  test('held sats before a seed change: spendable plus recoverable, and any token balance refuses', () {
    final b = BigInt.from;
    expect(sparkHeldSats(balance: b(0), recoverable: b(0), tokens: [b(0)]), 0);
    expect(sparkHeldSats(balance: b(0), recoverable: b(700), tokens: const []), 700);
    expect(sparkHeldSats(balance: b(50), recoverable: b(7), tokens: const []), 57);
    expect(() => sparkHeldSats(balance: b(0), recoverable: b(0), tokens: [b(0), b(1)]), throwsA(isA<LnError>()));
  });

  test('our invoices offer no Spark route: every payment carries the hash invoiceState matches', () {
    expect(sparkPreferSparkRoute, isFalse, reason: 'a Spark-transfer payment has no htlcDetails: a paid sale would expire');
  });

  group('the seed handed to the SDK', () {
    test('the 12 words stay a mnemonic (a till set up before the one-wallet change keeps its wallet)', () {
      const words = 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';
      final seed = SparkBackend.seedOf(words);
      expect(seed, isA<breez.Seed_Mnemonic>());
      expect((seed as breez.Seed_Mnemonic).mnemonic, words);
    });

    test('a derived key becomes raw entropy of the same 32 bytes', () {
      final seed = SparkBackend.seedOf('entropy:${'0a' * 32}');
      expect(seed, isA<breez.Seed_Entropy>());
      expect((seed as breez.Seed_Entropy).field0, List.filled(32, 0x0a));
    });
  });
}
