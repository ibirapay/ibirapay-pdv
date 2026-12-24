import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/infinitetap.dart';
import 'package:ibirapay_pdv/payment_provider.dart' show PixError;
import 'package:ibirapay_pdv/secret_store.dart';
import 'package:ibirapay_pdv/settings_logic.dart';

import 'shift_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the Tap deeplink carries every field InfinitePay documents, result_url encoded', () {
    final u = tapUrl(cents: 1990, method: 'credit', installments: 2, orderId: 'pdv-7-ab', handle: r' $loja_teste ');
    expect(u.toString(), startsWith('infinitepaydash://infinitetap-app?'));
    expect(u.toString(), contains('result_url=ibirapaycaixa%3A%2F%2Finfinitetap%2Fresult'));
    expect(u.queryParameters, {
      'amount': '1990',
      'payment_method': 'credit',
      'installments': '2',
      'order_id': 'pdv-7-ab',
      'result_url': tapResultUrl,
      'app_client_referrer': 'IBIRAPAY',
      'handle': 'loja_teste',
    });
  });

  test('debit sends no installments', () {
    final q = tapUrl(cents: 100, method: 'debit', orderId: 'x', handle: 'h').queryParameters;
    expect(q.containsKey('installments'), isFalse);
    expect(q['payment_method'], 'debit');
  });

  test("InfinitePay's limits are refused before the app opens", () {
    Uri at(int cents, {String m = 'credit', int n = 1, String h = 'h'}) =>
        tapUrl(cents: cents, method: m, installments: n, orderId: 'x', handle: h);
    expect(() => at(99, m: 'debit'), throwsA(isA<PixError>().having((e) => e.message, 'message', contains('mínimo'))));
    expect(at(100).queryParameters['amount'], '100');
    expect(() => at(1000, n: 13), throwsA(isA<PixError>())); // at most 12x
    expect(() => at(1000, n: 0), throwsA(isA<PixError>()));
    expect(() => at(1100, n: 12), throwsA(isA<PixError>())); // R$ 0,91 each
    expect(at(1200, n: 12).queryParameters['installments'], '12'); // R$ 1,00 each
    expect(() => at(1000, m: 'debit', n: 2), throwsA(isA<PixError>()));
    expect(() => at(1000, h: r' $ '), throwsA(isA<PixError>())); // no handle: the money could land elsewhere
    expect(() => at(1000, m: 'pix'), throwsArgumentError);
  });

  test('order ids are the prefix plus 128 random bits', () {
    final a = newTapOrderId('teste'), b = newTapOrderId('teste');
    expect(a, matches(RegExp(r'^teste-[0-9a-f]{32}$')));
    expect(a, isNot(b));
    expect(newTapOrderId('p', Random(1)), newTapOrderId('p', Random(1)));
  });

  test('only our own result deeplink is read', () {
    const ok = 'ibirapaycaixa://infinitetap/result?order_id=teste-1&nsu=a1f8&aut=7338&card_brand=elo';
    expect(tapResultParams(ok), {'order_id': 'teste-1', 'nsu': 'a1f8', 'aut': '7338', 'card_brand': 'elo'});
    expect(tapResultParams('https://infinitetap/result?order_id=teste-1'), isEmpty);
    expect(tapResultParams('ibirapaycaixa://outra/result?order_id=teste-1'), isEmpty);
    expect(tapResultParams('::not a uri'), isEmpty);
  });

  group('a sale result (applyTapResults)', () {
    const nsu = 'a1f8d73b-9b3e-4e5d-9c34-d8e917d43b1a';
    final order = 'pdv-7-${'ab' * 16}';
    late AppDb db;
    late List<String> queue; // what TapResultActivity saved and Dart has not acked yet

    setUp(() async {
      db = AppDb(NativeDatabase.memory());
      await openTestShift(db);
      await db.setSetting('ip.handle', 'loja-teste');
      queue = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('ibirapay/infinitetap'),
        (call) async {
          switch (call.method) {
            case 'peek':
              return List<String>.of(queue);
            case 'ack':
              queue.removeWhere((u) => (call.arguments as List).contains(u));
              return null;
          }
          return null;
        },
      );
    });
    tearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('ibirapay/infinitetap'),
        null,
      );
      await db.close();
    });

    var n = 0;
    Future<int> pendingTap(String orderId, {int cents = 1500, String rail = 'card_debit'}) async {
      final p = await db.saveProduct(ProductsCompanion.insert(code: 'T${n++}', name: 'P', priceCents: cents));
      final sale = await db.openSale([CartLine(product: p, qtyMilli: 1000, totalCents: cents)]);
      return db.addPayment(
        PaymentsCompanion.insert(
          saleId: sale,
          rail: rail,
          amountCents: cents,
          status: const Value('pending'),
          ref: Value('$tapRefPrefix$orderId'),
        ),
      );
    }

    Future<Payment> row(int id) => (db.select(db.payments)..where((p) => p.id.equals(id))).getSingle();
    String result(Map<String, String> q) =>
        Uri(scheme: 'ibirapaycaixa', host: 'infinitetap', path: '/result', queryParameters: q).toString();
    Map<String, String> paid(String o, {String n = nsu, String handle = 'loja-teste'}) => {
      'order_id': o,
      'nsu': n,
      'aut': '733876',
      'card_brand': 'mastercard',
      'user_id': '1',
      'access_id': '2',
      'handle': handle,
      'merchant_document': '',
    };

    test('an approved result settles the row, claims the nsu and is acked', () async {
      final id = await pendingTap(order);
      queue.add(result(paid(order)));
      await applyTapResults(db);
      final p = await row(id);
      expect(p.status, 'settled');
      expect(p.extId, 'ip:$nsu');
      expect(p.ref, '$tapRefPrefix$order:$nsu');
      expect(queue, isEmpty);
    });

    test('the measured failure (failure=transaction_failed, no nsu) expires the row', () async {
      final id = await pendingTap(order);
      queue.add(
        result({
          'failure': 'transaction_failed',
          'order_id': order,
          'user_id': '65370715',
          'access_id': '52384475',
          'handle': 'loja-teste',
          'merchant_document': '',
        }),
      );
      await applyTapResults(db);
      expect((await row(id)).status, 'expired');
      expect(queue, isEmpty);
    });

    test('a failure that still carries an nsu (the doc example) is not money', () async {
      final id = await pendingTap(order);
      queue.add(result({...paid(order), 'warning': 'order_id is empty'}));
      await applyTapResults(db);
      expect((await row(id)).status, 'expired');
    });

    test('a result without nsu, without aut or from another account stays pending', () async {
      for (final q in [
        {...paid(order)}..remove('nsu'),
        {...paid(order)}..remove('aut'),
        {...paid(order), 'nsu': '12345'},
        paid(order, handle: 'outra-loja'),
        {...paid(order)}..remove('handle'),
      ]) {
        final o = newTapOrderId('pdv-7');
        final id = await pendingTap(o);
        queue.add(result({...q, 'order_id': o}));
        await applyTapResults(db);
        expect((await row(id)).status, 'pending', reason: '$q');
      }
      expect(queue, isEmpty);
    });

    test('one nsu never pays two rows', () async {
      final other = 'pdv-8-${'cd' * 16}';
      final a = await pendingTap(order), b = await pendingTap(other);
      queue.addAll([result(paid(order)), result(paid(other))]);
      await applyTapResults(db);
      expect((await row(a)).status, 'settled');
      expect((await row(b)).status, 'pending');
    });

    test('a result for no row of ours, or an order id that is not ours, changes nothing and is dropped', () async {
      final id = await pendingTap(order);
      queue.addAll([
        result(paid('pdv-9-${'ef' * 16}')),
        result(paid('pdv-7-%')), // a LIKE pattern must not reach our row
        result(paid('$order:x')),
        'ibirapaycaixa://outra/result?order_id=$order&nsu=$nsu&aut=1&handle=loja-teste',
      ]);
      await applyTapResults(db);
      expect((await row(id)).status, 'pending');
      expect(queue, isEmpty);
    });

    test('a forged wildcard order id never touches settled sales nor jams the queue', () async {
      final a = await pendingTap(order), b = await pendingTap('pdv-8-${'cd' * 16}');
      final c = 'pdv-9-${'ef' * 16}', cid = await pendingTap(c);
      queue.addAll([
        result(paid(order)),
        result(paid('pdv-8-${'cd' * 16}', n: 'b1f8d73b-9b3e-4e5d-9c34-d8e917d43b1a')),
      ]);
      await applyTapResults(db);
      queue.addAll([
        result(paid('pdv-%', n: 'c1f8d73b-9b3e-4e5d-9c34-d8e917d43b1a')),
        result(paid(c, n: 'd1f8d73b-9b3e-4e5d-9c34-d8e917d43b1a')),
      ]);
      await applyTapResults(db);
      expect(
        [(await row(a)).status, (await row(b)).status, (await row(cid)).status],
        ['settled', 'settled', 'settled'],
      );
      expect(queue, isEmpty);
    });

    test("the settings test's own results are left in the queue for it", () async {
      final t = result(paid('teste-${'01' * 16}'));
      queue.add(t);
      await applyTapResults(db);
      expect(queue, [t]);
    });

    test('an approval that arrives after the operator canceled still counts for the open sale', () async {
      final id = await pendingTap(order);
      await db.expirePayment(id);
      queue.add(result(paid(order)));
      await applyTapResults(db);
      expect((await row(id)).status, 'settled');
    });

    test('the same approval read twice settles once', () async {
      final id = await pendingTap(order);
      queue.add(result(paid(order)));
      await Future.wait([applyTapResults(db), applyTapResults(db)]);
      queue.add(result(paid(order)));
      await applyTapResults(db);
      final p = await row(id);
      expect(p.status, 'settled');
      expect(p.ref, '$tapRefPrefix$order:$nsu');
    });
  });

  group('saveBank with InfinitePay', () {
    late AppDb db;
    late Directory tmp;
    late SecretStore store;
    setUp(() async {
      db = AppDb(NativeDatabase.memory());
      tmp = Directory.systemTemp.createTempSync('pdv_ip');
      store = SecretStore.dir(tmp);
    });
    tearDown(() async {
      await db.close();
      tmp.deleteSync(recursive: true);
    });

    test('card needs the InfiniteTag, stored without the \$', () async {
      await expectLater(
        saveBank(db, store, pix: providerManual, card: providerInfinitePay),
        throwsA(isA<SettingsError>()),
      );
      await expectLater(
        saveBank(db, store, pix: providerManual, card: providerInfinitePay, ipHandle: r'$loja com espaço'),
        throwsA(isA<SettingsError>()),
      );
      await saveBank(db, store, pix: providerManual, card: providerInfinitePay, ipHandle: r' $loja-teste ');
      expect(await db.setting('card.provider', ''), providerInfinitePay);
      expect(await db.setting('ip.handle', ''), 'loja-teste');
    });

    test('Pix cannot use InfinitePay yet', () async {
      await expectLater(
        saveBank(db, store, pix: providerInfinitePay, card: providerManual, ipHandle: 'loja-teste'),
        throwsA(isA<SettingsError>()),
      );
    });
  });
}
