import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/build_info.dart';

void main() {
  test('a release from main shows no warning', () {
    expect(buildWarning(commit: 'a1b2c3d', channel: 'main'), isNull);
  });

  test('a test build names its branch and commit', () {
    expect(buildWarning(commit: 'a1b2c3d', channel: 'feat-mobile-till'), 'TESTE: feat-mobile-till (a1b2c3d)');
  });

  test('a build made outside tool/build-apk.sh is flagged', () {
    expect(buildWarning(commit: '', channel: ''), contains('FORA DO SCRIPT'));
    expect(buildWarning(commit: '', channel: 'main'), contains('FORA DO SCRIPT'), reason: 'no commit = unknown');
  });
}
