import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/ln_state.dart' show resetLnIssueLockForTest;
import 'package:ibirapay_pdv/secret_store.dart';
import 'package:ibirapay_pdv/settings_page.dart';
import 'package:ibirapay_pdv/ui/theme.dart';
import 'package:ibirapay_pdv/ui/widgets.dart';
import 'package:ibirapay_pdv/wallet.dart';

/// The first-run wizard at the MHT-M3 size (320x569 dp) and at desktop: it renders without overflow, and it does not
/// move past a step until that step is saved. Drift and the file store run on real async I/O, so waits go through runAsync.
void main() {
  const sizes = {'MHT-M3': (Size(720, 1280), 2.25), 'desktop': (Size(1366, 768), 1.0)};
  late AppDb db;

  setUp(() async {
    resetLnIssueLockForTest(); // a previous test's fake-async zone is gone: start each app with a clean chain
    db = AppDb(NativeDatabase.memory());
    await db.setSetting('app.locale', 'pt');
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> until(WidgetTester tester, Finder f) async {
    for (var i = 0; i < 100 && f.evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(f, findsOneWidget);
  }

  /// The M3 screen is shorter than the section: scroll the button into view before the tap.
  Future<void> tapSave(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Salvar e continuar'));
    await tester.tap(find.text('Salvar e continuar'));
  }

  for (final entry in sizes.entries) {
    testWidgets('the bank step fits the ${entry.key} screen', (tester) async {
      tester.view.physicalSize = entry.value.$1;
      tester.view.devicePixelRatio = entry.value.$2;
      addTearDown(tester.view.reset);
      // passing Lightning writes the secret store, whose paths must resolve in-test
      final dir = Directory.systemTemp.createTempSync('pdv_wizard');
      addTearDown(() => dir.deleteSync(recursive: true));
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (call) async => call.method == 'getApplicationSupportDirectory' ? dir.path : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: SetupWizard(db: db, onDone: () {}, showWelcome: false),
        ),
      );
      // walk to the bank, the densest step: Carteira accepts the shop's own wallets, Lightning accepts none
      await until(tester, find.text('Usar minhas próprias carteiras'));
      await tester.ensureVisible(find.text('Usar minhas próprias carteiras'));
      await tester.tap(find.text('Usar minhas próprias carteiras'));
      await tester.pump();
      await tapSave(tester);
      await until(tester, find.text('Nenhum (só os outros trilhos)'));
      await tester.ensureVisible(find.text('Nenhum (só os outros trilhos)'));
      await tester.tap(find.text('Nenhum (só os outros trilhos)'));
      await tester.pump();
      await tapSave(tester);
      // the phone shows the step in the app bar, a wide window in the step list on the left
      await until(
        tester,
        entry.value.$1.width >= 900 ? find.text('Cartão') : find.text('Configuração inicial 4/6: Banco'),
      );
      expect(tester.takeException(), isNull, reason: 'a RenderFlex overflow would be reported here');
      expect(find.text('Mercado Pago'), findsNWidgets(2), reason: 'Pix and card both offer Mercado Pago');
    });
  }

  testWidgets('the Lightning step cannot be passed without a choice', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: SetupWizard(db: db, onDone: () {}, showWelcome: false),
      ),
    );
    await until(tester, find.text('Configuração inicial 2/6: Carteira'));

    // Carteira: nothing chosen is refused; the shop's own wallets is a choice
    await tapSave(tester);
    await until(tester, find.textContaining('Gere ou restaure a carteira'));
    await tester.ensureVisible(find.text('Usar minhas próprias carteiras'));
    await tester.tap(find.text('Usar minhas próprias carteiras'));
    await tester.pump();
    await tapSave(tester);
    await until(tester, find.text('Configuração inicial 3/6: Lightning'));

    // Lightning: nothing picked, so the save is refused and the step stays.
    await tapSave(tester);
    await until(tester, find.textContaining('ainda não está disponível'));
    expect(find.text('Configuração inicial 3/6: Lightning'), findsOneWidget);
  });

  testWidgets('the wizard opens on the ibirapay welcome screen; Começar starts the steps', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: SetupWizard(db: db, onDone: () {}),
      ),
    );
    await until(tester, find.byKey(const ValueKey('welcome')));
    expect(find.byType(LogoTile), findsOneWidget);
    expect(find.byType(Wordmark), findsOneWidget);
    expect(find.textContaining('Configuração inicial'), findsNothing, reason: 'no step before the welcome');
    // "ibira" in the ink colour, "pay" in the brand green, as on ibirapay.com
    final text = tester.widget<Text>(find.descendant(of: find.byType(Wordmark), matching: find.byType(Text)));
    final spans = (text.textSpan! as TextSpan).children!.cast<TextSpan>();
    expect([spans[0].text, spans[1].text], ['ibira', 'pay']);
    expect(spans[0].style?.color, isNull, reason: 'inherits the ink colour of the wordmark');
    expect(spans[1].style?.color, Palette.brand);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Começar'));
    await until(tester, find.text('Configuração inicial 2/6: Carteira'));
  });

  testWidgets('Redes has no pdvk_ field: the key only comes from activating with the panel code', (tester) async {
    final dir = await tester.runAsync(() => Directory.systemTemp.createTemp('networks'));
    addTearDown(() => dir!.delete(recursive: true));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: NetworksSection(db: db, store: SecretStore.dir(dir!), action: 'Salvar', onSaved: () {}),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Relay: chave pdvk_'), findsNothing);
    expect(find.textContaining('pdvk_'), findsNothing);
    expect(find.textContaining('Aparelhos > Adicionar aparelho'), findsOneWidget);
    expect(
      find.text('Ativar este aparelho com código'),
      findsOneWidget,
      reason: 'the activation button, while no key is stored',
    );
  });

  testWidgets('the wizard goes back a step; the Wi-Fi step does not push the owner forward again', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: SetupWizard(db: db, onDone: () {}, showWelcome: false),
      ),
    );
    // no FreeKiosk here: the Wi-Fi step passes by itself and lands on Carteira, which has a Back arrow
    await until(tester, find.text('Configuração inicial 2/6: Carteira'));
    expect(find.byTooltip('Voltar'), findsOneWidget);

    await tester.tap(find.byTooltip('Voltar'));
    await until(tester, find.text('Configuração inicial 1/6: Wi-Fi'));
    await until(tester, find.textContaining('gerenciado fora do app'));
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Configuração inicial 1/6: Wi-Fi'), findsOneWidget, reason: 'came back: no auto-pass');
    expect(find.byTooltip('Voltar'), findsNothing, reason: 'nothing before the first step');

    await tester.tap(find.text('Salvar e continuar'));
    await until(tester, find.text('Configuração inicial 2/6: Carteira'));
  });

  testWidgets('a till that already has a PIN asks for it before showing the wizard', (tester) async {
    await tester.runAsync(() => db.setSetting('app.pin', r'argon2id$c2FsdA==$aGFzaA=='));
    await tester.pumpWidget(
      MaterialApp(
        home: SetupWizard(db: db, onDone: () {}, showWelcome: false),
      ),
    );
    await until(tester, find.text('Digite o PIN para continuar'));
    expect(find.text('Configuração inicial 2/6: Carteira'), findsNothing, reason: 'no section before the PIN');
  });

  testWidgets('a till without a PIN never lets the gear create one: settings stay closed', (tester) async {
    bool? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => opened = await requirePin(context, db),
            child: const Text('engrenagem'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('engrenagem'));
    await until(tester, find.text('Este caixa não tem PIN'));
    expect(find.text('PIN'), findsNothing, reason: 'no PIN field: nothing to create');
    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();
    expect(opened, isFalse);
  });

  testWidgets('a new Spark seed on the M3: words, then the paper check refuses wrong words, then the passphrase', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    final tmp = Directory.systemTemp.createTempSync('pdv_seed_ui');
    addTearDown(() => tmp.deleteSync(recursive: true));
    await tester.runAsync(() => db.setSetting('ln.backend', 'spark'));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: LightningSection(db: db, store: SecretStore.dir(tmp), action: 'Salvar', onSaved: () {}),
          ),
        ),
      ),
    );
    await until(tester, find.text('Gerar seed nova'));
    await tester.tap(find.text('Gerar seed nova'));
    await until(tester, find.text('Seed nova: anote no papel'));
    expect(tester.takeException(), isNull, reason: 'a RenderFlex overflow would be reported here');

    final words = <int, String>{};
    for (final t in tester.widgetList<Text>(find.textContaining(RegExp(r'^\d+\. [a-z]+$')))) {
      final m = RegExp(r'^(\d+)\. ([a-z]+)$').firstMatch(t.data!)!;
      words[int.parse(m.group(1)!)] = m.group(2)!;
    }
    expect(words.keys.toList()..sort(), List.generate(12, (i) => i + 1));

    final inDialog = find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField));
    await tester.tap(find.text('Já anotei'));
    await until(tester, find.text('Confira o papel'));
    expect(inDialog, findsNWidgets(3));
    final asked = [
      for (final f in tester.widgetList<TextField>(inDialog)) int.parse(f.decoration!.labelText!.split(' ').last),
    ];

    // one word wrong: refused, still on the check
    for (var i = 0; i < 3; i++) {
      final w = words[asked[i]]!;
      await tester.enterText(inDialog.at(i), i == 2 ? (w == 'zoo' ? 'abandon' : 'zoo') : w);
    }
    await tester.tap(find.text('Conferir'));
    await tester.pump();
    expect(find.textContaining('não conferem'), findsOneWidget);
    expect(find.text('Confira o papel'), findsOneWidget);

    await tester.enterText(inDialog.at(2), words[asked[2]]!);
    await tester.tap(find.text('Conferir'));
    await until(tester, find.text('Senha do arquivo de backup'));
    expect(tester.takeException(), isNull);

    // a short passphrase is refused before any file is written
    await tester.enterText(inDialog.at(0), 'curta');
    await tester.enterText(inDialog.at(1), 'curta');
    await tester.tap(find.text('Gravar backup'));
    await tester.pump();
    expect(find.textContaining('12 caracteres'), findsWidgets);
    await tester.tap(find.text('Voltar'));
    await until(tester, find.text('Confira o papel'));
  });

  group('the one 12-word wallet', () {
    const phrase = 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';

    Future<Directory> tmpDir(WidgetTester tester) async {
      final dir = (await tester.runAsync(() => Directory.systemTemp.createTemp('wallet')))!;
      addTearDown(() => dir.delete(recursive: true));
      return dir;
    }

    testWidgets('typed words derive the wallet; the step then shows the Spark key and both addresses', (tester) async {
      final draft = WalletDraft();
      var saved = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: WalletSection(draft: draft, action: 'Salvar', onSaved: () => saved = true),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), phrase);
      await tester.tap(find.text('Salvar'));
      await until(tester, find.text('Carteira criada'));
      expect(saved, isTrue);
      expect(draft.wallet!.polygon, '0x9858EfFD232B4033E47d90003D41EC34EcaEda94');
      expect(find.text('0x9858…da94'), findsOneWidget);
      expect(find.text('HAgk14…Kpqk'), findsOneWidget);
      expect(find.textContaining('guarda só a chave do Spark'), findsOneWidget);
      // the words are not on screen or kept: only the derived key
      expect(find.textContaining('abandon'), findsNothing);
      expect(draft.wallet!.sparkCredential, startsWith('entropy:'));
      // and the Liquid address the Lightning step will store for DePix (docs/LIQUID-ADDRESS.md)
      expect(
        draft.wallet!.liquid,
        'lq1qqvxk052kf3qtkxmrakx50a9gc3smqad2ync54hzntjt980kfej9kkfe0247rp5h4yzmdftsahhw64uy8pzfe7cpg4fgykm7cv',
      );
    });

    testWidgets('bad words are refused in words and nothing is derived', (tester) async {
      final draft = WalletDraft();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: WalletSection(draft: draft, action: 'Salvar', onSaved: () {}),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), phrase.replaceFirst('about', 'abandon'));
      await tester.tap(find.text('Salvar'));
      await until(tester, find.textContaining('não conferem'));
      expect(draft.wallet, isNull);
    });

    testWidgets('Lightning with the wallet does not ask for a seed; Redes shows the addresses, not fields', (
      tester,
    ) async {
      final w = await tester.runAsync(() => deriveWallet(phrase.split(' ')));
      final dir = await tmpDir(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  LightningSection(db: db, store: SecretStore.dir(dir), action: 'Salvar', onSaved: () {}, wallet: w),
                  NetworksSection(db: db, store: SecretStore.dir(dir), action: 'Salvar', onSaved: () {}, wallet: w),
                ],
              ),
            ),
          ),
        ),
      );
      await until(tester, find.text('O Spark usa a carteira de 12 palavras do passo anterior.'));
      expect(find.text('Gerar seed nova'), findsNothing);
      expect(find.text('ou digite a seed (12 ou 24 palavras)'), findsNothing);
      expect(find.text('da carteira'), findsNWidgets(2));
      expect(find.text('Polygon: endereço 0x (USDT/USDC)'), findsNothing);
    });
  });

  testWidgets('a wide window shows the six steps on the left and the sign-up line on the welcome', (tester) async {
    tester.view.physicalSize = const Size(1366, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: SetupWizard(db: db, onDone: () {}),
      ),
    );
    await until(tester, find.byKey(const ValueKey('welcome')));
    expect(find.textContaining('Você ainda não tem cadastro na ibirapay?'), findsOneWidget);
    expect(find.text('Acesse aqui'), findsOneWidget);
    expect(find.text('ibirapay.com/cadastro'), findsOneWidget);
    await tester.tap(find.text('Começar'));
    await until(tester, find.byKey(const ValueKey('step-5')));
    expect([for (var i = 0; i < 6; i++) tester.any(find.byKey(ValueKey('step-$i')))], everyElement(isTrue));
    expect(tester.takeException(), isNull);
  });
}
