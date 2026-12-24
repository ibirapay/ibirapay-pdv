// Estoque screens (plan section 15, slice C1): move stock of one product (purchase, loss, return, adjust) and the
// physical count. Every change goes through the ledger in db.dart (AppDb.applyStock).
import 'package:flutter/material.dart';

import 'codes.dart';
import 'db.dart';
import 'products_page.dart' show fmtQty;
import 'ui/l10n.dart';
import 'ui/theme.dart';

/// The moves an operator books by hand; 'box' (Compra por caixa) joins them when the product has boxes.
const stockKinds = ['purchase', 'loss', 'return', 'adjust'];

/// A ledger kind on screen (`stock_moves.kind` keeps the code).
String stockKindLabel(AppLocalizations l, String kind) => switch (kind) {
  'purchase' => l.kindPurchase,
  'loss' => l.kindLoss,
  'return' => l.kindReturn,
  'adjust' => l.kindAdjust,
  'count' => l.kindCount,
  'sale' => l.kindSale,
  'refund' => l.kindRefund,
  'box' => l.kindBox,
  _ => kind,
};

/// dd/mm/aaaa (or dd/mm/aa) -> that day, null when it is not a real date.
DateTime? parseDay(String text) {
  final m = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{2}|\d{4})$').firstMatch(text.trim());
  if (m == null) return null;
  final d = int.parse(m[1]!), mo = int.parse(m[2]!);
  var y = int.parse(m[3]!);
  if (m[3]!.length == 2) y += 2000;
  final t = DateTime(y, mo, d);
  return t.year == y && t.month == mo && t.day == d ? t : null; // 31/02 would roll over to March
}

/// Quantity text in the product's unit -> milli-units (null when invalid).
int? parseQty(String text, String unit) {
  final v = parseDecimal(text, unit == 'kg' ? 3 : 0);
  return v == null ? null : (unit == 'kg' ? v : v * 1000);
}

/// Move the stock of [p]. Returns true when something was saved.
Future<bool> showStockDialog(BuildContext context, AppDb db, Product p) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _StockDialog(db: db, product: p),
    ) ??
    false;

class _StockDialog extends StatefulWidget {
  const _StockDialog({required this.db, required this.product});
  final AppDb db;
  final Product product;

  @override
  State<_StockDialog> createState() => _StockDialogState();
}

class _StockDialogState extends State<_StockDialog> {
  String _kind = 'purchase';
  final _qty = TextEditingController();
  final _note = TextEditingController();
  String? _error;
  bool _saving = false; // set before the first await: a double tap must not book the move twice
  List<StockMove> _history = [];
  List<ProductPack> _packs = [];
  ProductPack? _pack; // the box of a 'Compra por caixa'
  final _boxCost = TextEditingController();
  final _lot = TextEditingController();
  final _expiry = TextEditingController();
  List<({StockLot lot, int balanceMilli})> _lots = [];

  @override
  void initState() {
    super.initState();
    widget.db.lotBalances(widget.product.id).then((l) {
      if (mounted) setState(() => _lots = l);
    });
    widget.db.packsOf(widget.product.id).then((l) {
      if (mounted) {
        setState(() {
          _packs = l;
          _pack = l.isEmpty ? null : l.first;
        });
      }
    });
    widget.db.stockHistory(widget.product.id, limit: 5).then((h) {
      if (mounted) setState(() => _history = h);
    });
  }

  @override
  void dispose() {
    _qty.dispose();
    _note.dispose();
    _boxCost.dispose();
    _lot.dispose();
    _expiry.dispose();
    super.dispose();
  }

  /// The lot typed for a product that tracks lots: (code, expiry), or (null, null) for one that does not. Null when the
  /// input is wrong (the message is already on screen).
  (String?, DateTime?)? _lotInput() {
    if (!widget.product.trackLots) return (null, null);
    final code = _lot.text.trim();
    if (code.isEmpty) {
      setState(() => _error = context.l.enterLot);
      return null;
    }
    final text = _expiry.text.trim();
    final day = text.isEmpty ? null : parseDay(text);
    if (text.isNotEmpty && day == null) {
      setState(() => _error = context.l.badExpiry);
      return null;
    }
    return (code, day);
  }

