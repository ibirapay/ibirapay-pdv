// Wi-Fi from inside the app. The till runs in lock-task, where Android Settings cannot open, so FreeKiosk (Device Owner)
// does the work through its content provider and this file only asks (MainActivity channel "ibirapay/wifi"). A FreeKiosk
// that is absent or older than 1.2.35 answers nothing: [WifiChannel.status] is then null and the page says Wi-Fi is
// managed outside the app.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'qr_scan_page.dart';
import 'qr_values.dart';

class WifiNetwork {
  const WifiNetwork({
    required this.ssid,
    required this.level,
    required this.security,
    required this.saved,
    required this.connected,
  });
  final String ssid;
  final int level; // 0..4 bars
  final String security; // open | wpa2 | wpa3 | unsupported
  final bool saved, connected;

  bool get joinable => security != 'unsupported';
}

class WifiState {
  const WifiState({required this.connected, required this.ssid, required this.level, required this.validated});
  final bool connected;
  final String ssid;
  final int level;
  final bool validated; // Android reached the internet through it

  bool get online => connected && validated;
}

/// FreeKiosk answered, but refused or failed; [message] says why.
class WifiProblem implements Exception {
  const WifiProblem(this.message);
  final String message;

  @override
  String toString() => message;
}

abstract class WifiChannel {
  /// The current connection, or null when FreeKiosk cannot be asked. Throws [WifiProblem] when it answered with an error.
  Future<WifiState?> status();

  /// The networks in range, strongest first (the connected one on top), or null when FreeKiosk cannot be asked. Throws
  /// [WifiProblem] when it answered with an error.
  Future<List<WifiNetwork>?> scan();

  /// Joins the network. Null = FreeKiosk started it (watch [status]); else why not.
  Future<String?> connect({
    required String ssid,
    required String password,
    required String security,
    bool hidden = false,
  });

  /// Removes a saved network. Null = done; else why not. The connected one needs [confirm].
  Future<String?> forget(String ssid, {bool confirm = false});
}

class PlatformWifi implements WifiChannel {
  const PlatformWifi([this._channel = const MethodChannel('ibirapay/wifi')]);
  final MethodChannel _channel;

  Future<Map<String, Object?>?> _call(String method, [Object? args]) async {
    try {
      return await _channel.invokeMapMethod<String, Object?>(method, args);
    } catch (_) {
      return null;
    }
  }

  // an old FreeKiosk answers {error: unknown method …}: the same as no answer; any other error is a problem to show
  Map<String, Object?>? _answer(Map<String, Object?>? r) {
    if (r == null || (r['error'] as String?)?.startsWith('unknown method') == true) return null;
    final error = r['error'] as String?;
    if (error != null) throw WifiProblem(error);
    return r;
  }

  @override
  Future<WifiState?> status() async {
    final r = _answer(await _call('status'));
    if (r == null) return null;
    return WifiState(
      connected: r['connected'] == true,
      ssid: r['ssid'] as String? ?? '',
      level: (r['level'] as num?)?.toInt() ?? 0,
      validated: r['validated'] == true,
    );
  }

  @override
  Future<List<WifiNetwork>?> scan() async {
    final r = _answer(await _call('scan'));
    if (r == null) return null;
    return [
      for (final n in (r['networks'] as List?) ?? const [])
        if (n is Map)
          WifiNetwork(
            ssid: n['ssid'] as String? ?? '',
            level: (n['level'] as num?)?.toInt() ?? 0,
            security: n['security'] as String? ?? 'unsupported',
            saved: n['saved'] == true,
            connected: n['connected'] == true,
          ),
    ];
  }

  @override
  Future<String?> connect({
    required String ssid,
    required String password,
    required String security,
    bool hidden = false,
  }) async {
    final r = await _call('connect', {'ssid': ssid, 'password': password, 'security': security, 'hidden': hidden});
    if (r != null && r['started'] == true) return null;
    return (r?['error'] as String?) ?? 'o FreeKiosk não respondeu';
  }

  @override
  Future<String?> forget(String ssid, {bool confirm = false}) async {
    final r = await _call('forget', {'ssid': ssid, 'confirm': confirm});
    if (r != null && r['forgotten'] == true) return null;
    return (r?['error'] as String?) ?? 'não consegui esquecer a rede';
  }
}

