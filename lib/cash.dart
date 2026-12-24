// Caixa por turno: the numbers of one shift, frozen as JSON when it closes, and the paper they print on.
// Money = integer centavos. Pure (no DB, no Flutter): the ledger that fills it lives in db.dart (CashLedger).
import 'dart:convert';

import 'codes.dart' show brl;
import 'printer.dart' show receiptRow;

typedef CashMoveLine = ({String kind, int cents, String reason, String at});

/// An open sale of the shift that still holds money (settled or on its way) when the shift closes. It stays open and
/// is finished in a later shift; the report only says it exists, so the close can never be blocked by a rail that
/// never answers.
typedef ParkedSale = ({int saleId, int settledCents, int pendingCents});

class ShiftSummary {
  const ShiftSummary({
    required this.attendant,
    required this.openedAt,
    required this.floatCents,
    required this.rails,
    required this.moves,
    this.closedAt,
    this.sales = 0,
    this.canceled = 0,
    this.late = 0,
    this.parked = const [],
    this.countedCents,
    this.diffReason,
  });

  final String attendant;
  final String openedAt; // 'yyyy-MM-dd HH:mm'
  final String? closedAt;
  final int floatCents;

  /// Settled money received while the shift was open, per rail, applied amounts (amount - change), cash included.
  /// `late` rows, pending and expired ones never count.
  final Map<String, int> rails;
  final List<CashMoveLine> moves;
  final int sales; // committed in the shift
  final int canceled;
  final int late; // late payments that arrived in the shift: outside every sale, for the owner to handle
  final List<ParkedSale> parked;
  final int? countedCents;
  final String? diffReason;

  int get cashSalesCents => rails['cash'] ?? 0;
  int get suprimentoCents => _sum('suprimento');
  int get sangriaCents => _sum('sangria');
  int get refundCents => _sum('refund'); // cash given back for refunded sales
  int _sum(String kind) => moves.where((m) => m.kind == kind).fold(0, (s, m) => s + m.cents);

  /// What should be in the drawer: float + cash taken + suprimento - sangria - cash refunds.
  int get expectedCents => floatCents + cashSalesCents + suprimentoCents - sangriaCents - refundCents;
  int? get diffCents => countedCents == null ? null : countedCents! - expectedCents;

  ShiftSummary closed({required String at, required int counted, String? reason}) => ShiftSummary(
    attendant: attendant,
    openedAt: openedAt,
    closedAt: at,
    floatCents: floatCents,
    rails: rails,
    moves: moves,
    sales: sales,
    canceled: canceled,
    late: late,
    parked: parked,
    countedCents: counted,
    diffReason: reason,
  );

  String toJson() => jsonEncode({
    'attendant': attendant,
    'openedAt': openedAt,
    'closedAt': closedAt,
    'float': floatCents,
    'rails': rails,
    'moves': [
      for (final m in moves) {'k': m.kind, 'c': m.cents, 'r': m.reason, 'a': m.at},
    ],
    'sales': sales,
    'canceled': canceled,
    'late': late,
    'parked': [
      for (final p in parked) {'s': p.saleId, 'p': p.settledCents, 'w': p.pendingCents},
    ],
    'counted': countedCents,
    'reason': diffReason,
  });

  static ShiftSummary fromJson(String text) {
    final j = jsonDecode(text) as Map<String, dynamic>;
    return ShiftSummary(
      attendant: j['attendant'] as String,
      openedAt: j['openedAt'] as String,
      closedAt: j['closedAt'] as String?,
      floatCents: j['float'] as int,
      rails: {for (final e in (j['rails'] as Map<String, dynamic>).entries) e.key: e.value as int},
      moves: [
        for (final m in j['moves'] as List<dynamic>)
          (
            kind: (m as Map<String, dynamic>)['k'] as String,
            cents: m['c'] as int,
            reason: m['r'] as String,
            at: m['a'] as String,
          ),
      ],
      sales: j['sales'] as int,
      canceled: j['canceled'] as int,
      late: j['late'] as int,
      parked: [
        for (final p in j['parked'] as List<dynamic>)
          (saleId: (p as Map<String, dynamic>)['s'] as int, settledCents: p['p'] as int, pendingCents: p['w'] as int),
      ],
      countedCents: j['counted'] as int?,
      diffReason: j['reason'] as String?,
    );
  }
}

