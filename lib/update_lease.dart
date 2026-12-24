import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'db.dart';

// The PDV's half of the forced auto-update (FreeKiosk is the installer, see freekiosk api/AutoUpdater.kt): FreeKiosk
// only replaces this app after the PDV ACKNOWLEDGES a payment-safe moment. The PDV polls `pending` once a minute
// (which doubles as its heartbeat), and when it is safe it blocks new sales behind "Atualizando", re-checks, and asks
// FreeKiosk for a one-use 2-minute lease (`grant`). No answer from here = no update.

/// A pending payment older than this is an abandoned row (rails expire well before), not a customer at the counter.
const stalePending = Duration(hours: 2);

/// With a payment screen, dialog or settings page open the till must stay untouched this long (a customer may be
/// reading a QR); on the home screen alone, the cart counts as abandoned after [idleHome].
const idleHome = Duration(minutes: 2);
const idleRoutes = Duration(minutes: 10);

/// The pure safety rule. [routeDepth] is the navigator stack size (1 = only the home screen).
bool updateSafe({required int pendingPayments, required int routeDepth, required Duration sinceInput}) {
  if (pendingPayments > 0) return false; // any rail, any state that still waits for money
  return sinceInput >= (routeDepth <= 1 ? idleHome : idleRoutes);
}

/// Payments still waiting for a rail to confirm (Pix, Lightning, crypto, Spark), ignoring abandoned rows.
Future<int> pendingPaymentCount(AppDb db, {DateTime? now}) async {
  final since = (now ?? DateTime.now()).subtract(stalePending);
  final rows = await (db.select(
    db.payments,
  )..where((p) => p.status.equals('pending') & p.createdAt.isBiggerOrEqualValue(since))).get();
  return rows.length;
}

class UpdateOffer {
  const UpdateOffer(this.package, this.versionCode);
  final String package;
  final int versionCode;
}

abstract class UpdateLeaseChannel {
  /// The waiting update, or null (none, FreeKiosk absent, any error). Also counts as the PDV's heartbeat.
  Future<UpdateOffer?> pending();

  /// Ask for the lease. True = FreeKiosk accepted and installs now.
  Future<bool> grant();
}

/// Talks to FreeKiosk's content provider through MainActivity ("ibirapay/updates").
class PlatformUpdateLease implements UpdateLeaseChannel {
  const PlatformUpdateLease([this._channel = const MethodChannel('ibirapay/updates')]);
  final MethodChannel _channel;

  @override
  Future<UpdateOffer?> pending() async {
    try {
      final r = await _channel.invokeMapMethod<String, Object?>('pending');
      if (r == null || r['pending'] != true) return null;
      return UpdateOffer(r['package'] as String? ?? '', (r['versionCode'] as num?)?.toInt() ?? 0);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> grant() async {
    try {
      final r = await _channel.invokeMapMethod<String, Object?>('grant');
      return r?['granted'] == true;
    } catch (_) {
      return false;
    }
  }
}

/// One cycle per minute: heartbeat + offer, then the safe-moment handshake.
class UpdateCoordinator {
  UpdateCoordinator({
    required this.channel,
    required this.pendingPayments,
    required this.routeDepth,
    required this.lastInput,
    DateTime Function()? now,
    this.settle = const Duration(milliseconds: 400),
    this.blockFor = const Duration(minutes: 3),
  }) : _now = now ?? DateTime.now;

  final UpdateLeaseChannel channel;
  final Future<int> Function() pendingPayments;
  final int Function() routeDepth;
  final DateTime Function() lastInput;
  final DateTime Function() _now;

  /// Lets the "Atualizando" screen render (and a last tap land) before the final check.
  final Duration settle;

  /// The install kills this process; if it never does (withdrawn, failed) the screen must not stay forever.
  final Duration blockFor;

  /// True while new sales are blocked behind the update screen.
  final ValueNotifier<bool> blocking = ValueNotifier(false);

  Timer? _unblock;
  bool _running = false;

  Future<bool> _safe() async => updateSafe(
    pendingPayments: await pendingPayments(),
    routeDepth: routeDepth(),
    sinceInput: _now().difference(lastInput()),
  );

  Future<void> tick() async {
    if (_running || blocking.value) return;
    _running = true;
    try {
      if (await channel.pending() == null) return;
      if (!await _safe()) return;
      blocking.value = true; // new sales are refused from here on
      await Future<void>.delayed(settle);
      if (!await _safe()) {
        blocking.value = false;
        return;
      }
      if (!await channel.grant()) {
        blocking.value = false;
        return;
      }
      _unblock?.cancel();
      _unblock = Timer(blockFor, () => blocking.value = false);
    } finally {
      _running = false;
    }
  }

  void dispose() {
    _unblock?.cancel();
    blocking.dispose();
  }
}

/// Counts open routes (pages and dialogs are routes): the home screen alone is depth 1.
class RouteDepthObserver extends NavigatorObserver {
  int depth = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => depth++;
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => depth--;
  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => depth--;
}

/// Wraps the whole app: records the last tap, runs the minute timer and puts the blocking screen over everything.
///
/// Accepted limit (owner decision 10-28): only touches count as activity. A barcode scanner (it types
/// through HardwareKeyboard in till_page/payment_page) is not seen, so a scan during the update window can land in
/// an in-memory cart that the install then discards: the cashier rescans, no payment exists yet, nothing is lost
/// but the scan. Closing it needs those screens to ignore keys while [UpdateCoordinator.blocking].
class UpdateGuard extends StatefulWidget {
  const UpdateGuard({super.key, required this.child, required this.coordinator, required this.touch});
  final Widget child;
  final UpdateCoordinator coordinator;

  /// Called on every pointer down (the coordinator's [UpdateCoordinator.lastInput] reads what it stores).
  final VoidCallback touch;

  @override
  State<UpdateGuard> createState() => _UpdateGuardState();
}

class _UpdateGuardState extends State<UpdateGuard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => widget.coordinator.tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => widget.touch(),
      child: Stack(
        children: [
          widget.child,
          ValueListenableBuilder<bool>(
            valueListenable: widget.coordinator.blocking,
            builder: (context, on, _) => on
                ? PopScope(
                    canPop: false,
                    child: Material(
                      color: Colors.black87,
                      child: const SizedBox.expand(
                        child: Center(
                          child: Text(
                            'Atualizando o sistema, aguarde',
                            style: TextStyle(color: Colors.white, fontSize: 20),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
