import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/update_lease.dart';

class FakeChannel implements UpdateLeaseChannel {
  FakeChannel({this.offer = const UpdateOffer('com.ibirapay.ibirapay_pdv', 70), this.grants = true});
  UpdateOffer? offer;
  bool grants;
  int pendingCalls = 0;
  int grantCalls = 0;

  @override
  Future<UpdateOffer?> pending() async {
    pendingCalls++;
    return offer;
  }

  @override
  Future<bool> grant() async {
    grantCalls++;
    return grants;
  }
}

void main() {
  group('updateSafe', () {
    test('a pending payment always blocks, however idle', () {
      expect(updateSafe(pendingPayments: 1, routeDepth: 1, sinceInput: const Duration(days: 1)), isFalse);
      expect(updateSafe(pendingPayments: 3, routeDepth: 5, sinceInput: const Duration(days: 1)), isFalse);
    });

    test('home screen alone: 2 minutes of silence, exactly at the edge', () {
      expect(updateSafe(pendingPayments: 0, routeDepth: 1, sinceInput: idleHome), isTrue);
      expect(
        updateSafe(pendingPayments: 0, routeDepth: 1, sinceInput: idleHome - const Duration(milliseconds: 1)),
        isFalse,
      );
      expect(updateSafe(pendingPayments: 0, routeDepth: 0, sinceInput: idleHome), isTrue);
    });

    test('a page or dialog open: 10 minutes of silence', () {
      expect(updateSafe(pendingPayments: 0, routeDepth: 2, sinceInput: idleHome), isFalse);
      expect(
        updateSafe(pendingPayments: 0, routeDepth: 2, sinceInput: idleRoutes - const Duration(milliseconds: 1)),
        isFalse,
      );
      expect(updateSafe(pendingPayments: 0, routeDepth: 2, sinceInput: idleRoutes), isTrue);
    });
  });

  group('pendingPaymentCount', () {
    late AppDb db;
    setUp(() => db = AppDb(NativeDatabase.memory()));
    tearDown(() => db.close());

    Future<void> add(String status, DateTime at, {String rail = 'pix'}) async {
      final sale = await db.into(db.sales).insert(SalesCompanion.insert(totalCents: 100, status: 'open'));
      await db
          .into(db.payments)
          .insert(
            PaymentsCompanion.insert(
              saleId: sale,
              rail: rail,
              amountCents: 100,
              status: Value(status),
              createdAt: Value(at),
            ),
          );
    }

    test('counts pending rows of every rail, not settled/expired/late', () async {
      final now = DateTime(2026, 10, 28, 12);
      await add('pending', now, rail: 'pix');
      await add('pending', now, rail: 'ln');
      await add('pending', now, rail: 'stable');
      await add('settled', now);
      await add('expired', now);
      await add('late', now);
      expect(await pendingPaymentCount(db, now: now), 3);
    });

    test('an abandoned pending row older than the stale window is ignored, one inside it counts', () async {
      final now = DateTime(2026, 10, 28, 12);
      await add('pending', now.subtract(stalePending + const Duration(minutes: 1)));
      expect(await pendingPaymentCount(db, now: now), 0);
      await add('pending', now.subtract(stalePending - const Duration(minutes: 1)));
      expect(await pendingPaymentCount(db, now: now), 1);
    });
  });

  group('UpdateCoordinator', () {
    final t0 = DateTime(2026, 10, 28, 12);
    UpdateCoordinator make(
      FakeChannel ch, {
      int pendingPayments = 0,
      int depth = 1,
      Duration idle = const Duration(minutes: 5),
      Future<int> Function()? payments,
    }) => UpdateCoordinator(
      channel: ch,
      pendingPayments: payments ?? () async => pendingPayments,
      routeDepth: () => depth,
      lastInput: () => t0.subtract(idle),
      now: () => t0,
      settle: Duration.zero,
    );

    test('no offer: heartbeat only, no block, no grant', () async {
      final ch = FakeChannel(offer: null);
      final c = make(ch);
      await c.tick();
      expect(ch.pendingCalls, 1);
      expect(ch.grantCalls, 0);
      expect(c.blocking.value, isFalse);
    });

    test('offer on a safe till: blocks, grants, stays blocked until the install replaces the app', () async {
      final ch = FakeChannel();
      final c = make(ch);
      await c.tick();
      expect(ch.grantCalls, 1);
      expect(c.blocking.value, isTrue);
      c.dispose();
    });

    test('offer with a pending payment: never blocks, never grants', () async {
      final ch = FakeChannel();
      final c = make(ch, pendingPayments: 1);
      await c.tick();
      expect(ch.grantCalls, 0);
      expect(c.blocking.value, isFalse);
    });

    test('offer while a customer is typing (input 10 s ago): waits', () async {
      final ch = FakeChannel();
      final c = make(ch, idle: const Duration(seconds: 10));
      await c.tick();
      expect(ch.grantCalls, 0);
      expect(c.blocking.value, isFalse);
    });

    test('a payment appearing while the update screen settles cancels the grant and lifts the block', () async {
      final ch = FakeChannel();
      var calls = 0;
      final c = make(
        ch,
        payments: () async => ++calls == 1 ? 0 : 1,
      ); // safe at first, a pending row by the second check
      await c.tick();
      expect(calls, 2);
      expect(ch.grantCalls, 0);
      expect(c.blocking.value, isFalse);
    });

    test('FreeKiosk refusing the grant lifts the block', () async {
      final ch = FakeChannel(grants: false);
      final c = make(ch);
      await c.tick();
      expect(ch.grantCalls, 1);
      expect(c.blocking.value, isFalse);
    });

    test('the block is lifted by itself if the install never replaces the app', () async {
      final ch = FakeChannel();
      final c = UpdateCoordinator(
        channel: ch,
        pendingPayments: () async => 0,
        routeDepth: () => 1,
        lastInput: () => t0.subtract(const Duration(minutes: 5)),
        now: () => t0,
        settle: Duration.zero,
        blockFor: const Duration(milliseconds: 50),
      );
      await c.tick();
      expect(c.blocking.value, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(c.blocking.value, isFalse);
    });

    test('while blocked a second tick does nothing', () async {
      final ch = FakeChannel();
      final c = make(ch);
      await c.tick();
      await c.tick();
      expect(ch.pendingCalls, 1);
      expect(ch.grantCalls, 1);
      c.dispose();
    });
  });

  testWidgets('RouteDepthObserver counts pages and dialogs', (tester) async {
    final obs = RouteDepthObserver();
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [obs],
        home: const Scaffold(body: Text('home')),
      ),
    );
    expect(obs.depth, 1);
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('two'))));
    await tester.pumpAndSettle();
    expect(obs.depth, 2);
    nav.pop();
    await tester.pumpAndSettle();
    expect(obs.depth, 1);
  });

  group('UpdateGuard', () {
    testWidgets('records pointer-downs and covers + blocks the app only while blocking', (tester) async {
      final c = UpdateCoordinator(
        channel: FakeChannel(),
        pendingPayments: () async => 0,
        routeDepth: () => 1,
        lastInput: DateTime.now,
        settle: Duration.zero,
      );
      var touches = 0;
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: UpdateGuard(
            coordinator: c,
            touch: () => touches++,
            child: Scaffold(
              body: Center(
                child: ElevatedButton(onPressed: () => taps++, child: const Text('Cobrar')),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Atualizando o sistema, aguarde'), findsNothing);
      await tester.tap(find.text('Cobrar'));
      expect(touches, 1);
      expect(taps, 1);

      c.blocking.value = true;
      await tester.pump();
      expect(find.text('Atualizando o sistema, aguarde'), findsOneWidget);
      await tester.tap(find.text('Cobrar'), warnIfMissed: false);
      expect(taps, 1, reason: 'the sale button must not react while the update screen is up');

      c.blocking.value = false;
      await tester.pump();
      await tester.tap(find.text('Cobrar'));
      expect(taps, 2);
    });
  });
}
