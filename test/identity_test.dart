import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/gen/pdv.pb.dart';
import 'package:ibirapay_pdv/identity.dart';
import 'package:ibirapay_pdv/secret_store.dart';

// The values the relay's own test pins (src/identity.rs `the_formats_are_the_ones_the_app_signs`): Ed25519 is deterministic,
// so a signature, hash or fingerprint that differs here is a format that differs, and the relay would refuse the till.
const install = '11111111-1111-4111-8111-111111111111';
const shop = '22222222-2222-4222-8222-222222222222';
const command = '33333333-3333-4333-8333-333333333333';
const bearer = '813f4fb80016013ee2d4e0f77f5de57ceed6ed770fba77eeea83f1ce564369e4';
const ts = 1700000000;

void main() {
  late DeviceIdentity device;
  setUp(() async {
    device = await DeviceIdentity.fromSeeds(List.filled(32, 1), List.filled(32, 101));
  });

  test('the release hash and the signed ask text are the relay\'s, and apart from pairing', () {
    // the relay pins the same bytes in src/identity.rs (`release_hash_and_message_are_pinned_and_apart_from_pairing`)
    const id = '11111111-2222-4333-8444-555555555555';
    final h = releaseHash(id, 'K7M29QPX');
    expect(hex(h), '47e52d2f40b05bcdb3268acf9e27bbd8e9d324c2724b143390399797e4672267');
    expect(
      releaseMessage(installId: id, release: h, ts: ts, bearerHash: bearer),
      'ibirapay-release-ask-v1\n$id\n47e52d2f40b05bcdb3268acf9e27bbd8e9d324c2724b143390399797e4672267\n1700000000\n$bearer',
    );
    expect(hex(h), isNot(hex(pairHash(id, 'K7M29QPX'))));
  });

  test('the hashes, the fingerprint and the pairing hash are the relay\'s', () async {
    expect(hex(device.signPublic), '8a88e3dd7409f195fd52db2d3cba5d72ca6709bf1d94121bf3748801b40f6f5c');
    expect(sha256HexOfText('pdvk_test'), bearer);
    // the seal key is whatever X25519 makes of the seed: the relay pins only the fingerprint, over a fixed seal key
    expect(fingerprint(device.signPublic, List.filled(32, 101)), 'NMSZ-3SKM-F9V3-9WEK-Z12N');
    expect(hex(pairHash(install, 'K7M29QPX')), '19bee8125e940ea96060af394cd50d2e0077f94596953793be79a1316ed6441a');
  });

  test('a signed push is the relay\'s signature over the relay\'s bytes', () async {
    final request = PushEventsRequest(
      events: [
        TillEvent(eventId: 'e000000000007', kind: 'sales', occurredAt: '2026-10-29T12:00:00Z', payloadJson: '{"id":7}'),
      ],
      status: TillStatus(
        appVersion: '0.2.2',
        build: 85,
        battery: 77,
        mode: 'pos',
        pendingEvents: 3,
        deadEvents: 0,
        statusVersion: 1,
      ),
      installId: install,
    );
    final body = request.writeToBuffer();
    // protobuf encoders agree on this message: the digest is the one prost makes
    expect(sha256Hex(body), 'febf8a6ec1f62d31c0837e078a004a566779548b2a74342e54a251009e57f50d');
    final header = await device.callHeader(
      method: pushMethod,
      installId: install,
      bearerHash: bearer,
      request: body,
      ts: ts,
    );
    expect(
      header,
      'v2.$install.$ts.${base64Url.encode(_unhex('d7711fb771dc71a300ebfedbbfde5b4277e8887ff861257b9931c2ca73c6ddca511b9a47ae1817575e1502268e594bfeab89b1f739f98247149c9371c109ef0a')).replaceAll('=', '')}',
    );
  });

  test('registration, refresh and acknowledgement signatures are the relay\'s', () async {
    final pair = pairHash(install, 'K7M29QPX');
    final register = await device.sign(
      registerMessage(
        installId: install,
        signPublic: device.signPublic,
        sealPublic: List.filled(32, 101),
        supersedes: shop,
        pair: pair,
        ts: ts,
        bearerHash: bearer,
      ),
    );
    expect(
      hex(register),
      '08a377fc2d8179e7e59fdd3bffb69ed28e6231760b7e2a9f853a33019b37877928b97e5c66342ae0f11c24401747cc5fa7243d6c91f2a385224c0f83c33d2c00',
    );
    final refresh = await device.sign(
      refreshMessage(installId: install, signPublic: device.signPublic, pair: pair, ts: ts, bearerHash: bearer),
    );
    expect(
      hex(refresh),
      '16f8190d68fba6cea706d3877efc7cecc289817bc19c5abe860fc226c9b694f230bd69097bdf818b472f391bd91fb769b1e8a46b1146f923be0b4719fb596004',
    );
    final ack = await device.sign(
      ackMessage(
        shopId: shop,
        installId: install,
        commandId: command,
        status: 'applied',
        resultJson: '{"applied":["till.mode"]}',
      ),
    );
    expect(
      hex(ack),
      'a0c0eb3931e0db0a2180477368e9b01af972951cf5f40779a2283ad3990edea750d065c891872f9c990f3744e1efcce4b8df9a8fa5e8ea890b3031285f494f0f',
    );
  });

  test('the pairing code is 8 Crockford characters from the generator, shown in two halves', () {
    final codes = {for (var i = 0; i < 200; i++) newPairCode()};
    expect(codes.length, greaterThan(190));
    for (final c in codes) {
      expect(RegExp(r'^[0-9A-HJKMNP-TV-Z]{8}$').hasMatch(c), isTrue, reason: c);
    }
    expect(showPairCode('K7M29QPX'), 'K7M2-9QPX');
    // a seeded generator is reproducible, so a test can pin a code without touching the real generator
    expect(newPairCode(Random(7)), newPairCode(Random(7)));
  });

  test('the keys are made once, as ONE credential in the secret store, and a damaged one is never replaced', () async {
    final dir = await Directory.systemTemp.createTemp('ident');
    addTearDown(() => dir.delete(recursive: true));
    final store = SecretStore.dir(dir);
    final first = await DeviceIdentity.load(store);
    final again = await DeviceIdentity.load(store);
    expect(hex(again.signPublic), hex(first.signPublic));
    expect(hex(again.sealPublic), hex(first.sealPublic));
    expect(first.fingerprintText, matches(RegExp(r'^([0-9A-Z]{4}-){4}[0-9A-Z]{4}$')));
    final stored = (await store.read(DeviceIdentity.keysName))!;
    expect(stored.split(':').length, 2);
    // anything unreadable throws and leaves the stored value exactly as it was
    for (final bad in [
      'not a seed',
      'AAAA:BBBB',
      '${stored.split(':')[0]}:',
      stored.split(':')[0],
      '$stored:$stored',
    ]) {
      await store.write(DeviceIdentity.keysName, bad);
      await expectLater(DeviceIdentity.load(store), throwsA(isA<DeviceKeysDamaged>()), reason: bad);
      expect(await store.read(DeviceIdentity.keysName), bad);
    }
  });
}

List<int> _unhex(String s) => [for (var i = 0; i < s.length; i += 2) int.parse(s.substring(i, i + 2), radix: 16)];
