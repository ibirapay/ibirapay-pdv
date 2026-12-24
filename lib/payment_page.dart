import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:grpc/grpc.dart' show GrpcError, StatusCode;
import 'package:qr_flutter/qr_flutter.dart';

import 'codes.dart';
import 'db.dart';
import 'depix.dart';
import 'receiving.dart';
import 'gen/pdv.pb.dart';
import 'infinitetap.dart';
import 'lightning.dart';
import 'ln_state.dart';
import 'lndhub.dart';
import 'spark.dart';
import 'secret_store.dart';
import 'settings_logic.dart';
import 'mercadopago.dart';
import 'payment_provider.dart';
import 'solana.dart';
import 'stable_feed.dart';
import 'stablecoin.dart';
import 'ui/l10n.dart';
import 'ui/theme.dart';
import 'ui/widgets.dart';

const railIcons = {
  'cash': Icons.payments_outlined,
  'card_debit': Icons.credit_card,
  'card_credit': Icons.credit_score,
  'pix': Icons.pix, // official Pix mark, ships with Material Icons
  'ln': Icons.bolt,
  'stable': Icons.attach_money,
};

const railNames = {
  'cash': 'Dinheiro',
  'card_debit': 'Cartão débito',
  'card_credit': 'Cartão crédito',
  'pix': 'Pix',
  'ln': 'Lightning',
  'stable': 'USDT/USDC',
};

/// The shop's Lightning backend from settings, or null when Lightning is not configured.
/// `ln.backend` says which one; an install from before the wizard has none and means LND.
Future<LnBackend?> openLn(AppDb db) async {
  switch (await db.setting('ln.backend', 'lnd')) {
    case 'lnd':
      return openLnd(db);
    case 'lndhub':
      final ref = await db.setting('ln.lndhub', '');
      if (ref.isEmpty) return null;
      final uri = await secretText(SecretStore(), ref, 'ln.lndhub');
      return LndHubClient.fromUri(uri, windowSec: qrWindow.inSeconds);
    case 'spark':
      final ref = await db.setting('ln.spark', '');
      if (ref.isEmpty) return null;
      final seed = await secretText(SecretStore(), ref, 'ln.spark');
      return SparkBackend.open(
        credential: seed,
        windowSec: qrWindow.inSeconds,
        maxSats: int.parse(await db.setting('spark.max_sale_sats', '$sparkMaxSaleSatsDefault')),
      );
    default:
      return null;
  }
}

/// The shop's LND from settings, or null when Lightning is not configured.
Future<LndRest?> openLnd(AppDb db) async {
  final rest = await db.setting('ln.rest', ''), cert = await db.setting('ln.tls_cert', '');
  final mac = await db.setting('ln.macaroon', '');
  if (rest.isEmpty || cert.isEmpty || mac.isEmpty) return null;
  final store = SecretStore();
  // a legacy macaroon file holds raw bytes: hex them, as the REST header wants
  final macHex = mac.startsWith(secretPrefix)
      ? await secretText(store, mac, 'ln.macaroon')
      : (await File(mac).readAsBytes()).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return LndRest.fromParts(
    rest: rest,
    certPem: Uint8List.fromList(utf8.encode(await secretText(store, cert, 'ln.tls_cert'))),
    macaroonHex: macHex,
  );
}

/// Asks the backend about every pending Lightning payment (of [saleId], or all): SETTLED -> settled,
/// CANCELED (expired) -> expired. Plan §6: a paid invoice is never lost, even after a crash.
/// Each payment is checked on its own: one that fails does not stop the others, and the failures are thrown at the
/// end, together.
Future<void> reconcilePendingLn(AppDb db, LnBackend ln, {int? saleId}) async {
  final payments = [...await db.pending('ln'), ...await db.recentlyExpired('ln', since: lnLateWindow)];
  final failed = <String>[];
  for (final p in payments) {
    if (saleId != null && p.saleId != saleId) continue;
    try {
      String state;
      try {
        state = await ln.invoiceState(p.ref!);
      } on LnNotFound {
        // gc-canceled-invoices nodes delete an expired invoice (a settled one is never deleted):
        // gone + past its expiry = expired. The backend cannot change while one is open (saveLightning).
        if (DateTime.now().isBefore(p.createdAt.add(qrWindow + const Duration(minutes: 1)))) rethrow;
        state = 'CANCELED';
      }
      if (state == 'SETTLED') {
        final result = await db.settlePayment(p.id, extId: p.ref);
        if (result == SettleResult.duplicate) continue;
      }
      if (state == 'CANCELED' && p.status == 'pending') await db.expirePayment(p.id);
    } catch (e) {
      failed.add('venda #${p.saleId}: $e');
    }
  }
  if (failed.isNotEmpty) throw LnError('${failed.length} cobrança(s) sem resposta (${failed.join('; ')})');
}

/// The provider a `pix.provider` / `card.provider` value selects, built from the shop's own credentials (they are
/// read from the secret store here, sent only as a header, never stored in the DB or an error). Null for manual.
Future<PaymentProvider?> _buildProvider(AppDb db, String value) async {
  switch (value) {
    case providerMp:
      final token = await db.setting('mp.token_file', '');
      if (token.isEmpty) throw PixError('Mercado Pago sem mp.token_file');
      return MercadoPagoPix.fromToken(await secretText(SecretStore(), token, 'mp.token_file'));
    case providerDepix:
      return await DepixProvider.open(db);
    default:
      return null;
  }
}

/// The providers the shop's Pix and card settings select, each once, by key.
Future<Map<String, PaymentProvider>> openProviders(AppDb db) async {
  final out = <String, PaymentProvider>{};
  for (final v in {await db.setting('pix.provider', 'manual'), await db.setting('card.provider', 'manual')}) {
    final pv = await _buildProvider(db, v);
    if (pv != null) out[pv.key] = pv;
  }
  return out;
}

/// Pending charges of one provider (ref prefix):
/// - `<key>:<order>` Pix: paid -> settled; past the QR window the PDV cancels the order and marks it
///   expired only once the provider confirms (one paid meanwhile comes back settled);
/// - `<key>card:<link>:<extRef>` card link: settled by an approved payment of the exact amount, expired when the
///   link's window is over with nothing in process;
/// - `mptap:` Tap in the MP app (Mercado Pago only): settled by a matching approved card payment, expired after the window.
/// Settled card rows get the provider payment id appended to the ref, so no payment pays two rows.
Future<void> reconcilePending(AppDb db, PaymentProvider pv, {int? saleId}) async {
  final now = DateTime.now();
  final k = pv.key;
  final tapPv = pv is MercadoPagoPix ? pv : null;
  for (final rail in const ['pix', 'card_credit', 'card_debit']) {
    final expired = await db.recentlyExpired(rail, since: const Duration(hours: 24));
    final payments = [
      ...await db.pending(rail),
      ...expired.where((p) => refProviderKey(p.ref) == k && staysMatchable(p.ref)),
    ];
    for (final p in payments) {
      final ref = p.ref ?? '';
      if (saleId != null && p.saleId != saleId) continue;
      final over = now.isAfter(p.createdAt.add(qrWindow)), late = now.isAfter(p.createdAt.add(qrWindow + mpGrace));
      if (ref.startsWith('$k:')) {
        final id = ref.substring(k.length + 1);
        final state = over
            ? await pv.cancelPix(
                id,
                'cancel-${p.id}-$id',
                cents: p.amountCents,
              ) // same key on every retry: one cancel per charge
            : await pv.pixState(id, cents: p.amountCents);
        if (state == 'settled') {
          final result = await db.settlePayment(p.id, extId: id);
          if (result == SettleResult.duplicate) continue;
        }
        if (state == 'expired' && p.status == 'pending') await db.expirePayment(p.id);
      } else if (isCardLinkRef(ref, k)) {
        final m = await pv.cardState(mpCardRefParts(ref).extRef, p.amountCents, windowOver: late);
        if (m.state == 'settled') {
          final result = await db.settlePayment(p.id, rail: m.rail, ref: '$ref:${m.paymentId}', extId: m.paymentId!);
          if (result == SettleResult.duplicate) continue;
        }
        if (m.state == 'expired' && p.status == 'pending') await db.expirePayment(p.id);
      } else if (tapPv != null && ref == 'mptap:') {
        final since = p.createdAt.subtract(const Duration(minutes: 1)); // clock skew between till and MP
        final until = p.createdAt.add(qrWindow + mpGrace + const Duration(minutes: 1));
        final m = tapMatch(await tapPv.recentPayments(), p.amountCents, since, until, await db.mpLinkedIds());
        if (m != null) {
          final result = await db.settlePayment(p.id, rail: m.rail, ref: 'mptap:${m.paymentId}', extId: m.paymentId!);
          if (result == SettleResult.duplicate) continue;
        } else if (late && p.status == 'pending') {
          await db.expirePayment(p.id);
        }
      }
    }
  }
}

