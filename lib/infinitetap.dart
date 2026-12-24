// InfiniteTap: the InfinitePay app charges a card by NFC on this Android phone. There is no SDK and no key: the till
// opens the deeplink below, the customer taps, and the InfinitePay app opens our result deeplink with what happened
// (https://www.infinitepay.io/checkout-tap). Android side: MainActivity (channel ibirapay/infinitetap) and
// TapResultActivity, which queues every result until the till stored it.
//
// A sale's Tap is a `pending` payment with ref `iptap:<order_id>`, written BEFORE the InfinitePay app opens. Its result
// settles it (applyTapResults). There is no server-side check for a Tap (InfinitePay's payment_check needs a Checkout
// invoice), and the result carries no amount: the owner accepted settling from the result alone (11-26), protected by the
// 128-bit order id only the InfinitePay app ever sees. Measured 11-26: a failure comes back as `failure=transaction_failed`
// with no nsu/aut (the doc's example is wrong), plan ~/plans/ibirapay/infinitetap-medicao-2026-11-26.md.
import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' show BooleanExpressionOperators, StringExpressionOperators;
import 'package:flutter/services.dart';

import 'db.dart';
import 'error_log.dart';
import 'payment_provider.dart' show PixError;

/// The ref of a sale's Tap row: `iptap:<order_id>`, then `iptap:<order_id>:<nsu>` once it settled.
const tapRefPrefix = 'iptap:';

/// A sale's order id: `pdv-<sale>-<32 hex>`. Anything else in a result is not one of ours.
final _saleOrder = RegExp(r'^pdv-\d{1,12}-[0-9a-f]{32}$');
final _uuid = RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$');

enum TapOutcome { paid, failed, unknown }

/// What one result says, read positively: PAID only with a UUID nsu, an authorization code, no `failure` and no `warning`,
/// from the shop's own account. An explicit failure is FAILED. Anything else is UNKNOWN: the row stays pending for the
/// operator (expiring it could make them charge the customer twice; settling it could record money that never came).
({TapOutcome outcome, String nsu, String why}) tapVerdict(Map<String, String> q, String handle) {
  if (q.containsKey('failure')) return (outcome: TapOutcome.failed, nsu: '', why: q['failure']!);
  final warning = q['warning'] ?? '';
  if (warning.isNotEmpty) return (outcome: TapOutcome.failed, nsu: '', why: warning);
  final nsu = q['nsu'] ?? '', aut = q['aut'] ?? '';
  if (!_uuid.hasMatch(nsu) || !RegExp(r'^[A-Za-z0-9]{1,20}$').hasMatch(aut)) {
    return (outcome: TapOutcome.unknown, nsu: '', why: 'retorno sem NSU ou autorização');
  }
  if (tapHandle(q['handle'] ?? '') != tapHandle(handle)) {
    return (outcome: TapOutcome.unknown, nsu: '', why: 'retorno de outra conta InfinitePay');
  }
  return (outcome: TapOutcome.paid, nsu: nsu.toLowerCase(), why: '');
}

var _applying = Future<void>.value();

/// Writes every waiting sale result to the database, one run at a time: paid settles the row (the nsu is claimed, so it never
/// pays two rows), failed expires it, unknown leaves it pending. A result for no row of ours is dropped. The settings test's
/// own results (`teste-...`) are left for it. Never throws.
Future<void> applyTapResults(AppDb db) =>
    _applying = _applying.then((_) => _apply(db)).catchError((Object e, StackTrace st) {
      logError('InfiniteTap', e, st);
    });

Future<void> _apply(AppDb db) async {
  final results = await peekTapResults();
  if (results.isEmpty) return;
  final handle = await db.setting('ip.handle', '');
  final done = <String>[];
  for (final uri in results) {
    final q = tapResultParams(uri);
    final order = q['order_id'] ?? '';
    if (order.startsWith('teste-')) continue;
    // one result at a time: a database error leaves THAT result queued for the next run, never blocks the others
    try {
      await _applyOne(db, q, order, handle);
      done.add(uri);
    } catch (e, st) {
      logError('InfiniteTap', e, st);
    }
  }
  if (done.isNotEmpty) await ackTapResults(done);
}

