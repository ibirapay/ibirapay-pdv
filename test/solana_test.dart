import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/gen/pdv.pb.dart';
import 'package:grpc/grpc.dart' show StatusCode;
import 'package:ibirapay_pdv/solana.dart';
import 'package:ibirapay_pdv/stable_feed.dart' show solClaimFor;
import 'package:ibirapay_pdv/stablecoin.dart';

import 'shift_helper.dart';

final usdc = solTokens['USDC']!.mint, usdt = solTokens['USDT']!.mint;
String key(int b) => base58Encode(List.filled(32, b));
final shop = key(7), other = key(8), feeOwner = key(9);
final shopAta = ataAddress(shop, usdc), payerAta = key(11), feeAta = key(12);
const chargeId = '0193f3b4-7c2a-7d1e-9b5f-0a1b2c3d4e5f';
const charge2 = '0193f3b4-7c2a-7d1e-9b5f-0a1b2c3d4e60';
final ref = key(20), ref2 = key(21);
final t0 = DateTime.utc(2026, 10, 25, 12);

/// A getTransaction (json) answer: the payer sends [shopGets] to [to]'s token account of [mint] (and 20000 to the fee
/// owner), naming [keys] besides the token accounts.
Map<String, dynamic> txJson({
  required int slot,
  required DateTime at,
  required BigInt shopGets,
  String? to,
  String? mint,
  List<String> keys = const [],
  Object? err,
  bool shopAtaExisted = true,
}) {
  final m = mint ?? usdc;
  Map<String, dynamic> bal(int index, String owner, BigInt amount) => {
    'accountIndex': index,
    'mint': m,
    'owner': owner,
    'programId': 'TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA',
    'uiTokenAmount': {'amount': '$amount', 'decimals': 6},
  };
  final pre = [
    bal(1, 'payer', BigInt.from(100000000)),
    if (shopAtaExisted) bal(2, to ?? shop, BigInt.from(1000000)),
    bal(3, feeOwner, BigInt.zero),
  ];
  final post = [
    bal(1, 'payer', BigInt.from(100000000) - shopGets - BigInt.from(20000)),
    bal(2, to ?? shop, (shopAtaExisted ? BigInt.from(1000000) : BigInt.zero) + shopGets),
    bal(3, feeOwner, BigInt.from(20000)),
  ];
  // the transfer itself: payer -> the shop's token account (or [to]'s), as the SPL Token program's Transfer instruction
  final accountKeys = [key(30), payerAta, shopAta, feeAta, m, ...keys, tokenProgram];
  final toAta = to == null ? shopAta : ataAddress(to, m);
  if (to != null) accountKeys.add(toAta);
  return {
    'slot': slot,
    'blockTime': at.millisecondsSinceEpoch ~/ 1000,
    'meta': {
      'err': err,
      'preTokenBalances': pre,
      'postTokenBalances': post,
      'loadedAddresses': null,
      'innerInstructions': [],
    },
    'transaction': {
      'message': {
        'accountKeys': accountKeys,
        // the keys the tx "names" (a Solana Pay reference) ride on the transfer as appended accounts, as a wallet builds it
        'instructions': [
          transferIx(accountKeys, 1, accountKeys.indexOf(toAta), shopGets, [
            for (final k in keys) accountKeys.indexOf(k),
          ]),
        ],
      },
    },
  };
}

const tokenProgram = 'TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA';

/// An SPL Token Transfer instruction (tag 3, u64 amount) from account [from] to account [to] (indexes), authority = account 0.
Map<String, dynamic> transferIx(List<String> keys, int from, int to, BigInt amount, [List<int> extras = const []]) => {
  'programIdIndex': keys.indexOf(tokenProgram),
  'accounts': [from, to, 0, ...extras],
  'data': base58Encode([3, for (var i = 0; i < 8; i++) ((amount >> (8 * i)) & BigInt.from(0xff)).toInt()]),
};

/// The amount of outer instruction [index] of [tx] (what an honest relay answers for that instruction).
BigInt amountOf(Map<String, dynamic> tx, [int index = 0]) {
  final data = base58Decode(((tx['transaction'] as Map)['message'] as Map)['instructions'][index]['data'] as String)!;
  return data.sublist(1, 9).reversed.fold(BigInt.zero, (n, b) => (n << 8) | BigInt.from(b));
}

/// What an honest relay answers to a claim of [instruction] of [sig]: that instruction and its amount, read from what [node] holds.
SolClaimAnswer honest(FakeSol node, String sig, [String instruction = '0']) =>
    SolClaimAnswer(SolClaim.claimed, instruction: instruction, units: amountOf(node.txs[sig]!, int.parse(instruction)));

class FakeSol implements SolReader {
  String genesis = solanaGenesis;
  int fin = 1000;
  DateTime finTime = t0;
  final sigs = <String, List<({String sig, int slot})>>{};
  final txs = <String, Map<String, dynamic>>{};
  final ready = <String>{}; // owner|mint with an associated token account

  /// Adds [tx] under [sig], listed for every address in [on].
  void add(String sig, Map<String, dynamic> tx, List<String> on) {
    txs[sig] = tx;
    for (final a in on) {
      (sigs[a] ??= []).insert(0, (sig: sig, slot: tx['slot'] as int));
    }
  }

  @override
  Future<String> genesisHash() async => genesis;
  @override
  Future<int> finalizedSlot() async => fin;
  @override
  Future<DateTime?> blockTime(int slot) async => slot == fin ? finTime : null;
  @override
  Future<List<({String sig, int slot})>> signatures(String address, {required int minSlot}) async => [
    for (final s in sigs[address] ?? const <({String sig, int slot})>[])
      if (s.slot >= minSlot) s,
  ];
  @override
  Future<Map<String, dynamic>?> transaction(String sig) async => txs[sig];
  @override
  Future<bool> tokenAccountReady(String owner, String mint) async => ready.contains('$owner|$mint');
}

