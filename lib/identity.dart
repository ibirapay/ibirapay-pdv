// The identity of this DEVICE, apart from the identity of its data. Two key pairs made once and kept in the secret store
// (never in the database, never in a backup): Ed25519 to sign and X25519 to receive sealed material. The relay binds
// them to an installation (`install_id`, which stays tied to the data and changes on a restore) only when the owner
// types the pairing code this device shows. From then on the relay accepts a push or a pull of that installation only
// with this device's signature, so another key of the shop cannot speak for it.
//
// Every signed text is ASCII lines joined by "\n" with fixed-form fields, byte for byte the relay's (src/identity.rs);
// test/identity_test.dart pins the same signatures, hashes and fingerprint the relay's own test pins.
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart' show DartSha256;

import 'secret_store.dart';

const _crockford = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

/// The method names a device signs (the path gRPC puts on the wire).
const pushMethod = '/ibirapay.pdv.v1.PdvRelay/PushEvents';
const pullMethod = '/ibirapay.pdv.v1.PdvRelay/PullConfig';

String hex(List<int> bytes) => bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

Uint8List sha256(List<int> bytes) => Uint8List.fromList(const DartSha256().hashSync(bytes).bytes);

String sha256Hex(List<int> bytes) => hex(sha256(bytes));

String sha256HexOfText(String text) => sha256Hex(utf8.encode(text));

/// 8 Crockford characters (40 bits) from the platform's secure generator: what the owner types into the panel.
String newPairCode([Random? random]) {
  final r = random ?? Random.secure();
  return String.fromCharCodes([for (var i = 0; i < 8; i++) _crockford.codeUnitAt(r.nextInt(32))]);
}

/// What the till shows: `K7M2-9QPX`.
String showPairCode(String code) => code.length == 8 ? '${code.substring(0, 4)}-${code.substring(4)}' : code;

/// What the relay stores of the code: it never sees the code itself.
Uint8List pairHash(String installId, String code) => sha256(utf8.encode('ibirapay-pair-v1\n$installId\n$code'));

/// What the relay stores of the payment-release code: its own domain, so a pairing code's hash can never be replayed as one.
Uint8List releaseHash(String installId, String code) => sha256(utf8.encode('ibirapay-release-v1\n$installId\n$code'));

/// 5 groups of 4 Crockford characters from sha256(signPublic || sealPublic): the same text the panel lists.
String fingerprint(List<int> signPublic, List<int> sealPublic) {
  final d = sha256([...signPublic, ...sealPublic]);
  final out = StringBuffer();
  for (var i = 0; i < 20; i++) {
    final bit = i * 5, byte = bit ~/ 8, shift = bit % 8;
    final window = (d[byte] << 8) | d[byte + 1];
    if (i > 0 && i % 4 == 0) out.write('-');
    out.write(_crockford[(window >> (11 - shift)) & 0x1f]);
  }
  return out.toString();
}

String callMessage(String method, String installId, int ts, String bearerHash, List<int> request) =>
    'ibirapay-call-v2\n$method\n$installId\n$ts\n$bearerHash\n${sha256Hex(request)}';

String registerMessage({
  required String installId,
  required List<int> signPublic,
  required List<int> sealPublic,
  required String supersedes,
  required List<int> pair,
  required int ts,
  required String bearerHash,
}) =>
    'ibirapay-register-v1\n$installId\n${hex(signPublic)}\n${hex(sealPublic)}\n$supersedes\n${hex(pair)}\n$ts\n$bearerHash';

String refreshMessage({
  required String installId,
  required List<int> signPublic,
  required List<int> pair,
  required int ts,
  required String bearerHash,
}) => 'ibirapay-refresh-v1\n$installId\n${hex(signPublic)}\n${hex(pair)}\n$ts\n$bearerHash';

/// What the till signs to ask for a payment release (the relay's `release_message`): the installation, the hash of the code it
/// shows, the time and the hash of the key (so the request cannot move to another key).
String releaseMessage({
  required String installId,
  required List<int> release,
  required int ts,
  required String bearerHash,
}) => 'ibirapay-release-ask-v1\n$installId\n${hex(release)}\n$ts\n$bearerHash';

String ackMessage({
  required String shopId,
  required String installId,
  required String commandId,
  required String status,
  required String resultJson,
}) => 'ibirapay-ack-v1\n$shopId\n$installId\n$commandId\n$status\n${sha256HexOfText(resultJson)}';

/// The stored keys exist but cannot be read. They are NEVER replaced silently: a bound installation answers only to these
/// keys, so a fresh pair would lock the device out of its own history.
class DeviceKeysDamaged implements Exception {
  @override
  String toString() => 'as chaves deste aparelho estão danificadas';
}

class DeviceIdentity {
  DeviceIdentity._(this._sign, this._seal, this.signPublic, this.sealPublic);

  final SimpleKeyPair _sign;
  final SimpleKeyPair _seal;
  final Uint8List signPublic;
  final Uint8List sealPublic;

  /// Both seeds are ONE secret (`<base64 sign seed>:<base64 seal seed>`): one write makes both or neither.
  static const keysName = 'device.keys';

  /// The keys of this device, made on first use. They live in the secret store only.
  static Future<DeviceIdentity> load(SecretStore store, {Random? random}) async {
    final have = await store.read(keysName);
    if (have == null) {
      final r = random ?? Random.secure();
      List<int> fresh() => List<int>.generate(32, (_) => r.nextInt(256));
      final sign = fresh(), seal = fresh();
      await store.write(keysName, '${base64Encode(sign)}:${base64Encode(seal)}');
      return fromSeeds(sign, seal);
    }
    try {
      final parts = have.split(':');
      if (parts.length != 2) throw const FormatException('shape');
      final sign = base64Decode(parts[0]), seal = base64Decode(parts[1]);
      if (sign.length != 32 || seal.length != 32) throw const FormatException('length');
      return await fromSeeds(sign, seal);
    } on FormatException {
      throw DeviceKeysDamaged();
    }
  }

  static Future<DeviceIdentity> fromSeeds(List<int> signSeed, List<int> sealSeed) async {
    final sign = await Ed25519().newKeyPairFromSeed(signSeed);
    final seal = await X25519().newKeyPairFromSeed(sealSeed);
    return DeviceIdentity._(
      sign,
      seal,
      Uint8List.fromList((await sign.extractPublicKey()).bytes),
      Uint8List.fromList((await seal.extractPublicKey()).bytes),
    );
  }

  String get fingerprintText => fingerprint(signPublic, sealPublic);

  Future<Uint8List> sign(String message) async =>
      Uint8List.fromList((await Ed25519().sign(utf8.encode(message), keyPair: _sign)).bytes);

  /// `x-pdv-device` for one call: `v2.<install>.<ts>.<signature>` (base64url, no padding).
  Future<String> callHeader({
    required String method,
    required String installId,
    required String bearerHash,
    required List<int> request,
    required int ts,
  }) async {
    final sig = await sign(callMessage(method, installId, ts, bearerHash, request));
    return 'v2.$installId.$ts.${base64Url.encode(sig).replaceAll('=', '')}';
  }

  /// The X25519 secret this device agreed with [remotePublic] (the relay's ephemeral key): the start of opening sealed material.
  Future<SecretKey> sharedSecret(List<int> remotePublic) => X25519().sharedSecretKey(
    keyPair: _seal,
    remotePublicKey: SimplePublicKey(remotePublic, type: KeyPairType.x25519),
  );
}
