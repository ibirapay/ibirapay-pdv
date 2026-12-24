import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:qr_flutter/qr_flutter.dart' show QrImageView;
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/device_section.dart';
import 'package:ibirapay_pdv/gen/pdv.pb.dart';
import 'package:ibirapay_pdv/identity.dart';
import 'package:ibirapay_pdv/payment_release.dart';
import 'package:ibirapay_pdv/secret_store.dart';
import 'package:ibirapay_pdv/sync.dart' show SyncPump;
import 'package:ibirapay_pdv/ui/l10n.dart';

void main() {
  late AppDb db;
  late Directory dir;
  late SecretStore store;
  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    dir = await Directory.systemTemp.createTemp('device_section');
    store = SecretStore.dir(dir);
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Widget app({Future<ReleaseLine?> Function(AppDb)? line}) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('pt'),
    home: Scaffold(
      body: SingleChildScrollView(
        child: DeviceSection(db: db, store: store, openLine: line ?? openReleaseLine),
      ),
    ),
  );

  /// Mounts the section fresh and lets its real (database, file) reads finish: they do not run inside the test clock.
  Future<void> show(WidgetTester tester, {Future<ReleaseLine?> Function(AppDb)? line}) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(app(line: line));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
  }

  testWidgets('before the relay knows the device, nothing is promised and no code is invented', (tester) async {
    await show(tester);
    expect(find.text('Este aparelho ainda não está ligado ao painel.'), findsOneWidget);
    expect(find.byKey(const Key('pair-code')), findsNothing);
    expect(find.byKey(const Key('fingerprint')), findsNothing);
  });

  testWidgets(
    'a waiting device shows its code and fingerprint; a bound one only the fingerprint; a retired one neither',
    (tester) async {
      late String fingerprint;
      await tester.runAsync(() async {
        await db.setSetting('sync.install_id', 'inst-1');
        await db.setSetting('identity.state', 'candidate');
        await db.setSetting('identity.pair_expires', '2999-01-01T12:30:00Z');
        await store.write('device.pair.code', 'inst-1:K7M29QPX');
        fingerprint = (await DeviceIdentity.load(store)).fingerprintText;
      });
      await show(tester);
      expect(find.text('Aguardando a confirmação da dona no painel'), findsOneWidget);
      expect(find.text('K7M2-9QPX'), findsOneWidget);
      expect(find.text(fingerprint), findsOneWidget);

      // a code left over from another installation is never shown as this one's
      await tester.runAsync(() => store.write('device.pair.code', 'other:ZZZZ0000'));
      await show(tester);
      expect(find.byKey(const Key('pair-code')), findsNothing);

      await tester.runAsync(() => db.setSetting('identity.state', 'bound'));
      await show(tester);
      expect(find.text('Ligado ao painel'), findsOneWidget);
      expect(find.byKey(const Key('pair-code')), findsNothing);
      expect(find.text(fingerprint), findsOneWidget);
      // the QR of the fingerprint, for the panel's "Ler QR do aparelho"
      expect(find.byKey(ValueKey('fingerprint-qr:ibirapay-device-v1:inst-1:$fingerprint')), findsOneWidget);

      await tester.runAsync(() => db.setSetting('identity.state', 'damaged'));
      await show(tester);
      expect(find.text('A identidade deste aparelho está danificada. Fale com o suporte IBIRAPAY.'), findsOneWidget);
      expect(find.byKey(const Key('fingerprint')), findsNothing);

      await tester.runAsync(() => db.setSetting('identity.state', 'retired'));
      await show(tester);
      expect(find.text('Este aparelho foi desativado pelo painel.'), findsOneWidget);
      expect(find.byKey(const Key('fingerprint')), findsNothing);
      expect(find.byType(QrImageView), findsNothing);
    },
  );

  testWidgets('the screen says how the last sync round went, and "Sincronizar agora" runs one and shows its outcome', (
    tester,
  ) async {
    final pump = SyncPump.of(db);
    addTearDown(() => pump.last = null);
    await tester.runAsync(() async {
      await db.setSetting('sync.install_id', 'inst-1');
      await db.setSetting('identity.state', 'bound');
    });
    pump.last = null;
    await show(tester);
    expect(find.text('Sincronização com o painel: ainda não rodou.'), findsOneWidget);

    pump.last = (
      sent: 0,
      pending: 0,
      dead: 0,
      applied: const [],
      error: 'UNAUTHENTICATED: x (etapa: busca da configuração)',
    );
    await show(tester);
    expect(
      find.text('Sincronização com o painel falhou: UNAUTHENTICATED: x (etapa: busca da configuração)'),
      findsOneWidget,
    );

    // no relay is configured in this test: the round it runs says so, in the same line
    await tester.runAsync(() => tester.tap(find.byKey(const Key('sync-now'))));
    for (var i = 0; i < 100 && find.textContaining('relay não configurado').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    expect(find.text('Sincronização com o painel falhou: relay não configurado'), findsOneWidget);

    pump.last = (sent: 1, pending: 0, dead: 0, applied: const [], error: null);
    await show(tester);
    expect(find.text('Sincronização com o painel: ok.'), findsOneWidget);
  });

  group('releasing payments', () {
    final asked = <RequestPaymentReleaseRequest>[];
    GrpcError? refuse;

    Future<ReleaseLine?> fakeLine(AppDb _) async => (
      send: (RequestPaymentReleaseRequest r) async {
        asked.add(r);
        if (refuse != null) throw refuse!;
        return RequestPaymentReleaseResponse(expiresAt: '2999-01-01T12:10:00Z');
      },
      bearerHash: sha256HexOfText('pdvk_test'),
      close: () async {},
    );

    Future<void> setScope(String state, String scope) => db.setSetting('identity.state', state).then((_) async {
      await db.setSetting('sync.install_id', 'inst-1');
      await db.setSetting('relay.scope', scope);
    });

    setUp(() {
      asked.clear();
      refuse = null;
    });

    testWidgets(
      'a bound till whose key only syncs offers a code; the code shown is the one the relay was given the hash of',
      (tester) async {
        await tester.runAsync(() => setScope('bound', 'sync'));
        await show(tester, line: fakeLine);
        expect(find.text('Liberar pagamentos'), findsOneWidget);
        expect(find.byKey(const Key('release-code')), findsNothing, reason: 'no code until the owner asks for one');
        await tester.runAsync(() => tester.tap(find.byKey(const Key('release-ask'))));
        // the request, the key work and the reload of the screen are real I/O: wait for the code to appear
        for (var i = 0; i < 100 && find.byKey(const Key('release-code')).evaluate().isEmpty; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
          await tester.pump();
        }
        final shown = tester.widget<SelectableText>(find.byKey(const Key('release-code'))).data!;
        expect(RegExp(r'^[0-9A-Z]{4}-[0-9A-Z]{4}$').hasMatch(shown), isTrue, reason: shown);
        expect(asked.single.releaseHash, releaseHash('inst-1', shown.replaceAll('-', '')));
        expect(find.text('Gerar outro código'), findsOneWidget);
        expect(find.text('Vale até 12:10.'), findsNothing, reason: 'the time is local: only its shape is pinned');
        expect(find.textContaining('Vale até'), findsOneWidget);
      },
    );

    testWidgets('a refusal is said under the button and no code is shown', (tester) async {
      refuse = GrpcError.failedPrecondition('installation_not_active');
      await tester.runAsync(() => setScope('bound', 'sync'));
      await show(tester, line: fakeLine);
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('release-ask')));
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await tester.pump();
      expect(find.byKey(const Key('release-problem')), findsOneWidget);
      expect(find.textContaining('ative-o primeiro'), findsOneWidget);
      expect(find.byKey(const Key('release-code')), findsNothing);
    });

    testWidgets('a till with no relay key says so instead of failing silently', (tester) async {
      await tester.runAsync(() => setScope('bound', 'sync'));
      await show(tester, line: (_) async => null);
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('release-ask')));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
      expect(find.textContaining('ainda não tem a chave do relay'), findsOneWidget);
    });

    testWidgets('a released key says so and offers nothing; an unknown scope or an unlinked till promise nothing', (
      tester,
    ) async {
      await tester.runAsync(() => setScope('bound', 'full'));
      await show(tester, line: fakeLine);
      expect(find.byKey(const Key('payments-released')), findsOneWidget);
      expect(find.byKey(const Key('release-ask')), findsNothing);
      for (final (state, scope) in [('bound', ''), ('candidate', 'sync'), ('', 'sync')]) {
        await tester.runAsync(() => setScope(state, scope));
        await show(tester, line: fakeLine);
        expect(find.byKey(const Key('release-ask')), findsNothing, reason: '$state/$scope');
        expect(find.byKey(const Key('payments-released')), findsNothing, reason: '$state/$scope');
      }
    });
  });
}
