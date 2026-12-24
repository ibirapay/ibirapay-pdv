// Caixa por turno, screens (plan section 15, slice A): open the shift, suprimento / sangria, close or change shift,
// the attendants list. The rules live in db.dart (CashLedger); the paper in cash.dart.
import 'dart:async';

import 'package:flutter/material.dart';

import 'cash.dart';
import 'codes.dart';
import 'db.dart';
import 'mail_outbox.dart';
import 'payment_page.dart' show railNames;
import 'printer.dart';
import 'ui/l10n.dart';
import 'ui/theme.dart';
import 'ui/widgets.dart' show ContentWidth;

/// The chips of a move's reason, in the shop's language (the chosen text is what gets stored and printed).
List<String> _reasons(AppLocalizations l, String kind) => kind == 'sangria'
    ? [l.reasonBank, l.reasonSupplier, l.reasonOwner, l.reasonOther]
    : [l.reasonChange, l.reasonFloat, l.reasonOther];

Future<int> printCols(AppDb db) async => int.tryParse(await db.setting('print.cols', '32')) ?? 32;

/// Prints [text]; null when it went out, else what to tell the operator (the data is already saved either way).
Future<String?> printSlip(String text) async {
  try {
    await printReceipt(text);
    return null;
  } on PrintError catch (e) {
    return 'Não imprimi: $e';
  }
}

/// True when a shift is open, offering "Abrir caixa" first when none is (selling needs one).
Future<bool> ensureShift(BuildContext context, AppDb db) async {
  if (await db.currentShift() != null) return true;
  if (!context.mounted) return false;
  return await showDialog<bool>(
        context: context,
        builder: (_) => ShiftDialog(db: db),
      ) ??
      false;
}

/// Opens a shift: the attendant by tap, the float prefilled with the cash counted when the last shift closed.
class ShiftDialog extends StatefulWidget {
  const ShiftDialog({super.key, required this.db});
  final AppDb db;

  @override
  State<ShiftDialog> createState() => _ShiftDialogState();
}

class _ShiftDialogState extends State<ShiftDialog> {
  List<Attendant>? _people;
  int? _pick;
  final _name = TextEditingController();
  final _float = TextEditingController(text: '0,00');
  String? _error;

  @override
  void initState() {
    super.initState();
    () async {
      final people = await widget.db.activeAttendants();
      final last = await widget.db.lastCountedCash();
      if (!mounted) return;
      setState(() {
        _people = people;
        _float.text = fmtDecimal(last, 2);
      });
    }();
  }

  @override
  void dispose() {
    _name.dispose();
    _float.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final float = parseBrl(_float.text);
    if (float == null || float < 0) {
      return setState(() => _error = context.l.floatInvalid);
    }
    try {
      final people = _people ?? const <Attendant>[];
      // the very first name can be typed here: a till without a PIN has its settings closed and could never sell
      final who = people.isEmpty ? await widget.db.addAttendant(_name.text) : _pick;
      if (who == null) {
        return setState(() => _error = context.l.tapYourName);
      }
      await widget.db.openShift(who, float);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _error = '$e'.replaceFirst(RegExp(r'^[A-Za-z]+: '), ''));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final people = _people, l = context.l;
    return AlertDialog(
      scrollable: true,
      icon: const Icon(Icons.point_of_sale, size: 40),
      title: Text(l.shiftOpenTitle),
      content: SizedBox(
        width: 420,
        child: people == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (people.isEmpty)
                    TextField(
                      controller: _name,
                      autofocus: true,
                      decoration: InputDecoration(labelText: l.yourName),
                      onSubmitted: (_) => _open(),
                    )
                  else ...[
                    Text(l.shiftWho),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final a in people)
                          ChoiceChip(
                            label: Text(a.name),
                            selected: _pick == a.id,
                            onSelected: (_) => setState(() => _pick = a.id),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextField(
                    controller: _float,
                    decoration: InputDecoration(labelText: l.floatLabel, prefixText: 'R\$ '),
                    onSubmitted: (_) => _open(),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(_error!, style: const TextStyle(color: Palette.danger)),
                    ),
                ],
              ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
        FilledButton(onPressed: people == null ? null : _open, child: Text(l.shiftOpenTitle)),
      ],
    );
  }
}