  Future<void> _saveBoxes() async {
    final pack = _pack, boxes = int.tryParse(_qty.text.trim());
    if (pack == null || boxes == null || boxes < 1) return setState(() => _error = context.l.enterBoxes);
    final lot = _lotInput();
    if (lot == null) return;
    final costText = _boxCost.text.trim();
    final cost = costText.isEmpty ? null : parseBrl(costText);
    if (costText.isNotEmpty && (cost == null || cost < 0)) return setState(() => _error = context.l.badBoxCost);
    setState(() => _saving = true);
    try {
      await widget.db.buyPacks(pack.id, boxes, boxCostCents: cost, lotCode: lot.$1, expiresOn: lot.$2);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _saving = false;
        });
      }
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_kind == 'box') return _saveBoxes();
    final q = parseQty(_qty.text, widget.product.unit);
    if (q == null || q == 0) return setState(() => _error = context.l.enterQty);
    // a loss is typed as a positive number ("quebrou 2") and stored as negative
    final signed = _kind == 'loss' ? -q.abs() : (_kind == 'adjust' ? q : q.abs());
    final lotInput = _kind == 'purchase' ? _lotInput() : (null, null);
    if (lotInput == null) return;
    setState(() => _saving = true);
    try {
      if (_kind == 'purchase' && widget.product.trackLots) {
        await widget.db.receiveLot(
          widget.product.id,
          signed,
          lotInput.$1!,
          expiresOn: lotInput.$2,
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        );
        if (mounted) Navigator.pop(context, true);
        return;
      }
      await widget.db.moveStock(
        widget.product.id,
        signed,
        _kind,
        note: _note.text.trim().isEmpty ? null : _note.text.trim(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _saving = false; // only a failure lets the operator try again
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product, l = context.l, t = Theme.of(context).textTheme;
    final small = t.bodySmall?.copyWith(color: Palette.muted);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom), // the keyboard pushes the sheet up
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.moveStock, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      text: l.stockNowOf(p.name),
                      children: [
                        TextSpan(
                          text: '${fmtQty(p.stockMilli, p.unit)}${p.unit == 'kg' ? '' : ' un'}',
                          style: const TextStyle(fontWeight: FontWeight.w700, color: Palette.ink),
                        ),
                      ],
                    ),
                    style: t.bodyMedium?.copyWith(color: Palette.muted),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final k in [...stockKinds, if (_packs.isNotEmpty) 'box'])
                        ChoiceChip(
                          label: Text(stockKindLabel(l, k)),
                          showCheckmark: false,
                          selected: _kind == k,
                          onSelected: (_) => setState(() => _kind = k),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_kind == 'box') ...[
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final k in _packs)
                          ChoiceChip(
                            label: Text(l.packChip(k.label ?? l.box, '${k.factorMilli ~/ 1000}')),
                            selected: _pack?.id == k.id,
                            onSelected: (_) => setState(() => _pack = k),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _qty,
                      autofocus: true,
                      decoration: InputDecoration(labelText: l.howManyBoxes),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _boxCost,
                      decoration: InputDecoration(labelText: l.boxCost, helperText: l.boxCostHelp),
                    ),
                  ] else
                    TextField(
                      controller: _qty,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: p.unit == 'kg' ? l.qtyKg : l.qtyUn,
                        helperText: _kind == 'adjust' ? l.adjustHelp : null,
                      ),
                    ),
                  if (p.trackLots && (_kind == 'purchase' || _kind == 'box')) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _lot,
                      decoration: InputDecoration(labelText: l.lot),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _expiry,
                      decoration: InputDecoration(labelText: l.expiryOptional),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: _note,
                    decoration: InputDecoration(labelText: l.noteOptional),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(_error!, style: const TextStyle(color: Palette.danger)),
                    ),
                  if (_lots.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(l.lots, style: t.titleSmall),
                    for (final b in _lots)
                      Text(
                        '${b.lot.lotCode}: ${fmtQty(b.balanceMilli, p.unit)}'
                        '${b.lot.expiresOn == null ? '' : l.expiresOn('${b.lot.expiresOn}'.substring(0, 10))}',
                        style: small,
                      ),
                  ],
                  const SizedBox(height: 12),
                  if (_history.isEmpty)
                    Text(l.lastMovesNone, style: small)
                  else ...[
                    Text(l.lastMoves, style: t.titleSmall),
                    for (final m in _history)
                      Text(
                        '${'${m.at}'.substring(5, 16)}  ${m.qtyMilli > 0 ? '+' : ''}${fmtQty(m.qtyMilli, p.unit)}  '
                        '${stockKindLabel(l, m.kind)}${m.note == null ? '' : ' · ${m.note}'}',
                        style: small?.merge(tabular),
                      ),
                  ],
                ],
              ),
            ),
          ),
          // pinned: on the M3 with the keyboard up the fields scroll, the actions stay in reach
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(onPressed: () => Navigator.pop(context, false), child: Text(l.close)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(onPressed: _saving ? null : _save, child: Text(l.save)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The physical count: type what is on the shelf for each product, only the ones typed are changed.
class CountPage extends StatefulWidget {
  const CountPage({super.key, required this.db});
  final AppDb db;

  @override
  State<CountPage> createState() => _CountPageState();
}

class _CountPageState extends State<CountPage> {
  List<Product> _list = [];
  final _fields = <int, TextEditingController>{};
  String _query = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    widget.db.watchProducts('').first.then((l) {
      if (mounted) setState(() => _list = l.where((p) => p.active && !p.isGroup && p.tracksStock).toList());
    });
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    _saving = true;
    var changed = 0;
    String? bad;
    final today = '${DateTime.now()}'.substring(0, 10);
    for (final p in _list) {
      final text = _fields[p.id]?.text.trim() ?? '';
      if (text.isEmpty) continue;
      final q = parseQty(text, p.unit);
      if (q == null || q < 0) {
        bad = p.name;
        break;
      }
      if (await widget.db.countStock(p.id, q, note: 'contagem $today') != 0) changed++;
    }
    if (!mounted) return;
    if (bad != null) {
      _saving = false;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l.badQtyIn(bad))));
      return;
    }
    Navigator.pop(context, changed);
  }

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final p in _list)
        if (_query.isEmpty || p.name.toLowerCase().contains(_query.toLowerCase()) || p.code.contains(_query)) p,
    ];
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.stockCount)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: TextField(
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.searchHint),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: shown.length,
              itemBuilder: (_, i) {
                final p = shown[i];
                final c = _fields.putIfAbsent(p.id, TextEditingController.new);
                return ListTile(
                  title: Text(p.name),
                  subtitle: Text(l.systemQty(fmtQty(p.stockMilli, p.unit))),
                  trailing: SizedBox(
                    width: 110,
                    child: TextField(
                      controller: c,
                      decoration: InputDecoration(hintText: p.unit == 'kg' ? 'kg' : 'un'),
                    ),
                  ),
                );
              },
            ),
          ),
          // in the body so it stays above the keyboard while a count is typed
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(onPressed: _save, icon: const Icon(Icons.check), label: Text(l.saveCount)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The boxes of a unit product (code + units inside), inside its edit form.
class PackEditor extends StatefulWidget {
  const PackEditor({super.key, required this.db, required this.product});
  final AppDb db;
  final Product product;

  @override
  State<PackEditor> createState() => _PackEditorState();
}

class _PackEditorState extends State<PackEditor> {
  List<ProductPack> _packs = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final l = await widget.db.packsOf(widget.product.id);
    if (mounted) setState(() => _packs = l);
  }

  Future<void> _add() async {
    final code = TextEditingController(), units = TextEditingController(), label = TextEditingController();
    String? error;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          scrollable: true,
          title: Text(context.l.boxOf(widget.product.name)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: code,
                autofocus: true,
                decoration: InputDecoration(labelText: context.l.boxBarcode),
              ),
              TextField(
                controller: units,
                decoration: InputDecoration(labelText: context.l.unitsInBox),
              ),
              TextField(
                controller: label,
                decoration: InputDecoration(labelText: context.l.boxNameOpt),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(error!, style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l.cancel)),
            FilledButton(
              onPressed: () async {
                try {
                  await widget.db.addPack(
                    widget.product.id,
                    code.text,
                    int.tryParse(units.text.trim()) ?? 0,
                    label: label.text,
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                } catch (e) {
                  setS(() => error = '$e'.replaceFirst(RegExp(r'^[A-Za-z]+: '), ''));
                }
              },
              child: Text(context.l.save),
            ),
          ],
        ),
      ),
    );
    code.dispose();
    units.dispose();
    label.dispose();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(l.boxesTitle, style: Theme.of(context).textTheme.titleSmall),
        for (final k in _packs)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(l.packChip(k.label ?? l.box, '${k.factorMilli ~/ 1000}')),
            subtitle: Text(k.code),
            trailing: IconButton(
              tooltip: l.removeBox,
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                await widget.db.removePack(k.id);
                await _load();
              },
            ),
          ),
        TextButton.icon(onPressed: _add, icon: const Icon(Icons.add), label: Text(l.addBox)),
      ],
    );
  }
}
