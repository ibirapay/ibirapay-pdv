// Ajustes > Painel da loja: where this device stands with the dashboard. While the owner has not confirmed it, the pairing code
// is on this screen (and only here: the relay keeps a hash); the fingerprint lets the owner compare what the panel lists.
import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'db.dart';
import 'identity.dart';
import 'payment_release.dart';
import 'qr_scan_page.dart';
import 'receiving.dart';
import 'secret_store.dart';
import 'sync.dart' show SyncPump;
import 'ui/l10n.dart';
import 'ui/theme.dart';

typedef DeviceView = ({
  String state,
  // this installation's id: the fingerprint QR carries it so the panel can tell another till's QR
  String install,
  String code,
  DateTime? expires,
  String fingerprint,
  int lateEvents,
  // `sync` = activated but not released for payments, `full` = may take payments, '' = the relay has not said
  String scope,
  // the payment-release code on screen, while the relay still holds it
  ReleaseCode? release,
  // the fingerprint of the panel key this till trusts, '' when none is pinned
  String panelKey,
  // paid DePix Pix the payer took back through MED, as the relay's reversal watch told this till
  int depixReversed,
});

/// What the screen shows, read from the settings and the secret store.
Future<DeviceView> deviceView(AppDb db, SecretStore store) async {
  final state = await db.setting('identity.state', '');
  final install = await db.setting('sync.install_id', '');
  final stored = await store.read('device.pair.code') ?? '';
  final code = state == 'candidate' && stored.startsWith('$install:') ? stored.substring(install.length + 1) : '';
  DeviceIdentity? identity;
  try {
    identity = state.isEmpty || state == 'damaged' ? null : await DeviceIdentity.load(store);
  } on DeviceKeysDamaged {
    identity = null;
  }
  return (
    state: state,
    install: install,
    code: code,
    expires: DateTime.tryParse(await db.setting('identity.pair_expires', ''))?.toLocal(),
    fingerprint: identity?.fingerprintText ?? '',
    lateEvents: int.tryParse(await db.setting('drain.late_events', '0')) ?? 0,
    scope: await db.setting('relay.scope', ''),
    release: await shownRelease(db, store),
    panelKey: await _panelKeyFingerprint(db, store),
    depixReversed: (await db.select(db.depixReversals).get()).length,
  );
}

Future<String> _panelKeyFingerprint(AppDb db, SecretStore store) async {
  final key = await pinnedPanelKey(store, await db.setting('identity.shop', ''));
  return key == null ? '' : panelKeyFingerprint(key);
}

class DeviceSection extends StatefulWidget {
  const DeviceSection({super.key, required this.db, required this.store, this.openLine = openReleaseLine});
  final AppDb db;
  final SecretStore store;

  /// How the relay line for a release request is made (tests replace it).
  final Future<ReleaseLine?> Function(AppDb db) openLine;

  @override
  State<DeviceSection> createState() => _DeviceSectionState();
}

class _DeviceSectionState extends State<DeviceSection> {
  late Future<DeviceView> _view = deviceView(widget.db, widget.store);
  Timer? _refresh;
  var _asking = false;
  var _syncing = false;
  String? _problem;

