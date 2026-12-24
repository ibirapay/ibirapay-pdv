// The HTTP rails (LndHub wallet, quote proxy): the till trusts Let's Encrypt + Google Trust Services and nothing
// else. Same DELTA proof as relay_trust_test.dart: hosts whose certificates are publicly trusted but chain to a
// CA outside the two are accepted by default trust and refused by httpCaTrust.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/ca_trust.dart';
import 'package:ibirapay_pdv/lndhub.dart';
import 'package:ibirapay_pdv/relay_trust.dart';

/// Can [host]:[port] finish a TLS handshake under [context]? Null = the network itself failed (not a trust verdict).
Future<bool?> handshakes(SecurityContext context, String host, int port) async {
  try {
    final s = await SecureSocket.connect(host, port, context: context, timeout: const Duration(seconds: 10));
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
  // sha256 of each root's DER: LE from letsencrypt.org/certificates (2026-11-04), GTS from pki.goog/repository
  // (self-signed gtsr1.der/gtsr4.der, 2026-11-07).
  const expected = {
    '96BCEC06264976F37460779ACF28C5A7CFE8A3C0AAE11A8FFCEE05C0BDDF08C6': 'ISRG Root X1',
    '69729B8E15A86EFC177A57AFB7171DFC64ADD28C2FCA8CF1507E34453CCB1470': 'ISRG Root X2',
    'E14FFCAD5B0025731006CAA43A121A22D8E9700F4FB9CF852F02A708AA5D5666': 'ISRG Root YE',
    'E57B7E6F150C419102E8D5C055729FF967B9D1A829BF00CEC89CA604EBF4A86F': 'ISRG Root YR',
    'D947432ABDE7B7FA90FC2E6B59101B1280E0E1C7E4E40FA3C6887FFF57A7F4CF': 'GTS Root R1',
    '349DFA4058C5E263123B398AE795573C4E1313C83FE68F93556CD5E8031B3C7D': 'GTS Root R4',
  };

  test('the bundle is exactly the four Let\'s Encrypt roots plus the two GTS roots', () async {
    final got = <String>{};
    for (final pem in [relayRootsPem, gtsRootsPem]) {
      for (final b in RegExp(r'-----BEGIN CERTIFICATE-----([^-]+)-----END CERTIFICATE-----').allMatches(pem)) {
        final der = base64.decode(b.group(1)!.replaceAll(RegExp(r'\s'), ''));
        final h = await Sha256().hash(der);
        got.add(h.bytes.map((x) => x.toRadixString(16).padLeft(2, '0')).join().toUpperCase());
      }
    }
    expect(got, expected.keys.toSet());
  });

  test('the real HTTP rails are accepted: ibirapay.com (quote, LE) and pagcoin.org (LNbits, GTS)', () async {
    final ctx = httpCaTrust();
    for (final host in ['ibirapay.com', 'pagcoin.org']) {
      final ok = await handshakes(ctx, host, 443);
      if (ok == null) {
        markTestSkipped('offline: cannot reach $host');
        continue;
      }
      expect(ok, isTrue, reason: '$host is one of the till\'s own rails; the pin must not lock it out');
    }
  });

  // github.com (DigiCert/Sectigo) is publicly trusted but outside the two CAs: default trust accepts it, the pin refuses.
  test('github.com: accepted by default trust, refused by httpCaTrust', () async {
    final byDefault = await handshakes(SecurityContext(withTrustedRoots: true), 'github.com', 443);
    if (byDefault == null) {
      markTestSkipped('offline: cannot reach github.com');
      return;
    }
    expect(byDefault, isTrue, reason: 'control: default trust must accept a public CA, or this proves nothing');
    expect(await handshakes(httpCaTrust(), 'github.com', 443), isFalse);
  });

  // The bundle is only worth something if LndHubClient really uses it.
  test('LndHubClient is pinned: a public non-Let\'s-Encrypt non-GTS host fails at the handshake', () async {
    final c = LndHubClient.fromUri('lndhub://invoice:testkey@https://github.com/x/', windowSec: 3600);
    try {
      await c.createInvoice(21000, 'pin probe');
      fail('a call to github.com must not finish the handshake');
    } on HandshakeException catch (e) {
      expect(e.toString(), contains('CERTIFICATE_VERIFY_FAILED'));
    } finally {
      c.close();
    }
  });
}
