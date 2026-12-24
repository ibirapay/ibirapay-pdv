import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'build_info.dart';
import 'cash_page.dart';
import 'codes.dart';
import 'db.dart';
import 'infinitetap.dart';
import 'mail_outbox.dart';
import 'sync.dart';
import 'payment_page.dart';
import 'printer.dart';
import 'product_image.dart';
import 'products_page.dart';
import 'scan_page.dart';
import 'stable_feed.dart';
import 'ui/l10n.dart';
import 'ui/theme.dart';
import 'ui/widgets.dart';
import 'variants_page.dart';

/// The Venda tab. [view] is what is on screen: the catalogue (cart + products) or the POS keypad (amount only).
/// [mode] is the shop's till.mode, which decides what the header offers (POS: Caixa/Extrato/Ajustes icons; Ambos: the
/// Catálogo | POS switch). [active] is false while another tab shows: the scanner and F-keys then belong to nobody.
class TillPage extends StatefulWidget {
  const TillPage({
    super.key,
    required this.db,
    this.view = 'catalogo',
    this.mode = 'catalogo',
    this.active = true,
    this.onSub,
    this.onOpen,
  });
  final AppDb db;
  final String view; // catalogo | pos
  final String mode; // catalogo | pos | ambos
  final bool active;
  final void Function(String view)? onSub;

  /// The header's way to the other screens: caixa | extrato | ajustes. Null (a bare page in a test): Caixa is pushed.
  final void Function(String where)? onOpen;

  @override
  State<TillPage> createState() => TillPageState();
}

class TillPageState extends State<TillPage> {
  final _decoder = ScanDecoder();
  final _cart = <CartLine>[];
  Future<void> _queue = Future.value(); // scans are handled one at a time, in order
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  String _query = '';
  String _cat = ''; // '' = Todos
  List<String> _shopCats = []; // categories the owner added with "+ Categoria" (setting catalog.categories)
  int _cents = 0; // POS keypad
  bool _limit = false;
  bool _noteOpen = false;
  final _note = TextEditingController();
  String? _notice;
  int? _resumeSaleId; // open sale that already holds money (crash, closed app): finish it
  int _lateNow = 0; // payments received outside any sale
  int _pluDigits = 6;
  String _scaleField = 'price'; // what the scale puts in the label: 'price' (cents) or 'weight' (grams)
  StableFeed? _stable; // USDT/USDC: settles charges from verified transfers while the app runs
  StreamSubscription<List<Payment>>? _stableSub;
  StreamSubscription<List<SolOffer>>? _offerSub;
  int _offers = 0; // exchange deposits waiting for the operator, whatever their sale's state
  CashSession? _shift; // the open caixa: nothing is sold without one
  String _shiftName = '';
  StreamSubscription<CashSession?>? _shiftSub;
  int? _battery; // percent while discharging (null: unknown or charging)
  Timer? _batteryTimer;
  Timer? _lnWatch; // the next round of the late-Lightning watch, while an expired row is still young
  bool _lnWatching = false;
  StreamSubscription<void>? _tapSub; // InfiniteTap results, whichever page is on top

  static const _device = MethodChannel('ibirapay/device');
  static const _maxCents = 9999999; // R$ 99.999,99

