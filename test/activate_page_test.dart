import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart';
import 'package:ibirapay_pdv/activate_page.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/gen/pdv.pbgrpc.dart';
import 'package:ibirapay_pdv/identity.dart';
import 'package:ibirapay_pdv/secret_store.dart';
import 'package:ibirapay_pdv/ui/l10n.dart';

const _blob =
    '50a61409b1ddd0325e9b16b700e719e9772c07000b1bd7786e907c653d20495d0606060606060606060606067ed7111797f2b16f96bdf88008071c02eb3ac8a007611581d522b4';
List<int> _unhex(String h) => [for (var i = 0; i < h.length; i += 2) int.parse(h.substring(i, i + 2), radix: 16)];

void main() {
  late AppDb db;
  late Directory dir;
  late SecretStore store;
  var sent = 0;
  GrpcError? fail;

  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    dir = await Directory.systemTemp.createTemp('activate');
    store = SecretStore.dir(dir);
    await store.write(
      DeviceIdentity.keysName,
      '${base64Encode(List.filled(32, 9))}:${base64Encode(List.filled(32, 7))}',
    );
    await db.setSetting('sync.install_id', '22222222-2222-4222-8222-222222222222');
    sent = 0;
    fail = null;
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<EnrollResponse> send(String relay, EnrollRequest r) async {
    sent++;
    if (fail != null) throw fail!;
    return EnrollResponse(
      shopId: '11111111-1111-4111-8111-111111111111',
      shopLabel: 'Padaria',
      terminalLabel: 'Balcão 2',
      keyId: '33333333-3333-4333-8333-333333333333',
      scope: 'sync',
      sealedKey: _unhex(_blob),
    );
  }

  Widget app() => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('pt'),
    // scrolled, as every real caller does (the page is not a scroller of its own)
    home: Scaffold(
      body: SingleChildScrollView(
        child: ActivatePage(db: db, store: store, send: send, canScan: false),
      ),
    ),
  );

  /// The page reads the database and the secret store for real: let those finish outside the test clock.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();
  }

  test('the panel\'s QR is read strictly', () {
    final ok = parseActivationLink('ibirapay://activate?v=1&relay=https%3A%2F%2Frelay.example&code=K7M29QPX');
    expect((ok?.relay, ok?.code), ('https://relay.example', 'K7M29QPX'));
    for (final bad in [
      '',
      'https://relay.example',
      'ibirapay://activate?v=2&relay=https://r.example&code=K7M29QPX',
      'ibirapay://activate?v=1&relay=https://r.example',
      'ibirapay://activate?v=1&relay=https://r.example&code=NOPE',
      'ibirapay://other?v=1&relay=https://r.example&code=K7M29QPX',
      'lightning:lnbc1...',
    ]) {
      expect(parseActivationLink(bad), isNull, reason: bad);
    }
  });

  testWidgets('the privacy policy is reachable before the till is activated (Google Play asks for it)', (tester) async {
    await tester.pumpWidget(app());
    await settle(tester);
    expect(find.text('Política de privacidade'), findsOneWidget);
  });

  testWidgets('the host is shown before any tap and nothing is sent by showing it', (tester) async {
    await tester.pumpWidget(app());
    await settle(tester);
    await tester.enterText(find.byKey(const Key('activate-relay')), 'https://relay.example:8443');
    await tester.enterText(find.byKey(const Key('activate-code')), 'k7m2 9qpx');
    await tester.pump();
    expect(find.text('Este aparelho vai se ligar a relay.example'), findsOneWidget);
    expect(find.byKey(const Key('activate-go')), findsOneWidget);
    expect(sent, 0, reason: 'nothing happens before the tap');
    expect(find.byKey(const Key('activate-error')), findsNothing);
  });

  testWidgets('it shows its fields where the app really opens it: inside a scrolling page (Ajustes, the wizard)', (
    tester,
  ) async {
    // SettingsPage._open and the wizard's Redes button both wrap the page in a SingleChildScrollView: a list as the page's own
    // root gets unbounded height there and draws nothing, which the plain Scaffold above never showed.
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: Scaffold(
          appBar: AppBar(title: const Text('Ativar este aparelho com código')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ActivatePage(db: db, store: store, send: send, canScan: false),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('activate-relay')), findsOneWidget);
    expect(find.byKey(const Key('activate-code')), findsOneWidget);
    expect(find.byKey(const Key('activate-go')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('activate-code')), 'k7m2 9qpx');
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
  testWidgets('a pasted panel link fills relay and code, in the field or through the paste button', (tester) async {
    const link = 'ibirapay://activate?v=1&relay=https%3A%2F%2Frelay.example%3A8443&code=K7M29QPX';
    var clip = link;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') return <String, Object?>{'text': clip};
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.pumpWidget(app());
    await settle(tester);

    await tester.tap(find.byKey(const Key('activate-paste')));
    await tester.pump();
    expect(find.text('Este aparelho vai se ligar a relay.example'), findsOneWidget);
    expect(find.text('K7M29QPX'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('activate-code')), '');
    await tester.enterText(find.byKey(const Key('activate-code')), link);
    await tester.pump();
    expect(find.text('K7M29QPX'), findsOneWidget, reason: 'pasting the link into the code field splits it');

    clip = 'not a link';
    await tester.tap(find.byKey(const Key('activate-paste')));
    await tester.pump();
    expect(find.byKey(const Key('activate-error')), findsOneWidget);
    expect(sent, 0, reason: 'pasting never activates by itself');
  });
}
