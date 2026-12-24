import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/payment_page.dart';
import 'package:ibirapay_pdv/shell.dart';
import 'package:ibirapay_pdv/till_page.dart';
import 'package:ibirapay_pdv/ui/theme.dart';

import 'shift_helper.dart';

/// POS mode: the amount keypad of the old TPOS. Sells through the hidden "Venda avulsa" product, which has no stock.
void main() {
  late AppDb db;
  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    await openTestShift(db);
  });

  Future<void> boot(
    WidgetTester tester, {
    String view = 'pos',
    String mode = 'pos',
    Size size = const Size(720, 1280),
    double dpr = 2.25,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = dpr;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(),
        home: TillPage(db: db, view: view, mode: mode),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> done(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  Future<void> keys(WidgetTester tester, String digits) async {
    for (final d in digits.split('')) {
      await tester.tap(find.text(d));
      await tester.pump();
    }
  }

  testWidgets('digits fill from the right in cents; the yellow key erases one, the red X erases all; no 00 key', (
    tester,
  ) async {
    await boot(tester);
    expect(find.text('R\$ 0,00'), findsOneWidget);
    expect(find.text('00'), findsNothing);
    final cobrar = find.widgetWithText(FilledButton, 'Cobrar');
    expect(tester.widget<FilledButton>(cobrar).onPressed, isNull); // nothing to charge yet
    await keys(tester, '125');
    expect(find.text('R\$ 1,25'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Cobrar R\$ 1,25'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pump();
    expect(find.text('R\$ 0,12'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(find.text('R\$ 0,00'), findsOneWidget);
    await done(tester);
  });

  testWidgets('the amount stops at R\$ 99.999,99 and says so', (tester) async {
    await boot(tester);
    await keys(tester, '9999999'); // seven digits: the most the keypad takes
    expect(find.text('R\$ 99.999,99'), findsOneWidget);
    expect(find.text('Valor máximo: R\$ 99.999,99'), findsNothing);
    await keys(tester, '9');
    expect(find.text('R\$ 99.999,99'), findsOneWidget); // the extra digit is refused
    expect(find.text('Valor máximo: R\$ 99.999,99'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pump();
    expect(find.text('Valor máximo: R\$ 99.999,99'), findsNothing);
    await done(tester);
  });

  testWidgets('Cobrar opens the payment for the typed amount; the sale line is the hidden product, no stock moves', (
    tester,
  ) async {
    await boot(tester);
    await tester.tap(find.text('+ Descrição'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Conserto');
    await keys(tester, '1250');
    await tester.tap(find.widgetWithText(FilledButton, 'Cobrar R\$ 12,50'));
    await tester.pumpAndSettle();
    expect(find.text('Total a receber'), findsOneWidget);
    expect(find.text('R\$ 12,50'), findsWidgets);

    await tester.tap(find.text('Dinheiro'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Recebido'));
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);
    final sale = (await tester.runAsync(() => db.select(db.sales).get()))!.single;
    expect((sale.status, sale.totalCents), ('committed', 1250));
    final item = (await tester.runAsync(() => db.saleLines(sale.id)))!.single.$1;
    expect((item.name, item.unitPriceCents, item.totalCents), ('Conserto', 1250, 1250));
    expect(await tester.runAsync(() => db.select(db.stockMoves).get()), isEmpty);
    expect(find.text('Venda #${sale.id} finalizada'), findsOneWidget); // the receipt dialog
    await tester.tap(find.text('Nova venda'));
    await tester.pumpAndSettle();
    expect(find.text('R\$ 0,00'), findsOneWidget); // keypad and description reset for the next sale
    expect(find.text('+ Descrição'), findsOneWidget);
    await done(tester);
  });

  testWidgets('a double tap on Cobrar opens one payment, not two', (tester) async {
    await boot(tester);
    await keys(tester, '500');
    final cobrar = find.widgetWithText(FilledButton, 'Cobrar R\$ 5,00');
    await tester.tap(cobrar);
    await tester.tap(cobrar, warnIfMissed: false); // before the first check finished
    await tester.pumpAndSettle();
    expect(find.byType(PaymentPage, skipOffstage: false), findsOneWidget);
    await done(tester);
  });

  Future<void> press(WidgetTester tester, LogicalKeyboardKey k) async {
    await tester.sendKeyEvent(k);
    await tester.pump();
  }

  testWidgets('the keyboard drives the keypad: digits (top row and numpad), Backspace, Delete and Esc', (tester) async {
    await boot(tester);
    await press(tester, LogicalKeyboardKey.digit1);
    await press(tester, LogicalKeyboardKey.numpad2);
    await press(tester, LogicalKeyboardKey.digit5);
    expect(find.text('R\$ 1,25'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.backspace);
    expect(find.text('R\$ 0,12'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.text('R\$ 0,00'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.numpad9);
    await press(tester, LogicalKeyboardKey.delete);
    expect(find.text('R\$ 0,00'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.keyA); // not a key of the keypad
    expect(find.text('R\$ 0,00'), findsOneWidget);
    await done(tester);
  });

  testWidgets('Enter and NumpadEnter charge when there is an amount, and do nothing at R\$ 0,00', (tester) async {
    await boot(tester);
    await press(tester, LogicalKeyboardKey.enter);
    expect(find.byType(PaymentPage), findsNothing);
    await press(tester, LogicalKeyboardKey.digit5);
    await press(tester, LogicalKeyboardKey.digit0);
    await press(tester, LogicalKeyboardKey.digit0);
    await press(tester, LogicalKeyboardKey.numpadEnter);
    await tester.pumpAndSettle();
    expect(find.byType(PaymentPage), findsOneWidget);
    expect(find.text('R\$ 5,00'), findsWidgets);
    await done(tester);
  });

  testWidgets('wide POS: typing in the description never moves the amount, Enter there does not charge', (
    tester,
  ) async {
    await boot(tester, size: const Size(1280, 800), dpr: 1);
    expect(find.text('Últimas vendas'.toUpperCase()), findsOneWidget); // the side panel
    await press(tester, LogicalKeyboardKey.digit7);
    final cobrar = find.widgetWithText(FilledButton, 'Cobrar R\$ 0,07');
    expect(cobrar, findsOneWidget);
    await tester.tap(find.byType(TextField)); // the description gets focus
    await tester.pump();
    for (final k in [
      LogicalKeyboardKey.digit5,
      LogicalKeyboardKey.numpad3,
      LogicalKeyboardKey.backspace,
      LogicalKeyboardKey.escape,
      LogicalKeyboardKey.enter,
    ]) {
      await press(tester, k);
    }
    await tester.enterText(find.byType(TextField), 'Corte 15');
    await tester.pump();
    expect(cobrar, findsOneWidget); // still R$ 0,07
    expect(find.byType(PaymentPage), findsNothing);
    expect(find.text('Corte 15'), findsOneWidget);
    // focus back on the keypad (a click on a key does not hold focus): the keyboard drives it again
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await press(tester, LogicalKeyboardKey.digit1);
    expect(find.widgetWithText(FilledButton, 'Cobrar R\$ 0,71'), findsOneWidget);
    await done(tester);
  });

  testWidgets('POS mode header: Extrato and Ajustes icons and no caixa at all; Ambos: the Catálogo | POS switch', (
    tester,
  ) async {
    final opened = <String>[];
    final seen = <String>[];
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    Widget app(String mode, String view) => MaterialApp(
      theme: appTheme(),
      home: TillPage(key: ValueKey('$mode$view'), db: db, mode: mode, view: view, onOpen: opened.add, onSub: seen.add),
    );
    await tester.pumpWidget(app('pos', 'pos'));
    await tester.pumpAndSettle();
    // owner 11-13: a POS-only till has no caixa UI - the icons left are the statement and the settings
    expect(find.byTooltip('Caixa'), findsNothing);
    for (final tip in ['Extrato', 'Ajustes']) {
      await tester.tap(find.byTooltip(tip));
    }
    expect(opened, ['extrato', 'ajustes']);
    await tester.pumpWidget(app('ambos', 'catalogo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('POS'));
    expect(seen, ['pos']);
    expect(find.byTooltip('Ajustes'), findsNothing); // in Ambos the pill carries them
    await done(tester);
  });

  test('till.mode is read from the settings and only the three modes are saved', () async {
    await loadTillMode(db);
    expect(tillMode.value, 'catalogo');
    await saveTillMode(db, 'ambos');
    tillMode.value = 'catalogo';
    await loadTillMode(db);
    expect(tillMode.value, 'ambos');
    await db.setSetting('till.mode', 'garbage');
    await loadTillMode(db);
    expect(tillMode.value, 'catalogo'); // an unknown value never leaves the till without a view
    expect(() => saveTillMode(db, 'garbage'), throwsArgumentError);
    await db.close();
  });

  // owner 11-13: a POS-only till has no caixa at all - no opening it, no closing it, no notice about it. The first
  // sale opens a system shift by itself; the owner controls the money from outside, by date, in the statement.
  testWidgets('POS: the first sale opens the system shift; there is no caixa to open', (tester) async {
    await tester.runAsync(() async {
      final s = await db.currentShift();
      await db.closeShift(s!.id, countedCents: 0); // no shift open: what the POS of a shop really looks like
    });
    await boot(tester);
    expect(find.text('Caixa fechado · toque para abrir'), findsNothing); // the header says nothing about caixa

    await press(tester, LogicalKeyboardKey.digit5);
    await press(tester, LogicalKeyboardKey.digit0);
    await press(tester, LogicalKeyboardKey.digit0);
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(PaymentPage), findsOneWidget); // no "Abrir caixa" dialog stood in the way
    expect(tester.takeException(), isNull);

    final shift = await tester.runAsync(db.currentShift);
    expect(shift, isNotNull); // the sale is attributed to the system shift, opened on its own
    expect(await tester.runAsync(() => db.attendantName(shift!)), 'PDV');
    await done(tester);
  });
}
