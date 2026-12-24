// The screen that switches OFF when nobody touches the till (setting `screen.timeout`, seconds; 0 = never). The owner picks
// the value in Ajustes or from the store panel. Android does the sleeping, so the panel and backlight really go off and the
// power button wakes it: FreeKiosk (Device Owner) writes the value as the system `screen_off_timeout` (the PDV may not),
// and while money is pending or a page, dialog or payment screen is open the PDV holds FLAG_KEEP_SCREEN_ON so a customer
// reading a QR is never put to sleep. A touch or a scanner key counts as activity for Android itself.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'db.dart';

/// Seconds of quiet before the screen turns off; 0 = never turns off.
final screenTimeout = ValueNotifier<int>(0);

const screenTimeouts = [0, 30, 60, 300];

int _parse(String v) {
  final n = int.tryParse(v) ?? 0;
  return screenTimeouts.contains(n) ? n : 0;
}

Future<void> loadScreenTimeout(AppDb db) async => screenTimeout.value = _parse(await db.setting('screen.timeout', '0'));

Future<void> saveScreenTimeout(AppDb db, int seconds) async {
  if (!screenTimeouts.contains(seconds)) throw ArgumentError.value(seconds, 'seconds');
  await db.setSetting('screen.timeout', '$seconds');
  screenTimeout.value = seconds;
}

/// The two things only Android can do, through MainActivity ("ibirapay/screen").
abstract class ScreenChannel {
  /// Ask FreeKiosk to set the system screen-off timeout. True = FreeKiosk applied it.
  Future<bool> setTimeout(int seconds);

  /// Hold (or release) FLAG_KEEP_SCREEN_ON on the PDV's window.
  Future<void> keepOn(bool on);
}

class PlatformScreen implements ScreenChannel {
  const PlatformScreen([this._channel = const MethodChannel('ibirapay/screen')]);
  final MethodChannel _channel;

  @override
  Future<bool> setTimeout(int seconds) async {
    try {
      return await _channel.invokeMethod<bool>('timeout', seconds) ?? false;
    } catch (_) {
      return false; // FreeKiosk absent or an older build: the till just keeps the screen it has
    }
  }

  @override
  Future<void> keepOn(bool on) async {
    try {
      await _channel.invokeMethod<void>('keepOn', on);
    } catch (_) {}
  }
}

/// Wraps the whole app, like [UpdateGuard]. [safeToSleep] is asked every [every] while a timeout is set.
class ScreenSleep extends StatefulWidget {
  const ScreenSleep({
    super.key,
    required this.child,
    required this.safeToSleep,
    this.channel = const PlatformScreen(),
    this.every = const Duration(seconds: 5),
  });
  final Widget child;
  final Future<bool> Function() safeToSleep;
  final ScreenChannel channel;
  final Duration every;

  @override
  State<ScreenSleep> createState() => _ScreenSleepState();
}

class _ScreenSleepState extends State<ScreenSleep> {
  Timer? _timer;
  int? _applied; // the timeout FreeKiosk accepted; retried every tick until it does (FreeKiosk may start after us)
  var _keeping = false;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.every, (_) => _sync());
    _sync();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _sync() async {
    if (_busy) return;
    _busy = true;
    try {
      final limit = screenTimeout.value;
      if (_applied != limit && await widget.channel.setTimeout(limit)) _applied = limit;
      // asked every tick, well inside the shortest timeout (30 s), so the flag is up before Android would sleep
      final keep = limit != 0 && !await widget.safeToSleep();
      if (keep != _keeping && mounted) {
        _keeping = keep;
        await widget.channel.keepOn(keep);
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
