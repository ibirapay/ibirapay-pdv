import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/lightning.dart';

void main() {
  test('satsFor rounds up: the shop never receives less than the sale', () {
    expect(satsFor(1420, 40875113), 3474); // R$ 14,20 at R$ 408.751,13/BTC = 3473,99 sats
    expect(satsFor(1515, 41020900), 3694); // regtest lab payment 10-22
    expect(satsFor(40875113, 40875113), 100000000); // exact: no extra sat
  });

  test('quote parse fails closed', () {
    expect(parseBtcBrlCents('{"btc_in_brl":408751.13,"cache_age_seconds":6}'), 40875113);
    expect(() => parseBtcBrlCents('{"btc_in_brl":null}'), throwsA(isA<LnError>()));
    expect(() => parseBtcBrlCents('{"btc_in_brl":0}'), throwsA(isA<LnError>()));
    expect(() => parseBtcBrlCents('{"btc_in_brl":408751.13,"cache_age_seconds":3600}'), throwsA(isA<LnError>()));
  });
}
