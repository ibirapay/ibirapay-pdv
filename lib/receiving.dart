// Store-level receiving settings, the till's side (the relay's `receiving.rs` and `receiving_db.rs` are the other half).
//
// The shop's PANEL decides where money lands. It signs each change with an Ed25519 key this till pinned OUT OF BAND (the owner
// pastes it from the panel; the relay never hands it one), so the relay can carry a change but not forge one:
//   prepare : the panel signed the change for THIS installation; the till checks everything, stages it and asks the OWNER for the
//             PIN. Only after the PIN does it answer `prepared`. Nothing is written to the live configuration.
//   commit  : the panel signed it after it saw every till prepare. The till applies the staged change in one transaction.
//   abort   : the panel took the change back; the till drops the staging and never accepts that change id again.
// A till answers a command only when it has an answer worth signing: waiting for the PIN or for the guards is silence, and the
// relay offers the command again next round.
//
// What a change can do on this till: set the Polygon and Solana addresses and the Lightning backend. The Pix/card provider keys are
// accepted only when they already hold the value the till has (or are empty = not managed by the store); changing them needs the
// Mercado Pago phase.
//
// Lightning: the signed configuration names the backend; the secrets (an LND url + certificate + macaroon, or an LndHub link) arrive
// sealed to THIS device in the same prepare command, bound by the panel's signature to the change. Prepare opens them, checks them
// (a credential that can spend is refused) and puts them in slots of their own; it makes NO network call. The owner reviews the
// destination and types the PIN; only then does the till reach the backend once to prove the credentials work, confirm, and stop
// opening new Lightning invoices until the change is committed, aborted or expired. The commit points the settings at the slots in
// ONE transaction.
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

import 'db.dart';
import 'gen/pdv.pb.dart' show Command;
import 'identity.dart';
import 'lightning.dart';
import 'ln_credentials.dart';
import 'ln_state.dart';
import 'lndhub.dart';
import 'qr_values.dart' show QrRefused;
import 'secret_store.dart';
import 'settings_logic.dart';
import 'solana.dart' show solWalletProblem;

/// A test seam: how the nodes answer for a Solana address while a change is prepared (null = ask the real nodes).
@visibleForTesting
Future<({String owner, bool executable})?> Function(String address)? solanaAccountLookup;

/// `receiving.lightning` = the five-key protocol where the Lightning backend (and its sealed secrets) may change too. A till that
/// lacks it is not offered a change: it would acknowledge a credential it cannot open.
const receivingCapability = 'receiving.lightning';

/// A prepared change waits this long for the owner's PIN, as signed by the panel (the relay caps it at 24 h).
const _maxAheadSecs = 24 * 3600 + 120;

// ---- the texts the panel signs: byte for byte the relay's `receiving.rs` ------------------------------------------------------

String prepareMessage({
  required String shop,
  required String install,
  required String change,
  required int base,
  required int target,
  required String payload,
  required List<int> sealed,
  required int expiresAt,
  required int twofaAt,
  required String actor,
}) =>
    'ibirapay-recv-prepare-v1\n$shop\n$install\n$change\n$base\n$target\n${sha256HexOfText(payload)}\n${sha256Hex(sealed)}\n$expiresAt\n$twofaAt\n$actor';

String commitMessage({
  required String shop,
  required String install,
  required String change,
  required int base,
  required int target,
  required String payload,
  required String prepareResultSha,
}) => _commitText(shop, install, change, base, target, sha256HexOfText(payload), prepareResultSha);

/// The commit text from the payload's HASH: after a commit is applied the till keeps only the hashes.
String _commitText(
  String shop,
  String install,
  String change,
  int base,
  int target,
  String payloadSha,
  String prepareSha,
) => 'ibirapay-recv-commit-v1\n$shop\n$install\n$change\n$base\n$target\n$payloadSha\n$prepareSha';

String abortMessage({
  required String shop,
  required String install,
  required String change,
  required int base,
  required int target,
  required String payload,
}) => 'ibirapay-recv-abort-v1\n$shop\n$install\n$change\n$base\n$target\n${sha256HexOfText(payload)}';

// ---- the panel key this till trusts ---------------------------------------------------------------------------------------------

/// What the panel shows for the owner to paste on the till: `ibirapay-panel-key-v1:<shop id>:<64 hex>`.
const panelKeyPrefix = 'ibirapay-panel-key-v1:';
final _uuid = RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$');

String panelKeyText(String shop, List<int> publicKey) => '$panelKeyPrefix$shop:${hex(publicKey)}';

/// 5 groups of 4 characters of the panel key, the way the device fingerprint is shown, so the owner can compare it with the panel.
String panelKeyFingerprint(List<int> publicKey) => fingerprint(publicKey, const []);

class PanelKeyError implements Exception {
  PanelKeyError(this.message);
  final String message;
  @override
  String toString() => message;
}