typedef _MoveInput = ({int cents, String reason});

class _MoveDialog extends StatefulWidget {
  const _MoveDialog({required this.kind});
  final String kind;

  @override
  State<_MoveDialog> createState() => _MoveDialogState();
}

class _MoveDialogState extends State<_MoveDialog> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String? _chip;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  int? get _cents => parseBrl(_amount.text);
  String _reason(AppLocalizations l) {
    final note = _note.text.trim();
    if (_chip == null) return '';
    if (_chip == l.reasonOther) return note;
    return note.isEmpty ? _chip! : '$_chip: $note';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final reason = _reason(l);
    final ok = (_cents ?? 0) > 0 && reason.isNotEmpty;
    final sangria = widget.kind == 'sangria';
    return AlertDialog(
      scrollable: true,
      icon: Icon(sangria ? Icons.arrow_circle_up_outlined : Icons.arrow_circle_down_outlined, size: 40),
      title: Text(sangria ? l.moveSangria : l.moveSuprimento),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _amount,
              autofocus: true,
              decoration: InputDecoration(labelText: l.amountValue, prefixText: 'R\$ '),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Text(l.reasonLabel),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in _reasons(l, widget.kind))
                  ChoiceChip(
                    label: Text(r),
                    showCheckmark: false,
                    selected: _chip == r,
                    onSelected: (_) => setState(() => _chip = r),
                  ),
              ],
            ),
            TextField(
              controller: _note,
              decoration: InputDecoration(labelText: _chip == l.reasonOther ? l.reasonWhich : l.reasonDetail),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.back)),
        FilledButton(
          onPressed: ok ? () => Navigator.pop<_MoveInput>(context, (cents: _cents!, reason: reason)) : null,
          child: Text(l.registerPrint),
        ),
      ],
    );
  }
}

typedef _CloseInput = ({int counted, String? reason, int? nextAttendant});

/// Closing: the expected cash is SHOWN (owner 10-27, not blind); a difference needs a reason. [change] adds the
/// attendant who takes over, whose float is the counted cash.
class _CloseDialog extends StatefulWidget {
  const _CloseDialog({required this.expected, required this.people, required this.change});
  final int expected;
  final List<Attendant> people;
  final bool change;

  @override
  State<_CloseDialog> createState() => _CloseDialogState();
}

class _CloseDialogState extends State<_CloseDialog> {
  late final _counted = TextEditingController();
  final _reason = TextEditingController();
  int? _next;

  @override
  void dispose() {
    _counted.dispose();
    _reason.dispose();
    super.dispose();
  }

  int? get _value => parseBrl(_counted.text);
  int? get _diff => _value == null ? null : _value! - widget.expected;
  bool get _ok =>
      _value != null &&
      _value! >= 0 &&
      (_diff == 0 || _reason.text.trim().isNotEmpty) &&
      (!widget.change || _next != null);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme, l = context.l;
    final diff = _diff;
    return AlertDialog(
      scrollable: true,
      icon: Icon(widget.change ? Icons.swap_horiz : Icons.lock_outline, size: 40),
      title: Text(widget.change ? l.changeShiftTitle : l.closeShiftTitle),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.expectedCash, style: t.bodyMedium?.copyWith(color: Palette.muted)),
            Text(brl(widget.expected), style: t.headlineMedium?.merge(tabular).copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            TextField(
              controller: _counted,
              autofocus: true,
              decoration: InputDecoration(labelText: l.countedCash, prefixText: 'R\$ '),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Text(
              diff == null
                  ? l.invalidValue
                  : diff == 0
                  ? l.diffOk
                  : diff > 0
                  ? l.diffOver(brl(diff))
                  : l.diffShort(brl(-diff)),
              style: t.titleMedium?.copyWith(color: diff == null || diff == 0 ? null : Palette.danger),
            ),
            if (diff != null && diff != 0)
              TextField(
                controller: _reason,
                decoration: InputDecoration(labelText: l.diffReason),
                onChanged: (_) => setState(() {}),
              ),
            if (widget.change) ...[
              const SizedBox(height: 16),
              Text(l.whoTakesOver(_value == null ? l.theCountedValue : brl(_value!))),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in widget.people)
                    ChoiceChip(
                      label: Text(a.name),
                      showCheckmark: false,
                      selected: _next == a.id,
                      onSelected: (_) => setState(() => _next = a.id),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.back)),
        FilledButton(
          onPressed: _ok
              ? () => Navigator.pop<_CloseInput>(context, (
                  counted: _value!,
                  reason: _diff == 0 ? null : _reason.text.trim(),
                  nextAttendant: _next,
                ))
              : null,
          child: Text(widget.change ? l.changeAndPrint : l.closeAndPrint),
        ),
      ],
    );
  }
}

