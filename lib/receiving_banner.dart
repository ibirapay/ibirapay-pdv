import 'package:flutter/material.dart';

import 'db.dart';
import 'receiving.dart';
import 'secret_store.dart';
import 'sync.dart' show SyncPump;
import 'ui/l10n.dart';
import 'ui/theme.dart';

/// Above everything while the store panel has asked this till to change where money lands: the owner reviews the new address and
/// confirms with the PIN. Hidden when nothing is waiting.
class ReceivingBanner extends StatelessWidget {
  const ReceivingBanner({super.key, required this.db});
  final AppDb db;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return ValueListenableBuilder<Staged?>(
      valueListenable: receivingView,
      builder: (context, staged, _) {
        if (staged == null) return const SizedBox.shrink();
        return Material(
          key: const Key('receiving-banner'),
          color: Palette.warnTint,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.shield_outlined, color: Palette.warn),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.recvBannerTitle,
                        style: const TextStyle(fontWeight: FontWeight.w700, color: Palette.warn),
                      ),
                      Text(staged.confirmed ? l.recvBannerWaiting : l.recvBannerBody(staged.actor)),
                    ],
                  ),
                ),
                if (!staged.confirmed)
                  FilledButton(
                    key: const Key('receiving-review'),
                    onPressed: () => reviewReceivingChange(context, db),
                    child: Text(l.recvReview),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The address in groups of four, so two people can read it out and compare it with the panel.
String groupedAddress(String address) {
  final body = address.startsWith('0x') ? address.substring(2) : address;
  final groups = [
    for (var i = 0; i < body.length; i += 4) body.substring(i, i + 4 > body.length ? body.length : i + 4),
  ];
  return '0x ${groups.join(' ')}';
}

/// A Solana address in groups of four (it has no checksum and no 0x), to be read out and compared with the panel.
String groupedSolana(String address) =>
    [for (var i = 0; i < address.length; i += 4) address.substring(i, i + 4 > address.length ? address.length : i + 4)]
        .join(' ');

/// The review dialog: the whole new address, who asked, and the PIN. Confirming does not move money: the change goes live only when
/// the panel commits it.
///
/// [probe] is how the Lightning credentials are tried after the PIN; widget tests fake it.
Future<void> reviewReceivingChange(
  BuildContext context,
  AppDb db, {
  DateTime Function()? clock,
  Future<String?> Function(AppDb, SecretStore, Staged)? probe,
}) async {
  final staged = await db.stagedChange();
  if (staged == null || staged.confirmed || !context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (_) => _ReviewDialog(db: db, staged: staged, clock: clock ?? DateTime.now, probe: probe),
  );
}

class _ReviewDialog extends StatefulWidget {
  const _ReviewDialog({required this.db, required this.staged, required this.clock, this.probe});
  final AppDb db;
  final Staged staged;
  final DateTime Function() clock;
  final Future<String?> Function(AppDb, SecretStore, Staged)? probe;

  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  final _pin = TextEditingController(); // disposed with the dialog, after its closing animation
  String? _problem;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final wrong = await confirmStagedChange(widget.db, widget.staged.change, _pin.text, widget.clock(), probe: widget.probe);
    if (!mounted) return;
    if (wrong != null) {
      setState(() => _problem = wrong);
      return;
    }
    Navigator.pop(context);
    SyncPump.of(widget.db).kick().ignore(); // the answer goes out now, not on the next minute
  }

  Future<void> _decline() async {
    await declineStagedChange(widget.db, widget.staged.change);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return AlertDialog(
      key: const Key('receiving-dialog'),
      title: Text(l.recvDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.recvBannerBody(widget.staged.actor)),
          const SizedBox(height: 12),
          if (widget.staged.address.isNotEmpty || widget.staged.solana.isNotEmpty)
            Text(l.recvNewAddress, style: const TextStyle(color: Palette.muted, fontSize: 12)),
          if (widget.staged.address.isNotEmpty) ...[
            Text(l.recvPolygon, style: const TextStyle(fontWeight: FontWeight.w600)),
            SelectableText(
              groupedAddress(widget.staged.address),
              key: const Key('receiving-address'),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 16),
            ),
          ],
          if (widget.staged.solana.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(l.recvSolana, style: const TextStyle(fontWeight: FontWeight.w600)),
            SelectableText(
              groupedSolana(widget.staged.solana),
              key: const Key('receiving-solana'),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 16),
            ),
          ],
          if (widget.staged.ln case final ln?) ...[
            const SizedBox(height: 12),
            Text(l.recvLightning, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(switch (ln.backend) {
              'lnd' => l.recvLndHost(ln.host),
              'lndhub' => l.recvLndhubHost(ln.host),
              _ => l.recvSparkNote,
            }, key: const Key('receiving-ln')),
            if (ln.certFingerprint.isNotEmpty) Text(l.recvCertFp(ln.certFingerprint), key: const Key('receiving-ln-fp')),
            if (ln.backend != 'spark')
              Text(l.recvLnPermissions, style: const TextStyle(color: Palette.muted, fontSize: 12)),
          ],
          const SizedBox(height: 12),
          TextField(
            key: const Key('receiving-pin'),
            controller: _pin,
            obscureText: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l.recvPin, errorText: _problem),
          ),
        ],
      ),
      actions: [
        TextButton(key: const Key('receiving-decline'), onPressed: _decline, child: Text(l.recvDecline)),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.recvLater)),
        FilledButton(key: const Key('receiving-confirm'), onPressed: _confirm, child: Text(l.recvConfirm)),
      ],
    );
  }
}
