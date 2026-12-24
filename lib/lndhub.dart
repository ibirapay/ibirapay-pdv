// LndHub (the BlueWallet protocol, served by LNbits' lndhub extension): the shop's own wallet on any LNbits host.
// The URI `lndhub://login:password@https://host/path/` is a secret (kept in SecretStore); the access token lives in memory.
import 'dart:convert';
import 'dart:io';

import 'ca_trust.dart';
import 'lightning.dart';

class LndHubClient implements LnBackend {
  // H-1 (firetest 2026-11-06): the invoice answer is the settlement on this rail, so the CA store cannot be the
  // OS one - a proxy box with any CA used to be able to say "ispaid": true for an invoice that never paid.
  LndHubClient._(this._base, this._login, this._password, this._windowSec)
    : _http = HttpClient(context: httpCaTrust())..connectionTimeout = const Duration(seconds: 5);

  // https only: the password rides in every request, and on Android any app can listen on loopback
  static final _uri = RegExp(r'^lndhub://([^:@/\s]+):([^@/\s]+)@(https://\S+)$');
  // the tests' fake server only (never reachable from the settings screen)
  static final _testUri = RegExp(r'^lndhub://([^:@/\s]+):([^@/\s]+)@(http://127\.0\.0\.1:\d+/\S*)$');

  final Uri _base;
  final String _login, _password;
  final int _windowSec; // unpaid and older than this = CANCELED: LNbits keeps an invoice payable for hours
  final HttpClient _http;
  String? _token;
  List<dynamic>? _list; // getuserinvoices, read at most every 2 s: the till asks about every pending payment each second
  DateTime? _listAt;

  /// What is wrong with [uri], or null. Only LNbits' invoice key: it can create and read invoices, never pay; the
  /// admin key could empty the wallet, and the till must not hold it.
  static String? uriProblem(String uri) {
    final m = _uri.firstMatch(uri.trim());
    if (m == null) return 'LndHub: o endereço precisa ser lndhub://invoice:chave@https://host/…';
    if (m.group(1) != 'invoice') {
      return 'LndHub: use o QR de fatura (invoice) da carteira; o de administrador (admin) pode sacar e o caixa não deve tê-lo';
    }
    return null;
  }

  static bool validUri(String uri) => uriProblem(uri) == null;

  /// [testLoopback]: also accept the tests' plain-http fake on 127.0.0.1.
  /// ponytail: owner accepted 10-26 that a stored admin or http URI (none exists on our tills) stops opening after
  /// this upgrade, reconciliation included; a reconcile-only legacy mode is the upgrade path if one turns up.
  static LndHubClient fromUri(String uri, {required int windowSec, bool testLoopback = false}) {
    final m = testLoopback ? _testUri.firstMatch(uri.trim()) : _uri.firstMatch(uri.trim());
    final problem = testLoopback ? null : uriProblem(uri);
    if (m == null || problem != null) throw LnError(problem ?? 'LndHub: endereço inválido');
    final base = m.group(3)!.endsWith('/') ? m.group(3)! : '${m.group(3)!}/';
    return LndHubClient._(Uri.parse(base), m.group(1)!, m.group(2)!, windowSec);
  }

  Future<dynamic> _call(String method, String path, {Map<String, Object>? body, bool retry = true}) async {
    final req = await _http.openUrl(method, _base.resolve(path));
    req.followRedirects = false; // the password and the token must not follow a redirect
    req.headers.contentType = ContentType.json;
    if (_token != null) req.headers.set('Authorization', 'Bearer $_token');
    if (body != null) req.write(jsonEncode(body));
    final res = await req.close().timeout(const Duration(seconds: 10));
    final text = await readCapped(res);
    // an expired token: log in again once; the password itself is never in an error message
    if (res.statusCode == 401 && retry && !path.startsWith('auth')) {
      _token = null;
      await _auth();
      return _call(method, path, body: body, retry: false);
    }
    if (res.statusCode == 401 && path.startsWith('auth')) throw LnHttpError(401, 'LndHub: login ou senha recusados');
    if (res.statusCode != 200) throw LnHttpError(res.statusCode, 'LndHub respondeu ${res.statusCode}');
    return jsonDecode(text);
  }

  static const _pageSize = 200; // LNbits' maximum for getuserinvoices

  Future<List<dynamic>> _page(int offset) async =>
      await _call('GET', 'getuserinvoices?limit=$_pageSize&offset=$offset') as List<dynamic>;

  Future<void> _auth() async {
    final d = await _call('POST', 'auth?type=auth', body: {'login': _login, 'password': _password}) as Map;
    _token = d['access_token'] as String;
  }

  Future<void> _ensure() async {
    if (_token == null) await _auth();
  }

  /// The wallet's alias, to show the shop that the URI reaches its own wallet.
  Future<String> alias() async {
    await _ensure();
    return (await _call('GET', 'getinfo') as Map)['alias'] as String? ?? '';
  }

  @override
  Future<({String hashHex, String bolt11})> createInvoice(int sats, String memo, {int expirySec = 600}) async {
    // LndHub fixes the invoice expiry itself (hours); the PDV's window is enforced in invoiceState
    await _ensure();
    final d = await _call('POST', 'addinvoice', body: {'amt': sats, 'memo': memo}) as Map;
    final bolt11 = d['payment_request'] as String?, hash = d['hash'] as String?;
    if (bolt11 == null || hash == null) throw LnError('LndHub: a resposta não trouxe a fatura');
    return (hashHex: hash, bolt11: bolt11);
  }

  @override
  Future<String> invoiceState(String hashHex) async {
    await _ensure();
    final now = DateTime.now();
    if (_list == null || now.difference(_listAt!) > const Duration(seconds: 2)) {
      _list = await _page(0);
      _listAt = now;
    }
    bool isIt(dynamic i) => i is Map<String, dynamic> && i['payment_hash'] == hashHex;
    var found = _list!.where(isIt).firstOrNull;
    // older than the newest page (paid while the till was off): walk the history to its end
    if (found == null && _list!.length == _pageSize) {
      found = await findInPages(_page, _pageSize, isIt, startOffset: _pageSize);
    }
    // missing from the whole history is NOT "expired": a paid invoice must never be cancelled, so retry instead
    if (found == null) throw LnError('LndHub: fatura não encontrada no histórico da carteira, tentando de novo');
    final inv = found as Map<String, dynamic>;
    if (inv['ispaid'] == true) return 'SETTLED';
    final created = (inv['timestamp'] as num).toInt();
    return now.millisecondsSinceEpoch ~/ 1000 > created + _windowSec ? 'CANCELED' : 'OPEN';
  }

  @override
  void close() => _http.close(force: true);
}
