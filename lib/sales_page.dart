// Vendas (plan section 15, slice D): the sales of a period, each one openable, and the owner-only refund. Also the
// manual returns still to be sent. The rules are in refund.dart; this file is the screens.
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';

import 'cash_page.dart' show printCols, printSlip;
import 'codes.dart';
import 'db.dart';
import 'payment_page.dart' show railNames;
import 'products_page.dart' show fmtQty;
import 'refund.dart';
import 'settings_page.dart' show requireOwner;
import 'statement.dart' show Period, periodRange;
import 'ui/l10n.dart';
import 'ui/theme.dart';
import 'ui/widgets.dart';

/// Hoje / Ontem / 7 dias on screen (`periodLabel` in statement.dart stays for the printed and e-mailed reports).
String periodText(AppLocalizations l, Period p) => switch (p) {
  Period.today => l.periodToday,
  Period.yesterday => l.periodYesterday,
  Period.week => l.periodWeek,
};

class SalesPage extends StatefulWidget {
  const SalesPage({super.key, required this.db});
  final AppDb db;

  @override
  State<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage> {
  Period _period = Period.today;
  List<Sale> _sales = [];
  Map<int, List<String>> _rails = {}; // sale id -> settled rails, in payment order
  Map<int, String> _reversed = {}; // sale id -> the DePix word that reversed it (a fact, not a status)
  List<OwedRefund> _owed = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = widget.db;
    final (from, to) = periodRange(_period, DateTime.now());
    final list =
        await (db.select(db.sales)
              ..where(
                (s) =>
                    s.status.isIn(['committed', 'refunded']) &
                    s.committedAt.isBiggerOrEqualValue(from) &
                    s.committedAt.isSmallerThanValue(to),
              )
              ..orderBy([(s) => OrderingTerm.desc(s.id)]))
            .get();
    final ids = [for (final s in list) s.id];
    final pays = ids.isEmpty
        ? const <Payment>[]
        : await (db.select(db.payments)
                ..where((p) => p.saleId.isIn(ids) & p.status.equals('settled'))
                ..orderBy([(p) => OrderingTerm.asc(p.id)]))
              .get();
    final rails = <int, List<String>>{};
    for (final p in pays) {
      final r = rails.putIfAbsent(p.saleId, () => []);
      if (!r.contains(p.rail)) r.add(p.rail);
    }
    final reversed = <int, String>{};
    if (ids.isNotEmpty) {
      for (final r in await (db.select(db.depixReversals)..where((r) => r.saleId.isIn(ids))).get()) {
        reversed[r.saleId] = r.word;
      }
    }
    final owed = await db.owedRefunds();
    if (mounted) {
      setState(() {
        _sales = list;
        _rails = rails;
        _reversed = reversed;
        _owed = owed;
      });
    }
  }

