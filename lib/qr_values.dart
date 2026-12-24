// What the settings screen can read from a QR code shown on another device (a wallet app, a node app, a phone's Wi-Fi
// sharing screen). These only EXTRACT the value: the checks that decide whether it may be saved (EIP-55 checksum, the
// on-chain Solana account, the Mercado Pago test, the LND connection test) stay in settings_logic.dart, and a scan never
// saves anything, it fills the field. A reader returns null for a QR that is not its kind, and throws [QrRefused] for one
// that is its kind but must not be used, with a message the scanner shows.
import 'dart:convert';

import 'settings_logic.dart' show looksLikeSecret;

/// A QR of the right kind that must not be used; [message] is shown to the owner as is.
class QrRefused implements Exception {
  const QrRefused(this.message);
  final String message;

  @override
  String toString() => message;
}

final _evm = RegExp(r'^(0x)?[0-9a-fA-F]{40}$');
final _sol = RegExp(r'^[1-9A-HJ-NP-Za-km-z]{32,44}$');

/// A Polygon (EVM) address from the plain address or an EIP-681 link. In `ethereum:<target>@<chain>/transfer?address=<to>`
/// the target is the TOKEN CONTRACT and the recipient is the `address` parameter, so a transfer link gives the parameter
/// (and only on chain 137); any other function is refused. Without a function the target is the recipient.
String? evmAddressFromQr(String raw) {
  var s = raw.trim();
  if (!s.toLowerCase().startsWith('ethereum:')) return _evm.hasMatch(s) ? s : null;
  s = s.substring('ethereum:'.length);
  if (s.toLowerCase().startsWith('pay-')) s = s.substring(4);
  final q = s.indexOf('?');
  final head = q < 0 ? s : s.substring(0, q);
  final slash = head.indexOf('/');
  final target = (slash < 0 ? head : head.substring(0, slash)).split('@');
  final function = slash < 0 ? null : head.substring(slash + 1);
  if (!_evm.hasMatch(target.first)) return null;
  if (target.length > 1 && target[1] != '137') {
    throw QrRefused('Este QR é de outra rede (${target[1]}). Use um endereço da Polygon (137).');
  }
  if (function == null || function.isEmpty) return target.first;
  if (function != 'transfer') {
    throw const QrRefused('Este QR pede uma operação de contrato, não é um endereço de recebimento.');
  }
  if (target.length < 2) throw const QrRefused('Este QR não diz a rede (Polygon, 137): use o endereço da carteira.');
  String? to;
  try {
    to = q < 0 ? null : Uri.splitQueryString(s.substring(q + 1))['address'];
  } on FormatException {
    to = null;
  }
  if (to == null || !_evm.hasMatch(to)) throw const QrRefused('Este QR de token não traz o endereço de quem recebe.');
  return to;
}

/// A Solana address from the plain address or a Solana Pay link (`solana:<address>?…`).
String? solAddressFromQr(String raw) {
  var s = raw.trim();
  if (s.toLowerCase().startsWith('solana:')) s = s.substring('solana:'.length).split('?').first;
  return _sol.hasMatch(s) ? s : null;
}

/// A Mercado Pago access token: one line, no spaces, not a link. Tokens have no fixed prefix, so there is no stricter
/// test here; "Testar token" asks Mercado Pago before anything is saved.
String? mpTokenFromQr(String raw) {
  final s = raw.trim();
  if (s.length < 16 || s.length > 300 || RegExp(r'\s').hasMatch(s) || s.contains('://')) return null;
  if (looksLikeSecret(s)) throw const QrRefused('Isto parece uma seed ou chave privada, não um token do Mercado Pago.');
  return s;
}

/// The three values of an `lndconnect://` QR, shaped like the LND REST fields of the Lightning section.
class LndConnect {
  const LndConnect({required this.rest, required this.certPem, required this.macaroonHex});
  final String rest, certPem, macaroonHex;
}