/// A report on screen (monospace, as it prints) with a reprint button.
Future<void> showReport(BuildContext context, AppDb db, String Function(int cols) text, {required String title}) async {
  final cols = await printCols(db);
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          child: Text(text(cols), style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
        ),
      ),
      actions: [
        OutlinedButton.icon(
          icon: const Icon(Icons.print),
          label: Text(ctx.l.print),
          onPressed: () async {
            final err = await printSlip(text(cols));
            if (err != null && ctx.mounted) {
              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(err)));
            }
          },
        ),
        FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.l.close)),
      ],
    ),
  );
}

class CashPage extends StatefulWidget {
  const CashPage({super.key, required this.db});
  final AppDb db;

  @override
  State<CashPage> createState() => _CashPageState();
}

class _CashPageState extends State<CashPage> {
  CashSession? _shift;
  ShiftSummary? _sum;
  List<CashSession> _past = [];
  StreamSubscription<List<Payment>>? _sub;

  @override
  void initState() {
    super.initState();
    _load();
    // money arriving while the page is open (a Pix confirming) moves the expected cash
    _sub = widget.db.select(widget.db.payments).watch().listen((_) => _load());
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final shift = await widget.db.currentShift();
    final sum = shift == null ? null : await widget.db.shiftSummary(shift.id);
    final past = (await widget.db.recentShifts(11)).where((s) => s.closedAt != null).take(10).toList();
    if (mounted) {
      setState(() {
        _shift = shift;
        _sum = sum;
        _past = past;
      });
    }
  }

