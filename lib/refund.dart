// Estorno de venda (plan section 15, slice D): a committed sale taken back whole. Nothing of the sale is edited or
// deleted: its status becomes 'refunded', stock comes back through the ledger ('return' moves), cash leaves the OPEN
// shift as a `refund` cash move, and every other rail is sent by hand and traced by the reference typed afterwards.
// Who may do it (owner PIN) is the screen's job (settings_page.dart requireOwner); the rules live here.
import 'package:drift/drift.dart';

import 'codes.dart' show brl;
import 'db.dart';
import 'drain.dart';
import 'printer.dart' show receiptRow;

/// A refund line still to be sent by hand, with enough to find the customer's payment.
typedef OwedRefund = ({RefundLine line, int saleId, String reason});

extension RefundLedger on AppDb {
  /// Takes back the committed sale [saleId]. Needs an open shift when part of it was paid in cash (that cash leaves
  /// the drawer). Returns the refund row.
  Future<Refund> refundSale(int saleId, String reason) => transaction(() async {
    final why = reason.trim();
    if (why.isEmpty) throw ArgumentError('informe o motivo do estorno');
    await guardNotDraining();
    final s = await sale(saleId);
    if (s.status != 'committed') throw StateError('só venda concluída pode ser estornada (venda $saleId: ${s.status})');
    // a DePix reversed by MED is money the bank already returned to the customer: refunding the sale
    // again would pay the same money twice (review HIGH 11-17). The marker is the fact; the sale is
    // not edited by it, so the check lives here, where the money decision is made.
    final reversed = await (select(depixReversals)..where((r) => r.saleId.equals(saleId))).get();
    if (reversed.isNotEmpty) {
      throw StateError(
        'venda $saleId tem Pix revertido pelo MED: o dinheiro já voltou ao cliente pelo banco, '
        'estornar de novo pagaria duas vezes',
      );
    }
    final paid = await (select(payments)..where((p) => p.saleId.equals(saleId) & p.status.equals('settled'))).get();
    final lines = [
      for (final p in paid)
        if (p.amountCents - p.changeCents > 0) (payment: p, cents: p.amountCents - p.changeCents),
    ];
    final total = lines.fold(0, (a, l) => a + l.cents);
    if (total != s.totalCents) throw StateError('pagamentos (${total}c) não fecham a venda (${s.totalCents}c)');
    final shift = await currentShift();
    if (lines.any((l) => l.payment.rail == 'cash') && shift == null) throw const NoShift();

    final refund = await into(refunds).insertReturning(
      RefundsCompanion.insert(saleId: saleId, reason: why, totalCents: total, sessionId: Value(shift?.id)),
    );
    for (final l in lines) {
      final cash = l.payment.rail == 'cash';
      await into(refundLines).insert(
        RefundLinesCompanion.insert(
          refundId: refund.id,
          paymentId: l.payment.id,
          rail: l.payment.rail,
          amountCents: l.cents,
          method: cash ? 'drawer' : 'manual',
          status: cash ? 'done' : 'owed',
          doneAt: cash ? Value(DateTime.now()) : const Value.absent(),
        ),
      );
      if (cash) {
        await into(cashMoves).insert(
          CashMovesCompanion.insert(
            sessionId: shift!.id,
            kind: 'refund',
            amountCents: l.cents,
            reason: 'Estorno da venda #$saleId',
          ),
        );
      }
    }
    // back to where it came from: the sale's own stock moves (lot by lot); a sale older than the ledger has none
    final taken = await (select(stockMoves)..where((m) => m.ref.equals('sale:$saleId') & m.kind.equals('sale'))).get();
    if (taken.isNotEmpty) {
      for (final m in taken) {
        await applyStock(
          m.productId,
          -m.qtyMilli,
          'return',
          ref: 'refund:$saleId',
          note: why,
          lotId: m.lotId,
          reversing: true, // undoes a recorded move: independent of the product's flag today
        );
      }
    } else {
      // KNOWN LIMIT (owner accepted 10-28): a sale of a product that did not track stock has no moves, so if a future
      // toggle turned tracking on, this fallback would credit stock never taken. No screen flips tracks_stock today;
      // whoever builds that toggle must first snapshot the flag per sale item (sale_items) and use it here.
      for (final i in await (select(saleItems)..where((i) => i.saleId.equals(saleId))).get()) {
        await applyStock(i.productId, i.qtyMilli, 'return', ref: 'refund:$saleId', note: why);
      }
    }
    await (update(sales)..where((x) => x.id.equals(saleId))).write(const SalesCompanion(status: Value('refunded')));
    return refund;
  });

  /// Records how a manual return was sent ([ref]: Pix E2E, transaction hash...). Only an `owed` line changes.
  Future<void> markRefundSent(int lineId, String ref) async {
    final r = ref.trim();
    if (r.isEmpty) throw ArgumentError('informe a referência da devolução');
    final n = await (update(refundLines)..where((l) => l.id.equals(lineId) & l.status.equals('owed'))).write(
      RefundLinesCompanion(status: const Value('done'), ref: Value(r), doneAt: Value(DateTime.now())),
    );
    if (n == 0) throw StateError('devolução $lineId não está pendente');
  }

  /// Every manual return not sent yet, oldest first.
  Future<List<OwedRefund>> owedRefunds() async => [
    for (final r
        in await (select(refundLines).join([innerJoin(refunds, refunds.id.equalsExp(refundLines.refundId))])
              ..where(refundLines.status.equals('owed'))
              ..orderBy([OrderingTerm.asc(refundLines.id)]))
            .get())
      (line: r.readTable(refundLines), saleId: r.readTable(refunds).saleId, reason: r.readTable(refunds).reason),
  ];

  Future<Refund?> refundOf(int saleId) => (select(refunds)..where((r) => r.saleId.equals(saleId))).getSingleOrNull();

  Future<List<RefundLine>> refundLinesOf(int refundId) =>
      (select(refundLines)
            ..where((l) => l.refundId.equals(refundId))
            ..orderBy([(l) => OrderingTerm.asc(l.id)]))
          .get();
}

/// The refund slip: what goes back, how, and a line for the customer's signature.
String refundSlipText({
  required int saleId,
  required String when,
  required String reason,
  required List<({String label, int cents, bool drawer})> lines,
  int cols = 32,
}) {
  final rule = '-' * cols;
  final centered = 'ESTORNO DE VENDA'.padLeft((cols + 16) ~/ 2);
  return [
    centered,
    ...receiptRow('Venda #$saleId', when, cols),
    ...receiptRow('Motivo: $reason', '', cols),
    rule,
    for (final l in lines) ...receiptRow('${l.label}${l.drawer ? ' (gaveta)' : ' (a enviar)'}', brl(l.cents), cols),
    ...receiptRow('TOTAL', brl(lines.fold(0, (a, l) => a + l.cents)), cols),
    '',
    '',
    'Assinatura'.padLeft((cols + 10) ~/ 2),
  ].join('\n');
}
