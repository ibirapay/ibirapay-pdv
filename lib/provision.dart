// One-shot provisioning import. tool "IBIRAPAY PDV Provision" (desktop, over adb) pushes provision.json into the app's
// own external dir (Android/data/<pkg>/files: no other app can read it); the till reads it ONCE at start, deletes it at
// once, and applies it through the same validators the wizard and Settings use. The outcome goes to
// provision-result.json next to it (never a secret), which the tool reads back.
import 'dart:convert';
import 'dart:io';

import 'build_info.dart';
import 'db.dart';
import 'secret_store.dart';
import 'settings_logic.dart';

const provisionSchema = 1;
const provisionMaxAge = Duration(minutes: 10);
const _maxBytes = 64 * 1024;

/// Scoped storage (Android 11, API 30) is what makes the app's external dir unreachable to other apps; before it any
/// app with storage permission could read or plant the file.
const provisionMinSdk = 30;

/// Plain (non-secret) settings the file may carry, each a positive integer within [min, max].
const _plain = {
  'print.cols': (24, 64),
  'spark.max_sale_sats': (1, 100000000),
  'stable.max_fee_cents': (1, 10000),
};

class _Fail implements Exception {
  _Fail(this.step, this.message);
  final String step;
  final String message;
}

/// The versionName tool/build-apk.sh stamps: `<version>-<channel>.<sha>` (just the version on an unstamped build).
String provisionVersionName() => appCommit.isEmpty ? appVersion : '$appVersion-$appChannel.$appCommit';

/// Applies `dir/provision.json` if present; null when there is none. Always deletes it and writes
/// `dir/provision-result.json` = {ok, step, error, versionName, appliedAt}. Never throws for a bad file.
Future<Map<String, Object?>?> importProvision(
  AppDb db,
  SecretStore store,
  Directory dir, {
  required Future<int> Function() sdkInt,
  DateTime? now,
  Future<int> Function(String mnemonic)? sparkBalance,
  Future<({String owner, bool executable})?> Function(String address)? solanaAccount,
}) async {
  final file = File('${dir.path}/provision.json');
  if (!await file.exists()) return null;
  final at = now ?? DateTime.now();
  final secrets = <String>[];
  String? requestId; // echoed in the result, so the tool can tell this import's answer from a leftover one
  var step = 'file';
  String? error;
  try {
    final String raw;
    try {
      if (await file.length() > _maxBytes) throw _Fail('file', 'provision.json grande demais');
      raw = await file.readAsString();
    } finally {
      await file.delete(); // secrets never linger, whatever happens next
    }
    step = 'sdk';
    final sdk = await sdkInt();
    if (sdk < provisionMinSdk) {
      throw _Fail('sdk', 'Android API $sdk: o provisionamento por arquivo exige Android 11 (API $provisionMinSdk) ou mais novo');
    }
    step = 'parse';
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      throw _Fail('parse', 'provision.json não é JSON válido');
    }
    if (decoded is! Map<String, dynamic>) throw _Fail('parse', 'provision.json precisa ser um objeto');
    final id = decoded['requestId'];
    if (id is String && RegExp(r'^[A-Za-z0-9_-]{1,64}$').hasMatch(id)) requestId = id;
    await _apply(db, store, decoded, at, secrets, sparkBalance, solanaAccount);
    step = 'done';
  } on _Fail catch (e) {
    step = e.step;
    error = e.message;
  } on SettingsError catch (e) {
    error = e.message;
  } on Object catch (e) {
    error = '$e';
  }
  final result = <String, Object?>{
    'ok': error == null,
    'requestId': requestId,
    'step': step,
    'error': error == null ? null : _redact(error, secrets),
    'versionName': provisionVersionName(),
    'appliedAt': at.toUtc().toIso8601String(),
  };
  await File('${dir.path}/provision-result.json').writeAsString(jsonEncode(result), flush: true);
  return result;
}

/// A secret that a lower layer echoed into an error message never reaches the result file.
String _redact(String message, List<String> secrets) {
  var out = message;
  for (final s in secrets.where((s) => s.length >= 6)) {
    out = out.replaceAll(s, '***');
  }
  return out;
}