({String shop, List<int> key})? parsePanelKey(String text) {
  final t = text.trim();
  if (!t.startsWith(panelKeyPrefix)) return null;
  final parts = t.substring(panelKeyPrefix.length).split(':');
  if (parts.length != 2 || !RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(parts[1])) return null;
  if (!_uuid.hasMatch(parts[0])) return null;
  return (
    shop: parts[0].toLowerCase(),
    key: [for (var i = 0; i < 64; i += 2) int.parse(parts[1].substring(i, i + 2), radix: 16)],
  );
}

/// What the panel's QR carries: the key text, exactly as it would be pasted. null = not a panel key; a key of ANOTHER shop is refused
/// with words (a scan only fills the field: [pinPanelKey] still decides).
String? panelKeyFromQr(String raw, String shop) {
  final parsed = parsePanelKey(raw);
  if (parsed == null) return null;
  if (parsed.shop != shop.toLowerCase()) throw const QrRefused('Este QR é do painel de outra loja.');
  return raw.trim();
}

/// What this till's fingerprint QR carries for the panel's "Conferir aparelho": the installation too, so the panel can tell the owner
/// when the scan is of another till. The panel compares it with the fingerprint the relay lists, exactly as if it had been typed.
String deviceQrText(String install, String fingerprint) => 'ibirapay-device-v1:$install:$fingerprint';

const _panelKeySecret = 'panel.key';

/// Pins the panel's key for this shop. The same key again is a no-op; ANOTHER key is refused (a rotation is a deliberate, separate
/// step), so nothing the relay says can replace what the owner pasted.
Future<void> pinPanelKey(SecretStore store, String text, {String? shop}) async {
  final parsed = parsePanelKey(text);
  if (parsed == null) throw PanelKeyError('isso não é a chave do painel: copie o texto inteiro que o painel mostra');
  // the key of ANOTHER shop would sit unused and block the right one: refused here, while the owner can still fix the paste
  if (shop != null && parsed.shop != shop.toLowerCase()) {
    throw PanelKeyError('esta chave é de outra loja: copie a chave do painel DESTA loja');
  }
  final have = await store.read(_panelKeySecret);
  final want = '${parsed.shop}:${hex(parsed.key)}';
  if (have != null && have != want) {
    throw PanelKeyError('este aparelho já confia em outra chave do painel: a troca de chave é um passo à parte');
  }
  await store.write(_panelKeySecret, want);
}

/// The key pinned for [shop], or null (nothing pinned, or pinned for another shop).
Future<List<int>?> pinnedPanelKey(SecretStore store, String shop) async {
  final have = await store.read(_panelKeySecret);
  if (have == null) return null;
  final parts = have.split(':');
  if (parts.length != 2 || parts[0] != shop.toLowerCase() || parts[1].length != 64) return null;
  return [for (var i = 0; i < 64; i += 2) int.parse(parts[1].substring(i, i + 2), radix: 16)];
}

Future<bool> _panelSigned(List<int> key, String message, List<int> sig) async {
  if (sig.length != 64) return false;
  try {
    return await Ed25519().verify(
      utf8.encode(message),
      signature: Signature(sig, publicKey: SimplePublicKey(key, type: KeyPairType.ed25519)),
    );
  } catch (_) {
    return false;
  }
}

// ---- what a change may say ------------------------------------------------------------------------------------------------------

const _keys = ['polygon_address', 'solana_address', 'ln_backend', 'pix_provider', 'card_provider'];

/// The relay's `check_payload`, plus what THIS till can apply: the five keys, every value one the relay accepts, the Polygon and
/// Solana addresses valid ones. Returns the checksummed Polygon address and the Solana address ('' = the change names none) or
/// throws [SettingsError].
({String polygon, String solana}) checkReceivingPayload(String text) {
  final Object? raw;
  try {
    raw = jsonDecode(text);
  } on FormatException {
    throw SettingsError('a troca não é um objeto JSON');
  }
  if (raw is! Map) throw SettingsError('a troca não é um objeto JSON');
  final decoded = raw;
  if (_keys.any((k) => decoded[k] is! String) || decoded.length != _keys.length) {
    throw SettingsError('a troca precisa trazer exatamente as cinco chaves da configuração');
  }
  // "" = the store does not manage this key: the till keeps what it holds
  if (!const {'', 'none', 'spark', 'lndhub', 'lnd'}.contains(decoded['ln_backend'])) {
    throw SettingsError('a troca traz um backend Lightning desconhecido');
  }
  for (final k in const ['pix_provider', 'card_provider']) {
    if (!const {'', 'manual', 'mercadopago'}.contains(decoded[k])) {
      throw SettingsError('a troca traz um provedor desconhecido');
    }
  }
  final solana = decoded['solana_address'] as String;
  if (solana.isNotEmpty) {
    // the wallet check that needs no network: a base58 public key, on the curve (a PDA has no key to sign for), never a secret
    if (looksLikeSecret(solana)) throw SettingsError('o endereço Solana parece uma chave secreta');
    final problem = solWalletProblem(solana, null);
    if (problem != null) throw SettingsError('Solana: $problem');
  }
  return (polygon: normalizePolygon(decoded['polygon_address'] as String), solana: solana);
}

