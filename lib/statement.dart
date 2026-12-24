// Extrato (plan section 15, slice B): what the shop sold and received in a period, per rail, profit where the cost
// is known, top products, low stock, cash differences. Keyed on payments.settled_at and sales.committed_at (the
// TPoS lesson: a day's money is what ARRIVED that day, not what was opened). Pure model + text; the queries sit in
// [StatementLedger].
import 'package:drift/drift.dart';

import 'codes.dart' show brl, fmtDecimal;
import 'db.dart';
import 'refund.dart' show RefundLedger;
import 'printer.dart' show receiptRow;

typedef TopProduct = ({String name, String unit, int qtyMilli, int cents});
typedef LowStock = ({String name, String unit, int stockMilli});
typedef ExpiringLot = ({String name, String unit, String lot, int balanceMilli, DateTime expiresOn});
typedef CashDiff = ({int shiftId, String attendant, int diffCents, String reason, String at});

class Statement {
  const Statement({
    required this.label,
    required this.from,
    required this.to,
    required this.rails,
    required this.sales,
    required this.revenueCents,
    required this.profitCents,
    required this.revenueWithoutCostCents,
    required this.top,
    required this.lowStock,
    required this.diffs,
    required this.canceled,
    required this.late,
    required this.lateCents,
    this.refundsCount = 0,
    this.refundedCents = 0,
    this.refundedByRail = const {},
    this.expiring = const [],
  });

  final String label;
  final DateTime from, to; // [from, to)
  final Map<String, int> rails; // settled applied money that arrived in the period
  final int sales; // committed in the period
  final int revenueCents; // their total
  final int profitCents; // sale - cost, only on lines with a cost
  final int revenueWithoutCostCents; // lines with no cost: not in the profit
  final List<TopProduct> top;
  final List<LowStock> lowStock;
  final List<CashDiff> diffs;
  final int canceled; // sales abandoned, by the day they were opened
  final int late; // payments that arrived outside any sale
  final int lateCents;
  final int refundsCount; // refunds made in the period (of sales from any day)
  final int refundedCents;
  final Map<String, int> refundedByRail; // what went back, per rail, cash and manual alike
  final List<ExpiringLot> expiring; // lots with stock that are expired or expire within a week (as of now)

  int get netRevenueCents => revenueCents - refundedCents;
  int get receivedCents => rails.values.fold(0, (a, b) => a + b);
}

/// The periods the screen offers. [from, to) in local time.
enum Period { today, yesterday, week }

(DateTime, DateTime) periodRange(Period p, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  return switch (p) {
    Period.today => (today, DateTime(today.year, today.month, today.day + 1)),
    Period.yesterday => (DateTime(today.year, today.month, today.day - 1), today),
    Period.week => (DateTime(today.year, today.month, today.day - 6), DateTime(today.year, today.month, today.day + 1)),
  };
}

String periodLabel(Period p) => switch (p) {
  Period.today => 'Hoje',
  Period.yesterday => 'Ontem',
  Period.week => 'Últimos 7 dias',
};

extension StatementLedger on AppDb {
  Future<Statement> statement(String label, DateTime from, DateTime to) async {
    bool inRange(DateTime? t) => t != null && !t.isBefore(from) && t.isBefore(to);
    final rails = <String, int>{};
    var late = 0, lateCents = 0;
    for (final p in await (select(payments)..where((p) => p.status.isIn(['settled', 'late']))).get()) {
      if (!inRange(p.settledAt)) continue;
      if (p.status == 'late') {
        late++;
        lateCents += p.amountCents;
      } else {
        rails[p.rail] = (rails[p.rail] ?? 0) + p.amountCents - p.changeCents;
      }
    }

    final lines =
        await (select(saleItems).join([
              innerJoin(sales, sales.id.equalsExp(saleItems.saleId)),
              innerJoin(products, products.id.equalsExp(saleItems.productId)),
            ])..where(
              sales.status.isIn(['committed', 'refunded']) &
                  sales.committedAt.isBiggerOrEqualValue(from) &
                  sales.committedAt.isSmallerThanValue(to),
            ))
            .get();
    final soldSales = <int>{};
    var revenue = 0, profit = 0, noCost = 0;
    // sale - cost on the lines that have a cost (the cost the line had when sold)
    int profitOf(SaleItem i) =>
        i.unitCostCents == null ? 0 : i.totalCents - (i.unitCostCents! * i.qtyMilli / 1000).round();
    final byProduct = <int, TopProduct>{};
    final all = {for (final p in await select(products).get()) p.id: p};
    for (final r in lines) {
      final i = r.readTable(saleItems), prod = r.readTable(products);
      soldSales.add(i.saleId);
      revenue += i.totalCents;
      if (i.unitCostCents == null) noCost += i.totalCents;
      profit += profitOf(i);
      // variants add up under their group ("Camiseta", not one line per size)
      final key = prod.parentId ?? prod.id;
      final old = byProduct[key];
      byProduct[key] = (
        name: all[prod.parentId]?.name ?? prod.name,
        unit: prod.unit,
        qtyMilli: (old?.qtyMilli ?? 0) + i.qtyMilli,
        cents: (old?.cents ?? 0) + i.totalCents,
      );
    }
    final top = byProduct.values.toList()..sort((a, b) => b.cents.compareTo(a.cents));

    final low =
        await (select(products)
              ..where(
                (p) =>
                    p.active.equals(true) &
                    p.isGroup.equals(false) &
                    p.tracksStock.equals(true) &
                    p.stockMilli.isSmallerOrEqual(coalesce([p.minStockMilli, const Constant(0)])),
              )
              ..orderBy([(p) => OrderingTerm.asc(p.stockMilli), (p) => OrderingTerm.asc(p.name)])
              ..limit(10))
            .get();

    final diffs = <CashDiff>[];
    for (final s in await (select(cashSessions)..where((s) => s.closedAt.isNotNull())).get()) {
      if (!inRange(s.closedAt)) continue;
      final diff = (s.countedCashCents ?? 0) - (s.expectedCashCents ?? 0);
      if (diff == 0) continue;
      diffs.add((
        shiftId: s.id,
        attendant: await attendantName(s),
        diffCents: diff,
        reason: s.diffReason ?? '',
        at: '${s.closedAt}'.substring(0, 16),
      ));
    }

    // refunds are events of their own day: they come off the period they happen in, whatever day the sale was
    final refunded = <String, int>{};
    var refundedCents = 0, refundsCount = 0, refundedProfit = 0;
    for (final r in await select(refunds).get()) {
      if (!inRange(r.at)) continue;
      refundsCount++;
      refundedCents += r.totalCents;
      for (final l in await refundLinesOf(r.id)) {
        refunded[l.rail] = (refunded[l.rail] ?? 0) + l.amountCents;
      }
      for (final i in await (select(saleItems)..where((i) => i.saleId.equals(r.saleId))).get()) {
        refundedProfit += profitOf(i);
      }
    }

    final canceled = (await (select(
      sales,
    )..where((s) => s.status.equals('canceled'))).get()).where((s) => inRange(s.createdAt)).length;

    return Statement(
      label: label,
      from: from,
      to: to,
      rails: rails,
      sales: soldSales.length,
      revenueCents: revenue,
      profitCents: profit - refundedProfit,
      revenueWithoutCostCents: noCost,
      top: top.take(5).toList(),
      lowStock: [for (final p in low) (name: p.name, unit: p.unit, stockMilli: p.stockMilli)],
      diffs: diffs,
      canceled: canceled,
      late: late,
      lateCents: lateCents,
      refundsCount: refundsCount,
      refundedCents: refundedCents,
      refundedByRail: refunded,
      expiring: [
        for (final e in await expiringLots(DateTime.now()))
          (
            name: e.product.name,
            unit: e.product.unit,
            lot: e.lot.lotCode,
            balanceMilli: e.balanceMilli,
            expiresOn: e.lot.expiresOn!,
          ),
      ],
    );
  }
}