/// The Wi-Fi page: where the till is connected, the networks in range, join with a password or a Wi-Fi QR, forget.
/// In the first-run wizard [onOnline] is set: the step passes by itself when the till is already online (or Wi-Fi cannot
/// be managed here), and otherwise offers "continue" once it is.
class WifiSection extends StatefulWidget {
  const WifiSection({
    super.key,
    this.channel = const PlatformWifi(),
    this.onOnline,
    this.autoPass = true,
    this.continueLabel = 'Continuar',
    this.canScan,
    this.refresh = const Duration(seconds: 4),
    this.joinWait = const Duration(seconds: 40),
  });
  final WifiChannel channel;
  final VoidCallback? onOnline;

  /// False when the owner came back to this step: it then waits for "continue" instead of moving on again.
  final bool autoPass;
  final String continueLabel;
  final bool? canScan;
  final Duration refresh;

  /// FreeKiosk gives up and restores the previous network after 25 s; this is how long the page keeps watching.
  final Duration joinWait;

  @override
  State<WifiSection> createState() => _WifiSectionState();
}

class _WifiSectionState extends State<WifiSection> {
  Timer? _timer;
  WifiState? _state;
  List<WifiNetwork> _networks = const [];
  var _loaded = false;
  var _unavailable = false;
  var _passed = false;
  String? _problem; // what FreeKiosk said when it could not read the Wi-Fi
  String? _target; // the network being joined
  String? _message;
  var _error = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.refresh, (_) => _refresh());
    _refresh();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    WifiState? st;
    List<WifiNetwork>? list;
    String? problem;
    try {
      st = await widget.channel.status();
      list = st == null ? null : await widget.channel.scan();
    } on WifiProblem catch (e) {
      problem = e.message;
    }
    if (!mounted) return;
    setState(() {
      _loaded = true;
      _unavailable = st == null && problem == null;
      _problem = problem;
      if (st != null) _state = st;
      if (list != null) _networks = list;
    });
    if (st != null && _target != null && st.connected && st.ssid == _target) {
      setState(() {
        _message = 'Conectado a $_target.';
        _error = false;
        _target = null;
      });
    }
    if (!_passed && widget.autoPass && (st == null || st.online) && widget.onOnline != null) {
      _passed = true;
      widget.onOnline!();
    }
  }

  void _say(String text, {bool error = false}) => setState(() {
    _message = text;
    _error = error;
  });

  Future<void> _join(String ssid, String password, String security, {bool hidden = false}) async {
    setState(() => _target = ssid);
    _say('Conectando a $ssid…');
    final problem = await widget.channel.connect(ssid: ssid, password: password, security: security, hidden: hidden);
    if (!mounted) return;
    if (problem != null) {
      setState(() => _target = null);
      return _say('Não deu para conectar: $problem', error: true);
    }
    // counted in steps, not by the wall clock: a fresh till's clock jumps when NTP first corrects it
    const step = Duration(seconds: 2);
    for (var waited = Duration.zero; waited < widget.joinWait && mounted && _target == ssid; waited += step) {
      await Future<void>.delayed(step);
      if (mounted && _target == ssid) await _refresh();
    }
    if (mounted && _target == ssid) {
      setState(() => _target = null);
      _say('Não conectou a $ssid. Confira a senha: a rede anterior foi restaurada.', error: true);
    }
  }

  Future<void> _pick(WifiNetwork n) async {
    if (!n.joinable) return _say('Redes corporativas (EAP), WEP ou OWE não são suportadas.', error: true);
    final choice = await showDialog<_Choice>(
      context: context,
      builder: (_) => _NetworkDialog(network: n),
    );
    if (choice == null || !mounted) return;
    if (choice.forget) {
      final problem = await widget.channel.forget(n.ssid, confirm: n.connected);
      if (!mounted) return;
      _say(problem ?? 'Rede ${n.ssid} esquecida.', error: problem != null);
      return _refresh();
    }
    await _join(n.ssid, choice.password, n.security);
  }

  Future<void> _scanQr() async {
    final w = await Navigator.push<WifiQr>(
      context,
      MaterialPageRoute(
        builder: (_) => QrScanPage<WifiQr>(title: 'Ler QR do Wi-Fi', accept: wifiFromQr),
      ),
    );
    if (w == null || !mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Conectar a esta rede?'),
        content: Text(w.ssid),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Conectar')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final security = switch (w.security) {
      WifiSecurity.open => 'open',
      WifiSecurity.wpa2 => 'wpa2',
      WifiSecurity.wpa3 => 'wpa3',
    };
    await _join(w.ssid, w.password, security, hidden: w.hidden);
  }

  IconData _bars(int level) => level >= 3 ? Icons.wifi : (level == 2 ? Icons.wifi_2_bar : Icons.wifi_1_bar);

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Center(
        child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()),
      );
    }
    if (_unavailable) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('O Wi-Fi deste aparelho é gerenciado fora do app.'),
          if (widget.onOnline != null) ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: widget.onOnline, child: Text(widget.continueLabel)),
          ],
        ],
      );
    }
    final st = _state;
    final scheme = Theme.of(context).colorScheme;
    final canScan = widget.canScan ?? Platform.isAndroid;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: ListTile(
            leading: Icon(st != null && st.connected ? _bars(st.level) : Icons.wifi_off),
            title: Text(st != null && st.connected ? 'Conectado a ${st.ssid}' : 'Sem Wi-Fi conectado'),
            subtitle: st != null && st.connected && !st.validated
                ? const Text('Sem acesso à internet por esta rede')
                : null,
          ),
        ),
        if (_problem != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('Não deu para ler o Wi-Fi: $_problem', style: TextStyle(color: scheme.error)),
          ),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_message!, style: _error ? TextStyle(color: scheme.error) : null),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _target != null ? null : _refresh,
          icon: const Icon(Icons.refresh),
          label: const Text('Procurar redes'),
        ),
        if (canScan) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _target != null ? null : _scanQr,
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Ler QR do Wi-Fi'),
          ),
        ],
        const SizedBox(height: 8),
        if (_target != null) const LinearProgressIndicator(),
        for (final n in _networks)
          ListTile(
            key: ValueKey('wifi-${n.ssid}'),
            enabled: _target == null,
            leading: Icon(_bars(n.level)),
            title: Text(n.ssid),
            subtitle: Text(
              [if (n.connected) 'conectada' else if (n.saved) 'salva', if (!n.joinable) 'não suportada'].join(' · '),
            ),
            trailing: n.security == 'open' ? null : const Icon(Icons.lock_outline, size: 18),
            onTap: () => _pick(n),
          ),
        if (widget.onOnline != null) ...[
          const SizedBox(height: 12),
          FilledButton(onPressed: st != null && st.online ? widget.onOnline : null, child: Text(widget.continueLabel)),
        ],
      ],
    );
  }
}

