// Builds a rich shop in an in-memory database, captures the events the change feed produces for it (written live, and
// re-made by the backfill) and the Extrato the app itself computes, so the dashboard can prove its SQL gives the same
// numbers. Regenerate the fixture with
//   TZ=America/Sao_Paulo PARITY_OUT=<dashboard repo>/tests/fixtures/parity.json flutter test test/parity_export_test.dart
// Without PARITY_OUT it only checks the scenario is what the dashboard test expects it to be.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/refund.dart';
import 'package:ibirapay_pdv/statement.dart';
import 'package:ibirapay_pdv/sync.dart';

import 'shift_helper.dart';

int _s(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;

Map<String, Object?> _json(Statement s, DateTime now) => {
  'label': s.label,
  'from': _s(s.from),
  'to': _s(s.to),
  'now': _s(now),
  'rails': s.rails,
  'sales': s.sales,
  'revenue_cents': s.revenueCents,
  'profit_cents': s.profitCents,
  'revenue_without_cost_cents': s.revenueWithoutCostCents,
  'top': [
    for (final t in s.top) {'name': t.name, 'unit': t.unit, 'qty_milli': t.qtyMilli, 'cents': t.cents},
  ],
  'low_stock': [
    for (final l in s.lowStock) {'name': l.name, 'unit': l.unit, 'stock_milli': l.stockMilli},
  ],
  'diffs': [
    for (final d in s.diffs)
      {'shift_id': d.shiftId, 'attendant': d.attendant, 'diff_cents': d.diffCents, 'reason': d.reason, 'at': d.at},
  ],
  'canceled': s.canceled,
  'late': s.late,
  'late_cents': s.lateCents,
  'refunds_count': s.refundsCount,
  'refunded_cents': s.refundedCents,
  'refunded_by_rail': s.refundedByRail,
  'expiring': [
    for (final e in s.expiring)
      {
        'name': e.name,
        'unit': e.unit,
        'lot': e.lot,
        'balance_milli': e.balanceMilli,
        'expires_on':
            '${e.expiresOn.year}-${e.expiresOn.month.toString().padLeft(2, '0')}-${e.expiresOn.day.toString().padLeft(2, '0')}',
      },
  ],
};

void main() {
  test('parity scenario: events + the app\'s own Extrato', () async {
    final db = AppDb(NativeDatabase.memory());
    addTearDown(db.close);
    await db.startSync(); // an empty database: the triggers see every write from here
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);

    final shift1 = await openTestShift(db, floatCents: 1000); // attendant "Teste"

    Future<Product> product(String code, int price, {int? cost, String unit = 'un', int stock = 100000, int? min}) =>
        db.saveProduct(
          ProductsCompanion.insert(
            code: code,
            name: 'P$code',
            priceCents: price,
            costCents: Value(cost),
            unit: Value(unit),
            stockMilli: Value(stock),
            minStockMilli: Value(min),
          ),
        );

    Future<int> sell(List<CartLine> lines, List<(String, int, int)> pays) async {
      final id = await db.openSale(lines);
      for (final (rail, amount, change) in pays) {
        await db.addPayment(
          PaymentsCompanion.insert(saleId: id, rail: rail, amountCents: amount, changeCents: Value(change)),
        );
      }
      await db.commitSale(id);
      return id;
    }

    Future<void> backdate(int saleId, DateTime at) async {
      await db.customStatement('UPDATE sales SET committed_at = ?, created_at = ? WHERE id = ?', [
        _s(at),
        _s(at),
        saleId,
      ]);
      await db.customStatement('UPDATE payments SET settled_at = ? WHERE sale_id = ?', [_s(at), saleId]);
    }

    final a = await product('1', 500, cost: 200); // un, with cost
    final b = await product('2', 2000, cost: 1000, unit: 'kg'); // kg, with cost
    final c = await product('3', 700); // no cost
    final low = await product('4', 300, stock: 0, min: 2000); // at 0 with a minimum: running out
    final negative = await product('5', 300, stock: -1000);
    // rounding: 333 per kg x 1,500 kg = 499,5 -> the till rounds half away from zero (500)
    final frac = await product('6', 999, cost: 333, unit: 'kg');
    // low stock is ordered by stock, then by NAME in byte order (Zebra < banana < Ágata), not by the locale
    for (final n in ['Zebra', 'banana', 'Ágata']) {
      await db.saveProduct(
        ProductsCompanion.insert(
          code: 'n$n',
          name: n,
          priceCents: 100,
          stockMilli: const Value(0),
          minStockMilli: const Value(1000),
        ),
      );
    }
    // never listed as running out: inactive, no stock control
    await db.saveProduct(
      ProductsCompanion.insert(
        code: 'off',
        name: 'Inativo',
        priceCents: 100,
        stockMilli: const Value(0),
        active: const Value(false),
      ),
    );
    await db.saveProduct(
      ProductsCompanion.insert(code: 'svc', name: 'Servico', priceCents: 100, tracksStock: const Value(false)),
    );
    final group = await db.createGroup('Camiseta');
    final m = await db.addVariant(group.id, 'M', '789001', 4990, stockMilli: 5000, costCents: 2000);
    final g = await db.addVariant(group.id, 'G', '789002', 5990, stockMilli: 5000, costCents: 2500);
    final lotted = await db.saveProduct(
      ProductsCompanion.insert(code: '9', name: 'Leite', priceCents: 600, trackLots: const Value(true)),
    );
    DateTime day(int n) => DateTime(now.year, now.month, now.day + n);
    await db.receiveLot(lotted.id, 3000, 'OLD', expiresOn: day(-3));
    await db.receiveLot(lotted.id, 2000, 'SOON', expiresOn: day(3));
    await db.receiveLot(lotted.id, 2000, 'FAR', expiresOn: day(40));
    await db.receiveLot(lotted.id, 1000, 'D7', expiresOn: day(7)); // the window is 7 days, today included: in
    await db.receiveLot(lotted.id, 1000, 'D8', expiresOn: day(8)); // out

    // today: cash with change, pix, a mixed sale, variants of one group, a kg line, a line with no cost
    await sell([CartLine(product: a, qtyMilli: 2000, totalCents: 1000)], [('cash', 2000, 1000)]);
    await sell([CartLine(product: b, qtyMilli: 500, totalCents: 1000)], [('pix', 1000, 0)]);
    await sell([CartLine(product: c, qtyMilli: 1000, totalCents: 700)], [('cash', 300, 0), ('pix', 400, 0)]);
    await sell(
      [CartLine(product: m, qtyMilli: 1000, totalCents: 4990), CartLine(product: g, qtyMilli: 2000, totalCents: 11980)],
      [('card_credit', 16970, 0)],
    );
    await sell([CartLine(product: lotted, qtyMilli: 1000, totalCents: 600)], [('cash', 600, 0)]);
    // a sale that is refunded today (cash + pix) and one that is refunded later than it was sold
    final refunded = await sell(
      [CartLine(product: a, qtyMilli: 3000, totalCents: 1500)],
      [('cash', 500, 0), ('pix', 1000, 0)],
    );
    await db.refundSale(refunded, 'Cliente desistiu');
    await sell([CartLine(product: frac, qtyMilli: 1500, totalCents: 1500)], [('pix', 1500, 0)]);
    // an abandoned sale yesterday, an abandoned sale today, a pending Lightning payment (not received), a late payment outside any sale
    final dead = await db.openSale([CartLine(product: a, qtyMilli: 1000, totalCents: 500)]);
    await db.cancelOpenSale(dead);
    final deadYesterday = await db.openSale([CartLine(product: a, qtyMilli: 1000, totalCents: 500)]);
    await db.cancelOpenSale(deadYesterday);
    await db.customStatement('UPDATE sales SET created_at = ? WHERE id = ?', [
      _s(midnight.subtract(const Duration(hours: 12))),
      deadYesterday,
    ]);
    final pending = await db.openSale([CartLine(product: a, qtyMilli: 1000, totalCents: 500)]);
    await db.addPayment(
      PaymentsCompanion.insert(saleId: pending, rail: 'ln', amountCents: 500, status: const Value('pending')),
    );
    await db.customStatement(
      "INSERT INTO payments (sale_id, rail, amount_cents, status, settled_at) VALUES (?, 'stable', 300, 'late', ?)",
      [refunded, _s(now)],
    );

    // yesterday (23:59:59, the edge) and 3 and 10 days ago
    final y = await sell([CartLine(product: a, qtyMilli: 1000, totalCents: 500)], [('cash', 500, 0)]);
    await backdate(y, midnight.subtract(const Duration(seconds: 1)));
    final r = await sell([CartLine(product: b, qtyMilli: 1000, totalCents: 2000)], [('pix', 2000, 0)]);
    await backdate(r, midnight.subtract(const Duration(days: 3)));
    await db.refundSale(r, 'Erro de digitação'); // refunded today, sold 3 days ago
    final old = await sell([CartLine(product: c, qtyMilli: 1000, totalCents: 700)], [('cash', 700, 0)]);
    await backdate(old, midnight.subtract(const Duration(days: 10)));
    // the first-of-the-period edge: exactly midnight today counts today
    final edge = await sell([CartLine(product: a, qtyMilli: 1000, totalCents: 500)], [('pix', 500, 0)]);
    await backdate(edge, midnight);

    // a shift with a cash difference, then an exact one
    await db.closeShift(shift1, countedCents: 1400, diffReason: 'troco errado');
    final shift2 = await db.openShift(await db.addAttendant('Outro'), 1400);
    await db.closeShift(shift2, countedCents: 1400);
    expect(low.id, isNot(negative.id));

    final statements = [
      for (final (label, p) in [('Hoje', Period.today), ('Ontem', Period.yesterday), ('7 dias', Period.week)])
        () async {
          final (f, t) = periodRange(p, now);
          return _json(await db.statement(label, f, t), now);
        }(),
    ];
    final expected = [for (final s in statements) await s];

    Future<List<Map<String, Object?>>> events() async => [
      for (final e in await (db.select(db.eventOutbox)..orderBy([(x) => OrderingTerm.asc(x.id)])).get())
        {'kind': e.kind, 'payload': e.payload},
    ];
    final live = await events();
    // the backfill path: the same final state, queued as one event per row
    await db.resetSync();
    await db.startSync();
    final backfill = await events();

    final stock = [
      for (final p in await db.select(db.products).get())
        {'id': p.id, 'code': p.code, 'name': p.name, 'stock_milli': p.stockMilli},
    ];
    final lots = <String, int>{};
    for (final b in await db.lotBalances(lotted.id, onlyOpen: false)) {
      lots[b.lot.lotCode] = b.balanceMilli;
    }

    // what the dashboard test relies on
    expect(expected[0]['sales'], greaterThan(5));
    expect((expected[0]['refunds_count'], expected[1]['refunds_count']), (2, 0));
    expect(expected[0]['rails'], isNotEmpty);
    expect((expected[0]['diffs'] as List).length, 1);
    expect(
      live.map((e) => e['kind']).toSet(),
      containsAll(['sales', 'sale_items', 'payments', 'refunds', 'refund_lines']),
    );
    expect(backfill.length, lessThan(live.length), reason: 'the backfill is one event per row, live has every update');

    final out = Platform.environment['PARITY_OUT'];
    if (out != null) {
      await File(out).writeAsString(
        const JsonEncoder.withIndent(' ').convert({
          'tz': 'America/Sao_Paulo',
          'statements': expected,
          'events_live': live,
          'events_backfill': backfill,
          'stock': stock,
          'lot_balances': lots,
        }),
      );
    }
  });
}
