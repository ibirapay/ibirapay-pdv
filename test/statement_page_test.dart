import 'package:drift/drift.dart' hide isNull, isNotNull;

import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/mail_outbox.dart';
import 'package:ibirapay_pdv/statement_page.dart';

import 'shift_helper.dart';

void main() {
  for (final MapEntry(key: name, value: s) in {
    'MHT-M3': (const Size(720, 1280), 2.25),
    'desktop': (const Size(1366, 768), 1.0),
  }.entries) {
    testWidgets('$name: the extrato shows the day and switches period without overflow', (tester) async {
      tester.view.physicalSize = s.$1;
      tester.view.devicePixelRatio = s.$2;
      addTearDown(tester.view.reset);
      final db = AppDb(NativeDatabase.memory());
      await tester.runAsync(() async {
        await openTestShift(db);
        final p = await db.saveProduct(
          ProductsCompanion.insert(code: '1', name: 'Café', priceCents: 500, costCents: const Value(200)),
        );
        final id = await db.openSale([CartLine(product: p, qtyMilli: 2000, totalCents: 1000)]);
        await db.addPayment(PaymentsCompanion.insert(saleId: id, rail: 'pix', amountCents: 1000));
        await db.commitSale(id);
      });
      await tester.pumpWidget(MaterialApp(home: StatementPage(db: db)));
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
      expect(find.text('Faturamento líquido'), findsOneWidget);
      expect(find.text('R\$ 10,00'), findsWidgets); // net revenue, and what Pix received
      expect(find.text('Lucro'), findsOneWidget);
      expect(find.text('Pix'), findsOneWidget); // received by method

      // the extrato can be queued for the owner's e-mail
      await tester.tap(find.byTooltip('Enviar por e-mail'));
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump(const Duration(milliseconds: 50));
      }
      final queued = (await tester.runAsync(() => db.pendingReports()))!;
      expect(queued.single.title, 'Extrato · Hoje');
      expect(queued.single.body, contains('EXTRATO'));
      expect(queued.single.csvName, 'vendas.csv');
      expect(find.text('Extrato na fila para o seu e-mail'), findsOneWidget);
      // the same period queues once per hour: a pile of manual extratos cannot crowd out the shift closings
      await tester.tap(find.byTooltip('Enviar por e-mail'));
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Este extrato já foi enviado ou está na fila nesta hora'), findsOneWidget);
      expect((await tester.runAsync(() => db.pendingReports()))!.where((r) => r.title == 'Extrato · Hoje').length, 1);

      await tester.tap(find.text('Ontem'));
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump(const Duration(milliseconds: 50));
      }
      // the e-mailed period is the one on screen, and a sale opened yesterday but committed today is not "Ontem"
      await tester.runAsync(() async {
        final y = DateTime.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch ~/ 1000;
        await db.customStatement('UPDATE sales SET created_at = ?', [y]);
      });
      await tester.tap(find.byTooltip('Enviar por e-mail'));
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump(const Duration(milliseconds: 50));
      }
      final all = (await tester.runAsync(() => db.pendingReports()))!;
      final ontem = all.firstWhere((r) => r.title == 'Extrato · Ontem');
      expect(utf8.decode(ontem.csv!.sublist(3)).trim().split('\r\n').length, 1); // header only
      expect(find.text('Faturamento líquido'), findsOneWidget);
      expect(find.text('Pix'), findsNothing); // nothing received yesterday
      expect(find.text('Caixa atual'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(db.close);
    });
  }
}
