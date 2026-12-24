import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/settings_page.dart';
import 'package:ibirapay_pdv/shell.dart';
import 'package:ibirapay_pdv/ui/l10n.dart';
import 'package:ibirapay_pdv/ui/theme.dart';

/// Ajustes: the grouped list, the Modo do caixa and Idioma pickers, the "Em breve" fiscal row.
void main() {
  late AppDb db;
  setUp(() => db = AppDb(NativeDatabase.memory()));

  Future<void> boot(WidgetTester tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ValueListenableBuilder<Locale>(
        valueListenable: appLocale,
        builder: (context, locale, _) => MaterialApp(
          theme: appTheme(),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: SettingsPage(db: db),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> done(WidgetTester tester) async {
    tillMode.value = 'catalogo';
    appLocale.value = const Locale('pt');
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  }

  testWidgets('the groups, the fiscal row marked Em breve and not tappable, the build label', (tester) async {
    await boot(tester);
    expect(tester.takeException(), isNull);
    for (final g in ['RECEBIMENTO', 'LOJA']) {
      expect(find.text(g), findsOneWidget);
    }
    await tester.scrollUntilVisible(find.text('Impostos e nota fiscal'), 200);
    expect(find.text('Em breve'), findsOneWidget);
    final fiscal = tester.widget<ListTile>(find.widgetWithText(ListTile, 'Impostos e nota fiscal'));
    expect(fiscal.onTap, isNull); // nothing to open yet
    await done(tester);
  });

  testWidgets('Modo do caixa is saved and takes effect at once', (tester) async {
    await boot(tester);
    expect(find.text('Catálogo'), findsOneWidget); // the current mode, as the row subtitle
    await tester.tap(find.text('Modo do caixa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('POS'));
    await tester.pumpAndSettle();
    expect(tillMode.value, 'pos');
    expect(await tester.runAsync(() => db.setting('till.mode', '')), 'pos');
    expect(find.text('POS'), findsOneWidget); // the subtitle follows
    await done(tester);
  });

  testWidgets('Formas de pagamento: a switch here saves for this till and needs no save button', (tester) async {
    await boot(tester);
    await tester.scrollUntilVisible(find.text('Formas de pagamento'), 200);
    await tester.tap(find.text('Formas de pagamento'));
    await tester.pumpAndSettle();
    expect(find.byType(SwitchListTile), findsNWidgets(6)); // the rails, all visible
    await tester.tap(find.widgetWithText(SwitchListTile, 'Pix'));
    await tester.pumpAndSettle();
    expect(await tester.runAsync(() => db.setting('rails.hidden', '')), 'pix');
    await done(tester);
  });

  testWidgets('Idioma switches the whole screen live and is remembered', (tester) async {
    await boot(tester);
    await tester.scrollUntilVisible(find.text('Idioma'), 200); // below the fold on the M3
    await tester.tap(find.text('Idioma'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(appLocale.value, const Locale('en'));
    expect(await tester.runAsync(() => db.setting('app.locale', '')), 'en');
    expect(find.text('Language'), findsOneWidget); // the row now speaks English
    expect(find.text('Settings'), findsOneWidget); // the app bar title too
    await done(tester);
  });
}
