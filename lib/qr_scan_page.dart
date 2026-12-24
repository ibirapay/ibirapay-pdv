import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'qr_values.dart' show QrRefused;
import 'ui/l10n.dart';

/// Reads one QR code and pops it. Android only: the Linux build has no camera plugin, so the settings screen offers the
/// paste field there instead. Without [accept] the raw text is popped; with it the page pops what [accept] returns, keeps
/// scanning (and says why) when it returns null or throws [QrRefused], so a stray QR never reaches the caller.
class QrScanPage<T> extends StatefulWidget {
  const QrScanPage({super.key, this.title, this.accept});
  final String? title;
  final T? Function(String raw)? accept;

  @override
  State<QrScanPage<T>> createState() => _QrScanPageState<T>();
}

class _QrScanPageState<T> extends State<QrScanPage<T>> {
  final _controller = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  bool _done = false;
  String? _problem;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _detect(BarcodeCapture capture) {
    if (_done) return;
    for (final b in capture.barcodes) {
      final code = b.rawValue;
      if (code == null) continue;
      final accept = widget.accept;
      if (accept == null) {
        _done = true;
        Navigator.pop(context, code);
        return;
      }
      try {
        final value = accept(code);
        if (value != null) {
          _done = true;
          Navigator.pop(context, value);
          return;
        }
        _say(context.l.qrNotRecognised);
      } on QrRefused catch (e) {
        _say(e.message);
      }
      return;
    }
  }

  void _say(String problem) {
    if (problem != _problem && mounted) setState(() => _problem = problem);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? context.l.qrScanTitle)),
      body: Stack(
        children: [
          MobileScanner(controller: _controller, onDetect: _detect),
          if (_problem != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 24,
              child: Material(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(_problem!, style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