Future<void> _apply(
  AppDb db,
  SecretStore store,
  Map<String, dynamic> j,
  DateTime now,
  List<String> secrets,
  Future<int> Function(String)? sparkBalance,
  Future<({String owner, bool executable})?> Function(String)? solanaAccount,
) async {
  // any failure of a section is reported under that section's step (the validators' messages name the field)
  Future<void> guard(String step, Future<void> Function() body) async {
    try {
      await body();
    } on _Fail {
      rethrow;
    } on SettingsError catch (e) {
      throw _Fail(step, e.message);
    } on Object catch (e) {
      throw _Fail(step, '$e');
    }
  }

  Map<String, dynamic>? section(Map<String, dynamic> from, String key, String step) {
    final v = from[key];
    if (v == null) return null;
    if (v is! Map<String, dynamic>) throw _Fail(step, 'seção "$key" precisa ser um objeto');
    return v;
  }

  String str(Map<String, dynamic> from, String key, String step, ) {
    final v = from[key];
    if (v == null) return '';
    if (v is! String) throw _Fail(step, 'campo "$key" precisa ser texto');
    return v;
  }

  // every secret is known before the first section runs, so an error from an earlier one can never echo a later one
  for (final (sect, key) in const [
    (null, 'pin'),
    ('bank', 'mpToken'),
    ('lightning', 'lndhubUri'),
    ('lightning', 'sparkSeed'),
    ('networks', 'relayKey'),
  ]) {
    final from = sect == null ? j : j[sect];
    final v = from is Map ? from[key] : null;
    if (v is String) secrets.add(v.trim());
  }

  if (j['schema'] != provisionSchema) throw _Fail('schema', 'schema ${j['schema']} desconhecido (esperado $provisionSchema)');
  final created = DateTime.tryParse('${j['createdAt']}');
  if (created == null) throw _Fail('age', 'createdAt ausente ou inválido');
  if (now.difference(created).abs() > provisionMaxAge) {
    throw _Fail('age', 'arquivo fora da validade de ${provisionMaxAge.inMinutes} min (confira o relógio do aparelho): gere de novo');
  }

  // PIN first, and nothing is written before it passes: a required PIN closes the legacy no-PIN case. A till that
  // already has a PIN is in use: mixed old/new rails after a partial failure are not acceptable there, so it is
  // refused and the tool offers a factory reset (pm clear) first.
  final pin = str(j, 'pin', 'pin');
  final pinBad = pinProblem(pin);
  if (pinBad != null) throw _Fail('pin', pin.isEmpty ? 'o arquivo precisa trazer o PIN' : 'PIN novo: $pinBad');
  if ((await db.setting(pinKey, '')).isNotEmpty) {
    throw _Fail('configured', 'este caixa já tem PIN (em uso): faça o reset de fábrica antes de reprovisionar');
  }

  final plain = <String, String>{};
  final settings = section(j, 'settings', 'settings') ?? {};
  for (final e in settings.entries) {
    final range = _plain[e.key];
    final text = '${e.value}';
    final n = RegExp(r'^[0-9]{1,9}$').hasMatch(text) ? int.parse(text) : null;
    if (range == null) throw _Fail('settings', 'configuração "${e.key}" não é permitida');
    if (n == null || n < range.$1 || n > range.$2) {
      throw _Fail('settings', '${e.key} precisa estar entre ${range.$1} e ${range.$2}');
    }
    plain[e.key] = '$n';
  }

  // fail closed: from here on the till counts as "not set up" until the PIN commit below sets setup.done again, so a
  // section that fails after an earlier one was saved reopens the wizard (a legacy till configured by hand included)
  // instead of leaving a till that looks finished with mixed old/new rails
  await db.deleteSetting('setup.done');
  await db.setSetting('setup.started', 'true');

  final ln = section(j, 'lightning', 'lightning');
  if (ln != null) {
    final backend = str(ln, 'backend', 'lightning');
    if (!const {'none', 'lndhub', 'spark'}.contains(backend)) {
      throw _Fail('lightning', 'backend "$backend" não é permitido no provisionamento (none, lndhub ou spark)');
    }
    await guard('lightning', () => saveLightning(
      db,
      store,
      backend: backend,
      lndhubUri: str(ln, 'lndhubUri', 'lightning'),
      sparkSeed: str(ln, 'sparkSeed', 'lightning'), // import only: a seed is never generated here
      // the panel provisions one wallet per shop: the imported words ARE the shop's wallet, so they derive its DePix address
      shopLiquid: shopLiquidAddress(str(ln, 'sparkSeed', 'lightning')),
      sparkBalance: sparkBalance,
    ));
  }

  // bank runs after lightning on purpose: choosing DePix checks that the shop's wallet is already in the till,
  // because the words are what derive the Liquid address the DePix rail needs.
  final bank = section(j, 'bank', 'bank');
  if (bank != null) {
    await guard('bank', () => saveBank(
      db,
      store,
      pix: str(bank, 'pix', 'bank'),
      card: str(bank, 'card', 'bank'),
      mpToken: str(bank, 'mpToken', 'bank'),
      payerEmail: str(bank, 'payerEmail', 'bank'),
      mpTokenIsTest: bank['mpTokenIsTest'] == true,
      mpTestMode: bank['mpTestMode'] == true,
    ));
  }

  final net = section(j, 'networks', 'networks');
  if (net != null) {
    await guard('networks', () => saveNetworks(
      db,
      store,
      polygon: str(net, 'polygon', 'networks'),
      solana: str(net, 'solana', 'networks'),
      relayUrl: str(net, 'relayUrl', 'networks'),
      relayKey: str(net, 'relayKey', 'networks'),
      solanaAccount: solanaAccount,
    ));
  }

  await guard('settings', () async {
    for (final e in plain.entries) {
      await db.setSetting(e.key, e.value);
    }
  });
  // LAST: PIN + setup.done in one transaction, so the wizard only disappears once everything above is in place
  await guard('pin', () => savePin(db, pin, pin, finishSetup: true));
}