/// What this till does with the Pix and card providers: it holds them as they are. Null = fine, else the reason code. (The Lightning
/// backend has its own plan: [_lightningPlan].)
Future<String?> _unsupported(AppDb db, Map<dynamic, dynamic> payload) async {
  final now = {
    'pix_provider': await db.setting('pix.provider', 'manual'),
    'card_provider': await db.setting('card.provider', 'manual'),
  };
  for (final e in now.entries) {
    if (payload[e.key] != '' && payload[e.key] != e.value) return 'not_supported_yet:${e.key}';
  }
  return null;
}

/// The Lightning backend this till runs, by what is actually configured ('' = none): an install from before the wizard has no
/// `ln.backend` and means LND, but only if an LND is configured.
Future<String> _lnBackendNow(AppDb db) async {
  final named = await db.setting('ln.backend', '');
  if (named.isNotEmpty) return named;
  return (await db.setting('ln.rest', '')).isNotEmpty ? 'lnd' : '';
}

/// Whether this till already runs [backend] with credentials in place.
Future<bool> _lnRuns(AppDb db, String backend) async {
  if (await _lnBackendNow(db) != backend) return false;
  switch (backend) {
    case 'lnd':
      return (await db.setting('ln.rest', '')).isNotEmpty &&
          (await db.setting('ln.tls_cert', '')).isNotEmpty &&
          (await db.setting('ln.macaroon', '')).isNotEmpty;
    case 'lndhub':
      return (await db.setting('ln.lndhub', '')).isNotEmpty;
    case 'spark':
      return (await db.setting('ln.spark', '')).isNotEmpty;
    default:
      return false;
  }
}

/// What a change does to the Lightning of this till: nothing ([secrets] and [backend] null), or switch to [backend] (with [secrets]
/// for lnd/lndhub). [refusal] is the reason code when the change cannot be applied here.
typedef _LnPlan = ({String? refusal, String? backend, LnSecrets? secrets});

const _lnNothing = (refusal: null, backend: null, secrets: null);
_LnPlan _lnRefused(String reason) => (refusal: reason, backend: null, secrets: null);

Future<_LnPlan> _lightningPlan(
  AppDb db,
  SecretStore store,
  DeviceIdentity? dev, {
  required String backend,
  required List<int> sealed,
  required String shop,
  required String install,
  required String change,
  required int base,
  required int target,
  required String payload,
}) async {
  switch (backend) {
    case '':
      return sealed.isEmpty ? _lnNothing : _lnRefused('malformed');
    case 'none':
      return sealed.isEmpty && await _lnBackendNow(db) == 'none'
          ? _lnNothing
          : _lnRefused('not_supported_yet:ln_backend');
    case 'spark':
      if (sealed.isNotEmpty) return _lnRefused('malformed');
      if (await _lnRuns(db, 'spark')) return _lnNothing;
      // the seed never travels and is never made here: a till without its own wallet cannot be switched to it from the panel
      if (await store.read('spark.seed') == null) return _lnRefused('spark_not_set_up');
      return (refusal: null, backend: 'spark', secrets: null);
    case 'lnd' || 'lndhub':
      if (sealed.isEmpty) return await _lnRuns(db, backend) ? _lnNothing : _lnRefused('ln_secrets_missing');
      if (dev == null) return _lnRefused('ln_sealed_bad');
      final clear = await openRecvSealed(
        dev,
        sealed,
        recvSealContext(shop: shop, install: install, change: change, base: base, target: target, payload: payload),
      );
      if (clear == null) return _lnRefused('ln_sealed_bad');
      try {
        return (refusal: null, backend: backend, secrets: parseLnSecrets(backend, clear));
      } on LnCredentialError {
        return _lnRefused('ln_credential');
      }
    default:
      return _lnRefused('bad_payload');
  }
}

// ---- the state on this till ---------------------------------------------------------------------------------------------------

/// The Lightning part of a staged change: where it points and where its secrets are. Never a secret itself.
class LnStage {
  LnStage({required this.backend, this.host = '', this.certFingerprint = '', this.rest = '', this.slots = const {}});

  /// lnd | lndhub | spark
  final String backend;

  /// what the owner compares with the node: `host:port` or the LNbits host ('' for Spark)
  final String host;

  /// LND only: the first 16 hex digits of the certificate's SHA-256, in groups of four
  final String certFingerprint;

  /// LND only: the REST url (the same text as [host] with its scheme; a setting, not a secret)
  final String rest;

  /// part (`cert`, `macaroon`, `uri`) -> the name of the secret slot holding it
  final Map<String, String> slots;

  Map<String, Object?> toJson() => {
    'backend': backend,
    'host': host,
    'cert_fp': certFingerprint,
    'rest': rest,
    'slots': slots,
  };

  static LnStage? fromJson(Object? m) {
    if (m is! Map) return null;
    return LnStage(
      backend: '${m['backend']}',
      host: '${m['host']}',
      certFingerprint: '${m['cert_fp']}',
      rest: '${m['rest']}',
      slots: {for (final e in (m['slots'] as Map).entries) '${e.key}': '${e.value}'},
    );
  }
}

