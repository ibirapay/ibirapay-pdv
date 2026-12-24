// Lightning credentials the store panel sends (the panel's `src/lightning.rs` is the other half): what a till accepts, and how it opens
// the blob that carries them.
//
// The panel seals one blob per till (X25519 + HKDF-SHA256 + ChaCha20-Poly1305, label `ibirapay-recv-seal-v1`) bound to the shop, the
// installation, the change, both versions and the signed configuration. Inside is one JSON object, `{"v":1,"lnd":{...}}` or
// `{"v":1,"lndhub":{"uri":...}}`. Everything is checked again here, whatever the panel checked: a credential that could SPEND is refused
// (an LND macaroon is read from its own identifier, which LND's HMAC protects; the LNbits admin key is refused by its label, a limit the
// README states), and so is anything the till could not trust (a url that is not a plain https origin, a certificate that is not one).
import 'dart:convert';
import 'dart:typed_data';

import 'enroll.dart' show openSealedBytes, uuidBytes;
import 'identity.dart';
import 'lndhub.dart';

/// The label of the receiving seal's HKDF `info`.
const recvSealLabel = 'ibirapay-recv-seal-v1\n';

/// shop || install || change (16 bytes each) || base (8, big endian) || target (8) || sha256(payload).
List<int> recvSealContext({
  required String shop,
  required String install,
  required String change,
  required int base,
  required int target,
  required String payload,
}) {
  List<int> be64(int n) => [for (var shift = 56; shift >= 0; shift -= 8) (n >> shift) & 0xff];
  return [
    ...uuidBytes(shop),
    ...uuidBytes(install),
    ...uuidBytes(change),
    ...be64(base),
    ...be64(target),
    ...sha256(utf8.encode(payload)),
  ];
}

/// The plaintext of a blob made for this device and this change, or null (not for this device, change or version; altered; malformed).
Future<List<int>?> openRecvSealed(DeviceIdentity dev, List<int> blob, List<int> context) =>
    openSealedBytes(dev, blob, context, label: recvSealLabel);

// ---- the macaroon ---------------------------------------------------------------------------------------------------------------

/// What an LND macaroon the till may hold can do: create and look up invoices, plus what LND's own `invoice.macaroon` carries
/// (addresses, reading the on-chain balance). Nothing that pays, opens channels, signs or reads the node's secrets.
const _allowedOps = {'address:read', 'address:write', 'info:read', 'invoices:read', 'invoices:write', 'onchain:read'};

class _Reader {
  _Reader(this.data);
  final List<int> data;
  int at = 0;

  bool get done => at == data.length;

  int? byte() => at < data.length ? data[at++] : null;

  int? varint() {
    var value = 0;
    for (var shift = 0; shift < 63; shift += 7) {
      final b = byte();
      if (b == null) return null;
      value |= (b & 0x7f) << shift;
      if (b & 0x80 == 0) return value;
    }
    return null;
  }

  List<int>? take(int n) {
    if (n < 0 || at + n > data.length) return null;
    final out = data.sublist(at, at + n);
    at += n;
    return out;
  }

  List<int>? field() {
    final n = varint();
    return n == null ? null : take(n);
  }
}

const _unreadable =
    'Não consegui ler as permissões do macaroon. Use o invoice.macaroon do LND '
    '(ou gere um com: lncli bakemacaroon invoices:read invoices:write info:read).';

/// Null when [macaroon] (LND binary v2, no caveats) can do nothing but create and look up invoices; else the words for the owner.
String? macaroonProblem(List<int> macaroon) {
  final id = _identifier(macaroon);
  if (id is String) return id;
  final ops = _operations(id as List<int>);
  if (ops == null) return _unreadable;
  final broad = ops.where((op) => !_allowedOps.contains(op)).toList();
  if (broad.isNotEmpty) {
    return 'Este macaroon pode mais do que criar e consultar faturas (${broad.join(', ')}). '
        'Isso inclui poder tirar dinheiro do nó. Use o invoice.macaroon do LND, nunca o admin.macaroon.';
  }
  if (!ops.contains('invoices:read') || !ops.contains('invoices:write')) {
    return 'Este macaroon não pode criar e consultar faturas (faltam invoices:read e invoices:write). '
        'Use o invoice.macaroon do LND.';
  }
  return null;
}

