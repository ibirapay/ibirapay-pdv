import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/gen/pdv.pb.dart';
import 'package:ibirapay_pdv/stable_feed.dart';
import 'package:ibirapay_pdv/stablecoin.dart';

import 'shift_helper.dart';

const usdt0 = '0xc2132D05D31c914a87C6611C10748AEb04B58e8F';
const shop = '0x5aAeb6053F3E94C9b9A09f33669435E7Ef1BeAed';
const chargeId = '0193f3b4-7c2a-7d1e-9b5f-0a1b2c3d4e5f';
// ChargeSplitter.addressOf(USDT0, shop, 0x…0193f3b47c2a7d1e9b5f0a1b2c3d4e5f, 20000) on Polygon (cast call, 10-24)
const onChainPay = '0x185d4a11D35596976FedA766b26b14da468f3674';
const tx = '0xabababababababababababababababababababababababababababababababab';
const goodHash = '0xcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcd';

CreateChargeResponse response(DateTime now) => CreateChargeResponse(
  chargeId: chargeId,
  chainId: Int64(137),
  tokenContract: usdt0,
  payAddress: onChainPay,
  units: '2000000',
  feeUnits: '20000',
  totalUnits: '2020000',
  expiresAt: now.add(const Duration(minutes: 30)).toUtc().toIso8601String(),
  bitgoFactory: polygonFactory,
  implementation: polygonImplementation,
  splitter: polygonSplitter,
);

String receiptOf({
  String to = onChainPay,
  String token = usdt0,
  int logIndex = 3,
  int block = 100,
  String hash = goodHash,
}) => jsonEncode({
  'status': '0x1',
  'transactionHash': tx,
  'blockHash': hash,
  'blockNumber': '0x${block.toRadixString(16)}',
  'logs': [
    {
      'address': token,
      'topics': [
        '0xddf252ad1be2c89b69c2b068fc378daa952ba7f163c4a11628f55a4df523b3ef',
        '0x${shop.substring(2).padLeft(64, '0')}',
        '0x${to.substring(2).padLeft(64, '0')}',
      ],
      'data': '0x${BigInt.from(2020000).toRadixString(16).padLeft(64, '0')}',
      'logIndex': '0x${logIndex.toRadixString(16)}',
      'removed': false,
    },
  ],
});

class FakeChain implements ChainReader {
  int id = 137, finalized = 200, latest = 210, timestamp = 1700000000, receipts = 0;
  String? receiptJson = receiptOf();
  String? hash = goodHash;
  Map<int, int> times = {}; // per-block timestamps, else [timestamp]
  List<(String, int)> logs = [];

  @override
  Future<int> chainId() async => id;
  @override
  Future<String?> receipt(String txHash) async {
    receipts++;
    return receiptJson;
  }

  @override
  Future<int> finalizedBlock() async => finalized;
  @override
  Future<int> latestBlock() async => latest;
  @override
  Future<({String hash, int timestamp})?> blockAt(int number) async =>
      hash == null ? null : (hash: hash!, timestamp: times[number] ?? timestamp);
  @override
  Future<List<(String, int)>> transferLogs(String token, String to, int from, int toBlock) async => logs;
  @override
  Future<BigInt> tokenBalance(String token, String holder) async => BigInt.zero;
  @override
  Future<bool> feePaid(String forwarder) async => false;
}

