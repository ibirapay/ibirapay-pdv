import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/lightning.dart';
import 'package:ibirapay_pdv/lndhub.dart';

/// A local stand-in for LNbits' lndhub extension, with the answers the live pagcoin.org instance gives (checked 10-26):
/// auth -> access_token, getinfo -> alias, addinvoice -> payment_request + hash, getuserinvoices -> list with ispaid.
void main() {
  late HttpServer server;
  late String uri;
  var logins = 0;
  var rejectNextToken = false;
  var older = <Map<String, Object>>[]; // history behind the three newest invoices, per test
  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final invoices = <Map<String, Object>>[
    {'payment_hash': 'aa', 'ispaid': true, 'timestamp': now - 10},
    {'payment_hash': 'bb', 'ispaid': false, 'timestamp': now - 10},
    {'payment_hash': 'cc', 'ispaid': false, 'timestamp': now - 3600}, // unpaid and older than the window
  ];

  setUp(() async {
    logins = 0;
    rejectNextToken = false;
    older = [];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      final body = await utf8.decoder.bind(req).join();
      Future<void> json(int status, Object data) async {
        req.response
          ..statusCode = status
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(data));
        await req.response.close();
      }

      final auth = req.headers.value('authorization');
      if (req.uri.path == '/lndhub/ext/auth') {
        final m = jsonDecode(body) as Map;
        if (m['login'] != 'invoice' || m['password'] != 'k3y') return json(401, {'detail': 'nope'});
        logins++;
        return json(200, {'access_token': 'tok$logins', 'refresh_token': 'r'});
      }
      if (auth != 'Bearer tok$logins' || rejectNextToken) {
        rejectNextToken = false;
        return json(401, {'detail': 'token'});
      }
      switch (req.uri.path) {
        case '/lndhub/ext/getinfo':
          return json(200, {'alias': 'pagcoin'});
        case '/lndhub/ext/addinvoice':
          return json(200, {'payment_request': 'lnbc1test', 'hash': 'dd', 'r_hash': {'type': 'Buffer', 'data': []}});
        case '/lndhub/ext/getuserinvoices':
          // LNbits pages the history newest first: limit (max 200) and offset
          final limit = int.parse(req.uri.queryParameters['limit'] ?? '20');
          final offset = int.parse(req.uri.queryParameters['offset'] ?? '0');
          return json(200, [...invoices, ...older].skip(offset).take(limit).toList());
        default:
          return json(404, {'detail': 'Not Found'});
      }
    });
    uri = 'lndhub://invoice:k3y@http://${server.address.host}:${server.port}/lndhub/ext/';
  });

  tearDown(() => server.close(force: true));

  test('the URI is validated: https only, and only the invoice key', () {
    expect(LndHubClient.validUri('lndhub://invoice:abc@https://pagcoin.org/lndhub/ext/'), isTrue);
    expect(LndHubClient.validUri('lndhub://invoice:abc@http://pagcoin.org/lndhub/ext/'), isFalse, reason: 'password in clear');
    expect(
      LndHubClient.validUri('lndhub://invoice:abc@http://127.0.0.1:5000/lndhub/ext/'),
      isFalse,
      reason: 'any Android app can listen on loopback',
    );
    expect(LndHubClient.uriProblem('lndhub://admin:abc@https://pagcoin.org/lndhub/ext/'), contains('admin'));
    expect(
      () => LndHubClient.fromUri('lndhub://admin:abc@https://pagcoin.org/lndhub/ext/', windowSec: 300),
      throwsA(isA<LnError>()),
      reason: 'the admin key can pay out: the till never holds it',
    );
    expect(LndHubClient.validUri('lndhub://invoice@https://pagcoin.org/'), isFalse, reason: 'no password');
    expect(LndHubClient.validUri('https://pagcoin.org/lndhub/ext/'), isFalse, reason: 'not a lndhub URI');
  });

  test('alias: logs in, then reads getinfo', () async {
    final hub = LndHubClient.fromUri(uri, windowSec: 300, testLoopback: true);
    addTearDown(hub.close);
    expect(await hub.alias(), 'pagcoin');
    expect(logins, 1);
  });

  test('a wrong password is refused, and the message does not repeat it', () async {
    final hub = LndHubClient.fromUri(uri.replaceFirst('k3y', 'wrong'), windowSec: 300, testLoopback: true);
    addTearDown(hub.close);
    await expectLater(
      hub.alias(),
      throwsA(isA<LnError>().having((e) => e.message, 'message', allOf(contains('login ou senha'), isNot(contains('wrong'))))),
    );
  });

  test('createInvoice returns the hash and the bolt11', () async {
    final hub = LndHubClient.fromUri(uri, windowSec: 300, testLoopback: true);
    addTearDown(hub.close);
    final inv = await hub.createInvoice(1000, 'venda 1');
    expect(inv.hashHex, 'dd');
    expect(inv.bolt11, 'lnbc1test');
  });

  test('invoiceState: paid is SETTLED, recent unpaid is OPEN, old unpaid is CANCELED', () async {
    final hub = LndHubClient.fromUri(uri, windowSec: 300, testLoopback: true);
    addTearDown(hub.close);
    expect(await hub.invoiceState('aa'), 'SETTLED');
    expect(await hub.invoiceState('bb'), 'OPEN');
    expect(await hub.invoiceState('cc'), 'CANCELED');
  });

  test('an invoice missing from the list is a retry, never a cancel', () async {
    final hub = LndHubClient.fromUri(uri, windowSec: 300, testLoopback: true);
    addTearDown(hub.close);
    await expectLater(
      hub.invoiceState('zz'),
      throwsA(isA<LnError>().having((e) => e, 'type', isNot(isA<LnNotFound>()))),
    );
  });

  test('an expired token logs in once more and the call succeeds', () async {
    final hub = LndHubClient.fromUri(uri, windowSec: 300, testLoopback: true);
    addTearDown(hub.close);
    expect(await hub.alias(), 'pagcoin');
    rejectNextToken = true; // the server refuses the next call once, as an expired token would
    expect(await hub.alias(), 'pagcoin');
    expect(logins, 2);
  });

  test('an invoice behind the newest page is found by walking the history (paid while the till was off)', () async {
    older = [
      for (var i = 0; i < 400; i++) {'payment_hash': 'old$i', 'ispaid': false, 'timestamp': now - 7200},
      {'payment_hash': 'paid-long-ago', 'ispaid': true, 'timestamp': now - 9000},
    ];
    final hub = LndHubClient.fromUri(uri, windowSec: 300, testLoopback: true);
    addTearDown(hub.close);
    expect(await hub.invoiceState('paid-long-ago'), 'SETTLED');
    await expectLater(
      hub.invoiceState('never-issued'),
      throwsA(isA<LnError>().having((e) => e, 'type', isNot(isA<LnNotFound>()))),
      reason: 'missing from the whole history is a retry, never a cancel',
    );
  });

  test('findInPages walks from startOffset and stops at a short page', () async {
    final asked = <int>[];
    Future<List<int>> page(int offset) async {
      asked.add(offset);
      return [for (var i = offset; i < offset + 10 && i < 25; i++) i];
    }

    expect(await findInPages(page, 10, (i) => i == 23), 23);
    expect(asked, [0, 10, 20]);
    asked.clear();
    expect(await findInPages(page, 10, (i) => i == 99, startOffset: 10), isNull);
    expect(asked, [10, 20], reason: 'page 20 has 5 items: the history ends there');
  });
}
