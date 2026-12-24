import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'db.dart';
import 'enroll.dart';
import 'gen/pdv.pb.dart';
import 'qr_scan_page.dart';
import 'secret_store.dart';
import 'signup.dart';
import 'ui/l10n.dart';
import 'ui/theme.dart';

/// `ibirapay://activate?v=1&relay=https://host&code=K7M29QPX`: what the panel's QR holds. Null for anything else.
({String relay, String code})? parseActivationLink(String text) {
  final uri = Uri.tryParse(text.trim());
  if (uri == null || uri.scheme != 'ibirapay' || uri.host != 'activate' || uri.queryParameters['v'] != '1') return null;
  final relay = uri.queryParameters['relay'], code = uri.queryParameters['code'];
  if (relay == null || code == null || normalizeActivationCode(code) == null) return null;
  return (relay: relay, code: code);
}

/// Ajustes > Ativar este aparelho com código. The relay's host is shown before the tap that activates: scanning a QR only fills the
/// fields, it never activates by itself.
class ActivatePage extends StatefulWidget {
  const ActivatePage({super.key, required this.db, required this.store, this.send = sendEnroll, this.canScan});
  final AppDb db;
  final SecretStore store;
  final Future<EnrollResponse> Function(String relay, EnrollRequest) send;

  /// Tests; the camera exists on Android only.
  final bool? canScan;

  @override
  State<ActivatePage> createState() => _ActivatePageState();
}

class _ActivatePageState extends State<ActivatePage> {
  final _relay = TextEditingController(), _code = TextEditingController();
  bool _busy = false, _resuming = false;
  String? _error;
  ActivationResult? _done;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _relay.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final pending = await pendingActivation(widget.store);
    if (pending != null) {
      // the last call may have reached the relay: repeat exactly that one
      _relay.text = pending['relay']!;
      _code.text = pending['code']!;
      if (mounted) setState(() => _resuming = true);
      await _go();
      return;
    }
    final url = await widget.db.setting('relay.url', '');
    if (mounted) setState(() => _relay.text = url);
  }

  Future<void> _scan() async {
    final text = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => QrScanPage(title: context.l.activateScan)),
    );
    final link = text == null ? null : parseActivationLink(text);
    if (link != null) _fill(link);
  }

  void _fill(({String relay, String code}) link) => setState(() {
    _relay.text = link.relay;
    _code.text = link.code;
    _error = null;
  });

  /// No camera on the desktop build: the panel shows the QR's link as text, and pasting it fills both fields like a scan does.
  Future<void> _paste() async {
    final link = parseActivationLink((await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '');
    if (link != null) return _fill(link);
    if (mounted) setState(() => _error = context.l.activatePasteBad);
  }

  /// A link pasted straight into either field does the same, so nobody has to hunt for the button.
  void _typed(String text) {
    final link = parseActivationLink(text);
    if (link != null) return _fill(link);
    setState(() {});
  }

  Future<void> _go() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = await activateDevice(
        widget.db,
        widget.store,
        relay: _relay.text.trim(),
        typedCode: _code.text,
        send: widget.send,
      );
      if (mounted) setState(() => _done = r);
    } on ActivationError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _resuming = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final host = Uri.tryParse(_relay.text.trim())?.host ?? '';
    final done = _done;
    // not a scroller of its own: every caller (Ajustes, the wizard) puts it inside one, where a list gets unbounded height and
    // draws nothing. The caller also pads it.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (done != null) ...[
          Text(
            l.activateDone(done.terminal, done.shop),
            key: const Key('activate-done'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(done.scope == 'sync' ? l.activateSyncOnly : ''),
        ] else ...[
          ActivateHow(scan: widget.canScan ?? Platform.isAndroid),
          const SignupLine(),
          const SizedBox(height: 8),
          if (_resuming) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(l.activateResuming)),
          TextField(
            key: const Key('activate-relay'),
            controller: _relay,
            enabled: !_busy,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(labelText: l.activateRelay),
            onChanged: _typed,
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('activate-code'),
            controller: _code,
            enabled: !_busy,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: l.activateCode),
            onChanged: _typed,
          ),
          if (host.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l.activateHost(host), key: const Key('activate-host')),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                key: const Key('activate-error'),
                style: const TextStyle(color: Palette.danger),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (widget.canScan ?? Platform.isAndroid)
                OutlinedButton.icon(
                  onPressed: _busy ? null : _scan,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: Text(l.activateScan),
                )
              else
                OutlinedButton.icon(
                  key: const Key('activate-paste'),
                  onPressed: _busy ? null : _paste,
                  icon: const Icon(Icons.content_paste),
                  label: Text(l.activatePaste),
                ),
              const Spacer(),
              FilledButton(key: const Key('activate-go'), onPressed: _busy ? null : _go, child: Text(l.activateGo)),
            ],
          ),
        ],
      ],
    );
  }
}
