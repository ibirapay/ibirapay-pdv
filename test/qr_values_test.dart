import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/qr_values.dart';
import 'package:ibirapay_pdv/receiving.dart' show deviceQrText, panelKeyFromQr;

void main() {
  panelQrTests();
  const evm = '0x52908400098527886E0F7030069857D2E4169EE7';
  const usdt = '0xc2132D05D31c914a87C6611C10748AEb04B58e8F';
  const sol = '7EcDhSYGxXyscszYEp35KHN8vvw3svAuLKTzXwCFLtV';

  group('Polygon address', () {
    test('plain, EIP-681 and pay- links give the bare address', () {
      expect(evmAddressFromQr(' $evm\n'), evm);
      expect(evmAddressFromQr('ethereum:pay-$evm'), evm);
      expect(evmAddressFromQr('ETHEREUM:$evm'), evm);
      expect(evmAddressFromQr('ethereum:$evm@137'), evm);
      expect(evmAddressFromQr('ethereum:$evm?value=1'), evm, reason: 'native transfer: the target receives');
    });

    test('a token transfer link gives the recipient parameter, never the token contract', () {
      expect(evmAddressFromQr('ethereum:$usdt@137/transfer?address=$evm&uint256=1000000'), evm);
    });

    test('other chains, other functions and a transfer without its recipient are refused', () {
      for (final s in [
        'ethereum:$evm@1',
        'ethereum:$usdt@1/transfer?address=$evm',
        'ethereum:$usdt/transfer?address=$evm',
        'ethereum:$usdt@137/transfer?uint256=1',
        'ethereum:$usdt@137/transfer?address=nope',
        'ethereum:$usdt@137/approve?address=$evm&uint256=1',
        'ethereum:$usdt@137/transfer',
      ]) {
        expect(() => evmAddressFromQr(s), throwsA(isA<QrRefused>()), reason: s);
      }
    });

    test('anything else is not an address', () {
      for (final s in ['', '0x1234', '$evm$evm', 'ethereum:', 'https://x.org/$evm', sol]) {
        expect(evmAddressFromQr(s), isNull, reason: s);
      }
    });
  });

  group('Solana address', () {
    test('plain and Solana Pay links give the bare address', () {
      expect(solAddressFromQr(sol), sol);
      expect(solAddressFromQr('solana:$sol?amount=1&spl-token=Es9v'), sol);
    });

    test('an EVM address or text never fills the Solana field', () {
      for (final s in ['', evm, 'solana:', 'hello world', '${sol}0', sol.substring(0, 20)]) {
        expect(solAddressFromQr(s), isNull, reason: s);
      }
    });
  });

  group('Mercado Pago token', () {
    test('one clean line is taken, trimmed', () {
      const t = 'fake-access-token-for-tests-0123456789abcdef0123456789';
      expect(mpTokenFromQr('  $t \n'), t);
    });

    test('links, text with spaces and short strings are not tokens', () {
      for (final s in [
        '',
        'abc',
        'https://mercadopago.com.br/token/abcdefghijklmnop',
        'two words here but long enough',
      ]) {
        expect(mpTokenFromQr(s), isNull, reason: s);
      }
      expect(mpTokenFromQr('x' * 301), isNull);
    });

    test('a private key is refused with a reason, never filled; a seed has spaces so it is no token', () {
      expect(() => mpTokenFromQr('a' * 64), throwsA(isA<QrRefused>()));
      expect(mpTokenFromQr('${'abandon ' * 11}about'), isNull);
    });
  });

  group('lndconnect', () {
    String b64(List<int> b) => base64Url.encode(b).replaceAll('=', '');
    final cert = b64([1, 2, 3, 4, 5, 250, 251]);
    final mac = b64([0xde, 0xad, 0xbe, 0xef, 0x00, 0x0a]);

    test('fills URL, PEM certificate and hex macaroon', () {
      final c = lndConnectFromQr('lndconnect://node.example.org:8080?cert=$cert&macaroon=$mac')!;
      expect(c.rest, 'https://node.example.org:8080');
      expect(c.macaroonHex, 'deadbeef000a');
      final lines = c.certPem.split('\n');
      expect(lines.first, '-----BEGIN CERTIFICATE-----');
      expect(lines.last, '-----END CERTIFICATE-----');
      expect(base64.decode(lines.sublist(1, lines.length - 1).join()), [1, 2, 3, 4, 5, 250, 251]);
    });

    test('an IPv6 host keeps its brackets', () {
      final c = lndConnectFromQr('lndconnect://[fd00::1]:8080?cert=$cert&macaroon=$mac')!;
      expect(c.rest, 'https://[fd00::1]:8080');
    });

    test('the gRPC port is refused by name: the PDV talks REST', () {
      expect(
        () => lndConnectFromQr('lndconnect://node:10009?cert=$cert&macaroon=$mac'),
        throwsA(isA<QrRefused>().having((e) => e.message, 'message', contains('10009'))),
      );
    });

    test('missing port, certificate or macaroon is refused', () {
      for (final s in [
        'lndconnect://node?cert=$cert&macaroon=$mac',
        'lndconnect://node:8080?macaroon=$mac',
        'lndconnect://node:8080?cert=$cert',
        'lndconnect://node:8080?cert=%%%&macaroon=$mac',
      ]) {
        expect(() => lndConnectFromQr(s), throwsA(isA<QrRefused>()), reason: s);
      }
    });

    test('other QRs are not lndconnect', () {
      for (final s in ['', 'lndhub://invoice:k@https://h', 'https://node:8080', evm]) {
        expect(lndConnectFromQr(s), isNull, reason: s);
      }
    });
  });

  group('Wi-Fi', () {
    test('WPA network', () {
      final w = wifiFromQr('WIFI:T:WPA;S:Loja Centro;P:segredo123;;')!;
      expect((w.ssid, w.password, w.security, w.hidden), ('Loja Centro', 'segredo123', WifiSecurity.wpa2, false));
    });

    test('WPA3, hidden flag and an open network', () {
      final w3 = wifiFromQr('WIFI:T:SAE;S:a;P:12345678;H:true;;')!;
      expect((w3.security, w3.hidden), (WifiSecurity.wpa3, true));
      final open = wifiFromQr('WIFI:T:nopass;S:Cafe;;')!;
      expect((open.security, open.password), (WifiSecurity.open, ''));
    });

    test('escaped separators and quoted hex-looking values', () {
      final w = wifiFromQr(r'WIFI:T:WPA;S:a\;b\:c\\d;P:"12345678";;')!;
      expect(w.ssid, r'a;b:c\d');
      expect(w.password, '12345678');
    });

    test('field order does not matter and a missing final ;; is tolerated', () {
      final w = wifiFromQr('wifi:P:segredo123;T:WPA;S:x')!;
      expect((w.ssid, w.password), ('x', 'segredo123'));
    });

    test('EAP, WEP and bad passwords are refused with a reason', () {
      for (final s in [
        'WIFI:T:WPA2-EAP;S:corp;P:x;;',
        'WIFI:T:WEP;S:old;P:abcde;;',
        'WIFI:T:WPA;S:x;P:short;;',
        'WIFI:T:WPA;S:x;;',
      ]) {
        expect(() => wifiFromQr(s), throwsA(isA<QrRefused>()), reason: s);
      }
    });

    test('no name, or not a Wi-Fi QR, is not recognised', () {
      for (final s in ['', 'WIFI:T:WPA;P:12345678;;', 'https://wifi.example', evm]) {
        expect(wifiFromQr(s), isNull, reason: s);
      }
    });
  });
}

