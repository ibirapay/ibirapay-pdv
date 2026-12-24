import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:drift/native.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/gen/pdv.pb.dart';
import 'package:ibirapay_pdv/identity.dart';
import 'package:ibirapay_pdv/payment_release.dart';
import 'package:ibirapay_pdv/secret_store.dart';
import 'package:ibirapay_pdv/stable_feed.dart' show relayProblem;
import 'package:ibirapay_pdv/sync.dart' show SyncLedger;

import 'dart:convert';

void main() {
  late AppDb db;
  late Directory dir;
  late SecretStore store;
  late String install;
  final sent = <RequestPaymentReleaseRequest>[];
  GrpcError? failWith;
  var expires = '2999-01-01T12:10:00Z';

  final line = (
    send: (RequestPaymentReleaseRequest r) async {
      sent.add(r);
      if (failWith != null) throw failWith!;
      return RequestPaymentReleaseResponse(expiresAt: expires);
    },
    bearerHash: sha256HexOfText('pdvk_test'),
    close: () async {},
  );

  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    dir = await Directory.systemTemp.createTemp('payment_release');
    store = SecretStore.dir(dir);
    install = await db.installId();
    sent.clear();
    failWith = null;
    expires = '2999-01-01T12:10:00Z';
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test('the till sends only the hash of the code, signed with its device key, and keeps the code to show', () async {
    final got = await askRelease(db, store, line, now: DateTime.utc(2026, 10, 31, 12));
    expect(RegExp(r'^[0-9A-HJKMNP-TV-Z]{8}$').hasMatch(got.code), isTrue, reason: got.code);
    final r = sent.single;
    expect(r.installId, install);
    expect(r.releaseHash, releaseHash(install, got.code));
    expect(r.ts, Int64(DateTime.utc(2026, 10, 31, 12).millisecondsSinceEpoch ~/ 1000));
    // the relay verifies this exact text with the device's public key
    final dev = await DeviceIdentity.load(store);
    final text = releaseMessage(
      installId: install,
      release: r.releaseHash,
      ts: r.ts.toInt(),
      bearerHash: line.bearerHash,
    );
    expect(
      await Ed25519().verify(
        utf8.encode(text),
        signature: Signature(r.sig, publicKey: SimplePublicKey(dev.signPublic, type: KeyPairType.ed25519)),
      ),
      isTrue,
    );
    // the code itself is nowhere in the request
    expect(r.writeToJson().contains(got.code), isFalse);
    // and it is what the screen shows until the relay forgets it
    final shown = await shownRelease(db, store);
    expect(shown?.code, got.code);
    expect(await shownRelease(db, store, now: DateTime.utc(2999, 1, 2)), isNull, reason: 'expired');
  });

  test('a lost answer is repeated with the same code; a later request makes a new one', () async {
    failWith = GrpcError.unavailable('network');
    await expectLater(askRelease(db, store, line), throwsA(isA<GrpcError>()));
    expect(await shownRelease(db, store), isNull, reason: 'nothing was confirmed by the relay');
    failWith = null;
    final again = await askRelease(db, store, line);
    expect(sent.length, 2);
    expect(sent[1].releaseHash, sent[0].releaseHash, reason: 'the same proposal: the relay accepts an exact repeat');
    expect(sent[1].releaseHash, releaseHash(install, again.code));
    final other = await askRelease(db, store, line);
    expect(other.code, isNot(again.code));
    expect((await shownRelease(db, store))?.code, other.code);
  });

  test('a code of another installation is never shown, and a released key forgets it', () async {
    await askRelease(db, store, line);
    await db.setSetting('sync.install_id', 'someone-else');
    expect(await shownRelease(db, store), isNull);
    await db.setSetting('sync.install_id', install);
    expect(await shownRelease(db, store), isNotNull);
    await clearRelease(store);
    expect(await shownRelease(db, store), isNull);
  });

  test('what went wrong is said in words the owner can act on', () {
    expect(releaseProblem(GrpcError.failedPrecondition('already_full')), contains('já recebe'));
    expect(releaseProblem(GrpcError.failedPrecondition('installation_not_active')), contains('ative-o'));
    expect(releaseProblem(GrpcError.failedPrecondition('key_not_issued_by_activation')), contains('Trocar chave'));
    expect(releaseProblem(GrpcError.resourceExhausted('too many')), contains('amanhã'));
    expect(
      releaseProblem(GrpcError.unauthenticated('device signature time outside the allowed window')),
      contains('relógio'),
    );
    expect(releaseProblem(GrpcError.unauthenticated('device signature not valid')), contains('não reconhece'));
    expect(releaseProblem(StateError('no network')), contains('sem conexão'));
  });

  test('a sync key refused on a payment says how to release, not the relay\'s English', () {
    final text = relayProblem(GrpcError.permissionDenied('this key can only sync: payments need a full key'));
    expect(text, contains('Liberar pagamentos'));
    expect(text, isNot(contains('can only sync')));
    expect(relayProblem(GrpcError.unavailable('down')), 'relay: down');
  });
}
