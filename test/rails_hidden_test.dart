import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/payment_page.dart';
import 'package:ibirapay_pdv/ui/theme.dart';

import 'shift_helper.dart';

/// A rail hidden on this till (11-14, per machine) loses its tile and its F-key. Everything that does
/// not go through this list is deliberately unchanged (pending rows, late money, refunds), and stays
/// covered by ln_waiting_test and the refund tests.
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

  Future<void> setting(String key, String value) =>
      db.into(db.settings).insert(SettingsCompanion.insert(key: key, value: value));

  Future<void> openPayment(WidgetTester tester) async {
    final p = await db.saveProduct(ProductsCompanion.insert(code: '700', name: 'Café', priceCents: 1000));
    final sale = await db.openSale([CartLine(product: p, qtyMilli: 1000, totalCents: 1000)]);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(),
        home: PaymentPage(db: db, total: 1000, saleId: sale),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  testWidgets('a hidden rail loses its tile and its F-key; the rest of the list is as it was', (tester) async {
    await setting('rails.hidden', 'pix,stable');
    await openPayment(tester);
    expect(find.text('Pix'), findsNothing);
    expect(find.text('Stablecoin'), findsNothing);
    expect(find.text('Cartão'), findsOneWidget);
    expect(find.text('Bitcoin'), findsOneWidget);
    expect(find.text('Dinheiro'), findsOneWidget);

    // F8 (Pix) is inert: the _pay guard catches it without any widget, no amount dialog opens
    await tester.sendKeyEvent(LogicalKeyboardKey.f8);
    await tester.pumpAndSettle();
    expect(find.textContaining('Pix'), findsNothing);
    expect(find.text('Escolha a forma de pagamento'), findsOneWidget);

    // F5 (cash) still opens its dialog
    await tester.sendKeyEvent(LogicalKeyboardKey.f5);
    await tester.pumpAndSettle();
    expect(find.text('Recebido'), findsOneWidget);
    await done(tester);
  });

  testWidgets('the Cartão tile only disappears when both cards are hidden; the sheet offers the visible one', (
    tester,
  ) async {
    await setting('rails.hidden', 'card_debit,pix,ln,stable');
    await openPayment(tester);
    expect(find.text('Cartão'), findsOneWidget); // debit hidden, credit still offered

    await tester.tap(find.text('Cartão'));
    await tester.pumpAndSettle();
    expect(find.text('Cartão débito'), findsNothing);
    expect(find.text('Cartão crédito'), findsOneWidget);

    await tester.tapAt(const Offset(10, 10)); // dismiss the sheet, no provider is configured
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await done(tester);
  });
}
