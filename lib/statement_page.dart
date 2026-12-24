// Extrato screen: pick the period, read the blocks, print. The numbers come from statement.dart.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'cash_page.dart' show printCols, printSlip;
import 'codes.dart';
import 'backup_db.dart' show buildCsv;
import 'db.dart';
import 'mail_outbox.dart';
import 'payment_page.dart' show railNames;
import 'sales_page.dart';
import 'statement.dart';
import 'ui/l10n.dart';
import 'ui/theme.dart';
import 'ui/widgets.dart';

class StatementPage extends StatefulWidget {
  const StatementPage({super.key, required this.db});
  final AppDb db;

  @override
  State<StatementPage> createState() => _StatementPageState();
}

class _StatementPageState extends State<StatementPage> {
  // null = the open shift (money keyed on when it arrived, so the shift is just another period)
  Period? _period = Period.today;
  Statement? _s;
  CashSession? _shift;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final now = DateTime.now();
    final shift = await widget.db.currentShift();
    final Statement s;
    if (_period == null && shift != null) {
      s = await widget.db.statement('Caixa #${shift.id}', shift.openedAt, now.add(const Duration(minutes: 1)));
    } else {
      final p = _period ?? Period.today;
      final (from, to) = periodRange(p, now);
      s = await widget.db.statement(periodLabel(p), from, to);
    }
    if (mounted) {
      setState(() {
        _shift = shift;
        _s = s;
      });
    }
  }

  /// Queues the statement (and the sales CSV of the period) for the owner's e-mail. The period is recomputed NOW ("Caixa
  /// atual" runs to this instant), the text and the CSV come from one read of the database, and a period can be queued
  /// once per hour (the id says so): a pile of manual extratos cannot crowd out the shift closings.
  Future<void> _mail() async {
    if (_s == null) return;
    final now = DateTime.now();
    final shift = await widget.db.currentShift();
    final (from, to, label) = _period == null && shift != null
        ? (shift.openedAt, now.add(const Duration(minutes: 1)), 'Caixa #${shift.id}')
        : (_s!.from, _s!.to, _s!.label);
    final queued = await widget.db.transaction(() async {
      final s = await widget.db.statement(label, from, to);
      final csv = (await buildCsv(widget.db, since: from, until: to, committedOnly: true))['vendas.csv'];
      final slug = label.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
      String two(int n) => n.toString().padLeft(2, '0');
      return widget.db.enqueueReport(
        kind: 'extrato',
        title: 'Extrato · $label',
        body: statementText(s, railNames, cols: 40),
        csvName: 'vendas.csv',
        csv: csv == null ? null : Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(csv)]),
        outboxId: 'extrato-$slug-${now.year}${two(now.month)}${two(now.day)}${two(now.hour)}',
        relayId: await relayIdentity(widget.db),
      );
    });
    MailPump.of(widget.db).kick().ignore();
    if (mounted) {
      final l = context.l;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              queued > 0
                  ? l.mailQueued
                  : queued == reportLimit
                  ? l.mailLimit('$maxManualExtratosPerDay')
                  : l.mailDup,
            ),
          ),
        );
    }
  }

  Future<void> _print() async {
    final s = _s;
    if (s == null) return;
    final err = await printSlip(statementText(s, railNames, cols: await printCols(widget.db)));
    if (err != null && mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
  }

  Widget _kpi(String label, String value, {Color? color, String? note}) => Expanded(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Palette.muted, fontSize: 13)),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: tabular.copyWith(fontSize: 22, fontWeight: FontWeight.w800, color: color ?? Palette.ink),
              ),
            ),
            if (note != null) Text(note, style: const TextStyle(color: Palette.muted, fontSize: 11)),
          ],
        ),
      ),
    ),
  );

  Widget _section(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
    child: Text(title.toUpperCase(), style: const TextStyle(color: Palette.muted, fontSize: 12, letterSpacing: .6)),
  );

  /// A card of rows (label left, amount right), hairlines between; [lead] puts a widget before a label.
  Widget _card(List<({Widget? lead, String label, String value, TextStyle? style})> rows) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        children: [
          for (final (i, r) in rows.indexed) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  if (r.lead != null) ...[r.lead!, const SizedBox(width: 12)],
                  Expanded(child: Text(r.label, style: r.style)),
                  const SizedBox(width: 8),
                  Text(r.value, style: tabular.merge(r.style).copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ],
      ),
    ),
  );

  ({Widget? lead, String label, String value, TextStyle? style}) _row(
    String label,
    String value, {
    Widget? lead,
    TextStyle? style,
  }) => (lead: lead, label: label, value: value, style: style);

  String _qty(int milli, String unit) => unit == 'kg' ? '${fmtDecimal(milli, 3)} kg' : '${milli ~/ 1000} un';

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = _s;
    String period(Period? p) => p == null ? l.stmtShiftNow : periodText(l, p);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.tabStatement),
        actions: [
          IconButton(
            tooltip: l.salesTitle,
            icon: const Icon(Icons.list_alt_outlined),
            onPressed: () => Navigator.push<void>(context, MaterialPageRoute(builder: (_) => SalesPage(db: widget.db))),
          ),
          IconButton(tooltip: l.stmtMail, icon: const Icon(Icons.mail_outline), onPressed: _mail),
          IconButton(tooltip: l.print, icon: const Icon(Icons.print_outlined), onPressed: _print),
        ],
      ),
      body: SafeArea(
        child: ContentWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
            children: [
              SegmentedButton<Period?>(
                showSelectedIcon: false,
                segments: [
                  for (final p in [...Period.values, if (_shift != null) null])
                    ButtonSegment(
                      value: p,
                      // "Yesterday" must shrink, never break mid-word, in a quarter of 320 dp
                      label: FittedBox(fit: BoxFit.scaleDown, child: Text(period(p), maxLines: 1)),
                    ),
                ],
                selected: {_period},
                onSelectionChanged: (v) {
                  _period = v.first;
                  _load();
                },
              ),
              const SizedBox(height: 12),
              if (s == null)
                const Center(child: CircularProgressIndicator())
              else ...[
                () {
                  final kpis = [
                    _kpi(l.kpiNet, brl(s.netRevenueCents)),
                    _kpi(
                      l.kpiProfit,
                      brl(s.profitCents),
                      note: s.revenueWithoutCostCents > 0
                          ? '${l.profitNoCost}: ${brl(s.revenueWithoutCostCents)}'
                          : null,
                    ),
                    _kpi(l.kpiSales, '${s.sales}'),
                    _kpi(
                      l.kpiRefunds,
                      s.refundsCount > 0 ? brl(s.refundedCents) : brl(0),
                      color: s.refundsCount > 0 ? Palette.danger : null,
                      note: s.refundsCount > 0 ? '${s.refundsCount}' : null,
                    ),
                  ];
                  Widget row(List<Widget> k) => Row(
                    crossAxisAlignment: isDesktopWide(context) ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
                    children: [
                      for (final (i, w) in k.indexed) ...[if (i > 0) const SizedBox(width: 8), w],
                    ],
                  );
                  // wide: one row of four; the phone keeps two rows of two
                  return isDesktopWide(context)
                      ? IntrinsicHeight(child: row(kpis)) // equal heights
                      : Column(children: [row(kpis.sublist(0, 2)), const SizedBox(height: 8), row(kpis.sublist(2))]);
                }(),
                _section(l.receivedByRail),
                _card([
                  for (final e in s.rails.entries.where((e) => e.value != 0))
                    _row(railLabel(l, e.key), brl(e.value), lead: RailIcon(e.key, size: 32)),
                  _row(l.receivedTotal, brl(s.receivedCents), style: const TextStyle(fontWeight: FontWeight.w700)),
                  for (final e in s.refundedByRail.entries)
                    _row(l.returnedRail(railLabel(l, e.key)), '-${brl(e.value)}'),
                  if (s.late > 0) _row(l.outsideSales('${s.late}'), brl(s.lateCents)),
                ]),
                if (s.top.isNotEmpty) ...[
                  _section(l.topSold),
                  _card([for (final p in s.top) _row('${p.name}  ${_qty(p.qtyMilli, p.unit)}', brl(p.cents))]),
                ],
                if (s.lowStock.isNotEmpty) ...[
                  _section(l.tagLow),
                  _card([for (final x in s.lowStock) _row(x.name, _qty(x.stockMilli, x.unit))]),
                ],
                if (s.expiring.isNotEmpty) ...[
                  _section(l.expiringTitle),
                  _card([
                    for (final e in s.expiring)
                      _row(
                        '${e.name} · ${l.lotWord} ${e.lot} · ${_qty(e.balanceMilli, e.unit)}',
                        '${e.expiresOn.day.toString().padLeft(2, '0')}/${e.expiresOn.month.toString().padLeft(2, '0')}/${e.expiresOn.year}',
                        style: e.expiresOn.isBefore(DateTime.now()) ? const TextStyle(color: Palette.danger) : null,
                      ),
                  ]),
                ],
                if (s.diffs.isNotEmpty || s.canceled > 0) ...[
                  _section(l.reconcileTitle),
                  _card([
                    if (s.canceled > 0) _row(l.canceledSales, '${s.canceled}'),
                    for (final d in s.diffs)
                      _row(
                        l.diffLine('${d.shiftId}', d.attendant, d.reason),
                        '${d.diffCents > 0 ? '+' : '-'}${brl(d.diffCents.abs())}',
                      ),
                  ]),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
