import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/ui/l10n.dart';

/// The three languages must offer the same messages with the same placeholders: a key missing in en/es would fall
/// back silently, a placeholder missing would print "{amount}" to a customer.
void main() {
  Map<String, dynamic> arb(String code) =>
      jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync()) as Map<String, dynamic>;
  Set<String> keys(Map<String, dynamic> m) => m.keys.where((k) => !k.startsWith('@')).toSet();
  Set<String> holes(String s) => RegExp(r'\{(\w+)').allMatches(s).map((m) => m[1]!).toSet();

  final pt = arb('pt');
  for (final code in ['en', 'es']) {
    test('$code has every pt key and the same placeholders', () {
      final other = arb(code);
      expect(keys(other), keys(pt));
      for (final k in keys(pt)) {
        expect(holes(other[k] as String), holes(pt[k] as String), reason: '$code:$k');
      }
    });
  }

  testWidgets('context.l falls back to pt-BR when no Localizations is mounted', (tester) async {
    late String s;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          s = context.l.paymentVia;
          return const SizedBox();
        },
      ),
    );
    expect(s, 'Pagamento via');
  });
}
