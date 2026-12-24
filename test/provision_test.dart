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
final now = DateTime.utc(2026, 10, 26, 12);

Future<({String owner, bool executable})?> freshWallet(String _) async => null;

Map<String, Object?> payload({
  String pin = '4821',
  Duration age = Duration.zero,
  Map<String, Object?> extra = const {},
}) => {
  'schema': 1,
  'requestId': 'req-abc_123',
  'createdAt': now.subtract(age).toIso8601String(),
  'pin': pin,
  'bank': {'pix': 'mercadopago', 'card': 'manual', 'mpToken': mpToken, 'payerEmail': 'loja@example.com'},
  'lightning': {'backend': 'spark', 'sparkSeed': sparkSeed},
  'networks': {'polygon': evm, 'solana': sol, 'relayUrl': 'https://relay.example.com:7443', 'relayKey': relayKey},
  'settings': {'print.cols': 48, 'stable.max_fee_cents': '150'},
  ...extra,
};

void main() {
  late AppDb db;
  late Directory tmp, dir;
  late SecretStore store;
  var sdk = 30;

  setUp(() {
    db = AppDb(NativeDatabase.memory());
    tmp = Directory.systemTemp.createTempSync('pdv_prov');
    dir = Directory('${tmp.path}/files')..createSync();
    store = SecretStore.dir(Directory('${tmp.path}/secrets'));
    sdk = 30;
  });
  tearDown(() async {
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  Future<Map<String, Object?>?> run(Object? body) {
    if (body != null) File('${dir.path}/provision.json').writeAsStringSync(body is String ? body : jsonEncode(body));
    return importProvision(db, store, dir, sdkInt: () async => sdk, now: now, solanaAccount: freshWallet);
  }

  test('the result echoes a well-formed requestId, also on failure, and drops a malformed one', () async {
    final bad = payload(pin: '1');
    expect((await run(bad))!['requestId'], 'req-abc_123');
    expect((await run(payload(extra: {'requestId': "x'; rm -rf /"})))!['requestId'], isNull);
  });

  test('no file = nothing happens and no result file', () async {
    expect(await run(null), isNull);
    expect(File('${dir.path}/provision-result.json').existsSync(), isFalse);
  });

  test('happy path writes everything, deletes the file, result carries no secret', () async {
    final r = await run(payload());
    expect(r!['ok'], isTrue, reason: '${r['error']}');
    expect(r['step'], 'done');
    expect(r['requestId'], 'req-abc_123');
    expect(File('${dir.path}/provision.json').existsSync(), isFalse);
    expect(await db.setting('setup.done', ''), 'true');
    expect(await db.setting('pix.provider', ''), 'mercadopago');
    expect(await db.setting('ln.backend', ''), 'spark');
    // one wallet per shop: the imported words derive the DePix address (docs/LIQUID-ADDRESS.md)
    expect(
      await db.setting('depix.address', ''),
      'lq1qqvxk052kf3qtkxmrakx50a9gc3smqad2ync54hzntjt980kfej9kkfe0247rp5h4yzmdftsahhw64uy8pzfe7cpg4fgykm7cv',
    );
    expect(await db.setting('stable.shop_address', ''), evm);
    expect(await db.setting('print.cols', ''), '48');
    expect(await db.setting('stable.max_fee_cents', ''), '150');
    expect(await pinMatches(await db.setting(pinKey, ''), '4821'), isTrue);
    expect(await store.read('mp.token'), mpToken);
    expect(await store.read('relay.key'), relayKey);
    expect(await setupNeeded(db), isFalse);
    final out = File('${dir.path}/provision-result.json').readAsStringSync();
    for (final secret in [mpToken, relayKey, sparkSeed, '4821', 'abandon']) {
      expect(out.contains(secret), isFalse, reason: 'result file leaks $secret');
    }
  });

  test('a lightning backend without a seed provisions: the shop address needs a Spark seed', () async {
    final body = payload();
    body['lightning'] = {'backend': 'none'};
    final r = await run(body);
    expect(r!['ok'], isTrue, reason: '${r['error']}');
    expect(await db.setting('ln.backend', ''), 'none');
    expect(await db.setting('depix.address', ''), isEmpty);
  });

  test(
    'a networks section with only the relay (no address) is imported: the till syncs and reports, USDT/USDC off',
    () async {
      final body = payload();
      body['networks'] = {
        'polygon': '',
        'solana': '',
        'relayUrl': 'https://relay.example.com:7443',
        'relayKey': relayKey,
      };
      final r = await run(body);
      expect(r!['ok'], isTrue, reason: '${r['error']}');
      expect(await store.read('relay.key'), relayKey);
      expect(await db.setting('relay.url', ''), 'https://relay.example.com:7443');
      expect(await db.setting('stable.shop_address', ''), '');
    },
  );

  test('a bad Polygon address stops at networks with the validator message, PIN not set, file gone', () async {
    final body = payload();
    (body['networks']! as Map)['polygon'] = '0x1234';
    final r = await run(body);
    expect(r!['ok'], isFalse);
    expect(r['step'], 'networks');
    expect(r['error'], contains('Polygon'));
    expect(await db.setting(pinKey, ''), '');
    expect(await db.setting('setup.done', ''), '');
    expect(await db.setting('pix.provider', ''), 'mercadopago'); // earlier section stayed...
    expect(await setupNeeded(db), isTrue); // ...but the wizard still opens
    expect(File('${dir.path}/provision.json').existsSync(), isFalse);
  });

  test('missing PIN is refused before anything is written', () async {
    final body = payload()..remove('pin');
    final r = await run(body);
    expect(r!['step'], 'pin');
    expect(await db.setting('pix.provider', ''), '');
  });

  test('a stale file is refused (and a clock far in the future too)', () async {
    expect((await run(payload(age: const Duration(minutes: 11))))!['step'], 'age');
    expect((await run(payload(age: const Duration(minutes: -11))))!['step'], 'age');
    expect(await db.setting('pix.provider', ''), '');
  });

  test('unknown schema, bad JSON, unknown setting key are refused', () async {
    expect((await run(payload(extra: {'schema': 2})))!['step'], 'schema');
    expect((await run('{not json'))!['step'], 'parse');
    expect(
      (await run(
        payload(
          extra: {
            'settings': {'app.pin': '1'},
          },
        ),
      ))!['step'],
      'settings',
    );
    expect(
      (await run(
        payload(
          extra: {
            'settings': {'print.cols': 500},
          },
        ),
      ))!['step'],
      'settings',
    );
    expect(await db.setting(pinKey, ''), '');
  });

  test('Android before 11 is refused and the file is still deleted (the folder is not private there)', () async {
    sdk = 28;
    final r = await run(payload());
    expect(r!['step'], 'sdk');
    expect(File('${dir.path}/provision.json').existsSync(), isFalse);
    expect(await db.setting('pix.provider', ''), '');
    sdk = 0; // the channel failed to answer: also refused
    expect((await run(payload()))!['step'], 'sdk');
  });

  test('a till that already has a PIN is refused untouched (factory reset first)', () async {
    await savePin(db, '1111', '1111');
    final r = await run(payload());
    expect(r!['step'], 'configured');
    expect(await pinMatches(await db.setting(pinKey, ''), '1111'), isTrue);
    expect(await db.setting('pix.provider', ''), '');
  });

  test('a legacy till configured by hand (setup.done, no PIN) is provisioned and gets its PIN', () async {
    await db.setSetting('setup.done', 'true');
    await db.setSetting('pix.provider', 'manual');
    final r = await run(payload());
    expect(r!['ok'], isTrue, reason: '${r['error']}');
    expect(await pinMatches(await db.setting(pinKey, ''), '4821'), isTrue);
  });

  test('a legacy till whose import fails midway reopens the wizard instead of staying "done"', () async {
    await db.setSetting('setup.done', 'true');
    await db.setSetting('pix.provider', 'manual');
    final body = payload();
    (body['networks']! as Map)['polygon'] = '0x1234';
    final r = await run(body);
    expect(r!['step'], 'networks');
    expect(await setupNeeded(db), isTrue);
  });

  test('an error that echoes a secret is redacted in the result', () async {
    await store.write('spark.seed', 'zoo zoo zoo zoo zoo zoo zoo zoo zoo zoo zoo wrong');
    File('${dir.path}/provision.json').writeAsStringSync(jsonEncode(payload()));
    final r2 = await importProvision(
      db,
      store,
      dir,
      sdkInt: () async => 30,
      now: now,
      solanaAccount: freshWallet,
      sparkBalance: (_) async => throw StateError('boom $relayKey'),
    );
    expect(r2!['ok'], isFalse);
    expect(r2['step'], 'lightning');
    expect('${r2['error']}', isNot(contains(relayKey)));
  });
}
