import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/payment_page.dart';
import 'package:ibirapay_pdv/ui/theme.dart';

import 'shift_helper.dart';

/// A waiting Lightning invoice cannot be cancelled at the node, but it must not trap the sale: the operator ends it for
/// this sale (the invoice itself stays live and keeps being checked) and pays with another rail.
void main() {
  late AppDb db;
  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    await openTestShift(db);
  });

  /// As the till's own tests end a page: the page's 1 s poll timer must be gone before the DB closes.
  Future<void> done(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  Future<int> sale10() async {
    final p = await db.saveProduct(
      ProductsCompanion.insert(code: '700', name: 'Café', priceCents: 1000),
    );
    return db.openSale([CartLine(product: p, qtyMilli: 1000, totalCents: 1000)]);
  }

  Future<Payment> row(int id) => (db.select(db.payments)..where((p) => p.id.equals(id))).getSingle();

  testWidgets('the waiting invoice can be ended, and then the rails are free for another payment method', (
    tester,
  ) async {
    final sale = await sale10();
    final ln = await db.addPayment(
      PaymentsCompanion.insert(
        saleId: sale,
        rail: 'ln',
        amountCents: 1000,
        status: const Value('pending'),
        ref: const Value('ab12'),
      ),
    );
    await tester.pumpWidget(MaterialApp(theme: appTheme(), home: PaymentPage(db: db, total: 1000, saleId: sale)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // the invoice holds the amount, so no rail is offered: that is the dead end the owner reported (11-13)
    expect(find.text('Escolha a forma de pagamento'), findsNothing);

    await tester.tap(find.byTooltip('Encerrar cobrança'));
    await tester.pumpAndSettle();
    expect(find.textContaining('fica registrada fora da venda'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Encerrar cobrança'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // ended for this sale, never cancelled: the row reads expired, the invoice on the node is not touched
    expect((await row(ln)).status, 'expired');
    // and the sale can be paid another way
    expect(find.text('Escolha a forma de pagamento'), findsOneWidget);
    await tester.tap(find.text('Dinheiro'));
    await tester.pumpAndSettle();
    expect(find.text('Recebido'), findsOneWidget);
    await done(tester);
  });

  test('ending a waiting invoice leaves the amount free, and paying it after that is late money, not a second payment', () async {
    final sale = await sale10();
    final ln = await db.addPayment(
      PaymentsCompanion.insert(
        saleId: sale,
        rail: 'ln',
        amountCents: 1000,
        status: const Value('pending'),
        ref: const Value('ab12'),
      ),
    );
    await db.expirePayment(ln);
    await db.addPayment(PaymentsCompanion.insert(saleId: sale, rail: 'cash', amountCents: 1000)); // free once it was ended
    await db.settlePayment(ln, extId: 'ab12'); // the customer paid the QR anyway
    expect((await row(ln)).status, 'late');
    expect(await db.appliedCents(sale, ['settled']), 1000); // the sale is still one sale
    await db.commitSale(sale);
    await db.close();
  });
}
