// Lightning through the shop's own LND (REST). Same API on regtest, testnet and mainnet.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'ca_trust.dart';

class LnError implements Exception {
  LnError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// The backend answered with an HTTP status that is not 200.
class LnHttpError extends LnError {
  LnHttpError(this.status, super.message);
  final int status;
}

/// The body of [res] as text, refused past [max] bytes: a backend the owner pointed us at must not be able to fill the till's memory.
Future<String> readCapped(HttpClientResponse res, {int max = 4 << 20}) async {
  final bytes = BytesBuilder(copy: false);
  final sw = Stopwatch()..start();
  try {
    // the connection timeout does not cover a stalled body: a node that sends headers and says nothing must not hold the issue lock.
    // The idle timeout alone still lets a drip of one chunk every few seconds run on: the elapsed check is the absolute cap.
    await for (final chunk in res.timeout(const Duration(seconds: 10))) {
      bytes.add(chunk);
      if (bytes.length > max) throw LnError('resposta grande demais');
      if (sw.elapsed > const Duration(seconds: 30)) throw LnError('resposta atrasada');
    }
  } on TimeoutException {
    throw LnError('resposta atrasada');
  }
  return utf8.decode(bytes.takeBytes(), allowMalformed: true);
}

/// How long an expired Lightning invoice is still reconciled (reconcilePendingLn): a late payment may arrive.
const lnLateWindow = Duration(hours: 24);

/// The backend has no record of the invoice: LND deleted it after expiry, or Spark lists receives only once paid.
/// Only this one may be read as "expired", and only after the QR window (reconcilePendingLn).
class LnNotFound extends LnError {
  LnNotFound() : super('fatura não encontrada no nó');
}

/// The first item of a paged history (newest first) that [match]es, walking from [startOffset] until a short page
/// ends it. A wallet's newest page is not its history: an invoice paid while the till was off can be far behind.
Future<T?> findInPages<T>(
  Future<List<T>> Function(int offset) page,
  int pageSize,
  bool Function(T) match, {
  int startOffset = 0,
}) async {
  for (var offset = startOffset; ; offset += pageSize) {
    final items = await page(offset);
    for (final i in items) {
      if (match(i)) return i;
    }
    if (items.length < pageSize) return null;
  }
}

/// What a sale needs from a Lightning backend: an invoice, and whether it is OPEN, SETTLED or CANCELED.
abstract interface class LnBackend {
  Future<({String hashHex, String bolt11})> createInvoice(int sats, String memo, {int expirySec = 600});
  Future<String> invoiceState(String hashHex);
  void close();
}

/// LND REST client. Trusts ONLY the node's own tls.cert; the admin macaroon is read from its
/// file at runtime and sent as a header, never stored or put in an error message.
class LndRest implements LnBackend {
  LndRest._(this._base, this._macaroonHex, this._http);

  final Uri _base;
  final String _macaroonHex;
  final HttpClient _http;

  /// [certPem] is the node's tls.cert; [macaroonHex] the admin macaroon as hex text.
  static LndRest fromParts({required String rest, required Uint8List certPem, required String macaroonHex}) {
    final ctx = SecurityContext(withTrustedRoots: false)..setTrustedCertificatesBytes(certPem);
    return LndRest._(
      Uri.parse(rest),
      macaroonHex,
      HttpClient(context: ctx)..connectionTimeout = const Duration(seconds: 5),
    );
  }

  Future<Map<String, dynamic>> _call(String method, String path, [Map<String, Object>? body]) async {
    final req = await _http.openUrl(method, _base.resolve(path));
    // a redirect would carry the macaroon header to wherever the node (or whoever sits in front of it) points
    req.followRedirects = false;
    req.headers.set('Grpc-Metadata-macaroon', _macaroonHex);
    if (body != null) {
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(body));
    }
    final res = await req.close().timeout(const Duration(seconds: 10));
    final text = await readCapped(res);
    if (res.statusCode != 200) {
      final msg = (() {
        try {
          return (jsonDecode(text) as Map)['message'];
        } catch (_) {
          return null;
        }
      })();
      throw LnHttpError(res.statusCode, 'LND respondeu ${res.statusCode}${msg == null ? '' : ': $msg'}');
    }
    return jsonDecode(text) as Map<String, dynamic>;
  }

  /// New invoice; returns the payment hash (hex, our `ref`) and the BOLT11 to show as QR.
  @override
  Future<({String hashHex, String bolt11})> createInvoice(int sats, String memo, {int expirySec = 600}) async {
    // private: route hints for unannounced channels, where a shop node's inbound usually lives (LSP)
    final r = await _call('POST', '/v1/invoices', {
      'value': '$sats',
      'memo': memo,
      'expiry': '$expirySec',
      'private': true,
    });
    final hash = base64.decode(r['r_hash'] as String).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return (hashHex: hash, bolt11: r['payment_request'] as String);
  }

  /// OPEN | ACCEPTED | SETTLED | CANCELED (expired invoices end as CANCELED).
  @override
  Future<String> invoiceState(String hashHex) async {
    try {
      return (await _call('GET', '/v1/invoice/$hashHex'))['state'] as String;
    } on LnError catch (e) {
      if (e.message.contains('unable to locate invoice')) throw LnNotFound();
      rethrow;
    }
  }

  /// The node's alias, to show the shop that the URL, certificate and macaroon reach its own node.
  Future<String> alias() async => (await _call('GET', '/v1/getinfo'))['alias'] as String? ?? '';

  @override
  void close() => _http.close(force: true);
}

/// BTC/BRL from our own quote proxy (the one the ibirapay.com calculators use), in centavos.
/// Fail closed: no quote = no Lightning. Never a fixed, guessed or stale price.
Future<int> fetchBtcBrlCents() async {
  // H-1 (firetest 2026-11-06): same proxy, same attack as the stable quote - this price sets the size of every
  // Lightning invoice, so a fake-CA answer here overcharges or undercharges the sale itself.
  final http = HttpClient(context: httpCaTrust())..connectionTimeout = const Duration(seconds: 5);
  try {
    final res = await (await http.getUrl(Uri.parse('https://ibirapay.com/api/crypto/rates')))
        .close()
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw LnError('cotação BTC/BRL indisponível (HTTP ${res.statusCode})');
    // same capped, bounded read as the node calls: this runs before the issue lock now, but a stalled proxy must not hang forever
    return parseBtcBrlCents(await readCapped(res, max: 1 << 20));
  } on LnError {
    rethrow;
  } catch (e) {
    throw LnError('cotação BTC/BRL indisponível ($e)');
  } finally {
    http.close();
  }
}

const maxQuoteAge = Duration(minutes: 15);

int parseBtcBrlCents(String json) {
  final m = jsonDecode(json) as Map<String, dynamic>;
  final v = m['btc_in_brl'], age = m['cache_age_seconds'];
  if (v is! num || v <= 0) throw LnError('cotação BTC/BRL indisponível');
  if (age is num && age > maxQuoteAge.inSeconds) throw LnError('cotação BTC/BRL desatualizada (${age ~/ 60} min)');
  return (v * 100).round();
}

/// Sats for a BRL amount, rounded UP: the shop never receives less than the sale.
int satsFor(int cents, int btcBrlCents) => (cents * 100000000 + btcBrlCents - 1) ~/ btcBrlCents;
