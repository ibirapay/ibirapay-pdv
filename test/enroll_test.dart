import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart' hide Mac;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/enroll.dart';
import 'package:ibirapay_pdv/gen/pdv.pbgrpc.dart';
import 'package:ibirapay_pdv/identity.dart';
import 'package:ibirapay_pdv/secret_store.dart';

import 'shift_helper.dart';

// The relay's own test pins the same bytes (src/enroll.rs: the_proof_text_is_pinned, the_cross_language_vector).
const _vectorBlob =
    '50a61409b1ddd0325e9b16b700e719e9772c07000b1bd7786e907c653d20495d0606060606060606060606067ed7111797f2b16f96bdf88008071c02eb3ac8a007611581d522b4';
const _shop = '11111111-1111-4111-8111-111111111111';
const _install = '22222222-2222-4222-8222-222222222222';
const _key = '33333333-3333-4333-8333-333333333333';

List<int> _unhex(String h) => [for (var i = 0; i < h.length; i += 2) int.parse(h.substring(i, i + 2), radix: 16)];

void main() {
  late AppDb db;
  late Directory dir;
  late SecretStore store;

  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    dir = await Directory.systemTemp.createTemp('enroll');
    store = SecretStore.dir(dir);
    // the device of the relay's vector: X25519 seed 7 (the Ed25519 seed is free)
    await store.write(
      DeviceIdentity.keysName,
      '${base64Encode(List.filled(32, 9))}:${base64Encode(List.filled(32, 7))}',
    );
    await db.setSetting('sync.install_id', _install);
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  EnrollResponse answer({String scope = 'sync', List<int>? blob}) => EnrollResponse(
    shopId: _shop,
    shopLabel: 'Padaria',
    terminalLabel: 'Balcão 2',
    keyId: _key,
    scope: scope,
    sealedKey: blob ?? _unhex(_vectorBlob),
  );

  group('what both sides must agree on', () {
    test('the code is read the way a person types it', () {
      expect(normalizeActivationCode('k7m2 9qpx'), 'K7M29QPX');
      expect(normalizeActivationCode('K7M2-9QPX'), 'K7M29QPX');
      expect(normalizeActivationCode('O1IL0000'), '01110000');
      for (final bad in ['', 'K7M29QP', 'K7M29QPXX', 'K7M29QPU', 'K7M2 9QP!']) {
        expect(normalizeActivationCode(bad), isNull, reason: bad);
      }
    });

    test('the proof text is the relay\'s, byte for byte', () {
      expect(
        enrollMessage(
          code: 'K7M29QPX',
          installId: _install,
          signPublic: List.filled(32, 1),
          sealPublic: List.filled(32, 2),
          serial: 'SN-1',
          ts: 1700000000,
        ),
        'ibirapay-enroll-v1\n56b010d7d73e7c122000d28c11912ef43d825488e17a2492810e82f4f6b386f8\n'
        '22222222-2222-4222-8222-222222222222\n'
        '0101010101010101010101010101010101010101010101010101010101010101\n'
        '0202020202020202020202020202020202020202020202020202020202020202\n534e2d31\n1700000000',
      );
    });

    test('the relay\'s sealed key opens here, and only for the installation it was made for', () async {
      final dev = await DeviceIdentity.load(store);
      expect(hex(dev.sealPublic), '13be4feaeaf204c7fd3358fc9c00721881d174278128227ec674f37f7fe97b6d');
      final ctx = sealContext(_shop, _install, _key);
      expect(await openSealedKey(dev, _unhex(_vectorBlob), ctx), 'pdvk_vector');
      expect(await openSealedKey(dev, _unhex(_vectorBlob), sealContext(_shop, _install, _shop)), isNull);
      expect(await openSealedKey(dev, _unhex(_vectorBlob), sealContext(_install, _install, _key)), isNull);
      final flipped = _unhex(_vectorBlob)..[60] ^= 1;
      expect(await openSealedKey(dev, flipped, ctx), isNull);
      expect(await openSealedKey(dev, _unhex(_vectorBlob).sublist(0, 40), ctx), isNull);
      final other = await DeviceIdentity.fromSeeds(List.filled(32, 9), List.filled(32, 8));
      expect(await openSealedKey(other, _unhex(_vectorBlob), ctx), isNull, reason: 'another device');
    });
  });

  group('activating', () {
    Future<ActivationResult> run({
      String code = 'k7m2 9qpx',
      String relay = 'https://relay.example',
      required Future<EnrollResponse> Function(String, EnrollRequest) send,
    }) => activateDevice(
      db,
      store,
      relay: relay,
      typedCode: code,
      send: send,
      clock: () => DateTime.fromMillisecondsSinceEpoch(1700000000 * 1000, isUtc: true),
      serial: 'SN-1',
    );

    test('a good answer stores the key, binds the device and leaves nothing pending', () async {
      EnrollRequest? seen;
      String? url;
      final r = await run(
        send: (u, req) async {
          url = u;
          seen = req;
          // the call is made with the record already kept: a crash here is repeated with the same code
          expect((await pendingActivation(store))?['code'], 'K7M29QPX');
          return answer();
        },
      );
      expect((r.shop, r.terminal, r.scope), ('Padaria', 'Balcão 2', 'sync'));
      expect(seen!.replacing, isFalse, reason: 'a till without a key is not replacing one');
      expect(url, 'https://relay.example');
      expect((seen!.code, seen!.installId, seen!.serial, seen!.ts.toInt()), ('K7M29QPX', _install, 'SN-1', 1700000000));
      final dev = await DeviceIdentity.load(store);
      expect(hex(seen!.signPub), hex(dev.signPublic));
      expect(hex(seen!.sealPub), hex(dev.sealPublic));
      // the proof is the device's signature over the relay's text
      final text = enrollMessage(
        code: 'K7M29QPX',
        installId: _install,
        signPublic: dev.signPublic,
        sealPublic: dev.sealPublic,
        serial: 'SN-1',
        ts: 1700000000,
      );
      expect(
        await Ed25519().verify(
          utf8.encode(text),
          signature: Signature(seen!.sig, publicKey: SimplePublicKey(dev.signPublic, type: KeyPairType.ed25519)),
        ),
        isTrue,
      );
      expect(await store.read('relay.key'), 'pdvk_vector');
      expect(await db.setting('relay.url', ''), 'https://relay.example');
      expect(await db.setting('relay.key_file', ''), 'secret:relay.key');
      expect(
        (
          await db.setting('identity.state', ''),
          await db.setting('identity.registered', ''),
          await db.setting('identity.shop', ''),
        ),
        ('bound', _install, _shop),
      );
      expect(await pendingActivation(store), isNull);
      expect(await store.read('device.last_install'), _install);
    });

    test('a lost answer leaves the record, and repeating the call stores the same key', () async {
      await expectLater(
        run(send: (_, _) async => throw GrpcError.unavailable('no network')),
        throwsA(isA<ActivationError>().having((e) => e.message, 'message', contains('sem conexão'))),
      );
      final kept = await pendingActivation(store);
      expect(kept, {'relay': 'https://relay.example', 'code': 'K7M29QPX', 'install': _install});
      expect(await store.read('relay.key'), isNull);
      await run(code: kept!['code']!, relay: kept['relay']!, send: (_, _) async => answer());
      expect(await store.read('relay.key'), 'pdvk_vector');
      expect(await pendingActivation(store), isNull);
    });

    test('a refusal about the code is final: nothing kept, a sentence the owner can act on', () async {
      for (final (e, text) in [
        (GrpcError.notFound('x'), 'gere outro'),
        (GrpcError.resourceExhausted('x'), 'espere'),
        (GrpcError.failedPrecondition('x'), 'código de pareamento'),
        (GrpcError.unauthenticated('device signature time outside the allowed window'), 'relógio'),
      ]) {
        await expectLater(
          run(send: (_, _) async => throw e),
          throwsA(isA<ActivationError>().having((x) => x.message, 'message', contains(text))),
        );
      }
      expect(await store.read('relay.key'), isNull);
      expect(await db.setting('identity.state', ''), '');
      // the failed cases left nothing pending except the one that may have reached the relay (none of these)
      expect(await pendingActivation(store), isNull);
    });

    test('a bad code or relay never reaches the network', () async {
      var calls = 0;
      Future<EnrollResponse> send(String _, EnrollRequest _) async {
        calls++;
        return answer();
      }

      await expectLater(run(code: 'abc', send: send), throwsA(isA<ActivationError>()));
      await expectLater(run(relay: 'http://relay.example', send: send), throwsA(isA<ActivationError>()));
      await expectLater(run(relay: 'relay.example', send: send), throwsA(isA<ActivationError>()));
      expect(calls, 0);
      expect(await pendingActivation(store), isNull);
    });

    test('an answer this device cannot open stores nothing', () async {
      final bad = _unhex(_vectorBlob)..[50] ^= 1;
      await expectLater(run(send: (_, _) async => answer(blob: bad)), throwsA(isA<ActivationError>()));
      expect(await store.read('relay.key'), isNull);
      expect(await db.setting('relay.key_file', ''), '');
      expect(await pendingActivation(store), isNull);
    });

    group('a till that already has a key', () {
      setUp(() async {
        await store.write('relay.key', 'pdvk_working');
        await db.setSetting('relay.url', 'https://relay.example');
        await db.setSetting('relay.key_file', 'secret:relay.key');
        await db.setSetting('identity.shop', _shop);
      });

      test('says it is replacing, and takes the new key of its own shop', () async {
        EnrollRequest? seen;
        final r = await run(
          send: (_, req) async {
            seen = req;
            return answer(scope: 'full');
          },
        );
        expect(seen!.replacing, isTrue);
        expect((r.scope, await store.read('relay.key')), ('full', 'pdvk_vector'));
      });

      test('the relay is the same ORIGIN (host, port, scheme) or the code is not even sent', () async {
        var called = false;
        for (final other in ['https://elsewhere.example', 'https://relay.example:8443']) {
          await expectLater(
            run(
              relay: other,
              send: (_, _) async {
                called = true;
                return answer();
              },
            ),
            throwsA(isA<ActivationError>().having((e) => e.message, 'message', contains('outro relay'))),
          );
        }
        expect(called, isFalse);
        expect(await store.read('relay.key'), 'pdvk_working');
      });

      test('a code of ANOTHER shop changes nothing', () async {
        // this till belongs to another shop than the one whose code arrives
        const mine = '99999999-9999-4999-8999-999999999999';
        await db.setSetting('identity.shop', mine);
        await expectLater(
          run(send: (_, _) async => answer(scope: 'full')),
          throwsA(isA<ActivationError>().having((e) => e.message, 'message', contains('outra loja'))),
        );
        expect(await store.read('relay.key'), 'pdvk_working');
        expect(await db.setting('identity.shop', ''), mine);
        expect(await pendingActivation(store), isNull);
      });

      test('not while a USDT/USDC charge can still be paid with the current key', () async {
        await openTestShift(db);
        final p = await db.saveProduct(ProductsCompanion.insert(code: '1', name: 'Café', priceCents: 1000));
        final sale = await db.openSale([CartLine(product: p, qtyMilli: 1000, totalCents: 1000)]);
        await db.addStablePayment(
          PaymentsCompanion.insert(
            saleId: sale,
            rail: 'stable',
            amountCents: 1000,
            status: const Value('pending'),
            ref: const Value('fwd:c1'),
          ),
          StableChargesCompanion.insert(
            chargeId: 'c1',
            token: 'USDT0',
            tokenContract: '0xc2132D05D31c914a87C6611C10748AEb04B58e8F',
            payAddress: '0x1111111111111111111111111111111111111111',
            units: '2000000',
            feeUnits: '20000',
            totalUnits: '2020000',
            rateE6: 5000000,
            expiresAt: DateTime.now().add(const Duration(minutes: 30)),
            startBlock: 50,
          ),
        );
        var called = false;
        await expectLater(
          run(
            send: (_, _) async {
              called = true;
              return answer(scope: 'full');
            },
          ),
          throwsA(isA<ActivationError>().having((e) => e.message, 'message', contains('cobrança'))),
        );
        expect(called, isFalse);
        expect(await store.read('relay.key'), 'pdvk_working');
      });

      test('the relay\'s "wrong kind of code" is said in words', () async {
        await expectLater(
          run(send: (_, _) async => throw GrpcError.failedPrecondition('activation_kind_mismatch')),
          throwsA(isA<ActivationError>().having((e) => e.message, 'message', contains('Trocar chave'))),
        );
      });
    });
  });

  test('the Ajustes screen is not the only way in: damaged keys are never replaced', () async {
    await store.write(DeviceIdentity.keysName, 'garbage');
    await expectLater(
      activateDevice(
        db,
        store,
        relay: 'https://relay.example',
        typedCode: 'K7M29QPX',
        send: (_, _) async => EnrollResponse(),
      ),
      throwsA(isA<ActivationError>().having((e) => e.message, 'message', contains('danificadas'))),
    );
    expect(await store.read(DeviceIdentity.keysName), 'garbage');
  });
}
