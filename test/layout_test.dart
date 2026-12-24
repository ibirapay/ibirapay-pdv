import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/ui/theme.dart';
import 'package:ibirapay_pdv/payment_page.dart';
import 'package:ibirapay_pdv/solana.dart' show base58Encode;
import 'package:ibirapay_pdv/shell.dart';
import 'package:ibirapay_pdv/till_page.dart';
import 'package:ibirapay_pdv/ui/widgets.dart' show DeskRail, PillNav;

import 'shift_helper.dart';

/// Layout only: every screen at the MHT-M3 (720x1280 @2.25 = 320x569 dp) and at a desktop size, with the widest
/// content the till shows (long offer button, Retomar, a pending USDT/USDC row with its actions). A RenderFlex
/// overflow is reported as an exception, so takeException() catches it.
void main() {
  const sizes = {'MHT-M3': (Size(720, 1280), 2.25), 'desktop': (Size(1366, 768), 1.0)};
  late AppDb db;
  late Directory tmp;

  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    await openTestShift(db);
    tmp = Directory.systemTemp.createTempSync('pdv_layout');
  });

  Future<void> done(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox()); // unmount: page timers and DB streams stop
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
    tmp.deleteSync(recursive: true);
  }

  Future<void> view(WidgetTester tester, (Size, double) s) async {
    tester.view.physicalSize = s.$1;
    tester.view.devicePixelRatio = s.$2;
    addTearDown(tester.view.reset);
  }

  /// pumpAndSettle never settles while the page is busy (its progress bar runs): pump until [f] shows.
  Future<void> busy(WidgetTester tester, Finder f) async {
    for (var i = 0; i < 50 && f.evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 300)); // dialog transition done
    expect(f, findsOneWidget);
  }

  Widget app(Widget home) => MaterialApp(
    theme: appTheme(), // as main.dart
    home: home,
  );

  Future<void> setting(String key, String value) =>
      db.into(db.settings).insert(SettingsCompanion.insert(key: key, value: value));

  Future<Product> product() => db.saveProduct(
    ProductsCompanion.insert(
      code: '7891000315507',
      name: 'Teste R\$ 5',
      priceCents: 500,
      stockMilli: const Value(9000),
    ),
  );

  /// An open sale holding money (Retomar) with a pending Solana USDC charge that has an exchange deposit offered.
  Future<int> busySale(Product p) async {
    final sale = await db.openSale([CartLine(product: p, qtyMilli: 2000, totalCents: 1000)]);
    await db.addPayment(PaymentsCompanion.insert(saleId: sale, rail: 'cash', amountCents: 200));
    await db.addStablePayment(
      PaymentsCompanion.insert(
        saleId: sale,
        rail: 'stable',
        amountCents: 800,
        status: const Value('pending'),
        ref: const Value('sol:0193f3b4-7c2a-7d1e-9b5f-0a1b2c3d4e5f'),
      ),
      StableChargesCompanion.insert(
        chargeId: '0193f3b4-7c2a-7d1e-9b5f-0a1b2c3d4e5f',
        token: 'USDC',
        tokenContract: base58Encode(List.filled(32, 1)),
        payAddress: base58Encode(List.filled(32, 2)),
        units: '1500000',
        feeUnits: '0',
        totalUnits: '1500000',
        rateE6: 5300000,
        expiresAt: DateTime.now().add(const Duration(minutes: 10)),
        startBlock: 1,
        network: const Value('solana'),
      ),
    );
    await db
        .into(db.solOffers)
        .insert(
          SolOffersCompanion.insert(
            signature: base58Encode(List.filled(64, 3)),
            chargeId: '0193f3b4-7c2a-7d1e-9b5f-0a1b2c3d4e5f',
            units: '1500000',
            minedAt: DateTime.now(),
          ),
        );
    return sale;
  }

  for (final MapEntry(key: name, value: s) in sizes.entries) {
    testWidgets('$name: till (catalogue, cart), the avisos sheet with an offer and Retomar', (tester) async {
      await view(tester, s);
      final p = await tester.runAsync(product);
      await tester.runAsync(() => busySale(p!));
      await tester.pumpWidget(app(TillPage(db: db)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('2 avisos do caixa'), findsOneWidget); // Retomar + the exchange deposit

      await tester.tap(find.text('Ver'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(BottomSheet), s.$1.width < 1000 ? findsOneWidget : findsNothing); // wide: a dialog
      expect(find.text('Retomar'), findsOneWidget);
      expect(find.text('Depósito de corretora a confirmar (1)'), findsOneWidget);
      await tester.tap(find.text('Ver').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Não é desta venda'), findsOneWidget);
      await tester.tap(find.text('Fechar'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Teste R\$ 5')); // the card: one unit into the sale
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (s.$1.width < 1000) {
        expect(find.text('Ver carrinho'), findsOneWidget);
        await tester.tap(find.text('Ver carrinho'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.textContaining('1 × R\$ 5,00'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
      } else {
        expect(find.text('Cobrar (F2)'), findsOneWidget);
        expect(find.text('R\$ 5,00 · R\$ 5,00'), findsOneWidget); // the cart panel row: price · line total
        expect(find.byTooltip('Mais um'), findsOneWidget);
      }
      await done(tester);
    });

    testWidgets('$name: shell tabs (Estoque with the product form, Caixa, Extrato), the PIN before Ajustes, POS', (
      tester,
    ) async {
      await view(tester, s);
      await tester.runAsync(product);
      await tester.pumpWidget(app(AppShell(db: db)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      Future<void> tab(String label) async {
        // the phone's pill shows only the selected label; every destination has a tooltip
        await tester.tap(s.$1.width < 1000 ? find.byTooltip(label) : find.text(label).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: label);
      }

      await tab('Estoque');
      expect(find.text('Teste R\$ 5'), findsOneWidget);
      await tester.tap(find.text('Novo produto'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      await tab('Caixa');
      await tab('Extrato');
      await tab('Ajustes'); // no PIN set on this till: the owner is told, the tab does not open
      expect(find.text('Este caixa não tem PIN'), findsOneWidget);
      await tester.tap(find.text('Fechar'));
      await tester.pumpAndSettle();
      await tab('Venda');

      tillMode.value = 'pos';
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Valor da venda'), findsOneWidget);
      expect(find.byType(PillNav), findsNothing);
      tillMode.value = 'ambos';
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Catálogo'), findsOneWidget);
      tillMode.value = 'catalogo';
      await done(tester);
    });

    testWidgets('$name: payment page (resumed sale with a pending USDT/USDC row), coin and network pickers', (
      tester,
    ) async {
      await view(tester, s);
      final key = File('${tmp.path}/relay.key')..writeAsStringSync('pdvk_layouttest');
      await tester.runAsync(() async {
        await setting('relay.url', 'https://relay.invalid:443');
        await setting('relay.key_file', key.path);
        await setting('stable.sol_shop_address', base58Encode(List.filled(32, 7))); // no Polygon shop: 'off' text
      });
      final p = await tester.runAsync(product);
      final sale = await tester.runAsync(() => busySale(p!));
      await tester.pumpWidget(app(PaymentPage(db: db, total: 1000, saleId: sale)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Encerrar cobrança'), findsOneWidget);
      expect(find.byTooltip('Depósito de corretora a confirmar'), findsOneWidget);

      // a fresh sale: nothing pending, every rail button enabled
      await tester.pumpWidget(
        app(
          PaymentPage(
            key: const ValueKey('new sale'), // a new State, not the resumed sale's
            db: db,
            total: 500,
            lines: [CartLine(product: p!, qtyMilli: 1000, totalCents: 500)],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Stablecoin'));
      await tester.tap(find.text('Stablecoin'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Escolher USDT ou USDC'));
      await busy(tester, find.text('Pagar R\$ 5,00 com')); // sale + settings reads, then the picker
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('USDC'));
      await busy(tester, find.text('USDC · em qual rede?'));
      expect(tester.takeException(), isNull);
      expect(find.text('sem endereço da loja'), findsOneWidget);

      await tester.tapAt(const Offset(2, 2)); // dismiss: no network, no charge
      await busy(tester, find.text('Voltar ao carrinho'));
      expect(tester.takeException(), isNull);
      await done(tester);
    });
  }

  // the wide POS (side panel with the last sales) and the rail, also at the narrowest wide size and at 1280x800
  for (final size in const [Size(1280, 800), Size(900, 600)]) {
    testWidgets('${size.width.toInt()}x${size.height.toInt()}: wide POS with last sales, rail and cart panel', (
      tester,
    ) async {
      await view(tester, (size, 1.0));
      final p = await tester.runAsync(product);
      await tester.runAsync(() async {
        final id = await db.openSale([CartLine(product: p!, qtyMilli: 1000, totalCents: 500)]);
        await db.addPayment(PaymentsCompanion.insert(saleId: id, rail: 'cash', amountCents: 500));
        await db.commitSale(id);
      });
      await tester.pumpWidget(app(AppShell(db: db)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(DeskRail), findsOneWidget);
      await tester.tap(find.text('Teste R\$ 5')); // two lines in the cart panel
      await tester.tap(find.text('Teste R\$ 5'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('R\$ 5,00 · R\$ 10,00'), findsOneWidget);

      tillMode.value = 'pos';
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(DeskRail), findsNothing); // POS has no tabs
      expect(find.text('Últimas vendas'.toUpperCase()), findsOneWidget);
      expect(find.textContaining('#1 · Dinheiro'), findsOneWidget); // the sale closed above
      expect(find.textContaining('Também vale o teclado numérico:'), findsOneWidget);
      expect(find.text('Enter'), findsOneWidget);
      await tester.tap(find.text('9'));
      await tester.pump();
      expect(find.widgetWithText(FilledButton, 'Cobrar R\$ 0,09'), findsOneWidget);
      tillMode.value = 'catalogo';
      await done(tester);
    });
  }
}
