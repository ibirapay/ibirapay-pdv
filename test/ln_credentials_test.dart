import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/ln_credentials.dart';

import 'ln_test_support.dart';

void main() {
  group('macaroonProblem (what the till lets a macaroon do)', () {
    test('an invoice macaroon passes', () => expect(macaroonProblem(lnInvoiceMacaroon()), isNull));

    test('a macaroon that can do more, or not enough, or that expires, is refused with words', () {
      expect(
        macaroonProblem(
          lnTestMacaroon([
            ('*', ['*']),
          ]),
        ),
        contains('pode mais'),
        reason: 'entity * = admin',
      );
      expect(
        macaroonProblem(
          lnTestMacaroon([
            ('offchain', ['write']),
          ]),
        ),
        contains('tirar dinheiro'),
        reason: 'a macaroon that can pay',
      );
      expect(
        macaroonProblem(
          lnTestMacaroon([
            ('invoices', ['read']),
            ('info', ['read']),
          ]),
        ),
        contains('invoices:write'),
      );
      expect(
        macaroonProblem(
          lnTestMacaroon([
            ('invoices', ['read', 'write']),
          ], caveat: true),
        ),
        contains('caveats'),
      );
      expect(macaroonProblem([...lnInvoiceMacaroon(), 1]), contains('Não consegui ler'));
      expect(macaroonProblem(const [1, 2, 3]), contains('Não consegui ler'));
    });
  });

  group('parseLnSecrets', () {
    List<int> bytes(String text) => utf8.encode(text);

    test('an LND blob is read, with the host and the certificate fingerprint to show', () {
      final s = parseLnSecrets('lnd', bytes(lnTestPlaintext()));
      expect(s.rest, lnTestRest);
      expect(s.host, 'node.example.com:8080');
      expect(s.certFingerprint, matches(RegExp(r'^[0-9A-F]{4}( [0-9A-F]{4}){3}$')));
    });

    test('a non-https url and an admin-style macaroon are refused', () {
      expect(
        () => parseLnSecrets('lnd', bytes(lnTestPlaintext(rest: 'http://node.example.com:8080'))),
        throwsA(isA<LnCredentialError>()),
      );
      final admin = hexOf(
        lnTestMacaroon([
          ('*', ['*']),
        ]),
      );
      expect(
        () => parseLnSecrets('lnd', bytes(lnTestPlaintext(macaroonHex: admin))),
        throwsA(isA<LnCredentialError>()),
      );
    });
  });
}