/// A change waiting for the owner, or confirmed and waiting for the panel's commit.
class Staged {
  Staged({
    required this.change,
    required this.base,
    required this.target,
    required this.payload,
    required this.actor,
    required this.expiresAt,
    this.confirmed = false,
    this.result = '',
    this.sealedSha = '',
    this.ln,
  });

  final String change;
  final int base, target, expiresAt;
  final String payload, actor;
  bool confirmed;

  /// sha256 of the sealed bytes this change arrived with: the same change again with other bytes is refused
  final String sealedSha;

  /// set when this change replaces the Lightning backend or its credentials here
  final LnStage? ln;

  /// The answer exactly as it was (or will be) signed: the panel's commit is bound to its hash.
  String result;

  String get address => (jsonDecode(payload) as Map)['polygon_address'] as String;
  String get solana => (jsonDecode(payload) as Map)['solana_address'] as String;

  Map<String, Object?> toJson() => {
    'change': change,
    'base': base,
    'target': target,
    'payload': payload,
    'actor': actor,
    'expires_at': expiresAt,
    'confirmed': confirmed,
    'result': result,
    'sealed_sha': sealedSha,
    if (ln != null) 'ln': ln!.toJson(),
  };

  static Staged? fromJson(String text) {
    if (text.isEmpty) return null;
    try {
      final m = jsonDecode(text) as Map;
      return Staged(
        change: m['change'] as String,
        base: m['base'] as int,
        target: m['target'] as int,
        payload: m['payload'] as String,
        actor: m['actor'] as String,
        expiresAt: m['expires_at'] as int,
        confirmed: m['confirmed'] as bool,
        result: m['result'] as String,
        sealedSha: (m['sealed_sha'] ?? '') as String,
        ln: LnStage.fromJson(m['ln']),
      );
    } catch (_) {
      return null;
    }
  }
}

/// What the banner shows: null when no change is waiting on this till.
final receivingView = ValueNotifier<Staged?>(null);

const _stagedKey = 'receiving.staged', _versionKey = 'receiving.version', _lastKey = 'receiving.last';
const _tombstonesKey = 'receiving.tombstones';

extension ReceivingLedger on AppDb {
  /// The store version this till runs (0 = the till names its own addresses).
  Future<int> receivingVersion() async => int.tryParse(await setting(_versionKey, '0')) ?? 0;

  Future<Staged?> stagedChange() async => Staged.fromJson(await setting(_stagedKey, ''));

  Future<void> _stage(Staged s) => setSetting(_stagedKey, jsonEncode(s.toJson()));

  Future<void> refreshReceivingView() async => receivingView.value = await stagedChange();

