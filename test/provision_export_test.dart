import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/provision.dart';
import 'package:ibirapay_pdv/secret_store.dart';
import 'package:ibirapay_pdv/settings_logic.dart';

const evm = '0x52908400098527886E0F7030069857D2E4169EE7';
const sol = 'EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v';
const mpToken = 'APP_USR-1234567890-secret-token';
const relayKey = 'pdvk_provision_key_987';
const sparkSeed = 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';
const lndhubUri = 'lndhub://admin:secret@wallet.example.com/';
final now = DateTime.utc(2026, 10, 27, 12);

Map<String, Object?> right() => {'relayKey': relayKey, 'mpToken': mpToken, 'lnCredential': sparkSeed, 'pin': '4821'};

void main() {
  late AppDb db;
  late Directory tmp, dir;
  late SecretStore store;
  var sdk = 30;

  setUp(() {
    db = AppDb(NativeDatabase.memory());
    tmp = Directory.systemTemp.createTempSync('pdv_exp');
    dir = Directory('${tmp.path}/files')..createSync();
    store = SecretStore.dir(Directory('${tmp.path}/secrets'));
    sdk = 30;
  });
  tearDown(() async {
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  Future<void> configure() async {
    await store.write('relay.key', relayKey);
    await store.write('mp.token', mpToken);
    await store.write('spark.seed', sparkSeed);
    await db.setSetting('ln.spark', '${secretPrefix}spark.seed');
    await db.setSetting('relay.key_file', '${secretPrefix}relay.key');
    await db.setSetting('mp.token_file', '${secretPrefix}mp.token');
    await db.setSetting('relay.url', 'https://relay.example.com:7443');
    await db.setSetting('stable.shop_address', evm);
    await db.setSetting('stable.sol_shop_address', sol);
    await db.setSetting('mp.payer_email', 'loja@example.com');
    await db.setSetting('pix.provider', 'mercadopago');
    await db.setSetting('card.provider', 'manual');
    await db.setSetting('ln.backend', 'spark');
    await db.setSetting(pinKey, await pinRecord('4821'));
    await db.setSetting('spark.max_sale_sats', '50000');
    await db.setSetting('stable.max_fee_cents', '150');
  }

  Future<Map<String, Object?>?> ask(Object? body) {
    if (body != null) File('${dir.path}/provision-export-request.json').writeAsStringSync(body is String ? body : jsonEncode(body));
    return exportProvision(db, store, dir, sdkInt: () async => sdk, now: now);
  }

  Map<String, Object?> req(String id, [Map<String, Object?>? expect]) => {'requestId': id, 'expect': expect ?? right()};

  test('answers with what is stored and yes/no per credential; deletes the request; no secret or hash in the file', () async {
    await configure();
    final r = await ask(req('req-1'));
    expect(r!['requestId'], 'req-1');
    expect((r['pix'], r['card'], r['lnBackend']), ('mercadopago', 'manual', 'spark'));
    expect((r['polygon'], r['solana'], r['relayUrl'], r['payerEmail']), (evm, sol, 'https://relay.example.com:7443', 'loja@example.com'));
    expect((r['relayKeyMatch'], r['mpTokenMatch'], r['lnMatch'], r['pinMatch']), (true, true, true, true));
    expect((r['maxSaleSats'], r['maxFeeCents']), ('50000', '150'));
    expect(File('${dir.path}/provision-export-request.json').existsSync(), isFalse);
    final written = File('${dir.path}/provision-export.json').readAsStringSync();
    expect(jsonDecode(written), r);
    for (final secret in [relayKey, mpToken, sparkSeed, '4821']) {
      expect(written.contains(secret), isFalse, reason: secret);
    }
    expect(RegExp(r'[0-9a-f]{64}').hasMatch(written), isFalse, reason: 'no digest of anything');
  });

  test('a credential not named in the request is not answered about', () async {
    await configure();
    final r = await ask(req('only-relay', {'relayKey': relayKey}));
    expect(r!.containsKey('relayKeyMatch'), isTrue);
    expect(r.containsKey('mpTokenMatch') || r.containsKey('lnMatch'), isFalse);
  });

  test('each wrong credential is false on its own; a missing or unreadable stored one is false too', () async {
    await configure();
    var r = await ask(req('a', {...right(), 'relayKey': 'pdvk_other'}));
    expect((r!['relayKeyMatch'], r['mpTokenMatch'], r['lnMatch']), (false, true, true));
    await db.setSetting('mp.token_file', '${secretPrefix}missing.token');
    r = await ask(req('b'));
    expect((r!['mpTokenMatch'], r['relayKeyMatch']), (false, true));
    await db.setSetting('ln.spark', '');
    expect((await ask(req('c')))!['lnMatch'], isFalse);
    expect((await ask(req('d', {...right(), 'relayKey': ''})))!['relayKeyMatch'], isFalse); // an empty expectation never matches
  });

  test('the Lightning match follows the ACTIVE backend: Spark seed or LndHub URI, never another or none', () async {
    await configure();
    await store.write('lndhub.uri', lndhubUri);
    await db.setSetting('ln.lndhub', '${secretPrefix}lndhub.uri');
    await db.setSetting('ln.backend', 'lndhub');
    expect((await ask(req('h1', {'lnCredential': lndhubUri})))!['lnMatch'], isTrue);
    expect((await ask(req('h2', {'lnCredential': sparkSeed})))!['lnMatch'], isFalse); // the seed is stored, but not active
    await db.setSetting('ln.backend', 'none');
    expect((await ask(req('h3', {'lnCredential': lndhubUri})))!['lnMatch'], isFalse);
  });

  test('five consecutive mismatches of one credential stop the answers naming it; its own match resets the count', () async {
    await configure();
    for (var i = 0; i < exportMaxMisses - 1; i++) {
      expect((await ask(req('m$i', {'relayKey': 'guess$i'})))!['relayKeyMatch'], isFalse);
    }
    expect((await ask(req('ok', {'relayKey': relayKey})))!['relayKeyMatch'], isTrue); // the strikes are forgiven
    for (var i = 0; i < exportMaxMisses - 1; i++) {
      await ask(req('n$i', {'relayKey': 'guess$i'})); // four more: without the reset this would be eight
    }
    expect((await ask(req('still', {'relayKey': relayKey})))!['relayKeyMatch'], isTrue);
    for (var i = 0; i < exportMaxMisses; i++) {
      await ask(req('p$i', {'relayKey': 'guess$i'}));
    }
    final blocked = await ask(req('late', {'relayKey': relayKey}));
    expect((blocked!['blocked'], blocked.containsKey('relayKeyMatch')), (true, false));
    expect((await ask(req('later', {'relayKey': relayKey})))!['blocked'], isTrue); // even the right one, until a reinstall wipes it
  });

  test('a request naming no credential reads the configuration and touches no count: it can neither add a miss nor forgive one', () async {
    await configure();
    for (var i = 0; i < exportMaxMisses; i++) {
      await ask(req('g$i', {'lnCredential': 'guess$i'}));
    }
    expect((await ask(req('g-late', {'lnCredential': 'guess'})))!['blocked'], isTrue);
    for (final noise in [<String, Object?>{}, {'unknown': 'x'}, {'relayKey2': 'x'}, null]) {
      final r = await ask({'requestId': 'noise', 'expect': ?noise});
      expect((r!['solana'], r['relayUrl'], r.containsKey('blocked'), r.keys.any((k) => k.endsWith('Match'))), (sol, 'https://relay.example.com:7443', false, false), reason: '$noise');
    }
    expect((await ask(req('after', {'lnCredential': sparkSeed})))!['blocked'], isTrue); // the block stands
    await ask(req('ok1', {'relayKey': relayKey}));
    expect((await ask(req('ok2', {'lnCredential': sparkSeed})))!['blocked'], isTrue); // another credential matching does not forgive it
  });

  test('counts are per credential: a match of another credential never forgives a miss, and a blocked one does not block the others', () async {
    await configure();
    for (var i = 0; i < exportMaxMisses; i++) {
      await ask(req('g$i', {'lnCredential': 'guess$i', 'relayKey': relayKey, 'mpToken': mpToken})); // the other two match every time
    }
    expect((await ask(req('x', {'lnCredential': sparkSeed})))!['blocked'], isTrue);
    expect((await ask(req('y', {'relayKey': relayKey, 'mpToken': mpToken})))!['relayKeyMatch'], isTrue);
    expect((await ask(req('z', {'relayKey': relayKey, 'lnCredential': sparkSeed})))!['blocked'], isTrue); // naming a blocked one blocks the answer
  });

  test('an empty expectation never matches, not even an empty stored secret', () async {
    await configure();
    await store.write('relay.key', '');
    expect((await ask(req('e', {'relayKey': ''})))!['relayKeyMatch'], isFalse);
  });

  test('no request: nothing happens and no answer file', () async {
    await configure();
    expect(await ask(null), isNull);
    expect(File('${dir.path}/provision-export.json').existsSync(), isFalse);
  });

  test('a request without a well-formed requestId is dropped without an answer', () async {
    await configure();
    for (final bad in ['not json', '[]', {'requestId': "x'; rm -rf /"}, {'requestId': 7}, {'other': 1}, {'requestId': 'a' * 65}]) {
      expect(await ask(bad), isNull, reason: '$bad');
      expect(File('${dir.path}/provision-export-request.json').existsSync(), isFalse, reason: '$bad');
      expect(File('${dir.path}/provision-export.json').existsSync(), isFalse, reason: '$bad');
    }
  });

  test('before Android 11 the request is dropped and nothing answers it (any app could have planted it)', () async {
    await configure();
    sdk = 29;
    expect(await ask(req('req-old')), isNull);
    expect(File('${dir.path}/provision-export-request.json').existsSync(), isFalse);
    expect(File('${dir.path}/provision-export.json').existsSync(), isFalse);
    sdk = 30;
    expect((await ask(req('req-ok')))!['requestId'], 'req-ok');
  });

  test('an unconfigured till answers with empty fields and false matches (the tool then refuses to attest)', () async {
    final r = await ask(req('req-3'));
    for (final k in ['pix', 'card', 'polygon', 'solana', 'relayUrl', 'payerEmail']) {
      expect(r![k], '', reason: k);
    }
    expect((r!['relayKeyMatch'], r['mpTokenMatch'], r['lnMatch'], r['pinMatch']), (false, false, false, false));
    expect((r['maxSaleSats'], r['maxFeeCents']), ('', ''));
  });

  test('a changed setting shows in the next answer (it reads the live store, not a copy)', () async {
    await configure();
    expect((await ask(req('a')))!['solana'], sol);
    await db.setSetting('stable.sol_shop_address', 'So11111111111111111111111111111111111111112');
    expect((await ask(req('b')))!['solana'], 'So11111111111111111111111111111111111111112');
  });

  test('the PIN is compared against the stored argon2 record: right, wrong, empty, none stored; and it has its own miss count', () async {
    await configure();
    expect((await ask(req('p1', {'pin': '4821'})))!['pinMatch'], isTrue);
    expect((await ask(req('p2', {'pin': '0000'})))!['pinMatch'], isFalse);
    expect((await ask(req('p3', {'pin': ''})))!['pinMatch'], isFalse);
    await db.setSetting(pinKey, '');
    expect((await ask(req('p4', {'pin': '4821'})))!['pinMatch'], isFalse);
    await configure();
    for (var i = 0; i < exportMaxMisses; i++) {
      await ask(req('g$i', {'pin': '999$i'}));
    }
    expect((await ask(req('late', {'pin': '4821'})))!['blocked'], isTrue);
    expect((await ask(req('other', {'relayKey': relayKey})))!['relayKeyMatch'], isTrue); // the other credentials still answer
  });

  test('a changed limit shows in the next answer', () async {
    await configure();
    await db.setSetting('spark.max_sale_sats', '1000');
    await db.setSetting('stable.max_fee_cents', '10');
    final r = await ask(req('lim'));
    expect((r!['maxSaleSats'], r['maxFeeCents']), ('1000', '10'));
  });
}
