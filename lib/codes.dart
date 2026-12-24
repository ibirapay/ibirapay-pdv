// Barcodes, scale labels, scanner keystrokes and money: pure Dart, no Flutter.

/// GTIN-8/12/13/14 check digit. null = not a GTIN shape (internal code).
bool? gtinOk(String code) {
  if (!RegExp(r'^\d+$').hasMatch(code) || ![8, 12, 13, 14].contains(code.length)) return null;
  var sum = 0;
  for (var i = 0; i < code.length - 1; i++) {
    final d = code.codeUnitAt(code.length - 2 - i) - 48;
    sum += i.isEven ? d * 3 : d;
  }
  return (10 - sum % 10) % 10 == code.codeUnitAt(code.length - 1) - 48;
}

/// Scale label `2 + PLU + value + check digit` (EAN-13). Layout varies per store:
/// [pluDigits] is the PLU length, the value field is what is left (price in cents or weight in grams).
({String plu, int value})? parseScaleLabel(String code, {int pluDigits = 6}) {
  if (code.length != 13 || code[0] != '2' || gtinOk(code) != true) return null;
  return (plu: code.substring(1, 1 + pluDigits), value: int.parse(code.substring(1 + pluDigits, 12)));
}

/// Weighed item: quantity in milli-kg from the label total and the price per kg.
// ponytail: 3 decimals is enough for stock; the NFC-e (phase 3) must derive qCom with 4 decimals
// from total/price or vProd = qCom x vUnCom misses the 0,01 tolerance on items above ~R$ 20/kg.
int qtyMilliFromTotal(int totalCents, int pricePerKgCents) => (totalCents * 1000 / pricePerKgCents).round();

/// Keyboard-wedge scanner decoder. Scanners send US key codes whatever the OS layout is,
/// so we read the physical key (USB HID usage) instead of the character the OS produced:
/// on an ABNT2 desktop `https://` would otherwise arrive as `httpsÇ;;`.
/// A scan = a burst of keys with every gap under [maxGap] ending in Enter. LB-120 measured
/// 8 ms per key, a person typing 220-250 ms.
class ScanDecoder {
  ScanDecoder({this.maxGap = const Duration(milliseconds: 40), this.minLength = 4});

  final Duration maxGap;
  final int minLength;
  final _buf = StringBuffer();
  Duration? _last;
  bool _shift = false;

  static const _shiftKeys = {0xe1, 0xe5};
  static const _enterKeys = {0x28, 0x58};
  static const _plain = {
    0x1e: '1',
    0x1f: '2',
    0x20: '3',
    0x21: '4',
    0x22: '5',
    0x23: '6',
    0x24: '7',
    0x25: '8',
    0x26: '9',
    0x27: '0',
    0x2c: ' ',
    0x2d: '-',
    0x2e: '=',
    0x2f: '[',
    0x30: ']',
    0x31: '\\',
    0x33: ';',
    0x34: "'",
    0x35: '`',
    0x36: ',',
    0x37: '.',
    0x38: '/',
    0x54: '/',
    0x55: '*',
    0x56: '-',
    0x57: '+',
    0x59: '1',
    0x5a: '2',
    0x5b: '3',
    0x5c: '4',
    0x5d: '5',
    0x5e: '6',
    0x5f: '7',
    0x60: '8',
    0x61: '9',
    0x62: '0',
    0x63: '.',
  };
  static const _shifted = {
    0x1e: '!',
    0x1f: '@',
    0x20: '#',
    0x21: r'$',
    0x22: '%',
    0x23: '^',
    0x24: '&',
    0x25: '*',
    0x26: '(',
    0x27: ')',
    0x2d: '_',
    0x2e: '+',
    0x2f: '{',
    0x30: '}',
    0x31: '|',
    0x33: ':',
    0x34: '"',
    0x35: '~',
    0x36: '<',
    0x37: '>',
    0x38: '?',
  };

  /// Feed one key event ([hidUsage] = PhysicalKeyboardKey.usbHidUsage, [at] = event timestamp).
  /// Returns the scanned code when a scan completes, else null.
  String? add({required int hidUsage, required bool down, required Duration at}) {
    final key = hidUsage & 0xffff;
    if (!down) {
      if (_shiftKeys.contains(key)) _shift = false;
      return null;
    }
    if (_last != null && at - _last! > maxGap) _buf.clear();
    _last = at;
    if (_shiftKeys.contains(key)) {
      _shift = true;
      return null;
    }
    if (_enterKeys.contains(key)) {
      final code = _buf.toString();
      _buf.clear();
      return code.length >= minLength ? code : null;
    }
    final ch = _char(key);
    ch == null ? _buf.clear() : _buf.write(ch);
    return null;
  }

  String? _char(int key) {
    if (key >= 0x04 && key <= 0x1d) {
      final c = String.fromCharCode(0x61 + key - 0x04);
      return _shift ? c.toUpperCase() : c;
    }
    return _shift ? _shifted[key] ?? _plain[key] : _plain[key];
  }
}

/// "14,20" / "1.234,56" / "R$ 14" / "14.20" -> integer with [decimals] places, null if invalid.
int? parseDecimal(String s, int decimals) {
  var t = s.replaceAll('R\$', '').replaceAll(' ', '');
  if (t.contains(',')) t = t.replaceAll('.', '').replaceAll(',', '.');
  final m = RegExp(r'^(-?)(\d+)(?:\.(\d*))?$').firstMatch(t); // stock can go negative
  if (m == null || (m[3]?.length ?? 0) > decimals) return null;
  final v = int.parse(m[2]!) * _pow10(decimals) + int.parse((m[3] ?? '').padRight(decimals, '0').padLeft(1, '0'));
  return m[1] == '-' ? -v : v;
}

int? parseBrl(String s) => parseDecimal(s, 2);

int _pow10(int n) => n == 0 ? 1 : 10 * _pow10(n - 1);

/// 1420 -> "R$ 14,20", 123456 -> "R$ 1.234,56".
String brl(int cents) => 'R\$ ${fmtDecimal(cents, 2)}';

/// Fixed-point integer to pt-BR text: fmtDecimal(142, 3) -> "0,142".
String fmtDecimal(int v, int decimals) {
  final neg = v < 0;
  final s = v.abs().toString().padLeft(decimals + 1, '0');
  final whole = s.substring(0, s.length - decimals).replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');
  return '${neg ? '-' : ''}$whole${decimals > 0 ? ',${s.substring(s.length - decimals)}' : ''}';
}
