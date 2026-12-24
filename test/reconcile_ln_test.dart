import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/lightning.dart';
import 'package:ibirapay_pdv/payment_page.dart';
import 'shift_helper.dart';

/// A backend that answers per payment hash: a state, or an error.
class _Fake implements LnBackend {
  _Fake(this.answers);
  final Map<String, Object> answers;
  @override
  Future<({String hashHex, String bolt11})> createInvoice(int sats, String memo, {int expirySec = 600}) =>
      throw UnimplementedError();
  @override
  Future<String> invoiceState(String hashHex) async {
    final a = answers[hashHex]!;
    if (a is Exception) throw a;
    return a as String;
  }

  @override
  void close() {}
}

void main() {
  late AppDb db;
  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    await openTestShift(db);
  });
  tearDown(() => db.close());

  Future<int> pendingLn(String hash, {Duration age = Duration.zero}) async {
    final p = await db.saveProduct(ProductsCompanion.insert(code: hash, name: 'P', priceCents: 500));
    final sale = await db.openSale([CartLine(product: p, qtyMilli: 1000, totalCents: 500)]);
    return db.addPayment(
      PaymentsCompanion.insert(
        saleId: sale,
        rail: 'ln',
        amountCents: 500,
        status: const Value('pending'),
        ref: Value(hash),
        createdAt: Value(DateTime.now().subtract(age)),
      ),
    );
  }

  Future<String> status(int id) async => (await (db.select(db.payments)..where((p) => p.id.equals(id))).getSingle()).status;

  test('one invoice that cannot be checked does not stop the others; the failure is reported', () async {
    final broken = await pendingLn('aa');
    final paid = await pendingLn('bb');
    final ln = _Fake({'aa': LnError('LndHub respondeu 500'), 'bb': 'SETTLED'});
    await expectLater(
      reconcilePendingLn(db, ln),
      throwsA(isA<LnError>().having((e) => e.message, 'message', contains('LndHub respondeu 500'))),
    );
    expect(await status(paid), 'settled', reason: 'checked although the one before it failed');
    expect(await status(broken), 'pending', reason: 'never assumed paid nor expired');
  });

  test('an invoice the backend has no record of (Spark lists only paid receives) expires after the QR window', () async {
    final fresh = await pendingLn('aa');
    final old = await pendingLn('bb', age: qrWindow + const Duration(minutes: 2));
    final ln = _Fake({'aa': LnNotFound(), 'bb': LnNotFound()});
    await expectLater(reconcilePendingLn(db, ln), throwsA(isA<LnError>()), reason: 'the fresh one is reported, retried');
    expect(await status(fresh), 'pending', reason: 'inside its QR window it may still be paid');
    expect(await status(old), 'expired', reason: 'past its window and never paid');
  });
}
