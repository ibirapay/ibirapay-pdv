import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/products_page.dart' show showProductForm;
import 'package:ibirapay_pdv/settings_logic.dart';
import 'package:ibirapay_pdv/statement.dart';
import 'package:ibirapay_pdv/stock_page.dart';

import 'shift_helper.dart';

void main() {
  priceGateTests();
  late AppDb db;
  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    await openTestShift(db);
  });
  tearDown(() => db.close());

  Future<Product> product(String code, {int stock = 0, String unit = 'un', int? min}) => db.saveProduct(
    ProductsCompanion.insert(
      code: code,
      name: 'P$code',
      priceCents: 500,
      unit: Value(unit),
      stockMilli: Value(stock),
      minStockMilli: Value(min),
    ),
  );

  Future<int> stockOf(int id) async =>
      (await (db.select(db.products)..where((p) => p.id.equals(id))).getSingle()).stockMilli;
  Future<List<StockMove>> moves(int id) => db.stockHistory(id, limit: 100);

  /// The ledger is the truth: every product's stock equals the sum of its moves.
  Future<void> reconciled() async {
    for (final p in await db.select(db.products).get()) {
      final sum = (await moves(p.id)).fold(0, (s, m) => s + m.qtyMilli);
      expect(p.stockMilli, sum, reason: 'product ${p.code}');
    }
  }

  test('opening stock is a move; editing the stock logs only the difference; no stock field = no move', () async {
    final p = await product('1', stock: 5000);
    expect([for (final m in await moves(p.id)) (m.qtyMilli, m.kind, m.note)], [(5000, 'adjust', 'estoque inicial')]);
    await db.saveProduct(ProductsCompanion(id: Value(p.id), stockMilli: const Value(3000)));
    await db.saveProduct(ProductsCompanion(id: Value(p.id), name: const Value('Novo nome'))); // no stock given
    await db.saveProduct(ProductsCompanion(id: Value(p.id), stockMilli: const Value(3000))); // same stock
    expect((await moves(p.id)).map((m) => m.qtyMilli), [-2000, 5000]);
    expect(await stockOf(p.id), 3000);
    await reconciled();
  });

  test('a sale moves stock through the ledger with its sale reference; stock may go negative', () async {
    final p = await product('1', stock: 1000);
    final id = await db.openSale([CartLine(product: p, qtyMilli: 3000, totalCents: 1500)]);
    await db.addPayment(PaymentsCompanion.insert(saleId: id, rail: 'cash', amountCents: 1500));
    await db.commitSale(id);
    final m = (await moves(p.id)).first;
    expect((m.kind, m.qtyMilli, m.ref), ('sale', -3000, 'sale:$id'));
    expect(m.sessionId, isNotNull);
    expect(await stockOf(p.id), -2000);
    await reconciled();
  });

  test('purchase / return enter, loss leaves, adjust either way; wrong sign or zero refused', () async {
    final p = await product('1', stock: 1000);
    await db.moveStock(p.id, 4000, 'purchase', note: 'NF 12');
    await db.moveStock(p.id, 1000, 'return');
    await db.moveStock(p.id, -2000, 'loss', note: 'quebrou');
    await db.moveStock(p.id, -500, 'adjust');
    expect(await stockOf(p.id), 1000 + 4000 + 1000 - 2000 - 500);
    for (final bad in [
      (-1000, 'purchase'),
      (-1000, 'return'),
      (1000, 'loss'),
      (0, 'adjust'),
      (1000, 'sale'),
      (1000, 'count'),
    ]) {
      await expectLater(db.moveStock(p.id, bad.$1, bad.$2), throwsArgumentError, reason: '$bad');
    }
    await reconciled();
  });

  test('count sets the stock and logs the difference; an exact count logs nothing; negative refused', () async {
    final p = await product('1', stock: 5000);
    expect(await db.countStock(p.id, 4000, note: 'contagem'), -1000);
    expect(await db.countStock(p.id, 4000), 0);
    expect(await db.countStock(p.id, 6500), 2500);
    await expectLater(db.countStock(p.id, -1), throwsArgumentError);
    expect((await moves(p.id)).map((m) => (m.kind, m.qtyMilli)).take(2), [('count', 2500), ('count', -1000)]);
    expect(await stockOf(p.id), 6500);
    await reconciled();
  });

  test('the database refuses a zero move or an unknown kind', () async {
    final p = await product('1');
    Future<void> raw(int q, String k) =>
        db.customStatement('INSERT INTO stock_moves (product_id, qty_milli, kind) VALUES (?, ?, ?)', [p.id, q, k]);
    await raw(5, 'adjust');
    await expectLater(raw(0, 'adjust'), throwsA(anything));
    await expectLater(raw(5, 'oops'), throwsA(anything));
  });

  test('running out: at or below the minimum, or at or below zero when none is set', () async {
    await product('1', stock: 3000, min: 5000);
    await product('2', stock: 3000);
    await product('3', stock: 0);
    await product('4', stock: 9000, min: 5000);
    final (f, t) = periodRange(Period.today, DateTime.now());
    expect([for (final l in (await db.statement('x', f, t)).lowStock) l.name], ['P3', 'P1']);
  });

  test('v8 to v9 opens the ledger with one move per product that has stock', () async {
    await db.close();
    db = AppDb(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE products (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, code TEXT NOT NULL UNIQUE, name TEXT NOT NULL,
              price_cents INTEGER NOT NULL, unit TEXT NOT NULL DEFAULT 'un', stock_milli INTEGER NOT NULL DEFAULT 0,
              cost_cents INTEGER NULL, active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1)),
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              image_path TEXT NULL)''');
          raw.execute("INSERT INTO products (code, name, price_cents, stock_milli) VALUES ('a', 'A', 100, 7000)");
          raw.execute("INSERT INTO products (code, name, price_cents, stock_milli) VALUES ('b', 'B', 100, 0)");
          raw.execute("INSERT INTO products (code, name, price_cents, stock_milli) VALUES ('c', 'C', 100, -500)");
          // the v10 step rebuilds this table (only its existence matters here)
          raw.execute(
            'CREATE TABLE cash_moves (id INTEGER PRIMARY KEY AUTOINCREMENT, session_id INTEGER NOT NULL, '
            'kind TEXT NOT NULL, amount_cents INTEGER NOT NULL, reason TEXT NOT NULL, at INTEGER NOT NULL DEFAULT 0)',
          );
          raw.execute('PRAGMA user_version = 8');
        },
      ),
    );
    final all = await db.select(db.products).get();
    expect(
      {for (final p in all) p.code: (await moves(p.id)).map((m) => m.qtyMilli).toList()},
      {
        'a': [7000],
        'b': [],
        'c': [-500],
      },
    );
    await reconciled();
  });

  test('only AppDb.applyStock writes products.stock_milli', () {
    final writers = <String>[];
    for (final f in Directory(
      'lib',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))) {
      final text = f.readAsStringSync();
      for (final m in RegExp(r'SET\s+stock_milli').allMatches(text)) {
        writers.add('${f.path}@${text.substring(0, m.start).split('\n').length}');
      }
    }
    expect(writers.length, 1, reason: '$writers'); // applyStock; saveProduct turns a stock value into a move
  });

  testWidgets('Movimentar estoque: a loss typed positive is stored negative; the count page changes only typed rows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => savePin(db, '4321', '4321')); // even with a PIN set
    final a = (await tester.runAsync(() => product('1', stock: 5000)))!;
    final b = (await tester.runAsync(() => product('2', stock: 2000)))!;
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            ctx = c;
            return const Scaffold();
          },
        ),
      ),
    );
    unawaited(showStockDialog(ctx, db, a));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perda'));
    await tester.enterText(find.widgetWithText(TextField, 'Quantidade (unidades)'), '2');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('PIN'), findsNothing); // a loss needs no PIN: the PIN is for refunds only
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(await tester.runAsync(() => stockOf(a.id)), 3000);

    await tester.pumpWidget(MaterialApp(home: CountPage(db: db)));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(2), '9'); // 0 = search, 1 = P1, 2 = P2 (sorted by name)
    await tester.tap(find.text('Salvar contagem'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(await tester.runAsync(() => stockOf(b.id)), 9000);
    expect(await tester.runAsync(() => stockOf(a.id)), 3000);
    await tester.pumpWidget(const SizedBox());
  });
}

void unawaited(Future<void> f) {}

/// Editing the price or cost of an existing product is the owner's call; any other edit is not.
void priceGateTests() {
  testWidgets('product form: price and cost edits save at once, with no PIN', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    resetPinQueue();
    final db = AppDb(NativeDatabase.memory());
    addTearDown(db.close);
    final p = (await tester.runAsync(() async {
      await savePin(db, '4321', '4321');
      return db.saveProduct(ProductsCompanion.insert(code: '1', name: 'Café', priceCents: 500));
    }))!;
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            ctx = c;
            return const Scaffold();
          },
        ),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    showProductForm(ctx, db, existing: p);
    await settle();
    await tester.enterText(find.widgetWithText(TextField, 'Nome'), 'Café grande');
    await tester.tap(find.text('Salvar'));
    await settle();
    expect(find.textContaining('PIN do dono'), findsNothing);
    expect((await tester.runAsync(() => db.productByCode('1')))!.name, 'Café grande');

    final renamed = (await tester.runAsync(() => db.productByCode('1')))!;
    showProductForm(ctx, db, existing: renamed);
    await settle();
    await tester.enterText(find.widgetWithText(TextField, 'Preço (R\$)'), '9,00');
    await tester.tap(find.text('Salvar'));
    await settle();
    expect(find.textContaining('PIN'), findsNothing);
    expect((await tester.runAsync(() => db.productByCode('1')))!.priceCents, 900);
    await tester.pumpWidget(const SizedBox());
  });
}