// The panel's key QR and the till's fingerprint QR (receiving.dart): a scan only fills a field.
void panelQrTests() {
  const shop = '11111111-1111-4111-8111-111111111111';
  final key = 'ibirapay-panel-key-v1:$shop:${'ab' * 32}';

  group('panel key QR', () {
    test('the key text gives itself, whitespace trimmed', () {
      expect(panelKeyFromQr(' $key\n', shop), key);
      expect(panelKeyFromQr(key, shop.toUpperCase()), key, reason: 'the shop id is compared in lower case');
    });

    test('other QR codes are not recognised, and the key of another shop is refused in words', () {
      for (final s in [
        '',
        'https://ibirapay.com/',
        '0x52908400098527886E0F7030069857D2E4169EE7',
        'ibirapay-panel-key-v1:nope',
      ]) {
        expect(panelKeyFromQr(s, shop), isNull, reason: s);
      }
      expect(
        () => panelKeyFromQr(key, '22222222-2222-4222-8222-222222222222'),
        throwsA(isA<QrRefused>().having((e) => e.message, 'message', contains('outra loja'))),
      );
    });
  });

  test('the fingerprint QR carries the installation and the fingerprint, in the form the panel reads', () {
    expect(deviceQrText('inst-1', 'ABCD-EFGH-JKMN-PQRS-TVWX'), 'ibirapay-device-v1:inst-1:ABCD-EFGH-JKMN-PQRS-TVWX');
  });
}
