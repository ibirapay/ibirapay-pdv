import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/codes.dart';

// HID usages from the USB HID Usage Tables (Keyboard page 0x07), written out independently of
// the decoder's own table so the test does not just mirror it.
const shift = 0xe1, enter = 0x28, colon = 0x33, slash = 0x38, dot = 0x37;
int letter(String c) => 0x04 + c.codeUnitAt(0) - 0x61;

/// Keys as the LB-120 sends them: [usage, needsShift], 8 ms apart, Enter at the end.
List<(int, bool, Duration)> burst(List<(int, bool)> keys, {int gapMs = 8}) {
  final out = <(int, bool, Duration)>[];
  var t = 1000;
  void ev(int k, bool down) => out.add((k, down, Duration(milliseconds: t += down ? gapMs : 0)));
  for (final (k, sh) in [...keys, (enter, false)]) {
    if (sh) ev(shift, true);
    ev(k, true);
    ev(k, false);
    if (sh) ev(shift, false);
  }
  return out;
}

String? feed(ScanDecoder d, List<(int, bool, Duration)> evs) {
  String? got;
  for (final (k, down, at) in evs) {
    got = d.add(hidUsage: 0x00070000 | k, down: down, at: at) ?? got;
  }
  return got;
}

void main() {
  test('gtinOk on real LB-120 reads (10-22 capture log)', () {
    for (final c in [
      '2005333014203', '7891021001946', '7891792133884', '7892840815776', '7896006755517',
      '7896110100043', '7896283007491', '7896401183083', '7898581076612', '7898581077756',
      '7898581077770', '7898951850293', '7898994081623', '7908639900520',
      '96385074', '036000291452', // EAN-8, UPC-A
    ]) {
      expect(gtinOk(c), isTrue, reason: c);
    }
    expect(gtinOk('99993895121813'), isFalse); // real 14-digit internal code
    expect(gtinOk('7908639900521'), isFalse);
    expect(gtinOk('P234324041900014'), isNull);
  });

  test('scale label 2005333014203 = parmesão R\$ 14,20 (0,142 kg x R\$ 99,99)', () {
    final s = parseScaleLabel('2005333014203')!;
    expect(s.plu, '005333');
    expect(s.value, 1420);
    final q = qtyMilliFromTotal(1420, 9999);
    expect(q, 142);
    expect((q * 9999 / 1000 - 1420).abs(), lessThanOrEqualTo(1)); // NFC-e: within 0,01
    expect(parseScaleLabel('7908639900520'), isNull);
    expect(parseScaleLabel('2005333014204'), isNull); // bad check digit
  });

  test('ScanDecoder: QR URL decodes from physical keys (ABNT2-proof)', () {
    final keys = <(int, bool)>[];
    for (final ch in 'https://jasminealimentos.com/produtos/'.split('')) {
      keys.add(switch (ch) {
        ':' => (colon, true),
        '/' => (slash, false),
        '.' => (dot, false),
        _ => (letter(ch), false),
      });
    }
    expect(feed(ScanDecoder(), burst(keys)), 'https://jasminealimentos.com/produtos/');
  });

  test('ScanDecoder: EAN and uppercase Code128', () {
    int digit(String c) => c == '0' ? 0x27 : 0x1e + int.parse(c) - 1;
    expect(feed(ScanDecoder(), burst([for (final c in '7908639900520'.split('')) (digit(c), false)])), '7908639900520');
    final serial = [(letter('p'), true), for (final c in '234324041900014'.split('')) (digit(c), false)];
    expect(feed(ScanDecoder(), burst(serial)), 'P234324041900014');
  });

  test('ScanDecoder: human typing (250 ms) and short bursts are not scans', () {
    final typed = [for (final c in '1234'.split('')) (0x1e + int.parse(c) - 1, false)];
    expect(feed(ScanDecoder(), burst(typed, gapMs: 250)), isNull);
    expect(feed(ScanDecoder(), burst(typed.take(2).toList())), isNull);
  });

  test('money and decimals', () {
    expect(parseBrl('14,20'), 1420);
    expect(parseBrl('R\$ 1.234,56'), 123456);
    expect(parseBrl('50'), 5000);
    expect(parseBrl('14.2'), 1420);
    expect(parseBrl('1,234'), isNull);
    expect(parseBrl('abc'), isNull);
    expect(parseDecimal('0,142', 3), 142);
    expect(parseDecimal('-3', 0), -3);
    expect(fmtDecimal(-1420, 2), '-14,20');
    expect(brl(1420), 'R\$ 14,20');
    expect(brl(123456), 'R\$ 1.234,56');
    expect(brl(5), 'R\$ 0,05');
    expect(fmtDecimal(142, 3), '0,142');
  });
}