  void _say(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _move(String kind) async {
    final shift = _shift;
    if (shift == null) return;
    final input = await showDialog<_MoveInput>(
      context: context,
      builder: (_) => _MoveDialog(kind: kind),
    );
    if (input == null) return;
    try {
      await widget.db.addCashMove(kind, input.cents, input.reason);
      await _load();
      final m = _sum?.moves.lastOrNull;
      if (m != null) await _slip(shift.id, m);
    } catch (e) {
      if (mounted) _say('$e');
    }
  }

  Future<void> _slip(int shiftId, CashMoveLine m) async {
    final text = moveSlipText(
      kind: m.kind,
      cents: m.cents,
      reason: m.reason,
      attendant: _sum?.attendant ?? '',
      when: m.at.substring(0, 16),
      shiftId: shiftId,
      cols: await printCols(widget.db),
    );
    final err = await printSlip(text);
    if (err != null && mounted) _say(err);
  }

  Future<void> _close({required bool change}) async {
    final shift = _shift, sum = _sum, l = context.l;
    if (shift == null || sum == null) return;
    final others = [
      for (final a in await widget.db.activeAttendants())
        if (a.id != shift.attendantId) a,
    ];
    if (change && others.isEmpty) {
      return _say(l.addAttendantFirst);
    }
    if (!mounted) return;
    final input = await showDialog<_CloseInput>(
      context: context,
      builder: (_) => _CloseDialog(expected: sum.expectedCents, people: others, change: change),
    );
    if (input == null || !mounted) return;
    try {
      final closed = change
          ? (await widget.db.changeShift(
              shift.id,
              countedCents: input.counted,
              diffReason: input.reason,
              newAttendantId: input.nextAttendant!,
            )).closed
          : await widget.db.closeShift(shift.id, countedCents: input.counted, diffReason: input.reason);
      await _load();
      // the closing report goes to the owner's e-mail: queued first (the shift is already closed and saved), sent when
      // the network allows; a failure here never undoes the close
      try {
        await enqueueShiftReport(widget.db, shift.id);
        MailPump.of(widget.db).kick().ignore();
      } catch (e) {
        // not silent: the next start queues it again (reconcileShiftReports), and the owner is told
        if (mounted) _say(l.mailNotQueued('$e'));
      }
      if (!mounted) return;
      final cols = await printCols(widget.db);
      final err = await printSlip(closingText(shift.id, closed, railNames, cols: cols));
      if (!mounted) return;
      if (err != null) _say(err);
      await showReport(
        context,
        widget.db,
        (c) => closingText(shift.id, closed, railNames, cols: c),
        title: l.shiftClosedReport('${shift.id}'),
      );
      if (mounted && !change) Navigator.pop(context);
    } catch (e) {
      if (mounted) _say('$e');
    }
  }

  Future<void> _open() async {
    if (await showDialog<bool>(
          context: context,
          builder: (_) => ShiftDialog(db: widget.db),
        ) ??
        false) {
      await _load();
    }
  }

  Future<void> _showPast(CashSession s) async {
    final snap = s.snapshot;
    if (snap == null) return;
    final sum = ShiftSummary.fromJson(snap);
    await showReport(
      context,
      widget.db,
      (c) => closingText(s.id, sum, railNames, cols: c),
      title: context.l.shiftTitle('${s.id}'),
    );
  }

  /// A card of labelled amounts, like a receipt: the label left, the amount right, hairlines between.
  Widget _lines(List<(String, String, {bool bold})> rows) => Column(
    children: [
      for (final (i, r) in rows.indexed) ...[
        if (i > 0) const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(r.$1, style: const TextStyle(color: Palette.muted)),
              ),
              Text(r.$2, style: tabular.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ],
    ],
  );

  Widget _action(IconData icon, String label, VoidCallback go, {bool danger = false}) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 56),
      foregroundColor: danger ? Palette.danger : Palette.ink,
      side: BorderSide(color: danger ? Palette.danger : Palette.hairline),
    ),
    onPressed: go,
    icon: Icon(icon),
    label: Text(label, textAlign: TextAlign.center, maxLines: 2),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l, t = Theme.of(context).textTheme;
    final sum = _sum, shift = _shift;
    final stale = shift != null && isStale(shift.openedAt, DateTime.now());
    return Scaffold(
      appBar: AppBar(title: Text(l.tabCash)),
      body: SafeArea(
        child: ContentWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
            children: [
              if (shift == null || sum == null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l.shiftClosedTitle, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _open,
                          icon: const Icon(Icons.point_of_sale),
                          label: Text(l.shiftOpenTitle),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.shiftHeader(
                            '${shift.id}',
                            sum.attendant,
                            '${shift.openedAt}'.substring(stale ? 0 : 11, 16),
                          ),
                          style: t.bodySmall?.copyWith(color: stale ? Palette.danger : Palette.muted),
                        ),
                        const SizedBox(height: 8),
                        Text(l.expectedCash, style: t.bodyMedium),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            brl(sum.expectedCents),
                            style: t.displaySmall?.merge(tabular).copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _lines([
                          (l.rowFloat, brl(sum.floatCents), bold: false),
                          (l.rowCashSales, brl(sum.cashSalesCents), bold: false),
                          (l.rowSuprimentos, brl(sum.suprimentoCents), bold: false),
                          (l.rowSangrias, '-${brl(sum.sangriaCents)}', bold: false),
                          if (sum.refundCents > 0) (l.rowRefundsCash, '-${brl(sum.refundCents)}', bold: false),
                        ]),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _action(Icons.add, l.kindSuprimentoWord, () => _move('suprimento'))),
                    const SizedBox(width: 12),
                    Expanded(child: _action(Icons.remove, l.kindSangriaWord, () => _move('sangria'))),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _action(Icons.swap_horiz, l.changeShiftTitle, () => _close(change: true))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _action(Icons.lock_outline, l.closeShiftTitle, () => _close(change: false), danger: true),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.receivedHere('${sum.sales}'),
                          style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        _lines([
                          for (final e in sum.rails.entries.where((e) => e.key != 'cash'))
                            (railLabel(l, e.key), brl(e.value), bold: false),
                        ]),
                        if (sum.parked.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            l.parkedSales([for (final p in sum.parked) '#${p.saleId}'].join(', ')),
                            style: t.bodyMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (sum.moves.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.movesTitle, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                          for (final m in sum.moves)
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                '${switch (m.kind) {
                                  'sangria' => l.kindSangriaWord,
                                  'refund' => l.kindRefund,
                                  _ => l.kindSuprimentoWord,
                                }} ${brl(m.cents)}',
                              ),
                              subtitle: Text('${m.at.substring(11, 16)} · ${m.reason}'),
                              trailing: IconButton(
                                tooltip: l.printAgain,
                                icon: const Icon(Icons.print_outlined),
                                onPressed: () => _slip(shift.id, m),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
              if (_past.isNotEmpty) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.pastShifts, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                        for (final s in _past)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text('#${s.id} · ${'${s.openedAt}'.substring(0, 16)}'),
                            subtitle: Text(
                              (s.countedCashCents! - s.expectedCashCents!) == 0
                                  ? l.pastMatched
                                  : l.pastDiff(brl(s.countedCashCents! - s.expectedCashCents!), '${s.diffReason}'),
                            ),
                            trailing: const Icon(Icons.receipt_long_outlined),
                            onTap: () => _showPast(s),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A shift opened on an earlier calendar day than [now] (local time): offered for closing, never carried silently.
bool isStale(DateTime openedAt, DateTime now) =>
    DateTime(openedAt.year, openedAt.month, openedAt.day).isBefore(DateTime(now.year, now.month, now.day));

/// Settings > Atendentes: the list the team taps at the start of a shift. Attribution, not security: no passwords.
class AttendantsSection extends StatefulWidget {
  const AttendantsSection({super.key, required this.db});
  final AppDb db;

  @override
  State<AttendantsSection> createState() => _AttendantsSectionState();
}

class _AttendantsSectionState extends State<AttendantsSection> {
  final _name = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    try {
      await widget.db.addAttendant(_name.text);
      _name.clear();
      setState(() => _error = null);
    } catch (e) {
      setState(() => _error = '$e'.replaceFirst(RegExp(r'^[A-Za-z]+: '), ''));
    }
  }

  Future<void> _remove(Attendant a) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remover atendente?'),
        content: Text(
          '"${a.name}" sai do time e não abre mais caixa. Os turnos e vendas já fechados continuam registrados '
          'com o nome dela no extrato e nos relatórios.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remover')),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await widget.db.deleteAttendant(a.id);
      setState(() => _error = null);
    } catch (e) {
      setState(() => _error = '$e'.replaceFirst(RegExp(r'^[A-Za-z]+: '), ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quem pode abrir o caixa. Cada pessoa toca no próprio nome ao começar o turno, sem senha.'),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _name,
                decoration: InputDecoration(labelText: 'Novo atendente', errorText: _error),
                onSubmitted: (_) => _add(),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(onPressed: _add, child: const Text('Adicionar')),
          ],
        ),
        StreamBuilder<List<Attendant>>(
          stream: widget.db.watchAttendants(),
          builder: (ctx, snap) => Column(
            children: [
              for (final a in snap.data ?? const <Attendant>[])
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(a.name),
                  subtitle: Text(a.active ? 'ativo' : 'inativo (não abre caixa)'),
                  value: a.active,
                  onChanged: (v) => widget.db.setAttendantActive(a.id, v),
                  secondary: IconButton(
                    tooltip: 'Remover do time',
                    icon: const Icon(Icons.person_remove_outlined),
                    onPressed: () => _remove(a),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