class _Choice {
  const _Choice({this.password = '', this.forget = false});
  final String password;
  final bool forget;
}

/// Password (or a plain confirmation for an open network) for one network; a saved or connected one can also be forgotten.
class _NetworkDialog extends StatefulWidget {
  const _NetworkDialog({required this.network});
  final WifiNetwork network;

  @override
  State<_NetworkDialog> createState() => _NetworkDialogState();
}

class _NetworkDialogState extends State<_NetworkDialog> {
  final _pass = TextEditingController();
  var _show = false;

  @override
  void dispose() {
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.network;
    final open = n.security == 'open';
    final short = !open && (_pass.text.length < 8 || _pass.text.length > 63);
    return AlertDialog(
      title: Text(n.ssid),
      content: open
          ? const Text('Rede aberta, sem senha.')
          : TextField(
              controller: _pass,
              autofocus: true,
              obscureText: !_show,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Senha do Wi-Fi',
                helperText: 'De 8 a 63 caracteres',
                suffixIcon: IconButton(
                  icon: Icon(_show ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _show = !_show),
                ),
              ),
            ),
      actions: [
        if (n.saved || n.connected)
          TextButton(
            onPressed: () => Navigator.pop(context, const _Choice(forget: true)),
            child: const Text('Esquecer'),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          onPressed: short ? null : () => Navigator.pop(context, _Choice(password: _pass.text)),
          child: const Text('Conectar'),
        ),
      ],
    );
  }
}
