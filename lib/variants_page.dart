// Variations (size/colour) dialogs: create a group, add a variant, pick one at the till. Rules in db.dart (VariantLedger).
import 'package:flutter/material.dart';

import 'codes.dart';
import 'db.dart';
import 'products_page.dart' show fmtQty;
import 'ui/l10n.dart';
import 'ui/theme.dart';

/// Name -> a new group row, then straight into its first variant. Returns the group, or null when cancelled.
Future<Product?> showNewGroup(BuildContext context, AppDb db) async {
  final l = context.l;
  final name = TextEditingController();
  String? error;
  final group = await showDialog<Product>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        title: Text(l.groupTitle),
        content: TextField(
          controller: name,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l.groupNameLabel,
            helperText: l.groupNameHelp,
            helperMaxLines: 2,
            errorText: error,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(
            onPressed: () async {
              try {
                final g = await db.createGroup(name.text);
                if (ctx.mounted) Navigator.pop(ctx, g);
              } catch (e) {
                setS(() => error = '$e'.replaceFirst(RegExp(r'^[A-Za-z]+: '), ''));
              }
            },
            child: Text(l.continueLabel),
          ),
        ],
      ),
    ),
  );
  name.dispose();
  if (group != null && context.mounted) await showVariantForm(context, db, group);
  return group;
}

/// Adds a variant to [group]. Returns it, or null when cancelled.
Future<Product?> showVariantForm(BuildContext context, AppDb db, Product group) async {
  final l = context.l;
  final label = TextEditingController(), code = TextEditingController(), price = TextEditingController();
  final cost = TextEditingController(), stock = TextEditingController();
  String? error;
  final v = await showDialog<Product>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        scrollable: true,
        title: Text(l.newVariantOf(group.name)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: label,
              autofocus: true,
              decoration: InputDecoration(labelText: l.variantLabel),
            ),
            TextField(
              controller: code,
              decoration: InputDecoration(labelText: l.barcodeOrInternal),
            ),
            TextField(
              controller: price,
              decoration: InputDecoration(labelText: l.priceLabel),
            ),
            TextField(
              controller: cost,
              decoration: InputDecoration(labelText: l.costLabel),
            ),
            TextField(
              controller: stock,
              decoration: InputDecoration(labelText: l.initStockUn),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(error!, style: const TextStyle(color: Palette.danger)),
              ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(
            onPressed: () async {
              final p = parseBrl(price.text);
              final c = cost.text.trim().isEmpty ? null : parseBrl(cost.text);
              final st = stock.text.trim().isEmpty ? 0 : parseDecimal(stock.text, 0);
              if (p == null || st == null || (cost.text.trim().isNotEmpty && (c == null || c < 0))) {
                return setS(() => error = l.variantNumbers);
              }
              try {
                final v = await db.addVariant(group.id, label.text, code.text, p, stockMilli: st * 1000, costCents: c);
                if (ctx.mounted) Navigator.pop(ctx, v);
              } catch (e) {
                setS(
                  () => error = '$e'.contains('UNIQUE') ? l.codeTaken : '$e'.replaceFirst(RegExp(r'^[A-Za-z]+: '), ''),
                );
              }
            },
            child: Text(l.save),
          ),
        ],
      ),
    ),
  );
  for (final c in [label, code, price, cost, stock]) {
    c.dispose();
  }
  return v;
}

/// The till picks a group: choose the size/colour. Returns the variant, or null.
Future<Product?> showVariantPicker(BuildContext context, AppDb db, Product group) async {
  final list = await db.variantsOf(group.id);
  if (!context.mounted) return null;
  if (list.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l.noVariantsYet(group.name))));
    return null;
  }
  return showDialog<Product>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text(group.name),
      children: [
        for (final v in list)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, v),
            child: Row(
              children: [
                Expanded(child: Text(v.variantLabel ?? v.name)),
                Text(
                  '${brl(v.priceCents)} · ${fmtQty(v.stockMilli, v.unit)}',
                  style: tabular.copyWith(color: v.stockMilli <= 0 ? Palette.danger : Palette.muted),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
