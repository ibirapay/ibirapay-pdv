import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/wifi.dart';

class FakeWifi implements WifiChannel {
  FakeWifi({this.state, List<WifiNetwork>? networks}) : networks = networks ?? [];
  WifiState? state; // null = FreeKiosk cannot be asked
  List<WifiNetwork> networks;
  String? connectProblem, forgetProblem, scanProblem;
  var scans = 0;
  var joins = true; // false: the password is wrong, the till never joins
  final connects = <(String, String, String)>[];
  final forgets = <(String, bool)>[];

  @override
  Future<WifiState?> status() async => state;

  @override
  Future<List<WifiNetwork>?> scan() async {
    scans++;
    if (scanProblem != null) throw WifiProblem(scanProblem!);
    return state == null ? null : networks;
  }

  @override
  Future<String?> connect({
    required String ssid,
    required String password,
    required String security,
    bool hidden = false,
  }) async {
    connects.add((ssid, password, security));
    if (connectProblem == null && joins) {
      state = WifiState(connected: true, ssid: ssid, level: 3, validated: true);
    }
    return connectProblem;
  }

  @override
  Future<String?> forget(String ssid, {bool confirm = false}) async {
    forgets.add((ssid, confirm));
    return forgetProblem;
  }
}

const offline = WifiState(connected: false, ssid: '', level: 0, validated: false);
const online = WifiState(connected: true, ssid: 'Loja', level: 4, validated: true);

WifiNetwork net(String ssid, {String security = 'wpa2', bool saved = false, bool connected = false}) =>
    WifiNetwork(ssid: ssid, level: 3, security: security, saved: saved, connected: connected);

void main() {
  Widget page(FakeWifi f, {VoidCallback? onOnline}) => MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: WifiSection(
          channel: f,
          onOnline: onOnline,
          canScan: false,
          refresh: const Duration(seconds: 1),
          joinWait: const Duration(seconds: 6),
        ),
      ),
    ),
  );

  testWidgets('no FreeKiosk answer: says it is managed outside, and the wizard step passes by itself', (tester) async {
    var passed = 0;
    await tester.pumpWidget(page(FakeWifi(), onOnline: () => passed++));
    await tester.pump();
    expect(find.textContaining('gerenciado fora do app'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(passed, 1, reason: 'once, not on every refresh');
  });

  testWidgets('already online: the wizard step passes by itself', (tester) async {
    var passed = 0;
    await tester.pumpWidget(
      page(
        FakeWifi(state: online, networks: [net('Loja', connected: true)]),
        onOnline: () => passed++,
      ),
    );
    await tester.pump();
    expect(passed, 1);
    expect(find.text('Conectado a Loja'), findsOneWidget);
  });

  testWidgets('offline in the wizard: networks listed, Continue locked until connected', (tester) async {
    var passed = 0;
    final f = FakeWifi(
      state: offline,
      networks: [
        net('Loja'),
        net('Cafe', security: 'open'),
        net('Corp', security: 'unsupported'),
      ],
    );
    await tester.pumpWidget(page(f, onOnline: () => passed++));
    await tester.pump();
    expect(passed, 0);
    expect(find.text('Sem Wi-Fi conectado'), findsOneWidget);
    expect(find.text('Corp'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Continuar')).onPressed, isNull);

    // a secured network asks for a password of 8..63 characters
    await tester.tap(find.text('Loja'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'curta');
    await tester.pump();
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Conectar')).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'segredo123');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Conectar'));
    await tester.pump();
    expect(f.connects, [('Loja', 'segredo123', 'wpa2')]);

    // the page keeps watching until the till has joined, then Continue unlocks (and the step does not jump by itself)
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Conectado a Loja.'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Continuar')).onPressed, isNotNull);
  });

  testWidgets('an open network needs no password', (tester) async {
    final f = FakeWifi(
      state: offline,
      networks: [net('Cafe', security: 'open')],
    );
    await tester.pumpWidget(page(f));
    await tester.pump();
    await tester.tap(find.text('Cafe'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Conectar'));
    await tester.pump();
    expect(f.connects, [('Cafe', '', 'open')]);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('FreeKiosk refusing the connection shows why, and nothing stays "connecting"', (tester) async {
    final f = FakeWifi(state: offline, networks: [net('Loja')])..connectProblem = 'Android refused the network';
    await tester.pumpWidget(page(f));
    await tester.pump();
    await tester.tap(find.text('Loja'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'segredo123');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Conectar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400)); // the dialog's exit animation
    expect(find.textContaining('Android refused the network'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('a wrong password: after the wait it says so (FreeKiosk restores the old network)', (tester) async {
    final f = FakeWifi(state: offline, networks: [net('Loja')])..joins = false;
    await tester.pumpWidget(page(f));
    await tester.pump();
    await tester.tap(find.text('Loja'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'errada123');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Conectar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400)); // the dialog's exit animation
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 2));
    }
    expect(find.textContaining('Confira a senha'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('forgetting the connected network passes confirm; a saved one does not need it', (tester) async {
    final f = FakeWifi(
      state: online,
      networks: [net('Loja', connected: true, saved: true), net('Antiga', saved: true)],
    );
    await tester.pumpWidget(page(f));
    await tester.pump();
    await tester.tap(find.text('Loja'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Esquecer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Antiga'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Esquecer'));
    await tester.pumpAndSettle();
    expect(f.forgets, [('Loja', true), ('Antiga', false)]);
  });

  testWidgets('FreeKiosk failing to scan shows why instead of an empty list, and Procurar redes asks again', (
    tester,
  ) async {
    final f = FakeWifi(state: offline, networks: [net('Loja')])..scanProblem = 'UID 10125 has no location permission';
    await tester.pumpWidget(page(f));
    await tester.pump();
    expect(find.textContaining('Não deu para ler o Wi-Fi: UID 10125 has no location permission'), findsOneWidget);
    expect(find.textContaining('gerenciado fora do app'), findsNothing);
    final before = f.scans;
    f.scanProblem = null;
    await tester.tap(find.text('Procurar redes'));
    await tester.pump();
    expect(f.scans, before + 1);
    expect(find.text('Loja'), findsOneWidget);
    expect(find.textContaining('Não deu para ler'), findsNothing, reason: 'cleared once it works');
  });

  testWidgets('a network the till cannot join says so instead of opening a dialog', (tester) async {
    await tester.pumpWidget(
      page(
        FakeWifi(
          state: offline,
          networks: [net('Corp', security: 'unsupported')],
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Corp'));
    await tester.pumpAndSettle();
    expect(find.textContaining('não são suportadas'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });
}
