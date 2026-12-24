import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'codes.dart';
import 'db.dart';
import 'photo_page.dart';
import 'product_image.dart';
import 'scan_page.dart';
import 'stock_page.dart';
import 'ui/l10n.dart';
import 'ui/theme.dart';
import 'ui/widgets.dart';
import 'variants_page.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key, required this.db, this.onPick});
  final AppDb db;

  /// Puts one unit of the product into the sale; returns the refusal message, or null when added. Without it the page
  /// is the Estoque tab: a tap moves that product's stock instead.
  final String? Function(Product)? onPick;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  String _query = '';
  Set<int> _expired = {}; // products with a lot past its date ("Lote vencido")

  @override
  void initState() {
    super.initState();
    _loadExpired();
  }

  /// days: -1 = lots dated before today, the same rule as [AppDb.expiredMilli].
  Future<void> _loadExpired() async {
    final ids = {for (final x in await widget.db.expiringLots(DateTime.now(), days: -1)) x.product.id};
    if (mounted) setState(() => _expired = ids);
  }

  Future<void> _pick(Product chosen) async {
    var p = chosen;
    if (p.isGroup) {
      final v = await showVariantPicker(context, widget.db, p);
      if (v == null || !mounted) return;
      p = v;
    }
    final refusal = widget.onPick!(p);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(refusal ?? context.l.addedOne(p.name)), duration: const Duration(seconds: 1)),
      );
  }

  Future<void> _move(Product p) async {
    if (await showStockDialog(context, widget.db, p)) await _loadExpired();
  }

  /// tap = into the sale (the list stays open for the next one); the buttons move stock or edit
  Widget _tile(Product p, AppLocalizations l, TextTheme t) {
    final unit = p.unit == 'kg' ? '' : ' un';
    final tags = [
      if (!p.tracksStock) // a service: no stock to count or warn about
        null
      else if (p.stockMilli < 0)
        Tag(l.tagNegative, danger: true)
      else if (p.stockMilli <= (p.minStockMilli ?? 0))
        Tag(l.tagLow),
      if (p.trackLots && _expired.contains(p.id)) Tag(l.tagExpiredLot, danger: true),
    ].nonNulls.toList();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => widget.onPick == null
            ? (p.tracksStock ? _move(p) : showProductForm(context, widget.db, existing: p))
            : _pick(p),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 4),
          child: Column(
            children: [
              Row(
                children: [
                  ProductThumb(p.imagePath),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                        Text(
                          '${brl(p.priceCents)}/${p.unit} · ${p.code}',
                          style: t.bodySmall?.copyWith(color: Palette.muted),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (p.tracksStock)
                    Padding(
                      padding: const EdgeInsets.only(left: 8, right: 8),
                      child: Text(
                        '${fmtQty(p.stockMilli, p.unit)}$unit',
                        style: t.titleMedium
                            ?.merge(tabular)
                            .copyWith(fontWeight: FontWeight.w700, color: p.stockMilli < 0 ? Palette.danger : null),
                      ),
                    ),
                ],
              ),
              Row(
                children: [
                  Expanded(child: Wrap(spacing: 6, runSpacing: 4, children: tags)),
                  if (p.tracksStock)
                    IconButton(
                      tooltip: l.moveStock,
                      icon: const Icon(Icons.swap_vert), // the box icon is the no-photo placeholder
                      onPressed: () => _move(p),
                    ),
                  IconButton(
                    tooltip: l.edit,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () async {
                      if (await showProductForm(context, widget.db, existing: p) != null) await _loadExpired();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// a group only names its variants: tap = choose one for the sale, the plus adds a variant
  Widget _groupTile(Product p, AppLocalizations l, TextTheme t) => Card(
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      contentPadding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      leading: const SizedBox.square(dimension: 48, child: Icon(Icons.style_outlined, color: Palette.tealText)),
      title: Text(p.name, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(l.groupSub),
      onTap: widget.onPick == null ? null : () => _pick(p),
      trailing: IconButton(
        tooltip: l.newVariant,
        icon: const Icon(Icons.add_circle_outline),
        onPressed: () => showVariantForm(context, widget.db, p),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l, t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.onPick == null ? l.stockTitle : l.productsTitle),
        actions: [
          IconButton(
            tooltip: l.newGroupTooltip,
            icon: const Icon(Icons.style_outlined),
            onPressed: () => showNewGroup(context, widget.db),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
              icon: const Icon(Icons.fact_check_outlined),
              label: Text(l.countShort),
              onPressed: () async {
                final n = await Navigator.push<int>(
                  context,
                  MaterialPageRoute(builder: (_) => CountPage(db: widget.db)),
                );
                if (n != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l.countSaved('$n'))));
                }
              },
            ),
          ),
        ],
      ),
      body: ContentWidth(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: TextField(
                autofocus: widget.onPick != null, // the Estoque tab must not pop the keyboard each time it opens
                decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.searchHint),
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
            ),
            Expanded(
              child: StreamBuilder(
                stream: widget.db.watchProducts(_query),
                builder: (context, snap) {
                  final list = snap.data ?? const <Product>[];
                  if (list.isEmpty) return Center(child: Text(l.noProducts));
                  Widget tile(int i) => list[i].isGroup ? _groupTile(list[i], l, t) : _tile(list[i], l, t);
                  if (isDesktopWide(context)) {
                    // two tiles per row on a wide screen
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      itemCount: (list.length + 1) ~/ 2,
                      itemBuilder: (_, r) =>
                          PairRow(a: tile(2 * r), b: 2 * r + 1 < list.length ? tile(2 * r + 1) : null),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => tile(i),
                  );
                },
              ),
            ),
            // in the body, not bottomNavigationBar: the body shrinks above the keyboard, so the button stays visible
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => showProductForm(context, widget.db),
                    icon: const Icon(Icons.add),
                    label: Text(l.newProduct),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String fmtQty(int milli, String unit) => unit == 'kg' ? '${fmtDecimal(milli, 3)} kg' : fmtDecimal(milli ~/ 1000, 0);

/// Add or edit a product. Returns the saved product, or null if cancelled.
/// [weighed]: opened from a scale label, so [code] is the PLU and the unit starts as kg.
Future<Product?> showProductForm(
  BuildContext context,
  AppDb db, {
  Product? existing,
  String? code,
  bool weighed = false,
}) {
  return showDialog<Product>(
    context: context,
    builder: (_) => _ProductForm(db: db, existing: existing, code: code, weighed: weighed),
  );
}

class _ProductForm extends StatefulWidget {
  const _ProductForm({required this.db, this.existing, this.code, this.weighed = false});
  final AppDb db;
  final Product? existing;
  final String? code;
  final bool weighed;

  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  late final _code = TextEditingController(text: widget.existing?.code ?? widget.code ?? '');
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _price = TextEditingController(
    text: widget.existing == null ? '' : fmtDecimal(widget.existing!.priceCents, 2),
  );
  late final _stock = TextEditingController(
    text: widget.existing == null
        ? ''
        : widget.existing!.unit == 'kg'
        ? fmtDecimal(widget.existing!.stockMilli, 3)
        : fmtDecimal(widget.existing!.stockMilli ~/ 1000, 0),
  );
  late final _cost = TextEditingController(
    text: widget.existing?.costCents == null ? '' : fmtDecimal(widget.existing!.costCents!, 2),
  );
  late final _min = TextEditingController(
    text: widget.existing?.minStockMilli == null
        ? ''
        : widget.existing!.unit == 'kg'
        ? fmtDecimal(widget.existing!.minStockMilli!, 3)
        : fmtDecimal(widget.existing!.minStockMilli! ~/ 1000, 0),
  );
  late bool _track = widget.existing?.trackLots ?? false;
  late String _unit = widget.existing?.unit ?? (widget.weighed ? 'kg' : 'un');
  late String? _category = widget.existing?.category;
  List<String> _cats = [];
  String? _error;
  final Map<String, String> _fieldErr = {};
  String? _staged; // photo copied in but not saved yet
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    widget.db.shopCategories().then((c) {
      if (mounted) setState(() => _cats = c);
    });
  }

  Future<void> _newCategory() async {
    final l = context.l;
    final name = await promptText(context, title: l.catNew, label: l.catName, cancel: l.cancel, ok: l.save);
    if (name == null || name.trim() == l.catAll) return;
    final n = await widget.db.addShopCategory(name);
    if (n == null || !mounted) return;
    final cats = await widget.db.shopCategories();
    if (mounted) {
      setState(() {
        _cats = cats;
        _category = n;
      });
    }
  }

  @override
  void dispose() {
    if (!_saved) deleteProductImage(_staged); // cancelled: no orphan file
    for (final c in [_code, _name, _price, _stock, _cost, _min]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final code = _code.text.trim(), name = _name.text.trim();
    final price = parseBrl(_price.text);
    final stock = _stock.text.trim().isEmpty ? 0 : parseDecimal(_stock.text, _unit == 'kg' ? 3 : 0);
    final cost = _cost.text.trim().isEmpty ? null : parseBrl(_cost.text);
    final min = _min.text.trim().isEmpty ? null : parseDecimal(_min.text, _unit == 'kg' ? 3 : 0);
    // per-field errors: the form is a tall bottom sheet, so a single banner at the
    // bottom can point at a field the user cannot even see (owner feedback 19/12)
    final errs = <String, String>{};
    if (code.isEmpty) errs['code'] = context.l.fieldRequired;
    if (name.isEmpty) errs['name'] = context.l.fieldRequired;
    if (price == null || price <= 0) errs['price'] = context.l.fieldBadNumber;
    if (stock == null) errs['stock'] = context.l.fieldBadNumber;
    if (_cost.text.trim().isNotEmpty && (cost == null || cost < 0)) errs['cost'] = context.l.fieldBadNumber;
    if (_min.text.trim().isNotEmpty && (min == null || min < 0)) errs['min'] = context.l.fieldBadNumber;
    setState(() {
      _fieldErr
        ..clear()
        ..addAll(errs);
      if (errs.isEmpty) _error = null; // a stale save/photo banner must not survive a fixed-up form
    });
    if (errs.isNotEmpty) return;
    // the guard above guarantees these: errs is non-empty exactly when one of them is null
    final priceC = price!;
    final stockQ = stock!;
    _saved = true; // before the await: a dialog dismissed mid-save must not delete the photo the row is about to use
    try {
      final p = await widget.db.saveProduct(
        ProductsCompanion(
          id: widget.existing == null ? const Value.absent() : Value(widget.existing!.id),
          code: Value(code),
          name: Value(name),
          priceCents: Value(priceC),
          unit: Value(_unit),
          // an existing product's stock changes only through the ledger (Movimentar estoque / Contagem)
          stockMilli: widget.existing == null ? Value(_unit == 'kg' ? stockQ : stockQ * 1000) : const Value.absent(),
          costCents: Value(cost),
          trackLots: Value(_track),
          minStockMilli: Value(min == null ? null : (_unit == 'kg' ? min : min * 1000)),
          imagePath: Value(_staged ?? widget.existing?.imagePath),
          category: Value(_category),
        ),
      );
      if (_staged != null) deleteProductImage(widget.existing?.imagePath); // only after the row points at the new file
      if (mounted) Navigator.pop(context, p);
    } catch (e) {
      _saved = false;
      if (!mounted) return deleteProductImage(_staged); // dismissed and the save failed: nothing owns the file now
      setState(() => _error = e.toString().contains('UNIQUE') ? context.l.codeTaken : context.l.saveError('$e'));
    }
  }

  /// Android: in-app camera or in-app gallery (the system camera/gallery apps are thrown out by
  /// the kiosk lock and restart the till). Desktop: the file chooser.
  Future<void> _pickPhoto() async {
    try {
      final android = Platform.isAndroid;
      final String? path;
      final bool temp;
      if (android) {
        final picked = await Navigator.push<Map<Object?, Object?>>(
            context, MaterialPageRoute(builder: (_) => const PhotoPage()));
        path = picked?['path'] as String?;
        temp = picked?['temp'] as bool? ?? true;
      } else {
        path = (await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 80))?.path;
        temp = false;
      }
      if (path == null) return;
      final name = await storeProductImage(path);
      if (temp) File(path).delete().ignore(); // the camera's cache copy; a gallery original stays
      if (!mounted) return deleteProductImage(name);
      deleteProductImage(_staged); // an earlier pick of this same form
      setState(() => _staged = name);
    } catch (e) {
      if (mounted) setState(() => _error = context.l.photoError('$e'));
    }
  }

  /// Camera scan of the product's barcode (a HID scanner just types into the field).
  Future<void> _scanCode() async {
    var closing = false; // a second code read during the exit animation must not pop this form too
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (ctx) => ScanPage(
          status: () => '',
          onCode: (c) async {
            if (!closing) {
              closing = true;
              Navigator.pop(ctx, c);
            }
            return null;
          },
        ),
      ),
    );
    if (code != null && mounted) setState(() { _code.text = code; _fieldErr.remove('code'); });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, t = Theme.of(context).textTheme;
    final g = gtinOk(_code.text.trim());
    final kg = _unit == 'kg';
    final photo = _staged ?? widget.existing?.imagePath;
    Widget label(String s) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(s, style: t.labelLarge?.copyWith(color: Palette.muted)),
    );
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24), // full width on the M3
      title: Text(
        widget.existing != null
            ? l.editProduct
            : widget.weighed
            ? l.newWeighed('${widget.code}')
            : l.newProduct,
      ),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: _pickPhoto,
              borderRadius: BorderRadius.circular(16),
              child: Row(
                children: [
                  ProductThumb(photo, size: 72),
                  const SizedBox(width: 12),
                  const Icon(Icons.photo_camera_outlined, color: Palette.tealText),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      photo == null ? l.addPhoto : l.changePhoto,
                      style: t.titleSmall?.copyWith(color: Palette.tealText),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _name,
              autofocus: widget.code != null,
              decoration: InputDecoration(labelText: l.nameLabel, errorText: _fieldErr['name']),
              onChanged: (_) => setState(() => _fieldErr.remove('name')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _price,
              decoration: InputDecoration(labelText: kg ? l.pricePerKg : l.priceLabel, errorText: _fieldErr['price']),
              onChanged: (_) => setState(() => _fieldErr.remove('price')),
            ),
            label(l.soldBy),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: 'un', label: Text(l.unitUn)),
                ButtonSegment(value: 'kg', label: Text(l.unitKg)),
              ],
              selected: {_unit},
              onSelectionChanged: (s) => setState(() => _unit = s.first),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _code,
                    autofocus: widget.code == null,
                    decoration: InputDecoration(
                      labelText: l.barcodeOrInternal,
                      errorText: _fieldErr['code'],
                      helperText: g == false ? l.gtinBad : null,
                      helperMaxLines: 3,
                    ),
                    onChanged: (_) => setState(() => _fieldErr.remove('code')),
                  ),
                ),
                if (Platform.isAndroid) ...[
                  // mobile_scanner has no desktop implementation
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: l.scanTitle,
                    style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
                    onPressed: _scanCode,
                    icon: const Icon(Icons.qr_code_scanner),
                  ),
                ],
              ],
            ),
            label(l.catNew),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in _cats)
                  ChoiceChip(
                    label: Text(c),
                    showCheckmark: false,
                    selected: _category == c,
                    // tapping the chosen one again clears it: the product then shows only under Todos
                    onSelected: (_) => setState(() => _category = _category == c ? null : c),
                  ),
                ActionChip(avatar: const Icon(Icons.add, size: 18), label: Text(l.catNew), onPressed: _newCategory),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cost,
              decoration: InputDecoration(
                  labelText: kg ? l.costPerKg : l.costLabel, errorText: _fieldErr['cost'], helperText: l.costHelp),
              onChanged: (_) => setState(() => _fieldErr.remove('cost')),
            ),
            if (widget.existing != null && !kg) PackEditor(db: widget.db, product: widget.existing!),
            const SizedBox(height: 12),
            if (widget.existing == null)
              TextField(
                controller: _stock,
                decoration: InputDecoration(labelText: kg ? l.initStockKg : l.initStockUn, errorText: _fieldErr['stock']),
                onChanged: (_) => setState(() => _fieldErr.remove('stock')),
              )
            else
              Text(l.stockUseMove(fmtQty(widget.existing!.stockMilli, widget.existing!.unit))),
            const SizedBox(height: 12),
            TextField(
              controller: _min,
              decoration: InputDecoration(labelText: kg ? l.minKg : l.minUn, errorText: _fieldErr['min']),
              onChanged: (_) => setState(() => _fieldErr.remove('min')),
              onSubmitted: (_) => _save(),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.trackLots),
              subtitle: Text(l.trackLotsSub),
              value: _track,
              onChanged: (v) => setState(() => _track = v),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error!, style: const TextStyle(color: Palette.danger)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: _save, child: Text(l.save)),
      ],
    );
  }
}
