// The relay pin: the till trusts Let's Encrypt's roots and nothing else. A refusal test against a self-signed server proves
// nothing (plain system trust refuses that too), so the proof here is a DELTA: hosts whose certificates are publicly trusted
// but chain to a non-Let's Encrypt CA are accepted by default trust and refused by relayCredentials.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart';
import 'package:ibirapay_pdv/gen/pdv.pb.dart';
import 'package:ibirapay_pdv/relay_trust.dart';
import 'package:ibirapay_pdv/stable_feed.dart';

/// Can [host]:[port] finish a TLS handshake under [context]? Null = the network itself failed (not a trust verdict).
Future<bool?> handshakes(SecurityContext context, String host, int port) async {
  try {
    final s = await SecureSocket.connect(host, port, context: context, supportedProtocols: ['h2'], timeout: const Duration(seconds: 10));
    s.destroy();
    return true;
  } on HandshakeException {
    return false;
  } on SocketException {
    return null;
  } on TimeoutException {
    return null;
  }
}

void main() {
  // sha256 of each root's DER, from letsencrypt.org/certificates (self-signed files), 2026-11-04
  const expected = {
    '96BCEC06264976F37460779ACF28C5A7CFE8A3C0AAE11A8FFCEE05C0BDDF08C6': 'ISRG Root X1',
    '69729B8E15A86EFC177A57AFB7171DFC64ADD28C2FCA8CF1507E34453CCB1470': 'ISRG Root X2',
    'E14FFCAD5B0025731006CAA43A121A22D8E9700F4FB9CF852F02A708AA5D5666': 'ISRG Root YE',
    'E57B7E6F150C419102E8D5C055729FF967B9D1A829BF00CEC89CA604EBF4A86F': 'ISRG Root YR',
  };

  test('the bundle is exactly the four Let\'s Encrypt roots', () async {
    final blocks = RegExp(r'-----BEGIN CERTIFICATE-----([^-]+)-----END CERTIFICATE-----').allMatches(relayRootsPem);
    final got = <String>{};
    for (final b in blocks) {
      final der = base64.decode(b.group(1)!.replaceAll(RegExp(r'\s'), ''));
      final h = await Sha256().hash(der);
      got.add(h.bytes.map((x) => x.toRadixString(16).padLeft(2, '0')).join().toUpperCase());
    }
    expect(got, expected.keys.toSet());
  });

  // google.com (GTS) and github.com (Sectigo/DigiCert) are publicly trusted and not Let's Encrypt.
  for (final host in ['www.google.com', 'github.com']) {
    test('$host: accepted by default trust, refused by the pin', () async {
      final byDefault = await handshakes(ChannelCredentials.secure().securityContext!, host, 443);
      if (byDefault == null) {
        markTestSkipped('offline: cannot reach $host');
        return;
      }
      expect(byDefault, isTrue, reason: 'control: default trust must accept a public CA, or this proves nothing');
      expect(await handshakes(relayCredentials.securityContext!, host, 443), isFalse);
    });
  }

  test('the real relay is accepted by the pin', () async {
    final ok = await handshakes(relayCredentials.securityContext!, 'relay.ibirapay.com', 7443);
    if (ok == null) {
      markTestSkipped('offline: cannot reach relay.ibirapay.com');
      return;
    }
    expect(ok, isTrue);
  });

  // The constants above are only worth something if both RelayClient constructors really use them.
  for (final (name, make) in <(String, RelayClient Function())>[
    ('anonymous', () => RelayClient.anonymous('https://www.google.com')),
    ('fromSettings', () => RelayClient.fromSettings('https://www.google.com', 'pdvk_test')),
  ]) {
    test('RelayClient.$name is pinned: a public non-Let\'s Encrypt host fails at the handshake', () async {
      final relay = make();
      try {
        await relay.enroll(EnrollRequest());
        fail('enroll to google.com must not succeed');
      } on GrpcError catch (e) {
        expect(e.code, StatusCode.unavailable);
        expect(e.message, contains('CERTIFICATE_VERIFY_FAILED'));
      } finally {
        await relay.close();
      }
    });
  }
}
