// Activating this till with the code the owner got from the store panel (Ajustes > Ativar PDV). The code is the credential: the
// device proves it holds its Ed25519 key, the relay binds it to a terminal of the shop and answers with the relay API key SEALED to
// the device's X25519 key (ephemeral X25519 + HKDF-SHA256 + ChaCha20-Poly1305, byte for byte the relay's src/enroll.rs; the
// cross-language vector is pinned in test/enroll_test.dart).
//
// Crash safety: the code, the relay and the installation are kept in the secret store BEFORE the call, and cleared only after the key
// is stored. If the answer is lost or the app dies in between, opening the screen again repeats the SAME call and the relay answers with
// the same ciphertext (until the key has been used once).
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:fixnum/fixnum.dart';
import 'package:grpc/grpc.dart';

import 'db.dart';
import 'gen/pdv.pbgrpc.dart';
import 'identity.dart';
import 'payment_provider.dart' show refProviderKey;
import 'secret_store.dart';
import 'stable_feed.dart' show RelayClient;
import 'sync.dart' show SyncLedger;

const _crockford = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

/// What the person typed, as the relay reads it: case, spaces and hyphens forgiven, O/I/L read as 0/1/1. Null unless 8 characters.
String? normalizeActivationCode(String typed) {
  final code = typed
      .split('')
      .where((c) => c.trim().isNotEmpty && c != '-')
      .map(
        (c) => switch (c.toUpperCase()) {
          'O' => '0',
          'I' || 'L' => '1',
          final other => other,
        },
      )
      .join();
  return code.length == 8 && code.split('').every(_crockford.contains) ? code : null;
}

String enrollMessage({
  required String code,
  required String installId,
  required List<int> signPublic,
  required List<int> sealPublic,
  required String serial,
  required int ts,
}) =>
    'ibirapay-enroll-v1\n${sha256HexOfText('ibirapay-code-v1\n$code')}\n$installId\n${hex(signPublic)}\n${hex(sealPublic)}\n'
    '${hex(utf8.encode(serial))}\n$ts';

List<int> uuidBytes(String uuid) {
  final h = uuid.replaceAll('-', '');
  if (h.length != 32) throw const FormatException('uuid');
  return [for (var i = 0; i < 32; i += 2) int.parse(h.substring(i, i + 2), radix: 16)];
}

/// shop || install || key, 16 bytes each: what the sealed blob is bound to.
List<int> sealContext(String shopId, String installId, String keyId) => [
  ...uuidBytes(shopId),
  ...uuidBytes(installId),
  ...uuidBytes(keyId),
];

const _enrollSealLabel = 'ibirapay-enroll-seal-v1\n';

/// Opens `ephemeral public (32) || nonce (12) || ciphertext + tag (16)` made for this device. Null when it is not for this
/// device/installation or was altered. [label] is the HKDF domain of the seal (the relay's activation seal, or the panel's
/// receiving seal, `ibirapay-recv-seal-v1\n`).
Future<List<int>?> openSealedBytes(
  DeviceIdentity dev,
  List<int> blob,
  List<int> context, {
  String label = _enrollSealLabel,
}) async {
  if (blob.length < 32 + 12 + 16) return null;
  final ephemeral = blob.sublist(0, 32), nonce = blob.sublist(32, 44);
  final body = blob.sublist(44, blob.length - 16), tag = blob.sublist(blob.length - 16);
  try {
    final shared = await dev.sharedSecret(ephemeral);
    final key = await Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(
      secretKey: shared,
      nonce: [...ephemeral, ...dev.sealPublic],
      info: [...utf8.encode(label), ...context],
    );
    return await Chacha20.poly1305Aead().decrypt(
      SecretBox(body, nonce: nonce, mac: Mac(tag)),
      secretKey: key,
      aad: context,
    );
  } on Exception {
    return null;
  }
}

/// [openSealedBytes] for the activation key: text.
Future<String?> openSealedKey(DeviceIdentity dev, List<int> blob, List<int> context) async {
  final clear = await openSealedBytes(dev, blob, context);
  if (clear == null) return null;
  try {
    return utf8.decode(clear);
  } on Exception {
    return null;
  }
}

class ActivationError implements Exception {
  ActivationError(this.message);
  final String message;
  @override
  String toString() => message;
}

typedef ActivationResult = ({String shop, String terminal, String scope});

/// The pending call kept across a crash: `{relay, code, install}`, or null.
Future<Map<String, String>?> pendingActivation(SecretStore store) async {
  final text = await store.read(pendingName);
  if (text == null) return null;
  try {
    final m = jsonDecode(text);
    if (m is Map && m['relay'] is String && m['code'] is String && m['install'] is String) {
      return {'relay': m['relay'] as String, 'code': m['code'] as String, 'install': m['install'] as String};
    }
  } on FormatException {
    // damaged: treated as none
  }
  return null;
}

const pendingName = 'device.enroll.pending';

String _human(GrpcError e, {required bool replacing}) => switch (e.code) {
  StatusCode.notFound =>
    replacing
        ? 'código inválido, vencido ou já usado: gere outro no painel (este aparelho já tem chave: o código precisa ser de "Trocar chave")'
        : 'código inválido, vencido ou já usado: gere outro no painel',
  StatusCode.resourceExhausted => 'muitas tentativas: espere alguns minutos',
  StatusCode.unauthenticated =>
    (e.message ?? '').contains('time outside')
        ? 'o relógio do aparelho está fora de hora: acerte a data e a hora'
        : 'a ativação foi recusada',
  StatusCode.failedPrecondition when (e.message ?? '').contains('activation_kind_mismatch') =>
    replacing ? 'este código é para um aparelho novo: no painel, use "Trocar chave" para este aparelho' : 'este código é para trocar a chave de um aparelho que já tem chave, e este não tem: gere um código de "Adicionar aparelho"',
  StatusCode.failedPrecondition =>
    'este aparelho já se reportou ao painel ou o painel não aceita a ativação: confirme-o pelo código de pareamento',
  StatusCode.permissionDenied => 'a loja está suspensa',
  _ => 'sem conexão com o servidor',
};