  void _say(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _markSent(OwedRefund o) async {
    final l = context.l;
    // closing a debt to the customer is as much the owner's call as opening it
    if (!await requireOwner(context, widget.db, l.ownerActionSent) || !mounted) return;
    final ref = await promptText(
      context,
      title: l.owedRefundOf('${o.saleId}'),
      label: l.sendRef(railLabel(l, o.line.rail)),
      helper: l.sendRefHelp,
      cancel: l.back,
      ok: l.alreadySent,
    );
    if (ref == null) return;
    try {
      await widget.db.markRefundSent(o.line.id, ref);
      await _load();
    } catch (e) {
      if (mounted) _say('$e');
    }
  }

  Future<void> _open(Sale s) async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _SaleSheet(db: widget.db, sale: s),
    );
    if (changed == true) await _load();
  }

  Widget _section(String text, TextTheme t) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
    child: Text(text, style: t.labelLarge?.copyWith(color: Palette.muted, letterSpacing: .5)),
  );

  Widget _owedCard(OwedRefund o, AppLocalizations l, TextTheme t) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l.saleNo('${o.saleId}')} · ${railLabel(l, o.line.rail)}',
                  style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(o.reason, style: t.bodySmall?.copyWith(color: Palette.muted)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(brl(o.line.amountCents), style: t.titleMedium?.merge(tabular).copyWith(fontWeight: FontWeight.w700)),
              TextButton(onPressed: () => _markSent(o), child: Text(l.alreadySent)),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _saleCard(Sale s, AppLocalizations l, TextTheme t) {
    final rails = [for (final r in _rails[s.id] ?? const <String>[]) railLabel(l, r)].join(' + ');
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(s),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.saleNo('${s.id}'), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    Text(
                      '${'${s.committedAt}'.substring(11, 16)}${rails.isEmpty ? '' : ' · $rails'}',
                      style: t.bodySmall?.copyWith(color: Palette.muted),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(brl(s.totalCents), style: t.titleMedium?.merge(tabular).copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  if (_reversed.containsKey(s.id))
                    Tag(l.tagDepixReversed, danger: true)
                  else if (s.status == 'refunded')
                    Tag(l.tagRefunded, danger: true)
                  else
                    Tag.ok(l.tagPaid),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.salesTitle)),
      body: SafeArea(
        child: ContentWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
            children: [
              SegmentedButton<Period>(
                showSelectedIcon: false,
                segments: [for (final p in Period.values) ButtonSegment(value: p, label: Text(periodText(l, p)))],
                selected: {_period},
                onSelectionChanged: (v) {
                  _period = v.first;
                  _load();
                },
              ),
              if (_owed.isNotEmpty) ...[
                _section(l.owedTitle('${_owed.length}'), t),
                for (final o in _owed) _owedCard(o, l, t),
              ],
              _section(l.salesSection, t),
              if (_sales.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(child: Text(l.noSales)),
                ),
              if (isDesktopWide(context))
                for (var i = 0; i < _sales.length; i += 2)
                  PairRow(
                    a: _saleCard(_sales[i], l, t),
                    b: i + 1 < _sales.length ? _saleCard(_sales[i + 1], l, t) : null,
                  )
              else
                for (final s in _sales) Padding(padding: const EdgeInsets.only(bottom: 8), child: _saleCard(s, l, t)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SaleSheet extends StatefulWidget {
  const _SaleSheet({required this.db, required this.sale});
  final AppDb db;
  final Sale sale;

  @override
  State<_SaleSheet> createState() => _SaleSheetState();
}

class _SaleSheetState extends State<_SaleSheet> {
  List<(SaleItem, String)> _items = [];
  List<Payment> _pays = [];
  Refund? _refund;
  List<RefundLine> _lines = [];
  List<DepixReversal> _revs = []; // MED markers: the money is already back at the customer
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = widget.db, id = widget.sale.id;
    final items = await db.saleLines(id);
    final pays = (await db.watchPayments(id).first).where((p) => p.status == 'settled').toList();
    final refund = await db.refundOf(id);
    final lines = refund == null ? <RefundLine>[] : await db.refundLinesOf(refund.id);
    // the DePix reversal marker belongs on the sheet the refund would be started from: the money is
    // already back at the customer, and the operator must see that before being offered a refund
    final revs = await (db.select(db.depixReversals)..where((r) => r.saleId.equals(id))).get();
    if (mounted) {
      setState(() {
        _items = items;
        _pays = pays;
        _refund = refund;
        _lines = lines;
        _revs = revs;
      });
    }
  }

  Future<void> _refundIt() async {
    if (_busy) return;
    setState(() => _busy = true); // before the first await: a double tap must not start two refund flows
    final l = context.l;
    var refunded = false;
    try {
      if (!await requireOwner(context, widget.db, l.ownerActionRefund) || !mounted) return;
      final drawer = _pays.where((p) => p.rail == 'cash').fold(0, (a, p) => a + p.amountCents - p.changeCents);
      final rails = {for (final p in _pays) railLabel(l, p.rail)}.join(' + ');
      // reason and confirmation on one sheet: the red button names the amount, nothing happens before it
      final reason = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _RefundSheet(sale: widget.sale, rails: rails, drawerCents: drawer),
      );
      if (reason == null || !mounted) return;
      final r = await widget.db.refundSale(widget.sale.id, reason);
      refunded = true;
      final lines = await widget.db.refundLinesOf(r.id);
      final text = refundSlipText(
        saleId: widget.sale.id,
        when: '${r.at}'.substring(0, 16),
        reason: reason,
        lines: [
          for (final l in lines)
            (label: railNames[l.rail] ?? l.rail, cents: l.amountCents, drawer: l.method == 'drawer'),
        ],
        cols: await printCols(widget.db),
      );
      final err = await printSlip(text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err ?? l.saleRefundedDone)));
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      // cancelled or failed before the refund: the button works again; after it, the sale is no longer committed
      if (!refunded && mounted) setState(() => _busy = false);
    }
  }

  static String _lineState(AppLocalizations l, RefundLine x) => x.status != 'done'
      ? l.refundToSend
      : x.method == 'drawer'
      ? l.refundDrawerOut
      : l.refundSentRef(x.ref ?? '');

  @override
  Widget build(BuildContext context) {
    final l = context.l, t = Theme.of(context).textTheme;
    final s = widget.sale;
    Widget row(String a, String b, [TextStyle? st]) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(a, style: st)),
          Text(b, style: (st ?? t.bodyMedium)?.merge(tabular)),
        ],
      ),
    );
    final refunded = _refund != null || s.status == 'refunded';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(l.saleNo('${s.id}'), style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    if (_revs.isNotEmpty)
                      Tag(l.tagDepixReversed, danger: true)
                    else if (refunded)
                      Tag(l.tagRefunded, danger: true)
                    else
                      Tag.ok(l.tagPaid),
                  ],
                ),
                Text('${s.committedAt}'.substring(0, 16), style: t.bodySmall?.copyWith(color: Palette.muted)),
                const Divider(height: 24),
                for (final (i, unit) in _items)
                  row('${i.name}  ${fmtQty(i.qtyMilli, unit)}${unit == 'kg' ? '' : ' un'}', brl(i.totalCents)),
                const Divider(height: 24),
                row(l.total, brl(s.totalCents), t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                for (final p in _pays) row(railLabel(l, p.rail), brl(p.amountCents - p.changeCents)),
                if (_refund != null) ...[
                  const Divider(height: 24),
                  Text(l.refundAt('${_refund!.at}'.substring(0, 16), _refund!.reason), style: t.bodyMedium),
                  for (final x in _lines) row('${railLabel(l, x.rail)} · ${_lineState(l, x)}', brl(x.amountCents)),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // stacked full width: "Reembolsar venta" does not fit half a 320 dp sheet.
              // A reversed DePix has no refund to offer: the MED already returned that money (the tag
              // above says so), and refundSale refuses it as well — the button does not lie.
              if (s.status == 'committed' && _revs.isEmpty) ...[
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Palette.danger,
                    side: const BorderSide(color: Palette.danger),
                  ),
                  onPressed: _busy ? null : _refundIt,
                  icon: const Icon(Icons.undo),
                  label: Text(l.refundSale),
                ),
                const SizedBox(height: 8),
              ],
              FilledButton(onPressed: () => Navigator.pop(context, _refund != null), child: Text(l.close)),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Estornar esta venda?": the reason, what happens to the money and the stock, and the red button. Pops the reason.