String _center(String s, int cols) => s.length >= cols ? s : s.padLeft((cols + s.length) ~/ 2);

String _day(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

String _qty(int milli, String unit) => unit == 'kg' ? '${fmtDecimal(milli, 3)} kg' : '${milli ~/ 1000} un';

/// The statement as plain text, [cols] wide, for the thermal printer ([railNames] maps a rail to its label).
String statementText(Statement s, Map<String, String> railNames, {int cols = 32}) {
  final rule = '-' * cols;
  final rails = s.rails.entries.where((e) => e.value != 0).toList()..sort((a, b) => a.key.compareTo(b.key));
  return [
    _center('EXTRATO', cols),
    ...receiptRow(s.label, '', cols),
    rule,
    ...receiptRow('Vendas', '${s.sales}', cols),
    ...receiptRow('Faturamento', brl(s.revenueCents), cols),
    if (s.refundsCount > 0) ...[
      ...receiptRow('Estornos (${s.refundsCount})', '-${brl(s.refundedCents)}', cols),
      ...receiptRow('Faturamento líquido', brl(s.netRevenueCents), cols),
    ],
    if (s.profitCents != 0 || s.revenueWithoutCostCents != s.revenueCents)
      ...receiptRow('Lucro', brl(s.profitCents), cols),
    if (s.revenueWithoutCostCents > 0) ...receiptRow('  sem custo cadastrado', brl(s.revenueWithoutCostCents), cols),
    rule,
    'RECEBIDO',
    for (final e in rails) ...receiptRow(railNames[e.key] ?? e.key, brl(e.value), cols),
    ...receiptRow('Total recebido', brl(s.receivedCents), cols),
    for (final e in s.refundedByRail.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))
      ...receiptRow('Devolvido ${railNames[e.key] ?? e.key}', '-${brl(e.value)}', cols),
    if (s.late > 0) ...receiptRow('Fora de venda (${s.late})', brl(s.lateCents), cols),
    if (s.top.isNotEmpty) ...[
      rule,
      'MAIS VENDIDOS',
      for (final t in s.top) ...receiptRow('${t.name}  ${_qty(t.qtyMilli, t.unit)}', brl(t.cents), cols),
    ],
    if (s.lowStock.isNotEmpty) ...[
      rule,
      'ESTOQUE ACABANDO',
      for (final l in s.lowStock) ...receiptRow(l.name, _qty(l.stockMilli, l.unit), cols),
    ],
    if (s.expiring.isNotEmpty) ...[
      rule,
      'VENCIMENTOS',
      for (final e in s.expiring)
        ...receiptRow('${e.name} ${e.lot} ${_qty(e.balanceMilli, e.unit)}', _day(e.expiresOn), cols),
    ],
    if (s.diffs.isNotEmpty || s.canceled > 0) ...[
      rule,
      'CONFERENCIA',
      if (s.canceled > 0) ...receiptRow('Vendas canceladas', '${s.canceled}', cols),
      for (final d in s.diffs) ...[
        ...receiptRow(
          'Caixa #${d.shiftId} ${d.attendant}',
          '${d.diffCents > 0 ? '+' : '-'}${brl(d.diffCents.abs())}',
          cols,
        ),
        ...receiptRow('  ${d.reason}', '', cols),
      ],
    ],
    '',
    _center('IBIRAPAY', cols),
  ].join('\n');
}
