import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/refund.dart';
import 'package:ibirapay_pdv/sales_page.dart';
import 'package:ibirapay_pdv/settings_logic.dart';
import 'package:ibirapay_pdv/statement.dart';

import 'shift_helper.dart';

void main() {
  late AppDb db;
  late int shift;
  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    shift = await openTestShift(db, floatCents: 1000);
  });
  tearDown(() => db.close());

  Future<Product> product({int stock = 10000, int? cost}) => db.saveProduct(
    ProductsCompanion.insert(
      code: '1',
      name: 'Café',
      priceCents: 500,
      stockMilli: Value(stock),
      costCents: Value(cost),
    ),
  );

  PaymentsCompanion pay(int sale, String rail, int amount, {int change = 0}) =>
      PaymentsCompanion.insert(saleId: sale, rail: rail, amountCents: amount, changeCents: Value(change));

  /// 2 cafés (10,00): [cash] in cash (given [given] when it has change) and the rest through [other].
  Future<int> sale(Product p, {int cash = 1000, int? given, String other = 'pix'}) async {
    final id = await db.openSale([CartLine(product: p, qtyMilli: 2000, totalCents: 1000)]);
    if (cash > 0) await db.addPayment(pay(id, 'cash', given ?? cash, change: (given ?? cash) - cash));
    if (cash < 1000) await db.addPayment(pay(id, other, 1000 - cash));
    await db.commitSale(id);
    return id;
  }

  Future<int> stockOf(int id) async =>
      (await (db.select(db.products)..where((p) => p.id.equals(id))).getSingle()).stockMilli;

  test('a cash sale comes back from the drawer, the stock returns, the original rows are untouched', () async {
    final p = await product();
    final id = await sale(p);
    expect(await stockOf(p.id), 8000);
    final before = await db.watchPayments(id).first;
    final r = await db.refundSale(id, 'Cliente desistiu');
    expect((await db.sale(id)).status, 'refunded');
    expect(await stockOf(p.id), 10000);
    expect(await db.watchPayments(id).first, before); // the payment rows are exactly as they were
    expect((await db.saleLines(id)).length, 1);
    final lines = await db.refundLinesOf(r.id);
    expect([for (final l in lines) (l.rail, l.amountCents, l.method, l.status)], [('cash', 1000, 'drawer', 'done')]);
    final sum = await db.shiftSummary(shift);
    expect(sum.refundCents, 1000);
    expect(sum.expectedCents, 1000 + 1000 - 1000); // float + cash sale - cash refund
    expect([for (final m in await db.stockHistory(p.id)) (m.kind, m.qtyMilli, m.ref)].first, (
      'return',
      2000,
      'refund:$id',
    ));
    expect(await db.owedRefunds(), isEmpty);
  });

  test('cash with change refunds the applied amount only', () async {
    final id = await sale(await product(), given: 5000);
    final r = await db.refundSale(id, 'Erro de digitação');
    expect((await db.shiftSummary(shift)).refundCents, 1000);
    expect((await db.refundLinesOf(r.id)).single.amountCents, 1000); // not the 50,00 handed over
    expect((await db.shiftSummary(shift)).moves.single.reason, 'Estorno da venda #$id');
  });

  test('a split sale: cash leaves the drawer now, the Pix is owed until its return is recorded', () async {
    final id = await sale(await product(), cash: 400);
    final r = await db.refundSale(id, 'Produto com defeito');
    final lines = await db.refundLinesOf(r.id);
    expect(
      [for (final l in lines) (l.rail, l.amountCents, l.method, l.status)],
      [('cash', 400, 'drawer', 'done'), ('pix', 600, 'manual', 'owed')],
    );
    expect((await db.shiftSummary(shift)).refundCents, 400);
    final owed = await db.owedRefunds();
    expect([for (final o in owed) (o.saleId, o.line.amountCents, o.reason)], [(id, 600, 'Produto com defeito')]);
    await expectLater(db.markRefundSent(owed.single.line.id, '  '), throwsArgumentError);
    await db.markRefundSent(owed.single.line.id, 'E2E123');
    expect(await db.owedRefunds(), isEmpty);
    final done = (await db.refundLinesOf(r.id)).last;
    expect((done.status, done.ref, done.doneAt != null), ('done', 'E2E123', true));
    await expectLater(db.markRefundSent(done.id, 'E2E999'), throwsStateError); // a sent return is final
  });

  test('refused: twice, not committed, no reason; a cash refund with no shift changes nothing', () async {
    final p = await product();
    final id = await sale(p);
    await expectLater(db.refundSale(id, ' '), throwsArgumentError);
    final open = await db.openSale([CartLine(product: p, qtyMilli: 1000, totalCents: 500)]);
    await expectLater(db.refundSale(open, 'x'), throwsStateError);
    await db.refundSale(id, 'x');
    await expectLater(db.refundSale(id, 'x'), throwsStateError);

    final id2 = await sale(p);
    await db.cancelOpenSale(open);
    await db.closeShift(shift, countedCents: 2000); // 10,00 float + 10,00 + 10,00 - 10,00 refunded
    await expectLater(db.refundSale(id2, 'x'), throwsA(isA<NoShift>()));
    expect((await db.sale(id2)).status, 'committed');
    expect(await stockOf(p.id), 8000);
    expect(await db.refundOf(id2), isNull);
  });

  test('a sale whose payments no longer add up to its total is refused, not refunded for the wrong amount', () async {
    final id = await sale(await product(), cash: 400);
    await db.customStatement("UPDATE payments SET status = 'expired' WHERE sale_id = ? AND rail = 'pix'", [id]);
    await expectLater(db.refundSale(id, 'x'), throwsStateError);
    expect((await db.sale(id)).status, 'committed');
  });

  test('a Pix-only sale can be refunded with no shift open: it only creates what is owed', () async {
    final p = await product();
    final id = await sale(p, cash: 0);
    await db.closeShift(shift, countedCents: 1000);
    await db.refundSale(id, 'Cliente desistiu');
    expect((await db.owedRefunds()).single.line.amountCents, 1000);
  });

  test('the extrato takes a refund off the day it happens, whatever day the sale was', () async {
    final p = await product(cost: 200);
    final id = await sale(p, cash: 400);
    final (f, t) = periodRange(Period.today, DateTime.now());
    final before = await db.statement('Hoje', f, t);
    expect((before.revenueCents, before.profitCents, before.refundsCount), (1000, 600, 0));
    // the sale happened yesterday, the refund is today
    final y = DateTime.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch ~/ 1000;
    await db.customStatement('UPDATE sales SET committed_at = ? WHERE id = ?', [y, id]);
    await db.customStatement('UPDATE payments SET settled_at = ? WHERE sale_id = ?', [y, id]);
    await db.refundSale(id, 'x');
    final today = await db.statement('Hoje', f, t);
    expect((today.revenueCents, today.refundsCount, today.refundedCents), (0, 1, 1000));
    expect(today.netRevenueCents, -1000);
    expect(today.profitCents, -600);
    expect(today.refundedByRail, {'cash': 400, 'pix': 600});
    final (yf, yt) = periodRange(Period.yesterday, DateTime.now());
    final yest = await db.statement('Ontem', yf, yt);
    expect((yest.revenueCents, yest.refundsCount), (1000, 0)); // yesterday is not rewritten
    expect(
      statementText(today, {'cash': 'Dinheiro', 'pix': 'Pix'}),
      allOf(contains('Estornos (1)'), contains('Devolvido Pix')),
    );
  });

  test('closing report and slip carry the cash refund', () async {
    final id = await sale(await product());
    await db.refundSale(id, 'x');
    final closed = await db.closeShift(shift, countedCents: 1000);
    expect((closed.refundCents, closed.expectedCents), (1000, 1000));
    final slip = refundSlipText(
      saleId: id,
      when: '2026-10-27 10:00',
      reason: 'x',
      lines: [(label: 'Dinheiro', cents: 1000, drawer: true), (label: 'Pix', cents: 600, drawer: false)],
    );
    expect(slip, allOf(contains('ESTORNO'), contains('(gaveta)'), contains('(a enviar)'), contains('R\$ 16,00')));
    expect(slip.split('\n').every((l) => l.length <= 32), isTrue);
  });

  test('v9 to v10 rebuilds cash_moves keeping its rows and accepting the refund kind', () async {
    await db.close();
    db = AppDb(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE cash_moves (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, session_id INTEGER NOT NULL,
              kind TEXT NOT NULL CHECK (kind IN ('suprimento', 'sangria')),
              amount_cents INTEGER NOT NULL CHECK (amount_cents > 0), reason TEXT NOT NULL CHECK (length(reason) > 0),
              at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)))''');
          // the v11/v12 steps alter these (only their existence matters here)
          raw.execute('CREATE TABLE products (id INTEGER PRIMARY KEY)');
          raw.execute('CREATE TABLE stock_moves (id INTEGER PRIMARY KEY)');
          raw.execute('CREATE TABLE cash_sessions (id INTEGER PRIMARY KEY)');
          raw.execute('INSERT INTO cash_sessions (id) VALUES (1)');
          raw.execute(
            "INSERT INTO cash_moves (session_id, kind, amount_cents, reason) VALUES (1, 'sangria', 500, 'banco')",
          );
          raw.execute('PRAGMA user_version = 9');
        },
      ),
    );
    expect(
      [for (final m in await db.select(db.cashMoves).get()) (m.kind, m.amountCents, m.reason)],
      [('sangria', 500, 'banco')],
    );
    await db.customStatement(
      "INSERT INTO cash_moves (session_id, kind, amount_cents, reason) VALUES (1, 'refund', 100, 'x')",
    );
    await expectLater(
      db.customStatement(
        "INSERT INTO cash_moves (session_id, kind, amount_cents, reason) VALUES (1, 'oops', 100, 'x')",
      ),
      throwsA(anything),
    );
  });

  for (final MapEntry(key: name, value: s) in {
    'MHT-M3': (const Size(720, 1280), 2.25),
    'desktop': (const Size(1366, 768), 1.0),
  }.entries) {
    testWidgets('$name: Vendas > a sale > Estornar needs the owner PIN, then the reason on the confirmation sheet', (
      tester,
    ) async {
      tester.view.physicalSize = s.$1;
      tester.view.devicePixelRatio = s.$2;
      addTearDown(tester.view.reset);
      resetPinQueue();
      late int id;
      late Product p;
      await tester.runAsync(() async {
        await savePin(db, '4321', '4321');
        p = await product();
        id = await sale(p, cash: 400);
      });
      Future<void> settle() async {
        for (var i = 0; i < 60; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      await tester.pumpWidget(MaterialApp(home: SalesPage(db: db)));
      await settle();
      expect(find.text('Venda #$id'), findsOneWidget);
      expect(find.text('Paga'), findsOneWidget);
      await tester.tap(find.text('Venda #$id'));
      await settle();
      await tester.tap(find.text('Estornar venda'));
      await settle();
      expect(find.textContaining('PIN do dono'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '0000'); // wrong PIN: nothing happens
      await tester.tap(find.text('Entrar'));
      await settle();
      expect((await tester.runAsync(() => db.sale(id)))!.status, 'committed');
      await tester.enterText(find.byType(TextField), '4321');
      await tester.tap(find.text('Entrar'));
      for (var i = 0; i < 20 && find.text('Motivo do estorno').evaluate().isEmpty; i++) {
        await settle(); // the PIN is argon2: slow on a loaded machine
      }
      expect(find.text('Motivo do estorno'), findsOneWidget);
      final red = find.widgetWithText(FilledButton, 'Estornar R\$ 10,00');
      expect(tester.widget<FilledButton>(red).onPressed, isNull); // no reason yet
      expect(find.textContaining('Sai R\$ 4,00 do dinheiro da gaveta'), findsOneWidget);
      expect(find.textContaining('devolver R\$ 6,00 por fora'), findsOneWidget);
      await tester.tap(find.text('Cliente desistiu'));
      await tester.pump();
      await tester.tap(red);
      await settle();
      expect(tester.takeException(), isNull);
      expect((await tester.runAsync(() => db.sale(id)))!.status, 'refunded');
      expect(find.text('Estornada'), findsOneWidget);
      expect(find.text('Paga'), findsNothing);
      expect(find.text('Devoluções a enviar (1)'), findsOneWidget);
      await tester.tap(find.text('Já enviei'));
      await settle();
      expect(find.textContaining('PIN do dono: confirmar devolução enviada'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await settle();
      expect((await tester.runAsync(() => db.owedRefunds()))!.length, 1); // no PIN, still owed
      await tester.pumpWidget(const SizedBox());
    });
  }
}
