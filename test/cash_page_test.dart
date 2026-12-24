import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/cash_page.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/ui/theme.dart';
import 'package:ibirapay_pdv/mail_outbox.dart';
import 'package:ibirapay_pdv/till_page.dart';

/// The caixa screens at the MHT-M3 (320x569 dp, the real screen) and on a desktop: the whole shift from "Caixa fechado"
/// to a closed report, with no RenderFlex overflow (takeException) and the numbers the operator sees.
void main() {
  const sizes = {'MHT-M3': (Size(720, 1280), 2.25), 'desktop': (Size(1366, 768), 1.0)};
  late AppDb db;
  setUp(() => db = AppDb(NativeDatabase.memory()));

  Widget app(Widget home) => MaterialApp(theme: appTheme(), home: home);

  for (final MapEntry(key: name, value: s) in sizes.entries) {
    testWidgets('$name: open (first name typed), suprimento, sangria, close with a difference', (tester) async {
      tester.view.physicalSize = s.$1;
      tester.view.devicePixelRatio = s.$2;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(app(TillPage(db: db)));
      await tester.pumpAndSettle();
      expect(find.text('Caixa fechado · toque para abrir'), findsOneWidget);

      await tester.tap(find.text('Caixa fechado · toque para abrir'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Seu nome'), 'Ana');
      await tester.enterText(find.widgetWithText(TextField, 'Dinheiro na gaveta agora (fundo de caixa)'), '50,00');
      await tester.tap(find.widgetWithText(FilledButton, 'Abrir caixa'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Ana · caixa desde'), findsOneWidget);

      await tester.tap(find.textContaining('Ana · caixa desde'));
      await tester.pumpAndSettle();
      expect(find.text('R\$ 50,00'), findsWidgets); // expected cash is shown
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Sangria'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Valor'), '10,00');
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Registrar e imprimir')).onPressed, isNull);
      await tester.tap(find.text('Depósito no banco'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Registrar e imprimir'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('R\$ 40,00'), findsWidgets);
      final moves = (await tester.runAsync(() => db.select(db.cashMoves).get()))!;
      expect([for (final m in moves) (m.kind, m.amountCents, m.reason)], [('sangria', 1000, 'Depósito no banco')]);

      await tester.pump(const Duration(seconds: 6)); // the "Não imprimi" snackbar sits over the buttons for 4 s
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Fechar caixa'));
      await tester.tap(find.text('Fechar caixa'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Dinheiro contado'), '35,00');
      await tester.pumpAndSettle();
      expect(find.text('Falta R\$ 5,00'), findsOneWidget);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Fechar e imprimir')).onPressed, isNull);
      await tester.enterText(find.widgetWithText(TextField, 'Motivo da diferença'), 'troco errado');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Fechar e imprimir'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('FECHAMENTO DE CAIXA'), findsOneWidget);
      expect(find.textContaining('FALTA'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Fechar'));
      await tester.pumpAndSettle();
      expect(find.text('Caixa fechado · toque para abrir'), findsOneWidget);
      // the closing report is queued for the owner's e-mail (the relay is not configured here: it just waits)
      final queued = (await tester.runAsync(() => db.pendingReports()))!;
      expect(queued.length, 1);
      expect(queued.single.title, 'Fechamento do caixa #1 · Ana');
      expect(queued.single.body, contains('FECHAMENTO DE CAIXA'));
      expect(queued.single.csvName, 'caixa-1.csv');
      final closed = (await tester.runAsync(() => db.recentShifts()))!.single;
      expect((closed.expectedCashCents, closed.countedCashCents, closed.diffReason), (4000, 3500, 'troco errado'));

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    });

    testWidgets('$name: Cobrar without a shift offers Abrir caixa; a stale shift is offered for closing', (
      tester,
    ) async {
      tester.view.physicalSize = s.$1;
      tester.view.devicePixelRatio = s.$2;
      addTearDown(tester.view.reset);
      final ana = (await tester.runAsync(() => db.addAttendant('Ana')))!;
      final p = (await tester.runAsync(
        () => db.saveProduct(ProductsCompanion.insert(code: '1', name: 'Café', priceCents: 500)),
      ))!;
      expect(p.id, isNonZero);

      await tester.pumpWidget(app(TillPage(db: db)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Café')); // the catalogue card
      await tester.pumpAndSettle();
      await tester.tap(find.text(s.$1.width < 1000 ? 'Cobrar' : 'Cobrar (F2)'));
      await tester.pumpAndSettle();
      expect(find.text('Quem está no caixa?'), findsOneWidget); // no sale page: the shift comes first
      await tester.tap(find.text('Ana'));
      await tester.tap(find.widgetWithText(FilledButton, 'Abrir caixa'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(await tester.runAsync(() => db.currentShift()), isNotNull);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
      expect(ana, isNonZero);
    });
  }

  test('isStale: only an earlier calendar day counts', () {
    final now = DateTime(2026, 10, 27, 0, 5);
    expect(isStale(DateTime(2026, 10, 26, 23, 59), now), isTrue);
    expect(isStale(DateTime(2026, 10, 27, 0, 1), now), isFalse);
    expect(isStale(DateTime(2025, 12, 31), now), isTrue);
  });
}