/// Operator cancels a pending provider charge. The row becomes expired only once the provider can no longer
/// be paid (Pix order canceled, card link expired there); paid meanwhile -> settled. Returns the state.
Future<String> cancelPayment(AppDb db, PaymentProvider pv, Payment p) async {
  final ref = p.ref ?? '';
  final k = pv.key;
  if (ref.startsWith('$k:')) {
    final id = ref.substring(k.length + 1);
    final s = await pv.cancelPix(id, 'cancel-${p.id}-$id', cents: p.amountCents);
    if (s == 'settled') {
      final result = await db.settlePayment(p.id, extId: id);
      if (result == SettleResult.duplicate) return p.status;
    }
    if (s == 'expired') await db.expirePayment(p.id);
    return s;
  }
  if (isCardLinkRef(ref, k)) {
    final parts = mpCardRefParts(ref);
    final over = DateTime.now().isAfter(p.createdAt.add(qrWindow + mpGrace));
    if (parts.prefId != null) await pv.expireCardLink(parts.prefId!);
    final m = await pv.cardState(parts.extRef, p.amountCents, windowOver: parts.prefId != null || over);
    if (m.state == 'settled') {
      final result = await db.settlePayment(p.id, rail: m.rail, ref: '$ref:${m.paymentId}', extId: m.paymentId!);
      if (result == SettleResult.duplicate) return p.status;
    }
    if (m.state == 'expired') await db.expirePayment(p.id);
    return m.state; // pending = a card payment still in process at the provider, or an old link still open
  }
  if (pv is MercadoPagoPix && ref == 'mptap:') {
    final until = p.createdAt.add(qrWindow + mpGrace + const Duration(minutes: 1));
    final m = tapMatch(
      await pv.recentPayments(),
      p.amountCents,
      p.createdAt.subtract(const Duration(minutes: 1)),
      until,
      await db.mpLinkedIds(),
    );
    if (m != null) {
      final result = await db.settlePayment(p.id, rail: m.rail, ref: 'mptap:${m.paymentId}', extId: m.paymentId!);
      if (result == SettleResult.duplicate) return p.status;
      return 'settled';
    }
    await db.expirePayment(p.id); // operator confirmed no Tap was charged in the MP app
    return 'expired';
  }
  throw PixError('não é uma cobrança de provedor de pagamento');
}

