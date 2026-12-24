import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'ui/l10n.dart';
import 'ui/theme.dart';
import 'ui/widgets.dart';

/// Decides which camera detections become a scan. The camera reports the same label many times a second:
/// a code is taken once, again only after it left the view for [absent] (a second unit of the same item),
/// and never while the previous code is still being handled (a registration dialog can stay open for minutes).
class ScanGate {
  ScanGate({this.absent = const Duration(milliseconds: 1500)}); // longer than an autofocus/glare gap
  final Duration absent;
  String? _last;
  DateTime? _lastSeen;
  bool _busy = false;

  bool get busy => _busy;

  /// True when [code] seen at [now] must be handled; the caller then owes a [done].
  bool accept(String code, DateTime now) {
    final stillInView = code == _last && _lastSeen != null && now.difference(_lastSeen!) < absent;
    if (code == _last) _lastSeen = now;
    if (_busy || stillInView) return false;
    _busy = true;
    _last = code;
    _lastSeen = now;
    return true;
  }

  void done() => _busy = false;
}

/// What the till did with a scanned code; shown to the operator as the confirmation ([ok] false = nothing was added).
typedef ScanOutcome = ({String text, bool ok});

/// Camera barcode scanner for phones/handhelds. Stays open so several items can be scanned in a row;
/// every code goes through [onCode] (the till's own queue: scale labels, unknown-code registration, PLU rules).
class ScanPage extends StatefulWidget {
  const ScanPage({super.key, required this.onCode, required this.status, this.previewForTest});
  final Future<ScanOutcome?> Function(String code) onCode; // null: nothing to confirm (registration cancelled)
  final String Function() status; // cart total, read after each code

  /// Stands in for the camera preview in widget tests; gets the function a detection would call.
  @visibleForTesting
  final Widget Function(void Function(String code) detected)? previewForTest;

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  // ponytail: ML Kit reports an EAN-13 starting with 0 as UPC-A (12 digits); add a 0-prefix retry if such a SKU shows up
  final _controller = MobileScannerController(
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.qrCode,
    ],
  );
  final _gate = ScanGate();
  String _last = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _detect(BarcodeCapture capture) {
    final code = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
    if (code != null) _scanned(code);
  }

  /// The operator must see that the code was read: vibration + a window that waits for OK (the gate stays busy
  /// meanwhile, so the camera cannot scan the next item behind it).
  Future<void> _scanned(String code) async {
    if (!_gate.accept(code, DateTime.now())) return;
    setState(() => _last = code);
    try {
      final outcome = await widget.onCode(code);
      if (outcome != null && mounted) await _confirm(outcome);
    } finally {
      _gate.done();
      if (mounted) setState(() {});
    }
  }

  Future<void> _confirm(ScanOutcome o) {
    HapticFeedback.vibrate();
    SystemSound.play(SystemSoundType.click);
    final scheme = Theme.of(context).colorScheme;
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: Icon(
          o.ok ? Icons.check_circle : Icons.error_outline,
          size: 64,
          color: o.ok ? Colors.green : scheme.error,
        ),
        title: Text(o.text, textAlign: TextAlign.center),
        content: Text(widget.status(), textAlign: TextAlign.center),
        actions: [FilledButton(autofocus: true, onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, t = Theme.of(context).textTheme;
    const white = TextStyle(color: Colors.white);
    // back/Concluir wait for the code in flight: a late dialog or cart change must not land on a closed page
    return PopScope(
      canPop: !_gate.busy,
      child: Scaffold(
        backgroundColor: Palette.tile,
        appBar: AppBar(
          backgroundColor: Palette.tile,
          foregroundColor: Colors.white,
          titleTextStyle: t.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          title: Text(l.scanTitle),
          actions: [
            IconButton(tooltip: l.torch, icon: const Icon(Icons.flashlight_on), onPressed: _controller.toggleTorch),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: CameraFrame(
                  hint: l.scanHint,
                  child:
                      widget.previewForTest?.call(_scanned) ??
                      MobileScanner(
                        controller: _controller,
                        onDetect: _detect,
                        errorBuilder: (_, e) => Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l.scanCameraOff(e.errorCode.name),
                                  textAlign: TextAlign.center,
                                  style: t.titleMedium?.merge(white),
                                ),
                                TextButton(onPressed: _controller.start, child: Text(l.tryAgain)),
                              ],
                            ),
                          ),
                        ),
                      ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(widget.status(), style: t.titleMedium?.merge(white).merge(tabular)),
                  if (_last.isNotEmpty) Text(l.lastCode(_last), style: t.bodySmall?.copyWith(color: Colors.white70)),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _gate.busy ? null : () => Navigator.pop(context), child: Text(l.scanDone)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
