import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/error_log.dart';

void main() {
  test('redactForLog hides the Spark credential and long hex, keeps the rest', () {
    final key = 'ab' * 32;
    final out = redactForLog('Failed: entropy:$key macaroon ${'0F' * 40} status 503');
    expect(out, 'Failed: entropy:<redacted> macaroon <hex> status 503');
    expect(redactForLog('Failed to load dynamic library'), 'Failed to load dynamic library');
  });
}
