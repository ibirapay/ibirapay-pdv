// Pix charged through the shop's own provider account. The money lands in the shop's account;
// the PDV only creates the charge and asks whether it was paid.
import 'dart:convert';
import 'dart:io';

import 'payment_provider.dart';

export 'payment_provider.dart' show PixError;

/// Mercado Pago Pix through the Orders API (Checkout Transparente, `type: online`, method `pix`): the
/// copia e cola is a real `br.gov.bcb.pix` code, payable from any bank. (The in-person `type: qr`
/// order returns a COM.MERCADOLIBRE code, Mercado Pago app only: not used for Pix.)
/// The shop's access token is read from its file at runtime and sent only as a header: never stored
/// in the DB, never in an error message.
class MercadoPagoPix implements PaymentProvider {
  MercadoPagoPix._(this._token, this._http, this._base);

  final String _token;
  final HttpClient _http;
  final Uri _base;

  @override
  String get key => 'mp';
  @override
  String get settingValue => 'mercadopago';
  @override
  String get name => 'Mercado Pago';
  @override
  bool get hasTap => true;

  /// [base] is only for tests (a loopback fake of the API).
  static MercadoPagoPix fromToken(String token, {Uri? base}) => MercadoPagoPix._(
    token,
    HttpClient()..connectionTimeout = const Duration(seconds: 5),
    base ?? Uri.parse('https://api.mercadopago.com/'),
  );

  Future<Map<String, dynamic>> _call(String method, String path, {Map<String, Object>? body, String? idemKey}) async {
    final req = await _http.openUrl(method, _base.resolve(path));
    req.headers.set('Authorization', 'Bearer $_token');
    if (idemKey != null) req.headers.set('X-Idempotency-Key', idemKey);
    req.headers.contentType = ContentType.json;
    if (body != null) req.write(jsonEncode(body));
    final res = await req.close().timeout(const Duration(seconds: 15));
    final text = await res.transform(utf8.decoder).join();
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw PixError('Mercado Pago respondeu ${res.statusCode}${mpErrorMessage(text)}');
    }
    return jsonDecode(text) as Map<String, dynamic>;
  }

  /// New Pix order; returns MP's order id (our `ref`) and the copia e cola to show as QR.
  /// MP's minimum Pix expiry is 30 min: the PDV cancels it itself when its own QR window ends.
  /// [payerFirstName] is optional; `APRO` makes a test seller's order approve itself (MP's documented Pix test).
  @override
  Future<({String id, String qr})> createPix(
    int cents,
    String idemKey,
    String memo,
    String payerEmail, {
    String payerFirstName = '',
    String payerName = '', // the DePix payer fields: Mercado Pago does not use them
    String payerTax = '',
  }) async => parseMpOrder(
    await _call(
      'POST',
      'v1/orders',
      idemKey: idemKey,
      body: {
        'type': 'online',
        'processing_mode': 'automatic',
        'total_amount': mpAmount(cents),
        'external_reference': idemKey,
        'description': memo,
        'transactions': {
          'payments': [
            {
              'amount': mpAmount(cents),
              'payment_method': {'id': 'pix', 'type': 'bank_transfer'},
              'expiration_time': 'PT30M',
            },
          ],
        },
        'payer': {'email': payerEmail, if (payerFirstName.isNotEmpty) 'first_name': payerFirstName},
      },
    ),
  );

  bool? _test;

  /// True when the token belongs to a Mercado Pago TEST user: its Pix codes are refused by real banks
  /// and APRO "payments" are simulated. Asked once per client.
  @override
  Future<bool> isTestSeller() async => _test ??= isMpTestUser(await _call('GET', 'users/me'));

  /// pending | settled | expired.
  @override
  Future<String> pixState(String id, {required int cents}) async =>
      mpOrderState((await _call('GET', 'v1/orders/$id'))['status'] as String?);

  /// Cancels a pending order and returns the resulting state (settled if it was paid meanwhile).
  @override
  Future<String> cancelPix(String id, String idemKey, {required int cents}) async {
    try {
      return mpOrderState((await _call('POST', 'v1/orders/$id/cancel', idemKey: idemKey))['status'] as String?);
    } on PixError {
      return pixState(id, cents: cents); // MP refuses to cancel a paid order: ask what it is now
    }
  }

  /// Card payment link (Checkout Pro) shown as a QR: the customer pays on their own phone, card only
  /// (boleto, ATM and Pix excluded: Pix has its own button). MP refuses payment after [until].
  @override
  Future<({String url, String linkId})> createCardLink(int cents, String extRef, String memo, DateTime until) async {
    final r = await _call(
      'POST',
      'checkout/preferences',
      body: {
        'items': [
          {'title': memo, 'quantity': 1, 'unit_price': num.parse(mpAmount(cents)), 'currency_id': 'BRL'},
        ],
        'external_reference': extRef,
        'payment_methods': {
          'excluded_payment_types': [
            {'id': 'ticket'},
            {'id': 'atm'},
            {'id': 'bank_transfer'},
          ],
          'installments': 1, // ponytail: parcelado as a shop setting when someone asks
        },
        'expires': true,
        'expiration_date_to': mpDate(until),
      },
    );
    final url = r['init_point'], prefId = r['id'];
    if (url is! String || !url.startsWith('https://www.mercadopago.com') || prefId is! String) {
      throw PixError('Mercado Pago não devolveu o link de pagamento');
    }
    return (url: url, linkId: prefId);
  }

  /// Ends a card link now: MP refuses any new payment on it (an operator cancel).
  @override
  Future<void> expireCardLink(String prefId) => _call(
    'PUT',
    'checkout/preferences/$prefId',
    body: {'expires': true, 'expiration_date_to': mpDate(DateTime.now())},
  );

  @override
  Future<ChargeMatch> cardState(String extRef, int cents, {required bool windowOver}) async =>
      cardLinkState(await paymentsByRef(extRef), cents, windowOver: windowOver);

  /// Payments made through one of our links (by external_reference).
  Future<List<dynamic>> paymentsByRef(String extRef) async =>
      (await _call('GET', 'v1/payments/search?external_reference=${Uri.encodeQueryComponent(extRef)}'))['results']
          as List<dynamic>? ??
      const [];

  /// The account's newest payments (Tap in the Mercado Pago app lands here too).
  Future<List<dynamic>> recentPayments() async =>
      (await _call('GET', 'v1/payments/search?sort=date_created&criteria=desc&limit=30'))['results']
          as List<dynamic>? ??
      const [];

  @override
  void close() => _http.close(force: true);
}

