import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/device_section.dart';
import 'package:ibirapay_pdv/receiving.dart';
import 'package:ibirapay_pdv/receiving_banner.dart';
import 'package:ibirapay_pdv/secret_store.dart';
import 'package:ibirapay_pdv/settings_logic.dart';
import 'package:ibirapay_pdv/ui/l10n.dart';
import 'package:ibirapay_pdv/wallet_seed.dart' show checksumEvmAddress;

void main() {
  late AppDb db;
  late Directory dir;
  late SecretStore store;
  final address = checksumEvmAddress('0x9a4e1f073b5dc21b9a4e1f073b5dc21b9a4e1f07');
  final payload = jsonEncode({
    'polygon_address': address,
    'solana_address': '',
    'ln_backend': 'lnd',
    'pix_provider': 'manual',
    'card_provider': 'manual',
  });
  final future = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600;

  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    dir = await Directory.systemTemp.createTemp('receiving_banner');
    store = SecretStore.dir(dir);
    receivingView.value = null;
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Widget app(Widget child) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('pt'),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  Future<void> stage(WidgetTester tester) => tester.runAsync(() async {
    await savePin(db, '1234', '1234');
    await db.setSetting(
      'receiving.staged',
      jsonEncode(Staged(change: 'c1', base: 0, target: 1, payload: payload, actor: 'Ana', expiresAt: future).toJson()),
    );
    await db.refreshReceivingView();
  });

  /// Runs real work (the PIN hash, database reads) outside the test clock, then lets the widgets catch up.
  /// 1500 ms, not 400: under the full suite's parallel load the argon2 PIN check and the probe can
  /// outlive a shorter window and the dialog is still open when the expectation runs (flake 19/12).
  Future<void> settle(WidgetTester tester, Future<void> Function() act) async {
    await tester.runAsync(() async {
      await act();
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('the banner is hidden until the panel asks, then names who asked', (tester) async {
    await tester.pumpWidget(app(ReceivingBanner(db: db)));
    expect(find.byKey(const Key('receiving-banner')), findsNothing);
    await stage(tester);
    await tester.pump();
    expect(find.byKey(const Key('receiving-banner')), findsOneWidget);
    expect(find.textContaining('Ana pediu para trocar onde o dinheiro cai'), findsOneWidget);
  });

  testWidgets('a change that names a Solana address shows it in groups beside the Polygon one', (tester) async {
    const wallet = '7EcDhSYGxXyscszYEp35KHN8vvw3svAuLKTzXwCFLtV';
    await tester.pumpWidget(app(ReceivingBanner(db: db)));
    await tester.runAsync(() async {
      await savePin(db, '1234', '1234');
      final solana = jsonEncode({...(jsonDecode(payload) as Map), 'solana_address': wallet});
      await db.setSetting(
        'receiving.staged',
        jsonEncode(Staged(change: 'c1', base: 0, target: 1, payload: solana, actor: 'Ana', expiresAt: future).toJson()),
      );
      await db.refreshReceivingView();
    });
    await tester.pump();
    await tester.tap(find.byKey(const Key('receiving-review')));
    await tester.pumpAndSettle();
    expect(find.text(groupedAddress(address)), findsOneWidget);
    expect(find.text(groupedSolana(wallet)), findsOneWidget);
    expect(groupedSolana(wallet).replaceAll(' ', ''), wallet);
    expect(groupedSolana(wallet).split(' ').every((g) => g.length <= 4), isTrue);
  });

  testWidgets('a Lightning change shows the node, the certificate fingerprint and no address heading', (tester) async {
    await tester.pumpWidget(app(ReceivingBanner(db: db)));
    await tester.runAsync(() async {
      final staged = Staged(
        change: 'c1',
        base: 0,
        target: 1,
        payload: jsonEncode({...(jsonDecode(payload) as Map), 'polygon_address': ''}),
        actor: 'Ana',
        expiresAt: future,
        ln: LnStage(backend: 'lnd', host: 'node.example.com:8080', certFingerprint: 'ABCD EFGH 1234 5678'),
      );
      await db.setSetting('receiving.staged', jsonEncode(staged.toJson()));
      await db.refreshReceivingView();
    });
    await tester.pump();
    await tester.tap(find.byKey(const Key('receiving-review')));
    await tester.pumpAndSettle();
    expect(find.text('LND remoto em node.example.com:8080'), findsOneWidget);
    expect(find.textContaining('ABCD EFGH 1234 5678'), findsOneWidget);
    expect(find.textContaining('não pode pagar'), findsOneWidget);
    expect(find.textContaining('Novo endereço'), findsNothing, reason: 'no address in this change');
  });

  testWidgets('the review shows the whole new address in groups; a wrong PIN confirms nothing, the right one does', (
    tester,
  ) async {
    await tester.pumpWidget(app(ReceivingBanner(db: db)));
    await stage(tester);
    await tester.pump();
    await tester.tap(find.byKey(const Key('receiving-review')));
    await tester.pumpAndSettle();
    expect(find.text(groupedAddress(address)), findsOneWidget);
    // 0x and ten groups of four: readable aloud, and the same characters as the address
    final groups = groupedAddress(address).split(' ');
    expect(groups.first, '0x');
    expect(groups.skip(1).every((g) => g.length == 4), isTrue);
    expect(groups.join().toLowerCase(), address.toLowerCase());

    await tester.enterText(find.byKey(const Key('receiving-pin')), '0000');
    await settle(tester, () async => tester.tap(find.byKey(const Key('receiving-confirm'))));
    expect(find.textContaining('PIN errado'), findsOneWidget);
    expect((await tester.runAsync(db.stagedChange))?.confirmed, isFalse);

    await tester.enterText(find.byKey(const Key('receiving-pin')), '1234');
    await settle(tester, () async => tester.tap(find.byKey(const Key('receiving-confirm'))));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('receiving-dialog')), findsNothing);
    expect((await tester.runAsync(db.stagedChange))?.confirmed, isTrue);
    expect(find.textContaining('só muda de conta quando o painel concluir'), findsOneWidget);
    expect(find.byKey(const Key('receiving-review')), findsNothing, reason: 'nothing left to review');
  });

  testWidgets('declining drops the change and hides the banner', (tester) async {
    await tester.pumpWidget(app(ReceivingBanner(db: db)));
    await stage(tester);
    await tester.pump();
    await tester.tap(find.byKey(const Key('receiving-review')));
    await tester.pumpAndSettle();
    await settle(tester, () async => tester.tap(find.byKey(const Key('receiving-decline'))));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('receiving-banner')), findsNothing);
    expect(await tester.runAsync(db.stagedChange), isNull);
  });

  testWidgets('Ajustes > Painel da loja: a bound till without a panel key says so and pins a pasted one', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await db.setSetting('sync.install_id', 'inst-1');
      await db.setSetting('identity.state', 'bound');
      await db.setSetting('identity.shop', '22222222-2222-4222-8222-222222222222');
    });
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(app(DeviceSection(db: db, store: store)));
      // the section loads its state asynchronously: wait for it instead of a fixed delay,
      // which loses the race under the full suite's parallel load (flake 19/12)
      for (var i = 0; i < 50; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await tester.pump();
        if (find.byKey(const Key('panel-key-state')).evaluate().isNotEmpty) break;
      }
    });
    await tester.pump();
    expect(find.byKey(const Key('panel-key-state')), findsOneWidget);
    expect(find.textContaining('Nenhuma chave do painel guardada'), findsOneWidget);

    await tester.tap(find.byKey(const Key('panel-key-paste')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('panel-key-text')), 'isso não é a chave');
    await settle(tester, () async => tester.tap(find.byKey(const Key('panel-key-save'))));
    expect(find.textContaining('isso não é a chave do painel'), findsOneWidget);

    final key = List<int>.generate(32, (i) => i + 1);
    await tester.enterText(
      find.byKey(const Key('panel-key-text')),
      panelKeyText('22222222-2222-4222-8222-222222222222', key),
    );
    await settle(tester, () async => tester.tap(find.byKey(const Key('panel-key-save'))));
    await tester.pumpAndSettle();
    // the owner opens the screen again: the pinned key is shown, and it is no longer asked for
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(app(DeviceSection(db: db, store: store)));
      // the section loads its state asynchronously: wait for it instead of a fixed delay,
      // which loses the race under the full suite's parallel load (flake 19/12)
      for (var i = 0; i < 50; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await tester.pump();
        if (find.byKey(const Key('panel-key-state')).evaluate().isNotEmpty) break;
      }
    });
    await tester.pump();
    expect(find.textContaining(panelKeyFingerprint(key)), findsOneWidget);
    expect(find.byKey(const Key('panel-key-paste')), findsNothing);
  });
}