  @override
  void initState() {
    super.initState();
    // the owner's release in the panel reaches the till on its next sync: keep what is on screen current while it is open
    _refresh = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted && !_asking) setState(() => _view = deviceView(widget.db, widget.store));
    });
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }

  /// Runs a sync round now and shows how it went (the line below the state is the last round's outcome, whoever started it).
  Future<void> _syncNow() async {
    setState(() => _syncing = true);
    await SyncPump.of(widget.db).kick();
    if (!mounted) return;
    setState(() {
      _syncing = false;
      _view = deviceView(widget.db, widget.store);
    });
  }

  Future<void> _ask() async {
    setState(() {
      _asking = true;
      _problem = null;
    });
    ReleaseLine? line;
    try {
      line = await widget.openLine(widget.db);
      if (line == null) {
        _problem = 'este aparelho ainda não tem a chave do relay: ative-o primeiro';
      } else {
        await askRelease(widget.db, widget.store, line);
      }
    } catch (e) {
      _problem = releaseProblem(e);
    } finally {
      await line?.close();
    }
    if (!mounted) return;
    setState(() {
      _asking = false;
      _view = deviceView(widget.db, widget.store);
    });
  }

  Future<void> _pasteKey() async {
    final shop = await widget.db.setting('identity.shop', '');
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => _PasteKeyDialog(store: widget.store, shop: shop),
    );
    if (mounted) {
      setState(() {
        _view = deviceView(widget.db, widget.store);
      });
    }
  }

  /// What the last sync round said, in the words of the sync itself: a till that cannot reach its panel says why here, not only
  /// by never receiving what the panel sent. Portuguese only, like the rest of this diagnostic text.
  Widget _syncLine() {
    final last = SyncPump.of(widget.db).last;
    final error = last?.error;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              last == null
                  ? 'Sincronização com o painel: ainda não rodou.'
                  : error == null
                  ? 'Sincronização com o painel: ok.'
                  : 'Sincronização com o painel falhou: $error',
              key: const Key('sync-line'),
              style: TextStyle(color: error == null ? Palette.muted : Palette.danger, fontSize: 13),
            ),
          ),
          TextButton(
            key: const Key('sync-now'),
            onPressed: _syncing ? null : _syncNow,
            child: Text(_syncing ? 'Sincronizando...' : 'Sincronizar agora'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return FutureBuilder<DeviceView>(
      future: _view,
      builder: (context, snap) {
        final v = snap.data;
        if (v == null) return const Center(child: CircularProgressIndicator());
        final mono = Theme.of(context).textTheme.headlineMedium?.copyWith(fontFamily: 'monospace', letterSpacing: 2);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(switch (v.state) {
              'candidate' => l.panelWaiting,
              'bound' => l.panelBound,
              'draining' => l.panelDraining,
              'retired' => l.panelRetired,
              'damaged' => l.panelDamaged,
              _ => l.panelNotLinked,
            }, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            _syncLine(),
            if (v.depixReversed > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  // Portuguese only, like the line above it: money the shop thought it had, the payer
                  // took back (MED), and the reversal watch caught. The sales list carries which sale.
                  'DePix: ${v.depixReversed} Pix voltaram ao pagador (MED). Veja a venda em Vendas.',
                  key: const Key('depix-reversed'),
                  style: const TextStyle(color: Palette.danger),
                ),
              ),
            if (v.lateEvents > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l.panelLate(v.lateEvents),
                  key: const Key('late-events'),
                  style: const TextStyle(color: Palette.danger),
                ),
              ),
            if (v.code.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l.panelWaitingHow),
              const SizedBox(height: 8),
              Center(
                child: SelectableText(showPairCode(v.code), key: const Key('pair-code'), style: mono),
              ),
              if (v.expires != null)
                Center(
                  child: Text(
                    l.panelCodeUntil(TimeOfDay.fromDateTime(v.expires!).format(context)),
                    style: const TextStyle(color: Palette.muted),
                  ),
                ),
            ],
            if (v.state == 'bound' && v.scope == 'full')
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  key: const Key('payments-released'),
                  children: [
                    const Icon(Icons.verified_outlined, color: Palette.tealText),
                    const SizedBox(width: 8),
                    Expanded(child: Text(l.releaseDone)),
                  ],
                ),
              ),
            if (v.state == 'bound' && v.scope == 'sync') ...[
              const SizedBox(height: 16),
              Text(
                l.releaseTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(l.releaseExplain),
              if (v.release != null) ...[
                const SizedBox(height: 12),
                Text(l.releaseHow),
                const SizedBox(height: 8),
                Center(
                  child: SelectableText(showPairCode(v.release!.code), key: const Key('release-code'), style: mono),
                ),
                Center(
                  child: Text(
                    l.panelCodeUntil(TimeOfDay.fromDateTime(v.release!.expires).format(context)),
                    style: const TextStyle(color: Palette.muted),
                  ),
                ),
              ],
              if (_problem != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _problem!,
                    key: const Key('release-problem'),
                    style: const TextStyle(color: Palette.danger),
                  ),
                ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('release-ask'),
                onPressed: _asking ? null : _ask,
                child: Text(v.release == null ? l.releaseGenerate : l.releaseGenerateAgain),
              ),
            ],
            if (v.fingerprint.isNotEmpty && v.state != 'retired' && v.state != 'damaged') ...[
              const SizedBox(height: 16),
              Text(l.panelFingerprint, style: const TextStyle(color: Palette.muted, fontSize: 12)),
              SelectableText(
                v.fingerprint,
                key: const Key('fingerprint'),
                style: const TextStyle(fontFamily: 'monospace'),
              ),
              const SizedBox(height: 4),
              Text(l.panelFingerprintHint, style: const TextStyle(color: Palette.muted, fontSize: 12)),
              if (v.install.isNotEmpty) ...[
                const SizedBox(height: 8),
                QrImageView(
                  // keyed by what it carries: a test (and nothing else) reads the QR text from the key
                  key: ValueKey('fingerprint-qr:${deviceQrText(v.install, v.fingerprint)}'),
                  data: deviceQrText(v.install, v.fingerprint),
                  size: 160,
                  backgroundColor: Colors.white,
                ),
                Text(l.panelFingerprintQrHint, style: const TextStyle(color: Palette.muted, fontSize: 12)),
              ],
            ],
            if (v.state == 'bound') ...[
              const SizedBox(height: 16),
              Text(
                l.panelKeyTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                v.panelKey.isEmpty ? l.panelKeyNone : l.panelKeyPinned(v.panelKey),
                key: const Key('panel-key-state'),
              ),
              if (v.panelKey.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: OutlinedButton(
                    key: const Key('panel-key-paste'),
                    onPressed: _pasteKey,
                    child: Text(l.panelKeyPaste),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

/// Where the owner pastes the text the panel shows for its key. The controller lives and dies with the dialog.
class _PasteKeyDialog extends StatefulWidget {
  const _PasteKeyDialog({required this.store, required this.shop});
  final SecretStore store;
  final String shop;

  @override
  State<_PasteKeyDialog> createState() => _PasteKeyDialogState();
}

class _PasteKeyDialogState extends State<_PasteKeyDialog> {
  final _text = TextEditingController();
  String? _problem;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// A scan only fills the field, like every other QR input: [pinPanelKey] still decides when the owner saves.
  Future<void> _scan() async {
    final key = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            QrScanPage<String>(title: context.l.panelKeyScan, accept: (raw) => panelKeyFromQr(raw, widget.shop)),
      ),
    );
    if (key != null && mounted) {
      setState(() {
        _text.text = key;
        _problem = null;
      });
    }
  }

  Future<void> _save() async {
    try {
      await pinPanelKey(widget.store, _text.text, shop: widget.shop);
      if (mounted) Navigator.pop(context);
    } on PanelKeyError catch (e) {
      setState(() => _problem = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return AlertDialog(
      title: Text(l.panelKeyTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('panel-key-text'),
            controller: _text,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(hintText: l.panelKeyHint, errorText: _problem),
          ),
          if (Platform.isAndroid)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('panel-key-scan'),
                onPressed: _scan,
                icon: const Icon(Icons.qr_code_scanner),
                label: Text(l.panelKeyScan),
              ),
            ),
        ],
      ),
      actions: [FilledButton(key: const Key('panel-key-save'), onPressed: _save, child: Text(l.panelKeySave))],
    );
  }
}
