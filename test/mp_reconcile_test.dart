// Characterization of how the till settles, expires and cancels Mercado Pago charges (reconcilePending,
// cancelPayment) against a loopback fake of the API. Written BEFORE the provider-interface refactor:
// it must pass on the old code and on the new one, with the same refs (`mp:`, `mpcard:`, `mptap:`).
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/mercadopago.dart';
import 'package:ibirapay_pdv/payment_page.dart';

import 'shift_helper.dart';

/// Answers `METHOD path?query` with a canned (status, json); anything unlisted is a 500 so a stray call is loud.
class _Mp {
  final answers = <String, (int, Object)>{};
  final calls = <String>[];
  late final HttpServer server;

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      final key = '${req.method} ${req.uri.path}${req.uri.hasQuery ? '?${req.uri.query}' : ''}';
      await req.drain<void>();
      calls.add(key);
      final a = answers[key] ?? (500, {'message': 'unexpected $key'});
      req.response.statusCode = a.$1;
      req.response.headers.contentType = ContentType.json;
      req.response.write(jsonEncode(a.$2));
      await req.response.close();
    });
  }

  Uri get base => Uri.parse('http://127.0.0.1:${server.port}/');
  Future<void> stop() => server.close(force: true);
}

void main() {
  late AppDb db;
  late _Mp api;
  late MercadoPagoPix mp;

  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    await openTestShift(db);
    api = _Mp();
    await api.start();
    mp = MercadoPagoPix.fromToken('tok', base: api.base);
  });
  tearDown(() async {
    mp.close();
    await api.stop();
    await db.close();
  });

  var n = 0;
  Future<int> pending(String rail, String ref, {int cents = 500, Duration age = Duration.zero}) async {
    final p = await db.saveProduct(ProductsCompanion.insert(code: 'P${n++}', name: 'P', priceCents: cents));
    final sale = await db.openSale([CartLine(product: p, qtyMilli: 1000, totalCents: cents)]);
    return db.addPayment(
      PaymentsCompanion.insert(
        saleId: sale,
        rail: rail,
        amountCents: cents,
        status: const Value('pending'),
        ref: Value(ref),
        createdAt: Value(DateTime.now().subtract(age)),
      ),
    );
  }

  Future<Payment> row(int id) => (db.select(db.payments)..where((p) => p.id.equals(id))).getSingle();
  final pastWindow = qrWindow + const Duration(seconds: 30);
  final pastGrace = qrWindow + mpGrace + const Duration(seconds: 30);

  group('Pix order (mp:)', () {
    test('a processed order settles the row and claims the order id', () async {
      final id = await pending('pix', 'mp:ORD1');
      api.answers['GET /v1/orders/ORD1'] = (200, {'status': 'processed'});
      await reconcilePending(db, mp);
      final p = await row(id);
      expect(p.status, 'settled');
      expect(p.extId, 'ORD1');
    });

    test('still waiting inside the QR window: stays pending, nothing cancelled', () async {
      final id = await pending('pix', 'mp:ORD1');
      api.answers['GET /v1/orders/ORD1'] = (200, {'status': 'action_required'});
      await reconcilePending(db, mp);
      expect((await row(id)).status, 'pending');
      expect(api.calls.where((c) => c.startsWith('POST')), isEmpty);
    });

    test('past the window the till cancels the order and expires the row only once MP confirms', () async {
      final id = await pending('pix', 'mp:ORD1', age: pastWindow);
      api.answers['POST /v1/orders/ORD1/cancel'] = (200, {'status': 'canceled'});
      await reconcilePending(db, mp);
      expect((await row(id)).status, 'expired');
    });

    test('paid while being cancelled: MP refuses the cancel, the row settles', () async {
      final id = await pending('pix', 'mp:ORD1', age: pastWindow);
      api.answers['POST /v1/orders/ORD1/cancel'] = (409, {'message': 'already processed'});
      api.answers['GET /v1/orders/ORD1'] = (200, {'status': 'processed'});
      await reconcilePending(db, mp);
      expect((await row(id)).status, 'settled');
    });

    test('an unexpected status (refund) is an error and the row stays pending', () async {
      final id = await pending('pix', 'mp:ORD1');
      api.answers['GET /v1/orders/ORD1'] = (200, {'status': 'refunded'});
      await expectLater(reconcilePending(db, mp), throwsA(isA<PixError>()));
      expect((await row(id)).status, 'pending');
    });

    test('one order id never pays two rows', () async {
      final a = await pending('pix', 'mp:ORD1');
      final b = await pending('pix', 'mp:ORD1');
      api.answers['GET /v1/orders/ORD1'] = (200, {'status': 'processed'});
      await reconcilePending(db, mp);
      final states = [(await row(a)).status, (await row(b)).status]..sort();
      expect(states, ['pending', 'settled']);
    });

    test('only the asked sale is checked when saleId is given', () async {
      final a = await pending('pix', 'mp:ORD1');
      final b = await pending('pix', 'mp:ORD2');
      api.answers['GET /v1/orders/ORD1'] = (200, {'status': 'processed'});
      api.answers['GET /v1/orders/ORD2'] = (200, {'status': 'processed'});
      await reconcilePending(db, mp, saleId: (await row(a)).saleId);
      expect((await row(a)).status, 'settled');
      expect((await row(b)).status, 'pending');
    });
  });

  group('card link (mpcard:)', () {
    const ref = 'mpcard:PREF1:EXT1';
    String search(String ext) => 'GET /v1/payments/search?external_reference=$ext';

    test('an approved payment of the exact amount settles, takes the payment id and the card rail', () async {
      final id = await pending('card_credit', ref);
      api.answers[search('EXT1')] = (
        200,
        {
          'results': [
            {'id': 9001, 'status': 'approved', 'transaction_amount': 5.0, 'payment_type_id': 'debit_card'},
          ],
        },
      );
      await reconcilePending(db, mp);
      final p = await row(id);
      expect(p.status, 'settled');
      expect(p.rail, 'card_debit', reason: 'the rail follows what the customer really used');
      expect(p.ref, '$ref:9001');
      expect(p.extId, '9001');
    });

    test('approved with another amount is an error and never settles', () async {
      final id = await pending('card_credit', ref);
      api.answers[search('EXT1')] = (
        200,
        {
          'results': [
            {'id': 9001, 'status': 'approved', 'transaction_amount': 4.99, 'payment_type_id': 'credit_card'},
          ],
        },
      );
      await expectLater(reconcilePending(db, mp), throwsA(isA<PixError>()));
      expect((await row(id)).status, 'pending');
    });

    test('window over with nothing in process expires; with a payment in process it waits', () async {
      final idle = await pending('card_credit', ref, age: pastGrace);
      api.answers[search('EXT1')] = (200, {'results': <Object>[]});
      await reconcilePending(db, mp);
      expect((await row(idle)).status, 'expired');

      final busy = await pending('card_credit', 'mpcard:PREF2:EXT2', age: pastGrace);
      api.answers[search('EXT2')] = (
        200,
        {
          'results': [
            {'id': 9002, 'status': 'in_process', 'transaction_amount': 5.0},
          ],
        },
      );
      await reconcilePending(db, mp);
      expect((await row(busy)).status, 'pending');
    });

    test('inside the window with no payment yet: pending', () async {
      final id = await pending('card_credit', ref);
      api.answers[search('EXT1')] = (200, {'results': <Object>[]});
      await reconcilePending(db, mp);
      expect((await row(id)).status, 'pending');
    });
  });

  group('Tap (mptap:)', () {
    const recent = 'GET /v1/payments/search?sort=date_created&criteria=desc&limit=30';
    Map<String, Object> pay(int id, {double amount = 5.0, String? ext, DateTime? at}) => {
      'id': id,
      'status': 'approved',
      'transaction_amount': amount,
      'payment_type_id': 'credit_card',
      'date_created': (at ?? DateTime.now()).toUtc().toIso8601String(),
      'external_reference': ?ext,
    };

    test('an approved card payment of the same amount made after the row was created settles it', () async {
      final id = await pending('card_credit', 'mptap:');
      api.answers[recent] = (
        200,
        {
          'results': [pay(7001)],
        },
      );
      await reconcilePending(db, mp);
      final p = await row(id);
      expect(p.status, 'settled');
      expect(p.ref, 'mptap:7001');
    });

    test('other amount, a payment from one of our links, or an already linked one never match', () async {
      final id = await pending('card_credit', 'mptap:');
      api.answers[recent] = (
        200,
        {
          'results': [pay(7001, amount: 4.0), pay(7002, ext: 'EXT9')],
        },
      );
      await reconcilePending(db, mp);
      expect((await row(id)).status, 'pending');
    });

    test('nothing after the window and grace: expires', () async {
      final id = await pending('card_credit', 'mptap:', age: pastGrace + const Duration(minutes: 1));
      api.answers[recent] = (200, {'results': <Object>[]});
      await reconcilePending(db, mp);
      expect((await row(id)).status, 'expired');
    });
  });

  group('operator cancel (cancelPayment)', () {
    test('Pix: cancelled at MP -> expired; paid meanwhile -> settled', () async {
      final a = await pending('pix', 'mp:ORD1');
      api.answers['POST /v1/orders/ORD1/cancel'] = (200, {'status': 'canceled'});
      expect(await cancelPayment(db, mp, await row(a)), 'expired');
      expect((await row(a)).status, 'expired');

      final b = await pending('pix', 'mp:ORD2');
      api.answers['POST /v1/orders/ORD2/cancel'] = (409, {'message': 'paid'});
      api.answers['GET /v1/orders/ORD2'] = (200, {'status': 'processed'});
      expect(await cancelPayment(db, mp, await row(b)), 'settled');
      expect((await row(b)).status, 'settled');
    });

    test('card link: the link is ended at MP first, then the row expires if nothing was paid', () async {
      final id = await pending('card_credit', 'mpcard:PREF1:EXT1');
      api.answers['PUT /checkout/preferences/PREF1'] = (200, {'id': 'PREF1'});
      api.answers['GET /v1/payments/search?external_reference=EXT1'] = (200, {'results': <Object>[]});
      expect(await cancelPayment(db, mp, await row(id)), 'expired');
      expect(api.calls.first, 'PUT /checkout/preferences/PREF1');
      expect((await row(id)).status, 'expired');
    });

    test('card link paid before the cancel: settles instead', () async {
      final id = await pending('card_credit', 'mpcard:PREF1:EXT1');
      api.answers['PUT /checkout/preferences/PREF1'] = (200, {'id': 'PREF1'});
      api.answers['GET /v1/payments/search?external_reference=EXT1'] = (
        200,
        {
          'results': [
            {'id': 9001, 'status': 'approved', 'transaction_amount': 5.0, 'payment_type_id': 'credit_card'},
          ],
        },
      );
      expect(await cancelPayment(db, mp, await row(id)), 'settled');
    });

    test('Tap: the operator confirms nothing was charged -> expired', () async {
      final id = await pending('card_credit', 'mptap:');
      api.answers['GET /v1/payments/search?sort=date_created&criteria=desc&limit=30'] = (200, {'results': <Object>[]});
      expect(await cancelPayment(db, mp, await row(id)), 'expired');
    });

    test('a row that is not a Mercado Pago charge is refused', () async {
      final id = await pending('pix', 'manual-ref');
      await expectLater(cancelPayment(db, mp, await row(id)), throwsA(isA<PixError>()));
    });
  });
}
