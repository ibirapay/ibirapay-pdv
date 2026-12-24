import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/settings_logic.dart';
import 'package:ibirapay_pdv/stock_page.dart';
import 'package:ibirapay_pdv/till_page.dart';

import 'shift_helper.dart';

void main() {
  late AppDb db;
  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    await openTestShift(db);
  });
  tearDown(() => db.close());

  Future<Product> product(String code, {String unit = 'un', int price = 500, int stock = 0, bool active = true}) async {
    final p = await db.saveProduct(
      ProductsCompanion.insert(
        code: code,
        name: 'Café',
        priceCents: price,
        unit: Value(unit),
        stockMilli: Value(stock),
      ),
    );
    if (!active) await db.saveProduct(ProductsCompanion(id: Value(p.id), active: const Value(false)));
    return p;
  }

  Future<int> stockOf(int id) async =>
      (await (db.select(db.products)..where((p) => p.id.equals(id))).getSingle()).stockMilli;

  test('addPack: unit products only, 2+ units, a code that is nobody else\'s', () async {
    final p = await product('111');
    final kg = await product('222', unit: 'kg');
    await expectLater(db.addPack(kg.id, '900', 12), throwsArgumentError);
    await expectLater(db.addPack(p.id, '  ', 12), throwsArgumentError);
    await expectLater(db.addPack(p.id, '900', 1), throwsArgumentError);
    await expectLater(db.addPack(p.id, '900', 12, costCents: -1), throwsArgumentError);
    await expectLater(
      db.addPack(p.id, '222', 12),
      throwsA(predicate((e) => '$e'.contains('UNIQUE'))),
    ); // a product's code
    final k = await db.addPack(p.id, ' 900 ', 12, label: ' fardo ');
    expect((k.code, k.factorMilli, k.label), ('900', 12000, 'fardo'));
    await expectLater(db.addPack(p.id, '900', 6), throwsA(anything)); // the same box code twice
    await expectLater(
      db.saveProduct(ProductsCompanion.insert(code: '900', name: 'X', priceCents: 1)),
      throwsA(predicate((e) => '$e'.contains('UNIQUE'))),
    );
    expect([for (final x in await db.packsOf(p.id)) x.code], ['900']);
    await db.removePack(k.id);
    expect(await db.packsOf(p.id), isEmpty);
  });

  test('packByCode finds the box and its product, but not for an inactive product', () async {
    final p = await product('111');
    await db.addPack(p.id, '900', 12);
    final found = (await db.packByCode('900'))!;
    expect((found.$1.factorMilli, found.$2.id), (12000, p.id));
    expect(await db.packByCode('901'), isNull);
    await db.saveProduct(ProductsCompanion(id: Value(p.id), active: const Value(false)));
    expect(await db.packByCode('900'), isNull);
  });

  test('buyPacks books boxes x units; a box cost becomes the unit cost; no cost leaves the cost alone', () async {
    final p = await product('111', stock: 1000);
    final k = await db.addPack(p.id, '900', 12);
    await db.buyPacks(k.id, 3);
    expect(await stockOf(p.id), 1000 + 36000);
    expect((await db.stockHistory(p.id)).first.note, '3 caixa(s) de 12');
    expect((await db.stockHistory(p.id)).first.kind, 'purchase');
    expect((await (db.select(db.products)..where((x) => x.id.equals(p.id))).getSingle()).costCents, isNull);
    await db.buyPacks(k.id, 1, boxCostCents: 1250); // 12,50 / 12 = 1,0417 -> 104
    final after = await (db.select(db.products)..where((x) => x.id.equals(p.id))).getSingle();
    expect(after.costCents, 104);
    expect((await db.packsOf(p.id)).single.costCents, 1250);
    await expectLater(db.buyPacks(k.id, 0), throwsArgumentError);
    await expectLater(db.buyPacks(k.id, 1, boxCostCents: -5), throwsArgumentError);
    expect(await stockOf(p.id), 1000 + 48000);
  });

  testWidgets('scanning a box at the till puts all its units in the cart; scanning it again adds another box', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    final p = (await tester.runAsync(() => product('111')))!;
    await tester.runAsync(() => db.addPack(p.id, '7890000000011', 12));
    await tester.pumpWidget(MaterialApp(home: TillPage(db: db)));
    await tester.pumpAndSettle();

    Future<void> scan(String code) async {
      Future<void> key(PhysicalKeyboardKey pk, LogicalKeyboardKey lk) async {
        await simulateKeyDownEvent(lk, physicalKey: pk);
        await simulateKeyUpEvent(lk, physicalKey: pk);
      }

      const digits = {
        '0': (PhysicalKeyboardKey.digit0, LogicalKeyboardKey.digit0),
        '1': (PhysicalKeyboardKey.digit1, LogicalKeyboardKey.digit1),
        '7': (PhysicalKeyboardKey.digit7, LogicalKeyboardKey.digit7),
        '8': (PhysicalKeyboardKey.digit8, LogicalKeyboardKey.digit8),
        '9': (PhysicalKeyboardKey.digit9, LogicalKeyboardKey.digit9),
      };
      for (final c in code.split('')) {
        await key(digits[c]!.$1, digits[c]!.$2);
      }
      await key(PhysicalKeyboardKey.enter, LogicalKeyboardKey.enter);
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await scan('7890000000011');
    expect(tester.takeException(), isNull);
    expect(find.text('R\$ 60,00'), findsWidgets); // 12 x 5,00 on the cart bar
    await tester.tap(find.text('Ver carrinho'));
    await tester.pumpAndSettle();
    expect(find.textContaining('12 × R\$ 5,00'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await scan('7890000000011');
    await tester.tap(find.text('Ver carrinho'));
    await tester.pumpAndSettle();
    expect(find.textContaining('24 × R\$ 5,00'), findsOneWidget); // same price: the same line grows
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });

  testWidgets('Compra por caixa: boxes become units; a box cost updates the unit cost, no PIN', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    resetPinQueue();
    final p = (await tester.runAsync(() async {
      await savePin(db, '4321', '4321');
      final p = await product('111', stock: 1000);
      await db.addPack(p.id, '900', 12, label: 'fardo');
      return p;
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

    showStockDialog(ctx, db, p);
    await settle();
    await tester.tap(find.text('Compra por caixa'));
    await settle();
    await tester.enterText(find.widgetWithText(TextField, 'Quantas caixas'), '2');
    await tester.tap(find.text('Salvar')); // no cost typed: no PIN
    await settle();
    expect(find.textContaining('PIN do dono'), findsNothing);
    expect(await tester.runAsync(() => stockOf(p.id)), 1000 + 24000);

    final again = (await tester.runAsync(() => (db.select(db.products)..where((x) => x.id.equals(p.id))).getSingle()))!;
    showStockDialog(ctx, db, again);
    await settle();
    await tester.tap(find.text('Compra por caixa'));
    await settle();
    await tester.enterText(find.widgetWithText(TextField, 'Quantas caixas'), '1');
    await tester.enterText(find.widgetWithText(TextField, 'Custo da caixa (R\$), opcional'), '12,00');
    await tester.tap(find.text('Salvar'));
    await settle();
    expect(find.textContaining('PIN'), findsNothing);
    expect(await tester.runAsync(() => stockOf(p.id)), 1000 + 24000 + 12000);
    final after = (await tester.runAsync(() => (db.select(db.products)..where((x) => x.id.equals(p.id))).getSingle()))!;
    expect(after.costCents, 100); // 12,00 / 12 units
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
