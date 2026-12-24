import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/secret_store.dart';
import 'package:ibirapay_pdv/settings_logic.dart';
import 'package:ibirapay_pdv/solana.dart' show ataAddress, systemProgram;
import 'package:ibirapay_pdv/stablecoin.dart' show StableError, isChecksumAddress;
import 'package:ibirapay_pdv/stable_feed.dart' show openStable;
import 'package:ibirapay_pdv/wallet.dart' show sparkEntropyCredential;

import 'shift_helper.dart';
import 'ln_test_support.dart';

// EIP-55 example address (checksummed), and a base58 key on the ed25519 curve (the USDC mint) standing in for a
// fresh shop wallet: the fake RPC below says no account exists there.
const evm = '0x52908400098527886E0F7030069857D2E4169EE7';
const sol = 'EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v';

Future<({String owner, bool executable})?> freshWallet(String _) async => null;
const relay = 'https://relay.example.com:8443';
const key = 'pdvk_test_key_123';
const lndCert = '-----BEGIN CERTIFICATE-----\nAAAA\n-----END CERTIFICATE-----';

void main() {
  late AppDb db;
  late Directory tmp;
  late SecretStore store;

  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    await openTestShift(db);
    tmp = Directory.systemTemp.createTempSync('pdv_settings');
    store = SecretStore.dir(tmp);
  });

  tearDown(() async {
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  group('secrets never pass as addresses', () {
    test('a 12-word seed, a 24-word seed and a 64-hex key are refused', () {
      expect(looksLikeSecret(List.filled(12, 'abandon').join(' ')), isTrue);
      expect(looksLikeSecret(List.filled(24, 'abandon').join(' ')), isTrue);
      expect(looksLikeSecret('0x${'ab' * 32}'), isTrue);
    });

    test('public addresses are not mistaken for secrets', () {
      expect(looksLikeSecret(evm), isFalse);
      expect(looksLikeSecret(sol), isFalse);
    });
  });

  group('PIN', () {
    test('4 to 8 digits only', () {
      expect(pinProblem('123'), isNotNull);
      expect(pinProblem('123456789'), isNotNull);
      expect(pinProblem('12a4'), isNotNull);
      expect(pinProblem('1234'), isNull);
    });

    test('the right PIN matches and any other does not', () async {
      final record = await pinRecord('4321');
      expect(await pinMatches(record, '4321'), isTrue);
      expect(await pinMatches(record, '4322'), isFalse);
      expect(await pinMatches(record, '432'), isFalse);
    });

    test('a record is never the PIN itself', () async {
      expect((await pinRecord('4321')).contains('4321'), isFalse);
    });

    test("the wizard's last step writes the PIN and setup.done together; the settings PIN step does not", () async {
      await savePin(db, '4321', '4321', finishSetup: true);
      expect(await db.setting(pinKey, ''), startsWith('argon2id'));
      expect(await db.setting('setup.done', ''), 'true');
      await db.deleteSetting('setup.done');
      await savePin(db, '5678', '5678');
      expect(await db.setting('setup.done', ''), isEmpty);
    });

    test('savePin refuses a confirmation that does not match', () async {
      await expectLater(savePin(db, '1234', '1235'), throwsA(isA<SettingsError>()));
      expect(await db.setting(pinKey, ''), isEmpty);
    });

    test('five wrong tries lock for 30 s, even the right PIN, and the right one later clears the count', () async {
      await savePin(db, '4321', '4321');
      final t0 = DateTime(2026, 10, 26, 12);
      for (var i = 0; i < 4; i++) {
        expect(await tryPin(db, '0000', t0), 'PIN errado');
      }
      expect(await tryPin(db, '0000', t0), 'PIN errado: bloqueado por 30 s');
      expect(await tryPin(db, '4321', t0.add(const Duration(seconds: 10))), 'PIN bloqueado: aguarde 20 s');
      expect(await tryPin(db, '4321', t0.add(const Duration(seconds: 31))), isNull);
      expect(await db.setting('pin.lockouts', ''), isEmpty, reason: 'a right PIN resets the escalation');
    });

    test('the lock is in the DB, so a restarted app is still locked', () async {
      await savePin(db, '4321', '4321');
      final t0 = DateTime(2026, 10, 26, 12);
      for (var i = 0; i < 5; i++) {
        await tryPin(db, '0000', t0);
      }
      // a restart keeps the DB and nothing else: the lock must come from it
      expect(await db.setting('pin.locked_until', ''), '${t0.add(const Duration(seconds: 30)).millisecondsSinceEpoch}');
    });

    test('each further five wrong tries lock longer: 30 s, 5 min, then 1 h', () async {
      await savePin(db, '4321', '4321');
      var t = DateTime(2026, 10, 26, 12);
      final got = <String?>[];
      for (var round = 0; round < 4; round++) {
        for (var i = 0; i < 4; i++) {
          await tryPin(db, '0000', t);
        }
        got.add(await tryPin(db, '0000', t));
        t = t.add(const Duration(hours: 2));
      }
      expect(got, [
        'PIN errado: bloqueado por 30 s',
        'PIN errado: bloqueado por 5 min',
        'PIN errado: bloqueado por 60 min',
        'PIN errado: bloqueado por 60 min',
      ]);
    });

    test('tries sent at once are counted one by one, so a burst cannot slip past the lock', () async {
      await savePin(db, '4321', '4321');
      final t0 = DateTime(2026, 10, 26, 12);
      final got = await Future.wait([for (var i = 0; i < 6; i++) tryPin(db, i == 5 ? '4321' : '0000', t0)]);
      expect(got.last, startsWith('PIN bloqueado'), reason: 'the right PIN arrives after five wrong ones');
    });
  });

  group('bank section', () {
    test('manual on both rails needs no token and writes the providers', () async {
      await saveBank(db, store, pix: providerManual, card: providerManual);
      expect(await db.setting('pix.provider', ''), providerManual);
      expect(await db.setting('card.provider', ''), providerManual);
    });

    test('DePix opens from a wallet the till already has; saveBank never invents an address', () async {
      await expectLater(
        saveBank(db, store, pix: providerDepix, card: providerManual),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('12 palavras'))),
      );
      expect(await db.setting('depix.address', ''), isEmpty); // nothing on the device: nothing to claim
      await saveLightning(
        db,
        store,
        backend: 'spark',
        sparkSeed: 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about',
        shopLiquid: shopLiquidAddress(
          'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about',
        ),
      );
      await saveBank(db, store, pix: providerDepix, card: providerManual);
      expect(await db.setting('pix.provider', ''), providerDepix);
      expect(await db.setting('depix.address', ''), startsWith('lq1q'));
    });

    test('Mercado Pago needs a token, a well-formed payer e-mail when one is given, and refuses a test token without test mode', () async {
      await expectLater(
        saveBank(db, store, pix: providerMp, card: providerManual),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('token'))),
      );
      await expectLater(
        saveBank(db, store, pix: providerMp, card: providerManual, mpToken: 'APP_USR-1', payerEmail: 'nope'),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('e-mail'))),
      );
      await expectLater(
        saveBank(
          db,
          store,
          pix: providerMp,
          card: providerManual,
          mpToken: 'TEST-1',
          payerEmail: 'a@b.com',
          mpTokenIsTest: true,
        ),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('TESTE'))),
      );
      expect(await db.setting('pix.provider', ''), isEmpty, reason: 'nothing is written on a refusal');
    });

    test('the payer e-mail is optional: blank is saved blank and the default is used at charge time', () async {
      await saveBank(db, store, pix: providerMp, card: providerManual, mpToken: 'APP_USR-1', payerEmail: '  ');
      expect(await db.setting('pix.provider', ''), providerMp);
      expect(await db.setting('mp.payer_email', 'x'), '');
      expect(payerEmailFor(''), defaultPayerEmail);
      expect(payerEmailFor('   '), defaultPayerEmail);
      expect(payerEmailFor(' loja@example.com '), 'loja@example.com');
    });

    test('the Ajustes screen has no payer e-mail field: saving without one keeps a provisioned address', () async {
      await db.setSetting('mp.payer_email', 'loja@example.com');
      await saveBank(db, store, pix: providerMp, card: providerManual, mpToken: 'APP_USR-1');
      expect(await db.setting('mp.payer_email', ''), 'loja@example.com');
      await db.setSetting('mp.payer_email', '');
      await saveBank(db, store, pix: providerMp, card: providerManual, mpToken: 'APP_USR-1');
      expect(await db.setting('mp.payer_email', 'x'), '', reason: 'nothing stored: the default applies at charge time');
    });

    test('a valid Mercado Pago save keeps the token out of the DB', () async {
      await saveBank(
        db,
        store,
        pix: providerMp,
        card: providerMp,
        mpToken: 'APP_USR-secret-value',
        payerEmail: 'pagador@example.com',
      );
      expect(await db.setting('mp.token_file', ''), '${secretPrefix}mp.token');
      expect(await store.read('mp.token'), 'APP_USR-secret-value');
      expect(await db.setting('mp.payer_email', ''), 'pagador@example.com');
    });
  });

  group('secret files', () {
    test('a stored secret is a 0600 file, not readable by the group or others', () async {
      await store.write('mp.token', 'value');
      final mode = (await File('${tmp.path}/mp.token').stat()).mode & 0x1ff;
      expect(mode, 0x180, reason: 'owner read and write only');
    });

    test('a secret setting with no secret behind it names the setting, not the value', () async {
      await expectLater(
        secretText(store, '${secretPrefix}relay.key', 'relay.key_file'),
        throwsA(
          isA<SecretMissing>().having(
            (e) => e.toString(),
            'text',
            allOf(contains('relay.key'), isNot(contains('pdvk_'))),
          ),
        ),
      );
    });

    test('a legacy path value still reads as a file', () async {
      final f = File('${tmp.path}/legacy-token')..writeAsStringSync('legacy\n');
      expect(await secretText(store, f.path, 'mp.token_file'), 'legacy');
    });
  });

  group('networks section', () {
    test('the relay URL or key cannot change while a USDT/USDC charge can still be paid; addresses can', () async {
      await saveNetworks(db, store, polygon: evm, relayUrl: relay, relayKey: key);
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
          payAddress: evm,
          units: '2000000',
          feeUnits: '20000',
          totalUnits: '2020000',
          rateE6: 5000000,
          expiresAt: DateTime.now().add(const Duration(minutes: 30)),
          startBlock: 50,
        ),
      );
      for (final (url, k) in [(relay, 'pdvk_other_key'), ('https://other.example.com:8443', key)]) {
        await expectLater(
          saveNetworks(db, store, polygon: evm, relayUrl: url, relayKey: k),
          throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('identidade atual do relay'))),
        );
      }
      expect(await store.read('relay.key'), key, reason: 'the key was not replaced');
      await saveNetworks(
        db,
        store,
        polygon: evm,
        solana: sol,
        relayUrl: relay,
        relayKey: key,
        solanaAccount: freshWallet,
      );
      expect(await db.setting('stable.sol_shop_address', ''), sol, reason: 'same relay identity: addresses may change');

      await store.delete('relay.key'); // the current key cannot be read: fail closed while a charge is open
      await expectLater(
        saveNetworks(db, store, polygon: evm, relayUrl: relay, relayKey: 'pdvk_other_key'),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('identidade atual do relay'))),
      );
    });

    test('a pending DePix QR blocks the relay identity change too (the new relay never knows that QR)', () async {
      await saveNetworks(db, store, polygon: evm, relayUrl: relay, relayKey: key);
      final p = await db.saveProduct(ProductsCompanion.insert(code: '1', name: 'Café', priceCents: 1000));
      final sale = await db.openSale([CartLine(product: p, qtyMilli: 1000, totalCents: 1000)]);
      await db.addPayment(
        PaymentsCompanion.insert(
          saleId: sale,
          rail: 'pix',
          amountCents: 1000,
          status: const Value('pending'),
          ref: const Value('dp:019b76daa8007000000000000000000d'),
        ),
      );
      for (final (url, k) in [(relay, 'pdvk_other_key'), ('https://other.example.com:8443', key)]) {
        await expectLater(
          saveNetworks(db, store, polygon: evm, relayUrl: url, relayKey: k),
          throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('DePix'))),
        );
      }
      expect(await store.read('relay.key'), key, reason: 'the key was not replaced');
      await saveNetworks(db, store, polygon: evm, relayUrl: relay, relayKey: key);
      expect(await db.setting('relay.url', ''), relay, reason: 'the same identity may be saved again');
    });

    test('a mixed-case Polygon address with a wrong checksum is refused, not corrected', () async {
      final typo = evm.replaceFirst('E', 'e'); // one letter's case changed: the EIP-55 checksum no longer matches
      await expectLater(
        saveNetworks(db, store, polygon: typo, relayUrl: relay, relayKey: key),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('checksum'))),
      );
      await saveNetworks(db, store, polygon: evm.toLowerCase(), relayUrl: relay, relayKey: key);
      expect(await db.setting('stable.shop_address', ''), evm, reason: 'one case carries no checksum: it is added');
    });

    test('the zero address is refused', () async {
      await expectLater(
        saveNetworks(db, store, polygon: '0x${'0' * 40}', relayUrl: relay, relayKey: key),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('zero'))),
      );
    });

    test('the relay alone can be saved (sync and reports): no address, USDT/USDC stays off', () async {
      await saveNetworks(db, store, relayUrl: relay, relayKey: key);
      expect(await store.read('relay.key'), key);
      expect(await db.setting('relay.url', ''), Uri.parse(relay).toString());
      expect((await db.setting('stable.shop_address', ''), await db.setting('stable.sol_shop_address', '')), ('', ''));
      expect(await openStable(db), isNull, reason: 'no shop address: the feed does not start and F10 is off');
    });

    test('an address without the relay keeps USDT/USDC failing loudly, not silently off', () async {
      await db.setSetting('stable.shop_address', evm);
      await expectLater(
        openStable(db),
        throwsA(isA<StableError>().having((e) => e.message, 'message', contains('relay.url'))),
      );
    });

    test(
      'dropping BOTH addresses is refused while a USDT/USDC charge can still be paid; with none open it is allowed',
      () async {
        await saveNetworks(db, store, polygon: evm, relayUrl: relay, relayKey: key);
        await saveNetworks(db, store, relayUrl: relay, relayKey: key); // nothing open: allowed
        expect(await db.setting('stable.shop_address', ''), '');

        await saveNetworks(db, store, polygon: evm, relayUrl: relay, relayKey: key);
        final p = await db.saveProduct(ProductsCompanion.insert(code: '1', name: 'Café', priceCents: 1000));
        final sale = await db.openSale([CartLine(product: p, qtyMilli: 1000, totalCents: 1000)]);
        await db.addStablePayment(
          PaymentsCompanion.insert(
            saleId: sale,
            rail: 'stable',
            amountCents: 1000,
            status: const Value('pending'),
            ref: const Value('fwd:c9'),
          ),
          StableChargesCompanion.insert(
            chargeId: 'c9',
            token: 'USDT0',
            tokenContract: '0xc2132D05D31c914a87C6611C10748AEb04B58e8F',
            payAddress: evm,
            units: '2000000',
            feeUnits: '20000',
            totalUnits: '2020000',
            rateE6: 5000000,
            expiresAt: DateTime.now().add(const Duration(minutes: 30)),
            startBlock: 50,
          ),
        );
        await expectLater(
          saveNetworks(db, store, relayUrl: relay, relayKey: key),
          throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('remover os dois endereços'))),
        );
        expect(await db.setting('stable.shop_address', ''), evm, reason: 'nothing was written');
        // swapping the network (one address stays) is still fine: each charge keeps its own address
        await saveNetworks(db, store, solana: sol, relayUrl: relay, relayKey: key, solanaAccount: freshWallet);
        expect(
          (await db.setting('stable.shop_address', ''), await db.setting('stable.sol_shop_address', '')),
          ('', sol),
        );
      },
    );

    test('a lowercase EVM address is stored in its checksum form', () async {
      await saveNetworks(db, store, polygon: evm.toLowerCase(), relayUrl: relay, relayKey: key);
      final stored = await db.setting('stable.shop_address', '');
      expect(stored, evm);
      expect(isChecksumAddress(stored), isTrue);
    });

    test('a Solana PDA is refused before asking the chain: no key can sign for it', () async {
      final pda = ataAddress(sol, 'Es9vMFrzaCERmJfrF4H2FYD4KCoNkY11McCe8BenwNYB'); // a token account: off the curve
      await expectLater(
        saveNetworks(db, store, solana: pda, relayUrl: relay, relayKey: key, solanaAccount: (_) => fail('no RPC')),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('PDA'))),
      );
    });

    test('a mint, a program or a token account is refused: the chain says it is not a wallet', () async {
      for (final account in [
        (owner: 'TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA', executable: false),
        (owner: 'BPFLoaderUpgradeab1e11111111111111111111111', executable: true),
      ]) {
        await expectLater(
          saveNetworks(db, store, solana: sol, relayUrl: relay, relayKey: key, solanaAccount: (_) async => account),
          throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('não de uma carteira'))),
        );
      }
      await saveNetworks(
        db,
        store,
        solana: sol,
        relayUrl: relay,
        relayKey: key,
        solanaAccount: (_) async => (owner: systemProgram, executable: false),
      );
      expect(await db.setting('stable.sol_shop_address', ''), sol, reason: 'a funded wallet is System-owned');
    });

    test('when no Solana node answers, the address is not saved unchecked', () async {
      await expectLater(
        saveNetworks(
          db,
          store,
          solana: sol,
          relayUrl: relay,
          relayKey: key,
          solanaAccount: (_) async => throw StableError('RPC Solana respondeu 429'),
        ),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('não consegui conferir'))),
      );
      expect(await db.setting('stable.sol_shop_address', ''), isEmpty);
    });

    test('a private key pasted in the Solana field is refused with the warning', () async {
      await expectLater(
        saveNetworks(db, store, solana: 'ab' * 32, relayUrl: relay, relayKey: key),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('seed ou chave privada'))),
      );
    });

    test('the relay needs https and a pdvk_ key', () async {
      await expectLater(
        saveNetworks(db, store, polygon: evm, relayUrl: 'http://relay', relayKey: key),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('https'))),
      );
      await expectLater(
        saveNetworks(db, store, polygon: evm, relayUrl: relay, relayKey: 'nope'),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('pdvk_'))),
      );
    });

    test('a valid save writes the addresses and keeps the relay key in the store', () async {
      await saveNetworks(
        db,
        store,
        polygon: evm,
        solana: sol,
        relayUrl: relay,
        relayKey: key,
        solanaAccount: freshWallet,
      );
      expect(await db.setting('stable.sol_shop_address', ''), sol);
      expect(await db.setting('relay.key_file', ''), '${secretPrefix}relay.key');
      expect(await store.read('relay.key'), key);
    });
  });

  group('lightning section', () {
    test('"none" clears the LND settings and counts as a choice', () async {
      await db.setSetting('ln.rest', 'https://old:8080');
      await saveLightning(db, store, backend: 'none');
      expect(await db.setting('ln.rest', 'gone'), 'gone');
      expect(await db.setting('ln.backend', ''), 'none');
    });

    test('LND needs an https URL, a PEM certificate and a hex macaroon', () async {
      await expectLater(
        saveLightning(db, store, backend: 'lnd', rest: 'http://node', certPem: lndCert, macaroonHex: 'abcd'),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('https'))),
      );
      await expectLater(
        saveLightning(db, store, backend: 'lnd', rest: 'https://node:8080', certPem: 'x', macaroonHex: 'abcd'),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('PEM'))),
      );
      await expectLater(
        saveLightning(db, store, backend: 'lnd', rest: 'https://node:8080', certPem: lndCert, macaroonHex: 'abc'),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('hexadecimal'))),
      );
    });

    test('a valid LND save stores the cert and macaroon as secrets', () async {
      final macaroon = hexOf(lnInvoiceMacaroon());
      await saveLightning(
        db,
        store,
        backend: 'lnd',
        rest: 'https://node:8080',
        certPem: lndCert,
        macaroonHex: macaroon,
      );
      expect(await db.setting('ln.backend', ''), 'lnd');
      expect(await db.setting('ln.macaroon', ''), '${secretPrefix}ln.macaroon');
      expect(await store.read('ln.macaroon'), macaroon);
    });

    test('a macaroon that can spend (admin) is refused, whoever typed it', () async {
      await expectLater(
        saveLightning(
          db,
          store,
          backend: 'lnd',
          rest: 'https://node:8080',
          certPem: lndCert,
          macaroonHex: hexOf(
            lnTestMacaroon([
              ('*', ['*']),
            ]),
          ),
        ),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('admin'))),
      );
      expect(await db.setting('ln.backend', ''), isEmpty);
    });
  });

  group('lndhub choice', () {
    const hub = 'lndhub://invoice:k3y@https://pagcoin.org/lndhub/ext/';

    test('a valid URI is stored as a secret, and only the reference is in the DB', () async {
      await saveLightning(db, store, backend: 'lndhub', lndhubUri: hub);
      expect(await db.setting('ln.backend', ''), 'lndhub');
      expect(await db.setting('ln.lndhub', ''), '${secretPrefix}lndhub.uri');
      expect(await store.read('lndhub.uri'), hub);
    });

    test('a plain http URI is refused, even to this machine', () async {
      for (final host in ['http://pagcoin.org/lndhub/ext/', 'http://127.0.0.1:5000/lndhub/ext/']) {
        await expectLater(
          saveLightning(db, store, backend: 'lndhub', lndhubUri: 'lndhub://invoice:k3y@$host'),
          throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('https://'))),
        );
      }
      expect(await db.setting('ln.backend', ''), isEmpty);
    });

    test('the admin key is refused: it could empty the wallet', () async {
      await expectLater(
        saveLightning(db, store, backend: 'lndhub', lndhubUri: 'lndhub://admin:k3y@https://pagcoin.org/lndhub/ext/'),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('admin'))),
      );
      expect(await store.read('lndhub.uri'), isNull, reason: 'never stored');
    });

    test('"none" removes the LndHub reference and its secret', () async {
      await saveLightning(db, store, backend: 'lndhub', lndhubUri: hub);
      await saveLightning(db, store, backend: 'none');
      expect(await db.setting('ln.lndhub', ''), isEmpty);
      expect(await store.read('lndhub.uri'), isNull);
    });
  });

  group('spark choice', () {
    const twelve = 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';

    test('a seed with a bad checksum is refused and nothing is written', () async {
      await expectLater(
        saveLightning(db, store, backend: 'spark', sparkSeed: twelve.replaceFirst('about', 'abandon')),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('checksum'))),
      );
      expect(await db.setting('ln.backend', ''), isEmpty);
    });

    test('a seed of the wrong length is refused', () async {
      await expectLater(
        saveLightning(db, store, backend: 'spark', sparkSeed: 'abandon abandon'),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('12 ou 24'))),
      );
    });

    test('a valid seed is stored as a secret, normalised, and the DB holds only the reference', () async {
      await saveLightning(db, store, backend: 'spark', sparkSeed: '  ${twelve.toUpperCase()}  ');
      expect(await db.setting('ln.backend', ''), 'spark');
      expect(await db.setting('ln.spark', ''), '${secretPrefix}spark.seed');
      expect(await store.read('spark.seed'), twelve);
    });

    test('the shop words derive and store the Liquid address; nothing else writes it', () async {
      const derived =
          'lq1qqvxk052kf3qtkxmrakx50a9gc3smqad2ync54hzntjt980kfej9kkfe0247rp5h4yzmdftsahhw64uy8pzfe7cpg4fgykm7cv';
      expect(shopLiquidAddress(twelve), derived);
      expect(shopLiquidAddress('entropy:${'0a' * 32}'), isEmpty); // no BIP39 seed behind an old derived key
      // a settings-panel save sends no shopLiquid: a seed change never moves the address a shop already has.
      // What a till with no address at all answers from its own seed is shopDepixAddress, covered below.
      await saveLightning(db, store, backend: 'spark', sparkSeed: twelve);
      expect(await db.setting('depix.address', ''), isEmpty);
      // m/84'/1776'/0'/0/0 blinded with the SLIP-0077 key of the script — docs/LIQUID-ADDRESS.md: the path is
      // pinned forever; the blinder switched once, 11-20, before any funds existed at an lq1.
      await saveLightning(db, store, backend: 'spark', sparkSeed: twelve, shopLiquid: derived);
      expect(await db.setting('depix.address', ''), derived);
      // an entropy key (a till that has only the derived Spark key) keeps the address it already has
      await saveLightning(db, store, backend: 'spark', sparkSeed: 'entropy:${'0a' * 32}', sparkBalance: (_) async => 0);
      expect(await db.setting('depix.address', ''), derived);
      // and a shopLiquid that is not a Liquid address is refused before anything is written
      await expectLater(
        saveLightning(db, store, backend: 'spark', sparkSeed: twelve, shopLiquid: 'lq1not-an-address'),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('Liquid'))),
      );
      expect(await store.read('spark.seed'), 'entropy:${'0a' * 32}'); // the previous key stands, untouched
      expect(await db.setting('depix.address', ''), derived);
    });

    test('a till that already holds the shop words turns DePix on without typing anything', () async {
      const derived =
          'lq1qqvxk052kf3qtkxmrakx50a9gc3smqad2ync54hzntjt980kfej9kkfe0247rp5h4yzmdftsahhw64uy8pzfe7cpg4fgykm7cv';
      // a till configured before the address was recorded: the words are on the device, the address is not
      await saveLightning(db, store, backend: 'spark', sparkSeed: twelve);
      expect(await db.setting('depix.address', ''), isEmpty);
      // choosing DePix asks the device for its own address: the answer is the derived one, nobody typed anything,
      // and what a later charge sends is exactly what the owner read in Banco
      await saveBank(db, store, pix: providerDepix, card: providerManual);
      expect(await db.setting('pix.provider', ''), providerDepix);
      expect(await db.setting('depix.address', ''), derived);
    });

    test('a till holding its OWN pre-SLIP-77 string switches to the new spec one', () async {
      const legacy =
          'lq1qqgl5a8qk8jgze9ajc65racr4z9tm7utde6847eq97acm66jyea5agfe0247rp5h4yzmdftsahhw64uy8pzfe7gz344cw8jvf2';
      const derived =
          'lq1qqvxk052kf3qtkxmrakx50a9gc3smqad2ync54hzntjt980kfej9kkfe0247rp5h4yzmdftsahhw64uy8pzfe7cpg4fgykm7cv';
      await saveLightning(db, store, backend: 'spark', sparkSeed: twelve);
      // the upgrade landing on a till that recorded the old string of THIS wallet: no funds ever landed there,
      // and the new spec is the only one the relay will be pinned to from now on, so the till switches its own
      await db.setSetting('depix.address', legacy);
      expect(await shopDepixAddress(db, store), derived);
      expect(await db.setting('depix.address', ''), derived);
      expect(await shopDepixAddress(db, store), derived); // and it stays switched
    });

    test('an address that is NOT this wallet\'s own is never moved, not even by the spec switch', () async {
      const other = 'legal winner thank year wave sausage worth useful legal winner thank yellow';
      const foreign =
          'lq1qqgl5a8qk8jgze9ajc65racr4z9tm7utde6847eq97acm66jyea5agfe0247rp5h4yzmdftsahhw64uy8pzfe7gz344cw8jvf2';
      // a valid lq1 (of another wallet): the relay's equality check is the one that refuses a mismatch,
      // this screen never rewrites an address the shop put in charge of the rail
      await saveLightning(db, store, backend: 'spark', sparkSeed: other);
      await db.setSetting('depix.address', foreign);
      expect(await shopDepixAddress(db, store), foreign);
      expect(await db.setting('depix.address', ''), foreign);
    });

    test('an old entropy: key has no words behind it: DePix is refused and nothing is claimed', () async {
      await saveLightning(db, store, backend: 'spark', sparkSeed: 'entropy:${'0a' * 32}');
      await expectLater(
        saveBank(db, store, pix: providerDepix, card: providerManual),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('12 palavras'))),
      );
      expect(await db.setting('pix.provider', ''), isEmpty);
      expect(await db.setting('depix.address', ''), isEmpty);
    });

    test('a funded legacy till migrates to its own words only with the owner confirming', () async {
      const derived =
          'lq1qqvxk052kf3qtkxmrakx50a9gc3smqad2ync54hzntjt980kfej9kkfe0247rp5h4yzmdftsahhw64uy8pzfe7cpg4fgykm7cv';
      final key = sparkEntropyCredential(sparkWords(twelve));
      await saveLightning(db, store, backend: 'spark', sparkSeed: key); // the assistant's till: only the key
      // the words open a DIFFERENT node than the key does: with sats on the key's node the app refuses until the
      // owner confirms, and the number he is asked about is in the exception, not invented later.
      await expectLater(
        saveLightning(db, store, backend: 'spark', sparkSeed: twelve, sparkBalance: (_) async => 1234),
        throwsA(isA<SparkMigrationNeedsConfirm>().having((e) => e.sats, 'sats', 1234)),
      );
      expect(await store.read('spark.seed'), key); // nothing moved before the confirmation
      // confirmed: the till moves to the words' wallet, the old credential is retired, never dropped
      await saveLightning(
        db,
        store,
        backend: 'spark',
        sparkSeed: twelve,
        sparkBalance: (_) async => 1234,
        migrateConfirmed: true,
      );
      expect(await store.read('spark.seed'), twelve);
      expect(await store.read('spark.seed.retired.0'), key);
      // and from here the till answers the DePix address itself: choosing DePix types nothing
      await saveBank(db, store, pix: providerDepix, card: providerManual);
      expect(await db.setting('pix.provider', ''), providerDepix);
      expect(await db.setting('depix.address', ''), derived);
    });

    test('the same words over an empty legacy wallet migrate without asking, and retire the key', () async {
      final key = sparkEntropyCredential(sparkWords(twelve));
      await saveLightning(db, store, backend: 'spark', sparkSeed: key);
      await saveLightning(db, store, backend: 'spark', sparkSeed: twelve, sparkBalance: (_) async => 0);
      expect(await store.read('spark.seed'), twelve);
      expect(await store.read('spark.seed.retired.0'), key);
    });

    test('words that are NOT the funded wallet\'s are still refused: the key stands, the sats stay', () async {
      const other = 'legal winner thank year wave sausage worth useful legal winner thank yellow';
      await saveLightning(db, store, backend: 'spark', sparkSeed: sparkEntropyCredential(sparkWords(twelve)));
      await expectLater(
        saveLightning(db, store, backend: 'spark', sparkSeed: other, sparkBalance: (_) async => 1234),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('1234 sats'))),
      );
      expect(await store.read('spark.seed'), sparkEntropyCredential(sparkWords(twelve)));
    });

    test('the address belongs to the shop wallet, not to a Spark backend: none and lndhub keep it', () async {
      const derived =
          'lq1qqvxk052kf3qtkxmrakx50a9gc3smqad2ync54hzntjt980kfej9kkfe0247rp5h4yzmdftsahhw64uy8pzfe7cpg4fgykm7cv';
      // the wizard reaches this step holding the shop's wallet: a shop that keeps no Lightning money at all still
      // receives DePix, so its words' address is recorded whatever backend it chose
      await saveLightning(db, store, backend: 'none', shopLiquid: derived);
      expect(await db.setting('ln.backend', ''), 'none');
      expect(await db.setting('depix.address', ''), derived);
      await saveBank(db, store, pix: providerDepix, card: providerManual);
      expect(await db.setting('pix.provider', ''), providerDepix);
    });

    test('a derived wallet key is stored as is; a malformed one is refused', () async {
      final key = 'entropy:${'0a' * 32}';
      await saveLightning(db, store, backend: 'spark', sparkSeed: '  ${key.toUpperCase()}  ');
      expect(await store.read('spark.seed'), key);
      await expectLater(
        saveLightning(db, store, backend: 'spark', sparkSeed: 'entropy:abcd'),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('inválida'))),
      );
      expect(await store.read('spark.seed'), key);
    });

    test('swapping the words for the derived key of a FUNDED wallet is refused like any seed change', () async {
      await saveLightning(db, store, backend: 'spark', sparkSeed: twelve);
      await expectLater(
        saveLightning(db, store, backend: 'spark', sparkSeed: 'entropy:${'0a' * 32}', sparkBalance: (_) async => 99),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('99 sats'))),
      );
      expect(await store.read('spark.seed'), twelve);
    });

    test('"none" removes an empty Spark wallet\'s seed', () async {
      await saveLightning(db, store, backend: 'spark', sparkSeed: twelve);
      await saveLightning(db, store, backend: 'none', sparkBalance: (_) async => 0);
      expect(await db.setting('ln.spark', ''), isEmpty);
      expect(await store.read('spark.seed'), isNull);
    });

    // a generated seed may exist only on the shop's paper: replacing it must never drop sats
    group('a stored seed that holds sats is never dropped', () {
      const other = 'legal winner thank year wave sausage worth useful legal winner thank yellow';
      final asked = <String>[];
      Future<int> funded(String m) async {
        asked.add(m);
        return 1234;
      }

      setUp(() async {
        asked.clear();
        await saveLightning(db, store, backend: 'spark', sparkSeed: twelve);
      });

      final refused = throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('1234 sats')));

      test('not by another seed, and the balance asked is the OLD wallet\'s', () async {
        await expectLater(saveLightning(db, store, backend: 'spark', sparkSeed: other, sparkBalance: funded), refused);
        expect(asked, [twelve]);
        expect(await store.read('spark.seed'), twelve);
      });

      test('not by "none"', () async {
        await expectLater(saveLightning(db, store, backend: 'none', sparkBalance: funded), refused);
        expect(await store.read('spark.seed'), twelve);
        expect(await db.setting('ln.backend', ''), 'spark');
      });

      test('an unreadable balance refuses too (fail closed), as does no balance reader', () async {
        await expectLater(
          saveLightning(
            db,
            store,
            backend: 'spark',
            sparkSeed: other,
            sparkBalance: (_) => throw StateError('offline'),
          ),
          throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('nada foi trocado'))),
        );
        await expectLater(
          saveLightning(db, store, backend: 'none'),
          throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('nada foi trocado'))),
        );
        expect(await store.read('spark.seed'), twelve);
      });

      test('the same seed again needs no balance; an empty wallet is replaced', () async {
        await saveLightning(db, store, backend: 'spark', sparkSeed: twelve.toUpperCase());
        expect(asked, isEmpty);
        await saveLightning(db, store, backend: 'spark', sparkSeed: other, sparkBalance: (_) async => 0);
        expect(await store.read('spark.seed'), other);
        expect(await store.read('spark.seed.retired.0'), twelve, reason: 'the replaced seed is kept, never deleted');
        await saveLightning(db, store, backend: 'none', sparkBalance: (_) async => 0);
        expect(await store.read('spark.seed'), isNull);
        expect(await store.read('spark.seed.retired.1'), other);
        expect(await store.read('spark.seed.retired.0'), twelve, reason: 'a second change never overwrites the first');
        expect(await db.setting('spark.seed.retired', ''), '2', reason: 'the DB keeps the count, never the words');
      });

      test('the single slot of the first version is moved into the archive, not lost', () async {
        await store.write('spark.seed.prev', other);
        await saveLightning(db, store, backend: 'none', sparkBalance: (_) async => 0);
        expect(await store.read('spark.seed.retired.0'), other);
        expect(await store.read('spark.seed.retired.1'), twelve);
        expect(await store.read('spark.seed.prev'), isNull);
      });
    });
  });

  group('first run', () {
    test('an empty till needs the wizard', () async {
      expect(await setupNeeded(db), isTrue);
    });

    test('a till configured by hand before the wizard counts as done, and is marked', () async {
      await db.setSetting('relay.url', relay);
      expect(await setupNeeded(db), isFalse);
      expect(await db.setting('setup.done', ''), 'true');
    });

    test('a wizard interrupted after the bank step is still a wizard after a restart (no PIN skipped)', () async {
      expect(await setupNeeded(db), isTrue);
      await saveBank(db, store, pix: providerManual, card: providerManual);
      expect(await setupNeeded(db), isTrue, reason: 'the saved bank step must not pass for a hand-configured till');
      expect(await db.setting('setup.done', ''), isEmpty);
    });
  });

  group('bank change with Mercado Pago charges open', () {
    Future<int> sale() async {
      final p = await db.saveProduct(ProductsCompanion.insert(code: '1', name: 'Café', priceCents: 500));
      return db.openSale([CartLine(product: p, qtyMilli: 1000, totalCents: 500)]);
    }

    Future<void> charge(int sale, String rail, String status, String ref) => db.addPayment(
      PaymentsCompanion.insert(saleId: sale, rail: rail, amountCents: 500, status: Value(status), ref: Value(ref)),
    );

    test('is refused while a Mercado Pago Pix is pending, naming the sale', () async {
      final s = await sale();
      await charge(s, 'pix', 'pending', 'mp:ORD123');
      await expectLater(
        saveBank(db, store, pix: providerManual, card: providerManual),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('venda #$s'))),
      );
      expect(await db.setting('pix.provider', ''), isEmpty, reason: 'nothing saved');
    });

    test('is refused for 24 h after a card link expired (a late card payment is still matched)', () async {
      await charge(await sale(), 'card_credit', 'expired', 'mpcard:pref1:pdvcard-1');
      await expectLater(
        saveBank(db, store, pix: providerManual, card: providerManual),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('cobrança(s) de provedor'))),
      );
    });

    test('a manual Pix pending does not block', () async {
      await charge(await sale(), 'pix', 'pending', 'E2E123');
      await saveBank(db, store, pix: providerManual, card: providerManual);
      expect(await db.setting('pix.provider', ''), providerManual);
    });
  });

  group('lightning change with invoices pending', () {
    test('is refused while a Lightning payment is pending, naming the sale', () async {
      final p = await db.saveProduct(ProductsCompanion.insert(code: '1', name: 'Café', priceCents: 500));
      final sale = await db.openSale([CartLine(product: p, qtyMilli: 1000, totalCents: 500)]);
      await db.addPayment(
        PaymentsCompanion.insert(
          saleId: sale,
          rail: 'ln',
          amountCents: 500,
          status: const Value('pending'),
          ref: const Value('ab12'),
        ),
      );
      await expectLater(
        saveLightning(db, store, backend: 'none'),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('venda #$sale'))),
      );
      expect(await db.setting('ln.backend', ''), isEmpty, reason: 'nothing saved');
    });

    test('is refused for 24 h after a Lightning invoice expired (it may still be paid late)', () async {
      final p = await db.saveProduct(ProductsCompanion.insert(code: '1', name: 'Café', priceCents: 500));
      final sale = await db.openSale([CartLine(product: p, qtyMilli: 1000, totalCents: 500)]);
      await db.addPayment(
        PaymentsCompanion.insert(
          saleId: sale,
          rail: 'ln',
          amountCents: 500,
          status: const Value('expired'),
          ref: const Value('ab12'),
        ),
      );
      await expectLater(
        saveLightning(db, store, backend: 'none'),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('a troca libera em'))),
      );
    });
  });

  group('relay key activated with a panel code', () {
    Future<void> activated() async {
      await store.write('relay.key', key);
      await db.setSetting('relay.url', relay);
      await db.setSetting('relay.key_file', '${secretPrefix}relay.key');
    }

    test('Redes saves with the key field blank and keeps the stored key', () async {
      await activated();
      await saveNetworks(db, store, polygon: evm, relayUrl: relay, relayKey: '');
      expect(await store.read('relay.key'), key);
      expect(await db.setting('relay.key_file', ''), '${secretPrefix}relay.key');
      expect(await db.setting('stable.shop_address', ''), evm);
    });

    test('a blank key never carries over to another relay: the key came from this one', () async {
      await activated();
      await expectLater(
        saveNetworks(db, store, polygon: evm, relayUrl: 'https://other.example.com:8443', relayKey: ''),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('outro endereço'))),
      );
      expect(await db.setting('relay.url', ''), relay);
    });

    test(
      'without a stored key a blank field is refused and points to the activation, and a typed key still replaces',
      () async {
        await expectLater(
          saveNetworks(db, store, polygon: evm, relayUrl: relay, relayKey: ''),
          throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('Ativar este aparelho com código'))),
        );
        await activated();
        await saveNetworks(db, store, polygon: evm, relayUrl: relay, relayKey: 'pdvk_new_key_456');
        expect(await store.read('relay.key'), 'pdvk_new_key_456');
      },
    );

    test('an unreadable stored key says so instead of saving without one', () async {
      await db.setSetting('relay.url', relay);
      await db.setSetting('relay.key_file', '${secretPrefix}relay.key'); // the secret itself is missing
      await expectLater(
        saveNetworks(db, store, polygon: evm, relayUrl: relay, relayKey: ''),
        throwsA(isA<SettingsError>().having((e) => e.message, 'message', contains('não consegui ler'))),
      );
    });
  });

  group('database', () {
    test('setSetting replaces the value of an existing key', () async {
      await db.setSetting('pix.provider', 'manual');
      await db.setSetting('pix.provider', providerMp);
      expect(await db.setting('pix.provider', ''), providerMp);
    });
  });

  group('rails.hidden', () {
    test('a read ignores names this version does not know, a save stores in canonical order', () async {
      expect(parseRailsHidden('pix,algum_rail_novo,pix'), {'pix'});
      await saveRailsHidden(db, {'stable', 'pix'});
      expect(await db.setting('rails.hidden', ''), 'pix,stable');
    });

    test('hiding every rail is refused and leaves the stored list alone', () async {
      await saveRailsHidden(db, {'pix'});
      await expectLater(() => saveRailsHidden(db, allRails.toSet()), throwsA(isA<SettingsError>()));
      expect(await db.setting('rails.hidden', ''), 'pix');
    });
  });
}