  int get _total => _cart.fold(0, (s, l) => s + l.totalCents);
  int get _items => _cart.fold(0, (s, l) => s + (l.product.unit == 'kg' ? 1 : l.qtyMilli ~/ 1000));
  bool get _isPos => widget.view == 'pos';

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    () async {
      _pluDigits = int.parse(await widget.db.setting('scale.plu_digits', '6'));
      _scaleField = await widget.db.setting('scale.field', 'price');
    }();
    loadShopCats();
    _reconcile();
    _startStable();
    if (Platform.isAndroid) _tapSub = tapResultsChanged.listen((_) => applyTapResults(widget.db));
    // the feed settles USDT/USDC at any time (a payment made while the till was off arrives with the replay):
    // surface its sale at once instead of at the next start
    _stableSub = widget.db.watchStableOutcomes().listen((_) {
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) _surface();
    });
    _offerSub = widget.db.watchOpenOffers().listen((o) {
      if (mounted) setState(() => _offers = o.length);
    });
    _shiftSub = widget.db.watchShift().listen((s) async {
      final name = s == null ? '' : await widget.db.attendantName(s);
      if (mounted) {
        setState(() {
          _shift = s;
          _shiftName = name;
        });
      }
    });
    MailPump.of(widget.db).start(); // reports queued earlier (offline, or the app was closed) go out now
    SyncPump.of(widget.db).start(); // the dashboard's data: events queued while offline, heartbeat, remote settings
    WidgetsBinding.instance.addPostFrameCallback((_) => _offerStale());
    _restoreNotice();
    if (Platform.isAndroid) {
      _pollBattery();
      _batteryTimer = Timer.periodic(const Duration(seconds: 60), (_) => _pollBattery());
    }
  }

  Future<void> _pollBattery() async {
    try {
      final r = await _device.invokeMethod<Map>('battery');
      if (r == null || !mounted) return;
      final pct = r['percent'] as int, charging = r['charging'] as bool;
      setState(() => _battery = charging ? null : pct);
    } catch (_) {
      // an old build without the method, or no battery service: no warning rather than a wrong one
    }
  }

  Future<void> loadShopCats() async {
    final cats = await widget.db.shopCategories();
    if (mounted) setState(() => _shopCats = cats);
  }

  /// After a restore (or a refused one) the owner is told once, in a dialog that stays until read.
  Future<void> _restoreNotice() async {
    final m = await widget.db.setting('restore.notice', '');
    if (m.isEmpty || !mounted) return;
    final l = context.l;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.restore, size: 40),
        title: Text(l.restoreTitle),
        content: Text(m),
        actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(l.understood))],
      ),
    );
    await widget.db.deleteSetting('restore.notice');
  }

  /// A shift left open from an earlier day is offered for closing at start, never carried on silently.
  Future<void> _offerStale() async {
    if (widget.mode == 'pos') return; // a POS till keeps one shift open on purpose: there is no shift change to remind
    final s = await widget.db.currentShift();
    if (s == null || !mounted || !isStale(s.openedAt, DateTime.now())) return;
    final who = await widget.db.attendantName(s);
    if (!mounted) return;
    final l = context.l;
    final close = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, size: 40),
        title: Text(l.staleTitle),
        content: Text(l.staleBody(who, '${s.id}', '${s.openedAt}'.substring(0, 16))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.later)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.closeNow)),
        ],
      ),
    );
    if (close == true && mounted) await _openCash();
  }

  Future<void> _openCash() async {
    if (_shift == null) {
      await ensureShift(context, widget.db);
    } else if (widget.onOpen != null) {
      widget.onOpen!('caixa');
    } else {
      await Navigator.push<void>(context, MaterialPageRoute(builder: (_) => CashPage(db: widget.db)));
    }
  }

  Future<void> _startStable() async {
    try {
      final setup = await openStable(widget.db);
      if (setup == null || !mounted) return;
      _stable = StableFeed(
        widget.db,
        setup,
        onError: (m) {
          if (mounted) _say(m);
        },
      )..start();
    } catch (e) {
      if (mounted) _say(context.l.stableOff('$e'));
    }
  }

  /// The USDT/USDC feed read its settings once, so it restarts when Ajustes closes.
  Future<void> restartStable() async {
    final old = _stable;
    _stable = null;
    old?.stop();
    if (mounted) await _startStable();
  }

  @override
  void dispose() {
    _tapSub?.cancel();
    _stable?.stop();
    _stableSub?.cancel();
    _offerSub?.cancel();
    _shiftSub?.cancel();
    _batteryTimer?.cancel();
    _lnWatch?.cancel();
    MailPump.of(widget.db).stop();
    SyncPump.of(widget.db).stop();
    HardwareKeyboard.instance.removeHandler(_onKey);
    _search.dispose();
    _searchFocus.dispose();
    _note.dispose();
    super.dispose();
  }

  bool _onKey(KeyEvent e) {
    if (!widget.active || !(ModalRoute.of(context)?.isCurrent ?? false)) return false; // another tab, dialog or page
    if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.f2) {
      _charge();
      return true;
    }
    if (_isPos) return _posKey(e); // digits there are an amount, never a scanner
    if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.f3) {
      _searchFocus.requestFocus();
      return true;
    }
    if (e is KeyRepeatEvent) return false;
    final code = _decoder.add(hidUsage: e.physicalKey.usbHidUsage, down: e is KeyDownEvent, at: e.timeStamp);
    if (code != null) _enqueueCode(code);
    return false;
  }

  static final _digitKeys = {
    for (var d = 0; d < 10; d++) ...{
      LogicalKeyboardKey(LogicalKeyboardKey.digit0.keyId + d): '$d',
      LogicalKeyboardKey(LogicalKeyboardKey.numpad0.keyId + d): '$d',
    },
  };

  /// The POS keypad from a keyboard: digits (top row and numpad), Backspace, Esc/Delete, Enter charges. Never while a
  /// text field (the description) has focus, and never with a modifier held: those keys belong to the field and the OS.
  bool _posKey(KeyEvent e) {
    if (e is KeyUpEvent) return false;
    final hw = HardwareKeyboard.instance;
    if (hw.isShiftPressed || hw.isControlPressed || hw.isAltPressed || hw.isMetaPressed) return false;
    final focus = FocusManager.instance.primaryFocus?.context;
    if (focus != null &&
        (focus.widget is EditableText || focus.findAncestorWidgetOfExactType<EditableText>() != null)) {
      return false;
    }
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.backspace) {
      _pos('del');
    } else if (e is KeyRepeatEvent) {
      return false; // a held digit or Enter must not repeat
    } else if (k == LogicalKeyboardKey.escape || k == LogicalKeyboardKey.delete) {
      _pos('clr');
    } else if (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter) {
      if (_cents == 0) return false;
      _charge();
    } else if (_digitKeys[k] case final d?) {
      _pos(d);
    } else {
      return false;
    }
    return true;
  }

  /// HID scanner and camera share this queue; the future ends when that code is fully handled (dialogs included).
  Future<ScanOutcome?> _enqueueCode(String code) {
    ScanOutcome? outcome;
    final l = context.l;
    // try/catch inside: one failed lookup must not leave _queue errored, or every later scan is dropped
    _queue = _queue.then((_) async {
      try {
        outcome = await _handleCode(code);
      } catch (e) {
        final m = l.scanReadError('$e');
        _say(m);
        outcome = (text: m, ok: false);
      }
    });
    return _queue.then((_) => outcome);
  }

  /// Handles one scanned code; the outcome is what the camera page confirms to the operator (null = nothing to say).
  Future<ScanOutcome?> _handleCode(String code) async {
    final l = context.l;
    if (_charging) return (text: l.chargingNow, ok: false); // the cart is locked while a charge is being opened
    // a scanner typing into a focused search box would leave the barcode there
    _search.clear();
    _searchFocus.unfocus();
    setState(() {
      _query = '';
      _notice = null;
    });
    final db = widget.db;
    var p = await db.productByCode(code);
    if (p != null) return _added(p);
    final box = await db.packByCode(code); // a box barcode sells the whole box, in units
    if (box != null) {
      final units = box.$1.factorMilli ~/ 1000;
      final refusal = _addUnits(box.$2, units);
      return refusal == null ? (text: l.scanBox('$units', box.$2.name), ok: true) : (text: refusal, ok: false);
    }

    final label = parseScaleLabel(code, pluDigits: _pluDigits);
    if (label != null) {
      p = await db.productByCode(label.plu) ?? await _register(label.plu, weighed: true);
      if (p == null) return null;
      if (p.unit != 'kg') {
        final m = l.pluNotKg(label.plu);
        _say(m);
        return (text: m, ok: false);
      }
      final byPrice = _scaleField == 'price';
      final total = byPrice ? label.value : (label.value * p.priceCents / 1000).round();
      final qty = byPrice ? qtyMilliFromTotal(label.value, p.priceCents) : label.value;
      if (_charging) return (text: l.chargingNow, ok: false);
      setState(() => _cart.add(CartLine(product: p!, qtyMilli: qty, totalCents: total, fromScale: true)));
      return (text: l.scannedKg(p.name, fmtQty(qty, 'kg')), ok: true);
    }

    p = await _register(code);
    return p == null ? null : _added(p);
  }

  ScanOutcome _added(Product p) {
    final refusal = _addUnit(p);
    return refusal == null ? (text: context.l.scanned(p.name), ok: true) : (text: refusal, ok: false);
  }

  Future<Product?> _register(String code, {bool weighed = false}) async {
    if (!mounted) return null;
    final l = context.l;
    _say(weighed ? l.pluUnknown(code) : l.codeUnknown(code));
    return showProductForm(context, widget.db, code: code, weighed: weighed);
  }

  String? _addUnit(Product p) => _addUnits(p, 1);

  /// Adds [units] units (a box scanned adds all of them); returns the refusal message, or null when added.
  String? _addUnits(Product p, int units) {
    final l = context.l;
    if (_charging) return l.chargingNow;
    if (p.isGroup) {
      final m = l.pickVariant;
      _say(m);
      return m;
    }
    if (p.unit == 'kg') {
      final m = l.soldByKg(p.name);
      _say(m);
      return m;
    }
    // same price only: a price edited mid-sale starts its own line, so unit price x qty always equals the total
    final i = _cart.indexWhere((l) => l.product.id == p.id && l.product.priceCents == p.priceCents && !l.fromScale);
    setState(() {
      if (i < 0) {
        _cart.add(CartLine(product: p, qtyMilli: 1000 * units, totalCents: p.priceCents * units));
      } else {
        _cart[i]
          ..qtyMilli += 1000 * units
          ..totalCents += p.priceCents * units;
      }
      _notice = null;
    });
    return null;
  }

  /// A tap on a catalogue card: one more unit; a group asks which size/colour first.
  Future<void> _pick(Product chosen) async {
    var p = chosen;
    if (p.isGroup) {
      final v = await showVariantPicker(context, widget.db, p);
      if (v == null || !mounted) return;
      p = v;
    }
    _addUnit(p);
  }

  void _decrement(int i) => setState(() {
    if (_charging) return;
    final l = _cart[i];
    if (l.fromScale || l.qtyMilli <= 1000) {
      _cart.removeAt(i);
    } else {
      l
        ..qtyMilli -= 1000
        ..totalCents -= l.product.priceCents;
    }
  });

  void _increment(int i) => setState(() {
    if (_charging) return;
    final l = _cart[i];
    if (l.fromScale) return; // a weighing is a line of its own
    l
      ..qtyMilli += 1000
      ..totalCents += l.product.priceCents;
  });

  void _say(String msg) => setState(() => _notice = msg);

  void _pos(String k) => setState(() {
    _limit = false;
    if (k == 'clr') {
      _cents = 0;
    } else if (k == 'del') {
      _cents ~/= 10;
    } else {
      final n = _cents * 10 + int.parse(k);
      if (n > _maxCents) {
        _limit = true;
      } else {
        _cents = n;
      }
    }
  });

  /// The one line of a POS sale: the hidden "Venda avulsa" product (no stock) at the typed amount and description.
  Future<List<CartLine>> _posLines(int cents, String note) async {
    final p = await widget.db.posProduct();
    return [
      CartLine(
        product: p.copyWith(priceCents: cents, name: note.isEmpty ? p.name : note),
        qtyMilli: 1000,
        totalCents: cents,
      ),
    ];
  }

  bool _charging = false; // set before the first await: a double tap or F2 + tap must not open two payments

  Future<void> _charge() async {
    if (_charging) return;
    final l = context.l;
    // what is charged is frozen here, before any await: the mode, the amount and a copy of the lines, so a scan or a
    // switch to the other view while the checks run cannot change what the customer pays
    final pos = _isPos, cents = _cents, note = _note.text.trim();
    final snapshot = [
      for (final c in _cart)
        CartLine(product: c.product, qtyMilli: c.qtyMilli, totalCents: c.totalCents, fromScale: c.fromScale),
    ];
    if (pos ? cents == 0 : snapshot.isEmpty) return pos ? null : _say(l.cartEmpty);
    _charging = true;
    try {
      // no caixa UI in POS mode: the first sale opens the system shift silently (owner 11-13)
      if (widget.mode == 'pos') {
        await widget.db.ensurePosShift();
      } else if (!await ensureShift(context, widget.db) || !mounted) {
        return;
      }
      if (!pos && (!await _expiredOk(snapshot) || !mounted)) return;
      final lines = pos ? await _posLines(cents, note) : snapshot;
      final total = lines.fold(0, (t, c) => t + c.totalCents);
      if (!mounted) return;
      final id = await Navigator.push<int>(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentPage(db: widget.db, total: total, lines: lines),
        ),
      );
      // whatever the page left behind (a committed sale, a cancelled one, an ended charge): its late money is watched here
      _watchLateLn();
      if (id == null) return;
      setState(() {
        if (pos) {
          _cents = 0;
          _note.clear();
          _noteOpen = false;
        } else {
          _cart.clear();
        }
      });
      await _done(id);
    } finally {
      _charging = false;
    }
  }

  /// A cart that would take stock past its expiry date is confirmed first (no PIN: that is for refunds only): a product
  /// that tracks lots is sold from the lots still good first; only what is left past them is expired. Returns false when
  /// the operator backs out.
  Future<bool> _expiredOk(List<CartLine> cart) async {
    final l = context.l;
    final qty = <int, int>{};
    for (final line in cart) {
      qty[line.product.id] = (qty[line.product.id] ?? 0) + line.qtyMilli;
    }
    final lines = <String>[];
    for (final e in qty.entries) {
      final p = await (widget.db.select(widget.db.products)..where((x) => x.id.equals(e.key))).getSingle();
      if (!p.trackLots) continue;
      final expired = await widget.db.expiredMilli(p.id, DateTime.now());
      if (expired <= 0) continue;
      final fresh = p.stockMilli - expired;
      final eaten = e.value - (fresh > 0 ? fresh : 0);
      if (eaten > 0) lines.add(l.expiredLine(p.name, fmtQty(eaten < expired ? eaten : expired, p.unit)));
    }
    if (lines.isEmpty) return true;
    if (!mounted) return false;
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, size: 40),
        title: Text(l.expiredTitle),
        content: Text('${lines.join('\n')}\n\n${l.sellAnywayAsk}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.back)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.sellAnyway)),
        ],
      ),
    );
    return go == true && mounted;
  }

  /// Confirmation + receipt (comprovante não fiscal): the same lines on screen and on paper.
  Future<void> _done(int saleId) async {
    final l = context.l;
    final s = await widget.db.sale(saleId);
    final lines = await widget.db.saleLines(saleId);
    final pays = (await widget.db.watchPayments(saleId).first).where((p) => p.status == 'settled').toList();
    final change = pays.fold(0, (t, p) => t + p.changeCents);
    final when = '${s.committedAt ?? s.createdAt}'.substring(0, 16);
    final items = [
      for (final (i, unit) in lines)
        (name: i.name, qty: '${fmtQty(i.qtyMilli, unit)}${unit == 'kg' ? '' : ' un'}', cents: i.totalCents),
    ];
    final paid = [
      for (final p in pays)
        (
          label: '${railNames[p.rail] ?? p.rail}${mpLabel(p.ref)}${p.sats == null ? '' : ' · ${p.sats} sats'}',
          cents: p.amountCents,
          note: p.rail == 'ln' && p.ref != null ? 'hash ${p.ref!.substring(0, 16)}…' : null,
        ),
    ];
    _say(
      change > 0
          ? l.saleDoneChange('$saleId', brl(s.totalCents), brl(change))
          : l.saleDoneTotal('$saleId', brl(s.totalCents)),
    );
    if (!mounted) return;
    Future<void> printIt() async {
      try {
        final cols = int.tryParse(await widget.db.setting('print.cols', '32')) ?? 32;
        await printReceipt(
          receiptText(
            saleId: saleId,
            when: when,
            items: items,
            totalCents: s.totalCents,
            pays: paid,
            changeCents: change,
            cols: cols,
          ),
        );
      } on PrintError catch (e) {
        _say(l.printFailed('$e'));
      }
    }

    final t = Theme.of(context).textTheme;
    Widget row(String a, String b, [TextStyle? st]) => Row(
      children: [
        Expanded(child: Text(a, style: st)),
        Text(b, style: (st ?? t.bodyMedium)?.merge(tabular)),
      ],
    );
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.check_circle, size: 72, color: Palette.teal),
        title: Text(l.saleDone('$saleId')),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(when, textAlign: TextAlign.center, style: t.bodySmall),
                const Divider(),
                for (final i in items) row('${i.name}  ${i.qty}', brl(i.cents)),
                const Divider(),
                row(l.total, brl(s.totalCents), t.titleLarge),
                const SizedBox(height: 8),
                for (final p in paid) ...[
                  row(p.label, brl(p.cents)),
                  if (p.note != null) Text(p.note!, style: t.bodySmall),
                ],
                if (change > 0) row(l.change, brl(change), t.headlineSmall),
              ],
            ),
          ),
        ),
        actions: [
          if (!Platform.isWindows) // no receipt printer on the Windows till in v1 (printer.dart refuses)
            OutlinedButton.icon(onPressed: printIt, icon: const Icon(Icons.print), label: Text(l.print)),
          FilledButton(autofocus: true, onPressed: () => Navigator.pop(ctx), child: Text(l.newSale)),
        ],
      ),
    );
  }

  /// At start: reconcile provider payments, then surface money needing operator attention.
  Future<void> _reconcile() async {
    try {
      final ln = await openLn(widget.db);
      if (ln != null) {
        await reconcilePendingLn(widget.db, ln);
        ln.close();
      }
    } catch (e) {
      if (mounted) _say(context.l.lnCheckFailed('$e'));
    }
    try {
      for (final pv in (await openProviders(widget.db)).values) {
        try {
          await reconcilePending(widget.db, pv);
        } finally {
          pv.close();
        }
      }
    } catch (e) {
      if (mounted) _say(context.l.mpCheckFailed('$e'));
    }
    // a Tap that ended while the till was not running (killed during the charge): its result waits in the queue
    if (Platform.isAndroid) await applyTapResults(widget.db);
    await _surface();
    _watchLateLn();
  }

  /// A Lightning row the operator ended, or that expired, can still be paid: the invoice is alive on the node until its
  /// own window closes, and the payment page that used to check it every second is gone by then. So whenever a payment
  /// page closes and such a row is still young, the till keeps asking the node for a while. A payment that arrives late
  /// is recorded at the counter, not at the next restart.
  Future<void> _watchLateLn() async {
    if (!mounted || _lnWatch != null || _lnWatching) return;
    if ((await widget.db.recentlyExpired('ln', since: qrWindow + const Duration(minutes: 2))).isEmpty) return;
    _lnWatch = Timer(const Duration(seconds: 15), _checkLateLn);
  }

  Future<void> _checkLateLn() async {
    _lnWatch = null;
    _lnWatching = true;
    try {
      final ln = await openLn(widget.db);
      if (ln != null) {
        await reconcilePendingLn(widget.db, ln);
        ln.close();
      }
      await _surface();
    } catch (_) {
      // the node briefly unreachable: the row stays as it is and the next round asks again
    }
    _lnWatching = false;
    if (mounted) await _watchLateLn();
  }

  /// Money needing the operator: an open sale holding settled money (Retomar) and payments outside any sale. Both are
  /// listed under "avisos do caixa".
  Future<void> _surface() async {
    final open = await widget.db.openSalesWithMoney();
    final late = await widget.db.latePayments();
    if (!mounted) return;
    setState(() {
      _resumeSaleId = open.isEmpty ? null : open.first.id;
      _lateNow = late.length;
    });
  }

  int get _avisos => (_resumeSaleId == null ? 0 : 1) + (_lateNow > 0 ? 1 : 0) + (_offers > 0 ? 1 : 0);

  /// Every undecided exchange deposit, also the ones of a sale already closed: they never just vanish.
  Future<void> _showOffers() => showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(context.l.offersDialogTitle),
      content: StreamBuilder<List<SolOffer>>(
        stream: widget.db.watchOpenOffers(),
        builder: (ctx, s) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final o in s.data ?? const <SolOffer>[]) OfferTile(db: widget.db, offer: o, decimals: 6, label: ''),
            ],
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l.close))],
    ),
  );

  Future<void> _showAvisos() async {
    final l = context.l, t = Theme.of(context).textTheme;
    Widget card(String text, String action, VoidCallback go) => Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(text, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            ),
            TextButton(onPressed: go, child: Text(action)),
          ],
        ),
      ),
    );
    Widget body(BuildContext ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.avisosTitle, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        if (_resumeSaleId != null)
          card(l.resumeSale('$_resumeSaleId'), l.resume, () {
            Navigator.pop(ctx);
            _resume();
          }),
        if (_lateNow > 0)
          card(l.latePaid('$_lateNow'), l.tabStatement, () {
            Navigator.pop(ctx);
            widget.onOpen?.call('extrato');
          }),
        if (_offers > 0)
          card(l.offersPending('$_offers'), l.avisosView, () {
            Navigator.pop(ctx);
            _showOffers();
          }),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: () => Navigator.pop(ctx), child: Text(l.close)),
      ],
    );
    if (isDesktopWide(context)) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: body(ctx)),
          ),
        ),
      );
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => SingleChildScrollView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: body(ctx)),
    );
  }

  Future<void> _resume() async {
    if (widget.mode == 'pos') {
      await widget.db.ensurePosShift(); // same system shift as the sales: its cash lands in a shift that exists
    } else if (!await ensureShift(context, widget.db) || !mounted) {
      return; // its cash would land in a drawer with no shift
    }
    if (!mounted) return;
    final s = await widget.db.sale(_resumeSaleId!);
    if (!mounted) return;
    final id = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentPage(db: widget.db, total: s.totalCents, saleId: s.id),
      ),
    );
    setState(() => _resumeSaleId = null);
    if (id != null) await _done(id);
    await _reconcile();
  }

  bool get _hasCamera => Platform.isAndroid; // mobile_scanner has no desktop implementation

  /// Camera scan: stays open for several items; every code goes through the same queue as the HID scanner.
  Future<void> _scan() {
    final l = context.l;
    return Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ScanPage(onCode: _enqueueCode, status: () => l.totalAmount(brl(_total))),
      ),
    );
  }

  Future<void> _newCategory() async {
    final l = context.l;
    final name = await promptText(context, title: l.catNew, label: l.catName, cancel: l.cancel, ok: l.save);
    final n = name == null || name.trim() == l.catAll ? null : await widget.db.addShopCategory(name);
    if (n == null) return;
    await loadShopCats();
    if (mounted) setState(() => _cat = n);
  }

  // ---------------------------------------------------------------- presentation

  /// Logo + name, and who holds the till (tap = the caixa screen, or Abrir caixa when closed).
  /// A POS-only till shows none of that (owner 11-13): its shift is the system one, nobody operates it.
  Widget _header(AppLocalizations l) {
    final s = _shift;
    final pos = widget.mode == 'pos';
    final stale = s != null && !pos && isStale(s.openedAt, DateTime.now());
    final strip = s == null
        ? l.shiftClosed
        : (stale ? l.shiftStale : l.shiftSince)(_shiftName, '${s.openedAt}'.substring(stale ? 0 : 11, 16));
    Widget icon(IconData i, String tip, String where) => IconButton(
      tooltip: tip,
      style: IconButton.styleFrom(
        backgroundColor: Palette.surface,
        side: const BorderSide(color: Palette.hairline),
        minimumSize: const Size(44, 44),
      ),
      icon: Icon(i, size: 22),
      onPressed: () => widget.onOpen?.call(where),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          // only who holds the till (owner 10-28: no logo, store name or online notice in this header); tap = Caixa
          if (!pos)
            Expanded(
              child: InkWell(
                onTap: _openCash,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      strip,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: s == null ? Palette.danger : (stale ? Palette.warn : Palette.ink),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            const Expanded(child: SizedBox()),
          if (widget.mode == 'pos') ...[
            icon(Icons.receipt_long_outlined, l.tabStatement, 'extrato'),
            const SizedBox(width: 6),
            icon(Icons.settings_outlined, l.tabSettings, 'ajustes'),
          ] else if (widget.mode == 'ambos')
            _SubSwitch(view: widget.view, catalog: l.modeCatalog, pos: l.modePos, onSub: widget.onSub),
        ],
      ),
    );
  }

  Widget _banners(AppLocalizations l) => Column(
    children: [
      if (_battery != null && _battery! <= 20) StatusBanner(l.batteryLow('$_battery'), kind: BannerKind.warn),
      if (buildWarning() case final w?) // not an official build: one slim line, as before
        Container(
          color: Palette.danger,
          alignment: Alignment.center,
          height: 22,
          margin: const EdgeInsets.only(bottom: 8),
          child: Text(
            w,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      if (_avisos > 0) StatusBanner(l.avisosCount(_avisos), action: l.avisosView, onAction: _showAvisos),
      if (_notice != null) StatusBanner(_notice!, onClose: () => setState(() => _notice = null)),
    ],
  );

  Widget _searchRow(AppLocalizations l) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            controller: _search,
            focusNode: _searchFocus,
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.searchProductHint),
            onChanged: (v) => setState(() => _query = v.trim()),
          ),
        ),
        if (_hasCamera) ...[
          const SizedBox(width: 8),
          ExcludeFocus(
            child: IconButton.filled(
              tooltip: l.scanTitle,
              style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
              onPressed: _scan,
              icon: const Icon(Icons.qr_code_scanner),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _chips(AppLocalizations l, List<String> cats) => SizedBox(
    height: 48,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      children: [
        for (final c in ['', ...cats])
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(c.isEmpty ? l.catAll : c),
              showCheckmark: false,
              selected: _cat == c,
              onSelected: (_) => setState(() => _cat = c),
            ),
          ),
        ActionChip(avatar: const Icon(Icons.add, size: 18), label: Text(l.catNew), onPressed: _newCategory),
      ],
    ),
  );

  Widget _card(Product p, TextTheme t) {
    final inCart = _cart
        .where((x) => x.product.id == p.id)
        .fold(0, (s, x) => s + (x.product.unit == 'kg' ? 1 : x.qtyMilli ~/ 1000));
    final wide = isDesktopWide(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: inCart > 0 ? Palette.teal : Palette.hairline, width: inCart > 0 ? 2 : 1),
      ),
      child: InkWell(
        onTap: () => _pick(p),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: wide ? 96 : 64,
                    width: double.infinity,
                    decoration: BoxDecoration(color: Palette.bg, borderRadius: BorderRadius.circular(12)),
                    alignment: Alignment.center,
                    child: p.isGroup
                        ? const Icon(Icons.style_outlined, size: 32, color: Palette.tealText)
                        : ProductThumb(p.imagePath, size: wide ? 72 : 56),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Text(
                      p.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    p.isGroup ? '' : '${brl(p.priceCents)}${p.unit == 'kg' ? '/kg' : ''}',
                    style: t.titleSmall?.merge(tabular).copyWith(color: Palette.tealText, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            if (inCart > 0)
              Positioned(
                top: 6,
                right: 6,
                child: CircleAvatar(
                  radius: 12,
                  backgroundColor: Palette.teal,
                  child: Text(
                    '$inCart',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Chips + grid, from one stream of every product: the filter is by name/code and category.
  Widget _catalog(AppLocalizations l, TextTheme t, {required bool compact}) {
    final wide = isDesktopWide(context);
    return StreamBuilder<List<Product>>(
      stream: widget.db.watchProducts(''),
      builder: (context, snap) {
        final all = [
          for (final p in snap.data ?? const <Product>[])
            if (p.active) p,
        ];
        final cats = {
          ..._shopCats,
          for (final p in all)
            if (p.category != null && p.category!.isNotEmpty) p.category!,
        }.toList()..sort();
        final q = _query.toLowerCase();
        final list = [
          for (final p in all)
            // a variant is picked through its group, unless the search names it
            if ((p.parentId == null || q.isNotEmpty) &&
                (_cat.isEmpty ||
                    p.category == _cat ||
                    // a group has no category of its own: it shows under the category of any of its variants
                    (p.isGroup && all.any((v) => v.parentId == p.id && v.category == _cat))) &&
                (q.isEmpty || p.name.toLowerCase().contains(q) || p.code.toLowerCase().contains(q)))
              p,
        ];
        return Column(
          children: [
            _chips(l, cats),
            Expanded(
              child: list.isEmpty
                  ? Center(child: Text(l.noProducts))
                  : GridView.builder(
                      padding: EdgeInsets.fromLTRB(wide ? 20 : 12, 4, wide ? 20 : 12, wide ? 20 : 8),
                      gridDelegate: compact
                          ? const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              childAspectRatio: .98,
                            )
                          : SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: wide ? 180 : 190,
                              mainAxisSpacing: wide ? 14 : 8,
                              crossAxisSpacing: wide ? 14 : 8,
                              childAspectRatio: .98,
                            ),
                      itemCount: list.length,
                      itemBuilder: (_, i) => _card(list[i], t),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _cartBar(AppLocalizations l, TextTheme t) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
    child: Material(
      color: Palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Palette.hairline),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: _openCart,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.cartItems(_items), style: t.bodySmall?.copyWith(color: Palette.muted)),
                    Text(brl(_total), style: t.titleMedium?.merge(tabular).copyWith(fontWeight: FontWeight.w800)),
                    Text(
                      l.cartView,
                      style: t.labelMedium?.copyWith(color: Palette.tealText, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: FilledButton(onPressed: _charge, child: Text(l.charge)),
          ),
        ],
      ),
    ),
  );

  /// The cart lines, with + and - (a scale weighing only has -). [panel]: the desktop cart's row, a tile + name +
  /// "price · line total" and a - qty + stepper, instead of the phone page's card.
  List<Widget> _cartRows(AppLocalizations l, TextTheme t, {VoidCallback? refresh, bool panel = false}) {
    void dec(int i) {
      _decrement(i);
      refresh?.call();
    }

    void inc(int i) {
      _increment(i);
      refresh?.call();
    }

    if (panel) {
      Widget step(IconData icon, String tip, VoidCallback? f) => SizedBox.square(
        dimension: 38,
        child: IconButton(
          tooltip: tip,
          padding: EdgeInsets.zero,
          style: IconButton.styleFrom(
            backgroundColor: Palette.surface,
            side: const BorderSide(color: Palette.hairline),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          icon: Icon(icon, size: 20),
          onPressed: f,
        ),
      );
      return [
        for (final (i, line) in _cart.indexed)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: i == 0 ? null : const Border(top: BorderSide(color: Palette.hairline)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: Palette.bg, borderRadius: BorderRadius.circular(11)),
                  alignment: Alignment.center,
                  child: ProductThumb(line.product.imagePath, size: 36),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${brl(line.product.priceCents)}${line.product.unit == 'kg' ? '/kg' : ''}'
                        ' · ${brl(line.totalCents)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall?.merge(tabular).copyWith(color: Palette.muted),
                      ),
                    ],
                  ),
                ),
                step(Icons.remove, l.removeOne, () => dec(i)),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 30),
                  child: Text(
                    fmtQty(line.qtyMilli, line.product.unit),
                    textAlign: TextAlign.center,
                    style: t.titleSmall?.merge(tabular).copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                step(Icons.add, l.addOne, line.fromScale ? null : () => inc(i)),
              ],
            ),
          ),
      ];
    }
    return [
      for (final (i, line) in _cart.indexed)
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
            child: Row(
              children: [
                ProductThumb(line.product.imagePath, size: 44),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(line.product.name, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text(
                        '${fmtQty(line.qtyMilli, line.product.unit)} × ${brl(line.product.priceCents)}'
                        '${line.product.unit == 'kg' ? '/kg' : ''}',
                        style: t.bodySmall?.copyWith(color: Palette.muted),
                      ),
                    ],
                  ),
                ),
                Text(brl(line.totalCents), style: t.titleSmall?.merge(tabular).copyWith(fontWeight: FontWeight.w700)),
                IconButton(
                  tooltip: l.removeOne,
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () => dec(i),
                ),
                if (!line.fromScale)
                  IconButton(tooltip: l.addOne, icon: const Icon(Icons.add_circle_outline), onPressed: () => inc(i)),
              ],
            ),
          ),
        ),
    ];
  }

  /// Phone: "Ver carrinho" opens the lines to edit before charging.
  Future<void> _openCart() async {
    final charge = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setS) {
            final l = ctx.l, t = Theme.of(ctx).textTheme;
            if (_cart.isEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (ctx.mounted) Navigator.pop(ctx);
              });
            }
            return ExcludeFocus(
              child: Scaffold(
                appBar: AppBar(title: Text(l.cartTitle)),
                body: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                        children: [
                          ..._cartRows(l, t, refresh: () => setS(() {})),
                          OutlinedButton(
                            onPressed: () {
                              setState(_cart.clear);
                              Navigator.pop(ctx);
                            },
                            child: Text(l.cancelSale),
                          ),
                        ],
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Text(l.total, style: t.titleMedium),
                                const Spacer(),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      brl(_total),
                                      style: t.headlineSmall?.merge(tabular).copyWith(fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            FilledButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: Text(l.chargeAmount(brl(_total))),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
    if (charge == true && mounted) await _charge();
  }

  /// Desktop: the cart is always beside the catalogue.
  Widget _cartPanel(AppLocalizations l, TextTheme t, {required double width}) => Container(
    width: width,
    decoration: const BoxDecoration(
      color: Palette.surface,
      border: Border(left: BorderSide(color: Palette.hairline)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(l.cartTitle, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const Spacer(),
              if (_cart.isNotEmpty) Text(l.cartItems(_items), style: t.bodyMedium?.copyWith(color: Palette.muted)),
            ],
          ),
        ),
        Expanded(
          child: _cart.isEmpty
              ? Center(
                  child: Text(l.cartEmptyHint, style: t.titleMedium?.copyWith(color: Palette.muted)),
                )
              : ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: _cartRows(l, t, panel: true)),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    l.total,
                    style: t.titleMedium?.copyWith(color: Palette.muted, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        brl(_total),
                        style: t.headlineMedium?.merge(tabular).copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: _charge, child: Text(l.chargeF2)),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: _cart.isEmpty ? null : () => setState(_cart.clear), child: Text(l.cancelSale)),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _key(String k, {Color? bg, Color? fg, IconData? icon, String? tip, double font = 28}) => Material(
    color: bg ?? Palette.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: bg == null ? Palette.hairline : Colors.transparent),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _pos(k),
      child: Center(
        child: icon == null
            ? Text(
                k,
                style: TextStyle(fontSize: font, fontWeight: FontWeight.w600, color: Palette.ink),
              )
            : Semantics(
                label: tip,
                child: Icon(icon, size: font + 2, color: fg),
              ),
      ),
    ),
  );

  Widget _amountText(TextTheme t, {TextStyle? style}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        brl(_cents),
        style: (style ?? t.displayMedium)
            ?.merge(tabular)
            .copyWith(fontWeight: FontWeight.w800, color: _cents == 0 ? Palette.outline : Palette.ink),
      ),
    ),
  );

  /// The 12 keys; [keyHeight] null = the rows share the height they are given (phone), else fixed rows (desktop).
  Widget _keypad(AppLocalizations l, {double? keyHeight, double font = 28}) {
    final gap = keyHeight == null ? 8.0 : 10.0;
    Widget row(List<Widget> keys) {
      final r = Row(
        children: [
          for (final (i, k) in keys.indexed) ...[if (i > 0) SizedBox(width: gap), Expanded(child: k)],
        ],
      );
      return keyHeight == null ? Expanded(child: r) : SizedBox(height: keyHeight, child: r);
    }

    Widget k(String d) => _key(d, font: font);
    return Column(
      mainAxisSize: keyHeight == null ? MainAxisSize.max : MainAxisSize.min,
      children: [
        row([k('1'), k('2'), k('3')]),
        SizedBox(height: gap),
        row([k('4'), k('5'), k('6')]),
        SizedBox(height: gap),
        row([k('7'), k('8'), k('9')]),
        SizedBox(height: gap),
        row([
          _key('clr', bg: Palette.danger, fg: Colors.white, icon: Icons.close, tip: l.posClear, font: font),
          k('0'),
          _key(
            'del',
            bg: Palette.yellow,
            fg: Palette.ink,
            icon: Icons.backspace_outlined,
            tip: l.posBackspace,
            font: font,
          ),
        ]),
      ],
    );
  }

  /// Amount only, as the old TPOS did: digits fill from the right in cents.
  Widget _posBody(AppLocalizations l, TextTheme t) {
    if (isDesktopWide(context)) return _posDesk(l, t);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          children: [
            Text(l.posAmountLabel, style: t.bodyMedium?.copyWith(color: Palette.muted)),
            _amountText(t),
            if (_limit)
              Text(
                l.posMax,
                style: const TextStyle(color: Palette.danger, fontWeight: FontWeight.w600),
              ),
            ExcludeFocus(
              child: TextButton(
                onPressed: () => setState(() => _noteOpen = !_noteOpen),
                child: Text(_noteOpen ? l.posDescriptionHide : l.posDescription),
              ),
            ),
            if (_noteOpen)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: TextField(
                  controller: _note,
                  decoration: InputDecoration(hintText: l.posDescriptionHint),
                ),
              ),
            Expanded(
              child: ExcludeFocus(
                child: Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 8), child: _keypad(l)),
              ),
            ),
            ExcludeFocus(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _cents == 0 ? null : _charge,
                    child: Text(_cents == 0 ? l.charge : l.chargeAmount(brl(_cents))),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// "Também vale o teclado numérico: [Enter] cobra, [Backspace] apaga, [Esc] limpa", on one line.
  Widget _keyHint(AppLocalizations l) {
    Widget kbd(String s) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(6),
        border: const Border(
          top: BorderSide(color: Palette.hairline),
          left: BorderSide(color: Palette.hairline),
          right: BorderSide(color: Palette.hairline),
          bottom: BorderSide(color: Palette.hairline, width: 2),
        ),
      ),
      child: Text(
        s,
        style: const TextStyle(fontWeight: FontWeight.w700, color: Palette.ink),
      ),
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontSize: 13, color: Palette.muted),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${l.deskKeysIntro} '),
            kbd('Enter'),
            Text(' ${l.deskKeyCharge}, '),
            kbd('Backspace'),
            Text(' ${l.deskKeyErase}, '),
            kbd('Esc'),
            Text(' ${l.deskKeyClear}'),
          ],
        ),
      ),
    );
  }

  /// Wide POS: amount and keypad on the left, the side panel (description, last sales, total, Cobrar) on the right.
  Widget _posDesk(AppLocalizations l, TextTheme t) {
    final left = Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.posAmountLabel, style: t.bodyMedium?.copyWith(color: Palette.muted)),
                  const SizedBox(height: 6),
                  _amountText(t, style: t.displayLarge?.copyWith(fontSize: 76)),
                  SizedBox(
                    height: 28,
                    child: _limit
                        ? Text(
                            l.posMax,
                            style: const TextStyle(color: Palette.danger, fontWeight: FontWeight.w600),
                          )
                        : null,
                  ),
                  ExcludeFocus(child: _keypad(l, keyHeight: 78, font: 32)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _keyHint(l), // one line, may be wider than the keypad
          ],
        ),
      ),
    );
    final side = Container(
      width: 400,
      decoration: const BoxDecoration(
        color: Palette.surface,
        border: Border(left: BorderSide(color: Palette.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.tabSale, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                // typeable: the keypad's keys exclude focus, this field must not
                TextField(
                  controller: _note,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(hintText: l.posDescriptionHint),
                ),
                const SizedBox(height: 18),
                Text(
                  l.deskLastSales.toUpperCase(),
                  style: t.labelMedium?.copyWith(color: Palette.muted, letterSpacing: .6, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          Expanded(child: ExcludeFocus(child: _recentSales(l, t))),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: ExcludeFocus(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        l.total,
                        style: t.titleMedium?.copyWith(color: Palette.muted, fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      Text(brl(_cents), style: t.headlineMedium?.merge(tabular).copyWith(fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: _cents == 0 ? null : _charge,
                    child: Text(_cents == 0 ? l.charge : l.chargeAmount(brl(_cents))),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: left),
        side,
      ],
    );
  }

  late final _recent = widget.db.watchRecentSales(); // first listened to by the wide POS panel

  Widget _recentSales(AppLocalizations l, TextTheme t) => StreamBuilder<List<(Sale, List<String>)>>(
    stream: _recent,
    builder: (context, snap) => ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        for (final (s, rails) in snap.data ?? const <(Sale, List<String>)>[])
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Palette.hairline)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '#${s.id}${rails.isEmpty ? '' : ' · ${[for (final r in rails) railLabel(l, r)].join(' + ')}'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${s.committedAt ?? s.createdAt}'.substring(11, 16),
                        style: t.bodySmall?.copyWith(color: Palette.muted),
                      ),
                    ],
                  ),
                ),
                Text(brl(s.totalCents), style: t.titleSmall?.merge(tabular).copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l, t = Theme.of(context).textTheme;
    // ExcludeFocus: a clicked button must not keep focus, or the scanner's Enter would press it. The search box is
    // outside it, so it can be typed in.
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 600;
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExcludeFocus(child: _header(l)),
                ExcludeFocus(child: _banners(l)),
                Expanded(
                  child: _isPos
                      ? _posBody(l, t) // its description field must be typeable: only the keys exclude focus
                      : compact
                      ? Column(
                          children: [
                            _searchRow(l),
                            Expanded(child: ExcludeFocus(child: _catalog(l, t, compact: true))),
                            if (_cart.isNotEmpty) ExcludeFocus(child: _cartBar(l, t)),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  _searchRow(l),
                                  Expanded(child: ExcludeFocus(child: _catalog(l, t, compact: false))),
                                ],
                              ),
                            ),
                            ExcludeFocus(child: _cartPanel(l, t, width: isDesktopWide(context) ? 400 : 340)),
                          ],
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The Catálogo | POS switch of the header (Ambos mode).
class _SubSwitch extends StatelessWidget {
  const _SubSwitch({required this.view, required this.catalog, required this.pos, required this.onSub});
  final String view, catalog, pos;
  final void Function(String)? onSub;

  @override
  Widget build(BuildContext context) {
    Widget seg(String v, String label) => Semantics(
      button: true,
      selected: view == v,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => onSub?.call(v),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: view == v ? Palette.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: view == v ? Palette.hairline : Colors.transparent),
          ),
          child: Text(label, style: TextStyle(fontWeight: view == v ? FontWeight.w800 : FontWeight.w500, fontSize: 13)),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: Palette.hairline, borderRadius: BorderRadius.circular(13)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [seg('catalogo', catalog), seg('pos', pos)]),
    );
  }
}

/// Receipt suffix for Mercado Pago payments (by ref prefix).
String mpLabel(String? ref) => switch (ref ?? '') {
  final r when r.startsWith('mp:ORDTST') => ' · Mercado Pago TESTE, sem dinheiro real',
  final r when r.startsWith('mp:') => ' · Mercado Pago',
  final r when r.startsWith('mpcard:') => ' · Mercado Pago (QR)',
  final r when r.startsWith('mptap:') => ' · Mercado Pago (Tap)',
  _ => '',
};
