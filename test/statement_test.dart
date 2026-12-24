import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/statement.dart';

import 'shift_helper.dart';

void main() {
  late AppDb db;
  late int shift;
  final now = DateTime(2026, 10, 27, 15, 0);
  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    shift = await openTestShift(db, floatCents: 1000);
  });
  tearDown(() => db.close());

  Future<Product> product(String code, int price, {int? cost, String unit = 'un', int stock = 100000}) =>
      db.saveProduct(
        ProductsCompanion.insert(
          code: code,
          name: 'P$code',
          priceCents: price,
          costCents: Value(cost),
          unit: Value(unit),
          stockMilli: Value(stock),
        ),
      );

  /// Sells [qtyMilli] of [p] for [total] through [rail], committed; returns the sale id.
  Future<int> sell(Product p, int qtyMilli, int total, String rail) async {
    final id = await db.openSale([CartLine(product: p, qtyMilli: qtyMilli, totalCents: total)]);
    await db.addPayment(PaymentsCompanion.insert(saleId: id, rail: rail, amountCents: total));
    await db.commitSale(id);
    return id;
  }

  /// Moves a finished sale and its payments to [at] (what the statement is keyed on).
  Future<void> backdate(int saleId, DateTime at) async {
    await db.customStatement('UPDATE sales SET committed_at = ?, created_at = ? WHERE id = ?', [
      at.millisecondsSinceEpoch ~/ 1000,
      at.millisecondsSinceEpoch ~/ 1000,
      saleId,
    ]);
    await db.customStatement('UPDATE payments SET settled_at = ? WHERE sale_id = ?', [
      at.millisecondsSinceEpoch ~/ 1000,
      saleId,
    ]);
  }

  Future<Statement> today() async {
    final (from, to) = periodRange(Period.today, DateTime.now());
    return db.statement('Hoje', from, to);
  }

  test('revenue, received per rail, profit only where a cost is set, top products', () async {
    final a = await product('1', 500, cost: 200); // 2 un: 10,00 sale, 4,00 cost
    final b = await product('2', 2000, cost: 1000, unit: 'kg'); // 0,500 kg: 10,00 sale, 5,00 cost
    final c = await product('3', 700); // no cost
    await sell(a, 2000, 1000, 'cash');
    await sell(b, 500, 1000, 'pix');
    await sell(c, 1000, 700, 'cash');
    final s = await today();
    expect((s.sales, s.revenueCents), (3, 2700));
    expect(s.rails, {'cash': 1700, 'pix': 1000});
    expect(s.receivedCents, 2700);
    expect(s.profitCents, (1000 - 400) + (1000 - 500)); // the 7,00 line has no cost: not in the profit
    expect(s.revenueWithoutCostCents, 700);
    expect([for (final t in s.top) (t.name, t.cents)], [('P1', 1000), ('P2', 1000), ('P3', 700)].sublist(0, 3));
  });

  test('received money is what stays in the till: change is not income', () async {
    final a = await product('1', 500);
    final id = await db.openSale([CartLine(product: a, qtyMilli: 1000, totalCents: 500)]);
    await db.addPayment(
      PaymentsCompanion.insert(saleId: id, rail: 'cash', amountCents: 1000, changeCents: const Value(500)),
    );
    await db.commitSale(id);
    expect((await today()).rails, {'cash': 500});
  });

  test('profit uses the cost the sale had: a later price/cost edit does not rewrite it', () async {
    final a = await product('1', 500, cost: 200);
    await sell(a, 1000, 500, 'cash');
    await db.saveProduct(ProductsCompanion(id: Value(a.id), costCents: const Value(450)));
    expect((await today()).profitCents, 300);
  });

  test('keyed on when money arrived: yesterday is not today, and the period edges are half-open', () async {
    final a = await product('1', 500, cost: 100);
    final old = await sell(a, 1000, 500, 'cash');
    await backdate(old, DateTime(2026, 10, 26, 23, 59, 59));
    final fresh = await sell(a, 1000, 500, 'pix');
    await backdate(fresh, DateTime(2026, 10, 27, 0, 0, 0));
    final (f, t) = periodRange(Period.today, now);
    final today = await db.statement('Hoje', f, t);
    final (yf, yt) = periodRange(Period.yesterday, now);
    final yest = await db.statement('Ontem', yf, yt);
    expect(today.sales, 1);
    expect(today.rails, {'pix': 500});
    expect(yest.sales, 1);
    expect(yest.rails, {'cash': 500});
    final (wf, wt) = periodRange(Period.week, now);
    expect((await db.statement('7 dias', wf, wt)).sales, 2);
  });

  test('late money is outside the rails and shown on its own; pending and expired are not received', () async {
    final a = await product('1', 500);
    final id = await sell(a, 1000, 500, 'cash');
    final ln = await db.openSale([CartLine(product: a, qtyMilli: 1000, totalCents: 500)]);
    await db.addPayment(
      PaymentsCompanion.insert(saleId: ln, rail: 'ln', amountCents: 500, status: const Value('pending')),
    );
    await db.customStatement(
      "INSERT INTO payments (sale_id, rail, amount_cents, status, settled_at) VALUES (?, 'stable', 300, 'late', ?)",
      [id, DateTime.now().millisecondsSinceEpoch ~/ 1000],
    );
    final s = await today();
    expect(s.rails, {'cash': 500});
    expect((s.late, s.lateCents), (1, 300));
  });

  test('cash differences of shifts closed in the period and cancellations are listed', () async {
    final a = await product('1', 500);
    await sell(a, 1000, 500, 'cash');
    final dead = await db.openSale([CartLine(product: a, qtyMilli: 1000, totalCents: 500)]);
    await db.cancelOpenSale(dead);
    await db.closeShift(shift, countedCents: 1400, diffReason: 'troco errado'); // expected 1500
    final s2 = await db.openShift(await db.addAttendant('Outro'), 1400);
    await db.closeShift(s2, countedCents: 1400); // exact: not a difference
    final s = await today();
    expect(s.canceled, 1);
    expect(
      [for (final d in s.diffs) (d.shiftId, d.attendant, d.diffCents, d.reason)],
      [(shift, 'Teste', -100, 'troco errado')],
    );
  });

  test('low stock lists zero and negative stock, worst first', () async {
    await product('1', 500, stock: 5000);
    await product('2', 500, stock: 0);
    await product('3', 500, stock: -2000);
    expect([for (final l in (await today()).lowStock) l.name], ['P3', 'P2']);
  });

  test('printed text fits the columns and carries the blocks', () async {
    final a = await product('1', 500, cost: 200);
    await sell(a, 2000, 1000, 'cash');
    final s = await today();
    for (final cols in [32, 48]) {
      final t = statementText(s, {'cash': 'Dinheiro'}, cols: cols);
      expect(t.split('\n').every((l) => l.length <= cols), isTrue, reason: t);
      expect(t, allOf(contains('EXTRATO'), contains('Faturamento'), contains('Dinheiro'), contains('MAIS VENDIDOS')));
    }
  });
}
