import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';

import 'shift_helper.dart';

void main() {
  late AppDb db;
  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    await openTestShift(db);
  });
  tearDown(() => db.close());

  Future<Product> product(String code, int price, {String unit = 'un', int stock = 10000}) => db.saveProduct(
    ProductsCompanion.insert(
      code: code,
      name: 'P$code',
      priceCents: price,
      unit: Value(unit),
      stockMilli: Value(stock),
    ),
  );

  PaymentsCompanion pay(int sale, String rail, int amount, {int change = 0, String status = 'settled', String? ref}) =>
      PaymentsCompanion.insert(
        saleId: sale,
        rail: rail,
        amountCents: amount,
        changeCents: Value(change),
        status: Value(status),
        ref: Value(ref),
      );

  Future<List<CartLine>> parmesaoCart() async {
    final queijo = await product('005333', 9999, unit: 'kg', stock: 2000);
    return [
      CartLine(product: queijo, qtyMilli: 142, totalCents: 1420, fromScale: true),
      CartLine(product: queijo, qtyMilli: 142, totalCents: 1420, fromScale: true),
    ];
  }

  test('split card 10,00 + cash 50,00 on R\$ 28,40: change 31,60, committed, stock moved', () async {
    final id = await db.openSale(await parmesaoCart());
    expect((await db.sale(id)).status, 'open');
    expect((await db.productByCode('005333'))!.stockMilli, 2000); // nothing moves before commit

    await db.addPayment(pay(id, 'card_debit', 1000, ref: '123'));
    await db.addPayment(pay(id, 'cash', 5000, change: 3160));
    await db.commitSale(id);

    final s = await db.sale(id);
    expect((s.status, s.totalCents), ('committed', 2840));
    expect(s.paidAt, isNotNull);
    expect(await db.appliedCents(id, ['settled']), 2840);
    expect((await db.productByCode('005333'))!.stockMilli, 2000 - 284);
    expect(
      [for (final (i, u) in await db.saleLines(id)) (i.qtyMilli, i.totalCents, u)],
      [(142, 1420, 'kg'), (142, 1420, 'kg')],
    );
  });

  test('pending Lightning is not money: commit refused until settled', () async {
    final id = await db.openSale(await parmesaoCart());
    final ln = await db.addPayment(pay(id, 'ln', 2840, status: 'pending', ref: 'ab12'));
    expect((await db.pending('ln')).single.id, ln);
    await expectLater(db.commitSale(id), throwsStateError);
    expect((await db.sale(id)).status, 'open');

    // the invoice on screen holds the remaining: another rail cannot pay over it
    await expectLater(db.addPayment(pay(id, 'pix', 100)), throwsArgumentError);

    await db.settlePayment(ln, extId: 'ab12');
    expect(await db.pending('ln'), isEmpty);
    expect((await db.openSalesWithMoney()).single.id, id); // paid but not committed: must surface
    await db.commitSale(id);
    expect((await db.sale(id)).status, 'committed');
    expect(await db.openSalesWithMoney(), isEmpty);
  });

  test('refuses overpay, zero, payment on a committed sale, double commit', () async {
    final id = await db.openSale(await parmesaoCart());
    await expectLater(db.addPayment(pay(id, 'card_credit', 2841)), throwsArgumentError);
    await expectLater(db.addPayment(pay(id, 'cash', 1000, change: 1000)), throwsArgumentError);
    await db.addPayment(pay(id, 'pix', 2840));
    await db.commitSale(id);
    await expectLater(db.addPayment(pay(id, 'cash', 1)), throwsStateError);
    await expectLater(db.commitSale(id), throwsStateError);
  });

  test('expired invoice frees the amount for another rail', () async {
    final id = await db.openSale(await parmesaoCart());
    final ln = await db.addPayment(pay(id, 'ln', 2840, status: 'pending'));
    await db.expirePayment(ln);
    expect(await db.appliedCents(id, ['settled']), 0);
    await db.addPayment(pay(id, 'pix', 2840));
    await db.commitSale(id);
  });

  test('provider Pix pending reserves the amount like Lightning; settle may rewrite the rail', () async {
    final id = await db.openSale(await parmesaoCart());
    final pix = await db.addPayment(pay(id, 'pix', 2840, status: 'pending', ref: 'mp:123'));
    expect((await db.pending('pix')).single.ref, 'mp:123');
    expect(await db.pending('ln'), isEmpty);
    await expectLater(db.addPayment(pay(id, 'cash', 100)), throwsArgumentError);
    await expectLater(db.commitSale(id), throwsStateError);
    await db.settlePayment(pix, rail: 'card_credit', extId: '123');
    final p = (await db.watchPayments(id).first).single;
    expect((p.status, p.rail, p.settledAt != null), ('settled', 'card_credit', true));
    await db.commitSale(id);
  });

  test('a Mercado Pago payment id settles only one row (linked ids)', () async {
    final id = await db.openSale(await parmesaoCart());
    final a = await db.addPayment(pay(id, 'card_debit', 1420, status: 'pending', ref: 'mptap:'));
    await db.addPayment(pay(id, 'card_credit', 1420, status: 'pending', ref: 'mpcard:pdvcard-1-2'));
    expect(await db.mpLinkedIds(), isEmpty);
    await db.settlePayment(a, rail: 'card_credit', ref: 'mptap:777', extId: '777');
    expect(await db.mpLinkedIds(), {'777'});
    final p = (await db.watchPayments(id).first).firstWhere((x) => x.id == a);
    expect((p.status, p.rail, p.ref, p.extId), ('settled', 'card_credit', 'mptap:777', '777'));
  });

  test('concurrent provider claims with one external id settle exactly one payment', () async {
    final id = await db.openSale(await parmesaoCart());
    final a = await db.addPayment(pay(id, 'card_debit', 1420, status: 'pending', ref: 'mptap:'));
    final b = await db.addPayment(pay(id, 'card_credit', 1420, status: 'pending', ref: 'mpcard:p:e'));

    final results = await Future.wait([
      db.settlePayment(a, extId: 'same-payment'),
      db.settlePayment(b, extId: 'same-payment'),
    ]);

    expect(results, unorderedEquals([SettleResult.settled, SettleResult.duplicate]));
    final rows = await db.watchPayments(id).first;
    expect(rows.where((p) => p.status == 'settled'), hasLength(1));
    expect(rows.where((p) => p.status == 'pending'), hasLength(1));
    expect(await db.appliedCents(id, ['settled']), 1420);
    expect((await db.sale(id)).totalCents, 2840);
  });

  test('expired provider payment confirmed while sale is open settles and permits commit', () async {
    final id = await db.openSale(await parmesaoCart());
    final ln = await db.addPayment(pay(id, 'ln', 2840, status: 'pending', ref: 'open-hash'));
    await db.expirePayment(ln);

    expect(await db.settlePayment(ln, extId: 'open-hash'), SettleResult.settled);
    expect(await db.appliedCents(id, ['settled']), 2840);
    await expectLater(db.commitSale(id), completes);
    expect((await db.sale(id)).status, 'committed');
  });

  test('expired provider payment that would overpay an open sale is late', () async {
    final id = await db.openSale(await parmesaoCart());
    final tap = await db.addPayment(pay(id, 'card_debit', 2840, status: 'pending', ref: 'mptap:'));
    await db.expirePayment(tap);
    await db.addPayment(pay(id, 'cash', 2840));

    expect(await db.settlePayment(tap, extId: 'late-tap'), SettleResult.late);
    expect(await db.appliedCents(id, ['settled']), 2840);
    await expectLater(db.commitSale(id), completes);
  });

  test('expired provider payment confirmed after commit is late and outside the sale', () async {
    final id = await db.openSale(await parmesaoCart());
    final ln = await db.addPayment(pay(id, 'ln', 2840, status: 'pending', ref: 'late-hash'));
    await db.expirePayment(ln);
    await db.addPayment(pay(id, 'pix', 2840));
    await db.commitSale(id);

    expect(await db.settlePayment(ln, extId: 'late-hash'), SettleResult.late);
    expect(await db.appliedCents(id, ['settled']), 2840);
    expect(await db.appliedCents(id, ['settled', 'late']), 2840);
    final late = await db.latePayments();
    expect(late, hasLength(1));
    expect((late.single.id, late.single.status, late.single.extId), (ln, 'late', 'late-hash'));
  });

  test('expired provider payment confirmed after the sale was canceled is late, never revives it', () async {
    final id = await db.openSale(await parmesaoCart());
    final ln = await db.addPayment(pay(id, 'ln', 2840, status: 'pending', ref: 'canceled-hash'));
    await db.expirePayment(ln);
    await db.cancelOpenSale(id); // fits the total, so only the sale status keeps it out

    expect(await db.settlePayment(ln, extId: 'canceled-hash'), SettleResult.late);
    expect((await db.sale(id)).status, 'canceled');
    expect((await db.latePayments()).single.id, ln);
  });

  test('settling the same row with the same external id is idempotent', () async {
    final id = await db.openSale(await parmesaoCart());
    final pix = await db.addPayment(pay(id, 'pix', 2840, status: 'pending', ref: 'mp:order-1'));

    expect(await db.settlePayment(pix, extId: 'order-1'), SettleResult.settled);
    final settled = (await db.watchPayments(id).first).single;
    expect(await db.settlePayment(pix, extId: 'order-1'), SettleResult.alreadySettled);
    expect((await db.watchPayments(id).first).single, settled);
  });

  test('v2 to v3 backfills provider ids and quarantines duplicate legacy ids', () async {
    await db.close();
    db = AppDb(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE sale_items (id INTEGER PRIMARY KEY);
            CREATE TABLE sales (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              status TEXT NOT NULL,
              total_cents INTEGER NOT NULL,
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              paid_at INTEGER NULL,
              committed_at INTEGER NULL
            )
          ''');
          raw.execute('''
            CREATE TABLE payments (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              sale_id INTEGER NOT NULL REFERENCES sales (id),
              rail TEXT NOT NULL,
              amount_cents INTEGER NOT NULL,
              change_cents INTEGER NOT NULL DEFAULT 0,
              ref TEXT NULL,
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              status TEXT NOT NULL DEFAULT 'settled',
              sats INTEGER NULL,
              rate_cents INTEGER NULL,
              settled_at INTEGER NULL
            )
          ''');
          raw.execute('''
            CREATE TABLE products (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              code TEXT NOT NULL UNIQUE,
              name TEXT NOT NULL,
              price_cents INTEGER NOT NULL,
              stock_milli INTEGER NOT NULL DEFAULT 0
            )
          ''');
          raw.execute("INSERT INTO sales (id, status, total_cents) VALUES (1, 'committed', 500)");
          raw.execute('''
            INSERT INTO payments (id, sale_id, rail, amount_cents, ref, status) VALUES
              (1, 1, 'card_credit', 100, 'mpcard:pref:ext-ref:card-id', 'settled'),
              (2, 1, 'card_debit', 100, 'mptap:tap-id', 'settled'),
              (3, 1, 'pix', 100, 'mp:order-id', 'settled'),
              (4, 1, 'ln', 100, 'ln-hash', 'settled'),
              (5, 1, 'card_debit', 100, 'mptap:card-id', 'settled')
          ''');
          raw.execute('PRAGMA user_version = 2');
        },
      ),
    );

    final rows = await (db.select(db.payments)..orderBy([(p) => OrderingTerm.asc(p.id)])).get();
    expect([for (final p in rows) p.extId], ['card-id', 'tap-id', 'order-id', 'ln-hash', null]);
    expect((await db.latePayments()).single.id, 5);
    final indexes = await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'index'").get();
    expect(indexes.map((r) => r.read<String>('name')), contains('payments_ext_id_unique'));
  });

  test('imagePath round trip: file name stored, replaced, cleared', () async {
    final p = await product('7891021001946', 1599);
    expect(p.imagePath, isNull);
    final withPhoto = await db.saveProduct(ProductsCompanion(id: Value(p.id), imagePath: const Value('1.jpg')));
    expect(withPhoto.imagePath, '1.jpg');
    expect((await db.productByCode('7891021001946'))!.imagePath, '1.jpg');
    expect((await db.saveProduct(ProductsCompanion(id: Value(p.id), imagePath: const Value(null)))).imagePath, isNull);
  });

  for (final alreadyThere in [false, true]) {
    test('v5 to v6 adds products.image_path${alreadyThere ? ' (column already there: no failure)' : ''}', () async {
      await db.close();
      db = AppDb(
        NativeDatabase.memory(
          setup: (raw) {
            raw.execute('''
              CREATE TABLE products (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                code TEXT NOT NULL UNIQUE,
                name TEXT NOT NULL,
                price_cents INTEGER NOT NULL,
                unit TEXT NOT NULL DEFAULT 'un',
                stock_milli INTEGER NOT NULL DEFAULT 0,
                cost_cents INTEGER NULL,
                active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1)),
                created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
                ${alreadyThere ? ', image_path TEXT NULL' : ''}
              )
            ''');
            raw.execute("INSERT INTO products (code, name, price_cents) VALUES ('1', 'Velho', 500)");
            // the v7 step alters these two (only their existence matters here)
            raw.execute('CREATE TABLE sales (id INTEGER PRIMARY KEY)');
            raw.execute('CREATE TABLE payments (id INTEGER PRIMARY KEY)');
            raw.execute('CREATE TABLE sale_items (id INTEGER PRIMARY KEY)');
            raw.execute('PRAGMA user_version = 5');
          },
        ),
      );
      final old = await db.productByCode('1');
      expect(old!.name, 'Velho');
      expect(old.imagePath, isNull);
      final saved = await db.saveProduct(ProductsCompanion(id: Value(old.id), imagePath: const Value('a.jpg')));
      expect(saved.imagePath, 'a.jpg');
    });
  }

  test('cancelOpenSale only without money', () async {
    final id = await db.openSale(await parmesaoCart());
    final ln = await db.addPayment(pay(id, 'ln', 2840, status: 'pending'));
    await expectLater(db.cancelOpenSale(id), throwsStateError);
    await db.expirePayment(ln);
    await db.cancelOpenSale(id);
    expect((await db.sale(id)).status, 'canceled');
    expect((await db.productByCode('005333'))!.stockMilli, 2000);
  });

  test('openSale rolls back entirely when an item fails (FK)', () async {
    final cafe = await product('7891021001946', 1599);
    final ghost = Product(
      id: 999,
      code: 'x',
      name: 'x',
      priceCents: 1,
      unit: 'un',
      stockMilli: 0,
      trackLots: false,
      isGroup: false,
      active: true,
      createdAt: DateTime(2026),
      tracksStock: true,
    );
    await expectLater(
      db.openSale([
        CartLine(product: cafe, qtyMilli: 1000, totalCents: 1599),
        CartLine(product: ghost, qtyMilli: 1000, totalCents: 1),
      ]),
      throwsA(isA<SqliteException>()),
    );
    expect(await db.select(db.sales).get(), isEmpty);
    expect(await db.select(db.saleItems).get(), isEmpty);
  });

  test('empty sale and duplicate product code rejected', () async {
    expect(() => db.openSale([]), throwsArgumentError);
    await product('7891021001946', 1599);
    await expectLater(product('7891021001946', 1), throwsA(isA<SqliteException>()));
  });
}