/// ISO-8601 with explicit offset (yyyy-MM-ddTHH:mm:ss.SSS+00:00), as the preference API documents.
String mpDate(DateTime t) => '${t.toUtc().toIso8601String().substring(0, 23)}+00:00';

/// Card-link ref `mpcard:<prefId>:<extRef>[:<mpPaymentId>]` (rows from before 10-23 23:10 have no prefId).
({String? prefId, String extRef}) mpCardRefParts(String ref) {
  final p = ref.split(':');
  return p.length == 2 ? (prefId: null, extRef: p[1]) : (prefId: p[1], extRef: p[2]);
}

/// MP decimal reais (15.95) to integer centavos.
int mpCents(Object? v) => v is num ? (v * 100).round() : throw PixError('valor Mercado Pago inválido: $v');

/// Our rail for MP's payment_type_id; null = keep the row's rail.
String? mpCardRail(Object? paymentType) => switch (paymentType) {
  'credit_card' => 'card_credit',
  'debit_card' || 'prepaid_card' => 'card_debit',
  _ => null,
};

typedef MpMatch = ChargeMatch;

/// State of one card link from its payments: an approved one of exactly [cents] = settled; approved with
/// another amount = error (a human looks, never settled); nothing approved and the window over with
/// nothing still in process = expired; otherwise pending (a rejected card can be retried on the link).
MpMatch cardLinkState(List<dynamic> results, int cents, {required bool windowOver}) {
  for (final r in results.cast<Map<String, dynamic>>()) {
    if (r['status'] != 'approved') continue;
    if (mpCents(r['transaction_amount']) != cents) {
      throw PixError('pagamento ${r['id']} aprovado com valor diferente da cobrança');
    }
    return (state: 'settled', rail: mpCardRail(r['payment_type_id']), paymentId: '${r['id']}');
  }
  final busy = results.any((r) => const {'in_process', 'pending', 'authorized'}.contains((r as Map)['status']));
  return (state: windowOver && !busy ? 'expired' : 'pending', rail: null, paymentId: null);
}

/// A Tap done in the Mercado Pago app: the first approved card payment of exactly [cents], created from
/// [since] through [until], made outside our links (no external_reference) and not linked to another row.
/// ponytail: amount + time match, exact for one till; Point (one order per device) when a shop has one.
MpMatch? tapMatch(List<dynamic> results, int cents, DateTime since, DateTime until, Set<String> linked) {
  for (final r in results.cast<Map<String, dynamic>>()) {
    final rail = mpCardRail(r['payment_type_id']);
    final ext = r['external_reference'];
    if (r['status'] != 'approved' || rail == null || (ext is String && ext.isNotEmpty)) continue;
    if (mpCents(r['transaction_amount']) != cents || linked.contains('${r['id']}')) continue;
    final created = DateTime.tryParse('${r['date_created']}');
    if (created == null || created.isBefore(since) || created.isAfter(until)) continue;
    return (state: 'settled', rail: rail, paymentId: '${r['id']}');
  }
  return null;
}

bool isMpTestUser(Map<String, dynamic> me) => (me['tags'] as List?)?.contains('test_user') ?? false;

/// Integer centavos to the Orders API's two-decimal string (1515 -> "15.15"), never via double.
String mpAmount(int cents) => '${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';

/// `": message"` from an MP error body (Orders API `errors[]` or legacy `message`), or "".
String mpErrorMessage(String body) {
  try {
    final m = jsonDecode(body) as Map<String, dynamic>;
    final e = m['errors'] is List && (m['errors'] as List).isNotEmpty ? (m['errors'] as List).first : null;
    final msg = (e is Map ? e['message'] : null) ?? m['message'];
    return msg == null ? '' : ': $msg';
  } catch (_) {
    return '';
  }
}

({String id, String qr}) parseMpOrder(Map<String, dynamic> r) {
  final id = r['id'];
  final pays = (r['transactions'] as Map?)?['payments'];
  final method = pays is List && pays.isNotEmpty ? (pays.first as Map)['payment_method'] : null;
  final qr = method is Map ? method['qr_code'] : null;
  if (id is! String || qr is! String || !qr.contains('br.gov.bcb.pix')) {
    throw PixError('Mercado Pago não devolveu um QR Pix');
  }
  return (id: id, qr: qr);
}

/// Order status (official list) to our payment status. Unknown/refund/chargeback = error, so the row
/// stays pending for a human (fail closed).
String mpOrderState(String? status) => switch (status) {
  'processed' => 'settled',
  'created' || 'processing' || 'action_required' => 'pending',
  'canceled' || 'failed' => 'expired',
  _ => throw PixError('status Mercado Pago inesperado: $status'),
};