String? macaroonHexProblem(String text) {
  final t = text.trim();
  if (t.isEmpty || t.length.isOdd || !RegExp(r'^[0-9a-fA-F]+$').hasMatch(t)) {
    return 'O macaroon precisa estar em hexadecimal.';
  }
  return macaroonProblem([for (var i = 0; i < t.length; i += 2) int.parse(t.substring(i, i + 2), radix: 16)]);
}

/// The identifier of a binary-v2 macaroon with NO caveats: `[location] identifier EOS EOS signature(32)`. A String is the refusal.
Object _identifier(List<int> m) {
  final r = _Reader(m);
  if (r.byte() != 2) return _unreadable;
  var tag = r.varint();
  if (tag == 1) {
    if (r.field() == null) return _unreadable;
    tag = r.varint();
  }
  if (tag != 2) return _unreadable;
  final id = r.field();
  if (id == null || r.varint() != 0) return _unreadable;
  final next = r.varint();
  if (next == null) return _unreadable;
  if (next != 0) {
    return 'O macaroon tem restrições embutidas (caveats), como prazo ou IP. O caixa não aceita: gere um macaroon sem elas.';
  }
  final sig = r.varint() == 6 ? r.field() : null;
  if (sig == null || sig.length != 32 || !r.done) return _unreadable;
  return id;
}

/// `entity:action` of every operation in an LND identifier (version byte 3, then protobuf), or null if it is not exactly that.
List<String>? _operations(List<int> id) {
  if (id.isEmpty || id[0] != 3) return null;
  final r = _Reader(id.sublist(1));
  final ops = <String>[];
  while (!r.done) {
    final tag = r.varint();
    if (tag == null || tag & 7 != 2) return null;
    final data = r.field();
    if (data == null) return null;
    switch (tag >> 3) {
      case 1 || 2:
        break;
      case 3:
        final op = _Reader(data);
        String? entity;
        final actions = <String>[];
        while (!op.done) {
          final t = op.varint();
          if (t == null || t & 7 != 2) return null;
          final bytes = op.field();
          if (bytes == null) return null;
          final String text;
          try {
            text = utf8.decode(bytes);
          } on FormatException {
            return null;
          }
          if (t >> 3 == 1 && entity == null) {
            entity = text;
          } else if (t >> 3 == 2) {
            actions.add(text);
          } else {
            return null;
          }
        }
        if (entity == null) return null;
        ops.addAll(actions.map((a) => '$entity:$a'));
      default:
        return null;
    }
  }
  return ops;
}

// ---- what the blob holds --------------------------------------------------------------------------------------------------------

class LnCredentialError implements Exception {
  LnCredentialError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// The credentials of the backend the panel chose, checked. Holds secrets: never print it, never put it in a message or the database.
class LnSecrets {
  LnSecrets.lnd({required this.rest, required this.certPem, required this.macaroonHex})
    : backend = 'lnd',
      lndhubUri = '';
  LnSecrets.lndhub(this.lndhubUri) : backend = 'lndhub', rest = '', certPem = '', macaroonHex = '';

  final String backend;
  final String rest, certPem, macaroonHex;
  final String lndhubUri;

  /// What the owner sees on the till to compare with the node: `node.example.com:8080`, or the full LNbits address after the
  /// invoice key: host, port and path, because two wallets on one host tell themselves apart by their path.
  /// ponytail: the invoice key itself stays hidden; if the panel ever shows a matching fingerprint, hash the whole URI into it.
  String get host {
    if (backend == 'lnd') return rest.substring('https://'.length);
    return lndhubUri.substring(lndhubUri.indexOf('@') + 1);
  }

  /// The first 16 hex digits of the certificate's SHA-256 in groups of four (the panel shows the same), or '' for LndHub.
  String get certFingerprint {
    if (backend != 'lnd') return '';
    final der = _derOf(certPem);
    if (der == null) return '';
    final h = hex(sha256(der)).toUpperCase().substring(0, 16);
    return [for (var i = 0; i < 16; i += 4) h.substring(i, i + 4)].join(' ');
  }
}

/// A plain `https://host:port`: no user, path, query or fragment, written exactly as it will be used.
bool _plainOrigin(String text) {
  final uri = Uri.tryParse(text);
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty || !uri.hasPort || uri.userInfo.isNotEmpty) return false;
  if (uri.hasQuery || uri.hasFragment || uri.path.isNotEmpty) return false;
  final host = uri.host.contains(':') ? '[${uri.host}]' : uri.host;
  return text == 'https://$host:${uri.port}';
}