/// F2 screen: pay a sale with one or more rails. Returns the sale id once committed.
class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key, required this.db, required this.total, this.lines, this.saleId})
    : assert(lines != null || saleId != null);
  final AppDb db;
  final int total;
  final List<CartLine>? lines; // new sale: written at the first payment
  final int? saleId; // resumed sale (already open in the DB)

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  int? _saleId;
  List<Payment> _payments = [];
  StreamSubscription<List<Payment>>? _sub;
  Timer? _poll;
  LnBackend? _ln;
  Map<String, PaymentProvider>? _providers;
  StableSetup? _stable;
  int _stableVersion = 0; // the receiving version _stable was opened under: a commit while this page is open reopens it
  int _lnGen = 0; // the Lightning generation _ln was opened under: a backend change reopens it
  String _pixProvider = 'manual', _cardProvider = 'manual';
  Set<String> _hiddenRails = {}; // this till hides methods on its own screen (settings `rails.hidden`, per machine)
  bool _busy = false, _committing = false, _polling = false;
  String? _error;
  StreamSubscription<void>? _tapSub;
  final _ipCanceled = <int>{}; // InfiniteTap rows the operator canceled: their expiry is not a refusal to report

  int _sum(String status) =>
      _payments.where((p) => p.status == status).fold(0, (s, p) => s + p.amountCents - p.changeCents);
  int get _paid => _sum('settled');
  int get _remaining => widget.total - _paid - _sum('pending'); // what a new payment may still cover

  /// The bolt11 of every invoice this page issued, by payment id: what lets the operator show a waiting QR again
  /// without issuing a second one. The invoice itself always lives on the node and is reconciled from there; only its
  /// text is not stored on the payment row.
  /// ponytail: in this page only - after an app restart the charge is still checked, just not re-shown; store the
  /// bolt11 on the payment row if that ever matters at the counter.
  final _lnQr = <int, String>{};

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    if (widget.saleId != null) _attach(widget.saleId!);
    _poll = Timer.periodic(const Duration(seconds: 1), (_) => _pollPending());
    widget.db.setting('pix.provider', 'manual').then((v) {
      if (mounted) setState(() => _pixProvider = v);
    });
    widget.db.setting('card.provider', 'manual').then((v) {
      if (mounted) setState(() => _cardProvider = v);
    });
    // read when the page opens: a switch flipped in Ajustes takes effect on the next sale, no restart
    widget.db.setting(railsHiddenKey, '').then((v) {
      if (mounted) setState(() => _hiddenRails = parseRailsHidden(v));
    });
    // back from the InfinitePay app: store its result (the till listens too; runs are serialized and idempotent)
    if (Platform.isAndroid) _tapSub = tapResultsChanged.listen((_) => applyTapResults(widget.db));
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _tapSub?.cancel();
    _sub?.cancel();
    _poll?.cancel();
    _ln?.close();
    _providers?.values.forEach((p) => p.close());
    _stable?.close();
    super.dispose();
  }

  void _attach(int id) {
    _saleId = id;
    _sub = widget.db.watchPayments(id).listen((ps) {
      setState(() => _payments = ps);
      _maybeCommit();
    });
  }

  Future<int> _ensureSale() async {
    if (_saleId == null) _attach(await widget.db.openSale(widget.lines!));
    return _saleId!;
  }

  Future<void> _maybeCommit() async {
    if (_committing || _paid != widget.total) return;
    final l = context.l;
    _committing = true;
    try {
      await widget.db.commitSale(_saleId!);
      if (!mounted) return;
      // the Lightning QR dialog may still be on top: a bare pop would close it, not this page
      final page = ModalRoute.of(context);
      Navigator.of(context).popUntil((r) => r == page);
      Navigator.pop(context, _saleId);
    } catch (e) {
      _committing = false;
      setState(() => _error = l.saleNotFinished('$e'));
    }
  }

  bool _recentlyExpired(Payment p) =>
      p.status == 'expired' && p.createdAt.isAfter(DateTime.now().subtract(const Duration(hours: 24)));

  bool _reconcileOn(String rail) =>
      _payments.any((p) => p.rail == rail && (p.status == 'pending' || _recentlyExpired(p)));

  /// Provider keys with a row this page must keep checking: pending ones, and card links / Tap just expired.
  Set<String> get _reconcileKeys => {
    for (final p in _payments)
      if (refProviderKey(p.ref) case final k?
          when p.status == 'pending' || (_recentlyExpired(p) && staysMatchable(p.ref)))
        k,
  };

  bool get _cardIntegrated => _cardProvider != providerManual;
  bool get _cardTap => _cardIntegrated && settingHasTap(_cardProvider);
  // InfiniteTap: F6 and F7 both open the InfinitePay app (debit and credit), no provider client behind them
  bool get _cardIp => _cardProvider == providerInfinitePay;

  /// The provider client for [key], opened from the shop's settings the first time it is needed.
  Future<PaymentProvider> _provider(String key) async {
    final open = _providers ??= {};
    if (!open.containsKey(key)) {
      for (final e in (await openProviders(widget.db)).entries) {
        if (open.containsKey(e.key)) {
          e.value.close();
        } else {
          open[e.key] = e.value;
        }
      }
    }
    return open[key] ?? (throw PixError('Provedor de pagamento não configurado'));
  }

  /// Button label: with Mercado Pago, F6 is the Tap in the MP app and F7 the card QR.
  String _railLabel(String rail) => switch (rail) {
    'card_credit' || 'card_debit' when _cardIp => railLabel(context.l, rail),
    'card_debit' when _cardTap => context.l.railCardTap,
    'card_credit' || 'card_debit' when _cardIntegrated => context.l.railCardQr,
    _ => railLabel(context.l, rail),
  };

  Future<void> _pollPending() async {
    if (_polling || _saleId == null || !(_reconcileOn('ln') || _reconcileKeys.isNotEmpty)) return;
    _polling = true;
    // node/provider briefly unreachable: keep polling, the payment stays pending (never assumed paid). Each rail
    // apart, so a Lightning failure never stops the Mercado Pago check of a split sale.
    try {
      if (_reconcileOn('ln')) {
        await _reopenLn();
        if (_ln != null) await reconcilePendingLn(widget.db, _ln!, saleId: _saleId);
      }
    } catch (_) {}
    try {
      for (final k in _reconcileKeys) {
        try {
          await reconcilePending(widget.db, await _provider(k), saleId: _saleId);
        } catch (_) {} // one provider unreachable never stops the other's check
      }
    } finally {
      _polling = false;
    }
  }

  bool _onKey(KeyEvent e) {
    if (e is! KeyDownEvent || !(ModalRoute.of(context)?.isCurrent ?? false)) return false;
    final rail = {
      LogicalKeyboardKey.f5: 'cash',
      LogicalKeyboardKey.f6: 'card_debit',
      LogicalKeyboardKey.f7: 'card_credit',
      LogicalKeyboardKey.f8: 'pix',
      LogicalKeyboardKey.f9: 'ln',
      LogicalKeyboardKey.f10: 'stable',
    }[e.logicalKey];
    if (rail == null) return false;
    _pay(rail);
    return true;
  }

  Future<void> _pay(String rail) async {
    // the one choke point of the rails: F5-F10 (_onKey) reach it without any widget, so a hidden
    // rail is inert here too, not just off the list
    if (_busy || _remaining <= 0 || _hiddenRails.contains(rail)) return;
    final l = context.l;
    final cash = rail == 'cash', pixMp = rail == 'pix' && _pixProvider != providerManual;
    final cardMp = rail.startsWith('card_') && _cardIntegrated;
    final input = await showDialog<_PayInput>(
      context: context,
      builder: (_) => _AmountDialog(
        rail: rail,
        remaining: _remaining,
        refLabel: switch (rail) {
          'card_debit' || 'card_credit' when !cardMp => l.refNsu,
          'pix' when !pixMp => l.refPix,
          _ => null,
        },
        confirmLabel: switch (rail) {
          'cash' => l.confirmCash,
          'pix' => pixMp ? l.confirmPixQr : l.confirmPixBank,
          'ln' => l.confirmLn,
          'stable' => l.confirmStable,
          'card_credit' || 'card_debit' when _cardIp => l.confirmIpTap,
          'card_credit' when cardMp => l.confirmCardQr,
          'card_debit' when cardMp => _cardTap ? l.confirmTap : l.confirmCardQr,
          _ => l.confirmCardMachine,
        },
      ),
    );
    if (input == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final saleId = await _ensureSale();
      if (rail == 'ln') {
        await _payLightning(saleId, input.applied);
      } else if (rail == 'stable') {
        await _payStable(saleId, input.applied);
      } else if (pixMp) {
        await _payPix(saleId, input.applied);
      } else if (cardMp && _cardIp) {
        await _payInfiniteTap(saleId, input.applied, rail);
      } else if (cardMp && (rail == 'card_credit' || !_cardTap)) {
        await _payCardLink(saleId, input.applied);
      } else if (cardMp) {
        await _payTap(saleId, input.applied);
      } else {
        await widget.db.addPayment(
          PaymentsCompanion.insert(
            saleId: saleId,
            rail: rail,
            amountCents: cash ? input.received : input.applied,
            changeCents: Value(cash ? input.received - input.applied : 0),
            ref: Value(input.ref),
          ),
        );
      }
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Opens the Lightning backend, again if its credentials were replaced while this page was open.
  Future<void> _reopenLn() async {
    final gen = await lnGeneration(widget.db);
    if (gen != _lnGen) {
      _ln?.close();
      _ln = null;
      _lnGen = gen;
    }
    _ln ??= await openLn(widget.db);
  }

  Future<void> _payLightning(int saleId, int cents) async {
    final l = context.l;
    // the quote is a network read that has nothing to do with the backend switch: it runs BEFORE the lock, so a slow proxy
    // cannot hold the issue lock away from a confirmation. The fence and the backend are still checked inside it, after.
    final rate = await fetchBtcBrlCents();
    final sats = satsFor(cents, rate);
    // one issuance at a time, and never while a backend change is waiting: confirming the change takes the same lock
    final (:inv, :id) = await lnIssueLock.run(() async {
      if (await lightningFenced(widget.db, DateTime.now())) throw LnError(l.lnFenced);
      await _reopenLn();
      if (_ln == null) throw LnError('Lightning não configurado');
      final inv = await _ln!.createInvoice(sats, 'IBIRAPAY venda #$saleId', expirySec: qrWindow.inSeconds);
      // saved BEFORE the QR exists: whatever happens next, the hash is in the DB to reconcile
      final id = await widget.db.addPayment(
        PaymentsCompanion.insert(
          saleId: saleId,
          rail: 'ln',
          amountCents: cents,
          status: const Value('pending'),
          ref: Value(inv.hashHex),
          sats: Value(sats),
          rateCents: Value(rate),
        ),
      );
      return (inv: inv, id: id);
    });
    _lnQr[id] = inv.bolt11;
    if (!mounted) return;
    await _showLnQr(saleId, id, cents, sats, inv.bolt11, DateTime.now().add(qrWindow));
  }

  /// The Lightning QR of one payment. [until] is the invoice's own expiry (the node drops it then), so a QR shown again
  /// counts down from the minutes it really has left instead of starting a fresh five.
  Future<void> _showLnQr(int saleId, int paymentId, int cents, int sats, String bolt11, DateTime until) =>
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _QrDialog(
          db: widget.db,
          saleId: saleId,
          paymentId: paymentId,
          rail: 'ln',
          title: context.l.lnTitle(brl(cents), '$sats'),
          qr: 'LIGHTNING:${bolt11.toUpperCase()}',
          copy: bolt11,
          copyLabel: context.l.copyInvoice,
          until: until,
        ),
      );

  /// A big icon button of the coin / network pickers.
  Widget _choice(BuildContext ctx, String value, String label, double size, {String? off}) {
    final compact = size < 150;
    return SizedBox(
      width: size,
      height: size,
      child: OutlinedButton(
        onPressed: off == null ? () => Navigator.pop(ctx, value) : null,
        style: OutlinedButton.styleFrom(padding: EdgeInsets.all(compact ? 6 : 8)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // the icon gives way and the label scales down: the 'off' line never overflows the square
            Flexible(
              child: Opacity(
                opacity: off == null ? 1 : 0.35,
                child: Image.asset(
                  'assets/icons/${value.toLowerCase()}.png',
                  width: compact ? 44 : 72,
                  height: compact ? 44 : 72,
                ),
              ),
            ),
            SizedBox(height: compact ? 6 : 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, style: Theme.of(ctx).textTheme.headlineSmall),
            ),
            if (off != null)
              Text(
                off,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }

  Future<String?> _pick(String title, List<Widget> Function(BuildContext, double) choices) => showDialog<String>(
    context: context,
    builder: (ctx) => LayoutBuilder(
      builder: (ctx, constraints) {
        final contentWidth = (constraints.maxWidth - 128).clamp(128.0, 356.0).toDouble();
        final buttonSize = ((contentWidth - 16) / 2).clamp(128.0, 170.0).toDouble();
        return AlertDialog(
          scrollable: true,
          title: Text(title, textAlign: TextAlign.center),
          content: SizedBox(
            width: contentWidth,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 16,
              children: choices(ctx, buttonSize),
            ),
          ),
        );
      },
    ),
  );

  /// F10: the coin first (USDC / USDT), then its network; each network needs its shop address in settings.
  Future<void> _payStable(int saleId, int cents) async {
    final l = context.l;
    final version = await widget.db.receivingVersion();
    if (version != _stableVersion) {
      _stable?.close();
      _stable = null;
      _stableVersion = version;
    }
    _stable ??= await openStable(widget.db);
    final s = _stable;
    if (s == null) {
      throw StableError('USDT/USDC não configurado (relay.url, relay.key_file, stable.shop_address)');
    }
    final coin = await _pick(
      l.stablePayWith(brl(cents)),
      (ctx, size) => [_choice(ctx, 'USDC', 'USDC', size), _choice(ctx, 'USDT', 'USDT', size)],
    );
    if (coin == null || !mounted) return;
    final network = await _pick(
      l.stableWhichNetwork(coin),
      (ctx, size) => [
        _choice(ctx, 'polygon', 'Polygon', size, off: s.shop == null ? l.noShopAddress : null),
        _choice(ctx, 'solana', 'Solana', size, off: s.solShop == null ? l.noShopAddress : null),
      ],
    );
    if (network == 'polygon') await _payPolygon(saleId, cents, coin == 'USDT' ? 'USDT0' : 'USDC');
    if (network == 'solana') await _paySolana(saleId, cents, coin);
  }

  /// USDT0/USDC from an exchange: a per-sale forwarder address from the relay, checked and recomputed here
  /// (checkCharge); the StableFeed of the till settles it from transfers verified on our own node.
  Future<void> _payPolygon(int saleId, int cents, String token) async {
    final l = context.l;
    final shop = _stable!.shop!;
    final t = stableTokens[token]!;
    final rate = await fetchStableBrlE6(t.field);
    final maxFee = unitsFor(_stable!.maxFeeCents, rate, decimals: t.decimals);
    final step = BigInt.from(10).pow(t.decimals - 2); // 0.01 token
    var units = unitsFor(cents, rate, decimals: t.decimals);
    late CheckedCharge c;
    // the fee is the relay's: ask again with the units that make the total end in whole cents (2 tries)
    for (var i = 0; i < 3; i++) {
      final chargeId = newChargeId();
      final r = await _stable!.relay.createCharge(
        CreateChargeRequest(
          chargeId: chargeId,
          requestId: 'pdv-$saleId-${DateTime.now().microsecondsSinceEpoch}',
          tokenSymbol: token,
          shopAddress: shop,
          units: units.toString(),
        ),
      );
      c = checkCharge(
        r,
        chargeId: chargeId,
        token: token,
        shop: shop,
        units: units,
        maxFee: maxFee,
        now: DateTime.now(),
      );
      final round = roundUpTo(c.total, step);
      if (round == c.total) break;
      units = round - c.fee;
    }
    // after the final checked charge, before the QR exists: no real payment to it can be older
    final startBlock = await startBlockOnAll(_stable!.chains);
    // saved BEFORE the QR exists: the charge is in the DB for the feed to settle, even after a crash
    final id = await widget.db.addStablePayment(
      PaymentsCompanion.insert(
        saleId: saleId,
        rail: 'stable',
        amountCents: cents,
        status: const Value('pending'),
        ref: Value('fwd:${c.chargeId}'),
      ),
      StableChargesCompanion.insert(
        chargeId: c.chargeId,
        token: token,
        tokenContract: c.tokenContract,
        payAddress: c.payAddress,
        units: c.units.toString(),
        feeUnits: c.fee.toString(),
        totalUnits: c.total.toString(),
        rateE6: rate,
        expiresAt: c.expiresAt,
        startBlock: startBlock,
      ),
    );
    if (!mounted) return;
    final amount = '${fmtUnits(c.total, decimals: t.decimals)} ${t.label}';
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _QrDialog(
        db: widget.db,
        saleId: saleId,
        paymentId: id,
        rail: t.label,
        title: l.polygonTitle(t.label, brl(cents)),
        hint: l.polygonHint(amount, brl(centsFor(c.fee, rate, decimals: t.decimals))),
        qr: c.payAddress, // plain address: what exchange apps scan
        copy: c.payAddress,
        copyLabel: l.copyAddress,
        until: c.expiresAt,
        stable: (total: c.total, decimals: t.decimals, label: t.label, cents: cents),
        onCancel: () => _closeStable(id),
      ),
    );
  }

  /// USDC/USDT on Solana (Solana Pay): the QR is the relay's transaction request, which the customer's wallet turns
  /// into ONE transaction paying the shop's own wallet plus the IBIRAPAY fee. "Pagando de uma corretora?" shows the
  /// shop address instead (100% to the shop, no fee). The SolanaFeed settles it from the till's own nodes.
  Future<void> _paySolana(int saleId, int cents, String coin) async {
    final l = context.l;
    final s = _stable!, shop = s.solShop!, t = solTokens[coin]!;
    // without a token account of the coin the customer's transaction would have to pay its rent (~0.002 SOL)
    for (final n in s.sol) {
      if (!await n.tokenAccountReady(shop, t.mint)) {
        throw StableError(
          'a carteira Solana da loja ainda não tem conta $coin: receba qualquer valor de $coin nela uma vez',
        );
      }
    }
    final rate = await fetchStableBrlE6(t.field);
    final units = roundUpTo(unitsFor(cents, rate, decimals: t.decimals), BigInt.from(10).pow(t.decimals - 2));
    final maxFee = unitsFor(s.maxFeeCents, rate, decimals: t.decimals);
    final startSlot = await startSlotOnAll(s.sol); // before the reference exists: nothing older can pay it
    final chargeId = newChargeId(), reference = newReference();
    final r = await s.relay.createCharge(
      CreateChargeRequest(
        chargeId: chargeId,
        requestId: 'pdv-$saleId-${DateTime.now().microsecondsSinceEpoch}',
        tokenSymbol: coin,
        shopAddress: shop,
        units: units.toString(),
        network: 'solana',
        reference: reference,
      ),
    );
    final c = checkSolCharge(
      r,
      chargeId: chargeId,
      coin: coin,
      reference: reference,
      units: units,
      maxFee: maxFee,
      now: DateTime.now(),
      relayUrl: s.relayUrl,
    );
    // saved BEFORE the QR exists: the charge is in the DB for the feed to settle, even after a crash
    final id = await widget.db.addStablePayment(
      PaymentsCompanion.insert(
        saleId: saleId,
        rail: 'stable',
        amountCents: cents,
        status: const Value('pending'),
        ref: Value('fwd:$chargeId'),
      ),
      StableChargesCompanion.insert(
        chargeId: chargeId,
        token: coin,
        tokenContract: t.mint,
        payAddress: reference,
        units: units.toString(),
        feeUnits: '0', // the shop's ledger: the fee never reaches the shop's wallet
        totalUnits: units.toString(),
        rateE6: rate,
        expiresAt: c.expiresAt,
        startBlock: startSlot,
        network: const Value('solana'),
        shop: Value(shop),
      ),
    );
    if (!mounted) return;
    final amount = '${fmtUnits(units, decimals: t.decimals)} $coin';
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _QrDialog(
        db: widget.db,
        saleId: saleId,
        paymentId: id,
        rail: coin,
        title: l.solanaTitle(coin, brl(cents)),
        hint: l.solanaHint(amount, '${fmtUnits(c.fee, decimals: t.decimals)} $coin'),
        qr: 'solana:${Uri.encodeComponent(c.payUrl)}',
        until: c.expiresAt,
        stable: (total: units, decimals: t.decimals, label: coin, cents: cents),
        onCancel: () => _closeStable(id),
        alt: (
          label: l.solanaExchange,
          qr: shop,
          copy: shop,
          copyLabel: l.copyAddress,
          hint: l.solanaExchangeHint(amount),
        ),
        onAlt: () => _startExchange(s, id, chargeId, coin),
      ),
    );
  }

  /// "Pagando de uma corretora?": the relay's lease first (one exchange charge per shop address and coin across every
  /// till), then this till's own switch with its start fence; the lease is given back if the switch is refused.
  /// Returns why it cannot switch, or null.
  Future<String?> _startExchange(StableSetup s, int paymentId, String chargeId, String coin) async {
    final l = context.l;
    try {
      await s.relay.startExchange(chargeId);
    } on GrpcError catch (e) {
      return e.code == StatusCode.failedPrecondition ? l.exchangeBusyAny(coin) : 'relay: ${e.message ?? e.codeName}';
    }
    if (await widget.db.setSolanaExchange(paymentId, await startSlotOnAll(s.sol))) return null;
    await s.relay.endExchange(chargeId);
    return l.exchangeBusy(coin);
  }

  /// Ends a USDT/USDC charge now: a partial payment already received settles its net, nothing is lost
  /// (money arriving later is recorded outside the sale).
  Future<void> _closeStable(int paymentId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(ctx.l.endChargeTitle),
        content: Text(ctx.l.endChargeBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.l.back)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(ctx.l.endCharge)),
        ],
      ),
    );
    // the charge now expires now; the till's gated close (own scan of the finalized chain) does the rest
    if (ok == true) await widget.db.requestCloseStable(paymentId, DateTime.now());
  }

  /// The QR button of a waiting Lightning invoice this page issued. Only its own row can show it: with two invoices
  /// waiting in one sale the rail cannot know which one the customer is about to pay.
  List<Widget> _lnQrButton(Payment p) {
    final bolt11 = p.status == 'pending' && p.rail == 'ln' ? _lnQr[p.id] : null;
    if (bolt11 == null) return const [];
    return [
      IconButton(
        tooltip: context.l.showQr,
        icon: const Icon(Icons.qr_code),
        onPressed: () => _showLnQr(p.saleId, p.id, p.amountCents, p.sats ?? 0, bolt11, p.createdAt.add(qrWindow)),
      ),
    ];
  }

  /// Ends a waiting Lightning charge for this sale. Nothing is cancelled at the node: the invoice stays payable for the
  /// rest of its window and keeps being checked (till_page.dart's late-Lightning watch), so a payment that arrives after
  /// this still lands in the sale if it fits, and outside it if the sale was covered meanwhile. What ending does here is
  /// free the amount, so another rail can be used.
  Future<void> _stopLn(int paymentId) async {
    final l = context.l;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(l.endChargeTitle),
        content: Text(l.lnStopBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.back)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.endCharge)),
        ],
      ),
    );
    if (ok == true) await widget.db.expirePayment(paymentId);
  }

  /// Cancels a pending Mercado Pago charge so the sale can be paid another way or abandoned.
  Future<void> _cancel(int paymentId) async {
    final l = context.l;
    final p = (await widget.db.watchPayments(_saleId!).first).firstWhere((x) => x.id == paymentId);
    if (p.status != 'pending' || !mounted) return;
    // InfiniteTap: nothing to cancel at InfinitePay (no API). The operator confirms nothing was charged; a result that
    // still arrives later settles the row anyway (revived into the sale, or kept as late money).
    if (p.ref?.startsWith(tapRefPrefix) ?? false) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: Text(l.cancelTapTitle),
          content: Text(l.cancelIpTapBody(brl(p.amountCents))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.back)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.cancelCharge)),
          ],
        ),
      );
      if (ok != true) return;
      _ipCanceled.add(p.id);
      await widget.db.expirePayment(p.id);
      return;
    }
    if (p.ref == 'mptap:') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: Text(l.cancelTapTitle),
          content: Text(l.cancelTapBody(brl(p.amountCents))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.back)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.cancelCharge)),
          ],
        ),
      );
      if (ok != true) return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final key = refProviderKey(p.ref);
      if (key == null) throw PixError('não é uma cobrança de provedor de pagamento');
      final s = await cancelPayment(widget.db, await _provider(key), p);
      if (s == 'pending' && mounted) {
        setState(() => _error = l.mpStillProcessing);
      }
    } catch (e) {
      if (mounted) setState(() => _error = l.cancelFailed('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The client for the provider [setting] selects, refusing a TEST-account unless test mode is explicit: test
  /// credentials make QRs no real bank accepts and "payments" that never happened (10-23: a real customer got one).
  Future<({PaymentProvider pv, bool test})> _ready(String setting) async {
    final key = providerKeyFor(setting);
    if (key == null) throw PixError('Provedor de pagamento não configurado');
    final pv = await _provider(key);
    final test = await pv.isTestSeller();
    if (test && await widget.db.setting('$key.test_mode', '') != 'true') {
      throw PixError(
        '${pv.name} com credenciais de TESTE: essa cobrança não é paga de verdade. '
        'Configure as credenciais de produção ($key.test_mode=true só para testar).',
      );
    }
    return (pv: pv, test: test);
  }

  Future<void> _payPix(int saleId, int cents) async {
    final l = context.l;
    final (:pv, :test) = await _ready(_pixProvider);
    // DePix requires the payer's full name and CPF/CNPJ on every Pix (Eulen's rule): ask before the QR exists,
    // never after. Cancel creates no charge: the sale stays open and another rail can be used.
    String payerName = '', payerTax = '';
    if (pv.key == 'dp') {
      final payer = await _askDepixPayer();
      if (payer == null || !mounted) return;
      payerName = payer.name;
      payerTax = payer.tax;
    }
    final email = payerEmailFor(await widget.db.setting('${pv.key}.payer_email', ''));
    final c = await pv.createPix(
      cents,
      'pdv-$saleId-${DateTime.now().microsecondsSinceEpoch}', // idempotency: one charge per attempt
      'IBIRAPAY venda #$saleId',
      email,
      payerFirstName: test ? await widget.db.setting('${pv.key}.payer_first_name', '') : '',
      payerName: payerName,
      payerTax: payerTax,
    );
    // saved BEFORE the QR exists, like Lightning: the charge id is in the DB to reconcile
    final id = await widget.db.addPayment(
      PaymentsCompanion.insert(
        saleId: saleId,
        rail: 'pix',
        amountCents: cents,
        status: const Value('pending'),
        ref: Value('${pv.key}:${c.id}'),
      ),
    );
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _QrDialog(
        db: widget.db,
        saleId: saleId,
        paymentId: id,
        rail: 'pix',
        title: '${test ? l.testNoMoney : ''}${l.pixTitle(brl(cents))}',
        qr: c.qr, // EMV copia e cola goes in the QR as is (never uppercased)
        copy: c.qr,
        copyLabel: l.copyPix,
        onCancel: () => _cancel(id),
      ),
    );
  }

  /// The payer data DePix (Eulen) requires on every Pix: the name as the bank document reads it and the
  /// bare CPF/CNPJ. Validated here as the relay will validate, so the operator is never told "try again".
  Future<({String name, String tax})?> _askDepixPayer() async {
    final l = context.l;
    final name = TextEditingController();
    final tax = TextEditingController();
    final result = await showDialog<({String name, String tax})>(
      context: context,
      builder: (ctx) {
        String? error;
        return StatefulBuilder(
          builder: (ctx, setState) => AlertDialog(
            title: Text(l.depixPayerTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: l.depixPayerName),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tax,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.depixPayerTax),
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(error!, style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
                ],
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
              FilledButton(
                onPressed: () {
                  final digits = tax.text.trim();
                  if (name.text.trim().length < 3 || (digits.length != 11 && digits.length != 14)) {
                    setState(() => error = 'Nome completo, e CPF (11) ou CNPJ (14) dígitos.');
                    return;
                  }
                  Navigator.pop(ctx, (name: name.text.trim(), tax: digits));
                },
                child: Text(l.confirm),
              ),
            ],
          ),
        );
      },
    );
    name.dispose();
    tax.dispose();
    return result;
  }

  Future<void> _payCardLink(int saleId, int cents) async {
    final l = context.l;
    final (:pv, :test) = await _ready(_cardProvider);
    final extRef = 'pdvcard-$saleId-${DateTime.now().microsecondsSinceEpoch}';
    final link = await pv.createCardLink(cents, extRef, 'IBIRAPAY venda #$saleId', DateTime.now().add(qrWindow));
    // saved BEFORE the QR exists: the link reference is in the DB to reconcile
    final id = await widget.db.addPayment(
      PaymentsCompanion.insert(
        saleId: saleId,
        rail: 'card_credit', // rewritten to what the customer really used when it settles
        amountCents: cents,
        status: const Value('pending'),
        ref: Value('${pv.key}card:${link.linkId}:$extRef'),
      ),
    );
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _QrDialog(
        db: widget.db,
        saleId: saleId,
        paymentId: id,
        rail: 'card_credit',
        title: '${test ? l.testNoMoney : ''}${l.cardTitle(brl(cents))}',
        hint: l.cardHint,
        qr: link.url,
        copy: link.url,
        copyLabel: l.copyLink,
        onCancel: () => _cancel(id),
      ),
    );
  }

  Future<void> _payTap(int saleId, int cents) async {
    final l = context.l;
    final (:pv, :test) = await _ready(_cardProvider);
    // no API starts a Tap: the row waits for the matching approved card payment to appear on the account
    final id = await widget.db.addPayment(
      PaymentsCompanion.insert(
        saleId: saleId,
        rail: 'card_debit', // rewritten to credit/debit as MP reports
        amountCents: cents,
        status: const Value('pending'),
        ref: const Value('mptap:'),
      ),
    );
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _QrDialog(
        db: widget.db,
        saleId: saleId,
        paymentId: id,
        rail: 'card_debit',
        title: '${test ? l.testShort : ''}${l.tapTitle(brl(cents))}',
        hint: l.tapHint(brl(cents)),
        onCancel: () => _cancel(id),
      ),
    );
  }

  /// InfiniteTap: the row is written first (its ref names the order id), then the InfinitePay app opens. Its result
  /// settles the row from anywhere in the app (applyTapResults), so this dialog only waits for the row to change.
  Future<void> _payInfiniteTap(int saleId, int cents, String rail) async {
    final l = context.l;
    final order = newTapOrderId('pdv-$saleId');
    // refuses below R$ 1,00 or without the InfiniteTag before any row exists
    final url = tapUrl(
      cents: cents,
      method: rail == 'card_credit' ? 'credit' : 'debit',
      orderId: order,
      handle: await widget.db.setting('ip.handle', ''),
    );
    final id = await widget.db.addPayment(
      PaymentsCompanion.insert(
        saleId: saleId,
        rail: rail,
        amountCents: cents,
        status: const Value('pending'),
        ref: Value('$tapRefPrefix$order'),
      ),
    );
    try {
      await launchTap(url);
    } catch (_) {
      await widget.db.expirePayment(id); // the InfinitePay app never opened: nothing can be charged on this order
      rethrow;
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _QrDialog(
        db: widget.db,
        saleId: saleId,
        paymentId: id,
        rail: rail,
        title: l.ipTapTitle(brl(cents)),
        hint: l.ipTapHint,
        onCancel: () => _cancel(id),
      ),
    );
    if (!mounted) return;
    final p = (await widget.db.watchPayments(saleId).first).firstWhere((x) => x.id == id);
    if (p.status == 'expired' && !_ipCanceled.contains(id)) setState(() => _error = l.ipTapFailed);
  }

  List<Widget> _paymentActionButtons(Payment p) {
    final l = context.l;
    return [
      if (p.status == 'pending' && ((p.ref?.startsWith('mp') ?? false) || (p.ref?.startsWith(tapRefPrefix) ?? false)))
        IconButton(
          tooltip: l.cancelCharge,
          icon: const Icon(Icons.cancel_outlined),
          onPressed: _busy ? null : () => _cancel(p.id),
        ),
      // The QR of an invoice that is still waiting: shown again, never a second one issued.
      ..._lnQrButton(p),
      // The one charge that cannot be cancelled at its provider: ending it frees the amount for another rail, while the
      // invoice itself stays on the node, payable and still being checked (a payment that arrives later is late money).
      if (p.status == 'pending' && p.rail == 'ln')
        IconButton(
          tooltip: l.endCharge,
          icon: const Icon(Icons.cancel_outlined),
          onPressed: _busy ? null : () => _stopLn(p.id),
        ),
      if (p.status == 'pending' && p.rail == 'stable')
        StreamBuilder<List<SolOffer>>(
          stream: widget.db.watchSolOffers(p.id),
          builder: (context, snap) => (snap.data?.isEmpty ?? true)
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: l.exchangeToConfirm,
                  icon: const Icon(Icons.fact_check_outlined, color: Palette.warn),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      scrollable: true,
                      title: Text(l.exchangeDeposit),
                      content: StreamBuilder<List<SolOffer>>(
                        stream: widget.db.watchSolOffers(p.id),
                        builder: (ctx, s) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final o in s.data ?? const <SolOffer>[])
                              OfferTile(db: widget.db, offer: o, decimals: 6, label: ''),
                          ],
                        ),
                      ),
                      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.close))],
                    ),
                  ),
                ),
        ),
      if (p.status == 'pending' && p.rail == 'stable')
        IconButton(
          tooltip: l.endCharge,
          icon: const Icon(Icons.cancel_outlined),
          onPressed: _busy ? null : () => _closeStable(p.id),
        ),
    ];
  }

  /// One part of the sale's payment: rail, amount, its state (colour = state) and its actions.
  Widget _paymentTile(Payment p, TextTheme t) {
    final l = context.l;
    final details = [
      if (p.changeCents > 0) l.detailChange(brl(p.amountCents), brl(p.changeCents)),
      if (p.sats != null) l.detailSats('${p.sats}'),
      if (p.ref != null && p.rail != 'ln') l.detailRef(p.ref!),
    ].join(' · ');
    final (status, bg, fg) = switch (p.status) {
      'pending' => (l.statusPending, Palette.warnTint, Palette.warn),
      'settled' => (l.statusSettled, Palette.tealTint, Palette.tealText),
      'expired' => (l.statusExpired, Palette.hairline, Palette.muted),
      _ => (l.statusLate, Palette.dangerTint, Palette.danger),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
        child: Row(
          children: [
            RailIcon(p.rail, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(railLabel(l, p.rail), style: t.titleMedium),
                  if (details.isNotEmpty) Text(details, style: t.bodySmall?.copyWith(color: Palette.muted)),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
                        child: Text(
                          status,
                          style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 12),
                        ),
                      ),
                      ..._paymentActionButtons(p),
                    ],
                  ),
                ],
              ),
            ),
            Text(brl(p.amountCents - p.changeCents), style: t.titleMedium?.merge(tabular)),
          ],
        ),
      ),
    );
  }

  /// "Total a receber", or once something was paid "Falta receber" with total and paid under it.
  Widget _hero(TextTheme t) {
    final l = context.l;
    final split = _payments.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Text(split ? l.payRemaining : l.payTotal, style: t.titleSmall?.copyWith(color: Palette.muted)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              brl(widget.total - _paid),
              style: t.displaySmall?.copyWith(fontWeight: FontWeight.w700, color: Palette.ink).merge(tabular),
            ),
          ),
          if (split)
            Text(
              l.payTotalPaid(brl(widget.total), brl(_paid)),
              style: t.bodyMedium?.copyWith(color: Palette.muted).merge(tabular),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Palette.danger),
              ),
            ),
        ],
      ),
    );
  }

  /// Screen order of the rails (the F-keys stay as they were: F5 cash ... F10 USDT/USDC).
  static const _rails = [('pix', 'F8'), ('card', 'F6 · F7'), ('ln', 'F9'), ('stable', 'F10'), ('cash', 'F5')];

  /// A rail hidden on this till has no tile (11-14). The "Cartão" tile only goes when both card
  /// rails are hidden; paying a hidden rail is blocked in _pay, which is where F-keys land.
  bool _tileVisible(String rail) => switch (rail) {
    'card' => !(_hiddenRails.contains('card_debit') && _hiddenRails.contains('card_credit')),
    _ => !_hiddenRails.contains(rail),
  };

  Widget _railTile(String rail, String key, {required bool desktop}) {
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final (title, sub) = switch (rail) {
      'pix' => (l.railPix, l.railPixSub),
      'card' => (l.railCard, l.railCardSub),
      'ln' => (l.railBitcoin, l.railBitcoinSub),
      'stable' => (l.railStable, l.railStableSub),
      _ => (l.railCash, l.railCashSub),
    };
    final off = _busy || _remaining <= 0;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: off ? null : () => rail == 'card' ? _pickCard() : _pay(rail),
        child: Opacity(
          opacity: off ? .5 : 1,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                RailIcon(rail, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      Text(sub, style: t.bodySmall?.copyWith(color: Palette.muted)),
                    ],
                  ),
                ),
                if (desktop) Text(key, style: t.labelMedium?.copyWith(color: Palette.muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// One "Cartão" tile on screen; debit and credit stay two rails (F6 / F7), picked here.
  Future<void> _pickCard() async {
    final l = context.l;
    final rail = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.cardWhich, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              for (final r in const ['card_debit', 'card_credit'])
                if (!_hiddenRails.contains(r))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(ctx, r),
                      icon: RailIcon(r, size: 32),
                      label: Text(_railLabel(r)),
                      style: OutlinedButton.styleFrom(alignment: Alignment.centerLeft),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
    if (rail != null) await _pay(rail);
  }

  Widget _railList({required bool desktop, required bool locked}) {
    final l = context.l;
    final t = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_remaining > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
            child: Text(l.payChoose, style: t.titleSmall?.copyWith(color: Palette.muted)),
          ),
        for (final (rail, key) in _rails)
          if (_tileVisible(rail))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _railTile(rail, key, desktop: desktop),
            ),
        if (_busy) const LinearProgressIndicator(),
        if (!locked)
          TextButton(
            onPressed: () async {
              if (_saleId != null) await widget.db.cancelOpenSale(_saleId!);
              if (mounted) Navigator.pop(context);
            },
            child: Text(l.payBackToCart),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final locked = _payments.any((p) => p.status != 'expired'); // money in or on its way: finish the sale
    final parts = [
      for (final p in _payments) Padding(padding: const EdgeInsets.only(bottom: 8), child: _paymentTile(p, t)),
    ];
    return PopScope(
      canPop: !locked,
      child: ExcludeFocus(
        child: Scaffold(
          appBar: AppBar(title: Text(_saleId == null ? l.payTitle : l.payTitleSale('$_saleId'))),
          body: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 600) {
                return ListView(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  children: [
                    _hero(t),
                    ...parts,
                    _railList(desktop: false, locked: locked),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ListView(padding: const EdgeInsets.all(24), children: [_hero(t), ...parts]),
                  ),
                  SizedBox(
                    width: isDesktopWide(context) ? 440 : 380,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(0, 24, 24, 24),
                      children: [_railList(desktop: true, locked: locked)],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// How long a QR stays on screen; Lightning invoices expire then, MP charges get canceled.
const qrWindow = Duration(minutes: 5);

/// Extra wait after the window for a card payment MP was still finishing.
const mpGrace = Duration(minutes: 1);

typedef _PayInput = ({int applied, int received, String? ref});

/// Amount for one rail, prefilled with what is left and selected. Cash shows the change.
class _AmountDialog extends StatefulWidget {
  const _AmountDialog({required this.rail, required this.remaining, required this.confirmLabel, this.refLabel});
  final String rail, confirmLabel;
  final int remaining;
  final String? refLabel;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  late final _amount = TextEditingController(text: fmtDecimal(widget.remaining, 2))
    ..selection = TextSelection(baseOffset: 0, extentOffset: fmtDecimal(widget.remaining, 2).length);
  final _ref = TextEditingController();

  bool get _cash => widget.rail == 'cash';
  int? get _value => parseBrl(_amount.text);
  // cash may exceed what is left (change); every other rail must not
  bool get _ok => _value != null && _value! > 0 && (_cash || _value! <= widget.remaining);

  @override
  void dispose() {
    _amount.dispose();
    _ref.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_ok) return;
    final v = _value!, applied = v < widget.remaining ? v : widget.remaining;
    Navigator.pop<_PayInput>(context, (
      applied: applied,
      received: v,
      ref: _ref.text.trim().isEmpty ? null : _ref.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final v = _value;
    return AlertDialog(
      scrollable: true,
      icon: RailIcon(widget.rail, size: 48),
      title: Text(l.amountTitle(railLabel(l, widget.rail), brl(widget.remaining))),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _amount,
              autofocus: true,
              style: t.headlineMedium,
              decoration: InputDecoration(labelText: _cash ? l.amountReceived : l.amountValue, prefixText: 'R\$ '),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => widget.refLabel == null ? _submit() : null,
            ),
            if (widget.refLabel != null)
              TextField(
                controller: _ref,
                decoration: InputDecoration(labelText: widget.refLabel),
                onSubmitted: (_) => _submit(),
              ),
            const SizedBox(height: 12),
            Text(
              v == null
                  ? l.amountInvalid
                  : _cash && v >= widget.remaining
                  ? l.amountChange(brl(v - widget.remaining))
                  : !_cash && v > widget.remaining
                  ? l.amountOver
                  : v < widget.remaining
                  ? l.amountWillRemain(brl(widget.remaining - v))
                  : '',
              style: t.titleMedium,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.back)),
        FilledButton(onPressed: _ok ? _submit : null, child: Text(widget.confirmLabel)),
      ],
    );
  }
}

/// Shows a payment QR until its row leaves 'pending' (the page polls LND / the Pix provider).
class _QrDialog extends StatefulWidget {
  const _QrDialog({
    required this.db,
    required this.saleId,
    required this.paymentId,
    required this.rail,
    required this.title,
    this.qr,
    this.copy,
    this.copyLabel,
    this.hint,
    this.onCancel,
    this.until,
    this.stable,
    this.alt,
    this.onAlt,
  });
  final AppDb db;
  final int saleId, paymentId;
  final String rail; // RailIcon kind: a rail key or the coin (USDT0 shows as USDT)
  final String title;
  final String? qr, copy, copyLabel, hint; // no qr = Tap: the dialog shows only the instruction
  final Future<void> Function()? onCancel; // Mercado Pago only: a Lightning invoice cannot be canceled
  final DateTime? until; // the charge's own expiry (USDT/USDC), else now + qrWindow
  // USDT/USDC: received / missing from the till's ledger, and a partial settle shown as partial
  final ({BigInt total, int decimals, String label, int cents})? stable;
  // a second way to pay the same charge (Solana: from an exchange), switched to once by the operator; onAlt
  // returns why it cannot switch, or null
  final ({String label, String qr, String copy, String copyLabel, String hint})? alt;
  final Future<String?> Function()? onAlt;

  @override
  State<_QrDialog> createState() => _QrDialogState();
}

class _QrDialogState extends State<_QrDialog> {
  late final StreamSubscription<List<Payment>> _sub;
  late final Timer _tick;
  late DateTime _until = widget.until ?? DateTime.now().add(qrWindow); // a USDT/USDC close request moves it
  String _status = 'pending';
  int? _settledCents; // applied amount once settled (a USDT/USDC charge may settle partial)
  StreamSubscription<StableCharge?>? _chargeSub;
  StreamSubscription<BigInt>? _grossSub;
  StreamSubscription<List<SolOffer>>? _offerSub;
  List<SolOffer> _offers = const [];
  BigInt _gross = BigInt.zero;
  String? _note;
  bool _alt = false;
  String? get _qr => _alt ? widget.alt!.qr : widget.qr;
  String? get _copy => _alt ? widget.alt!.copy : widget.copy;
  String? get _hint => _alt ? widget.alt!.hint : widget.hint;

  Future<void> _switchAlt() async {
    try {
      final why = await widget.onAlt!();
      if (!mounted) return;
      if (why == null) {
        setState(() => _alt = true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(why)));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  void initState() {
    super.initState();
    _sub = widget.db.watchPayments(widget.saleId).listen((ps) {
      final p = ps.firstWhere((p) => p.id == widget.paymentId);
      final s = p.status;
      if (s != 'pending' && mounted) {
        setState(() {
          _status = s;
          _settledCents = p.amountCents - p.changeCents;
        });
        if (_partial) return; // stays up until the operator read it: the rest goes to another rail
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (mounted) Navigator.pop(context);
        });
      }
    });
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    if (widget.stable != null) {
      _offerSub = widget.db.watchSolOffers(widget.paymentId).listen((o) {
        if (mounted) setState(() => _offers = o);
      });
      _chargeSub = widget.db.watchStableCharge(widget.paymentId).listen((c) {
        if (c == null) return;
        if (mounted) {
          setState(() {
            _note = c.note;
            if (widget.until != null) _until = c.expiresAt;
          });
        }
        _grossSub ??= widget.db.watchStableGross(c.chargeId).listen((g) {
          if (mounted) setState(() => _gross = g);
        });
      });
    }
  }

  bool get _partial => widget.stable != null && _status == 'settled' && (_settledCents ?? 0) < widget.stable!.cents;

  // past the charge's own expiry the QR goes away: what was sent meanwhile is still checked
  bool get _overdue => widget.until != null && _status == 'pending' && DateTime.now().isAfter(_until);

  @override
  void dispose() {
    _sub.cancel();
    _tick.cancel();
    _chargeSub?.cancel();
    _grossSub?.cancel();
    _offerSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final left = _until.difference(DateTime.now());
    final mmss = left.isNegative ? '0:00' : '${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}';
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = (constraints.maxWidth - 128).clamp(0.0, 360.0).toDouble();
        final qrSize = availableWidth < 300 ? availableWidth : 300.0;
        return AlertDialog(
          scrollable: true,
          icon: RailIcon(widget.rail == 'USDT0' ? 'USDT' : widget.rail, size: 48),
          title: Text(widget.title),
          content: SizedBox(
            width: availableWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_partial)
                  const Icon(Icons.warning_amber, size: 160, color: Palette.warn)
                else if (_status == 'settled')
                  const Icon(Icons.check_circle, size: 160, color: Palette.teal)
                else if (_status == 'expired' || _overdue)
                  const Icon(Icons.timer_off, size: 160)
                else if (_qr != null)
                  QrImageView(data: _qr!, size: qrSize, backgroundColor: Colors.white)
                else
                  const Icon(Icons.contactless, size: 160),
                if (_hint != null && _status == 'pending' && !_overdue)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(_hint!, textAlign: TextAlign.center, style: t.titleMedium),
                  ),
                if (widget.stable case final s? when _status == 'pending' && _gross > BigInt.zero)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      l.stableReceived(
                            fmtUnits(_gross, decimals: s.decimals),
                            fmtUnits(s.total, decimals: s.decimals),
                            s.label,
                          ) +
                          (_gross < s.total ? l.stableMissing(fmtUnits(s.total - _gross, decimals: s.decimals)) : ''),
                      textAlign: TextAlign.center,
                      style: t.titleMedium,
                    ),
                  ),
                if (widget.stable case final s? when _status == 'pending')
                  for (final o in _offers) OfferTile(db: widget.db, offer: o, decimals: s.decimals, label: s.label),
                if (_note != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _note!,
                      textAlign: TextAlign.center,
                      style: t.titleMedium?.copyWith(color: Palette.danger),
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  switch (_status) {
                    'settled' when _partial => l.partialPaid(
                      brl(_settledCents!),
                      brl(widget.stable!.cents),
                      brl(widget.stable!.cents - _settledCents!),
                    ),
                    'pending' when _overdue => l.chargeOverdue,
                    'settled' => l.paymentReceived,
                    'expired' => l.chargeExpired,
                    _ => l.waitingExpires(mmss),
                  },
                  textAlign: TextAlign.center,
                  style: t.titleMedium,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const LogoTile(size: 18),
                    const SizedBox(width: 6),
                    Text('${l.payVia} ', style: t.bodySmall?.copyWith(color: Palette.muted)),
                    const Wordmark(size: 13),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            if (_partial) FilledButton(onPressed: () => Navigator.pop(context), child: Text(l.understood)),
            if (_status == 'pending' && widget.alt != null && !_alt && !_overdue)
              TextButton(onPressed: _switchAlt, child: Text(widget.alt!.label)),
            if (_status == 'pending' && _copy != null && !_overdue)
              TextButton(
                onPressed: () => Clipboard.setData(ClipboardData(text: _copy!)),
                child: Text((_alt ? widget.alt!.copyLabel : widget.copyLabel) ?? l.copy),
              ),
            if (_status == 'pending' && widget.onCancel != null)
              TextButton(onPressed: widget.onCancel, child: Text(widget.stable == null ? l.cancelCharge : l.endCharge)),
            if (_status == 'pending')
              TextButton(
                // the charge stays valid and keeps being checked: closing never loses the payment
                onPressed: () => Navigator.pop(context),
                child: Text(widget.qr == null ? l.close : l.closeQr),
              ),
          ],
        );
      },
    );
  }
}

/// An exchange deposit waiting for the operator: it carries no reference, so only someone who saw the customer's
/// withdrawal can say it is this sale's. Confirmed = claimed and credited; rejected = never counted.
class OfferTile extends StatelessWidget {
  const OfferTile({super.key, required this.db, required this.offer, required this.decimals, required this.label});
  final AppDb db;
  final SolOffer offer;
  final int decimals;
  final String label;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = offer.minedAt.toLocal();
    final hhmm = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              l.offerArrived(
                fmtUnits(BigInt.parse(offer.units), decimals: decimals),
                label.isEmpty ? '' : ' $label',
                hhmm,
              ),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                TextButton(
                  onPressed: () => db.decideSolOffer(offer.signature, offer.chargeId, confirmed: false),
                  child: Text(l.notThisSale),
                ),
                FilledButton(
                  onPressed: () => db.decideSolOffer(offer.signature, offer.chargeId, confirmed: true),
                  child: Text(l.confirm),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
