// Releasing payments from the till. A till activated with a panel code holds a relay key that may only SYNC. The owner releases
// it from the panel with a short code this screen shows: the till sends the relay only the hash of that code (signed by the device
// key), the owner types the code in the panel with a fresh 2FA, and the relay upgrades this same key. The code lives here and in
// the secret store only, for the 10 minutes the relay keeps the request.
import 'dart:math';

import 'package:fixnum/fixnum.dart';
import 'package:grpc/grpc.dart' show GrpcError, StatusCode;

import 'db.dart';
import 'gen/pdv.pb.dart';
import 'identity.dart';
import 'secret_store.dart';
import 'stable_feed.dart' show RelayClient;
import 'sync.dart' show SyncLedger;

/// The relay line this needs: the call, the hash of the key (part of what is signed) and how to close it.
typedef ReleaseLine = ({
  Future<RequestPaymentReleaseResponse> Function(RequestPaymentReleaseRequest) send,
  String bearerHash,
  Future<void> Function() close,
});

/// The code the owner types in the panel, and until when the relay keeps it.
typedef ReleaseCode = ({String code, DateTime expires});

const _codeName = 'device.release.code';
const _nextName = 'device.release.next';

/// Builds the line from the relay settings; null when the till has no relay key (nothing to release).
Future<ReleaseLine?> openReleaseLine(AppDb db) async {
  final url = await db.setting('relay.url', ''), keyRef = await db.setting('relay.key_file', '');
  if (url.isEmpty || keyRef.isEmpty) return null;
  final client = RelayClient.fromSettings(url, await secretText(SecretStore(), keyRef, 'relay.key_file'));
  return (send: client.requestPaymentRelease, bearerHash: client.bearerHash, close: client.close);
}

/// The code on screen, if the till asked for one for THIS installation and it has not expired.
Future<ReleaseCode?> shownRelease(AppDb db, SecretStore store, {DateTime? now}) async {
  final install = await db.setting('sync.install_id', '');
  final stored = await store.read(_codeName) ?? '';
  final prefix = '$install:';
  if (install.isEmpty || !stored.startsWith(prefix)) return null;
  final parts = stored.substring(prefix.length).split(':');
  // the code, then the expiry (an ISO time with colons of its own)
  if (parts.length < 2) return null;
  final expires = DateTime.tryParse(parts.skip(1).join(':'));
  if (expires == null || !expires.isAfter(now ?? DateTime.now())) return null;
  return (code: parts.first, expires: expires.toLocal());
}

/// Makes a new code and tells the relay its hash, signed with the device key. The code is proposed and kept BEFORE the call, so a
/// lost answer is repeated with the same code (the relay accepts an exact repeat) instead of leaving the screen and the relay with
/// different codes. A new code replaces the open one (the relay caps this at a few a day). GrpcError passes through.
Future<ReleaseCode> askRelease(AppDb db, SecretStore store, ReleaseLine line, {Random? random, DateTime? now}) async {
  final install = await db.installId();
  final dev = await DeviceIdentity.load(store);
  final proposed = await store.read(_nextName) ?? '';
  var code = proposed.startsWith('$install:') ? proposed.substring(install.length + 1) : '';
  if (code.isEmpty) {
    code = newPairCode(random);
    await store.write(_nextName, '$install:$code');
  }
  final release = releaseHash(install, code);
  final secs = (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
  final sig = await dev.sign(
    releaseMessage(installId: install, release: release, ts: secs, bearerHash: line.bearerHash),
  );
  final got = await line.send(
    RequestPaymentReleaseRequest(installId: install, releaseHash: release, ts: Int64(secs), sig: sig),
  );
  final expires = DateTime.parse(got.expiresAt).toUtc();
  await store.write(_codeName, '$install:$code:${expires.toIso8601String()}');
  await store.delete(_nextName);
  return (code: code, expires: expires.toLocal());
}

/// Forgets a code that is used or no longer wanted (the key is `full`).
Future<void> clearRelease(SecretStore store) async {
  await store.delete(_codeName);
  await store.delete(_nextName);
}

/// What went wrong, in words the owner can act on.
String releaseProblem(Object e) {
  if (e is! GrpcError) return 'sem conexão com o servidor';
  final m = e.message ?? '';
  if (e.code == StatusCode.unauthenticated && m.contains('time outside')) {
    return 'o relógio do aparelho está fora de hora: acerte a data e a hora';
  }
  return switch (m) {
    'already_full' => 'este aparelho já recebe pagamentos',
    'installation_not_active' => 'o aparelho ainda não está ligado ao painel: ative-o primeiro',
    'key_not_issued_by_activation' =>
      'a chave deste aparelho não veio de uma ativação: use Trocar chave no painel ou fale com o suporte IBIRAPAY',
    _ when e.code == StatusCode.resourceExhausted => 'muitos pedidos hoje: tente de novo amanhã',
    _ when e.code == StatusCode.unauthenticated => 'o painel não reconhece este aparelho: fale com o suporte IBIRAPAY',
    _ => '${e.codeName}: $m'.trim(),
  };
}
