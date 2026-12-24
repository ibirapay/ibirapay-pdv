import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/cash.dart';
import 'package:ibirapay_pdv/db.dart';

void main() {
  late AppDb db;
  late int ana, beto;
  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    ana = await db.addAttendant('Ana');
    beto = await db.addAttendant('Beto');
  });
  tearDown(() => db.close());

  Future<CartLine> line(int price, {String code = '1'}) async {
    final p =
        await db.productByCode(code) ??
        await db.saveProduct(
          ProductsCompanion.insert(code: code, name: 'P$code', priceCents: price, stockMilli: const Value(100000)),
        );
    return CartLine(product: p, qtyMilli: 1000, totalCents: price);
  }

  PaymentsCompanion pay(int sale, String rail, int amount, {int change = 0, String status = 'settled'}) =>
      PaymentsCompanion.insert(
        saleId: sale,
        rail: rail,
        amountCents: amount,
        changeCents: Value(change),
        status: Value(status),
      );

  /// A committed cash sale of [price] paid with [given].
  Future<int> cashSale(int price, int given) async {
    final id = await db.openSale([await line(price)]);
    await db.addPayment(pay(id, 'cash', given, change: given - price));
    await db.commitSale(id);
    return id;
  }

  group('gate', () {
    test('no shift, no sale and no cash', () async {
      await expectLater(db.openSale([await line(500)]), throwsA(isA<NoShift>()));
      await db.openShift(ana, 0);
      final id = await db.openSale([await line(500)]);
      final shift = (await db.currentShift())!.id;
      await db.closeShift(shift, countedCents: 0); // abandons the empty sale
      expect((await db.sale(id)).status, 'canceled');
      await expectLater(db.openSale([await line(500)]), throwsA(isA<NoShift>()));
    });

    test('a cash payment needs an open shift even for a sale parked from an earlier one', () async {
      final s1 = await db.openShift(ana, 0);
      final id = await db.openSale([await line(1000)]);
      await db.addPayment(pay(id, 'ln', 500, status: 'pending'));
      await db.closeShift(s1, countedCents: 0);
      await expectLater(db.addPayment(pay(id, 'cash', 500)), throwsA(isA<NoShift>()));
    });

    test('only one open shift, and the database itself refuses a second', () async {
      await db.openShift(ana, 0);
      await expectLater(db.openShift(beto, 0), throwsStateError);
      await expectLater(
        db.into(db.cashSessions).insert(CashSessionsCompanion.insert(attendantId: beto, floatCents: 0)),
        throwsA(anything),
      );
    });

    test('inactive or unknown attendant cannot open; names are unique ignoring case', () async {
      await db.setAttendantActive(beto, false);
      await expectLater(db.openShift(beto, 0), throwsStateError);
      await expectLater(db.openShift(999, 0), throwsStateError);
      await expectLater(db.addAttendant(' ana '), throwsArgumentError);
      await expectLater(db.addAttendant('   '), throwsArgumentError);
      await expectLater(db.openShift(ana, -1), throwsArgumentError);
    });

    test('cash_moves rejects a bad kind, amount or reason at the SQL level', () async {
      final s = await db.openShift(ana, 0);
      Future<void> raw(String kind, int cents, String reason) => db.customStatement(
        'INSERT INTO cash_moves (session_id, kind, amount_cents, reason) VALUES (?, ?, ?, ?)',
        [s, kind, cents, reason],
      );
      await raw('sangria', 100, 'ok');
      await expectLater(raw('oops', 100, 'ok'), throwsA(anything));
      await raw('refund', 100, 'ok'); // a cash refund is a move too
      await expectLater(raw('sangria', 0, 'ok'), throwsA(anything));
      await expectLater(raw('sangria', -5, 'ok'), throwsA(anything));
      await expectLater(raw('sangria', 5, ''), throwsA(anything));
    });
  });

  group('expected cash', () {
    test(
      'float + cash applied (minus change) + suprimento - sangria; other rails and non-settled never count',
      () async {
        final s = await db.openShift(ana, 5000);
        await cashSale(2840, 5000); // 28,40 paid with 50,00: 28,40 stays in the drawer
        final pix = await db.openSale([await line(1500, code: '2')]);
        await db.addPayment(pay(pix, 'pix', 1500));
        await db.commitSale(pix);
        final ln = await db.openSale([await line(700, code: '3')]);
        await db.addPayment(pay(ln, 'ln', 700, status: 'pending')); // pending: not money
        await db.addCashMove('suprimento', 1000, 'reforço de troco');
        await db.addCashMove('sangria', 2000, 'depósito');
        final sum = await db.shiftSummary(s);
        expect(sum.cashSalesCents, 2840);
        expect(sum.rails, {'cash': 2840, 'pix': 1500});
        expect(sum.expectedCents, 5000 + 2840 + 1000 - 2000);
        expect(sum.sales, 2);
        expect([for (final p in sum.parked) (p.saleId, p.settledCents, p.pendingCents)], [(ln, 0, 700)]);
      },
    );

    test('a late payment and an expired one are not money of the shift; the late one is flagged', () async {
      final s = await db.openShift(ana, 0);
      final id = await db.openSale([await line(1000)]);
      final exp = await db.addPayment(pay(id, 'ln', 1000, status: 'pending'));
      await db.expirePayment(exp);
      await db.addPayment(pay(id, 'cash', 1000)); // sale finished with cash
      await db.commitSale(id);
      // the expired invoice is paid after all: the sale is closed, so it becomes late
      expect(await db.settlePayment(exp, extId: 'h1'), SettleResult.late);
      final sum = await db.shiftSummary(s);
      expect(sum.rails, {'cash': 1000});
      expect(sum.late, 1);
      expect(sum.expectedCents, 1000);
    });

    test('moves validate their input and need the open shift', () async {
      await expectLater(db.addCashMove('sangria', 100, 'x'), throwsA(isA<NoShift>()));
      await db.openShift(ana, 0);
      await expectLater(db.addCashMove('sangria', 0, 'x'), throwsArgumentError);
      await expectLater(db.addCashMove('sangria', 100, '  '), throwsArgumentError);
      await expectLater(db.addCashMove('refund', 100, 'x'), throwsArgumentError);
      final m = await db.addCashMove('sangria', 100, ' banco ');
      expect(m.reason, 'banco');
    });
  });

  group('closing', () {
    test('a difference needs a reason; the report freezes expected, counted and the snapshot', () async {
      final s = await db.openShift(ana, 1000);
      await cashSale(500, 500);
      await expectLater(db.closeShift(s, countedCents: 1400), throwsArgumentError); // expected 1500
      await expectLater(db.closeShift(s, countedCents: 1400, diffReason: '   '), throwsArgumentError);
      expect((await db.currentShift())!.id, s); // refused: still open
      final closed = await db.closeShift(s, countedCents: 1400, diffReason: 'troco errado');
      expect((closed.expectedCents, closed.countedCents, closed.diffCents), (1500, 1400, -100));
      expect((await db.shiftSummary(s)).countedCents, 1400); // a closed shift reads back what was counted
      final row = (await db.recentShifts()).single;
      expect((row.expectedCashCents, row.countedCashCents, row.diffReason), (1500, 1400, 'troco errado'));
      final back = ShiftSummary.fromJson(row.snapshot!);
      expect((back.expectedCents, back.diffCents, back.attendant, back.sales), (1500, -100, 'Ana', 1));
      expect(await db.currentShift(), isNull);
    });

    test('an exact count closes without a reason and stores none', () async {
      final s = await db.openShift(ana, 1000);
      final closed = await db.closeShift(s, countedCents: 1000, diffReason: 'ignored');
      expect(closed.diffCents, 0);
      expect(closed.diffReason, isNull);
      expect((await db.recentShifts()).single.diffReason, isNull);
    });

    test(
      'closing is never blocked by a pending rail: the sale is parked, an empty or expired one is abandoned',
      () async {
        final s = await db.openShift(ana, 0);
        final parked = await db.openSale([await line(1000, code: '1')]);
        await db.addPayment(pay(parked, 'cash', 300)); // part paid in cash
        await db.addPayment(pay(parked, 'ln', 700, status: 'pending'));
        final empty = await db.openSale([await line(1000, code: '2')]);
        final dead = await db.openSale([await line(1000, code: '3')]);
        await db.expirePayment(await db.addPayment(pay(dead, 'ln', 1000, status: 'pending')));
        final closed = await db.closeShift(s, countedCents: 300);
        expect((await db.sale(parked)).status, 'open');
        expect((await db.sale(empty)).status, 'canceled');
        expect((await db.sale(dead)).status, 'canceled');
        expect([for (final p in closed.parked) (p.saleId, p.settledCents, p.pendingCents)], [(parked, 300, 700)]);
        expect(closed.canceled, 2);
      },
    );

    test(
      'the parked sale is finished in the next shift: its money belongs to the shift open when it arrived',
      () async {
        final s1 = await db.openShift(ana, 0);
        final id = await db.openSale([await line(1000)]);
        await db.addPayment(pay(id, 'cash', 300));
        final ln = await db.addPayment(pay(id, 'ln', 700, status: 'pending'));
        final c1 = await db.closeShift(s1, countedCents: 300);
        final frozen = (await db.recentShifts()).single.snapshot;
        final s2 = await db.openShift(beto, 300);
        expect(await db.settlePayment(ln, extId: 'h2'), SettleResult.settled);
        await db.commitSale(id);
        final sum2 = await db.shiftSummary(s2);
        expect(sum2.rails, {'ln': 700});
        expect(sum2.cashSalesCents, 0);
        expect(sum2.expectedCents, 300); // the 3,00 cash was counted in shift 1 and is its float now
        expect((await db.shiftSummary(s1)).rails, {'cash': 300}); // shift 1 is untouched
        expect((await db.recentShifts()).last.snapshot, frozen); // and so is its frozen report
        expect(c1.expectedCents, 300);
        // the sale was finished in shift 2, so it counts there and not in the shift that parked it
        expect((await db.shiftSummary(s2)).sales, 1);
        expect((await db.shiftSummary(s1)).sales, 0);
      },
    );

    test('a rail confirming while no shift is open is credited to the next shift, never to the closed one', () async {
      final s1 = await db.openShift(ana, 0);
      final id = await db.openSale([await line(700)]);
      final ln = await db.addPayment(pay(id, 'ln', 700, status: 'pending'));
      await db.closeShift(s1, countedCents: 0);
      expect(await db.settlePayment(ln, extId: 'h3'), SettleResult.settled);
      final p = await (db.select(db.payments)..where((x) => x.id.equals(ln))).getSingle();
      expect(p.sessionId, isNull);
      expect((await db.shiftSummary(s1)).rails, isEmpty);
      final s2 = await db.openShift(beto, 0);
      expect((await db.shiftSummary(s2)).rails, {'ln': 700}); // not lost between shifts
      await db.commitSale(id);
      expect((await db.shiftSummary(s2)).sales, 1);
    });

    test('money of an older shift is not pulled into a later one', () async {
      final s1 = await db.openShift(ana, 0);
      await cashSale(500, 500);
      await db.closeShift(s1, countedCents: 500);
      final s2 = await db.openShift(beto, 500);
      expect((await db.shiftSummary(s2)).rails, isEmpty);
      expect((await db.shiftSummary(s1)).rails, {'cash': 500});
    });

    test('Trocar turno: the counted cash is the next float; a missing reason leaves everything as it was', () async {
      final s1 = await db.openShift(ana, 1000);
      await cashSale(500, 500);
      await expectLater(
        db.changeShift(s1, countedCents: 1000, newAttendantId: beto), // expected 1500
        throwsArgumentError,
      );
      expect((await db.currentShift())!.id, s1);
      final r = await db.changeShift(s1, countedCents: 1400, diffReason: 'faltou', newAttendantId: beto);
      final now = (await db.currentShift())!;
      expect((now.id, now.attendantId, now.floatCents), (r.newShiftId, beto, 1400));
      expect(await db.lastCountedCash(), 1400);
    });

    test('closing a shift that is not the open one is refused and leaves the closed one untouched', () async {
      final s1 = await db.openShift(ana, 0);
      await db.closeShift(s1, countedCents: 0);
      final s2 = await db.openShift(beto, 700);
      final frozen = (await db.recentShifts()).last.snapshot;
      await expectLater(db.closeShift(s1, countedCents: 5), throwsStateError); // an old id while another shift is open
      await expectLater(db.closeShift(999, countedCents: 0), throwsStateError);
      expect((await db.recentShifts()).last.snapshot, frozen);
      expect((await db.currentShift())!.id, s2);
      await db.closeShift(s2, countedCents: 700);
      await expectLater(db.closeShift(s2, countedCents: 700), throwsStateError);
    });
  });

  group('v6 to v7', () {
    test('a sale left open by v6 with cash in it: that cash is in the drawer count, not added again', () async {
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
                image_path TEXT NULL)''');
            raw.execute('''
              CREATE TABLE sales (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, status TEXT NOT NULL, total_cents INTEGER NOT NULL,
                created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
                paid_at INTEGER NULL, committed_at INTEGER NULL)''');
            raw.execute('''
              CREATE TABLE payments (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, sale_id INTEGER NOT NULL, rail TEXT NOT NULL,
                amount_cents INTEGER NOT NULL, change_cents INTEGER NOT NULL DEFAULT 0, ref TEXT NULL,
                created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
                status TEXT NOT NULL DEFAULT 'settled', sats INTEGER NULL, rate_cents INTEGER NULL,
                settled_at INTEGER NULL, ext_id TEXT NULL)''');
            raw.execute('CREATE TABLE sale_items (id INTEGER PRIMARY KEY)'); // only altered by v8
            raw.execute(
              'CREATE TABLE settings (key TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL)',
            ); // every real v6 had it
            raw.execute("INSERT INTO sales (status, total_cents) VALUES ('open', 1000)");
            raw.execute("INSERT INTO sales (status, total_cents) VALUES ('committed', 500)");
            raw.execute("INSERT INTO payments (sale_id, rail, amount_cents) VALUES (1, 'cash', 400)");
            raw.execute("INSERT INTO payments (sale_id, rail, amount_cents) VALUES (2, 'cash', 500)");
            raw.execute('PRAGMA user_version = 6');
          },
        ),
      );
      final a = await db.addAttendant('Ana');
      expect(await db.currentShift(), isNull); // v6 data does not invent a shift
      // the operator counts the drawer (which holds the 4,00 of the open sale) when opening: 4,00 is the float
      final s = await db.openShift(a, 400);
      final sum = await db.shiftSummary(s);
      expect(sum.rails, isEmpty); // old payments stay outside every shift
      expect(sum.expectedCents, 400); // and are not counted twice
      expect(sum.parked.map((p) => (p.saleId, p.settledCents)), [(1, 400)]);
    });
  });

  group('paper', () {
    final sum = ShiftSummary(
      attendant: 'Ana',
      openedAt: '2026-10-27 08:00',
      closedAt: '2026-10-27 14:05',
      floatCents: 5000,
      rails: {'cash': 28400, 'pix': 15000, 'card_debit': 1000},
      moves: [
        (kind: 'sangria', cents: 20000, reason: 'depósito no banco', at: '2026-10-27 12:30:10'),
        (kind: 'suprimento', cents: 1000, reason: 'troco', at: '2026-10-27 09:00:00'),
      ],
      sales: 12,
      canceled: 1,
      late: 1,
      parked: [(saleId: 40, settledCents: 300, pendingCents: 700)],
      countedCents: 14000,
      diffReason: 'faltou',
    );
    const names = {'cash': 'Dinheiro', 'pix': 'Pix', 'card_debit': 'Cartão débito'};

    test('closing report: totals, expected next to counted, every line within the columns', () {
      expect(sum.expectedCents, 5000 + 28400 + 1000 - 20000);
      for (final cols in [32, 48]) {
        final t = closingText(7, sum, names, cols: cols);
        expect(t.split('\n').every((l) => l.length <= cols), isTrue, reason: 'cols $cols\n$t');
        expect(t, contains('FECHAMENTO DE CAIXA'));
        expect(t, contains('ESPERADO'));
        expect(t, contains('R\$ 144,00'));
        expect(t, contains('FALTA'));
        expect(t, contains('#40'));
      }
    });

    test('slip names the kind, the reason and the attendant', () {
      final t = moveSlipText(
        kind: 'sangria',
        cents: 20000,
        reason: 'depósito no banco',
        attendant: 'Ana',
        when: '2026-10-27 12:30',
        shiftId: 7,
      );
      expect(t, allOf(contains('SANGRIA'), contains('R\$ 200,00'), contains('depósito'), contains('Ana')));
      expect(t.split('\n').every((l) => l.length <= 32), isTrue);
    });
  });
}
