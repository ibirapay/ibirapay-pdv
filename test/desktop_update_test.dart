// Pure logic of the desktop self-update (lib/desktop_update.dart): version compare, the latest.json
// reader, and the release-key signature over a REAL signed SHA256SUMS (the fixture is the one signed by
// the YubiKey for PDV 0.2.8 — the same bytes published at https://ibirapay.com/dl/pdv-linux/0.2.8/).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/desktop_update.dart';

void main() {
  test('versionNewer compares three numeric segments', () {
    expect(versionNewer('0.2.9', '0.2.8'), isTrue);
    expect(versionNewer('0.3.0', '0.2.9'), isTrue);
    expect(versionNewer('1.0.0', '0.9.9'), isTrue);
    expect(versionNewer('0.2.8', '0.2.8'), isFalse);
    expect(versionNewer('0.2.7', '0.2.8'), isFalse);
    expect(versionNewer('?', '0.2.8'), isFalse);
  });

  test('parseProduct reads the live latest.json shape', () {
    final root = jsonDecode(
      '{"version":"0.2.8","url":"/dl/pdv-linux/0.2.8/ibirapay-pdv_0.2.8_amd64.deb","sha256":"'
      '1afafb974f91657b3f11e9ade1f64458640d9be47a1cfb70762987176c8227cf","size":16005600,'
      '"extras":[{"name":"SHA256SUMS","url":"/dl/pdv-linux/0.2.8/SHA256SUMS","sha256":"aa","size":197},'
      '{"name":"SHA256SUMS.sig","url":"/dl/pdv-linux/0.2.8/SHA256SUMS.sig","sha256":"bb","size":391},'
      '{"name":"ibirapay-pdv-0.2.8-linux-x64.tar.gz","url":"/x.tar.gz","sha256":"cc","size":1}]}',
    );
    final rel = parseProduct(root)!;
    expect(rel.version, '0.2.8');
    expect(rel.main.name, 'ibirapay-pdv_0.2.8_amd64.deb'); // name comes from the URL
    expect(rel.main.url, endsWith('.deb'));
    expect(rel.named('.tar.gz')!.url, '/x.tar.gz');
    expect(rel.named('SHA256SUMS.sig')!.size, 391);
    expect(parseProduct(null), isNull);
    expect(parseProduct({'junk': 1}), isNull);
  });

  test('the signed name must carry the offered version exactly as our naming writes it', () {
    expect(nameCarriesVersion('ibirapay-pdv-0.2.8-linux-x64.tar.gz', '0.2.8'), isTrue);
    expect(nameCarriesVersion('ibirapay-pdv_0.2.8_amd64.deb', '0.2.8'), isTrue);
    expect(nameCarriesVersion('ibirapay-pdv-0.2.8-main.839baef-windows-x64-setup.exe', '0.2.8'), isTrue);
    expect(nameCarriesVersion('ibirapay-pdv-0.2.9-linux-x64.tar.gz', '0.2.8'), isFalse);
    expect(nameCarriesVersion('ibirapay-pdv-10.2.8-linux-x64.tar.gz', '0.2.8'), isFalse); // needs [-_] before
    expect(nameCarriesVersion('ibirapay-pdv-0.2.80-linux-x64.tar.gz', '0.2.8'), isFalse); // and [-_.] after
  });

  test('a non-canonical version in latest.json is not our release channel', () {
    expect(parseProduct({'version': '0.2', 'url': '/a.deb', 'sha256': 'x', 'size': 1}), isNull);
    expect(parseProduct({'version': '99.99.99.1', 'url': '/a.deb', 'sha256': 'x', 'size': 1}), isNull);
    expect(parseProduct({'version': '0.2.8', 'url': '/a.deb', 'sha256': 'x', 'size': 1})!.version, '0.2.8');
  });

  test('the release key signs the real PDV 0.2.8 SHA256SUMS; a tampered one does not', () async {
    final data = File('test/fixtures-linux-release-SHA256SUMS').readAsBytesSync();
    final armored = File('test/fixtures-linux-release-SHA256SUMS.sig').readAsStringSync();
    expect(await releaseSigOk(data: data, armoredSig: armored), isTrue);
    data[0] ^= 1;
    expect(await releaseSigOk(data: data, armoredSig: armored), isFalse);
  });
}