void main() {
  group('checkCharge', () {
    final now = DateTime.now();
    CheckedCharge check(CreateChargeResponse r, {BigInt? maxFee}) => checkCharge(
      r,
      chargeId: chargeId,
      token: 'USDT0',
      shop: shop,
      units: BigInt.from(2000000),
      maxFee: maxFee ?? BigInt.from(100000),
      now: now,
    );
    Matcher refused(String why) => throwsA(isA<StableError>().having((e) => e.message, 'message', contains(why)));

    test('accepts the relay answer whose pay address the deployed splitter computes', () {
      final c = check(response(now));
      expect(c.payAddress, onChainPay);
      expect(c.total, BigInt.from(2020000));
      expect(c.fee, BigInt.from(20000));
    });

    test('each mismatch is refused with its own reason', () {
      expect(() => check(response(now)..chainId = Int64(1)), refused('rede errada'));
      expect(() => check(response(now)..bitgoFactory = shop), refused('contratos diferentes'));
      expect(() => check(response(now)..implementation = shop), refused('contratos diferentes'));
      expect(() => check(response(now)..splitter = shop), refused('contratos diferentes'));
      expect(() => check(response(now)..tokenContract = shop), refused('contrato do token'));
      expect(() => check(response(now)..units = '1999999'), refused('valor diferente'));
      expect(() => check(response(now)..totalUnits = '2020001'), refused('total diferente'));
      expect(() => check(response(now)..feeUnits = 'x'), refused('valores inválidos'));
      expect(() => check(response(now), maxFee: BigInt.from(19999)), refused('acima do limite'));
      expect(() => check(response(now)..expiresAt = now.toUtc().toIso8601String()), refused('validade'));
      expect(
        () => check(response(now)..expiresAt = now.add(const Duration(minutes: 61)).toUtc().toIso8601String()),
        refused('validade'),
      );
      expect(() => check(response(now)..chargeId = 'not-a-uuid'), refused('id de cobrança'));
      // the till chose the id: any other one is refused, whatever address comes with it
      expect(
        () => check(response(now)..chargeId = '0193f3b4-7c2a-7d1e-9b5f-0a1b2c3d4e50'),
        refused('diferente do pedido'),
      );
      expect(check(response(now)..chargeId = chargeId.toUpperCase()).chargeId, chargeId);
      expect(() => check(response(now)..payAddress = shop), refused('endereço'));
      expect(
        () => checkCharge(
          response(now),
          chargeId: chargeId,
          token: 'DAI',
          shop: shop,
          units: BigInt.one,
          maxFee: BigInt.one,
          now: now,
        ),
        refused('token não suportado'),
      );
    });
  });

  group('verifyEvent', () {
    Future<TokenTransfer?> verify(FakeChain c, {int logIndex = 3, String hash = tx}) =>
        verifyEvent(c, txHash: hash, logIndex: logIndex, token: usdt0, payAddress: onChainPay);
    final rejected = throwsA(isA<TransferRejected>());

    test('final, canonical transfer to the pay address counts with the chain\'s value', () async {
      final t = await verify(FakeChain());
      expect(t!.value, BigInt.from(2020000));
      expect(t.blockNumber, 100);
    });

    test('not yet: unknown receipt, not final, block hash differs (reorg), even with a wrong log', () async {
      expect(await verify(FakeChain()..receiptJson = null), isNull);
      expect(await verify(FakeChain()..finalized = 99), isNull);
      expect(await verify(FakeChain()..hash = '0x${'ef' * 32}'), isNull);
      expect(await verify(FakeChain()..hash = null), isNull);
      // a receipt not final yet is never a final answer: no rejection before finality
      expect(await verify(FakeChain()..finalized = 99, logIndex: 4), isNull);
    });

    test('rejected only once final and canonical: other log, recipient, token, failed tx, bad event', () async {
      await expectLater(verify(FakeChain(), logIndex: 4), rejected);
      await expectLater(verify(FakeChain()..receiptJson = receiptOf(to: shop)), rejected);
      await expectLater(verify(FakeChain()..receiptJson = receiptOf(token: shop)), rejected);
      final failed = jsonDecode(receiptOf()) as Map<String, dynamic>..['status'] = '0x0';
      await expectLater(verify(FakeChain()..receiptJson = jsonEncode(failed)), rejected);
      final asked = FakeChain();
      await expectLater(verify(asked, hash: 'not-a-hash'), rejected);
      await expectLater(verify(asked, logIndex: -1), rejected);
      expect(asked.receipts, 0, reason: 'a malformed relay event never reaches a node');
    });

    test('a node on another chain is an error, never a rejection', () async {
      await expectLater(
        verify(FakeChain()..id = 1),
        throwsA(predicate((e) => e is StableError && e is! TransferRejected)),
      );
    });
  });

  group('two nodes', () {
    Future<TokenTransfer?> verify(List<FakeChain> cs) =>
        verifyEventOnAll(cs, txHash: tx, logIndex: 3, token: usdt0, payAddress: onChainPay);
    final transient = throwsA(predicate((e) => e is StableError && e is! TransferRejected));

    test('counts only when both show the same final transfer', () async {
      expect((await verify([FakeChain(), FakeChain()]))!.value, BigInt.from(2020000));
      expect(await verify([FakeChain(), FakeChain()..finalized = 99]), isNull);
      expect(await verify([FakeChain(), FakeChain()..receiptJson = null]), isNull);
    });

    test('disagreement is retried, never credited; both rejecting is final', () async {
      await expectLater(verify([FakeChain(), FakeChain()..receiptJson = receiptOf(to: shop)]), transient);
      await expectLater(verify([FakeChain(), FakeChain()..receiptJson = receiptOf(block: 101)]), transient);
      // same height, another block: each node canonical on its own fork
      final fork = '0x${'ef' * 32}';
      await expectLater(
        verify([
          FakeChain(),
          FakeChain()
            ..receiptJson = receiptOf(hash: fork)
            ..hash = fork,
        ]),
        transient,
      );
      await expectLater(
        verify([FakeChain()..receiptJson = receiptOf(to: shop), FakeChain()..receiptJson = receiptOf(to: shop)]),
        throwsA(isA<TransferRejected>()),
      );
      await expectLater(verifyEventOnAll([], txHash: tx, logIndex: 3, token: usdt0, payAddress: onChainPay), transient);
    });

    test('start block = agreed lowest FINALIZED block + 1, refused on skew or a disagreeing block', () async {
      expect(await startBlockOnAll([FakeChain()..finalized = 195, FakeChain()]), 196);
      expect(await startBlockOnAll([FakeChain()..latest = 999, FakeChain()]), 201); // the latest head is never used
      expect(await startBlockOnAll([FakeChain(), FakeChain()..finalized = 230]), 201); // 30 apart: still fine
      await expectLater(startBlockOnAll([FakeChain(), FakeChain()..finalized = 231]), throwsA(isA<StableError>()));
      await expectLater(
        startBlockOnAll([FakeChain(), FakeChain()..hash = '0x${'ef' * 32}']),
        throwsA(isA<StableError>()),
      );
      await expectLater(startBlockOnAll([FakeChain(), FakeChain()..hash = null]), throwsA(isA<StableError>()));
      // two nodes of another chain agree with each other just as well: refused before any QR
      await expectLater(startBlockOnAll([FakeChain()..id = 1, FakeChain()..id = 1]), throwsA(isA<StableError>()));
      expect(
        await blockTimeOnAll([FakeChain(), FakeChain()], 100),
        DateTime.fromMillisecondsSinceEpoch(1700000000 * 1000, isUtc: true),
      );
      // one node can never fake a block's time: any disagreement (time, hash, unknown block) waits
      expect(await blockTimeOnAll([FakeChain(), FakeChain()..timestamp = 1], 100), isNull);
      expect(await blockTimeOnAll([FakeChain(), FakeChain()..hash = '0x${'ef' * 32}'], 100), isNull);
      expect(await blockTimeOnAll([FakeChain(), FakeChain()..hash = null], 100), isNull);
      expect(await blockTimeOnAll([FakeChain(), FakeChain()], 100, hash: '0x${'ef' * 32}'), isNull);
      expect(await blockTimeOnAll([FakeChain(), FakeChain()], 100, hash: goodHash.toUpperCase()), isNotNull);
    });
  });

  test('charge ids: random version-4 UUIDs', () {
    final ids = {for (var i = 0; i < 1000; i++) newChargeId()};
    expect(ids.length, 1000);
    for (final id in ids.take(20)) {
      expect(id, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    }
  });

  test('amount helpers', () {
    expect(roundUpTo(BigInt.from(2020026), BigInt.from(10000)), BigInt.from(2030000));
    expect(roundUpTo(BigInt.from(2030000), BigInt.from(10000)), BigInt.from(2030000));
    expect(fmtUnits(BigInt.from(5030000)), '5,03');
    expect(fmtUnits(BigInt.from(5020026)), '5,020026');
    expect(fmtUnits(BigInt.from(20000)), '0,02');
    expect(isChecksumAddress(shop), isTrue);
    expect(isChecksumAddress(shop.toLowerCase()), isFalse);
    expect(isChecksumAddress('0x${'0' * 40}'), isFalse);
  });

  group('ledger', () {
    late AppDb db;
    setUp(() async {
      db = AppDb(NativeDatabase.memory());
      await openTestShift(db);
    });
    tearDown(() => db.close());

    // R$ 10,00 sale at R$ 5,00/USDT: 2.000000 USDT + 0.020000 fee = 2.020000; 1 centavo = 2000 units
    Future<(int, int)> charge({int cents = 1000, Duration expiresIn = const Duration(minutes: 30)}) async {
      final p = await db.saveProduct(ProductsCompanion.insert(code: '1', name: 'P', priceCents: cents));
      final sale = await db.openSale([CartLine(product: p, qtyMilli: 1000, totalCents: cents)]);
      final id = await db.addStablePayment(
        PaymentsCompanion.insert(
          saleId: sale,
          rail: 'stable',
          amountCents: cents,
          status: const Value('pending'),
          ref: const Value('fwd:$chargeId'),
        ),
        StableChargesCompanion.insert(
          chargeId: chargeId,
          token: 'USDT0',
          tokenContract: usdt0,
          payAddress: onChainPay,
          units: '2000000',
          feeUnits: '20000',
          totalUnits: '2020000',
          rateE6: 5000000,
          expiresAt: DateTime.now().add(expiresIn),
          startBlock: 50,
        ),
      );
      return (sale, id);
    }

    final mined = DateTime.now(); // charges expire 30 min from now: in the window
    Future<Payment> row(int id) => (db.select(db.payments)..where((p) => p.id.equals(id))).getSingle();
    Future<void> credit(String log, int units) => db.creditStable(chargeId, '$tx:$log', BigInt.from(units), 100, mined);

    test('exact total settles and the sale commits', () async {
      final (sale, id) = await charge();
      await credit('1', 2020000);
      final p = await row(id);
      expect((p.status, p.amountCents, p.changeCents, p.extId), ('settled', 1000, 0, 'fwd:$chargeId'));
      await db.commitSale(sale);
    });

    test('short stays pending ("faltam"), a top-up completes it', () async {
      final (_, id) = await charge();
      await credit('1', 1000000);
      expect((await row(id)).status, 'pending');
      await credit('2', 1020000);
      expect((await row(id)).status, 'settled');
    });

    test('over: excess becomes BRL change, applied stays the sale part', () async {
      final (sale, id) = await charge();
      await credit('1', 2520000);
      final p = await row(id);
      expect((p.amountCents, p.changeCents), (1250, 250));
      expect(await db.appliedCents(sale, ['settled']), 1000);
    });

    test('closing short but above the fee settles the shop\'s net; the rest is open for another rail', () async {
      final (sale, id) = await charge();
      await credit('1', 1020000);
      await db.closeStable(id);
      final p = await row(id);
      expect((p.status, p.amountCents), ('settled', 500));
      expect(await db.appliedCents(sale, ['settled', 'pending']), 500);
    });

    test('closing below the fee expires with a note; nothing received expires without one', () async {
      final (_, id) = await charge();
      await credit('1', 10000);
      await db.closeStable(id);
      expect((await row(id)).status, 'expired');
      expect((await db.stableChargeOf(id))!.note, contains('abaixo da taxa'));
    });

    test('expired charge, then the full amount: revives while the sale is open', () async {
      final (_, id) = await charge();
      await db.closeStable(id);
      expect((await row(id)).status, 'expired');
      expect((await db.stableChargeOf(id))!.note, isNull);
      await credit('1', 2020000);
      expect((await row(id)).status, 'settled');
    });

    test('money after a settled charge is a late notice outside the sale', () async {
      final (sale, id) = await charge();
      await credit('1', 2020000);
      await credit('2', 1000000);
      final late = await db.latePayments();
      expect((late.single.amountCents, late.single.saleId), (500, sale));
      expect(await db.appliedCents(sale, ['settled']), 1000);
      expect((await row(id)).amountCents, 1000);
      await credit('2', 1000000); // replayed: no second notice
      expect((await db.latePayments()).length, 1);
      await credit('3', 500000); // a second late transfer: only its own amount, never the first one again
      expect([for (final p in await db.latePayments()) p.amountCents], [500, 250]);
    });

    test('one tx:log credits once, also concurrently', () async {
      final (_, id) = await charge();
      await Future.wait([credit('1', 1010000), credit('1', 1010000)]);
      expect((await row(id)).status, 'pending');
      await credit('2', 1010000);
      expect((await row(id)).status, 'settled');
    });

    test('expiry sweep waits the grace period and the charge\'s replay', () async {
      final (_, id) = await charge(expiresIn: const Duration(minutes: -1));
      await db.closeExpiredStable(DateTime.now(), ready: (_) async => true);
      expect((await row(id)).status, 'pending');
      final later = DateTime.now().add(const Duration(minutes: 3));
      await db.closeExpiredStable(later, ready: (_) async => false); // the till's own scan is not complete
      expect((await row(id)).status, 'pending');
      await db.closeExpiredStable(later, ready: (c) async => c.chargeId == chargeId);
      expect((await row(id)).status, 'expired');
    });

    test('watched: every pending charge whatever its age; others until 24 h after expiry', () async {
      final (_, id) = await charge(expiresIn: const Duration(hours: -30));
      expect(await db.watchStableIds().first, [chargeId]); // pending, 30 h past expiry: still watched
      await db.closeStable(id);
      expect(await db.watchStableIds().first, isEmpty); // expired 30 h ago: outside the relay's late window
      await (db.update(db.stableCharges)..where((c) => c.paymentId.equals(id))).write(
        StableChargesCompanion(expiresAt: Value(DateTime.now().subtract(const Duration(hours: 23)))),
      );
      expect(await db.watchStableIds().first, [chargeId]);
    });

    test('a transfer older than the charge\'s start block never counts', () async {
      final (_, id) = await charge();
      expect(await db.creditStable(chargeId, '$tx:1', BigInt.from(2020000), 49, mined), isFalse);
      expect((await row(id)).status, 'pending');
      expect(await db.hasStableTransfer('$tx:1'), isFalse);
      expect((await db.stableChargeOf(id))!.note, contains('anterior à cobrança'));
      expect(await db.creditStable(chargeId, '$tx:2', BigInt.from(2020000), 50, mined), isTrue);
      expect((await row(id)).status, 'settled');
    });

    test(
      'close scan: the till finds a transfer the relay never sent, credits it, then lets the charge close',
      () async {
        final (_, id) = await charge(expiresIn: const Duration(minutes: -5));
        final c = (await db.stableChargeOf(id))!;
        final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        final beforeExpiry = c.expiresAt.millisecondsSinceEpoch ~/ 1000 - 60;
        List<FakeChain> nodes() => [
          for (var i = 0; i < 2; i++)
            FakeChain()
              ..timestamp = nowSec
              ..times = {100: beforeExpiry}
              ..logs = [(tx, 3)],
        ];
        // finalized block time before the expiry: not yet
        expect(await scanBeforeClose(db, [for (final n in nodes()) n..timestamp = beforeExpiry], c), isFalse);
        // a node that cannot verify the listed transfer yet holds the close
        expect(await scanBeforeClose(db, [nodes().first, nodes().last..finalized = 99], c), isFalse);
        // both verify it, but disagree on its block's time: wait, never guess on which side of the expiry it is
        expect(
          await scanBeforeClose(db, [
            nodes().first,
            nodes().last..times = {100: beforeExpiry + 1},
          ], c),
          isFalse,
        );
        expect((await row(id)).status, 'pending');
        // both verify: credited (mined before the expiry, so it settles the sale), and the charge may close
        expect(await scanBeforeClose(db, nodes(), c), isTrue);
        expect((await row(id)).status, 'settled');
        expect(await db.hasStableTransfer('$tx:3'), isTrue);
      },
    );

    test('close scan: nothing listed, or only logs the final receipts reject, lets it close', () async {
      final (_, id) = await charge(expiresIn: const Duration(minutes: -5));
      final c = (await db.stableChargeOf(id))!;
      expect(
        await scanBeforeClose(db, [FakeChain()..timestamp = 1 << 32, FakeChain()..timestamp = 1 << 32], c),
        isTrue,
      );
      // an empty scan of another chain never closes it
      final eth = [
        for (var i = 0; i < 2; i++)
          FakeChain()
            ..timestamp = 1 << 32
            ..id = 1,
      ];
      expect(await scanBeforeClose(db, eth, c), isFalse);
      final lying = [
        for (var i = 0; i < 2; i++)
          FakeChain()
            ..timestamp = 1 << 32
            ..logs = [(tx, 3)]
            ..receiptJson = receiptOf(to: shop),
      ];
      expect(await scanBeforeClose(db, lying, c), isTrue);
      expect((await row(id)).status, 'pending');
      expect(await db.hasStableTransfer('$tx:3'), isFalse);
    });

    test('settled charges older than the cutoff are listed for the flush check', () async {
      await charge();
      await credit('1', 2020000);
      expect(await db.settledStableSince(DateTime.now().subtract(const Duration(minutes: 1))), isEmpty);
      final listed = await db.settledStableSince(DateTime.now().add(const Duration(minutes: 1)));
      expect([for (final c in listed) c.chargeId], [chargeId]);
    });

    test('unflushed notice: stuck flusher vs a top-up left by design', () async {
      final (_, id) = await charge();
      final c = (await db.stableChargeOf(id))!;
      expect(flushNotice(c, BigInt.zero, false), isNull);
      expect(flushNotice(c, BigInt.from(2020000), false), contains('ainda não repassada'));
      final topup = flushNotice(c, BigInt.from(30000), true);
      expect(topup, contains('complemento de 0,03 USDT'));
      expect(topup, isNot(contains('ainda não repassada')));
    });

    test('settled and late stable payments are streamed for the till page', () async {
      final (_, id) = await charge();
      final outcomes = db.watchStableOutcomes();
      expect(await outcomes.first, isEmpty);
      await credit('1', 2020000);
      expect([for (final p in await outcomes.first) p.id], [id]);
    });

    test('a transfer mined after the expiry never settles: late notice, outside the charge', () async {
      final (sale, id) = await charge();
      final c = (await db.stableChargeOf(id))!;
      final after = c.expiresAt.add(const Duration(seconds: 1));
      expect(await db.creditStable(chargeId, '$tx:1', BigInt.from(2020000), 100, after), isTrue);
      expect((await row(id)).status, 'pending');
      expect([for (final p in await db.latePayments()) (p.saleId, p.amountCents)], [(sale, 1010)]);
      expect(await db.watchStableGross(chargeId).first, BigInt.zero);
      expect(await db.creditStable(chargeId, '$tx:1', BigInt.from(2020000), 100, after), isFalse); // once
      await db.closeStable(id);
      expect((await row(id)).status, 'expired'); // the late money never revives it
      expect(await db.creditStable(chargeId, '$tx:2', BigInt.from(2020000), 100, c.expiresAt), isTrue);
      expect((await row(id)).status, 'settled'); // mined exactly at the expiry still counts
    });

    test('Encerrar = release now: the payment expires at once, what was mined before still credits', () async {
      final (_, id) = await charge();
      final at = DateTime.now();
      await db.requestCloseStable(id, at);
      expect((await row(id)).status, 'expired'); // the sale is free for another method right away
      final c = (await db.stableChargeOf(id))!;
      expect(c.expiresAt.difference(at).inSeconds.abs(), lessThan(2));
      expect(await db.setting('$closingKey$chargeId', ''), '1'); // the till's scan is still owed
      await db.requestCloseStable(id, at.add(const Duration(hours: 1))); // never moved later
      expect((await db.stableChargeOf(id))!.expiresAt, c.expiresAt);
      expect(await db.watchStableIds().first, [chargeId]); // still watched for late money
      // sent just before the close, verified after it: still counts
      await db.creditStable(chargeId, '$tx:1', BigInt.from(1020000), 100, at.subtract(const Duration(seconds: 5)));
      // sent after the close: outside the sale
      await db.creditStable(chargeId, '$tx:2', BigInt.from(1000000), 101, at.add(const Duration(seconds: 5)));
      final p = await row(id);
      expect((p.status, p.amountCents), ('settled', 500)); // partial net of the in-time transfer
      expect([for (final l in await db.latePayments()) l.amountCents], [500]);
    });

    test('Encerrar: the till still scans the chain for the ended charge, even after the payment settled', () async {
      final (_, id) = await charge();
      final at = DateTime.now();
      await db.requestCloseStable(id, at);
      final later = at.add(const Duration(minutes: 4));
      await db.closeExpiredStable(later, ready: (_) async => false); // the scan is not complete: keep waiting
      expect(await db.setting('$closingKey$chargeId', ''), '1');
      await db.closeExpiredStable(at.add(const Duration(minutes: 1)), ready: (_) async => true); // inside the grace
      expect(await db.setting('$closingKey$chargeId', ''), '1');
      // the relay credits one transfer (payment settles), the scan later finds one the relay never reported
      await db.creditStable(chargeId, '$tx:1', BigInt.from(1020000), 100, at.subtract(const Duration(seconds: 5)));
      expect((await row(id)).status, 'settled');
      await db.closeExpiredStable(
        later,
        ready: (c) async {
          await db.creditStable(
            c.chargeId,
            '$tx:2',
            BigInt.from(1000000),
            101,
            at.subtract(const Duration(seconds: 4)),
          );
          return true;
        },
      );
      expect(await db.setting('$closingKey$chargeId', ''), ''); // done
      expect([for (final l in await db.latePayments()) l.amountCents], [500]); // the second one: the sale was settled
    });

    test('Encerrar after a partial payment: its net settles now, only the rest is released', () async {
      final (_, id) = await charge();
      await credit('1', 1020000); // gross 1.02 of 2.02: partial, the payment is still pending
      expect((await row(id)).status, 'pending');
      await db.requestCloseStable(id, DateTime.now());
      final p = await row(id);
      expect((p.status, p.amountCents), ('settled', 500)); // net of what was credited; the rest of the sale is free
    });

    test('zero units ignored, unknown charge refused', () async {
      final (_, id) = await charge();
      await credit('1', 0);
      expect(await db.hasStableTransfer('$tx:1'), isFalse);
      expect((await row(id)).status, 'pending');
      await expectLater(
        db.creditStable('00000000-0000-0000-0000-000000000000', '$tx:9', BigInt.one, 1, mined),
        throwsStateError,
      );
    });
  });
}