  /// Change ids that must never be accepted again, with WHY (declined | canceled | expired): a repeated command is answered with
  /// the very same text the relay already has, never a different reason. The newest 100 are kept.
  Future<Map<String, String>> _tombstones() async {
    try {
      return {
        for (final e in (jsonDecode(await setting(_tombstonesKey, '{}')) as Map).entries) '${e.key}': '${e.value}',
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> _bury(String change, String reason) async {
    final all = await _tombstones();
    if (all.containsKey(change)) return;
    all[change] = reason;
    final keep = all.entries.toList();
    await setSetting(
      _tombstonesKey,
      jsonEncode({for (final e in keep.length > 100 ? keep.sublist(keep.length - 100) : keep) e.key: e.value}),
    );
  }

  /// Drops the staged change; with a [reason] its id is buried too.
  Future<void> _drop(Staged s, {String? reason}) => transaction(() async {
    await deleteSetting(_stagedKey);
    if (reason != null) await _bury(s.change, reason);
  });
}

/// The secret slots a staged change holds are deleted with it.
Future<void> _deleteSlots(SecretStore store, Staged s) async {
  for (final name in s.ln?.slots.values ?? const <String>[]) {
    await store.delete(name);
  }
}

/// Drops the staged change (and its secret slots); with a [reason] its id is buried too.
Future<void> _dropStaged(AppDb db, SecretStore store, Staged s, {String? reason}) async {
  await db._drop(s, reason: reason);
  await _deleteSlots(store, s);
}

/// A staged change whose time has passed is dropped, with its slots. Called every sync round, so a change nobody finished never
/// leaves a credential or a fence behind.
// the sweep takes the issue lock too: a change must not expire from under a commit that is mid-guard
Future<void> expireStagedChange(AppDb db, SecretStore store, DateTime now) => lnIssueLock.run(() async {
  final s = await db.stagedChange();
  if (s == null || now.millisecondsSinceEpoch ~/ 1000 < s.expiresAt) return;
  await _dropStaged(db, store, s, reason: 'expired');
  await db.refreshReceivingView();
});

/// Whether this till must not open NEW Lightning invoices now: the owner confirmed a change of the Lightning backend and it is not
/// yet committed, aborted or expired. The guards that let the backend switch (no open Lightning charge) must still hold at the commit.
Future<bool> lightningFenced(AppDb db, DateTime now) async {
  final s = await db.stagedChange();
  return s != null && s.confirmed && s.ln != null && now.millisecondsSinceEpoch ~/ 1000 < s.expiresAt;
}

/// The message the owner sees when the credentials do not work, never the backend's own words (it is not trusted).
Future<String?> probeStagedLightning(AppDb db, SecretStore store, Staged s) async {
  final ln = s.ln;
  if (ln == null || ln.backend == 'spark') return null; // the wallet is local: nothing to reach
  try {
    if (ln.backend == 'lnd') {
      final cert = await store.read(ln.slots['cert'] ?? ''), mac = await store.read(ln.slots['macaroon'] ?? '');
      if (cert == null || mac == null) {
        return 'Lightning: as credenciais guardadas se perderam. Peça a troca de novo no painel.';
      }
      final client = LndRest.fromParts(rest: ln.rest, certPem: Uint8List.fromList(utf8.encode(cert)), macaroonHex: mac);
      try {
        // an invoice that cannot exist: a node that reads our macaroon answers "not found"; a refused one answers 401/403
        await client.invoiceState('0' * 64);
        return 'Lightning: o nó respondeu de um jeito inesperado.';
      } on LnNotFound {
        return null;
      } finally {
        client.close();
      }
    }
    final uri = await store.read(ln.slots['uri'] ?? '');
    if (uri == null) return 'Lightning: as credenciais guardadas se perderam. Peça a troca de novo no painel.';
    final client = LndHubClient.fromUri(uri, windowSec: 60);
    try {
      await client.alias();
      return null;
    } finally {
      client.close();
    }
  } on LnHttpError catch (e) {
    return e.status == 401 || e.status == 403
        ? 'Lightning: o nó ou a carteira recusou a chave enviada.'
        : 'Lightning: o nó ou a carteira respondeu de um jeito inesperado.';
  } on Exception {
    return 'Lightning: não consegui falar com o nó ou a carteira (endereço, porta, certificado ou rede).';
  }
}

/// The owner reviewed the change on screen and typed the PIN. Null = confirmed (the next sync answers `prepared`), else the
/// message to show. Wrong PINs are throttled by [tryPin] like everywhere else in the settings.
///
/// [change] is the id of the change the owner was LOOKING AT: if the staged one is another by the time the PIN is checked (the panel
/// took the first back and asked for a second), nothing is confirmed.
///
/// A change of the Lightning backend is confirmed only when no Lightning charge is open or recently expired (they are reconciled
/// against the backend that is configured), and only after the credentials proved to work; from then on the till opens no new
/// Lightning invoice ([lightningFenced]). The confirmation runs under [lnIssueLock], so an invoice being issued finishes first and is
/// then seen by the guard.
Future<String?> confirmStagedChange(
  AppDb db,
  String change,
  String pin,
  DateTime now, {
  Future<String?> Function(AppDb, String, DateTime) pinCheck =
      tryPin, // tests slip a change in while the PIN is checked
  SecretStore? store,
  Future<String?> Function(AppDb, SecretStore, Staged)? probe,
}) async {
  const moved = 'a troca mudou enquanto você olhava: revise de novo';
  final secrets = store ?? SecretStore();
  final s = await db.stagedChange();
  if (s == null || s.change != change) return moved;
  if (s.confirmed) return null;
  if (now.millisecondsSinceEpoch ~/ 1000 >= s.expiresAt) {
    await _dropStaged(db, secrets, s, reason: 'expired');
    await db.refreshReceivingView();
    return 'a troca venceu: peça de novo no painel';
  }
  if (s.ln != null) {
    final busy = await lnSwitchProblem(db);
    if (busy != null) return busy;
  }
  final wrong = await pinCheck(db, pin, now);
  if (wrong != null) return wrong;
  if (s.ln != null) {
    final bad = await (probe ?? probeStagedLightning)(db, secrets, s);
    if (bad != null) return bad;
  }
  // the PIN check and the probe took a moment: confirm only if it is STILL the change that was reviewed, and (for Lightning) with
  // nothing being issued and nothing open
  Future<String?> confirm() => db.transaction(() async {
    final current = await db.stagedChange();
    if (current == null || current.change != change) return moved;
    if (current.ln != null) {
      final busy = await lnSwitchProblem(db);
      if (busy != null) return busy;
    }
    current
      ..confirmed = true
      ..result = jsonEncode({'prepared': true, 'change': current.change, 'version': current.target});
    await db._stage(current);
    return null;
  });
  final result = s.ln != null ? await lnIssueLock.run(confirm) : await confirm();
  await db.refreshReceivingView();
  return result;
}

/// The owner does not want this change: it is dropped now, and refused to the relay on the next round.
Future<void> declineStagedChange(AppDb db, String change, {SecretStore? store}) async {
  final s = await db.stagedChange();
  if (s == null || s.confirmed || s.change != change) return;
  await _dropStaged(db, store ?? SecretStore(), s, reason: 'declined');
  await db.refreshReceivingView();
}

// ---- the commands -------------------------------------------------------------------------------------------------------------

typedef Answer = Future<void> Function(String status, Map<String, Object?> result);

/// What was kept of the last change applied here, or null.
Map<String, dynamic>? _last(String text) {
  try {
    final m = jsonDecode(text);
    return m is Map<String, dynamic> ? m : null;
  } on FormatException {
    return null;
  }
}

Map<String, dynamic>? _body(Command c) {
  try {
    final m = jsonDecode(c.payloadJson);
    return m is Map<String, dynamic> ? m : null;
  } on FormatException {
    return null;
  }
}

List<int>? _b64(Object? text) {
  if (text is! String) return null;
  try {
    return base64Url.decode(base64Url.normalize(text));
  } on FormatException {
    return null;
  }
}

/// One `receiving_*` command. Answers it when there is something to sign; otherwise returns and the relay offers it again.
Future<void> handleReceivingCommand(
  AppDb db,
  SecretStore store,
  Command c, {
  required String shop,
  required String install,
  required DateTime now,
  required Answer answer,
  Future<({String owner, bool executable})?> Function(String address)? solanaAccount,
  DeviceIdentity? dev,
}) async {
  Future<void> refuse(String reason) => answer('refused', {'reason': reason});
  final body = _body(c);
  final key = await pinnedPanelKey(store, shop);
  if (body == null) return refuse('malformed');
  if (key == null) return refuse('no_panel_key');
  final change = body['change'], base = body['base'], target = body['target'];
  if (change is! String || base is! int || target is! int || target != base + 1) return refuse('malformed');
  switch (c.kind) {
    case 'receiving_prepare':
      return _prepare(db, store, dev, body, key, change, base, target, shop, install, now, answer, solanaAccount);
    case 'receiving_commit':
      return _commit(db, store, body, key, change, base, target, shop, install, answer);
    case 'receiving_abort':
      return _abort(db, store, body, key, change, base, target, shop, install, answer);
    default:
      return refuse('unknown_kind');
  }
}

Future<void> _prepare(
  AppDb db,
  SecretStore store,
  DeviceIdentity? dev,
  Map<String, dynamic> body,
  List<int> key,
  String change,
  int base,
  int target,
  String shop,
  String install,
  DateTime now,
  Answer answer,
  Future<({String owner, bool executable})?> Function(String address)? solanaAccount,
) async {
  Future<void> refuse(String reason) => answer('refused', {'reason': reason});
  final secs = now.millisecondsSinceEpoch ~/ 1000;
  final buried = (await db._tombstones())[change];
  if (buried != null) return refuse(buried);
  final have = await db.stagedChange();
  final payload = body['payload'], actor = body['actor'], expiresAt = body['expires_at'], twofaAt = body['twofa_at'];
  final sealed = _b64(body['sealed']), sig = _b64(body['sig']);
  if (payload is! String || actor is! String || expiresAt is! int || twofaAt is! int || sealed == null || sig == null) {
    return refuse('malformed');
  }
  if (!await _panelSigned(
    key,
    prepareMessage(
      shop: shop,
      install: install,
      change: change,
      base: base,
      target: target,
      payload: payload,
      sealed: sealed,
      expiresAt: expiresAt,
      twofaAt: twofaAt,
      actor: actor,
    ),
    sig,
  )) {
    return refuse('bad_signature');
  }
  if (have != null && have.change == change) {
    // the same, signed command again: a confirmed change says so (the same text every time), a waiting one stays quiet
    if (have.payload != payload || have.base != base || have.target != target) return refuse('malformed');
    // the same change with other sealed bytes is not the same change
    if (have.sealedSha.isNotEmpty && have.sealedSha != sha256Hex(sealed)) return refuse('malformed');
    if (have.confirmed) return answer('applied', jsonDecode(have.result) as Map<String, Object?>);
    if (secs >= have.expiresAt) {
      await _dropStaged(db, store, have, reason: 'expired');
      await db.refreshReceivingView();
      return refuse('expired');
    }
    return;
  }
  if (secs >= expiresAt) return refuse('expired');
  if (expiresAt > secs + _maxAheadSecs) return refuse('malformed');
  if (base != await db.receivingVersion()) return refuse('version_mismatch');
  if (have != null && secs < have.expiresAt) return refuse('another_change_staged');
  final ({String polygon, String solana}) addresses;
  try {
    addresses = checkReceivingPayload(payload);
  } on SettingsError {
    return refuse('bad_payload');
  }
  final unsupported = await _unsupported(db, jsonDecode(payload) as Map);
  if (unsupported != null) return refuse(unsupported);
  // A Solana address has no checksum, and every future payment would go to it: before the owner is even asked, the address must be a
  // wallet that EXISTS on chain (a mistyped one never does) and that a key can sign for. The nodes being unreachable is not an
  // answer: nothing is staged and the relay offers the command again.
  if (addresses.solana.isNotEmpty && addresses.solana != await db.setting('stable.sol_shop_address', '')) {
    final ({String owner, bool executable})? account;
    try {
      account = await (solanaAccount ?? solanaAccountLookup ?? (a) => solanaAccountOf(db, a))(addresses.solana);
    } on Exception {
      return;
    }
    if (account == null) return refuse('solana_unknown_account');
    if (solWalletProblem(addresses.solana, account) != null) return refuse('solana_account');
  }
  // Lightning: open and check what was sealed for this device. No network yet: the first call out waits for the owner's PIN.
  final plan = await _lightningPlan(
    db,
    store,
    dev,
    backend: (jsonDecode(payload) as Map)['ln_backend'] as String,
    sealed: sealed,
    shop: shop,
    install: install,
    change: change,
    base: base,
    target: target,
    payload: payload,
  );
  if (plan.refusal != null) return refuse(plan.refusal!);
  final slots = <String, String>{};
  final secrets = plan.secrets;
  if (secrets != null) {
    // named for this prepare, not just this change: a re-issued prepare under an already-applied id must not write into a slot
    // a live setting still points at, which would change the backend without the owner's PIN
    final slotBase = '$change-${sha256Hex(sealed).substring(0, 32)}';
    if (secrets.backend == 'lnd') {
      slots['cert'] = lnSlotName(slotBase, 'cert');
      slots['macaroon'] = lnSlotName(slotBase, 'macaroon');
    } else {
      slots['uri'] = lnSlotName(slotBase, 'uri');
    }
  }
  if (have != null) await _dropStaged(db, store, have, reason: 'expired'); // an old staging that already expired
  try {
    if (secrets != null) {
      // new slots, named for this change: nothing live is touched until the commit points the settings at them
      if (secrets.backend == 'lnd') {
        await store.write(slots['cert']!, secrets.certPem);
        await store.write(slots['macaroon']!, secrets.macaroonHex);
      } else {
        await store.write(slots['uri']!, secrets.lndhubUri);
      }
    }
    await db._stage(
      Staged(
        change: change,
        base: base,
        target: target,
        payload: payload,
        actor: actor,
        expiresAt: expiresAt,
        sealedSha: sha256Hex(sealed),
        ln: plan.backend == null
            ? null
            : LnStage(
                backend: plan.backend!,
                host: secrets?.host ?? '',
                certFingerprint: secrets?.certFingerprint ?? '',
                rest: secrets?.rest ?? '',
                slots: slots,
              ),
      ),
    );
  } on Object {
    for (final name in slots.values) {
      await store.delete(name);
    }
    rethrow;
  }
  await db.refreshReceivingView();
  // no answer: the owner decides on the screen
}

// the whole commit runs under the issue lock: no invoice can slip between its guards and the switch, and the guards read the state of
// the moment they run, not the state from when the command arrived
Future<void> _commit(
  AppDb db,
  SecretStore store,
  Map<String, dynamic> body,
  List<int> key,
  String change,
  int base,
  int target,
  String shop,
  String install,
  Answer answer,
) => lnIssueLock.run(() => _commitNow(db, store, body, key, change, base, target, shop, install, answer));

Future<void> _commitNow(
  AppDb db,
  SecretStore store,
  Map<String, dynamic> body,
  List<int> key,
  String change,
  int base,
  int target,
  String shop,
  String install,
  Answer answer,
) async {
  Future<void> refuse(String reason) => answer('refused', {'reason': reason});
  final staged = await db.stagedChange();
  final sig = _b64(body['sig']);
  if (staged == null || staged.change != change) {
    // a lost answer: this very change is already live here. It is answered again only for a commit that VERIFIES against what
    // was kept of it (the hashes of the payload and of our answer), never for a bare mention of the id.
    final last = _last(await db.setting(_lastKey, ''));
    if (last != null &&
        last['change'] == change &&
        last['base'] == base &&
        last['target'] == target &&
        sig != null &&
        await _panelSigned(
          key,
          _commitText(
            shop,
            install,
            change,
            base,
            target,
            last['payload_sha'] as String,
            last['prepare_sha'] as String,
          ),
          sig,
        )) {
      return answer('applied', {'change': change, 'version': target});
    }
    return refuse('not_staged');
  }
  // the signature is over the payload and the hash of OUR answer, both rebuilt here from what this till staged: a commit meant for
  // another payload or another answer does not verify, so the hashes the command also carries need no separate comparison
  final prepareSha = sha256HexOfText(staged.result);
  if (!staged.confirmed ||
      staged.base != base ||
      staged.target != target ||
      sig == null ||
      !await _panelSigned(
        key,
        commitMessage(
          shop: shop,
          install: install,
          change: change,
          base: base,
          target: target,
          payload: staged.payload,
          prepareResultSha: prepareSha,
        ),
        sig,
      )) {
    return refuse('bad_commit');
  }
  // the staged change was checked when it arrived; it is checked again now, by today's rules, before it touches the settings
  final ({String polygon, String solana}) addresses;
  try {
    addresses = checkReceivingPayload(staged.payload);
  } on SettingsError {
    return refuse('bad_payload');
  }
  final unsupported = await _unsupported(db, jsonDecode(staged.payload) as Map);
  if (unsupported != null) return refuse(unsupported);
  // A Lightning change re-checks its guards HERE: the fence has kept new invoices out since the PIN, so a failure means something
  // opened outside it. Nothing half-applies: the change is refused, the staging stays, the owner sees why.
  final ln = staged.ln;
  // A change that only re-asserts a backend (no new secrets) has no guard of its own, so it must still find this till RUNNING that
  // backend: a local switch in Ajustes between prepare and commit would leave the panel believing a shop whose tills sell elsewhere.
  final wantBackend = (jsonDecode(staged.payload) as Map)['ln_backend'] as String? ?? '';
  if (ln == null && wantBackend.isNotEmpty && !await _lnRuns(db, wantBackend)) return refuse('ln_backend_changed');
  if (ln != null) {
    final busy = await lnSwitchProblem(db);
    if (busy != null) return refuse('ln_open_charge');
  }
  final pointerSettings = ['ln.tls_cert', 'ln.macaroon', 'ln.lndhub'];
  final oldPointers = {for (final k in pointerSettings) k: await db.setting(k, '')};
  Future<bool> apply() => db.transaction(() async {
    // same re-check the confirmation does: a prepare that replaced this staging mid-commit leaves the new one to its own commit
    final current = await db.stagedChange();
    if (current == null || current.change != change || current.sealedSha != staged.sealedSha) return false;
    if (addresses.polygon.isNotEmpty) await db.setSetting('stable.shop_address', addresses.polygon);
    // charges already open keep the address stored in them: only NEW ones use this one
    if (addresses.solana.isNotEmpty) await db.setSetting('stable.sol_shop_address', addresses.solana);
    if (ln != null) {
      // one switch of pointers: until this transaction either the old settings with their secrets or the new ones are live, never a mix
      await db.setSetting('ln.backend', ln.backend);
      if (ln.backend == 'lnd') await db.setSetting('ln.rest', ln.rest);
      for (final e in ln.slots.entries) {
        final setting = switch (e.key) {
          'cert' => 'ln.tls_cert',
          'macaroon' => 'ln.macaroon',
          'uri' => 'ln.lndhub',
          _ => null,
        };
        if (setting != null) await db.setSetting(setting, '$secretPrefix${e.value}');
      }
      // pointers the new backend will never read go with the switch, so the slots they hold can go with them
      for (final dead in switch (ln.backend) {
        'lnd' => const ['ln.lndhub'],
        'lndhub' => const ['ln.tls_cert', 'ln.macaroon'],
        _ => const ['ln.tls_cert', 'ln.macaroon', 'ln.lndhub'],
      }) {
        await db.deleteSetting(dead);
      }
      await bumpLnGeneration(db); // an open payment page reopens its backend on this number
    }
    await db.setSetting(_versionKey, '$target');
    await db.setSetting(
      _lastKey,
      jsonEncode({
        'change': change,
        'base': base,
        'target': target,
        'payload_sha': sha256HexOfText(staged.payload),
        'prepare_sha': prepareSha,
      }),
    );
    await db.deleteSetting(_stagedKey);
    return true;
  });
  if (!await apply()) return refuse('not_staged');
  if (ln != null) {
    // a slot's old credential goes once nothing points at it; fixed-name local secrets (ln.cert, ln.macaroon) are not slots and stay
    final live = {for (final k in pointerSettings) await db.setting(k, '')};
    await dropLnSlots(store, oldPointers.values.where((v) => !live.contains(v)));
  }
  await db.refreshReceivingView();
  return answer('applied', {'change': change, 'version': target});
}

Future<void> _abort(
  AppDb db,
  SecretStore store,
  Map<String, dynamic> body,
  List<int> key,
  String change,
  int base,
  int target,
  String shop,
  String install,
  Answer answer,
) async {
  final sig = _b64(body['sig']);
  final payloadSha = body['payload_sha256'];
  final staged = await db.stagedChange();
  // the abort names the payload by hash: signed over the same text the prepare carried, so it needs no staged copy to be checked
  // against anything but its own signature when nothing is staged (the id is buried either way)
  if (sig == null || payloadSha is! String) return answer('refused', {'reason': 'malformed'});
  final signed = await _panelSignedAbort(key, shop, install, change, base, target, payloadSha, sig);
  if (!signed) return answer('refused', {'reason': 'bad_signature'});
  if (staged != null && staged.change == change) await _dropStaged(db, store, staged, reason: 'canceled');
  await db._bury(change, 'canceled');
  await db.refreshReceivingView();
  return answer('applied', {'change': change});
}

/// The abort is signed over the payload's hash, which the command carries: `abortMessage` takes the text, so rebuild it from the hash.
Future<bool> _panelSignedAbort(
  List<int> key,
  String shop,
  String install,
  String change,
  int base,
  int target,
  String payloadSha,
  List<int> sig,
) => _panelSigned(key, 'ibirapay-recv-abort-v1\n$shop\n$install\n$change\n$base\n$target\n$payloadSha', sig);