/// `lndconnect://host:port?cert=<base64url DER>&macaroon=<base64url>` (LND, Zeus, Umbrel…). The PDV talks REST, which is
/// not the port most of these QRs carry by default.
LndConnect? lndConnectFromQr(String raw) {
  final u = Uri.tryParse(raw.trim());
  if (u == null || u.scheme.toLowerCase() != 'lndconnect' || u.host.isEmpty) return null;
  if (u.port == 10009) {
    throw const QrRefused(
      'Este QR é da porta gRPC (10009). O app usa a porta REST (normalmente 8080): gere o QR dela.',
    );
  }
  if (!u.hasPort) throw const QrRefused('Este QR não diz a porta do nó.');
  final cert = _b64url(u.queryParameters['cert']), mac = _b64url(u.queryParameters['macaroon']);
  if (cert == null || cert.isEmpty) throw const QrRefused('Este QR não traz o certificado tls do nó.');
  if (mac == null || mac.isEmpty) throw const QrRefused('Este QR não traz o macaroon.');
  final b64 = base64.encode(cert);
  final lines = [for (var i = 0; i < b64.length; i += 64) b64.substring(i, i + 64 > b64.length ? b64.length : i + 64)];
  final host = u.host.contains(':') ? '[${u.host}]' : u.host;
  return LndConnect(
    rest: 'https://$host:${u.port}',
    certPem: '-----BEGIN CERTIFICATE-----\n${lines.join('\n')}\n-----END CERTIFICATE-----',
    macaroonHex: [for (final b in mac) b.toRadixString(16).padLeft(2, '0')].join(),
  );
}

List<int>? _b64url(String? s) {
  if (s == null) return null;
  try {
    return base64Url.decode(base64Url.normalize(s));
  } on FormatException {
    return null;
  }
}

enum WifiSecurity { open, wpa2, wpa3 }

/// A network from the standard Wi-Fi QR (`WIFI:T:WPA;S:name;P:password;H:true;;`).
class WifiQr {
  const WifiQr({required this.ssid, required this.password, required this.security, required this.hidden});
  final String ssid, password;
  final WifiSecurity security;
  final bool hidden;
}

WifiQr? wifiFromQr(String raw) {
  final s = raw.trim();
  if (!s.toUpperCase().startsWith('WIFI:')) return null;
  // KEY:value fields split on ';', with \ escaping \ ; , : "
  final fields = <String, String>{};
  final cur = StringBuffer();
  void end() {
    final f = cur.toString();
    cur.clear();
    final i = f.indexOf(':');
    if (i > 0) fields.putIfAbsent(f.substring(0, i).toUpperCase(), () => f.substring(i + 1));
  }

  for (var i = 5; i < s.length; i++) {
    final c = s[i];
    if (c == r'\' && i + 1 < s.length) {
      cur.write(s[++i]);
    } else if (c == ';') {
      end();
    } else {
      cur.write(c);
    }
  }
  if (cur.isNotEmpty) end();

  // a value made only of hex digits is wrapped in double quotes so readers keep it a string
  String unquote(String v) => v.length >= 2 && v.startsWith('"') && v.endsWith('"') ? v.substring(1, v.length - 1) : v;
  final ssid = unquote(fields['S'] ?? ''), password = unquote(fields['P'] ?? '');
  if (ssid.isEmpty) return null;
  final type = (fields['T'] ?? '').toUpperCase();
  final WifiSecurity security;
  switch (type) {
    case '' || 'NOPASS':
      security = password.isEmpty ? WifiSecurity.open : WifiSecurity.wpa2;
    case 'WPA' || 'WPA2':
      security = WifiSecurity.wpa2;
    case 'SAE' || 'WPA3':
      security = WifiSecurity.wpa3;
    case 'WEP':
      throw const QrRefused('Redes WEP não são suportadas: use WPA2 ou WPA3.');
    default:
      throw const QrRefused('Este tipo de rede Wi-Fi (corporativa/EAP) não é suportado.');
  }
  if (security != WifiSecurity.open && (password.length < 8 || password.length > 63)) {
    throw const QrRefused('A senha do Wi-Fi no QR precisa ter de 8 a 63 caracteres.');
  }
  return WifiQr(
    ssid: ssid,
    password: password,
    security: security,
    hidden: (fields['H'] ?? '').toLowerCase() == 'true',
  );
}
