import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/statement.dart';
import 'package:ibirapay_pdv/stock_page.dart' show CountPage;
import 'package:ibirapay_pdv/till_page.dart';

import 'shift_helper.dart';

void main() {
  late AppDb db;
  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    await openTestShift(db);
  });
  tearDown(() => db.close());

  Future<int> sell(Product p, int units) async {
    final id = await db.openSale([CartLine(product: p, qtyMilli: units * 1000, totalCents: p.priceCents * units)]);
    await db.addPayment(PaymentsCompanion.insert(saleId: id, rail: 'cash', amountCents: p.priceCents * units));
    await db.commitSale(id);
    return id;
  }

  test('a group is a name with no price, stock or scannable code', () async {
    final g = await db.createGroup(' Camiseta ');
    expect((g.name, g.isGroup, g.priceCents, g.stockMilli, g.code), ('Camiseta', true, 0, 0, 'GRP${g.id}'));
    expect(await db.productByCode(g.code), isNull); // scanning its internal code sells nothing
    await expectLater(db.createGroup('  '), throwsArgumentError);
    final other = await db.createGroup('Camiseta'); // two groups may share a name; the code keeps them apart
    expect(other.code, isNot(g.code));
  });

  test('a variant is a product of its own named after the group; labels and codes are unique', () async {
    final g = await db.createGroup('Camiseta');
    final m = await db.addVariant(g.id, ' M ', '789001', 4990, stockMilli: 5000, costCents: 2000);
    expect(
      (m.name, m.variantLabel, m.parentId, m.priceCents, m.stockMilli, m.costCents, m.isGroup),
      ('Camiseta · M', 'M', g.id, 4990, 5000, 2000, false),
    );
    expect((await db.stockHistory(m.id)).single.note, 'estoque inicial');
    expect((await db.productByCode('789001'))!.id, m.id);
    await expectLater(db.addVariant(g.id, 'M', '789002', 100), throwsArgumentError); // same size twice
    await expectLater(db.addVariant(g.id, 'G', '789001', 100), throwsA(predicate((e) => '$e'.contains('UNIQUE'))));
    await expectLater(db.addVariant(g.id, '  ', '789003', 100), throwsArgumentError);
    await expectLater(db.addVariant(g.id, 'GG', '789003', 0), throwsArgumentError);
    await expectLater(
      db.addVariant(g.id, 'GG', '789003', 100, costCents: -1),
      throwsArgumentError,
    ); // would inflate profit
    await expectLater(db.addVariant(m.id, 'x', '789004', 100), throwsArgumentError); // a variant is not a group
    await db.addVariant(g.id, 'G', '789005', 5990);
    expect([for (final v in await db.variantsOf(g.id)) v.variantLabel], ['G', 'M']);
    await db.saveProduct(ProductsCompanion(id: Value(m.id), active: const Value(false)));
    expect([for (final v in await db.variantsOf(g.id)) v.variantLabel], ['G']);
    expect((await db.select(db.products).get()).where((p) => p.code == 'GRP${g.id}').length, 1); // no rogue rows
  });

  test('the extrato adds the sizes up under the group; groups never show as running out', () async {
    final g = await db.createGroup('Camiseta');
    final m = await db.addVariant(g.id, 'M', '1', 5000, stockMilli: 9000);
    final gg = await db.addVariant(g.id, 'G', '2', 6000, stockMilli: 9000);
    final plain = await db.saveProduct(
      ProductsCompanion.insert(code: '3', name: 'Boné', priceCents: 3000, stockMilli: const Value(9000)),
    );
    await sell(m, 2);
    await sell(gg, 1);
    await sell(plain, 1);
    final (f, t) = periodRange(Period.today, DateTime.now());
    final s = await db.statement('Hoje', f, t);
    expect([for (final x in s.top) (x.name, x.qtyMilli, x.cents)], [('Camiseta', 3000, 16000), ('Boné', 1000, 3000)]);
    expect(s.lowStock, isEmpty); // the group row has stock 0 but is not a product
  });

  test('variants keep working with the stock ledger: a sale moves the variant, not the group', () async {
    final g = await db.createGroup('Camiseta');
    final m = await db.addVariant(g.id, 'M', '1', 5000, stockMilli: 5000);
    await sell(m, 2);
    expect((await (db.select(db.products)..where((p) => p.id.equals(m.id))).getSingle()).stockMilli, 3000);
    expect((await (db.select(db.products)..where((p) => p.id.equals(g.id))).getSingle()).stockMilli, 0);
  });

  test('v12 to v13 adds the three columns, once', () async {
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
              image_path TEXT NULL, min_stock_milli INTEGER NULL, track_lots INTEGER NOT NULL DEFAULT 0)''');
          raw.execute("INSERT INTO products (code, name, price_cents) VALUES ('a', 'A', 100)");
          raw.execute('PRAGMA user_version = 12');
        },
      ),
    );
    final p = (await db.select(db.products).get()).single;
    expect((p.parentId, p.variantLabel, p.isGroup), (null, null, false));
  });

  testWidgets('Produtos: tapping a group asks the size, then the chosen variant goes into the cart', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      final g = await db.createGroup('Camiseta');
      await db.addVariant(g.id, 'M', '1', 5000, stockMilli: 5000);
      await db.addVariant(g.id, 'G', '2', 6000, stockMilli: 0);
    });
    Future<void> settle() async {
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await tester.pumpWidget(MaterialApp(home: TillPage(db: db)));
    await settle();
    expect(find.text('Camiseta · M'), findsNothing); // the grid shows the group, not its variants
    await tester.tap(find.text('Camiseta'));
    await settle();
    expect(find.text('G'), findsOneWidget);
    await tester.tap(find.text('M'));
    await settle();
    expect(find.text('Ver carrinho'), findsOneWidget);
    await tester.tap(find.text('Ver carrinho'));
    await settle();
    expect(find.text('Camiseta · M'), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });

  testWidgets('the stock count lists the variants, never the group row', (tester) async {
    await tester.runAsync(() async {
      final g = await db.createGroup('Camiseta');
      await db.addVariant(g.id, 'M', '1', 5000, stockMilli: 5000);
    });
    await tester.pumpWidget(MaterialApp(home: CountPage(db: db)));
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Camiseta · M'), findsOneWidget);
    expect(find.text('Camiseta'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });
}
