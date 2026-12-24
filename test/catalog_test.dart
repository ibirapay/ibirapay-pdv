import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/products_page.dart';
import 'package:ibirapay_pdv/till_page.dart';
import 'package:ibirapay_pdv/ui/theme.dart';

import 'shift_helper.dart';

/// The catalogue of the Venda tab: search, category chips, "+ Categoria", the cart bar.
void main() {
  late AppDb db;
  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    await openTestShift(db);
    await db.saveProduct(
      ProductsCompanion.insert(code: '1', name: 'Café', priceCents: 700, category: const Value('Bebidas')),
    );
    await db.saveProduct(
      ProductsCompanion.insert(code: '2', name: 'Pão de queijo', priceCents: 550, category: const Value('Salgados')),
    );
    await db.saveProduct(ProductsCompanion.insert(code: '3', name: 'Sem categoria', priceCents: 100));
    await db.posProduct(); // the hidden POS line exists: it must never show up here
  });

  Future<void> boot(WidgetTester tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(),
        home: TillPage(db: db),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> done(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  testWidgets('Todos lists every product but the hidden POS one; a category chip filters; the search can be typed in', (
    tester,
  ) async {
    await boot(tester);
    expect(find.text('Venda avulsa'), findsNothing);
    for (final n in ['Café', 'Pão de queijo', 'Sem categoria']) {
      expect(find.text(n), findsOneWidget);
    }
    await tester.tap(find.widgetWithText(ChoiceChip, 'Bebidas'));
    await tester.pump();
    expect(find.text('Café'), findsOneWidget);
    expect(find.text('Pão de queijo'), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Todos'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'queijo'); // outside ExcludeFocus: typing works
    await tester.pump();
    expect(find.text('Pão de queijo'), findsOneWidget);
    expect(find.text('Café'), findsNothing);
    await tester.enterText(find.byType(TextField), '3'); // by code
    await tester.pump();
    expect(find.text('Sem categoria'), findsOneWidget);
    await done(tester);
  });

  testWidgets('+ Categoria adds a chip that survives a restart (setting catalog.categories)', (tester) async {
    await boot(tester);
    await tester.drag(find.widgetWithText(ChoiceChip, 'Todos'), const Offset(-500, 0)); // the chip row scrolls
    await tester.pump();
    await tester.tap(find.widgetWithText(ActionChip, 'Categoria'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nome da categoria'), 'Doces');
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ChoiceChip, 'Doces'), findsOneWidget);
    expect(find.text('Nenhum produto'), findsOneWidget); // selected, and still empty
    expect(await tester.runAsync(() => db.setting('catalog.categories', '')), 'Doces');
    await done(tester);
  });

  testWidgets('the cart bar shows the item count and the total, and the card shows how many are in the cart', (
    tester,
  ) async {
    await boot(tester);
    expect(find.text('Ver carrinho'), findsNothing);
    await tester.tap(find.text('Café'));
    await tester.pump();
    await tester.tap(find.text('Café'));
    await tester.pump();
    await tester.tap(find.text('Pão de queijo'));
    await tester.pump();
    expect(find.text('3 itens'), findsOneWidget);
    expect(find.text('R\$ 19,50'), findsOneWidget); // 2 x 7,00 + 5,50
    expect(find.text('2'), findsOneWidget); // the badge on the Café card
    await done(tester);
  });

  testWidgets('the product form picks a category (tap again clears it), and + Categoria there adds one', (
    tester,
  ) async {
    await boot(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(),
        home: ProductsPage(db: db),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Novo produto'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nome'), 'Torta');
    await tester.enterText(find.widgetWithText(TextField, 'Preço (R\$)'), '8,00');
    await tester.enterText(find.widgetWithText(TextField, 'Código de barras ou interno'), '9');
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Salgados'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Salgados'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Salgados')); // again: cleared
    await tester.pump();
    expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Salgados')).selected, isFalse);
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Bebidas'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Bebidas'));
    await tester.pump();
    expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Bebidas')).selected, isTrue);
    await tester.ensureVisible(find.widgetWithText(ActionChip, 'Categoria'));
    await tester.tap(find.widgetWithText(ActionChip, 'Categoria'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nome da categoria'), 'Tortas');
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar').last);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ChoiceChip, 'Tortas'), findsOneWidget); // added and selected
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    final p = (await tester.runAsync(() => db.productByCode('9')))!;
    expect(p.category, 'Tortas');
    expect(await tester.runAsync(() => db.shopCategories()), ['Bebidas', 'Salgados', 'Tortas']);
    await done(tester);
  });

  testWidgets('a group shows under the category of its variants', (tester) async {
    final g = (await db.createGroup('Camiseta'));
    final v = await db.addVariant(g.id, 'M', '77', 5000);
    await db.saveProduct(ProductsCompanion(id: Value(v.id), category: const Value('Roupas')));
    await boot(tester);
    await tester.drag(find.widgetWithText(ChoiceChip, 'Todos'), const Offset(-120, 0)); // the chip row scrolls
    await tester.pump();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Roupas'));
    await tester.pump();
    expect(find.text('Camiseta'), findsOneWidget);
    expect(find.text('Café'), findsNothing);
    await done(tester);
  });

  test('a category name is one clean line; the "all" label in any language is refused', () async {
    expect(await db.addShopCategory('  Pães \n  doces\r\n '), 'Pães doces');
    expect(await db.setting('catalog.categories', ''), 'Pães doces'); // one line, never split in two chips
    for (final bad in ['', '   ', 'Todos', 'todos', 'ALL', 'All']) {
      expect(await db.addShopCategory(bad), isNull, reason: bad);
    }
    expect(await db.addShopCategory('Pães   doces'), 'Pães doces'); // the same name again: no duplicate
    expect(await db.setting('catalog.categories', ''), 'Pães doces');
    await db.close();
  });
}