/// Activates this till. [send] makes the Enroll call (the real one, or a test's). Throws [ActivationError] with a sentence a person
/// can act on; the pending record is kept whenever the relay may have answered, and cleared once the key is stored.
Future<ActivationResult> activateDevice(
  AppDb db,
  SecretStore store, {
  required String relay,
  required String typedCode,
  required Future<EnrollResponse> Function(String relay, EnrollRequest) send,
  DateTime Function()? clock,
  String serial = '',
}) async {
  final code = normalizeActivationCode(typedCode);
  if (code == null) throw ActivationError('o código tem 8 letras e números');
  final uri = Uri.tryParse(relay);
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
    throw ActivationError('o endereço do relay precisa ser https://host');
  }
  final url = uri.toString();
  // a till that already works keeps talking to the SAME relay: the activation can only renew its key
  final current = await db.setting('relay.url', '');
  final hasKey = (await db.setting('relay.key_file', '')).isNotEmpty;
  if (hasKey && current.isNotEmpty && Uri.tryParse(current)?.origin != uri.origin) {
    throw ActivationError('este aparelho já usa outro relay: peça ao suporte IBIRAPAY');
  }
  // Same rule as Ajustes > Relay: a charge is reconciled through the relay identity it was created with, so the key is not
  // swapped while a USDT/USDC charge can still be paid. A DePix QR is the same case (review HIGH 11-17): the new key's
  // shop answer never includes the QR the old key created, and the customer would pay a QR this till cannot credit.
  if (hasKey) {
    final open = (await db.watchStableIds().first).length + (await db.openSolanaCharges()).length;
    if (open > 0) {
      throw ActivationError(
        '$open cobrança(s) USDT/USDC ainda podem ser pagas com a chave atual: conclua ou cancele essas vendas e espere 24 h após o '
        'vencimento antes de trocar a chave',
      );
    }
    final dpOpen = [
      ...await db.pending('pix'),
      ...await db.recentlyExpired('pix', since: const Duration(hours: 24)),
    ].where((p) => refProviderKey(p.ref) == 'dp').length;
    if (dpOpen > 0) {
      throw ActivationError(
        '$dpOpen cobrança(s) DePix ainda podem ser pagas com a chave atual: conclua ou cancele essas vendas antes de renovar a chave',
      );
    }
  }
  final DeviceIdentity dev;
  try {
    dev = await DeviceIdentity.load(store);
  } on DeviceKeysDamaged {
    throw ActivationError('as chaves deste aparelho estão danificadas: fale com o suporte IBIRAPAY');
  }
  final install = await db.installId();
  // kept BEFORE the call: a lost answer is repeated with the very same code
  await store.write(pendingName, jsonEncode({'relay': url, 'code': code, 'install': install}));
  final ts = ((clock ?? DateTime.now)().millisecondsSinceEpoch ~/ 1000);
  final sig = await dev.sign(
    enrollMessage(
      code: code,
      installId: install,
      signPublic: dev.signPublic,
      sealPublic: dev.sealPublic,
      serial: serial,
      ts: ts,
    ),
  );
  final EnrollResponse got;
  try {
    got = await send(
      url,
      EnrollRequest(
        code: code,
        installId: install,
        signPub: dev.signPublic,
        sealPub: dev.sealPublic,
        serial: serial,
        ts: Int64(ts),
        sig: sig,
        replacing: hasKey,
      ),
    );
  } on GrpcError catch (e) {
    // an answer from the relay that refuses is final; no answer at all may still have been processed, so the record stays
    const definite = {
      StatusCode.notFound,
      StatusCode.failedPrecondition,
      StatusCode.permissionDenied,
      StatusCode.resourceExhausted,
      StatusCode.unauthenticated,
    };
    if (definite.contains(e.code)) {
      await store.delete(pendingName);
    }
    throw ActivationError(_human(e, replacing: hasKey));
  }
  final key = await openSealedKey(dev, got.sealedKey, sealContext(got.shopId, install, got.keyId));
  if (key == null || !RegExp(r'^pdvk_[A-Za-z0-9_-]+$').hasMatch(key)) {
    await store.delete(pendingName);
    throw ActivationError('a resposta do relay não pôde ser aberta por este aparelho');
  }
  // a replacement can only come from the shop this till already belongs to
  final shop = await db.setting('identity.shop', '');
  if (hasKey && shop.isNotEmpty && got.shopId != shop) {
    await store.delete(pendingName);
    throw ActivationError('este código é de outra loja: este aparelho não foi alterado');
  }
  await store.write('relay.key', key);
  await db.setSetting('relay.url', url);
  await db.setSetting('relay.key_file', '${secretPrefix}relay.key');
  await db.transaction(() async {
    await db.setSetting('identity.shop', got.shopId);
    await db.setSetting('identity.state', 'bound');
    await db.setSetting('identity.registered', install);
  });
  await store.write('device.last_install', install);
  await store.delete(pendingName);
  return (shop: got.shopLabel, terminal: got.terminalLabel, scope: got.scope);
}

/// The real Enroll call.
Future<EnrollResponse> sendEnroll(String relay, EnrollRequest r) async {
  final client = RelayClient.anonymous(relay);
  try {
    return await client.enroll(r);
  } finally {
    await client.close();
  }
}
