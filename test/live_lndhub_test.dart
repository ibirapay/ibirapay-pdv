// Live check of the LndHub client against a real LNbits wallet (no money moves): LNDHUB_URI set, skipped otherwise.
//   LNDHUB_URI='lndhub://login:senha@https://host/lndhub/ext/' flutter test test/live_lndhub_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/lndhub.dart';

void main() {
  final uri = Platform.environment['LNDHUB_URI'];

  test('auth and getinfo reach the wallet with the real client', () async {
    final hub = LndHubClient.fromUri(uri!, windowSec: 300);
    addTearDown(hub.close);
    expect(await hub.alias(), isNotEmpty);
  }, skip: uri == null || !LndHubClient.validUri(uri) ? 'set LNDHUB_URI to run' : false);
}
