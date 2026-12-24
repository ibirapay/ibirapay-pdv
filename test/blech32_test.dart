import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/blech32.dart';

Uint8List _bytes(String hex) =>
    Uint8List.fromList([for (var i = 0; i < hex.length; i += 2) int.parse(hex.substring(i, i + 2), radix: 16)]);

void main() {
  test('blech32 reproduces an Elements Core 23.3.4 wallet address exactly', () {
    // Real getnewaddress output from our liquidv1 node (2026-11-18), with the blinder and program that
    // getaddressinfo reported for it. The encoding is only correct if this string comes back byte for byte.
    expect(
      blech32Encode(
        'lq',
        0,
        _bytes('03891a7c37ec90c54d4a928261b2c1a530018aab6d00ce1708d9859a8dded3eb49'),
        _bytes('f3bf93b5e9e3cfd976b1f4df8fa65333c9152555'),
      ),
      'lq1qqwy35lphajgv2n22j2pxrvkp55cqrz4td5qvu9cgmxze4rw76045nualjw67nc70m9mtraxl37n9xv7fz5j42t5t3v3u5afvt',
    );
  });
}