String _center(String s, int cols) => s.length >= cols ? s : s.padLeft((cols + s.length) ~/ 2);

/// Slip of one suprimento / sangria, for the drawer's paper trail.
String moveSlipText({
  required String kind,
  required int cents,
  required String reason,
  required String attendant,
  required String when,
  required int shiftId,
  int cols = 32,
}) {
  final rule = '-' * cols;
  return [
    _center(switch (kind) {
      'sangria' => 'SANGRIA DE CAIXA',
      'refund' => 'ESTORNO EM DINHEIRO',
      _ => 'SUPRIMENTO DE CAIXA',
    }, cols),
    ...receiptRow('Caixa #$shiftId', when, cols),
    ...receiptRow('Atendente', attendant, cols),
    rule,
    ...receiptRow(kind == 'suprimento' ? 'Colocado' : (kind == 'refund' ? 'Devolvido' : 'Retirado'), brl(cents), cols),
    ...receiptRow('Motivo: $reason', '', cols),
    '',
    '',
    _center('Assinatura', cols),
    '',
    _center('IBIRAPAY', cols),
  ].join('\n');
}

/// The closing report of a shift ([railNames] maps a payment rail to its label). The expected cash is printed:
/// the count is checked against it, not blind (owner 10-27).
String closingText(int shiftId, ShiftSummary s, Map<String, String> railNames, {int cols = 32}) {
  final rule = '-' * cols;
  final others = s.rails.entries.where((e) => e.key != 'cash' && e.value != 0).toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  final diff = s.diffCents;
  return [
    _center('FECHAMENTO DE CAIXA', cols),
    ...receiptRow('Caixa #$shiftId', s.attendant, cols),
    ...receiptRow('Abriu', s.openedAt, cols),
    if (s.closedAt != null) ...receiptRow('Fechou', s.closedAt!, cols),
    rule,
    ...receiptRow('Vendas', '${s.sales}', cols),
    if (s.canceled > 0) ...receiptRow('Canceladas', '${s.canceled}', cols),
    for (final e in others) ...receiptRow(railNames[e.key] ?? e.key, brl(e.value), cols),
    rule,
    'DINHEIRO',
    ...receiptRow('Fundo inicial', brl(s.floatCents), cols),
    ...receiptRow('Vendas em dinheiro', brl(s.cashSalesCents), cols),
    ...receiptRow('Suprimentos', brl(s.suprimentoCents), cols),
    ...receiptRow('Sangrias', '-${brl(s.sangriaCents)}', cols),
    if (s.refundCents > 0) ...receiptRow('Estornos em dinheiro', '-${brl(s.refundCents)}', cols),
    for (final m in s.moves)
      ...receiptRow(
        '  ${m.at.substring(11, 16)} ${m.kind == 'suprimento' ? '+' : '-'} ${m.reason}',
        brl(m.cents),
        cols,
      ),
    ...receiptRow('ESPERADO', brl(s.expectedCents), cols),
    if (s.countedCents != null) ...receiptRow('CONTADO', brl(s.countedCents!), cols),
    if (diff != null) ...receiptRow(diff == 0 ? 'Diferença' : (diff > 0 ? 'SOBRA' : 'FALTA'), brl(diff.abs()), cols),
    if (s.diffReason != null) ...receiptRow('Motivo: ${s.diffReason}', '', cols),
    if (s.late > 0) ...[rule, ...receiptRow('Pagamentos recebidos fora da venda: ${s.late}', '', cols)],
    if (s.parked.isNotEmpty) ...[
      rule,
      'VENDAS EM ABERTO',
      ...receiptRow('Seguem no próximo caixa', '', cols),
      for (final p in s.parked)
        ...receiptRow(
          '  #${p.saleId} pago ${brl(p.settledCents)}',
          p.pendingCents > 0 ? 'pendente ${brl(p.pendingCents)}' : '',
          cols,
        ),
    ],
    '',
    _center('Conferido por', cols),
    '',
    _center('IBIRAPAY', cols),
  ].join('\n');
}
