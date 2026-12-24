import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'backup_db.dart';
import 'db.dart';
import 'drain.dart';
import 'desktop_update.dart';
import 'drain_banner.dart';
import 'error_log.dart';
import 'product_image.dart';
import 'provision.dart';
import 'receiving.dart';
import 'receiving_banner.dart';
import 'screen_sleep.dart';
import 'secret_store.dart';
import 'settings_logic.dart';
import 'shell.dart';
import 'sync.dart';
import 'settings_page.dart';
import 'ui/l10n.dart';
import 'ui/theme.dart';
import 'update_lease.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final presentFlutterError = FlutterError.onError;
  FlutterError.onError = (d) {
    logError('flutter', d.exception, d.stack);
    presentFlutterError?.call(d);
  };
  PlatformDispatcher.instance.onError = (e, st) {
    logError('uncaught', e, st);
    return false;
  };
  try {
    await initProductImages();
  } catch (_) {
    // photos are optional: the till must still start (ProductThumb shows icons, picking a photo reports the error)
  }
  // POS kiosk: hide Android's bars (the gesture pill would close the app); FreeKiosk draws battery + time
  if (Platform.isAndroid) SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  // a restore staged from Settings > Backup replaces the database now, before anything opens it
  String? restoreNotice;
  final support = await getApplicationSupportDirectory();
  final liveDb = File('${support.path}/pdv.sqlite');
  var restored = false;
  try {
    restored = await applyPendingRestore(liveDb, notice: (m) => restoreNotice = m) == RestoreResult.applied;
  } catch (e) {
    // an interrupted swap with no database left: opening now would create an EMPTY one, so stop and let the next start
    // finish the swap (the staged file is still there)
    if (!liveDb.existsSync()) {
      runApp(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Restauração interrompida ($e). Feche e abra o aplicativo de novo.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      );
      return;
    }
  }
  final db = AppDb();
  await loadLocale(db);
  await loadTillMode(db);
  await loadScreenTimeout(db);
  await db.refreshDrainView(); // a restart in the middle of a retirement shows the banner at once
  if (restoreNotice != null) await db.setSetting('restore.notice', restoreNotice!);
  if (restored) await db.resetSync(); // a restored history is a new POS for the dashboard
  await db.refreshReceivingView(); // a change waiting for the owner's PIN shows at once (a restore forgot it)
  if (Platform.isAndroid) {
    // one-shot import pushed by the provisioning tool; it reports its own result file, the till must start either way
    try {
      final dir = await getExternalStorageDirectory();
      if (dir != null) {
        const device = MethodChannel('ibirapay/device');
        Future<int> sdkInt() async => await device.invokeMethod<int>('sdkInt') ?? 0;
        await importProvision(db, SecretStore(), dir, sdkInt: sdkInt);
        await exportProvision(
          db,
          SecretStore(),
          dir,
          sdkInt: sdkInt,
        ); // after the import: answers with what was just stored
      }
    } catch (_) {}
  }
  // forced auto-update: FreeKiosk installs only after this app acknowledges a payment-safe moment (lib/update_lease.dart)
  final routes = RouteDepthObserver();
  var lastTouch = DateTime.now();
  final updates = Platform.isAndroid
      ? UpdateCoordinator(
          channel: const PlatformUpdateLease(),
          pendingPayments: () => pendingPaymentCount(db),
          routeDepth: () => routes.depth,
          lastInput: () => lastTouch,
        )
      : null;
  runApp(
    ValueListenableBuilder<Locale>(
      valueListenable: appLocale, // Ajustes > Idioma switches it live
      builder: (context, locale, _) => MaterialApp(
        title: 'IBIRAPAY Caixa',
        debugShowCheckedModeBanner: false,
        theme: appTheme(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        navigatorObservers: [routes],
        home: SetupGate(db: db),
        // FreeKiosk's battery/time bar overlays the top 28 dp of the POS screen
        builder: (context, child) {
          // while the panel retires this till, a banner says what is still open (below FreeKiosk's bar on Android)
          Widget page = Column(
            children: [
              const DrainBanner(),
              ReceivingBanner(db: db),
              // desktops keep themselves current: the app checks ibirapay.com/dl/latest.json and installs
              // through its own OS mechanism (lib/desktop_update.dart); Android uses the FreeKiosk lease above
              if (Platform.isWindows || Platform.isLinux)
                DesktopUpdateBanner(db: db, routes: routes, lastInput: () => lastTouch),
              Expanded(child: child ?? const SizedBox.shrink()),
            ],
          );
          if (Platform.isAndroid) {
            page = UpdateGuard(
              coordinator: updates!,
              touch: () => lastTouch = DateTime.now(),
              child: Padding(padding: const EdgeInsets.only(top: 28), child: page),
            );
            // Android switches the screen off when idle, but never with money pending or a page, dialog or payment open
            page = ScreenSleep(
              safeToSleep: () async => routes.depth <= 1 && await pendingPaymentCount(db) == 0,
              child: page,
            );
          }
          return page;
        },
      ),
    ),
  );
}

/// The first-run wizard until the shop finishes it (or a till configured by hand is found), then the till.
class SetupGate extends StatefulWidget {
  const SetupGate({super.key, required this.db});
  final AppDb db;

  @override
  State<SetupGate> createState() => _SetupGateState();
}

class _SetupGateState extends State<SetupGate> {
  late final Future<bool> _needed = setupNeeded(widget.db);
  bool _finished = false;

  @override
  Widget build(BuildContext context) {
    if (_finished) return AppShell(db: widget.db);
    return FutureBuilder<bool>(
      future: _needed,
      builder: (context, snap) {
        if (!snap.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        if (snap.data!) return SetupWizard(db: widget.db, onDone: () => setState(() => _finished = true));
        return AppShell(db: widget.db);
      },
    );
  }
}