class _RefundSheet extends StatefulWidget {
  const _RefundSheet({required this.sale, required this.rails, required this.drawerCents});
  final Sale sale;
  final String rails;
  final int drawerCents;

  @override
  State<_RefundSheet> createState() => _RefundSheetState();
}

class _RefundSheetState extends State<_RefundSheet> {
  String? _chip;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String _reason(AppLocalizations l) {
    final n = _note.text.trim();
    if (_chip == null) return '';
    if (_chip == l.reasonOther) return n;
    return n.isEmpty ? _chip! : '$_chip: $n';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, t = Theme.of(context).textTheme;
    final s = widget.sale, drawer = widget.drawerCents, manual = s.totalCents - drawer;
    final reason = _reason(l);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.refundThisSale, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      text: '${l.saleNo('${s.id}')}${widget.rails.isEmpty ? '' : ' · ${widget.rails}'} · ',
                      children: [
                        TextSpan(
                          text: brl(s.totalCents),
                          style: const TextStyle(fontWeight: FontWeight.w700, color: Palette.ink),
                        ),
                      ],
                    ),
                    style: t.bodyMedium?.copyWith(color: Palette.muted),
                  ),
                  const SizedBox(height: 16),
                  Text(l.refundReason, style: t.labelLarge?.copyWith(color: Palette.muted)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final r in [l.reasonQuit, l.reasonDefect, l.reasonTypo, l.reasonOther])
                        ChoiceChip(
                          label: Text(r),
                          showCheckmark: false,
                          selected: _chip == r,
                          onSelected: (_) => setState(() => _chip = r),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _note,
                    decoration: InputDecoration(labelText: _chip == l.reasonOther ? l.reasonWhich : l.reasonDetail),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    [
                      if (drawer > 0) l.refundDrawer(brl(drawer)),
                      if (manual > 0) l.refundManual(brl(manual)),
                      l.refundFinal,
                    ].join('\n'),
                    style: t.bodyMedium?.copyWith(color: Palette.muted),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: Palette.danger),
                  onPressed: reason.isEmpty ? null : () => Navigator.pop(context, reason),
                  child: Text(l.refundAmount(brl(s.totalCents))),
                ),
                const SizedBox(height: 8),
                OutlinedButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
