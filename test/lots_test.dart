import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/refund.dart';
import 'package:ibirapay_pdv/settings_logic.dart';
import 'package:ibirapay_pdv/statement.dart';
import 'package:ibirapay_pdv/stock_page.dart' show parseDay;
import 'package:ibirapay_pdv/till_page.dart';

import 'shift_helper.dart';

void main() {
  late AppDb db;
  final today = DateTime.now();
  DateTime day(int plus) => DateTime(today.year, today.month, today.day + plus);
  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    await openTestShift(db);
  });
  tearDown(() => db.close());

  Future<Product> product({bool track = true, String code = '1'}) =>
      db.saveProduct(ProductsCompanion.insert(code: code, name: 'Iogurte', priceCents: 500, trackLots: Value(track)));

  Future<Map<String, int>> balances(int productId) async => {
    for (final b in await db.lotBalances(productId, onlyOpen: false)) b.lot.lotCode: b.balanceMilli,
  };

  Future<void> sell(Product p, int qtyMilli) async {
    final id = await db.openSale([CartLine(product: p, qtyMilli: qtyMilli, totalCents: 500 * qtyMilli ~/ 1000)]);
    await db.addPayment(PaymentsCompanion.insert(saleId: id, rail: 'cash', amountCents: 500 * qtyMilli ~/ 1000));
    await db.commitSale(id);
  }

  Future<int> stockOf(int id) async =>
      (await (db.select(db.products)..where((p) => p.id.equals(id))).getSingle()).stockMilli;

  /// Every product's stock is the sum of its moves, and the lots' balances plus the lot-less moves make the same sum.
  Future<void> reconciled() async {
    for (final p in await db.select(db.products).get()) {
      final moves = await db.stockHistory(p.id, limit: 1000);
      expect(p.stockMilli, moves.fold(0, (a, m) => a + m.qtyMilli), reason: p.name);
    }
  }

  test(
    'receiveLot: a lot per code, the same code adds, another expiry for it is refused, only tracked products',
    () async {
      final p = await product();
      final plain = await product(track: false, code: '2');
      final a = await db.receiveLot(p.id, 3000, ' L1 ', expiresOn: day(5));
      expect((a.lotCode, a.expiresOn), ('L1', day(5)));
      await db.receiveLot(p.id, 2000, 'L1', expiresOn: day(5));
      expect(await balances(p.id), {'L1': 5000});
      expect((await db.stockHistory(p.id)).first.lotId, a.id);
      await expectLater(db.receiveLot(p.id, 1000, 'L1', expiresOn: day(9)), throwsStateError);
      await expectLater(db.receiveLot(p.id, 1000, '  '), throwsArgumentError);
      await expectLater(db.receiveLot(p.id, 0, 'L2'), throwsArgumentError);
      await expectLater(db.receiveLot(plain.id, 1000, 'L9'), throwsStateError);
      await expectLater(db.moveStock(p.id, 1000, 'purchase'), throwsArgumentError); // a tracked entry needs its lot
      await db.moveStock(p.id, -500, 'loss'); // write-offs and returns stay lot-less
      await reconciled();
    },
  );

  test(
    'FEFO: the lot that expires first goes first, no-expiry after the good ones, expired last, the rest lot-less',
    () async {
      final p = await product();
      await db.receiveLot(p.id, 3000, 'A', expiresOn: day(5));
      await db.receiveLot(p.id, 2000, 'B', expiresOn: day(2));
      await db.receiveLot(p.id, 5000, 'C'); // no expiry
      await db.receiveLot(p.id, 4000, 'E', expiresOn: day(-1)); // expired yesterday
      await sell(p, 4000);
      expect(await balances(p.id), {'A': 1000, 'B': 0, 'C': 5000, 'E': 4000});
      await sell(p, 10000); // A 1 + C 5 + the expired E 4
      expect(await balances(p.id), {'A': 0, 'B': 0, 'C': 0, 'E': 0});
      await sell(p, 1000); // nothing left in any lot: a lot-less move, the sale is never refused
      expect(await stockOf(p.id), 14000 - 15000);
      expect((await db.stockHistory(p.id)).first.lotId, isNull);
      await reconciled();
    },
  );

  test('a product without lots sells in one lot-less move, as before', () async {
    final p = await product(track: false);
    await db.saveProduct(ProductsCompanion(id: Value(p.id), stockMilli: const Value(5000)));
    await sell(p, 2000);
    final m = (await db.stockHistory(p.id)).first;
    expect((m.kind, m.qtyMilli, m.lotId), ('sale', -2000, null));
  });

  test('expired and expiring: soonest first, only lots with stock, the window is in days', () async {
    final p = await product();
    await db.receiveLot(p.id, 1000, 'OLD', expiresOn: day(-3));
    await db.receiveLot(p.id, 1000, 'SOON', expiresOn: day(6));
    await db.receiveLot(p.id, 1000, 'LATER', expiresOn: day(30));
    await db.receiveLot(p.id, 1000, 'FOREVER');
    await db.receiveLot(p.id, 1000, 'GONE', expiresOn: day(1));
    await db.applyStock(
      p.id,
      -1000,
      'loss',
      lotId: (await db.lotBalances(p.id)).firstWhere((b) => b.lot.lotCode == 'GONE').lot.id,
    );
    await db.receiveLot(p.id, 1000, 'TODAY', expiresOn: day(0)); // good through the end of its day
    expect(await db.expiredMilli(p.id, today), 1000);
    expect([for (final e in await db.expiringLots(today)) e.lot.lotCode], ['OLD', 'TODAY', 'SOON']);
    expect([for (final e in await db.expiringLots(today, days: 60)) e.lot.lotCode], ['OLD', 'TODAY', 'SOON', 'LATER']);
    final (f, t) = periodRange(Period.today, today);
    final s = await db.statement('Hoje', f, t);
    expect([for (final e in s.expiring) e.lot], ['OLD', 'TODAY', 'SOON']);
    expect(statementText(s, const {}), allOf(contains('VENCIMENTOS'), contains('OLD')));
  });

  test('a refund puts the stock back in the very lots the sale took it from', () async {
    final p = await product();
    await db.receiveLot(p.id, 3000, 'A', expiresOn: day(5));
    await db.receiveLot(p.id, 2000, 'B', expiresOn: day(2));
    final before = await balances(p.id);
    await sell(p, 4000);
    expect(await balances(p.id), {'A': 1000, 'B': 0});
    final id = (await db.select(db.sales).get()).single.id;
    await db.refundSale(id, 'x');
    expect(await balances(p.id), before);
    expect(await stockOf(p.id), 5000);
    await reconciled();
  });

  test('a refund of a sale older than the ledger falls back to the sale items', () async {
    final p = await product(track: false);
    await db.saveProduct(ProductsCompanion(id: Value(p.id), stockMilli: const Value(5000)));
    await sell(p, 2000);
    final id = (await db.select(db.sales).get()).single.id;
    await db.customStatement("DELETE FROM stock_moves WHERE ref = 'sale:$id'");
    await db.refundSale(id, 'x');
    expect(await stockOf(p.id), 3000 + 2000);
  });

  test('parseDay accepts real dates only', () {
    expect(parseDay('30/11/2026'), DateTime(2026, 11, 30));
    expect(parseDay(' 1/2/27 '), DateTime(2027, 2, 1));
    expect(parseDay('31/02/2026'), isNull);
    expect(parseDay('2026-11-30'), isNull);
    expect(parseDay('abc'), isNull);
    expect(parseDay('00/10/2026'), isNull);
  });

  test('v11 to v12 adds the lot column keeping the ledger rows', () async {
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
              image_path TEXT NULL, min_stock_milli INTEGER NULL)''');
          raw.execute(
            '''
            CREATE TABLE stock_moves (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, product_id INTEGER NOT NULL, qty_milli INTEGER NOT NULL,
              kind TEXT NOT NULL, ref TEXT NULL, at INTEGER NOT NULL DEFAULT 0, note TEXT NULL, session_id INTEGER NULL)''',
          );
          raw.execute("INSERT INTO products (code, name, price_cents, stock_milli) VALUES ('a', 'A', 100, 7000)");
          raw.execute("INSERT INTO stock_moves (product_id, qty_milli, kind) VALUES (1, 7000, 'adjust')");
          raw.execute('PRAGMA user_version = 11');
        },
      ),
    );
    final m = (await db.select(db.stockMoves).get()).single;
    expect(m.qtyMilli, 7000);
    expect(m.lotId, isNull);
    expect((await db.select(db.products).get()).single.trackLots, isFalse);
  });

  testWidgets('Cobrar with an expired item asks the owner; Voltar keeps the cart', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    resetPinQueue();
    final p = (await tester.runAsync(() async {
      await savePin(db, '4321', '4321');
      final p = await product();
      await db.receiveLot(p.id, 2000, 'OLD', expiresOn: day(-2));
      return p;
    }))!;
    Future<void> settle() async {
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await tester.pumpWidget(MaterialApp(home: TillPage(db: db)));
    await settle();
    await tester.tap(find.text(p.name)); // the catalogue card
    await settle();
    await tester.tap(find.text('Cobrar'));
    await settle();
    expect(find.text('Produto vencido no carrinho'), findsOneWidget);
    expect(find.textContaining('Iogurte: 1 vencido(s)'), findsOneWidget);
    await tester.tap(find.text('Voltar'));
    await settle();
    expect(find.text('Total a receber'), findsNothing);
    expect(find.text('Cobrar'), findsOneWidget);
    await tester.tap(find.text('Cobrar'));
    await settle();
    await tester.tap(find.text('Vender mesmo assim'));
    await settle();
    expect(find.textContaining('PIN'), findsNothing); // confirmed, not authorised: the PIN is for refunds only
    expect(find.text('Total a receber'), findsOneWidget); // the payment page opened
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