/// After this many consecutive mismatches of ONE credential the till stops answering read-backs that name it (a correct
/// till never mismatches, so this only ever slows someone guessing). Each credential has its own persisted count, which
/// only a match of that same credential resets: omitting a credential, or matching another, never forgives a miss.
const exportMaxMisses = 5;
const _credentials = {'relayKey': 'relayKeyMatch', 'mpToken': 'mpTokenMatch', 'lnCredential': 'lnMatch', 'pin': 'pinMatch'};
String _missesKey(String credential) => 'provision.export.misses.$credential';

/// Read-back of the till's money routing for the provisioning tool's signed report. The tool drops
/// `dir/provision-export-request.json` = {requestId, expect: {relayKey?, mpToken?, lnCredential?, pin?}} (a 0600 push, like
/// provision.json); at the next start the till deletes it and answers with `dir/provision-export.json` = {requestId,
/// versionName, exportedAt, pix, card, lnBackend, polygon, solana, relayUrl, payerEmail, maxSaleSats, maxFeeCents} plus,
/// for each credential the request named, `relayKeyMatch` / `mpTokenMatch` / `lnMatch` / `pinMatch`: true or false. The till compares ON the device and
/// answers only yes or no, so no hash or secret ever leaves it: a guess costs an app restart, not a GPU. `lnCredential`
/// is the ACTIVE backend's (Spark seed words, or LndHub URI); a missing or unreadable stored credential is `false`.
/// Null when there is no valid request (no requestId), or the till is older than Android 11. When a named credential is at [exportMaxMisses] consecutive mismatches the answer is just
/// {requestId, blocked: true}. A request that names no credential just reads the configuration back (a till that holds
/// none must still show manual providers, no Lightning and no addresses).
Future<Map<String, Object?>?> exportProvision(
  AppDb db,
  SecretStore store,
  Directory dir, {
  required Future<int> Function() sdkInt,
  DateTime? now,
}) async {
  final request = File('${dir.path}/provision-export-request.json');
  if (!await request.exists()) return null;
  // same gate as the import: before scoped storage (API 30) any app with storage permission can plant a request here
  // and read what answers it, so such a till drops the request and says nothing
  if (await sdkInt() < provisionMinSdk) {
    await request.delete();
    return null;
  }
  String? requestId;
  Map<String, dynamic> expect = const {};
  try {
    final String raw;
    try {
      raw = await request.length() > _maxBytes ? '' : await request.readAsString();
    } finally {
      await request.delete();
    }
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      final id = decoded['requestId'];
      if (id is String && RegExp(r'^[A-Za-z0-9_-]{1,64}$').hasMatch(id)) requestId = id;
      if (decoded['expect'] is Map<String, dynamic>) expect = decoded['expect'] as Map<String, dynamic>;
    }
  } on Object {
    // an unreadable request gets no answer: the tool times out and says so
  }
  if (requestId == null) return null;
  final id = requestId;
  // an empty request is a plain read of the configuration: it names no credential, so it touches no count (it can
  // neither add a miss nor forgive one)
  final named = _credentials.keys.where(expect.containsKey).toList();
  final at = (now ?? DateTime.now()).toUtc().toIso8601String();

  final misses = {for (final c in named) c: int.tryParse(await db.setting(_missesKey(c), '')) ?? 0};
  if (misses.values.any((m) => m >= exportMaxMisses)) {
    final blocked = <String, Object?>{'requestId': id, 'blocked': true, 'versionName': provisionVersionName(), 'exportedAt': at};
    await File('${dir.path}/provision-export.json').writeAsString(jsonEncode(blocked), flush: true);
    return blocked;
  }

  /// True when the secret behind [setting] equals [want]; false when it is unset, unreadable or different.
  Future<bool> same(String setting, Object? want) async {
    if (want is! String || want.isEmpty) return false;
    final ref = await db.setting(setting, '');
    if (ref.isEmpty) return false;
    try {
      return _constantTimeEquals(utf8.encode(await secretText(store, ref, setting)), utf8.encode(want));
    } on Object {
      return false;
    }
  }

  /// True when the till's PIN (argon2 record) is [want].
  Future<bool> pinOk(Object? want) async {
    if (want is! String || want.isEmpty) return false;
    final record = await db.setting(pinKey, '');
    if (record.isEmpty) return false;
    try {
      return await pinMatches(record, want);
    } on Object {
      return false;
    }
  }

  final backend = await db.setting('ln.backend', '');
  final result = <String, Object?>{
    'requestId': id,
    'versionName': provisionVersionName(),
    'exportedAt': at,
    'pix': await db.setting('pix.provider', ''),
    'card': await db.setting('card.provider', ''),
    'lnBackend': backend,
    'polygon': await db.setting('stable.shop_address', ''),
    'solana': await db.setting('stable.sol_shop_address', ''),
    'relayUrl': await db.setting('relay.url', ''),
    'payerEmail': await db.setting('mp.payer_email', ''),
    'maxSaleSats': await db.setting('spark.max_sale_sats', ''),
    'maxFeeCents': await db.setting('stable.max_fee_cents', ''),
    if (expect.containsKey('relayKey')) 'relayKeyMatch': await same('relay.key_file', expect['relayKey']),
    if (expect.containsKey('mpToken')) 'mpTokenMatch': await same('mp.token_file', expect['mpToken']),
    if (expect.containsKey('lnCredential'))
      'lnMatch': switch (backend) {
        'spark' => await same('ln.spark', expect['lnCredential']),
        'lndhub' => await same('ln.lndhub', expect['lnCredential']),
        _ => false,
      },
    if (expect.containsKey('pin')) 'pinMatch': await pinOk(expect['pin']),
  };
  for (final c in named) {
    final matched = result[_credentials[c]] == true;
    if (!matched) {
      await db.setSetting(_missesKey(c), '${misses[c]! + 1}');
    } else if (misses[c]! > 0) {
      await db.setSetting(_missesKey(c), '0');
    }
  }
  await File('${dir.path}/provision-export.json').writeAsString(jsonEncode(result), flush: true);
  return result;
}

bool _constantTimeEquals(List<int> a, List<int> b) {
  var diff = a.length ^ b.length;
  for (var i = 0; i < a.length && i < b.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}