/// The LndHub address after the `@`: printable ASCII, a host that the panel's parser and this one read the same way (no `\`, no
/// percent escapes, no second `@`), and no user, query or fragment.
bool _plainHubOrigin(String origin) {
  if (!origin.startsWith('https://') || !origin.codeUnits.every((c) => c > 0x20 && c < 0x7f) || origin.contains('\\')) return false;
  final authority = origin.substring('https://'.length).split(RegExp(r'[/?#]')).first;
  if (authority.isEmpty || authority.contains('@') || authority.contains('%')) return false;
  final uri = Uri.tryParse(origin);
  return uri != null && uri.host.isNotEmpty && uri.userInfo.isEmpty && !uri.hasQuery && !uri.hasFragment;
}

Uint8List? _derOf(String pem) {
  final m = RegExp(r'^-----BEGIN CERTIFICATE-----\s*([A-Za-z0-9+/=\s]+?)\s*-----END CERTIFICATE-----\s*$').firstMatch(pem);
  if (m == null) return null;
  try {
    final der = base64.decode(m.group(1)!.replaceAll(RegExp(r'\s'), ''));
    return _isOneSequence(der) ? Uint8List.fromList(der) : null;
  } on FormatException {
    return null;
  }
}

/// A DER certificate is one SEQUENCE that fills the whole input.
bool _isOneSequence(List<int> der) {
  final r = _Reader(der);
  if (r.byte() != 0x30) return false;
  final first = r.byte();
  if (first == null) return false;
  int? len;
  if (first < 0x80) {
    len = first;
  } else if (first == 0x81) {
    len = r.byte();
  } else if (first == 0x82) {
    final a = r.byte(), b = r.byte();
    len = a == null || b == null ? null : (a << 8) | b;
  }
  return len != null && len > 64 && der.length == r.at + len;
}

/// Reads the plaintext the panel sealed for [backend] (`lnd` or `lndhub`). Throws [LnCredentialError] with fixed words, never with
/// the content.
LnSecrets parseLnSecrets(String backend, List<int> plaintext) {
  final Object? json;
  try {
    json = jsonDecode(utf8.decode(plaintext));
  } on FormatException {
    throw LnCredentialError('o segredo do Lightning veio ilegível');
  }
  if (json is! Map || json.length != 2 || json['v'] != 1 || json[backend] is! Map) {
    throw LnCredentialError('o segredo do Lightning não é do backend pedido');
  }
  final body = json[backend] as Map;
  if (backend == 'lnd') {
    final rest = body['rest'], cert = body['cert_pem'], mac = body['macaroon_hex'];
    if (body.length != 3 || rest is! String || cert is! String || mac is! String) {
      throw LnCredentialError('o segredo do Lightning está incompleto');
    }
    if (!_plainOrigin(rest)) throw LnCredentialError('o endereço do nó não é um https://endereço:porta simples');
    if (_derOf(cert) == null) throw LnCredentialError('o certificado do nó não é válido');
    final problem = macaroonHexProblem(mac);
    if (problem != null) throw LnCredentialError(problem);
    return LnSecrets.lnd(rest: rest, certPem: cert, macaroonHex: mac.trim().toLowerCase());
  }
  if (backend == 'lndhub') {
    final uri = body['uri'];
    if (body.length != 1 || uri is! String) throw LnCredentialError('o segredo do Lightning está incompleto');
    final problem = LndHubClient.uriProblem(uri);
    if (problem != null) throw LnCredentialError(problem);
    if (!_plainHubOrigin(uri.substring(uri.indexOf('@') + 1))) {
      throw LnCredentialError('o endereço da carteira LndHub não é um https simples');
    }
    return LnSecrets.lndhub(uri.trim());
  }
  throw LnCredentialError('backend de Lightning desconhecido');
}
