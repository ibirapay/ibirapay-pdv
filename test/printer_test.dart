import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/printer.dart';

void main() {
  String receipt(int cols) => receiptText(
    saleId: 12,
    when: '2026-10-26 10:30',
    items: [
      (name: 'Pão de queijo', qty: '3 un', cents: 1350),
      (name: 'Café coado com açúcar e canela extra grande', qty: '1 un', cents: 890),
      (name: 'Maçã', qty: '0,456 kg', cents: 456),
    ],
    totalCents: 2696,
    pays: [
      (label: 'Dinheiro', cents: 1000, note: null),
      (label: 'Lightning · 2000 sats', cents: 1696, note: 'hash 0123456789abcdef…'),
    ],
    changeCents: 304,
    cols: cols,
  );

  test('no line is wider than the paper', () {
    for (final cols in [32, 42, 48]) {
      for (final l in receipt(cols).split('\n')) {
        expect(l.length, lessThanOrEqualTo(cols), reason: '"$l" at $cols columns');
      }
    }
  });

  test('values are right-aligned at the paper edge', () {
    final lines = receipt(32).split('\n');
    expect(lines, contains('Pão de queijo  3 un     R\$ 13,50'));
    expect(lines, contains('TOTAL                   R\$ 26,96'));
    expect(lines, contains('Troco                    R\$ 3,04'));
    expect(lines, contains('Maçã  0,456 kg           R\$ 4,56'));
  });

  test('a long name wraps and keeps its value on the last line', () {
    expect(receiptRow('Café coado com açúcar e canela extra grande  1 un', 'R\$ 8,90', 32), [
      'Café coado com açúcar e canela e',
      'xtra grande  1 un        R\$ 8,90',
    ]);
  });

  test('a value that does not fit beside the text goes on its own line', () {
    expect(receiptRow('Lightning · 20000 sats · teste', 'R\$ 1.234,56', 32), [
      'Lightning · 20000 sats · teste',
      '                     R\$ 1.234,56',
    ]);
  });

  test('payment notes (Lightning hash) are printed under the payment', () {
    final lines = receipt(32).split('\n');
    final i = lines.indexWhere((l) => l.startsWith('Lightning'));
    expect(lines[i + 1], '  hash 0123456789abcdef…');
  });
}