void main() {
  group('base58', () {
    test('known keys round-trip; non-canonical or wrong-length strings are refused', () {
      expect(base58Decode('11111111111111111111111111111111'), List.filled(32, 0)); // System Program
      expect(base58Decode(usdc)!.length, 32);
      expect(base58Encode(base58Decode(usdc)!), usdc);
      expect(isSolAddress(usdc), isTrue);
      expect(isSolAddress('0${usdc.substring(1)}'), isFalse); // '0' is not base58
      expect(isSolAddress(base58Encode(List.filled(31, 5))), isFalse);
      expect(isSolAddress('1$usdc'), isFalse); // leading zero byte: 33 bytes
      expect(isSolAddress(newReference()), isTrue);
      expect(newReference(), isNot(newReference()));
    });
  });

  group('parseSolTx', () {
    test('credit = what the shop\'s accounts of the mint gained; the fee transfer is not the shop\'s', () {
      final p = parseSolTx(
        txJson(slot: 5, at: t0, shopGets: BigInt.from(5000000), keys: [ref]),
        shop: shop,
        mint: usdc,
      );
      expect((p.slot, p.at, p.credit, p.keys.contains(ref)), (5, t0, BigInt.from(5000000), true));
    });

    test('a token account created in the tx (no pre balance) still counts', () {
      final p = parseSolTx(
        txJson(slot: 5, at: t0, shopGets: BigInt.from(7), shopAtaExisted: false),
        shop: shop,
        mint: usdc,
      );
      expect(p.credit, BigInt.from(7));
    });

    test('failed tx, another mint or another owner credit nothing', () {
      expect(
        parseSolTx(
          txJson(slot: 5, at: t0, shopGets: BigInt.one, err: {'x': 1}),
          shop: shop,
          mint: usdc,
        ).credit,
        BigInt.zero,
      );
      expect(
        parseSolTx(
          txJson(slot: 5, at: t0, shopGets: BigInt.one, mint: usdt),
          shop: shop,
          mint: usdc,
        ).credit,
        BigInt.zero,
      );
      expect(
        parseSolTx(
          txJson(slot: 5, at: t0, shopGets: BigInt.one, to: other),
          shop: shop,
          mint: usdc,
        ).credit,
        BigInt.zero,
      );
    });

    test('garbage is a StableError', () {
      expect(() => parseSolTx({'slot': 1}, shop: shop, mint: usdc), throwsA(isA<StableError>()));
    });
  });

  group('nodes', () {
    late FakeSol a, b;
    setUp(() {
      a = FakeSol();
      b = FakeSol();
    });

    test('verifySolOnAll: null until every node has it; disagreement is an error, never a credit', () async {
      final tx = txJson(slot: 900, at: t0, shopGets: BigInt.from(10), keys: [ref]);
      a.txs['s'] = tx;
      expect(await verifySolOnAll([a, b], sig: 's', shop: shop, mint: usdc), isNull);
      b.txs['s'] = txJson(slot: 900, at: t0, shopGets: BigInt.from(11), keys: [ref]);
      await expectLater(verifySolOnAll([a, b], sig: 's', shop: shop, mint: usdc), throwsA(isA<StableError>()));
      b.txs['s'] = txJson(slot: 900, at: t0, shopGets: BigInt.from(10), keys: [ref, other]);
      await expectLater(verifySolOnAll([a, b], sig: 's', shop: shop, mint: usdc), throwsA(isA<StableError>()));
      b.txs['s'] = txJson(slot: 900, at: t0, shopGets: BigInt.from(10), keys: [ref2]); // same count, other key
      await expectLater(verifySolOnAll([a, b], sig: 's', shop: shop, mint: usdc), throwsA(isA<StableError>()));
      b.txs['s'] = tx;
      expect((await verifySolOnAll([a, b], sig: 's', shop: shop, mint: usdc))!.credit, BigInt.from(10));
    });

    test('startSlotOnAll: mainnet only, nodes in sync, lowest + 1', () async {
      a.fin = 1000;
      b.fin = 1100;
      expect(await startSlotOnAll([a, b]), 1001);
      b.fin = 1000 + maxSlotSkew + 1;
      await expectLater(startSlotOnAll([a, b]), throwsA(isA<StableError>()));
      b.fin = 1000;
      b.genesis = 'devnet';
      await expectLater(startSlotOnAll([a, b]), throwsA(isA<StableError>()));
    });

    test('finalizedOnAllSol: the lowest slot, only when every node gives it the same time', () async {
      b.fin = 1200;
      expect(await finalizedOnAllSol([a, b]), isNull); // b has no time for slot 1000 in the fake
      b.fin = 1000;
      expect(await finalizedOnAllSol([a, b]), (1000, t0));
      b.finTime = t0.add(const Duration(seconds: 1));
      expect(await finalizedOnAllSol([a, b]), isNull);
    });
  });

  test('solBelongs: an unreferenced transfer is only ever claimed by a PENDING exchange charge', () {
    final c = StableCharge(
      paymentId: 1,
      chargeId: chargeId,
      token: 'USDC',
      tokenContract: usdc,
      payAddress: ref,
      units: '1',
      feeUnits: '0',
      totalUnits: '1',
      creditedUnits: '0',
      rateE6: 5000000,
      expiresAt: t0,
      startBlock: 1,
      network: 'solana',
      shop: shop,
      exchangeSlot: 10,
    );
    final p = parseSolTx(
      txJson(slot: 20, at: t0, shopGets: BigInt.one),
      shop: shop,
      mint: usdc,
    );
    expect(solBelongs(p, c, {ref2}, pending: true), isTrue);
    expect(solBelongs(p, c, {ref2}, pending: false), isFalse);
    final named = parseSolTx(
      txJson(slot: 20, at: t0, shopGets: BigInt.one, keys: [ref]),
      shop: shop,
      mint: usdc,
    );
    expect(solBelongs(named, c, {ref}, pending: false), isTrue); // its own reference: always (late notices)
  });

  test('only a definite relay "no" refuses a claim; every other error is retried', () {
    expect(solClaimFor(StatusCode.invalidArgument), SolClaim.refused);
    expect(solClaimFor(StatusCode.alreadyExists), SolClaim.refused);
    for (final code in [
      StatusCode.unavailable,
      StatusCode.unauthenticated,
      StatusCode.permissionDenied,
      StatusCode.internal,
      StatusCode.cancelled,
      StatusCode.resourceExhausted,
      StatusCode.notFound,
      StatusCode.failedPrecondition,
      StatusCode.deadlineExceeded,
      StatusCode.unknown,
    ]) {
      expect(solClaimFor(code), SolClaim.retry, reason: 'code $code');
    }
  });

  group('checkSolCharge', () {
    final now = DateTime.now();
    CreateChargeResponse good() => CreateChargeResponse(
      chargeId: chargeId,
      network: 'solana',
      tokenContract: usdc,
      payAddress: ref,
      units: '1000000',
      feeUnits: '20000',
      totalUnits: '1020000',
      expiresAt: now.add(const Duration(minutes: 30)).toUtc().toIso8601String(),
      payUrl: 'https://relay.ibirapay.com:7443/sol/tx/$chargeId',
    );
    SolCharge check(CreateChargeResponse r) => checkSolCharge(
      r,
      chargeId: chargeId,
      coin: 'USDC',
      reference: ref,
      units: BigInt.from(1000000),
      maxFee: BigInt.from(200000),
      now: now,
      relayUrl: 'https://relay.ibirapay.com:7443',
    );

    test('a faithful answer passes', () {
      final c = check(good());
      expect((c.fee, c.payUrl), (BigInt.from(20000), good().payUrl));
    });

    test('anything the till did not choose, or out of bounds, is refused', () {
      final bad = <CreateChargeResponse Function(CreateChargeResponse)>[
        (r) => r..network = 'polygon',
        (r) => r..chargeId = charge2,
        (r) => r..tokenContract = usdt,
        (r) => r..payAddress = ref2,
        (r) => r..units = '999999',
        (r) => r..totalUnits = '1020001',
        (r) => r
          ..feeUnits = '200001'
          ..totalUnits = '1200001',
        (r) => r..feeUnits = '-1',
        (r) => r..expiresAt = now.subtract(const Duration(seconds: 1)).toUtc().toIso8601String(),
        (r) => r..expiresAt = now.add(const Duration(hours: 2)).toUtc().toIso8601String(),
        (r) => r..payUrl = 'http://relay.ibirapay.com/sol/tx/$chargeId',
        (r) => r..payUrl = 'https://relay.ibirapay.com/sol/tx/$charge2',
        (r) => r..payUrl = 'https://relay.ibirapay.com/sol/tx/$chargeId?x=1',
        (r) => r..payUrl = 'https://a@relay.ibirapay.com/sol/tx/$chargeId',
        (r) => r..payUrl = 'https://evil.tld/sol/tx/$chargeId',
        (r) => r..payUrl = 'https://relay.ibirapay.com.evil.tld/sol/tx/$chargeId',
        (r) => r..payUrl = 'https://relay.ibirapay.com:9999/sol/tx/$chargeId',
        (r) => r..payUrl = 'https://relay.ibirapay.com/sol/tx/$chargeId',
        (r) => r..payUrl = 'https://relay.ibirapay.com:abc/sol/tx/$chargeId',
      ];
      for (final (i, mutate) in bad.indexed) {
        expect(() => check(mutate(good())), throwsA(isA<StableError>()), reason: 'case $i');
      }
    });

    test('the same origin written without its default port still passes', () {
      // https://host and https://host:443 are ONE origin: the pin compares effective ports, not text.
      final r = good()..payUrl = 'https://relay.ibirapay.com/sol/tx/$chargeId';
      final c = checkSolCharge(
        r,
        chargeId: chargeId,
        coin: 'USDC',
        reference: ref,
        units: BigInt.from(1000000),
        maxFee: BigInt.from(200000),
        now: now,
        relayUrl: 'https://relay.ibirapay.com:443',
      );
      expect(c.payUrl, r.payUrl);
    });

    test('a pay URL from another host than the till\'s own relay is refused', () {
      // H-2 (firetest 2026-11-06): a MITM without pinning could hand the customer a QR for https://evil.tld/...
      // the QR must point at the relay this till itself was configured with, never at some other server.
      expect(
        () => checkSolCharge(
          good(),
          chargeId: chargeId,
          coin: 'USDC',
          reference: ref,
          units: BigInt.from(1000000),
          maxFee: BigInt.from(200000),
          now: now,
          relayUrl: 'https://relay.sua-loja.test.br:7443',
        ),
        throwsA(isA<StableError>()),
      );
    });
  });

  group('feed', () {
    late AppDb db;
    late FakeSol a, b;
    late SolanaFeed feed;
    late List<String> claims;
    late List<String> ended;
    setUp(() async {
      db = AppDb(NativeDatabase.memory());
      await openTestShift(db);
      a = FakeSol()..ready.add('$shop|$usdc');
      b = FakeSol()..ready.add('$shop|$usdc');
      claims = [];
      ended = [];
      feed = SolanaFeed(
        db,
        [a, b],
        onError: (_) {},
        claim: (charge, sig, instruction) async {
          claims.add('$charge/$sig');
          return honest(a, sig, instruction);
        },
        endExchange: (id) async => ended.add(id),
      );
    });
    tearDown(() => db.close());

    // R$ 5,00 at R$ 5,00/USDC: 1.000000 USDC to the shop (the 0.02 fee is outside the shop's ledger)
    Future<int> charge({
      String id = chargeId,
      String reference = '',
      String mint = '',
      Duration expiresIn = const Duration(minutes: 30),
      int startSlot = 500,
    }) async {
      final p = await db.saveProduct(ProductsCompanion.insert(code: id, name: 'P', priceCents: 500));
      final sale = await db.openSale([CartLine(product: p, qtyMilli: 1000, totalCents: 500)]);
      return db.addStablePayment(
        PaymentsCompanion.insert(
          saleId: sale,
          rail: 'stable',
          amountCents: 500,
          status: const Value('pending'),
          ref: Value('fwd:$id'),
        ),
        StableChargesCompanion.insert(
          chargeId: id,
          token: mint == usdt ? 'USDT' : 'USDC',
          tokenContract: mint.isEmpty ? usdc : mint,
          payAddress: reference.isEmpty ? ref : reference,
          units: '1000000',
          feeUnits: '0',
          totalUnits: '1000000',
          rateE6: 5000000,
          expiresAt: DateTime.now().add(expiresIn),
          startBlock: startSlot,
          network: const Value('solana'),
          shop: Value(shop),
        ),
      );
    }

    Future<Payment> row(int id) => (db.select(db.payments)..where((p) => p.id.equals(id))).getSingle();
    void both(String sig, Map<String, dynamic> tx, List<String> on) {
      a.add(sig, tx, on);
      b.add(sig, tx, on);
    }

    final now = DateTime.now().toUtc();

    test('a wallet payment naming the reference settles once both nodes have it final', () async {
      final id = await charge();
      final tx = txJson(slot: 900, at: now, shopGets: BigInt.from(1000000), keys: [ref]);
      a.add('s1', tx, [ref, shopAta]);
      await feed.poll();
      expect((await row(id)).status, 'pending'); // b has not finalized it
      b.add('s1', tx, [ref, shopAta]);
      await feed.poll();
      final p = await row(id);
      expect((p.status, p.amountCents, p.extId), ('settled', 500, 'fwd:$chargeId'));
      await feed.poll(); // idempotent: credited once
      expect((await db.select(db.stableTransfers).get()).length, 1);
    });

    test('wallet mode ignores an unreferenced transfer to the shop', () async {
      final id = await charge();
      both('s1', txJson(slot: 900, at: now, shopGets: BigInt.from(1000000)), [shopAta]);
      await feed.poll();
      expect((await row(id)).status, 'pending');
      expect(await db.select(db.stableTransfers).get(), isEmpty);
    });

    test('a referenced transfer older than the start slot is refused with a note', () async {
      final id = await charge(startSlot: 500);
      both('s1', txJson(slot: 400, at: now, shopGets: BigInt.from(1000000), keys: [ref]), [ref]);
      // the fake lists only slots >= minSlot, as the node does: put it in by hand to test the ledger's own fence
      a.sigs[ref] = [(sig: 's1', slot: 600)];
      b.sigs[ref] = [(sig: 's1', slot: 600)];
      await feed.poll();
      expect((await row(id)).status, 'pending');
      expect((await db.stableChargeOf(id))!.note, contains('anterior'));
    });

    test('a referenced payment mined after the expiry is a late notice, never the sale', () async {
      final id = await charge(expiresIn: const Duration(minutes: 1));
      both(
        's1',
        txJson(slot: 900, at: now.add(const Duration(minutes: 5)), shopGets: BigInt.from(1000000), keys: [ref]),
        [ref],
      );
      await feed.poll();
      expect((await row(id)).status, 'pending');
      expect((await db.latePayments()).single.amountCents, 500);
    });

    test(
      'exchange mode: an unreferenced deposit in the window is only OFFERED; it counts once the operator confirms',
      () async {
        final id = await charge();
        expect(await db.setSolanaExchange(id, 800), isTrue);
        both('early', txJson(slot: 799, at: now, shopGets: BigInt.from(1000000)), [shopAta]); // before the switch
        both('other', txJson(slot: 850, at: now, shopGets: BigInt.from(1000000), keys: [ref2]), [shopAta]);
        await charge(id: charge2, reference: ref2, mint: usdt); // ref2 is another charge of this till
        both('ex', txJson(slot: 900, at: now, shopGets: BigInt.from(600000)), [shopAta]);
        both('ex2', txJson(slot: 901, at: now, shopGets: BigInt.from(400000)), [shopAta]);
        await feed.poll();
        await feed.poll();
        expect({for (final o in await db.watchSolOffers(id).first) o.signature}, {'ex', 'ex2'});
        expect(claims, isEmpty);
        expect(await db.select(db.stableTransfers).get(), isEmpty);
        await db.decideSolOffer('ex', chargeId, confirmed: true);
        await feed.poll();
        expect(claims, ['$chargeId/ex']);
        expect((await row(id)).status, 'pending'); // 0.6 of 1.0
        await db.decideSolOffer('ex2', chargeId, confirmed: true);
        await feed.poll();
        expect((await row(id)).status, 'settled');
        expect(await db.watchSolOffers(id).first, isEmpty);
      },
    );

    test('exchange mode: an offer holds the close gate; a rejected one is never counted and frees it', () async {
      final id = await charge(expiresIn: const Duration(minutes: -10));
      await db.setSolanaExchange(id, 800);
      final c = (await db.stableChargeOf(id))!;
      a.finTime = b.finTime = c.expiresAt.add(const Duration(minutes: 1));
      both(
        'ex',
        txJson(slot: 900, at: c.expiresAt.subtract(const Duration(minutes: 5)), shopGets: BigInt.from(1000000)),
        [shopAta],
      );
      expect(await feed.ready(c), isFalse); // offered
      expect(await feed.ready(c), isFalse); // still undecided
      await db.decideSolOffer('ex', chargeId, confirmed: false);
      await db.decideSolOffer('ex', chargeId, confirmed: true); // a decision is final
      expect(await feed.ready(c), isTrue);
      expect(claims, isEmpty);
      await db.closeExpiredStable(DateTime.now(), ready: feed.ready);
      expect((await row(id)).status, 'expired');
    });

    test(
      'a second deposit offered before the first settled the sale is not lost: confirmed later, it is change',
      () async {
        final id = await charge();
        await db.setSolanaExchange(id, 800);
        both('ex', txJson(slot: 900, at: now, shopGets: BigInt.from(1000000)), [shopAta]);
        both('ex2', txJson(slot: 901, at: now, shopGets: BigInt.from(1000000)), [shopAta]);
        await feed.poll();
        await db.decideSolOffer('ex', chargeId, confirmed: true);
        await feed.poll();
        expect((await row(id)).status, 'settled');
        expect([for (final o in await db.watchOpenOffers().first) o.signature], ['ex2']); // still shown
        expect((await db.openSolanaCharges()).map((c) => c.chargeId), contains(chargeId));
        await db.decideSolOffer('ex2', chargeId, confirmed: true);
        await feed.poll();
        expect(claims, ['$chargeId/ex', '$chargeId/ex2']);
        expect((await db.latePayments()).single.amountCents, 500); // money after the sale closed: a late notice
        expect(await db.openOfferSignatures(chargeId), isEmpty);
      },
    );

    test('a charge closed over a day ago is still polled while it has an undecided deposit', () async {
      final id = await charge(expiresIn: const Duration(hours: -25));
      await db.closeStable(id);
      expect(await db.openSolanaCharges(), isEmpty);
      await db.offerSolana('ex', chargeId, BigInt.one, now);
      expect((await db.openSolanaCharges()).single.chargeId, chargeId);
      await db.decideSolOffer('ex', chargeId, confirmed: false);
      expect(await db.openSolanaCharges(), isEmpty);
    });

    test('exchange mode watches the derived token account, even before it exists', () async {
      final id = await charge();
      await db.setSolanaExchange(id, 800);
      a.ready.clear();
      b.ready.clear();
      both('ex', txJson(slot: 900, at: now, shopGets: BigInt.from(1000000)), [ataAddress(shop, usdc)]);
      await feed.poll();
      expect((await db.watchSolOffers(id).first).single.signature, 'ex');
    });

    test('a wallet payment (it names the reference) is never an offer', () async {
      final id = await charge();
      await db.setSolanaExchange(id, 800);
      both('w', txJson(slot: 900, at: now, shopGets: BigInt.from(1000000), keys: [ref]), [ref, shopAta]);
      await feed.poll();
      expect(await db.select(db.solOffers).get(), isEmpty);
      expect((await row(id)).status, 'settled');
    });

    test('exchange mode: a transfer after the expiry or to a closed charge is not claimed', () async {
      final id = await charge(expiresIn: const Duration(minutes: 1));
      await db.setSolanaExchange(id, 800);
      both('late', txJson(slot: 900, at: now.add(const Duration(minutes: 5)), shopGets: BigInt.from(1000000)), [
        shopAta,
      ]);
      await feed.poll();
      expect(await db.select(db.stableTransfers).get(), isEmpty);
      expect(await db.select(db.solOffers).get(), isEmpty); // not even offered: mined after the expiry
      await db.closeStable(id); // nothing received: expired
      both('after', txJson(slot: 950, at: now, shopGets: BigInt.from(1000000)), [shopAta]);
      await feed.poll();
      expect(await db.select(db.stableTransfers).get(), isEmpty);
      expect(await db.select(db.solOffers).get(), isEmpty); // a closed charge takes no offers
    });

    test('the relay lease is given back once an exchange charge stops taking payments, once', () async {
      final open = await charge();
      final done = await charge(id: charge2, reference: ref2, mint: usdt);
      await db.setSolanaExchange(open, 800);
      await db.setSolanaExchange(done, 800);
      await feed.poll();
      expect(ended, isEmpty); // both still pending and in time
      await db.closeStable(done); // nothing received: expired
      await feed.poll();
      await feed.poll();
      expect(ended, [charge2]);
      await db.requestCloseStable(open, DateTime.now()); // "Encerrar": expiry moved to now
      expect(
        (await row(open)).status,
        'pending',
      ); // an exchange charge is not released: its deposits are found only while pending
      await feed.poll();
      expect(ended, [charge2, chargeId]);
    });

    test('one pending exchange charge per coin', () async {
      final first = await charge();
      final second = await charge(id: charge2, reference: ref2);
      expect(await db.setSolanaExchange(first, 800), isTrue);
      expect(await db.setSolanaExchange(second, 801), isFalse);
      await db.closeStable(first);
      expect(await db.setSolanaExchange(second, 802), isTrue);
      expect((await db.stableChargeOf(second))!.exchangeSlot, 802);
    });

    test('another coin may have its own exchange charge', () async {
      final first = await charge();
      final second = await charge(id: charge2, reference: ref2, mint: usdt);
      expect(await db.setSolanaExchange(first, 800), isTrue);
      expect(await db.setSolanaExchange(second, 801), isTrue);
    });

    test('close gate: only past the expiry on an agreed finalized slot with every signature resolved', () async {
      final id = await charge(expiresIn: const Duration(minutes: -10));
      final c = (await db.stableChargeOf(id))!;
      a.finTime = b.finTime = c.expiresAt.subtract(const Duration(seconds: 1));
      expect(await feed.ready(c), isFalse);
      a.finTime = b.finTime = c.expiresAt.add(const Duration(seconds: 1));
      a.add(
        's1',
        txJson(slot: 900, at: now.subtract(const Duration(minutes: 20)), shopGets: BigInt.from(400000), keys: [ref]),
        [ref],
      );
      expect(await feed.ready(c), isFalse); // b does not have s1 final yet
      b.add('s1', a.txs['s1']!, [ref]);
      expect(await feed.ready(c), isTrue);
      await db.closeExpiredStable(DateTime.now(), ready: feed.ready);
      final p = await row(id);
      expect((p.status, p.amountCents), ('settled', 200)); // partial: what reached the shop, no fee taken from it
    });

    test('close gate: wrong chain never closes; nothing received expires', () async {
      final id = await charge(expiresIn: const Duration(minutes: -10));
      final c = (await db.stableChargeOf(id))!;
      a.finTime = b.finTime = c.expiresAt.add(const Duration(minutes: 1));
      b.genesis = 'devnet';
      expect(await feed.ready(c), isFalse);
      b.genesis = solanaGenesis;
      await db.closeExpiredStable(DateTime.now(), ready: feed.ready);
      expect((await row(id)).status, 'expired');
    });

    test(
      'a payment is claimed at the relay once, before it is credited; ignored transfers are never claimed',
      () async {
        final id = await charge();
        both('other', txJson(slot: 850, at: now, shopGets: BigInt.from(1000000)), [shopAta]); // not this charge's
        both('s1', txJson(slot: 900, at: now, shopGets: BigInt.from(1000000), keys: [ref]), [ref, shopAta]);
        await feed.poll();
        await feed.poll();
        expect(claims, ['$chargeId/s1']);
        expect((await row(id)).status, 'settled');
      },
    );

    test('relay not answering: nothing credited and the close gate holds until it claims', () async {
      var answer = SolClaim.retry;
      final f = SolanaFeed(
        db,
        [a, b],
        onError: (_) {},
        claim: (_, sig, instruction) async =>
            answer == SolClaim.claimed ? honest(a, sig, instruction) : SolClaimAnswer(answer),
        endExchange: (_) async {},
      );
      final id = await charge(expiresIn: const Duration(minutes: -10));
      final c = (await db.stableChargeOf(id))!;
      a.finTime = b.finTime = c.expiresAt.add(const Duration(minutes: 1));
      both(
        's1',
        txJson(
          slot: 900,
          at: c.expiresAt.subtract(const Duration(minutes: 5)),
          shopGets: BigInt.from(1000000),
          keys: [ref],
        ),
        [ref],
      );
      await f.poll();
      expect(await db.select(db.stableTransfers).get(), isEmpty);
      expect(await f.ready(c), isFalse);
      answer = SolClaim.claimed;
      expect(await f.ready(c), isTrue);
      expect((await row(id)).status, 'settled');
    });

    test('a refused claim is never credited, noted, and not asked again', () async {
      var calls = 0;
      final f = SolanaFeed(
        db,
        [a, b],
        onError: (_) {},
        claim: (_, _, _) async {
          calls++;
          return const SolClaimAnswer(SolClaim.refused);
        },
        endExchange: (_) async {},
      );
      final id = await charge();
      both('s1', txJson(slot: 900, at: now, shopGets: BigInt.from(1000000), keys: [ref]), [ref]);
      await f.poll();
      await f.poll();
      expect(calls, 1);
      expect(await db.select(db.stableTransfers).get(), isEmpty);
      expect((await row(id)).status, 'pending');
      expect((await db.stableChargeOf(id))!.note, contains('recusada'));
    });

    test(
      'a relay that names another transfer or amount than the till\'s nodes show credits nothing and is noted',
      () async {
        final lies = <String, SolClaimAnswer>{
          'an instruction the transaction does not have': SolClaimAnswer(
            SolClaim.claimed,
            instruction: '7',
            units: BigInt.from(1000000),
          ),
          'more than the transfer paid': SolClaimAnswer(
            SolClaim.claimed,
            instruction: '0',
            units: BigInt.from(1000001),
          ),
          'less than the transfer paid': SolClaimAnswer(SolClaim.claimed, instruction: '0', units: BigInt.from(999999)),
          'nothing': SolClaimAnswer(SolClaim.claimed, instruction: '0', units: BigInt.zero),
          'no amount': const SolClaimAnswer(SolClaim.claimed, instruction: '0'),
        };
        for (final MapEntry(:key, :value) in lies.entries) {
          final f = SolanaFeed(db, [a, b], onError: (_) {}, claim: (_, _, _) async => value, endExchange: (_) async {});
          final id = await charge(id: '0193f3b4-7c2a-7d1e-9b5f-0a1b2c3d${lies.keys.toList().indexOf(key)}000');
          both('lie', txJson(slot: 900, at: now, shopGets: BigInt.from(1000000), keys: [ref]), [ref]);
          await f.poll();
          expect(await db.select(db.stableTransfers).get(), isEmpty, reason: key);
          expect((await row(id)).status, 'pending', reason: key);
          expect((await db.stableChargeOf(id))!.note, contains('não confirmam'), reason: key);
          // the next case starts clean
          await db.delete(db.stableTransfers).go();
          a.sigs.clear();
          b.sigs.clear();
          await (db.update(db.stableCharges)).write(const StableChargesCompanion(payAddress: Value('closed')));
        }
      },
    );

    group('the claimed transfer must be what the till\'s own nodes show', () {
      /// A transaction the shop was credited by (balances), with its one instruction rewritten by [change].
      Map<String, dynamic> rewritten(
        void Function(Map<String, dynamic> ix, List<String> keys) change, {
        int paid = 1000000,
      }) {
        final tx = txJson(slot: 900, at: now, shopGets: BigInt.from(paid), keys: [ref]);
        final msg = (tx['transaction'] as Map)['message'] as Map;
        final ix = (msg['instructions'] as List).first as Map<String, dynamic>;
        change(ix, (msg['accountKeys'] as List).cast<String>());
        return tx;
      }

      Future<void> expectNothing(Map<String, dynamic> tx, {SolClaimAnswer? answer, Map<String, dynamic>? onB}) async {
        final f = SolanaFeed(
          db,
          [a, b],
          onError: (_) {},
          claim: (_, _, _) async => answer ?? SolClaimAnswer(SolClaim.claimed, instruction: '0', units: amountOf(tx)),
          endExchange: (_) async {},
        );
        final id = await charge();
        a.add('s1', tx, [ref]);
        b.add('s1', onB ?? tx, [ref]);
        await f.poll();
        expect(await db.select(db.stableTransfers).get(), isEmpty);
        expect((await row(id)).status, 'pending');
      }

      test('a transfer the balances do not back (more than the shop was credited) is not credited', () async {
        await expectNothing(
          rewritten((ix, keys) => ix['data'] = transferIx(keys, 1, 2, BigInt.from(1000000))['data'], paid: 600000),
        );
      });

      test('a transfer that pays some other token account than the shop\'s is not credited', () async {
        await expectNothing(rewritten((ix, keys) => ix['accounts'] = [1, 3, 0])); // the fee account, not the shop's
      });

      test('a TransferChecked of another mint is not credited', () async {
        await expectNothing(
          rewritten((ix, keys) {
            keys.add(usdt);
            ix['accounts'] = [1, keys.length - 1, 2, 0]; // source, mint, destination, authority
            ix['data'] = base58Encode([12, 64, 66, 15, 0, 0, 0, 0, 0, 6]); // TransferChecked, 1000000, 6 decimals
          }),
          answer: SolClaimAnswer(SolClaim.claimed, instruction: '0', units: BigInt.from(1000000)),
        );
      });

      test('a transfer from an account to itself moves nothing and is not credited', () async {
        await expectNothing(rewritten((ix, keys) => ix['accounts'] = [2, 2, 0]));
      });

      test('nodes that disagree about the transfer are a transient error, never a credit', () async {
        final one = rewritten((_, _) {});
        final other = rewritten((ix, keys) => ix['accounts'] = [1, 3, 0]);
        await expectNothing(one, onB: other);
      });
    });

    test('one transaction paying two charges of this till credits each with ITS transfer, once', () async {
      final f = SolanaFeed(
        db,
        [a, b],
        onError: (_) {},
        claim: (charge, sig, instruction) async => instruction == (charge == chargeId ? '0' : '1')
            ? honest(a, sig, instruction)
            : const SolClaimAnswer(
                SolClaim.refused,
              ), // the relay settles each transfer only for the charge that names it
        endExchange: (_) async {},
      );
      await charge(id: chargeId, reference: ref);
      await charge(id: charge2, reference: ref2);
      final tx = txJson(slot: 900, at: now, shopGets: BigInt.from(1000000), keys: [ref, ref2]);
      final msg = (tx['transaction'] as Map)['message'] as Map;
      final keys = (msg['accountKeys'] as List).cast<String>();
      msg['instructions'] = [
        transferIx(keys, 1, 2, BigInt.from(600000), [keys.indexOf(ref)]),
        transferIx(keys, 1, 2, BigInt.from(400000), [keys.indexOf(ref2)]),
      ];
      both('s1', tx, [ref, ref2]);
      await f.poll();
      await f.poll();
      final credited = {for (final t in await db.select(db.stableTransfers).get()) t.txLog: (t.chargeId, t.units)};
      expect(credited, {'sol:s1:0': (chargeId, '600000'), 'sol:s1:1': (charge2, '400000')});
    });

    test(
      'one charge split over two transfers of one transaction is credited both, each claimed by name, once',
      () async {
        final asked = <String>[];
        final f = SolanaFeed(
          db,
          [a, b],
          onError: (_) {},
          claim: (charge, sig, instruction) async {
            asked.add(instruction);
            return honest(a, sig, instruction);
          },
          endExchange: (_) async {},
        );
        final id = await charge();
        final tx = txJson(slot: 900, at: now, shopGets: BigInt.from(1000000), keys: [ref]);
        final msg = (tx['transaction'] as Map)['message'] as Map;
        final keys = (msg['accountKeys'] as List).cast<String>();
        msg['instructions'] = [
          transferIx(keys, 1, 2, BigInt.from(600000), [keys.indexOf(ref)]),
          transferIx(keys, 1, 2, BigInt.from(400000), [keys.indexOf(ref)]),
          transferIx(keys, 1, 3, BigInt.from(20000), [keys.indexOf(ref)]), // the fee: not the shop's account
        ];
        both('s1', tx, [ref]);
        await f.poll();
        await f.poll();
        expect(asked, ['0', '1'], reason: 'the shop-paying transfers only, each once');
        final credited = {for (final t in await db.select(db.stableTransfers).get()) t.txLog: t.units};
        expect(credited, {'sol:s1:0': '600000', 'sol:s1:1': '400000'});
        expect((await row(id)).status, 'settled');
      },
    );

    group('which transfers the till asks the relay about', () {
      late List<String> asked;
      late SolanaFeed f;
      var answer = SolClaim.claimed;
      setUp(() {
        asked = [];
        answer = SolClaim.claimed;
        f = SolanaFeed(
          db,
          [a, b],
          onError: (_) {},
          claim: (charge, sig, instruction) async {
            asked.add(instruction);
            return answer == SolClaim.claimed ? honest(a, sig, instruction) : SolClaimAnswer(answer);
          },
          endExchange: (_) async {},
        );
      });

      /// A transaction crediting the shop 1 USDC whose instructions are [make]'s, over the usual accounts.
      Map<String, dynamic> withInstructions(List<Map<String, dynamic>> Function(List<String> keys) make) {
        final tx = txJson(slot: 900, at: now, shopGets: BigInt.from(1000000), keys: [ref, ref2]);
        final msg = (tx['transaction'] as Map)['message'] as Map;
        final keys = (msg['accountKeys'] as List).cast<String>();
        msg['instructions'] = make(keys);
        return tx;
      }

      test('only the transfers that pay the shop AND name the charge\'s reference', () async {
        await charge();
        both(
          's1',
          withInstructions(
            (k) => [
              ...(() {
                k.add(usdt); // an account for the other mint
                return const <Map<String, dynamic>>[];
              })(),
              transferIx(k, 1, 2, BigInt.from(100000), [k.indexOf(ref)]), // 0: ours
              transferIx(k, 1, 2, BigInt.from(200000)), // 1: plain, names nothing
              transferIx(k, 1, 2, BigInt.from(300000), [k.indexOf(ref2)]), // 2: another charge's reference
              transferIx(k, 1, 2, BigInt.zero, [k.indexOf(ref)]), // 3: nothing moved
              transferIx(k, 2, 2, BigInt.from(500000), [k.indexOf(ref)]), // 4: from the account to itself
              transferIx(k, 1, 3, BigInt.from(600000), [k.indexOf(ref)]), // 5: pays another account
              {
                // 6: TransferChecked of another mint
                ...transferIx(k, 1, 2, BigInt.zero),
                'accounts': [1, k.indexOf(usdt), 2, 0, k.indexOf(ref)],
                'data': base58Encode([12, 64, 66, 15, 0, 0, 0, 0, 0, 6]),
              },
            ],
          ),
          [ref],
        );
        await f.poll();
        expect(asked, ['0']);
      });

      test('a refused transfer is not asked again, while another one the relay could not answer is', () async {
        await charge();
        both(
          's1',
          withInstructions(
            (k) => [
              transferIx(k, 1, 2, BigInt.from(600000), [k.indexOf(ref)]),
              transferIx(k, 1, 2, BigInt.from(400000), [k.indexOf(ref)]),
            ],
          ),
          [ref],
        );
        final g = SolanaFeed(
          db,
          [a, b],
          onError: (_) {},
          claim: (charge, sig, instruction) async {
            asked.add(instruction);
            return instruction == '0' ? const SolClaimAnswer(SolClaim.refused) : const SolClaimAnswer(SolClaim.retry);
          },
          endExchange: (_) async {},
        );
        await g.poll();
        await g.poll();
        expect(asked, ['0', '1', '1']);
      });

      test(
        'after a restart a credited transfer is not asked about again, and a transaction with no transfer is noted',
        () async {
          final id = await charge();
          final tx = withInstructions(
            (k) => [
              transferIx(k, 1, 2, BigInt.from(1000000), [k.indexOf(ref)]),
            ],
          );
          both('s1', tx, [ref]);
          await f.poll();
          expect(asked, ['0']);
          asked.clear();
          final restarted = SolanaFeed(
            db,
            [a, b],
            onError: (_) {},
            claim: (charge, sig, instruction) async {
              asked.add(instruction);
              return honest(a, sig, instruction);
            },
            endExchange: (_) async {},
          );
          await restarted.poll();
          expect(asked, isEmpty);
          // balances say the shop was paid, but no instruction we can read shows how: nothing to claim, said in words
          final other = await charge(id: charge2, reference: ref2);
          both('s2', withInstructions((k) => []), [ref2]);
          await restarted.poll();
          expect(asked, isEmpty);
          expect((await db.stableChargeOf(other))!.note, contains('não achei'));
          expect((await row(id)).status, 'settled');
        },
      );
    });

    test('a signature credited the old way (sol:<sig>) is never credited again for any charge', () async {
      final id = await charge();
      await db.creditStable(chargeId, 'sol:s1', BigInt.from(1000000), 900, now);
      final calls = <String>[];
      final f = SolanaFeed(
        db,
        [a, b],
        onError: (_) {},
        claim: (c, sig, instruction) async {
          calls.add(sig);
          return honest(a, sig, instruction);
        },
        endExchange: (_) async {},
      );
      both('s1', txJson(slot: 900, at: now, shopGets: BigInt.from(1000000), keys: [ref]), [ref]);
      await f.poll();
      expect(calls, isEmpty);
      expect((await db.select(db.stableTransfers).get()).length, 1);
      expect((await row(id)).status, 'settled');
    });

    test('Polygon feed never sees Solana charges', () async {
      await charge();
      expect(await db.watchStableIds().first, isEmpty);
    });
  });

  test('v4 to v5 adds the Solana columns; existing charges are Polygon', () async {
    final db = AppDb(
      NativeDatabase.memory(
        setup: (raw) {
          for (final s in [
            '''CREATE TABLE "sales" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "status" TEXT NOT NULL, "total_cents" INTEGER NOT NULL, "created_at" INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)), "paid_at" INTEGER NULL, "committed_at" INTEGER NULL)''',
            '''CREATE TABLE "payments" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "sale_id" INTEGER NOT NULL REFERENCES sales (id), "rail" TEXT NOT NULL, "amount_cents" INTEGER NOT NULL, "change_cents" INTEGER NOT NULL DEFAULT 0, "ref" TEXT NULL, "created_at" INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)), "status" TEXT NOT NULL DEFAULT 'settled', "sats" INTEGER NULL, "rate_cents" INTEGER NULL, "settled_at" INTEGER NULL, "ext_id" TEXT NULL)''',
            '''CREATE TABLE "stable_charges" ("payment_id" INTEGER NOT NULL REFERENCES payments (id), "charge_id" TEXT NOT NULL UNIQUE, "token" TEXT NOT NULL, "token_contract" TEXT NOT NULL, "pay_address" TEXT NOT NULL, "units" TEXT NOT NULL, "fee_units" TEXT NOT NULL, "total_units" TEXT NOT NULL, "credited_units" TEXT NOT NULL DEFAULT '0', "rate_e6" INTEGER NOT NULL, "expires_at" INTEGER NOT NULL, "start_block" INTEGER NOT NULL, "note" TEXT NULL, PRIMARY KEY ("payment_id"))''',
            '''CREATE TABLE "stable_transfers" ("tx_log" TEXT NOT NULL, "charge_id" TEXT NOT NULL REFERENCES stable_charges (charge_id), "units" TEXT NOT NULL, "block_number" INTEGER NOT NULL, "late" INTEGER NOT NULL DEFAULT 0 CHECK ("late" IN (0, 1)), PRIMARY KEY ("tx_log"))''',
            '''CREATE TABLE "products" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "code" TEXT NOT NULL UNIQUE, "name" TEXT NOT NULL, "price_cents" INTEGER NOT NULL, "unit" TEXT NOT NULL DEFAULT 'un', "stock_milli" INTEGER NOT NULL DEFAULT 0, "cost_cents" INTEGER NULL, "active" INTEGER NOT NULL DEFAULT 1 CHECK ("active" IN (0, 1)), "created_at" INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)))''',
            '''CREATE TABLE "sale_items" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "sale_id" INTEGER NOT NULL REFERENCES sales (id), "product_id" INTEGER NOT NULL REFERENCES products (id), "name" TEXT NOT NULL, "qty_milli" INTEGER NOT NULL, "unit_price_cents" INTEGER NOT NULL, "total_cents" INTEGER NOT NULL)''',
            '''CREATE TABLE "settings" ("key" TEXT NOT NULL, "value" TEXT NOT NULL, PRIMARY KEY ("key"))''',
            'CREATE UNIQUE INDEX payments_ext_id_unique ON payments (ext_id)',
            "INSERT INTO sales (id, status, total_cents) VALUES (1, 'open', 1000)",
            "INSERT INTO payments (id, sale_id, rail, amount_cents, status) VALUES (1, 1, 'stable', 1000, 'pending')",
            '''INSERT INTO stable_charges (payment_id, charge_id, token, token_contract, pay_address, units, fee_units,
               total_units, rate_e6, expires_at, start_block) VALUES (1, 'c1', 'USDT0', '0xc2', '0xab', '1', '0', '1',
               5000000, 4102444800, 1)''',
            'PRAGMA user_version = 4',
          ]) {
            raw.execute(s);
          }
        },
      ),
    );
    final c = (await db.select(db.stableCharges).get()).single;
    expect((c.chargeId, c.network, c.shop, c.exchangeSlot), ('c1', 'polygon', null, null));
    expect(await db.watchStableIds().first, ['c1']);
    expect(await db.select(db.solOffers).get(), isEmpty); // table created by the v5 step
    await db.close();
  });
}
