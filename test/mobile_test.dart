import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull, Column;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/product_image.dart';
import 'package:ibirapay_pdv/products_page.dart';
import 'package:ibirapay_pdv/scan_page.dart';
import 'package:ibirapay_pdv/till_page.dart';

/// Touch till on the MHT-M3 (720x1280 @2.25): picking products, product photos, camera scan gate.
void main() {
  group('ScanGate', () {
    final t0 = DateTime(2026, 10, 25, 12);
    DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

    test('same label in view is taken once, again only after it left the view', () {
      final g = ScanGate();
      expect(g.accept('A', at(0)), isTrue);
      g.done();
      expect(g.accept('A', at(250)), isFalse); // camera keeps reporting it
      expect(g.accept('A', at(500)), isFalse);
      expect(g.accept('A', at(1000)), isFalse); // still being reported: never "absent" in between
      expect(g.accept('A', at(2200)), isFalse); // a 1.2 s focus/glare gap is not "left the view"
      expect(g.accept('A', at(4000)), isTrue); // gone for 1.8 s, then shown again: a second unit
    });

    test('a different code is taken at once', () {
      final g = ScanGate();
      expect(g.accept('A', at(0)), isTrue);
      g.done();
      expect(g.accept('B', at(100)), isTrue);
    });

    test('nothing is taken while the previous code is being handled', () {
      final g = ScanGate();
      expect(g.accept('A', at(0)), isTrue);
      expect(g.busy, isTrue);
      expect(g.accept('B', at(5000)), isFalse); // registration dialog still open
      g.done();
      expect(g.accept('B', at(5001)), isTrue);
    });
  });

  group('ScanPage confirmation', () {
    // the camera preview is replaced by buttons that report a detection
    late void Function(String) detect; // what the camera would call; works while a window covers the buttons

    Future<void> open(WidgetTester tester, Future<ScanOutcome?> Function(String) onCode) => tester.pumpWidget(
      MaterialApp(
        home: ScanPage(
          onCode: onCode,
          status: () => 'Total R\$ 5,00',
          previewForTest: (detected) {
            detect = detected;
            return Column(
              children: [
                for (final c in ['A', 'B']) TextButton(onPressed: () => detected(c), child: Text('ler $c')),
              ],
            );
          },
        ),
      ),
    );

    testWidgets('a scanned product is confirmed by a window that waits for OK, and blocks the next scan until then', (
      tester,
    ) async {
      final seen = <String>[];
      await open(tester, (c) async {
        seen.add(c);
        return (text: 'Café escaneado', ok: true);
      });
      await tester.tap(find.text('ler A'));
      await tester.pumpAndSettle();
      expect(find.text('Café escaneado'), findsOneWidget);
      expect(find.text('Total R\$ 5,00'), findsNWidgets(2)); // page footer + window
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      // the camera keeps seeing codes behind the window: none may be taken until OK
      detect('B');
      await tester.pump();
      expect(seen, ['A']);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Café escaneado'), findsNothing);
      expect(seen, ['A']);
      await tester.tap(find.text('ler B'));
      await tester.pumpAndSettle();
      expect(seen, ['A', 'B']);
      expect(find.text('Café escaneado'), findsOneWidget);
    });

    testWidgets('a refusal shows an error window; nothing to confirm shows no window', (tester) async {
      var n = 0;
      await open(tester, (c) async => n++ == 0 ? (text: 'Queijo é vendido por kg', ok: false) : null);
      await tester.tap(find.text('ler A'));
      await tester.pumpAndSettle();
      expect(find.text('Queijo é vendido por kg'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ler B')); // registration cancelled: null outcome
      await tester.pumpAndSettle();
      expect(find.text('OK'), findsNothing);
    });

    testWidgets('Concluir is disabled while the code is still being handled', (tester) async {
      final slow = Completer<ScanOutcome?>();
      await open(tester, (_) => slow.future);
      await tester.tap(find.text('ler A'));
      await tester.pump();
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Concluir')).onPressed, isNull);
      slow.complete((text: 'X escaneado', ok: true));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Concluir')).onPressed, isNotNull);
    });
  });

  group('product photo', () {
    late Directory tmp;
    setUp(() {
      tmp = Directory.systemTemp.createTempSync('pdv_img');
      productImagesDir = tmp;
    });
    tearDown(() {
      productImagesDir = null;
      tmp.deleteSync(recursive: true);
    });

    testWidgets('missing file, no photo and a path-like name all fall back to the icon', (tester) async {
      for (final n in [null, 'ghost.jpg', '../etc/passwd']) {
        await tester.pumpWidget(MaterialApp(home: ProductThumb(n)));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$n');
        expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget, reason: '$n');
      }
    });

    test('store copies under a fresh name; delete is quiet when the file is gone', () async {
      final src = File('${tmp.path}/shot.bin')..writeAsBytesSync([1, 2, 3]);
      final name = await storeProductImage(src.path);
      expect(File('${tmp.path}/$name').readAsBytesSync(), [1, 2, 3]);
      deleteProductImage(name);
      expect(File('${tmp.path}/$name').existsSync(), isFalse);
      deleteProductImage(name); // already gone
      deleteProductImage(null);
      deleteProductImage('../x');
    });
  });

  group('picking products on the till', () {
    late AppDb db;
    setUp(() => db = AppDb(NativeDatabase.memory()));

    Future<void> done(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    }

    Future<Product> product(String code, String name, int price, {String unit = 'un'}) => db.saveProduct(
      ProductsCompanion.insert(
        code: code,
        name: name,
        priceCents: price,
        unit: Value(unit),
        stockMilli: const Value(9000),
      ),
    );

    Future<void> m3(WidgetTester tester) async {
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2.25;
      addTearDown(tester.view.reset);
    }

    testWidgets('a tap on a card adds one unit; kg is refused with the reason; the cart edits the lines', (
      tester,
    ) async {
      await m3(tester);
      await tester.runAsync(() async {
        await product('1', 'Café', 1599);
        await product('2', 'Queijo', 9999, unit: 'kg');
      });
      await tester.pumpWidget(MaterialApp(home: TillPage(db: db)));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Café'));
      await tester.pump();
      await tester.tap(find.text('Café'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Queijo'));
      await tester.pump();
      expect(find.textContaining('vendido por kg'), findsOneWidget); // refusal on the notice banner
      expect(find.text('2 itens'), findsOneWidget);

      await tester.tap(find.text('Ver carrinho'));
      await tester.pumpAndSettle();
      expect(find.textContaining('2 × R\$ 15,99'), findsOneWidget); // one line, quantity 2
      expect(find.text('R\$ 31,98'), findsWidgets);
      await tester.tap(find.byTooltip('Mais um'));
      await tester.pump();
      expect(find.textContaining('3 × R\$ 15,99'), findsOneWidget);
      await tester.tap(find.byTooltip('Tirar um'));
      await tester.tap(find.byTooltip('Tirar um'));
      await tester.pump();
      expect(find.textContaining('1 × R\$ 15,99'), findsOneWidget);
      await tester.tap(find.byTooltip('Tirar um')); // the last unit empties the cart: the page closes itself
      await tester.pumpAndSettle();
      expect(find.text('Ver carrinho'), findsNothing);
      await done(tester);
    });

    testWidgets('Estoque (the products page without a picker): a tap moves stock, the pencil edits', (tester) async {
      await m3(tester);
      await tester.runAsync(() => product('1', 'Café', 1599));
      await tester.pumpWidget(MaterialApp(home: ProductsPage(db: db)));
      await tester.pumpAndSettle();
      expect(find.text('Estoque'), findsOneWidget); // the title: no picker, no "Produtos"
      await tester.tap(find.byTooltip('Editar').first);
      await tester.pumpAndSettle();
      expect(find.text('Editar produto'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Café'));
      await tester.pumpAndSettle();
      expect(find.text('Movimentar estoque'), findsOneWidget);
      await done(tester);
    });

    testWidgets('a price edited mid-sale starts its own line (unit price x qty always equals the total)', (
      tester,
    ) async {
      await m3(tester);
      final p = (await tester.runAsync(() => product('1', 'Café', 1000)))!;
      await tester.pumpWidget(MaterialApp(home: TillPage(db: db)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Café'));
      await tester.pump();
      await tester.pumpAndSettle(); // drift ops started in the fake zone hold the DB lock until pumped
      await db.saveProduct(
        ProductsCompanion(id: Value(p.id), priceCents: const Value(1500)),
      ); // in-memory sqlite is synchronous
      await tester.pumpAndSettle();
      await tester.tap(find.text('Café'));
      await tester.pump();
      await tester.tap(find.text('Ver carrinho'));
      await tester.pumpAndSettle();
      expect(find.textContaining('1 × R\$ 10,00'), findsOneWidget);
      expect(find.textContaining('1 × R\$ 15,00'), findsOneWidget);
      expect(find.text('R\$ 25,00'), findsWidgets);
      await done(tester);
    });
  });
}
