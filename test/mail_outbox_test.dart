import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/gen/pdv.pbgrpc.dart';
import 'package:ibirapay_pdv/mail_outbox.dart';

void main() {
  mailSectionTests();
  late AppDb db;
  setUp(() => db = AppDb(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> queue(String title, {String body = 'corpo'}) => db.enqueueReport(kind: 'shift', title: title, body: body);

  Future<MailOutboxData> row(int id) => (db.select(db.mailOutbox)..where((m) => m.id.equals(id))).getSingle();

  group('queueing', () {
    test('every report gets its own relay-valid id', () async {
      final ids = <String>{};
      for (var i = 0; i < 20; i++) {
        ids.add((await row(await queue('T$i'))).outboxId);
      }
      expect(ids.length, 20);
      expect(ids.every((i) => RegExp(r'^[A-Za-z0-9._-]{8,64}$').hasMatch(i)), isTrue);
    });

    test('title, body and CSV are cut to what the relay accepts, never sent over its caps', () async {
      final long = await row(await queue('x' * 200 + '\n\tfim', body: 'é' * 15000)); // 30000 bytes
      expect(long.title.runes.length, lessThanOrEqualTo(80));
      expect(long.title.contains(RegExp(r'[\r\n\t]')), isFalse);
      expect(utf8.encode(long.body).length, lessThanOrEqualTo(maxBodyBytes));
      expect(long.body, contains('texto cortado'));
      expect((await row(await queue('   '))).title, 'Relatório');

      final big = Uint8List(maxCsvBytes + 1);
      final withBig = await row(await db.enqueueReport(kind: 'x', title: 't', body: 'b', csvName: 'a.csv', csv: big));
      expect(withBig.csv, isNull); // dropped, the report still goes
      expect(withBig.csvName, isNull);
      final noName = await row(await db.enqueueReport(kind: 'x', title: 't', body: 'b', csv: Uint8List.fromList([1])));
      expect(noName.csv, isNull);
      final ok = await row(
        await db.enqueueReport(kind: 'x', title: 't', body: 'b', csvName: 'a.csv', csv: Uint8List.fromList([1, 2])),
      );
      expect(ok.csvName, 'a.csv');
      expect(ok.csv, [1, 2]);
    });
  });

  group('flushing', () {
    SendReportResponse answer([List<String> to = const ['d***@loja.example']]) =>
        SendReportResponse(resendId: 're-1', sentTo: to);

    test('sends oldest first with the stored fields and marks them sent with the masked recipients', () async {
      final a = await db.enqueueReport(
        kind: 'shift',
        title: 'A',
        body: 'corpo A',
        csvName: 'a.csv',
        csv: Uint8List.fromList([7]),
      );
      await queue('B');
      final seen = <SendReportRequest>[];
      final r = await db.flushOutbox((req) async {
        seen.add(req);
        return answer();
      }, now: DateTime(2026, 10, 28, 9));
      expect((r.sent, r.pending, r.error), (2, 0, null));
      expect([for (final s in seen) s.title], ['A', 'B']);
      expect(seen[0].outboxId, (await row(a)).outboxId);
      expect((seen[0].body, seen[0].csvName), ('corpo A', 'a.csv'));
      expect(seen[0].csv, [7]);
      final done = await row(a);
      expect(
        (done.state, done.sentTo, done.attempts, done.sentAt),
        ('sent', 'd***@loja.example', 1, DateTime(2026, 10, 28, 9)),
      );
      var calls = 0;
      await db.flushOutbox((_) async {
        calls++;
        return answer();
      });
      expect(calls, 0); // a sent report is never sent again
    });

    test(
      'a network or server failure keeps the report, records why, stops, and the retry reuses the same id',
      () async {
        final a = await queue('A');
        await queue('B');
        var calls = 0;
        final r = await db.flushOutbox((_) async {
          calls++;
          throw GrpcError.unavailable('down');
        });
        expect(calls, 1); // B was not even tried: it would meet the same wall
        expect((r.sent, r.pending), (0, 2));
        expect(r.error, contains('indisponível'));
        final first = await row(a);
        expect((first.state, first.attempts), ('pending', 1));
        expect(first.lastError, contains('down'));
        final ids = <String>[];
        await db.flushOutbox((req) async {
          ids.add(req.outboxId);
          return answer();
        });
        expect(ids.first, first.outboxId);
        expect((await row(a)).state, 'sent');
      },
    );

    test('no address bound, the daily cap and a refused key are pending with a message the owner can act on', () async {
      await queue('A');
      for (final (error, text) in [
        (GrpcError.failedPrecondition('x'), 'nenhum e-mail'),
        (GrpcError.resourceExhausted('x'), 'limite diário'),
        (GrpcError.unauthenticated('x'), 'chave do relay'),
      ]) {
        final r = await db.flushOutbox((_) async => throw error);
        expect(r.error, contains(text));
        expect((await db.pendingReports()).length, 1);
      }
    });

    test('a report the relay refuses as invalid is dead and does not block the next one', () async {
      final a = await queue('A');
      await queue('B');
      final sent = <String>[];
      final r = await db.flushOutbox((req) async {
        if (req.title == 'A') throw GrpcError.invalidArgument('body is empty');
        sent.add(req.title);
        return answer();
      });
      expect(sent, ['B']);
      expect((r.sent, r.pending, r.error), (1, 0, null));
      final dead = await row(a);
      expect(dead.state, 'dead');
      expect(dead.lastError, contains('body is empty'));
      expect(await db.pendingReports(), isEmpty);
    });

    test('any other exception (no connection) is pending with a plain message', () async {
      final a = await queue('A');
      final r = await db.flushOutbox((_) async => throw const FormatException('boom'));
      expect(r.error, 'sem conexão com o servidor');
      expect((await row(a)).state, 'pending');
    });
  });

  group('shift reports', () {
    Future<int> closedShift(String name, {int counted = 0}) async {
      final a = await db.addAttendant(name);
      final id = await db.openShift(a, 0);
      await db.closeShift(id, countedCents: counted);
      return id;
    }

    test('a closed shift is queued once under a deterministic id, however many times it is asked', () async {
      final id = await closedShift('Ana');
      expect(await enqueueShiftReport(db, id), isTrue);
      expect(await enqueueShiftReport(db, id), isFalse); // already there: nothing new
      final rows = await db.select(db.mailOutbox).get();
      expect(rows.length, 1);
      expect(rows.single.outboxId, startsWith('shift-$id-'));
      expect(rows.single.title, 'Fechamento do caixa #$id · Ana');
      expect(rows.single.body, contains('FECHAMENTO DE CAIXA'));
      expect(rows.single.csvName, 'caixa-$id.csv');
    });

    test('at start the shifts closed in the last 14 days that never got their report are queued, once', () async {
      final recent = await closedShift('Ana');
      final lost = await closedShift('Beto'); // the app died between closing and queueing
      await enqueueShiftReport(db, recent);
      expect(await reconcileShiftReports(db), 1);
      expect(await reconcileShiftReports(db), 0);
      expect({for (final r in await db.select(db.mailOutbox).get()) r.outboxId.split('-')[1]}, {'$recent', '$lost'});
      // an old closing is history, not news
      final old = await closedShift('Caio');
      await db.customStatement('UPDATE cash_sessions SET closed_at = ? WHERE id = ?', [
        DateTime.now().subtract(const Duration(days: 30)).millisecondsSinceEpoch ~/ 1000,
        old,
      ]);
      expect(await reconcileShiftReports(db), 0);
      expect((await db.select(db.mailOutbox).get()).any((r) => r.outboxId.startsWith('shift-$old-')), isFalse);
    });

    test('MailPump.start repairs a lost close before it sends', () async {
      final id = await closedShift('Ana'); // closed, never queued
      MailPump.opener = (_) async => null;
      addTearDown(() => MailPump.opener = openMailSender);
      final pump = MailPump.of(db)..start(every: const Duration(hours: 1));
      addTearDown(pump.stop);
      for (var i = 0; i < 50 && (await db.select(db.mailOutbox).get()).isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect([for (final r in await db.select(db.mailOutbox).get()) r.outboxId.split('-')[1]], ['$id']);
    });

    test(
      'after a restore a NEW shift that reuses an old id gets its own report id, not the relay\'s "already sent"',
      () async {
        final id = await closedShift('Ana');
        await enqueueShiftReport(db, id);
        // the restored database hands out the same shift id again, opened at another instant
        await db.customStatement('DELETE FROM mail_outbox');
        await db.customStatement('UPDATE cash_sessions SET opened_at = opened_at - 86400 WHERE id = ?', [id]);
        await enqueueShiftReport(db, id);
        final first = (await db.select(db.mailOutbox).get()).single.outboxId;
        await db.customStatement('UPDATE cash_sessions SET opened_at = opened_at - 86400 WHERE id = ?', [id]);
        await enqueueShiftReport(db, id);
        final ids = [for (final r in await db.select(db.mailOutbox).get()) r.outboxId];
        expect(ids.length, 2);
        expect(ids.toSet().length, 2);
        expect(ids, contains(first));
      },
    );

    test('shift closings go out before manual extratos, whatever the order they were queued in', () async {
      await db.enqueueReport(kind: 'extrato', title: 'E1', body: 'e', outboxId: 'extrato-hoje-2026102809');
      await db.enqueueReport(kind: 'extrato', title: 'E2', body: 'e', outboxId: 'extrato-ontem-2026102809');
      final id = await closedShift('Ana');
      await enqueueShiftReport(db, id);
      expect([for (final r in await db.pendingReports()) r.kind], ['shift', 'extrato', 'extrato']);
      // the relay's daily cap lets one through: it must be the closing
      final sent = <String>[];
      await db.flushOutbox((req) async {
        if (sent.isNotEmpty) throw GrpcError.resourceExhausted('cap');
        sent.add(req.title);
        return SendReportResponse(resendId: 'r', sentTo: ['d***@x.co']);
      });
      expect(sent.single, startsWith('Fechamento do caixa'));
    });

    test('an open shift has no report yet', () async {
      final a = await db.addAttendant('Ana');
      await db.openShift(a, 0);
      expect(await reconcileShiftReports(db), 0);
    });
  });

  group('relay identity and manual limit', () {
    SendReportResponse ok() => SendReportResponse(resendId: 'r', sentTo: ['d***@x.co']);

    test('a report is only sent under the relay key that queued it; one queued before any relay is adopted', () async {
      final mine = await db.enqueueReport(kind: 'shift', title: 'mine', body: 'b', relayId: 'AAAA');
      final foreign = await db.enqueueReport(kind: 'shift', title: 'foreign', body: 'b', relayId: 'BBBB');
      final early = await db.enqueueReport(kind: 'shift', title: 'early', body: 'b');
      final sent = <String>[];
      final r = await db.flushOutbox((req) async {
        sent.add(req.title);
        return ok();
      }, identity: 'AAAA');
      expect(sent, ['mine', 'early']);
      expect((r.sent, r.pending), (2, 0));
      final f = await row(foreign);
      expect(f.state, 'dead');
      expect(f.lastError, contains('another relay key'));
      expect((await row(early)).relayId, 'AAAA'); // adopted
      expect((await row(mine)).state, 'sent');
    });

    test('without an identity (relay not readable) nothing is checked or adopted', () async {
      final id = await db.enqueueReport(kind: 'shift', title: 't', body: 'b', relayId: 'BBBB');
      await db.flushOutbox((_) async => ok());
      expect((await row(id)).state, 'sent');
    });

    test('at most 6 manual extratos per day; closings are never limited', () async {
      for (var i = 0; i < maxManualExtratosPerDay; i++) {
        expect(
          await db.enqueueReport(kind: 'extrato', title: 'E$i', body: 'b', outboxId: 'extrato-x-$i'),
          greaterThan(0),
        );
      }
      expect(await db.enqueueReport(kind: 'extrato', title: 'E7', body: 'b', outboxId: 'extrato-x-7'), reportLimit);
      expect(await db.enqueueReport(kind: 'extrato', title: 'E0', body: 'b', outboxId: 'extrato-x-0'), reportDuplicate);
      expect(await db.enqueueReport(kind: 'shift', title: 'S', body: 'b', outboxId: 'shift-1-1'), greaterThan(0));
      // a day later they fit again
      await db.customStatement('UPDATE mail_outbox SET created_at = created_at - 90000');
      expect(await db.enqueueReport(kind: 'extrato', title: 'E8', body: 'b', outboxId: 'extrato-x-8'), greaterThan(0));
    });
  });

  group('pump', () {
    tearDown(() => MailPump.opener = openMailSender);

    test('without a relay configured the reports wait and the screen says so', () async {
      await queue('A');
      MailPump.opener = (_) async => null;
      final r = await MailPump.of(db).kick();
      expect((r?.sent, r?.pending), (0, 1));
      expect(r?.error, contains('relay não configurado'));
    });

    test('kick sends through the opened sender, closes it, and never runs two flushes at once', () async {
      await queue('A');
      var closed = 0, opened = 0;
      final gate = Completer<void>();
      MailPump.opener = (_) async {
        opened++;
        return (
          send: (SendReportRequest r) async {
            await gate.future;
            return SendReportResponse(resendId: 're-1', sentTo: ['d***@x.co']);
          },
          close: () async => closed++,
          identity: null,
        );
      };
      final pump = MailPump.of(db);
      final first = pump.kick();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await pump.kick(); // while the first is waiting on the network
      expect(opened, 1);
      gate.complete();
      final r = await first;
      expect((r?.sent, r?.pending, closed), (1, 0, 1));
    });

    test('an empty outbox does not even open a connection', () async {
      var opened = 0;
      MailPump.opener = (_) async {
        opened++;
        return null;
      };
      final r = await MailPump.of(db).kick();
      expect((r?.sent, r?.pending, opened), (0, 0, 0));
    });
  });

  test('shiftCsv carries only the payments that arrived in that shift, with a BOM and no references', () async {
    final ana = await db.addAttendant('Ana');
    final s1 = await db.openShift(ana, 0);
    final p = await db.saveProduct(
      ProductsCompanion.insert(code: '1', name: 'Café', priceCents: 500, stockMilli: const Value(9000)),
    );
    Future<void> sell(String ref) async {
      final id = await db.openSale([CartLine(product: p, qtyMilli: 1000, totalCents: 500)]);
      await db.addPayment(PaymentsCompanion.insert(saleId: id, rail: 'pix', amountCents: 500, ref: Value(ref)));
      await db.commitSale(id);
    }

    await sell('E2E-SEGREDO-1');
    await db.closeShift(s1, countedCents: 0);
    final s2 = await db.openShift(ana, 0);
    await sell('E2E-SEGREDO-2');
    final bytes = await shiftCsv(db, s1);
    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    final text = utf8.decode(bytes.sublist(3));
    final lines = text.trim().split('\r\n');
    expect(lines.first, 'pagamento;venda;forma;situacao;valor;troco;recebido_em');
    expect(lines.length, 2);
    expect(lines[1], contains(';pix;settled;5,00;0,00;'));
    expect(text.contains('SEGREDO'), isFalse);
    expect((utf8.decode((await shiftCsv(db, s2)).sublist(3))).trim().split('\r\n').length, 2);
  });
}

/// Settings > Relatórios por e-mail at the MHT-M3.
void mailSectionTests() {
  testWidgets('MailSection: what is waiting, the reason, the last masked recipient, and Enviar agora', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    final db = AppDb(NativeDatabase.memory());
    addTearDown(() => MailPump.opener = openMailSender);
    await tester.runAsync(() async {
      await db.enqueueReport(kind: 'shift', title: 'A', body: 'a');
      final done = await db.enqueueReport(kind: 'shift', title: 'B', body: 'b');
      await (db.update(db.mailOutbox)..where((m) => m.id.equals(done))).write(
        MailOutboxCompanion(
          state: const Value('sent'),
          sentAt: Value(DateTime(2026, 10, 28, 9, 30)),
          sentTo: const Value('d***@loja.example'),
        ),
      );
      await db.enqueueReport(kind: 'shift', title: 'C', body: 'c');
      await (db.update(db.mailOutbox)..where((m) => m.id.equals(3))).write(
        const MailOutboxCompanion(
          state: Value('pending'),
          lastError: Value('FAILED_PRECONDITION: no e-mail address is bound'),
        ),
      );
    });
    MailPump.opener = (_) async => (
      send: (SendReportRequest r) async => throw GrpcError.failedPrecondition('x'),
      close: () async {},
      identity: null,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: MailSection(db: db)),
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);
    expect(find.textContaining('E-mail pendente: 2 relatório(s)'), findsOneWidget);
    expect(find.textContaining('d***@loja.example'), findsOneWidget);
    expect(find.textContaining('Motivo: FAILED_PRECONDITION'), findsOneWidget);
    await tester.tap(find.text('Enviar agora'));
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.textContaining('nenhum e-mail está vinculado'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });
}
