import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/settings_page.dart';
import 'package:ibirapay_pdv/ui/l10n.dart';
import 'package:ibirapay_pdv/ui/widgets.dart';

/// The language screen before the welcome on a till that never chose a language: the three names render in their own
/// language, the pick persists to `app.locale` and recolors the whole wizard live, and a till that has a stored
/// language never sees the screen again.
void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    appLocale.value = const Locale('pt');
  });

  tearDown(() async {
    appLocale.value = const Locale('pt');
    await db.close();
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ValueListenableBuilder<Locale>(
        valueListenable: appLocale,
        builder: (context, locale, _) => MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SetupWizard(db: db, onDone: () {}),
        ),
      ),
    );
  }

  testWidgets('a till without a stored language opens on the language screen, three 88dp buttons', (tester) async {
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('language')), findsOneWidget);
    expect(find.text('Idioma · Language · Idioma'), findsOneWidget);
    expect(find.byType(LogoTile), findsOneWidget, reason: 'the ibirapay mark heads the language screen');
    expect(find.byType(Wordmark), findsOneWidget);
    for (final name in ['Português', 'English', 'Español']) {
      expect(find.text(name), findsOneWidget, reason: '$name renders in its own language');
    }
    for (final key in ['lang-pt', 'lang-en', 'lang-es']) {
      final box = tester.getSize(find.byKey(ValueKey(key)));
      expect(box.height, greaterThanOrEqualTo(88), reason: '$key is a fat M3 target');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('picking English writes app.locale and the welcome comes in English', (tester) async {
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('lang-en')));
    await tester.pumpAndSettle();
    expect(await db.setting('app.locale', ''), 'en');
    expect(appLocale.value, const Locale('en'));
    expect(find.byKey(const ValueKey('welcome')), findsOneWidget);
    expect(find.text("Let's set up this till in a few steps."), findsOneWidget);
  });

  testWidgets('the language screen comes before the welcome, and the welcome offers the language row back',
      (tester) async {
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('lang-es')));
    await tester.pumpAndSettle();
    expect(find.text('Idioma · Language · Idioma'), findsNothing);
    expect(find.byKey(const ValueKey('lang-back')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lang-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('language')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lang-pt')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('welcome')), findsOneWidget);
  });

  testWidgets('a till that already has a language never sees the screen', (tester) async {
    await db.setSetting('app.locale', 'en');
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('language')), findsNothing);
    expect(find.byKey(const ValueKey('welcome')), findsOneWidget);
  });

  testWidgets('the language screen never overflows the MHT-M3 with the FreeKiosk bar', (tester) async {
    tester.view.padding = FakeViewPadding(bottom: 28.0);
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('language')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
