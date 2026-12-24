// Synthetic Lightning credentials for tests: an LND v2 macaroon builder (no real key behind it), a self-signed certificate, and the
// panel's side of the receiving seal (the till's `openRecvSealed` is the other half).
import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:ibirapay_pdv/identity.dart';
import 'package:ibirapay_pdv/ln_credentials.dart' show recvSealLabel;

List<int> _varint(int n) {
  final out = <int>[];
  while (true) {
    final low = n & 0x7f;
    n >>= 7;
    if (n == 0) return [...out, low];
    out.add(low | 0x80);
  }
}

List<int> _field(int tag, List<int> data) => [..._varint(tag), ..._varint(data.length), ...data];

/// A macaroon in LND's binary layout with these operations; [caveat] adds a first-party caveat, [trailing] extra bytes at the end.
List<int> lnTestMacaroon(List<(String, List<String>)> ops, {bool caveat = false, List<int> trailing = const []}) {
  final id = <int>[
    3,
    ..._field(1 << 3 | 2, List.filled(16, 7)),
    ..._field(2 << 3 | 2, [0]),
  ];
  for (final (entity, actions) in ops) {
    final op = <int>[
      ..._field(1 << 3 | 2, utf8.encode(entity)),
      for (final a in actions) ..._field(2 << 3 | 2, utf8.encode(a)),
    ];
    id.addAll(_field(3 << 3 | 2, op));
  }
  return [
    2,
    ..._field(2, id),
    0,
    if (caveat) ..._field(2, utf8.encode('time-before 2099-01-01T00:00:00Z')),
    if (caveat) 0,
    0,
    ..._field(6, List.filled(32, 9)),
    ...trailing,
  ];
}

List<int> lnInvoiceMacaroon() => lnTestMacaroon([
  ('invoices', ['read', 'write']),
  ('info', ['read']),
]);

String hexOf(List<int> bytes) => bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

const lnTestRest = 'https://node.example.com:8080';

/// A real self-signed certificate (CN node.example.com), generated once.
const lnTestCertPem = '''-----BEGIN CERTIFICATE-----
MIIBqTCCAU6gAwIBAgIUGhMr0cFhH/kcOkJCoQrWzL/DYhkwCgYIKoZIzj0EAwIw
GzEZMBcGA1UEAwwQbm9kZS5leGFtcGxlLmNvbTAeFw0yNjExMDYwMjU2MzVaFw0z
NjExMDMwMjU2MzVaMBsxGTAXBgNVBAMMEG5vZGUuZXhhbXBsZS5jb20wWTATBgcq
hkjOPQIBBggqhkjOPQMBBwNCAARzADmEL3hb+wQEYGdmoXoWgnMkhu4D6fQ82DjV
PP7dzmh+eI6pgyqbNd5yIj2dW3UZGnEFvR5MMt0x/S4uD3cwo3AwbjAdBgNVHQ4E
FgQUrGU/V0bZZ840xzvCzuPkCxJerDkwHwYDVR0jBBgwFoAUrGU/V0bZZ840xzvC
zuPkCxJerDkwDwYDVR0TAQH/BAUwAwEB/zAbBgNVHREEFDASghBub2RlLmV4YW1w
bGUuY29tMAoGCCqGSM49BAMCA0kAMEYCIQCacrtMzwIU4QrNlnNNxuNh2zBXxT0r
TaK7sV1qev47rwIhAPD3JuWqL8EyKGLTJ6ebxTCpGb0NQXg4YO++BKHNVtoY
-----END CERTIFICATE-----''';

String lnTestPlaintext({String rest = lnTestRest, String? macaroonHex}) => jsonEncode({
  'v': 1,
  'lnd': {'rest': rest, 'cert_pem': lnTestCertPem, 'macaroon_hex': macaroonHex ?? hexOf(lnInvoiceMacaroon())},
});

/// `ephemeral public (32) || nonce (12) || ciphertext || tag (16)` made for [dev], as the panel does.
Future<List<int>> sealForDevice(DeviceIdentity dev, String plaintext, List<int> context) async {
  final x = X25519();
  final eph = await x.newKeyPair();
  final ephPublic = (await eph.extractPublicKey()).bytes;
  final shared = await x.sharedSecretKey(
    keyPair: eph,
    remotePublicKey: SimplePublicKey(dev.sealPublic, type: KeyPairType.x25519),
  );
  final key = await Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(
    secretKey: shared,
    nonce: [...ephPublic, ...dev.sealPublic],
    info: [...utf8.encode(recvSealLabel), ...context],
  );
  final nonce = List.generate(12, (_) => Random.secure().nextInt(256));
  final box = await Chacha20.poly1305Aead().encrypt(utf8.encode(plaintext), secretKey: key, nonce: nonce, aad: context);
  return [...ephPublic, ...nonce, ...box.cipherText, ...box.mac.bytes];
}