Future<void> _applyOne(AppDb db, Map<String, String> q, String order, String handle) async {
  final ref = '$tapRefPrefix$order';
  // the order id comes from outside: only our exact shape reaches the query (a `%` would match other sales' rows)
  final p = !_saleOrder.hasMatch(order)
      ? null
      : await (db.select(db.payments)..where((p) => p.ref.equals(ref) | p.ref.like('$ref:%'))).getSingleOrNull();
  if (p == null) {
    logError('InfiniteTap', 'retorno de cobrança desconhecida ignorado: ${order.isEmpty ? '(sem order_id)' : order}');
    return;
  }
  final v = tapVerdict(q, handle);
  switch (v.outcome) {
    case TapOutcome.paid:
      final r = await db.settlePayment(p.id, ref: '$ref:${v.nsu}', extId: 'ip:${v.nsu}');
      if (r == SettleResult.duplicate) logError('InfiniteTap', 'NSU já usado em outra venda: venda #${p.saleId}');
    case TapOutcome.failed:
      await db.expirePayment(p.id);
      logError('InfiniteTap', 'venda #${p.saleId} não aprovada: ${v.why}');
    case TapOutcome.unknown:
      logError('InfiniteTap', 'venda #${p.saleId} segue pendente: ${v.why}');
  }
}

const _ch = MethodChannel('ibirapay/infinitetap');

/// Where the InfinitePay app sends the result (TapResultActivity's intent-filter).
const tapResultUrl = 'ibirapaycaixa://infinitetap/result';

/// Our `app_client_referrer`: the doc asks for the same string on every call.
const tapReferrer = 'IBIRAPAY';

/// The InfiniteTag as InfinitePay's deeplink takes it: no leading `$`, no spaces.
String tapHandle(String typed) => typed.trim().replaceFirst(RegExp(r'^\$'), '').trim();

/// The deeplink that starts one Tap of [cents] (integer centavos). InfinitePay's rules: at least R$ 1,00, 1 to 12
/// installments on credit, each of at least R$ 1,00. The [handle] makes the InfinitePay app refuse when it is logged
/// into another account, so the money cannot land somewhere else.
Uri tapUrl({
  required int cents,
  required String method,
  int installments = 1,
  required String orderId,
  required String handle,
}) {
  if (method != 'credit' && method != 'debit') throw ArgumentError.value(method, 'method');
  if (cents < 100) throw PixError('o InfiniteTap cobra no mínimo R\$ 1,00');
  if (installments < 1 || installments > 12 || (method == 'debit' && installments != 1)) {
    throw PixError('parcelas inválidas para o InfiniteTap: $installments');
  }
  if (cents < installments * 100) throw PixError('no InfiniteTap cada parcela precisa ser de pelo menos R\$ 1,00');
  final h = tapHandle(handle);
  if (h.isEmpty) throw PixError('informe a InfiniteTag da loja');
  if (orderId.isEmpty) throw ArgumentError.value(orderId, 'orderId');
  return Uri(
    scheme: 'infinitepaydash',
    host: 'infinitetap-app',
    queryParameters: {
      'amount': '$cents',
      'payment_method': method,
      if (method == 'credit') 'installments': '$installments',
      'order_id': orderId,
      'result_url': tapResultUrl,
      'app_client_referrer': tapReferrer,
      'handle': h,
    },
  );
}

/// A new order id: [prefix] plus 128 CSPRNG bits. Only the InfinitePay app sees it (the deeplink goes to that package
/// alone), so a forged result cannot name a charge it never saw.
String newTapOrderId(String prefix, [Random? random]) {
  final r = random ?? Random.secure();
  return '$prefix-${List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join()}';
}

/// The query of one result URI as InfinitePay sent it; empty when it is not one of ours.
Map<String, String> tapResultParams(String uri) {
  final u = Uri.tryParse(uri);
  if (u == null || u.scheme != 'ibirapaycaixa' || u.host != 'infinitetap') return const {};
  return u.queryParameters;
}

/// Whether the InfinitePay app is on this device (no app, no InfiniteTap: the till does not offer it).
Future<bool> infinitePayInstalled() async {
  try {
    return await _ch.invokeMethod<bool>('installed') ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false; // desktop: the channel only exists on Android
  }
}

/// Opens the InfinitePay app on the Tap screen.
Future<void> launchTap(Uri url) async {
  try {
    await _ch.invokeMethod<void>('launch', url.toString());
  } on PlatformException catch (e) {
    throw PixError(e.message ?? 'não consegui abrir o app InfinitePay');
  }
}

/// The results not yet stored, oldest first.
Future<List<String>> peekTapResults() async => (await _ch.invokeListMethod<String>('peek')) ?? const [];

/// Removes results the till has stored.
Future<void> ackTapResults(List<String> done) => _ch.invokeMethod<void>('ack', done);

final _changed = StreamController<void>.broadcast();
var _listening = false;

/// Fires when the till comes back from the InfinitePay app with a result waiting.
Stream<void> get tapResultsChanged {
  if (!_listening) {
    _listening = true;
    _ch.setMethodCallHandler((call) async {
      if (call.method == 'changed') _changed.add(null);
    });
  }
  return _changed.stream;
}
