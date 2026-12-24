import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/refund.dart';
import 'package:ibirapay_pdv/statement.dart';

import 'shift_helper.dart';

/// v15: a product that does not track stock (the POS mode's 'Venda avulsa', a service) never touches the ledger.
void main() {
  late AppDb db;
  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    await openTestShift(db);
  });
  tearDown(() => db.close());

  Future<int> sell(List<CartLine> lines) async {
    final id = await db.openSale(lines);
    final total = lines.fold(0, (s, l) => s + l.totalCents);
    await db.addPayment(PaymentsCompanion.insert(saleId: id, rail: 'pix', amountCents: total));
    await db.commitSale(id);
    return id;
  }

  Future<int> moves() async => (await db.select(db.stockMoves).get()).length;

  test('a POS sale and its refund move no stock; the line keeps the typed amount and description', () async {
    final pos = await db.posProduct();
    expect((pos.tracksStock, pos.code), (false, posCode));
    expect((await db.posProduct()).id, pos.id); // created once
    final id = await sell([
      CartLine(product: pos.copyWith(priceCents: 1250, name: 'Conserto'), qtyMilli: 1000, totalCents: 1250),
    ]);
    expect(await moves(), 0);
    final item = (await db.saleLines(id)).single.$1;
    expect((item.name, item.unitPriceCents, item.totalCents), ('Conserto', 1250, 1250));
    // the refund falls back to the sale items when the sale has no moves: still nothing for a no-stock product
    await db.refundSale(id, 'Cliente desistiu');
    expect(await moves(), 0);
    expect((await db.posProduct()).stockMilli, 0);
  });

  test('a mixed sale moves only the tracked product, and its refund brings only that back', () async {
    final pos = await db.posProduct();
    final cafe = await db.saveProduct(
      ProductsCompanion.insert(code: '1', name: 'Café', priceCents: 500, stockMilli: const Value(3000)),
    );
    final id = await sell([
      CartLine(product: cafe, qtyMilli: 1000, totalCents: 500),
      CartLine(product: pos.copyWith(priceCents: 700), qtyMilli: 1000, totalCents: 700),
    ]);
    Future<int> stockOf(int pid) async =>
        (await (db.select(db.products)..where((p) => p.id.equals(pid))).getSingle()).stockMilli;
    expect((await stockOf(cafe.id), await stockOf(pos.id)), (2000, 0));
    await db.refundSale(id, 'Outro');
    expect((await stockOf(cafe.id), await stockOf(pos.id)), (3000, 0));
  });

  test('the reserved code is refused for products, variants and boxes; a squatter blocks posProduct', () async {
    final a = await db.saveProduct(ProductsCompanion.insert(code: 'A', name: 'A', priceCents: 100));
    await expectLater(
      db.saveProduct(ProductsCompanion.insert(code: posCode, name: 'X', priceCents: 1)),
      throwsStateError,
    );
    await expectLater(db.saveProduct(ProductsCompanion(id: Value(a.id), code: const Value(posCode))), throwsStateError);
    await expectLater(db.addPack(a.id, posCode, 6), throwsArgumentError);
    final g = await db.createGroup('G');
    await expectLater(db.addVariant(g.id, 'M', posCode, 100), throwsStateError);
    // a row that got the code some other way (no API can) is never taken for the POS product
    await db.customStatement("UPDATE products SET code = 'pos:avulsa' WHERE id = ${a.id}");
    await expectLater(db.posProduct(), throwsStateError);
  });

  test('the hidden product stays out of the lists, the count and the running-out report', () async {
    await db.posProduct();
    await db.saveProduct(
      ProductsCompanion.insert(code: 'S', name: 'Entrega', priceCents: 500, tracksStock: const Value(false)),
    );
    expect([for (final p in await db.watchProducts('').first) p.name], ['Entrega']);
    expect(await db.productByCode(posCode), isNull);
    final (from, to) = periodRange(Period.today, DateTime.now());
    expect((await db.statement('Hoje', from, to)).lowStock, isEmpty); // stock 0 <= min 0, but no stock to watch
    expect(await db.countStock((await db.posProduct()).id, 5000), 5000);
    expect(await moves(), 0);
  });

  test('a refund returns the stock the sale took even if the product stopped tracking stock meanwhile', () async {
    final cafe = await db.saveProduct(
      ProductsCompanion.insert(code: '1', name: 'Café', priceCents: 500, stockMilli: const Value(3000)),
    );
    final id = await sell([CartLine(product: cafe, qtyMilli: 1000, totalCents: 500)]);
    await (db.update(
      db.products,
    )..where((p) => p.id.equals(cafe.id))).write(const ProductsCompanion(tracksStock: Value(false)));
    await db.refundSale(id, 'Outro');
    final back = await (db.select(db.products)..where((p) => p.id.equals(cafe.id))).getSingle();
    expect(back.stockMilli, 3000);
  });

  test('v14 to v15 adds tracks_stock (on) and category, once', () async {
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
              image_path TEXT NULL, min_stock_milli INTEGER NULL, track_lots INTEGER NOT NULL DEFAULT 0,
              parent_id INTEGER NULL REFERENCES products (id), variant_label TEXT NULL,
              is_group INTEGER NOT NULL DEFAULT 0 CHECK (is_group IN (0, 1)))''');
          raw.execute("INSERT INTO products (code, name, price_cents) VALUES ('a', 'A', 100)");
          raw.execute('PRAGMA user_version = 14');
        },
      ),
    );
    final p = (await db.select(db.products).get()).single;
    expect((p.tracksStock, p.category), (true, null));
  });
}
