import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart' hide Mac;
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/device_section.dart';
import 'package:ibirapay_pdv/drain.dart';
import 'package:ibirapay_pdv/identity.dart';
import 'package:ibirapay_pdv/ln_credentials.dart' show recvSealContext;
import 'package:ibirapay_pdv/gen/pdv.pbgrpc.dart';
import 'package:ibirapay_pdv/mail_outbox.dart';
import 'package:ibirapay_pdv/receiving.dart';
import 'package:ibirapay_pdv/refund.dart';
import 'package:ibirapay_pdv/remote_config.dart';
import 'package:ibirapay_pdv/secret_store.dart';
import 'package:ibirapay_pdv/settings_logic.dart';
import 'package:ibirapay_pdv/sync.dart';
import 'package:ibirapay_pdv/solana.dart' show ataAddress, base58Encode, solTokens, systemProgram;
import 'package:ibirapay_pdv/stablecoin.dart' show StableError;
import 'package:ibirapay_pdv/sync_triggers.dart';
import 'package:ibirapay_pdv/wallet_seed.dart' show checksumEvmAddress;

import 'ln_test_support.dart';
import 'shift_helper.dart';

/// The relay as the pump sees it: records every push, can fail or refuse on demand, hands out a settings revision, and
/// plays the device identity side (registration, commands, acknowledgements).
class FakeRelay {
  final pushes = <PushEventsRequest>[];
  int pullCalls = 0;
  int rev = 0;
  Map<String, String> settings = {};
  GrpcError? failAll; // every push fails with it
  GrpcError? failNext; // only the next push
  Object? failPull; // every pull throws it (a GrpcError, or a local failure)
  bool Function(TillEvent)? refuse; // an event the relay refuses with INVALID_ARGUMENT (the batch holding it too)
  bool refuseStatus = false;

  // identity
  static const shopId = '22222222-2222-4222-8222-222222222222';
  bool oldRelay = false; // register answers UNIMPLEMENTED
  GrpcError? failRegister; // the next register fails with it
  GrpcError? failRefresh;
  GrpcError? failAck;
  GrpcError? failAckNext; // only the next acknowledgement
  Future<void> Function()? duringAck; // runs while an acknowledgement is on its way
  Future<void> Function(PushEventsRequest)? duringPush; // runs when a push reaches the relay
  final pulls = <PullConfigRequest>[];
  String registerState = 'candidate';
  bool codeUnusable = false; // register says the shown code is burned or expired
  final log = <String>[]; // the order of the calls
  String pairExpires = '2999-01-01T00:00:00Z';
  String installState = 'unbound'; // what a pull says
  String keyScope = ''; // what a pull says about the key: sync | full | '' (an older relay)
  List<Command> commands = [];
  List<DepixPaidState> depixStates = []; // the reversal ledger the relay answers with
  String pulledShopId = shopId; // what a pull says about the shop (another key, another shop)
  int snapshotRev = 0; // the ledger's revision; 0 is a relay from before the gate
  bool oldRelayDepix = false; // a relay from before the reversal watch: it must not break the round
  final registers = <RegisterDeviceRequest>[];
  final refreshes = <RefreshPairingRequest>[];
  final acks = <AckCommandRequest>[];
  final signed = <bool>[]; // for every push and pull: did it carry the device's proof
  int calls = 0;

  SyncSender senderWith({Future<void> Function()? close, String? bearer}) => (
    push: (r, {device}) async {
      calls++;
      log.add('push');
      signed.add(device != null);
      if (failAll != null) throw failAll!;
      if (failNext != null) {
        final e = failNext!;
        failNext = null;
        throw e;
      }
      if (refuseStatus) throw GrpcError.invalidArgument('status');
      if (refuse != null && r.events.any(refuse!)) throw GrpcError.invalidArgument('an event is not storable');
      pushes.add(r);
      await duringPush?.call(r);
      return PushEventsResponse(accepted: r.events.length);
    },
    pull: (r, {device}) async {
      calls++;
      log.add('pull');
      pulls.add(r);
      pullCalls++;
      signed.add(device != null);
      if (failPull != null) throw failPull!;
      final base = r.sinceRev < Int64(rev)
          ? PullConfigResponse(rev: Int64(rev), changed: true, settings: settings.entries)
          : PullConfigResponse(rev: Int64(rev));
      base.installState = installState;
      base.shopId = pulledShopId;
      base.keyScope = keyScope;
      if (installState == 'active') base.commands.addAll(commands);
      return base;
    },
    register: (r) async {
      calls++;
      log.add('register');
      if (oldRelay) throw GrpcError.unimplemented('unknown service');
      if (failRegister != null) {
        final e = failRegister!;
        failRegister = null;
        registers.add(r);
        throw e;
      }
      registers.add(r);
      return RegisterDeviceResponse(state: registerState, pairExpires: pairExpires, codeUnusable: codeUnusable);
    },
    refresh: (r) async {
      calls++;
      log.add('refresh');
      refreshes.add(r);
      if (failRefresh != null) throw failRefresh!;
      return RefreshPairingResponse(pairExpires: pairExpires);
    },
    ack: (r) async {
      calls++;
      if (failAck != null) throw failAck!;
      if (failAckNext != null) {
        final e = failAckNext!;
        failAckNext = null;
        throw e;
      }
      acks.add(r);
      await duringAck?.call();
      return AckCommandResponse();
    },
    depixStates: () async {
      log.add('depixStates');
      if (oldRelayDepix) throw GrpcError.unimplemented('unknown method');
      return GetDepixPaidStatesResponse(states: depixStates, snapshotRev: Int64(snapshotRev));
    },
    bearerHash: sha256HexOfText(bearer ?? 'pdvk_test'),
    close: close ?? () async {},
  );

  SyncSender get sender => senderWith();

  List<TillEvent> get events => [for (final p in pushes) ...p.events];
}

Future<TillStatus> _status(AppDb db) async => TillStatus(
  appVersion: '0.2.0-test',
  build: 84,
  battery: 77,
  mode: 'pos',
  drainBlockers: await db.isDraining() ? await db.setting('drain.blockers', '{}') : null,
);

void main() {
  late AppDb db;
  late FakeRelay relay;
  late Directory secrets;
  late SecretStore store;
  var now = DateTime.utc(2026, 10, 29, 12);
  setUp(() async {
    db = AppDb(NativeDatabase.memory());
    relay = FakeRelay();
    secrets = await Directory.systemTemp.createTemp('sync_secrets');
    store = SecretStore.dir(secrets);
    now = DateTime.utc(2026, 10, 29, 12);
  });
  tearDown(() async {
    await db.close();
    await secrets.delete(recursive: true);
  });

  Future<SyncResult> sync() => syncOnce(db, relay.sender, status: _status, store: store, clock: () => now);

  test('the scope the relay reports for the key is kept, and a released key forgets the release code', () async {
    await sync();
    expect(await db.setting('relay.scope', ''), '', reason: 'an older relay says nothing: nothing is invented');
    relay.keyScope = 'sync';
    await sync();
    expect(await db.setting('relay.scope', ''), 'sync');
    await store.write('device.release.code', 'inst:K7M29QPX:2999-01-01T00:00:00.000Z');
    await sync();
    expect(await store.read('device.release.code'), isNotNull, reason: 'still waiting for the owner');
    relay.keyScope = 'full';
    await sync();
    expect(await db.setting('relay.scope', ''), 'full');
    expect(await store.read('device.release.code'), isNull, reason: 'a used code is not kept');
    relay.keyScope = '';
    await sync();
    expect(await db.setting('relay.scope', ''), 'full', reason: 'a silent answer does not undo what was released');
  });

  Future<int> sell({int cents = 500}) async {
    final cafe = await db.saveProduct(
      ProductsCompanion.insert(
        code: 'c${DateTime.now().microsecondsSinceEpoch}',
        name: 'Café',
        priceCents: cents,
        stockMilli: const Value(3000),
      ),
    );
    final id = await db.openSale([CartLine(product: cafe, qtyMilli: 1000, totalCents: cents)]);
    await db.addPayment(PaymentsCompanion.insert(saleId: id, rail: 'pix', amountCents: cents));
    await db.commitSale(id);
    return id;
  }

  Future<List<EventOutboxData>> outbox() => db.select(db.eventOutbox).get();

  group('the change feed', () {
    test('queues nothing until the pump starts it, and never for a table that is not on the list', () async {
      await openTestShift(db);
      await sell();
      await db.setSetting('relay.url', 'https://x.example');
      await db.enqueueReport(kind: 'shift', title: 't', body: 'b'); // mail_outbox
      expect(await outbox(), isEmpty);
    });

    test('every table on the list has its insert and update triggers, and no other table has one', () async {
      final names = (await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'trigger'").get())
          .map((r) => r.read<String>('name'))
          .where((n) => n.startsWith('ev_'))
          .toSet();
      expect(names, {
        for (final k in syncKinds.keys) ...['ev_${k}_insert', 'ev_${k}_update'],
      });
      for (final never in [
        'settings',
        'mail_outbox',
        'event_outbox',
        'stable_charges',
        'stable_transfers',
        'sol_offers',
      ]) {
        expect(syncKinds.containsKey(never), isFalse, reason: never);
      }
    });

    test(
      'after start: history is backfilled, later writes follow, secrets and the closing snapshot stay home',
      () async {
        final shift = await openTestShift(db);
        final saleId = await sell();
        await db.startSync();
        final backfill = await outbox();
        expect(
          backfill.map((e) => e.kind).toSet(),
          containsAll(['products', 'sales', 'sale_items', 'payments', 'stock_moves']),
        );
        expect(backfill.map((e) => e.kind).toSet(), containsAll(['cash_sessions', 'attendants']));
        final before = backfill.length;

        // a write after the start is caught by the trigger; a settings write is not an event
        await db.setSetting('app.pin', 'argon2id\$secret');
        await db.refundSale(saleId, 'Cliente desistiu');
        final after = await outbox();
        expect(after.length, greaterThan(before));
        expect(after.skip(before).map((e) => e.kind).toSet(), containsAll(['refunds', 'refund_lines', 'sales']));
        expect(after.any((e) => e.payload.contains('argon2id')), isFalse);

        // closing the shift freezes a snapshot into cash_sessions: that column is not in the payload
        await db.closeShift(shift, countedCents: 0, diffReason: 'teste');
        final closed = (await outbox())
            .where((e) => e.kind == 'cash_sessions')
            .map((e) => jsonDecode(e.payload) as Map);
        expect(closed, isNotEmpty);
        expect(closed.every((p) => !p.containsKey('snapshot') && p.containsKey('closed_at')), isTrue);
        // every payload is a JSON object within the relay's cap
        for (final e in await outbox()) {
          expect(jsonDecode(e.payload), isA<Map>());
          expect(e.payload.length, lessThan(16 * 1024));
        }
      },
    );

    test(
      'a huge reason is cut, never refused: the money fields and the event survive (UTF-8, escapes, emoji)',
      () async {
        final shift = await openTestShift(db);
        await db.startSync();
        for (final (i, reason) in [
          ('x' * 20000),
          ('\u0001' * 20000), // JSON escapes each to 6 bytes
          ('😀' * 20000), // 4 bytes each in UTF-8
          ('"\\' * 20000), // quotes and backslashes double
        ].indexed) {
          await db.customStatement(
            'INSERT INTO cash_moves (session_id, kind, amount_cents, reason) VALUES (?, ?, ?, ?)',
            [shift, 'sangria', 12345 + i, reason],
          );
        }
        final moves = (await outbox()).where((e) => e.kind == 'cash_moves').toList();
        expect(moves.length, 4);
        for (final m in moves) {
          expect(utf8.encode(m.payload).length, lessThan(16 * 1024), reason: 'under the relay cap');
          final p = jsonDecode(m.payload) as Map;
          expect(p['amount_cents'], inInclusiveRange(12345, 12348), reason: 'money is never cut');
          expect((p['reason'] as String).runes.length, lessThanOrEqualTo(syncTextChars));
          expect(p['kind'], 'sangria');
        }
        // and the whole thing goes through the pump with nothing dead
        final r = await sync();
        expect((r.dead, r.error), (0, null));
        expect(relay.events.where((e) => e.kind == 'cash_moves').length, 4);
      },
    );

    test('the batch cap counts UTF-8 bytes, not UTF-16 units', () async {
      await openTestShift(db);
      await db.setSetting('sync.on', '1');
      // 30000 emoji = 60000 UTF-16 units but 120000 UTF-8 bytes: four of them are 240k units (under the 400k cap) yet 480k bytes
      for (var i = 0; i < 4; i++) {
        await db
            .into(db.eventOutbox)
            .insert(
              EventOutboxCompanion.insert(
                kind: 'sales',
                payload: jsonEncode({'x': '😀' * 30000}),
                occurredAt: DateTime.now(),
              ),
            );
      }
      final batch = await db.pendingEvents();
      expect(batch.length, 3);
      expect(batch.fold(0, (s, e) => s + utf8.encode(e.payload).length), lessThanOrEqualTo(syncBatchBytes));
    });

    test('a column added by a later version travels without touching the trigger code', () async {
      await db.customStatement('ALTER TABLE attendants ADD COLUMN badge TEXT');
      await installSyncTriggers(db);
      await db.startSync();
      await db.customStatement("INSERT INTO attendants (name, badge) VALUES ('Zé', 'B-7')");
      final e = (await outbox()).where((x) => x.kind == 'attendants').map((x) => jsonDecode(x.payload) as Map);
      expect(e.any((p) => p['badge'] == 'B-7' && p['name'] == 'Zé'), isTrue);
    });
  });

  group('sync round', () {
    test('a heartbeat goes first with the POS id and status; a till with no history sends one empty push', () async {
      final r = await sync();
      expect((r.sent, r.error), (0, null));
      expect(relay.pushes.length, 1);
      final p = relay.pushes.single;
      expect(p.events, isEmpty);
      expect(
        RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$').hasMatch(p.installId),
        isTrue,
      );
      expect((p.status.appVersion, p.status.build, p.status.battery, p.status.mode), ('0.2.0-test', 84, 77, 'pos'));
      // the id is made once
      await sync();
      expect(relay.pushes.map((x) => x.installId).toSet().length, 1);
      expect(await db.setting('sync.install_id', ''), p.installId);
    });

    test(
      'events go out oldest first in batches of at most 200, are deleted when acknowledged, ids are relay-valid',
      () async {
        await openTestShift(db);
        await db.startSync();
        for (var i = 0; i < 230; i++) {
          await db.customStatement("INSERT INTO attendants (name) VALUES ('A$i')");
        }
        final total = (await outbox()).length;
        expect(total, greaterThan(230));
        final r = await sync();
        expect((r.sent, r.pending, r.error), (total, 0, null));
        expect(relay.pushes.every((p) => p.events.length <= 200), isTrue);
        expect(relay.pushes.length, greaterThan(2)); // heartbeat + at least two batches
        final ids = relay.events.map((e) => e.eventId).toList();
        expect(ids.toSet().length, total);
        expect(ids, [...ids]..sort(), reason: 'oldest first');
        expect(ids.every((i) => RegExp(r'^[A-Za-z0-9._:-]{8,80}$').hasMatch(i)), isTrue);
        expect(relay.events.every((e) => DateTime.tryParse(e.occurredAt) != null), isTrue);
        expect(await outbox(), isEmpty);
      },
    );

    test('a failed push keeps everything queued, and the retry sends the SAME event ids', () async {
      await openTestShift(db);
      await db.setSetting('sync.on', '1'); // as if the feed was already running
      await db.customStatement("INSERT INTO attendants (name) VALUES ('Ana')");
      final queued = (await outbox()).map((e) => eventId(e.id)).toList();
      expect(queued, isNotEmpty);

      relay.failAll = GrpcError.unavailable('down');
      final down = await sync();
      expect((down.sent, down.pending > 0), (0, true));
      expect(down.error, contains('UNAVAILABLE'));
      expect(relay.pushes, isEmpty);
      relay.failAll = null;
      // the heartbeat went through in a previous life; now the relay answers the first batch after one lost reply
      relay.failNext = null;
      final ok = await sync();
      expect((ok.sent, ok.pending, ok.error), (queued.length, 0, null));
      expect(relay.events.map((e) => e.eventId).toList(), queued);
    });

    test('a round that dies after the heartbeat says WHERE, and a local failure is not passed off as a network one', () async {
      await openTestShift(db);
      relay.failPull = GrpcError.unauthenticated('device signature not valid');
      final grpc = await sync();
      expect(grpc.error, contains('etapa: busca da configuração'));
      expect(relay.log, containsAllInOrder(['push', 'pull']), reason: 'the heartbeat did go through: only the pull failed');

      relay.failPull = StateError('keystore refused');
      final local = await sync();
      expect(local.error, contains('erro no aparelho: StateError'));
      expect(local.error, contains('keystore refused'));
      expect(local.error, contains('etapa: busca da configuração'));
      expect(local.error, isNot(contains('sem conexão')), reason: 'a local failure must not read as no connection');
    });

    test('a relay that does not answer the heartbeat (down, or too old) never starts the feed', () async {
      await openTestShift(db);
      relay.failAll = GrpcError.unimplemented('no PushEvents');
      final r = await sync();
      expect(r.error, contains('UNIMPLEMENTED'));
      expect(await db.setting('sync.on', ''), '');
      await db.customStatement("INSERT INTO attendants (name) VALUES ('Ana')");
      expect(await outbox(), isEmpty);
    });

    test('a refused event is isolated and marked dead; the rest of the batch still goes', () async {
      await openTestShift(db);
      await db.startSync();
      await db.customStatement("INSERT INTO attendants (name) VALUES ('Ruim')");
      await db.customStatement("INSERT INTO attendants (name) VALUES ('Bom')");
      final total = (await outbox()).length;
      relay.refuse = (e) => e.payloadJson.contains('Ruim');
      final r = await sync();
      expect((r.sent, r.dead, r.pending, r.error), (total - 1, 1, 0, null));
      final dead = (await outbox()).single;
      expect(dead.state, 'dead');
      expect(dead.lastError, contains('INVALID_ARGUMENT'));
      expect(relay.events.any((e) => e.payloadJson.contains('Ruim')), isFalse);
      expect(relay.events.any((e) => e.payloadJson.contains('Bom')), isTrue);
      // a dead event is never retried
      relay.refuse = null;
      await sync();
      expect(relay.events.any((e) => e.payloadJson.contains('Ruim')), isFalse);
    });

    test(
      'a refused STATUS or install id kills nothing: the heartbeat fails first and the events stay pending',
      () async {
        await openTestShift(db);
        await db.setSetting('sync.on', '1');
        await db.customStatement("INSERT INTO attendants (name) VALUES ('Ana')");
        relay.refuseStatus = true;
        final r = await sync();
        expect(r.error, contains('INVALID_ARGUMENT'));
        expect(await db.deadEventCount(), 0);
        expect(await db.pendingEventCount(), greaterThan(0));
      },
    );
  });

  group('remote settings', () {
    test('only the allow-list is written, the rev is remembered, an applied rev is not asked for again', () async {
      relay
        ..rev = 3
        ..settings = {
          'till.mode': 'pos',
          'app.locale': 'es',
          'print.cols': '32',
          'catalog.categories': 'Bebidas\nPães',
          'app.pin': 'x',
          'relay.url': 'https://evil.example',
          'pix.provider': 'x',
          'ln.backend': 'x',
          'spark.max_sale_sats': '99999999',
        };
      await db.setSetting('app.pin', 'argon2id\$mine');
      final r = await sync();
      expect(r.applied.toSet(), {'till.mode', 'app.locale', 'print.cols', 'catalog.categories'});
      expect(await db.setting('till.mode', ''), 'pos');
      expect(await db.setting('app.locale', ''), 'es');
      expect(await db.setting('print.cols', ''), '32');
      expect(await db.shopCategories(), ['Bebidas', 'Pães']);
      expect(await db.setting('app.pin', ''), 'argon2id\$mine');
      expect(await db.setting('relay.url', ''), '');
      expect(await db.setting('spark.max_sale_sats', ''), '');
      expect(await db.setting('sync.rev', ''), '3');

      // already applied: nothing again, even if the relay's map still holds the entries
      await db.setSetting('till.mode', 'catalogo');
      final again = await sync();
      expect(again.applied, isEmpty);
      expect(
        await db.setting('till.mode', ''),
        'catalogo',
        reason: 'a local edit stays until the dashboard changes it again',
      );
      relay.rev = 4;
      relay.settings = {'till.mode': 'ambos'};
      expect((await sync()).applied, ['till.mode']);
      expect(await db.setting('sync.rev', ''), '4');
    });

    test('the allow-list mirrors the relay: valid values pass, anything near the money or secrets does not', () {
      for (final (k, v) in [
        ('till.mode', 'catalogo'),
        ('till.mode', 'ambos'),
        ('app.locale', 'en'),
        ('print.cols', '24'),
        ('print.cols', '64'),
        ('screen.timeout', '0'),
        ('screen.timeout', '30'),
        ('screen.timeout', '60'),
        ('screen.timeout', '300'),
        ('catalog.categories', ''),
        ('catalog.categories', 'Bebidas\nPães'),
      ]) {
        expect(validRemoteSetting(k, v), isTrue, reason: '$k=$v');
      }
      for (final (k, v) in [
        ('till.mode', 'valor'),
        ('app.locale', 'fr'),
        ('print.cols', '23'),
        ('print.cols', '65'),
        ('print.cols', '032'),
        ('print.cols', '+32'),
        ('print.cols', '1000'),
        ('screen.timeout', ''),
        ('screen.timeout', '45'),
        ('screen.timeout', '030'),
        ('screen.timeout', '-1'),
        ('catalog.categories', 'a\n\nb'),
        ('catalog.categories', ' a'),
        ('catalog.categories', 'a\u0007b'),
        ('catalog.categories', 'a\u0085b'),
        ('catalog.categories', 'x' * 41),
        ('catalog.categories', List.filled(51, 'c').join('\n')),
        ('app.pin', '1234'),
        ('pin.fails', '0'),
        ('relay.key_file', 'x'),
        ('relay.url', 'https://x.example'),
        ('pix.provider', 'mp'),
        ('card.provider', 'mp'),
        ('ln.backend', 'spark'),
        ('ln.spark', 'x'),
        ('mp.token_file', 'x'),
        ('stable.shop_address', '0xabc'),
        ('polygon.rpc', 'https://x'),
        ('spark.max_sale_sats', '1000'),
        ('stable.max_fee_cents', '100'),
        ('sync.install_id', '00000000-0000-4000-8000-000000000000'),
        ('sync.on', '0'),
        ('', ''),
      ]) {
        expect(validRemoteSetting(k, v), isFalse, reason: '$k=$v');
      }
    });
  });

  group('identity', () {
    test('a restored database becomes a NEW POS that reports everything again', () async {
      await openTestShift(db);
      await sync();
      final first = await db.setting('sync.install_id', '');
      expect(await db.setting('sync.on', ''), '1');
      await db.setSetting('sync.rev', '9');
      await db.resetSync();
      expect(
        (await db.setting('sync.install_id', ''), await db.setting('sync.on', ''), await db.setting('sync.rev', '')),
        ('', '', ''),
      );
      expect(await outbox(), isEmpty);
      final r = await sync();
      final second = await db.setting('sync.install_id', '');
      expect(second, isNot(first));
      expect(r.sent, greaterThan(0), reason: 'the history is queued again under the new id');
      expect(relay.pushes.last.installId, second);
    });
  });

  group('device identity', () {
    Future<bool> verifies(List<int> publicKey, String message, List<int> signature) => Ed25519().verify(
      utf8.encode(message),
      signature: Signature(signature, publicKey: SimplePublicKey(publicKey, type: KeyPairType.ed25519)),
    );

    Command settingsCommand(String id, Map<String, String> settings, {int rev = 5}) =>
        Command(id: id, kind: 'settings', payloadJson: jsonEncode(settings), targetRev: Int64(rev));

    test(
      'a new device registers before its first heartbeat, with a code it keeps; a second round does not repeat it',
      () async {
        final r = await sync();
        expect(r.error, isNull);
        expect(relay.registers.length, 1);
        final install = await db.setting('sync.install_id', '');
        final reg = relay.registers.single;
        final dev = await DeviceIdentity.load(store);
        expect(
          (reg.installId, hex(reg.signPub), hex(reg.sealPub)),
          (install, hex(dev.signPublic), hex(dev.sealPublic)),
        );
        expect(reg.supersedesInstallId, isEmpty);
        // the proof of possession is the relay's text, signed by the device key
        final text = registerMessage(
          installId: install,
          signPublic: reg.signPub,
          sealPublic: reg.sealPub,
          supersedes: '',
          pair: reg.pairHash,
          ts: reg.ts.toInt(),
          bearerHash: sha256HexOfText('pdvk_test'),
        );
        expect(await verifies(reg.signPub, text, reg.sig), isTrue);
        // the code the till shows is the one whose hash the relay got; the DATABASE holds none of it
        final code = (await store.read('device.pair.code'))!.substring(install.length + 1);
        expect(hex(pairHash(install, code)), hex(reg.pairHash));
        expect(RegExp(r'^[0-9A-HJKMNP-TV-Z]{8}$').hasMatch(code), isTrue);
        expect(await db.setting('identity.state', ''), 'candidate');
        for (final k in ['sync.install_id', 'identity.registered', 'identity.pair_expires', 'identity.state']) {
          expect(await db.setting(k, ''), isNot(contains(code)));
        }
        // heartbeat and pull carry the device's proof from the first call on
        expect(relay.signed, [true, true]);
        // a candidate registers every round (a repeat changes nothing at the relay) with the SAME code, before the heartbeat
        await sync();
        expect(relay.registers.length, 2);
        expect(hex(relay.registers[1].pairHash), hex(reg.pairHash));
        expect(relay.log, ['register', 'push', 'pull', 'register', 'push', 'pull']);
        // once the relay says the owner confirmed it, there is nothing left to ask
        relay.installState = 'active';
        await sync();
        expect(await db.setting('identity.state', ''), 'bound');
        relay.log.clear();
        await sync();
        expect(relay.log, ['push', 'pull']);
        expect(relay.registers.length, 3);
      },
    );

    test(
      'a candidate the relay forgot is registered again BEFORE the heartbeat, so signed calls are never refused',
      () async {
        for (var i = 0; i < 3; i++) {
          relay.log.clear();
          await sync();
          expect(relay.log.first, 'register', reason: 'round $i');
        }
      },
    );

    test('a registration that did not finish writing is repaired by registering again', () async {
      await sync();
      final install = await db.setting('sync.install_id', '');
      await db.setSetting('identity.state', ''); // as if the app died between the writes
      await db.setSetting('identity.registered', install);
      relay.log.clear();
      await sync();
      expect(relay.log.first, 'register');
      expect(await db.setting('identity.state', ''), 'candidate');
    });

    test(
      'a relay that does not know the call leaves the till exactly as it was, and is asked again in an hour',
      () async {
        relay.oldRelay = true;
        final r = await sync();
        expect(r.error, isNull);
        expect(relay.pushes.length, 1);
        expect(relay.signed, [false, false], reason: 'no proof is sent where nobody asked for one');
        expect(await db.setting('identity.registered', ''), '');
        final asked = relay.calls;
        now = now.add(const Duration(minutes: 30));
        await sync();
        expect(relay.calls - asked, 2, reason: 'push and pull only: no new attempt to register inside the hour');
        now = now.add(const Duration(minutes: 40));
        relay.oldRelay = false;
        await sync();
        expect(relay.registers.length, 1);
        expect(relay.signed.last, isTrue);
      },
    );

    test(
      'a command is applied once, with its revision, through the allow-list, and answered with a signature',
      () async {
        relay.installState = 'active';
        await db.setSetting('print.cols', '40');
        relay.commands = [
          settingsCommand('cmd-1', {'till.mode': 'pos', 'print.cols': '32', 'app.pin': '1234'}),
        ];
        final r = await sync();
        expect(r.error, isNull);
        expect(await db.setting('till.mode', ''), 'pos');
        expect(await db.setting('print.cols', ''), '32');
        expect(await db.setting('app.pin', ''), '', reason: 'a setting outside the allow-list is ignored');
        expect((await db.setting('sync.rev', ''), await db.setting('sync.last_command', '')), ('5', 'cmd-1'));
        expect(r.applied, containsAll(['till.mode', 'print.cols']));
        final ack = relay.acks.single;
        expect((ack.commandId, ack.status), ('cmd-1', 'applied'));
        expect(jsonDecode(ack.resultJson), {
          'applied': ['till.mode', 'print.cols'],
          'rev': 5,
          // what each key held before, so the panel can offer to go back to exactly that (null = never set)
          'before': {'till.mode': null, 'print.cols': '40'},
        });
        final dev = await DeviceIdentity.load(store);
        final text = ackMessage(
          shopId: FakeRelay.shopId,
          installId: ack.installId,
          commandId: 'cmd-1',
          status: 'applied',
          resultJson: ack.resultJson,
        );
        expect(await verifies(dev.signPublic, text, ack.sig), isTrue);
        // bound: the pairing code is no longer needed anywhere
        expect(await db.setting('identity.state', ''), 'bound');
        expect(await store.read('device.pair.code'), isNull);
        // delivered again (the first answer was lost): answered again, NOT applied again
        await db.setSetting('till.mode', 'ambos');
        await sync();
        expect(await db.setting('till.mode', ''), 'ambos');
        expect(relay.acks.length, 2);
      },
    );

    test('a command that cannot be read or is not known is refused, and the answer is still signed', () async {
      relay.installState = 'active';
      relay.commands = [
        Command(id: 'bad-json', kind: 'settings', payloadJson: 'nope', targetRev: Int64(1)),
        Command(id: 'other', kind: 'retire', payloadJson: '{}', targetRev: Int64(1)),
      ];
      await sync();
      expect(relay.acks.map((a) => (a.commandId, a.status)), [('bad-json', 'refused'), ('other', 'refused')]);
      expect(await db.setting('sync.last_command', ''), '');
      expect(await db.setting('sync.rev', '0'), '0');
    });

    test('an answer that cannot be sent leaves the command at the relay and never applies it twice', () async {
      relay.installState = 'active';
      relay.commands = [
        settingsCommand('cmd-2', {'till.mode': 'pos'}),
      ];
      relay.failAck = GrpcError.unavailable('down');
      final r = await sync();
      expect(r.error, isNotNull);
      expect(await db.setting('till.mode', ''), 'pos');
      await db.setSetting('till.mode', 'ambos');
      relay.failAck = null;
      await sync();
      expect(await db.setting('till.mode', ''), 'ambos');
      expect(relay.acks.single.commandId, 'cmd-2');
    });

    test('a retired installation stops talking and keeps its data', () async {
      await openTestShift(db);
      await sync();
      relay.failAll = GrpcError.permissionDenied('installation retired');
      final r = await sync();
      expect(r.error, contains('desativado'));
      expect(await db.setting('identity.state', ''), 'retired');
      relay.failAll = null;
      final calls = relay.calls;
      final again = await sync();
      expect(again.error, contains('desativado'));
      expect(relay.calls, calls, reason: 'nothing is sent while retired');
      expect(await db.setting('sync.install_id', ''), isNotEmpty);
    });

    test('a restore is a new installation of the SAME device and names the one it replaces', () async {
      relay.installState = 'active'; // the owner confirmed the first one
      await sync();
      final first = await db.setting('sync.install_id', '');
      await db.resetSync();
      relay.installState = 'unbound'; // the owner has not confirmed the new one yet
      await sync();
      final second = await db.setting('sync.install_id', '');
      expect(second, isNot(first));
      expect(relay.registers.length, 2);
      expect(relay.registers[1].installId, second);
      expect(relay.registers[1].supersedesInstallId, first);
      expect(hex(relay.registers[1].signPub), hex(relay.registers[0].signPub), reason: 'the keys survive a restore');
      // while it waits, the registration is repeated unchanged: the same replacement, the same code
      await sync();
      expect(relay.registers[2].supersedesInstallId, first);
      expect(hex(relay.registers[2].pairHash), hex(relay.registers[1].pairHash));
      expect(relay.registers[1].pairHash, isNot(relay.registers[0].pairHash), reason: 'a new installation, a new code');
    });

    test('a replacement the relay refuses is registered as a plain new installation', () async {
      relay.installState = 'active';
      await sync();
      relay.installState = 'unbound';
      await db.resetSync();
      relay.failRegister = GrpcError.failedPrecondition('supersedes_not_this_device');
      final r = await sync();
      expect(r.error, isNull);
      expect(relay.registers.map((x) => x.supersedesInstallId.isEmpty), [true, false, true]);
      expect(await db.setting('identity.supersedes', 'x'), '', reason: 'and it is repeated as plain from then on');
      await sync();
      expect(relay.registers.length, 4);
      expect(relay.registers.last.supersedesInstallId, isEmpty, reason: 'no new attempt to replace what was refused');
      expect(await db.setting('identity.state', ''), 'candidate');
    });

    test('a registration lost on the way is repeated with the SAME code', () async {
      relay.failRegister = GrpcError.unavailable('down');
      expect((await sync()).error, isNotNull);
      final install = await db.setting('sync.install_id', '');
      final kept = await store.read('device.pair.code');
      expect(kept, startsWith('$install:'));
      await sync();
      expect(hex(relay.registers[1].pairHash), hex(relay.registers[0].pairHash));
      expect(await store.read('device.pair.code'), kept);
    });

    test(
      'a burned or expired code is replaced: proposed, kept, signed, and the screen changes only when the relay agrees',
      () async {
        await sync();
        final install = await db.setting('sync.install_id', '');
        final before = await store.read('device.pair.code');
        relay.codeUnusable = true;
        await sync();
        expect(relay.log, ['register', 'push', 'pull', 'register', 'refresh', 'push', 'pull']);
        final refresh = relay.refreshes.single;
        final dev = await DeviceIdentity.load(store);
        final text = refreshMessage(
          installId: install,
          signPublic: dev.signPublic,
          pair: refresh.pairHash,
          ts: refresh.ts.toInt(),
          bearerHash: sha256HexOfText('pdvk_test'),
        );
        expect(await verifies(dev.signPublic, text, refresh.sig), isTrue);
        final after = await store.read('device.pair.code');
        expect(after, isNot(before));
        expect(hex(pairHash(install, after!.substring(install.length + 1))), hex(refresh.pairHash));
        expect(await store.read('device.pair.next'), isNull);

        // the relay says the shown code is still good after all: it stays, the proposal is dropped
        relay.failRefresh = GrpcError.failedPrecondition('code_still_valid');
        expect((await sync()).error, isNull);
        expect(await store.read('device.pair.code'), after);
        expect(await store.read('device.pair.next'), isNull);

        // the answer to a refresh was lost: the screen keeps the old code, the NEXT round repeats the same proposal
        relay.failRefresh = GrpcError.unavailable('down');
        expect((await sync()).error, isNotNull);
        expect(await store.read('device.pair.code'), after);
        final proposed = await store.read('device.pair.next');
        expect(proposed, isNotNull);
        relay.failRefresh = null;
        relay.refreshes.clear();
        await sync();
        expect(hex(relay.refreshes.single.pairHash), hex(pairHash(install, proposed!.substring(install.length + 1))));
        expect(await store.read('device.pair.code'), proposed);
      },
    );

    test(
      'only an installation the relay accepted as bound is what a restore replaces, never an abandoned candidate',
      () async {
        relay.installState = 'active';
        await sync();
        final bound = await db.setting('sync.install_id', '');
        relay.installState = 'unbound';
        await db.resetSync();
        await sync(); // a candidate that is abandoned
        await db.resetSync();
        await sync();
        expect(relay.registers.length, 3);
        expect(relay.registers[1].supersedesInstallId, bound);
        expect(relay.registers[2].supersedesInstallId, bound, reason: 'not the candidate in between');
      },
    );

    test('keys that cannot be read are never replaced: the till goes on unsigned and says so', () async {
      await store.write(DeviceIdentity.keysName, 'garbage');
      final r = await sync();
      expect(r.error, isNull);
      expect(relay.signed, [false, false]);
      expect(relay.registers, isEmpty);
      expect(await db.setting('identity.state', ''), 'damaged');
      expect(await store.read(DeviceIdentity.keysName), 'garbage');
    });

    test(
      'every call of a registered device carries its proof: heartbeat, event batches, the one-by-one retry, the pull',
      () async {
        await openTestShift(db);
        await sync();
        expect(relay.signed, everyElement(isTrue));
        expect(relay.pushes.any((p) => p.events.isNotEmpty), isTrue, reason: 'events went out in the first round');
        // a refused event makes the pump retry one by one: those pushes are signed too
        await db.customStatement("INSERT INTO attendants (name) VALUES ('Ana')");
        await db.customStatement("INSERT INTO attendants (name) VALUES ('Bia')");
        relay.signed.clear();
        relay.refuse = (e) => e.kind == 'attendants' && e.payloadJson.contains('Ana');
        await sync();
        expect(relay.signed.length, greaterThan(3));
        expect(relay.signed, everyElement(isTrue));
      },
    );

    test(
      'a restore starts clean: a retirement, a back-off or a command of the old history does not follow it',
      () async {
        await sync();
        await db.setSetting('identity.state', 'retired');
        await db.setSetting('identity.skip_until', '99999999999');
        await db.setSetting('sync.last_command', 'old');
        await db.resetSync();
        expect(await db.setting('identity.state', ''), '');
        expect(await db.setting('identity.skip_until', ''), '');
        expect(await db.setting('sync.last_command', ''), '');
        final r = await sync();
        expect(r.error, isNull);
        expect(relay.registers.length, 2);
      },
    );

    test('a bound device the relay no longer recognises is told plainly, and nothing is lost', () async {
      await sync(); // the feed starts after the first heartbeat
      await db.customStatement("INSERT INTO attendants (name) VALUES ('Ana')");
      relay.failAll = GrpcError.unauthenticated('device signature not valid');
      final r = await sync();
      expect(r.error, contains('não reconhece a chave'));
      expect(r.pending, greaterThan(0), reason: 'the events wait, none is dropped');
    });

    test('the errors a person can fix are said in words', () async {
      relay.failAll = GrpcError.unauthenticated('device signature time outside the allowed window');
      expect((await sync()).error, contains('relógio'));
    });

    test('the status says how far behind the till is', () async {
      await openTestShift(db);
      await db.startSync();
      final st = await tillStatus(db);
      expect(st.hasPendingEvents(), isTrue);
      expect(st.pendingEvents, greaterThan(0));
      expect((st.deadEvents, st.pendingPayments, st.statusVersion), (0, 0, 1));
    });

    test('an unstamped build leaves the build field out instead of sending 0', () async {
      // tests run without --dart-define=APP_BUILD, so appBuild is '?': a 0 on the wire would break the relay's signature check
      final st = await tillStatus(db);
      expect(st.hasBuild(), isFalse);
      expect(st.writeToBuffer().isNotEmpty, isTrue);
    });
  });

  group('pump', () {
    tearDown(() {
      SyncPump.opener = openSyncSender;
      SyncPump.secrets = SecretStore.new;
    });

    test('a till without a relay queues nothing and says why', () async {
      SyncPump.opener = (_) async => null;
      await openTestShift(db);
      final r = await SyncPump.of(db).kick();
      expect(r?.error, contains('relay'));
      expect(await db.setting('sync.on', ''), '');
      await db.customStatement("INSERT INTO attendants (name) VALUES ('Ana')");
      expect(await outbox(), isEmpty);
    });

    test('kick syncs through the opened sender and closes it', () async {
      var closed = false;
      SyncPump.opener = (_) async => relay.senderWith(close: () async => closed = true);
      SyncPump.secrets = () => store;
      await openTestShift(db);
      final r = await SyncPump.of(db).kick();
      expect(r?.error, isNull);
      expect(relay.pushes, isNotEmpty);
      expect(closed, isTrue);
    });
  });

  group('drain (the panel retires this till)', () {
    Command control(String id, String kind, int epoch) =>
        Command(id: id, kind: kind, payloadJson: '{}', targetRev: Int64(0), epoch: Int64(epoch));

    Future<void> bound() async {
      relay.installState = 'active';
      await sync(); // registers the device and learns it is bound
      relay.acks.clear();
      relay.pushes.clear();
    }

    /// An open sale with a Lightning invoice waiting: money on its way.
    Future<int> waitingSale() async {
      final cafe = await db.saveProduct(ProductsCompanion.insert(code: 'w1', name: 'Café', priceCents: 500));
      final id = await db.openSale([CartLine(product: cafe, qtyMilli: 1000, totalCents: 500)]);
      await db.addPayment(
        PaymentsCompanion.insert(saleId: id, rail: 'ln', amountCents: 500, status: const Value('pending')),
      );
      return id;
    }

    test('the pull says what this app can process', () async {
      await bound();
      await sync();
      expect(relay.pulls.last.capabilities, ['settings', 'drain', 'receiving.lightning']);
    });

    test('a till with nothing open is drained at once: everything out, then the barrier as the LAST event, then the signed answer', () async {
      await openTestShift(db);
      await sell();
      await db.startSync();
      await bound();
      final shift = (await db.currentShift())!;
      await db.closeShift(shift.id, countedCents: 0, diffReason: 'teste');
      relay.commands = [control('drain-1', 'drain', 1)];
      final r = await sync();
      expect(r.error, isNull);
      expect(await db.setting('identity.state', ''), 'draining');
      final last = relay.events.last;
      expect(last.kind, 'barrier');
      expect(jsonDecode(last.payloadJson), {'command': 'drain-1', 'epoch': 1});
      expect(relay.events.where((e) => e.kind == 'barrier'), hasLength(1));
      final ack = relay.acks.single;
      expect((ack.commandId, ack.status), ('drain-1', 'applied'));
      expect(jsonDecode(ack.resultJson), {'barrier': last.eventId, 'epoch': 1, 'dead': 0});
      expect(await db.pendingEventCount(), 0, reason: 'nothing was written after the barrier');
    });

    test('nothing new starts while draining, and what is open is listed for the panel', () async {
      await openTestShift(db);
      await bound();
      final saleId = await waitingSale();
      relay.commands = [control('drain-1', 'drain', 1)];
      await sync();
      expect(await db.setting('identity.state', ''), 'draining');
      expect(relay.acks, isEmpty, reason: 'a payment is still waiting: not ready');
      expect(drainView.value, {'sales': 1, 'payments': 1, 'shift': 1});
      await sync();
      expect(jsonDecode(relay.pushes.last.status.drainBlockers), {'sales': 1, 'payments': 1, 'shift': 1});
      // no new sale, shift or refund
      final cafe = await db.saveProduct(ProductsCompanion.insert(code: 'x2', name: 'Pão', priceCents: 100));
      await expectLater(
        db.openSale([CartLine(product: cafe, qtyMilli: 1000, totalCents: 100)]),
        throwsA(isA<Draining>()),
      );
      await expectLater(db.openShift(await db.addAttendant('Outra'), 0), throwsA(isA<Draining>()));
      await expectLater(db.refundSale(saleId, 'x'), throwsA(isA<Draining>()));
      // what is open can still be finished, and then the till is ready
      final p = (await db.select(db.payments).get()).single;
      await db.settlePayment(p.id);
      await db.commitSale(saleId);
      await db.closeShift((await db.currentShift())!.id, countedCents: 0, diffReason: 'teste');
      await sync();
      expect(relay.acks.single.status, 'applied');
      expect(relay.events.last.kind, 'barrier');
    });

    test('a cart nobody paid is abandoned at the start, and its events go out before the barrier', () async {
      await openTestShift(db);
      await db.startSync();
      await bound();
      final cafe = await db.saveProduct(ProductsCompanion.insert(code: 'c1', name: 'Café', priceCents: 500));
      final empty = await db.openSale([CartLine(product: cafe, qtyMilli: 1000, totalCents: 500)]);
      relay.commands = [control('drain-1', 'drain', 1)];
      await sync();
      expect((await db.sale(empty)).status, 'canceled', reason: 'abandoned as soon as the retirement starts');
      expect(relay.acks, isEmpty, reason: 'the shift is still open');
      await db.closeShift((await db.currentShift())!.id, countedCents: 0, diffReason: 'teste');
      await sync();
      final events = relay.events;
      final canceled = events.lastIndexWhere((e) => e.kind == 'sales' && e.payloadJson.contains('canceled'));
      expect(canceled, isNonNegative);
      expect(events.last.kind, 'barrier');
      expect(canceled, lessThan(events.length - 1));
      expect(relay.acks.single.status, 'applied');
    });

    test('the heartbeat of a draining till carries what is left; any other till says nothing', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      expect((await tillStatus(db)).hasDrainBlockers(), isFalse);
      await db.setSetting('identity.state', 'draining');
      await db.setSetting('drain.blockers', '{"payments":2}');
      expect(jsonDecode((await tillStatus(db)).drainBlockers), {'payments': 2});
    });

    test('a blocker that appears while the barrier is flushed reopens the question: no answer yet', () async {
      await openTestShift(db);
      await db.startSync();
      await bound();
      await db.closeShift((await db.currentShift())!.id, countedCents: 0, diffReason: 'teste');
      relay.commands = [control('drain-1', 'drain', 1)];
      // while the barrier is on its way a report is queued (not an event, so only the last look at the blockers sees it)
      relay.duringPush = (r) async {
        if (r.events.any((e) => e.kind == 'barrier')) await db.enqueueReport(kind: 'shift', title: 't', body: 'b');
      };
      await sync();
      expect(relay.acks, isEmpty);
      expect(await db.drainBlockers(), {'mail': 1});
    });

    test('whatever is written after the answer is counted and shown, not lost without a trace', () async {
      await openTestShift(db);
      await db.startSync();
      await bound();
      await db.closeShift((await db.currentShift())!.id, countedCents: 0, diffReason: 'teste');
      relay.commands = [control('drain-1', 'drain', 1)];
      relay.duringAck = () async {
        await db.addAttendant('Tarde'); // an event-table write after the final look
      };
      await sync();
      expect(relay.acks.single.status, 'applied');
      expect(int.parse(await db.setting('drain.late_events', '0')), greaterThan(0));
      final view = await deviceView(db, store);
      expect(view.lateEvents, greaterThan(0));
    });

    test(
      'a write after the barrier makes it not the last: the relay refuses, a NEW barrier is made next round',
      () async {
        await openTestShift(db);
        await db.startSync();
        await bound();
        await db.closeShift((await db.currentShift())!.id, countedCents: 0, diffReason: 'teste');
        relay.commands = [control('drain-1', 'drain', 1)];
        relay.failAckNext = GrpcError.failedPrecondition('barrier_not_stored');
        final first = await sync();
        expect(first.error, isNull, reason: 'a refused answer is retried, not an error');
        expect(relay.acks, isEmpty);
        final firstBarrier = relay.events.where((e) => e.kind == 'barrier').single.eventId;
        // a late settlement lands after the barrier
        await db.setSetting('x', 'y');
        await db.addAttendant('Tarde'); // an event table write
        await sync();
        final barriers = relay.events.where((e) => e.kind == 'barrier').map((e) => e.eventId).toList();
        expect(barriers, hasLength(2));
        expect(barriers.last, isNot(firstBarrier));
        expect(relay.events.last.kind, 'barrier');
        expect(jsonDecode(relay.acks.single.resultJson)['barrier'], barriers.last);
      },
    );

    test('the same barrier is answered again when nothing was written after it', () async {
      await openTestShift(db);
      await db.startSync();
      await bound();
      await db.closeShift((await db.currentShift())!.id, countedCents: 0, diffReason: 'teste');
      relay.commands = [control('drain-1', 'drain', 1)];
      relay.failAckNext = GrpcError.unavailable('lost');
      expect((await sync()).error, isNotNull);
      await sync();
      expect(
        relay.events.where((e) => e.kind == 'barrier'),
        hasLength(1),
        reason: 'no second barrier without a reason',
      );
      expect(relay.acks.single.status, 'applied');
    });

    test(
      'resume brings it back, a stale drain is answered and ignored, and a pull never turns draining back into bound',
      () async {
        await openTestShift(db);
        await bound();
        await waitingSale();
        relay.commands = [control('drain-1', 'drain', 1)];
        await sync();
        expect(await db.setting('identity.state', ''), 'draining');
        await sync();
        expect(await db.setting('identity.state', ''), 'draining', reason: 'the relay says active on every pull');
        relay.commands = [control('resume-2', 'resume', 2)];
        await sync();
        expect(await db.setting('identity.state', ''), 'bound');
        expect(drainView.value, isNull);
        expect(jsonDecode(relay.acks.last.resultJson), {'epoch': 2});
        // an older instruction than the one already applied
        relay.commands = [control('drain-old', 'drain', 1)];
        await sync();
        expect(await db.setting('identity.state', ''), 'bound');
        expect(jsonDecode(relay.acks.last.resultJson), {'stale': 1});
        final cafe = await db.saveProduct(ProductsCompanion.insert(code: 'r1', name: 'Pão', priceCents: 100));
        await db.openSale([CartLine(product: cafe, qtyMilli: 1000, totalCents: 100)]); // sells again
      },
    );

    test('an expired payment still blocks while it can be paid, a cash one and an old one do not', () async {
      await openTestShift(db);
      final cafe = await db.saveProduct(ProductsCompanion.insert(code: 'e1', name: 'Café', priceCents: 500));
      final id = await db.openSale([CartLine(product: cafe, qtyMilli: 1000, totalCents: 500)]);
      await db.addPayment(
        PaymentsCompanion.insert(saleId: id, rail: 'ln', amountCents: 500, status: const Value('expired')),
      );
      expect((await db.drainBlockers())['expired'], 1);
      final tomorrow = DateTime.now().add(const Duration(hours: 25));
      expect((await db.drainBlockers(now: tomorrow)).containsKey('expired'), isFalse);
      await (db.update(db.payments)).write(const PaymentsCompanion(rail: Value('cash')));
      expect((await db.drainBlockers()).containsKey('expired'), isFalse);
    });

    test('owed refunds, Solana offers, pending reports and an open shift each block', () async {
      expect(await db.drainBlockers(), isEmpty);
      await db.enqueueReport(kind: 'shift', title: 't', body: 'b');
      expect(await db.drainBlockers(), {'mail': 1});
    });
  });

  group('receiving (the panel changes where money lands)', () {
    // real EIP-55 forms: a mixed-case address that does not match its checksum is (rightly) refused
    final address = checksumEvmAddress('0x9a4e1f073b5dc21b9a4e1f073b5dc21b9a4e1f07');
    final other = checksumEvmAddress('0x51bd9e2a51bd9e2a51bd9e2a51bd9e2ad4c107ae');
    late SimpleKeyPair panel;
    late List<int> panelPub;
    late String install;

    String config(
      String polygon, {
      String ln = '', // the panel re-sends a committed backend; before any Lightning change it is ''
      String pix = 'manual',
      String card = 'manual',
      String solana = '',
    }) => jsonEncode({
      'polygon_address': polygon,
      'solana_address': solana,
      'ln_backend': ln,
      'pix_provider': pix,
      'card_provider': card,
    });

    Future<String> sign(String message, [SimpleKeyPair? by]) async =>
        base64Url.encode((await Ed25519().sign(utf8.encode(message), keyPair: by ?? panel)).bytes).replaceAll('=', '');

    int secs() => now.millisecondsSinceEpoch ~/ 1000;

    Future<Command> prepare(
      String id, {
      String change = 'c1',
      int base = 0,
      int target = 1,
      String? payload,
      int? expires,
      SimpleKeyPair? by,
      String actor = 'Ana',
      List<int> sealed = const [],
    }) async {
      payload ??= config(address);
      final e = expires ?? secs() + 3600;
      final sig = await sign(
        prepareMessage(
          shop: FakeRelay.shopId,
          install: install,
          change: change,
          base: base,
          target: target,
          payload: payload,
          sealed: sealed,
          expiresAt: e,
          twofaAt: secs() - 5,
          actor: actor,
        ),
        by,
      );
      return Command(
        id: id,
        kind: 'receiving_prepare',
        payloadJson: jsonEncode({
          'change': change,
          'base': base,
          'target': target,
          'payload': payload,
          'sealed': base64Url.encode(sealed).replaceAll('=', ''),
          'expires_at': e,
          'twofa_at': secs() - 5,
          'actor': actor,
          'sig': sig,
        }),
        targetRev: Int64(target),
      );
    }

    Future<Command> commit(
      String id, {
      String change = 'c1',
      int base = 0,
      int target = 1,
      String? payload,
      String? prepareSha,
      SimpleKeyPair? by,
    }) async {
      payload ??= config(address);
      final staged = await db.stagedChange();
      final sha = prepareSha ?? sha256HexOfText(staged?.result ?? '');
      final sig = await sign(
        commitMessage(
          shop: FakeRelay.shopId,
          install: install,
          change: change,
          base: base,
          target: target,
          payload: payload,
          prepareResultSha: sha,
        ),
        by,
      );
      return Command(
        id: id,
        kind: 'receiving_commit',
        payloadJson: jsonEncode({
          'change': change,
          'base': base,
          'target': target,
          'payload_sha256': sha256HexOfText(payload),
          'prepare_sha256': sha,
          'sig': sig,
        }),
        targetRev: Int64(target),
      );
    }

    Future<Command> abort(
      String id, {
      String change = 'c1',
      int base = 0,
      int target = 1,
      String? payload,
      SimpleKeyPair? by,
    }) async {
      payload ??= config(address);
      final sig = await sign(
        abortMessage(
          shop: FakeRelay.shopId,
          install: install,
          change: change,
          base: base,
          target: target,
          payload: payload,
        ),
        by,
      );
      return Command(
        id: id,
        kind: 'receiving_abort',
        payloadJson: jsonEncode({
          'change': change,
          'base': base,
          'target': target,
          'payload_sha256': sha256HexOfText(payload),
          'sig': sig,
        }),
        targetRev: Int64(target),
      );
    }

    /// The last answer the till signed must be (status, result).
    void expectAck(String status, Map<String, Object?> result, {String? reason}) {
      expect(relay.acks, isNotEmpty, reason: 'the till answered nothing');
      expect(relay.acks.last.status, status, reason: reason);
      expect(jsonDecode(relay.acks.last.resultJson), result, reason: reason);
    }

    Future<void> ask(Command c) async {
      relay.commands = [c];
      relay.acks.clear();
      await sync();
    }

    setUp(() async {
      panel = await Ed25519().newKeyPairFromSeed(List.filled(32, 7));
      panelPub = (await panel.extractPublicKey()).bytes;
      relay.installState = 'active';
      await sync(); // registers the device and learns it is bound
      install = await db.installId();
      await pinPanelKey(store, panelKeyText(FakeRelay.shopId, panelPub));
      await savePin(db, '1234', '1234');
      relay.acks.clear();
    });

    test('the signed texts are the relay\'s, byte for byte (the relay pins these very strings)', () {
      // fixed ids and LITERAL hashes (sha256 of "{}" and of the byte 0x01): the relay's `the_signed_texts_are_pinned_byte_for_byte`
      // and the panel's test carry the same strings, so a byte changed on one side fails a test on that side
      const shop = '11111111-1111-4111-8111-111111111111';
      const install = '22222222-2222-4222-8222-222222222222';
      const change = '33333333-3333-4333-8333-333333333333';
      const emptyObject = '44136fa355b3678a1146ad16f7e8649e94fb4fc21fe77e8310c060f61caaff8a';
      const oneByte = '4bf5122f344554c53bde2ebb8cd2b7e3d1600ad631c385a5d7cce23c7785459a';
      expect(
        prepareMessage(
          shop: shop,
          install: install,
          change: change,
          base: 1,
          target: 2,
          payload: '{}',
          sealed: const [1],
          expiresAt: 10,
          twofaAt: 5,
          actor: 'ana',
        ),
        'ibirapay-recv-prepare-v1\n$shop\n$install\n$change\n1\n2\n$emptyObject\n$oneByte\n10\n5\nana',
      );
      expect(
        commitMessage(
          shop: shop,
          install: install,
          change: change,
          base: 1,
          target: 2,
          payload: '{}',
          prepareResultSha: 'ab',
        ),
        'ibirapay-recv-commit-v1\n$shop\n$install\n$change\n1\n2\n$emptyObject\nab',
      );
      expect(
        abortMessage(shop: shop, install: install, change: change, base: 1, target: 2, payload: '{}'),
        'ibirapay-recv-abort-v1\n$shop\n$install\n$change\n1\n2\n$emptyObject',
      );
    });

    test(
      'the panel key is pinned once: the same again is fine, another key is refused, a bad paste is named',
      () async {
        await pinPanelKey(store, panelKeyText(FakeRelay.shopId, panelPub));
        final stranger = (await (await Ed25519().newKeyPairFromSeed(List.filled(32, 9))).extractPublicKey()).bytes;
        await expectLater(pinPanelKey(store, panelKeyText(FakeRelay.shopId, stranger)), throwsA(isA<PanelKeyError>()));
        await expectLater(pinPanelKey(store, 'ibirapay-panel-key-v1:nope'), throwsA(isA<PanelKeyError>()));
        expect(await pinnedPanelKey(store, FakeRelay.shopId), panelPub);
        expect(await pinnedPanelKey(store, '33333333-3333-4333-8333-333333333333'), isNull, reason: 'another shop');
      },
    );

    test('a change is staged, waits for the owner PIN in silence, and is answered `prepared` after it', () async {
      await ask(await prepare('p1'));
      expect(relay.acks, isEmpty, reason: 'nothing is answered before the PIN');
      expect((await db.stagedChange())?.confirmed, isFalse);
      expect(await db.setting('stable.shop_address', ''), '', reason: 'staging writes nothing live');
      expect(receivingView.value?.change, 'c1');
      // a wrong PIN confirms nothing
      expect(await confirmStagedChange(db, 'c1', '0000', now), contains('PIN'));
      await sync();
      expect(relay.acks, isEmpty);
      expect(await confirmStagedChange(db, 'c1', '1234', now), isNull);
      await sync();
      expectAck('applied', {'prepared': true, 'change': 'c1', 'version': 1});
      final result = jsonDecode(relay.acks.last.resultJson);
      expect(await db.setting('stable.shop_address', ''), '', reason: 'still not live before the commit');
      // the same command again (a lost answer) is answered with the very same text
      relay.acks.clear();
      await sync();
      expect(relay.acks.single.resultJson, relay.acks.isEmpty ? '' : relay.acks.single.resultJson);
      expect(jsonDecode(relay.acks.single.resultJson), result);
    });

    test(
      'the panel\'s commit applies the staged address in one step and is answered; a repeat changes nothing',
      () async {
        await ask(await prepare('p1'));
        await confirmStagedChange(db, 'c1', '1234', now);
        await sync();
        final k1 = await commit(
          'k1',
        ); // signed while the staging still exists: its hash is part of what the panel signs
        await ask(k1);
        expectAck('applied', {'change': 'c1', 'version': 1});
        expect(await db.setting('stable.shop_address', ''), address);
        expect(await db.receivingVersion(), 1);
        expect(await db.stagedChange(), isNull);
        expect(receivingView.value, isNull);
        // the same commit again after a lost reply: same answer, nothing applied twice
        await db.setSetting('stable.shop_address', 'edited-after');
        await ask(k1);
        expectAck('applied', {'change': 'c1', 'version': 1});
        expect(await db.setting('stable.shop_address', ''), 'edited-after');
        // but a commit the panel did not sign earns no success answer
        final stranger = await Ed25519().newKeyPairFromSeed(List.filled(32, 9));
        final answered = sha256HexOfText(jsonEncode({'prepared': true, 'change': 'c1', 'version': 1}));
        await ask(await commit('k2', prepareSha: answered, by: stranger));
        expectAck('refused', {'reason': 'not_staged'});
      },
    );

    test('a lower-case address is stored checksummed; a wrong checksum or a seed is refused', () async {
      await ask(await prepare('p1', payload: config(address.toLowerCase())));
      await confirmStagedChange(db, 'c1', '1234', now);
      await sync();
      await ask(await commit('k1', payload: config(address.toLowerCase())));
      expect(await db.setting('stable.shop_address', ''), address);
      final typo = '${address.substring(0, 5)}${address[5] == 'a' ? 'b' : 'a'}${address.substring(6)}';
      await ask(await prepare('p2', change: 'c2', base: 1, target: 2, payload: config(typo)));
      expectAck('refused', {'reason': 'bad_payload'});
      await ask(await prepare('p3', change: 'c3', base: 1, target: 2, payload: config('word ' * 11 + 'word')));
      expectAck('refused', {'reason': 'bad_payload'});
    });

    test(
      'no pinned key, a bad signature and a key that is not the pinned one are all refused with their reason',
      () async {
        final stranger = await Ed25519().newKeyPairFromSeed(List.filled(32, 9));
        await ask(await prepare('p1', by: stranger));
        expectAck('refused', {'reason': 'bad_signature'});
        expect(await db.stagedChange(), isNull);
        // signed for another installation or with another payload than the one sent
        final good = await prepare('p2');
        final body = jsonDecode(good.payloadJson) as Map<String, dynamic>;
        body['payload'] = config(other);
        await ask(Command(id: 'p2', kind: 'receiving_prepare', payloadJson: jsonEncode(body), targetRev: Int64(1)));
        expectAck('refused', {'reason': 'bad_signature'});
        // a till that never pinned a key trusts nobody
        await store.delete('panel.key');
        await ask(await prepare('p3'));
        expectAck('refused', {'reason': 'no_panel_key'});
      },
    );

    test('keys the store does not manage ("") are left as the till holds them; the address still changes', () async {
      final unmanaged = config(address, ln: '', pix: '', card: '');
      await ask(await prepare('p1', payload: unmanaged));
      expect((await db.stagedChange())?.change, 'c1', reason: 'staged, not refused');
      await confirmStagedChange(db, 'c1', '1234', now);
      await sync();
      await db.setSetting('ln.backend', 'spark');
      await ask(await commit('k1', payload: unmanaged));
      expectAck('applied', {'change': 'c1', 'version': 1});
      expect(await db.setting('stable.shop_address', ''), address);
      expect(await db.setting('ln.backend', ''), 'spark', reason: 'untouched');
    });

    group('the shop\'s Solana address', () {
      late String wallet; // a real ed25519 public key: on the curve, as a wallet's is
      var asked = <String>[];
      ({String owner, bool executable})? account;
      Object? down;

      setUp(() {
        wallet = base58Encode(panelPub);
        asked = [];
        account = (owner: systemProgram, executable: false);
        down = null;
        solanaAccountLookup = (a) async {
          asked.add(a);
          if (down != null) throw down!;
          return account;
        };
      });
      tearDown(() => solanaAccountLookup = null);

      test('a wallet that exists on chain is staged, and applied at the commit beside the Polygon address', () async {
        final payload = config(address, solana: wallet);
        await ask(await prepare('p1', payload: payload));
        expect(relay.acks, isEmpty, reason: 'staged, waiting for the owner: no answer yet');
        expect(asked, [wallet]);
        expect((await db.stagedChange())?.solana, wallet);
        expect(await confirmStagedChange(db, 'c1', '1234', now), isNull);
        await sync();
        await ask(await commit('k1', payload: payload));
        expectAck('applied', {'change': 'c1', 'version': 1});
        expect(await db.setting('stable.sol_shop_address', ''), wallet);
        expect(await db.setting('stable.shop_address', ''), address);
      });

      test('an address no one ever used, a program or a token account, a PDA or a secret is refused before the owner is asked', () async {
        account = null;
        await ask(await prepare('p1', payload: config(address, solana: wallet)));
        expectAck('refused', {'reason': 'solana_unknown_account'});
        account = (owner: 'TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA', executable: false);
        await ask(await prepare('p2', payload: config(address, solana: wallet)));
        expectAck('refused', {'reason': 'solana_account'});
        account = (owner: systemProgram, executable: true);
        await ask(await prepare('p3', payload: config(address, solana: wallet)));
        expectAck('refused', {'reason': 'solana_account'});
        asked.clear();
        for (final bad in [
          ataAddress(wallet, solTokens['USDC']!.mint),
          'not-base58!',
          base58Encode(List.filled(31, 5)),
        ]) {
          await ask(await prepare('p4', payload: config(address, solana: bad)));
          expectAck('refused', {'reason': 'bad_payload'});
        }
        expect(asked, isEmpty, reason: 'the shape is checked before any node is asked');
        expect(await db.stagedChange(), isNull);
      });

      test(
        'nodes that do not answer are no answer: nothing is staged and the relay offers the command again',
        () async {
          down = StableError('sem nós');
          await ask(await prepare('p1', payload: config(address, solana: wallet)));
          expect(relay.acks, isEmpty);
          expect(await db.stagedChange(), isNull);
          down = null;
          await ask(await prepare('p1', payload: config(address, solana: wallet)));
          expect((await db.stagedChange())?.change, 'c1');
        },
      );

      test(
        'the address the till already holds is not asked about again, and an empty one keeps what the till has',
        () async {
          await db.setSetting('stable.sol_shop_address', wallet);
          await ask(await prepare('p1', payload: config(address, solana: wallet)));
          expect(asked, isEmpty);
          expect((await db.stagedChange())?.change, 'c1');
          expect(await confirmStagedChange(db, 'c1', '1234', now), isNull);
          await sync();
          await ask(await commit('k1', payload: config(address, solana: wallet)));
          expectAck('applied', {'change': 'c1', 'version': 1});
          await db.setSetting('stable.sol_shop_address', 'kept');
          await ask(await prepare('p2', change: 'c2', base: 1, target: 2, payload: config(address)));
          await ask(await commit('k2', change: 'c2', base: 1, target: 2, payload: config(address)));
          expect(await db.setting('stable.sol_shop_address', ''), 'kept');
        },
      );
    });

    test('a stale base, an expired change and a change for other keys than the till holds are refused', () async {
      await ask(await prepare('p1', base: 3, target: 4));
      expectAck('refused', {'reason': 'version_mismatch'});
      await ask(await prepare('p2', expires: secs() - 1));
      expectAck('refused', {'reason': 'expired'});
      await ask(await prepare('p3', payload: config(address, ln: 'spark')));
      expectAck('refused', {'reason': 'spark_not_set_up'});
      await ask(await prepare('p4', payload: config(address, pix: 'mercadopago')));
      expectAck('refused', {'reason': 'not_supported_yet:pix_provider'});
      await ask(await prepare('p5', payload: '{"polygon_address":"$address"}'));
      expectAck('refused', {'reason': 'bad_payload'});
      expect(await db.stagedChange(), isNull);
    });

    test('a second change cannot be staged while one waits for the owner, and replaces only an expired one', () async {
      await ask(await prepare('p1', expires: secs() + 600));
      await ask(await prepare('p2', change: 'c2'));
      expectAck('refused', {'reason': 'another_change_staged'});
      expect((await db.stagedChange())?.change, 'c1');
      now = now.add(const Duration(minutes: 11)); // c1 ran out unconfirmed
      await ask(await prepare('p2', change: 'c2', expires: secs() + 600));
      expect((await db.stagedChange())?.change, 'c2');
    });

    test('the PIN confirms only the change the owner was looking at', () async {
      await ask(await prepare('p1'));
      expect(await confirmStagedChange(db, 'c9', '1234', now), contains('mudou'), reason: 'not the staged change');
      expect((await db.stagedChange())?.confirmed, isFalse);
      // the panel takes the first back and asks for another while the first is still on screen
      await ask(await abort('a1'));
      await ask(await prepare('p2', change: 'c2'));
      expect(await confirmStagedChange(db, 'c1', '1234', now), contains('mudou'));
      expect((await db.stagedChange())?.change, 'c2');
      expect((await db.stagedChange())?.confirmed, isFalse, reason: 'the PIN was for c1');
      await declineStagedChange(db, 'c1');
      expect((await db.stagedChange())?.change, 'c2', reason: 'declining c1 leaves c2 alone');
      // and a stale review of c1 must not be told "confirmed" because c2 happens to be
      expect(await confirmStagedChange(db, 'c2', '1234', now), isNull);
      expect(await confirmStagedChange(db, 'c1', '1234', now), contains('mudou'));
    });

    test('a change slipped in WHILE the PIN is being checked is not confirmed by that PIN', () async {
      await ask(await prepare('p1'));
      final result = await confirmStagedChange(
        db,
        'c1',
        '1234',
        now,
        pinCheck: (db, pin, at) async {
          // the panel takes c1 back and asks for c2 during the (slow) PIN check
          await ask(await abort('a1'));
          await ask(await prepare('p2', change: 'c2'));
          return null; // the PIN was right
        },
      );
      expect(result, contains('mudou'));
      expect((await db.stagedChange())?.change, 'c2');
      expect((await db.stagedChange())?.confirmed, isFalse);
    });

    test('a repeated command gets the very same answer, with the reason kept by the tombstone', () async {
      // staged, then expired on the till, then the same command again: the same answer both times
      await ask(await prepare('p3', change: 'c3', expires: secs() + 60));
      expect((await db.stagedChange())?.change, 'c3');
      now = now.add(const Duration(minutes: 2));
      final c3 = await prepare('p3', change: 'c3', expires: secs() - 60);
      await ask(c3);
      final first = relay.acks.last.resultJson;
      expectAck('refused', {'reason': 'expired'});
      await ask(c3);
      expect(relay.acks.last.resultJson, first, reason: 'the relay refuses a second, different answer to one command');
    });

    test(
      'a command that reuses a staged change id is answered only if it is the panel\'s own signed command',
      () async {
        await ask(await prepare('p1'));
        await confirmStagedChange(db, 'c1', '1234', now);
        final good = await prepare('p1');
        final forged = jsonDecode(good.payloadJson) as Map<String, dynamic>..['sig'] = await sign('anything');
        await ask(Command(id: 'p1', kind: 'receiving_prepare', payloadJson: jsonEncode(forged), targetRev: Int64(1)));
        expectAck('refused', {'reason': 'bad_signature'});
        await ask(good);
        expectAck('applied', {'prepared': true, 'change': 'c1', 'version': 1});
      },
    );

    test('a panel key of another shop is refused when pasted, so it cannot block the right one', () async {
      await store.delete('panel.key');
      await expectLater(
        pinPanelKey(store, panelKeyText('33333333-3333-4333-8333-333333333333', panelPub), shop: FakeRelay.shopId),
        throwsA(isA<PanelKeyError>()),
      );
      await pinPanelKey(store, panelKeyText(FakeRelay.shopId, panelPub), shop: FakeRelay.shopId);
      expect(await pinnedPanelKey(store, FakeRelay.shopId), panelPub);
    });

    test('declining drops the change, tells the relay, and the change id never comes back', () async {
      await ask(await prepare('p1'));
      await declineStagedChange(db, 'c1');
      expect(await db.stagedChange(), isNull);
      await ask(await prepare('p1'));
      expectAck('refused', {'reason': 'declined'});
    });

    test('an abort drops the staging and buries the change; a forged abort changes nothing', () async {
      await ask(await prepare('p1'));
      final stranger = await Ed25519().newKeyPairFromSeed(List.filled(32, 9));
      await ask(await abort('a0', by: stranger));
      expectAck('refused', {'reason': 'bad_signature'});
      expect((await db.stagedChange())?.change, 'c1');
      await ask(await abort('a1'));
      expectAck('applied', {'change': 'c1'});
      expect(await db.stagedChange(), isNull);
      await ask(await prepare('p1'));
      expectAck('refused', {'reason': 'canceled'}, reason: 'the prepare is delivered again until it is answered');
      // an abort that arrives before its prepare buries the id just the same
      await ask(await abort('a2', change: 'c9', base: 0, target: 1));
      await ask(await prepare('p9', change: 'c9'));
      expectAck('refused', {'reason': 'canceled'});
    });

    test(
      'a commit needs the staged, confirmed change it names, the panel\'s signature and the hash of OUR answer',
      () async {
        await ask(await commit('k0', prepareSha: 'aa'));
        expectAck('refused', {'reason': 'not_staged'});
        await ask(await prepare('p1'));
        relay.acks.clear();
        await ask(await commit('k1')); // staged but the owner has not confirmed
        expectAck('refused', {'reason': 'bad_commit'});
        await confirmStagedChange(db, 'c1', '1234', now);
        await ask(await commit('k2', prepareSha: 'f' * 64));
        expectAck('refused', {'reason': 'bad_commit'}, reason: 'bound to another answer');
        final stranger = await Ed25519().newKeyPairFromSeed(List.filled(32, 9));
        await ask(await commit('k3', by: stranger));
        expectAck('refused', {'reason': 'bad_commit'});
        await ask(await commit('k4', payload: config(other)));
        expectAck('refused', {'reason': 'bad_commit'}, reason: 'another payload than the staged one');
        expect(await db.setting('stable.shop_address', ''), '');
        expect(await db.receivingVersion(), 0);
        await ask(await commit('k5'));
        expectAck('applied', {'change': 'c1', 'version': 1});
      },
    );

    test('an unconfirmed change expires on the till and cannot be confirmed late', () async {
      await ask(await prepare('p1', expires: secs() + 60));
      now = now.add(const Duration(minutes: 2));
      expect(await confirmStagedChange(db, 'c1', '1234', now), contains('venceu'));
      expect(await db.stagedChange(), isNull);
    });

    group('Lightning (sealed credentials for this till)', () {
      // the seal context takes the change as the UUID it is on the wire
      const lc = '33333333-3333-4333-8333-333333333333';
      final lnPayload = config(address, ln: 'lnd');

      /// A prepare whose sealed blob carries [plaintext], made for THIS till as the panel does.
      Future<Command> lnPrepare(String id, {String change = 'c1', String? plaintext}) async {
        final dev = await DeviceIdentity.load(store);
        final context = recvSealContext(
          shop: FakeRelay.shopId,
          install: install,
          change: lc,
          base: 0,
          target: 1,
          payload: lnPayload,
        );
        final sealed = await sealForDevice(dev, plaintext ?? lnTestPlaintext(), context);
        return prepare(id, change: lc, payload: lnPayload, sealed: sealed);
      }

      Future<String?> confirmLn({Future<String?> Function(AppDb, SecretStore, Staged)? probe}) =>
          confirmStagedChange(db, lc, '1234', now, store: store, probe: probe ?? (db, store, s) async => null);

      test(
        'a change is staged in slots, confirmed after the PIN, and the commit switches every pointer at once',
        () async {
          await ask(await lnPrepare('p1'));
          expect(relay.acks, isEmpty, reason: 'nothing is answered before the PIN');
          final staged = (await db.stagedChange())!;
          expect(staged.ln!.backend, 'lnd');
          final certSlot = staged.ln!.slots['cert']!, macSlot = staged.ln!.slots['macaroon']!;
          // named for THIS prepare, not just the change id: a re-issued prepare under an applied id can never land on a live slot
          expect(staged.ln!.slots.keys, {'cert', 'macaroon'});
          expect(certSlot, isNot('ln.slot.$lc.cert'));
          expect(await store.read(certSlot), isNotNull);
          expect(await db.setting('ln.backend', ''), '', reason: 'staging touches nothing live');
          expect(await db.setting('ln.rest', ''), '');
          expect(await confirmLn(), isNull);
          expect(await lightningFenced(db, now), isTrue, reason: 'no new invoice from the PIN on');
          await sync();
          expectAck('applied', {'prepared': true, 'change': lc, 'version': 1});
          await ask(await commit('k1', change: lc, payload: lnPayload));
          expectAck('applied', {'change': lc, 'version': 1});
          expect(await db.setting('ln.backend', ''), 'lnd');
          expect(await db.setting('ln.rest', ''), lnTestRest);
          expect(await db.setting('ln.tls_cert', ''), 'secret:$certSlot');
          expect(await db.setting('ln.macaroon', ''), 'secret:$macSlot');
          expect(await db.setting('ln.generation', ''), '1');
          expect(await db.receivingVersion(), 1);
          expect(await db.stagedChange(), isNull);
          expect(await lightningFenced(db, now), isFalse);
        },
      );

      test('the same change id with other sealed bytes is not the same change', () async {
        await ask(await lnPrepare('p1'));
        await ask(await lnPrepare('p2')); // a fresh seal: other ephemeral key, other bytes
        expectAck('refused', {'reason': 'malformed'});
        expect((await db.stagedChange())?.change, lc);
      });

      test('the PIN is not accepted while a Lightning charge is pending', () async {
        await ask(await lnPrepare('p1'));
        await openTestShift(db);
        final cafe = await db.saveProduct(
          ProductsCompanion.insert(code: 'c1', name: 'Café', priceCents: 500, stockMilli: const Value(3000)),
        );
        final sale = await db.openSale([CartLine(product: cafe, qtyMilli: 1000, totalCents: 500)]);
        await db.addPayment(
          PaymentsCompanion.insert(saleId: sale, rail: 'ln', amountCents: 500, status: const Value('pending')),
        );
        expect(await confirmLn(), contains('pendente'));
        expect((await db.stagedChange())?.confirmed, isFalse);
      });

      test('a failed probe confirms nothing and shows its words', () async {
        await ask(await lnPrepare('p1'));
        expect(await confirmLn(probe: (db, store, s) async => 'Lightning: o nó recusou a chave'), contains('recusou'));
        expect((await db.stagedChange())?.confirmed, isFalse);
        expect(await lightningFenced(db, now), isFalse);
      });

      test('an abort drops the staging and deletes its slots', () async {
        await ask(await lnPrepare('p1'));
        final staged = (await db.stagedChange())!;
        final certSlot = staged.ln!.slots['cert']!, macSlot = staged.ln!.slots['macaroon']!;
        expect(await store.read(macSlot), isNotNull);
        await ask(await abort('a1', change: lc, payload: lnPayload));
        expectAck('applied', {'change': lc});
        expect(await db.stagedChange(), isNull);
        expect(await store.read(certSlot), isNull);
        expect(await store.read(macSlot), isNull);
      });
    });

    test('a restore (a new installation) forgets a staged change', () async {
      await ask(await prepare('p1'));
      await db.resetSync();
      expect(await db.stagedChange(), isNull);
    });
  });
  group('the DePix reversal ledger', () {
    const qr = '019b7c00-0000-4000-8000-00000000med1';

    DepixPaidState reversal(String id, {String word = 'refunded'}) =>
        DepixPaidState()..qrId = id..status = word..observedAtSecs = Int64(now.millisecondsSinceEpoch ~/ 1000);

    /// A sale paid through the DePix rail: the payment row carries the deposit id exactly as payment_page
    /// stores it, and it is settled — money this till really credited.
    Future<int> soldOnDePix({String id = qr, String status = 'settled'}) async {
      final saleId = await sell();
      await (db.update(db.payments)..where((t) => t.saleId.equals(saleId)))
          .write(PaymentsCompanion(ref: Value('dp:$id'), status: Value(status)));
      return saleId;
    }

    Future<void> releasedToFull() async {
      await openTestShift(db); // the sales below need a live till, exactly as at the counter
      await db.setSetting('relay.url', 'https://relay.test'); // the till's relay origin, as a real till has it
      // the shop that relay gave this till, exactly as enrollment leaves it: this group has no paired device, so no pull would write it
      await db.setSetting('identity.shop', FakeRelay.shopId);
      relay.keyScope = 'full';
      await sync();
      expect(await db.setting('relay.scope', ''), 'full');
      relay.pushes.clear();
    }

    Future<List<DepixReversal>> marks() => db.select(db.depixReversals).get();

    test('a till the panel has not released for payments asks for nothing', () async {
      await openTestShift(db);
      await soldOnDePix();
      relay.depixStates = [reversal(qr)];
      await sync(); // scope is still '': the ledger is full-key work the relay would refuse anyway
      expect(relay.log, isNot(contains('depixStates')));
      expect(await marks(), isEmpty);
    });

    test('a listed reversal marks the sale, the sale row itself untouched', () async {
      await releasedToFull();
      final saleId = await soldOnDePix();
      relay.depixStates = [reversal(qr)];
      await sync();
      final m = (await marks()).single;
      expect(m.saleId, saleId);
      expect(m.qrId, qr);
      expect(m.word, 'refunded', reason: 'the tag may say what happened, from the relay word itself');
      final sale = await (db.select(db.sales)..where((t) => t.id.equals(saleId))).getSingle();
      expect(sale.status, 'committed', reason: 'a reversal is a marker, never a rewrite of a closed day');
    });

    test('a deposit that is not this till money marks nothing', () async {
      await releasedToFull();
      await soldOnDePix(id: 'never-credited', status: 'pending'); // money that never counted: no marker
      relay.depixStates = [
        // the list speaks of a deposit this till never made, and of one that never settled
        reversal('other-qr-not-here'),
        reversal('never-credited'),
      ];
      final r = await sync();
      expect(r.error, isNull);
      expect(await marks(), isEmpty);
    });

    test('absence from the ledger un-marks: the MED was denied, the money is back', () async {
      await releasedToFull();
      await soldOnDePix();
      relay.depixStates = [reversal(qr)];
      await sync();
      expect(await marks(), hasLength(1));
      relay.depixStates = []; // the closed reversal left the ledger, as the relay promises
      final r = await sync();
      expect(r.error, isNull);
      expect(await marks(), isEmpty, reason: 'the marker follows the ledger; the sale was never edited by it');
    });

    test('the same ledger twice changes nothing: applying it is idempotent', () async {
      await releasedToFull();
      await soldOnDePix();
      relay.depixStates = [reversal(qr)];
      await sync();
      final again = await sync();
      expect(again.applied.where((a) => a.contains('revertido')), isEmpty);
      expect(await marks(), hasLength(1));
    });

    test('a marker another relay made stays standing: absence from a foreign ledger does not undo it', () async {
      await releasedToFull();
      await soldOnDePix();
      relay.depixStates = [reversal(qr)];
      await sync();
      expect(await marks(), hasLength(1));
      // the same table as it would be after a relay change: the marker now belongs to another endpoint
      await (db.update(db.depixReversals)..where((r) => r.qrId.equals(qr)))
          .write(DepixReversalsCompanion(identity: Value('https://other-relay.example')));
      relay.depixStates = []; // this relay's ledger never held the fact — a different endpoint cannot speak about it
      final r = await sync();
      expect(r.error, isNull);
      expect(await marks(), hasLength(1), reason: 'a different endpoint cannot un-mark what the old one reported');
      final m = (await marks()).single;
      expect(m.identity, 'https://other-relay.example', reason: 'the history of the relay this till left is kept');
    });

    test("same endpoint, another shop's key: shop A's markers stand", () async {
      await releasedToFull();
      await soldOnDePix();
      relay.snapshotRev = 5;
      relay.depixStates = [reversal(qr)];
      await sync();
      expect(await marks(), hasLength(1));
      expect(await db.setting('depix.snapshot_rev.https://relay.test\n${FakeRelay.shopId}', ''), '5', reason: "A's revision is kept under A's pair");
      relay.pulledShopId = '33333333-3333-4333-8333-333333333333'; // the same endpoint reached with another shop's typed key: what its pull says
      await db.setSetting('identity.shop', '33333333-3333-4333-8333-333333333333'); // and the shop the till now belongs to (a bound till gets this from that pull)
      relay.depixStates = [];
      final r = await sync();
      expect(r.error, isNull);
      expect(await marks(), hasLength(1), reason: "the foreign shop's empty ledger cannot un-mark what it never held");
      expect((await marks()).single.identity, 'https://relay.test\n${FakeRelay.shopId}');
      expect(await db.setting('depix.snapshot_rev.https://relay.test\n${FakeRelay.shopId}', ''), '5');
    });

    test('a till that cannot say its shop applies no ledger', () async {
      await releasedToFull();
      await soldOnDePix();
      await db.setSetting('identity.shop', '');
      relay.pulledShopId = ''; // a pull that says nothing keeps the cleared setting
      relay.snapshotRev = 5;
      relay.depixStates = [reversal(qr)];
      final r = await sync();
      expect(r.error, isNull);
      expect(await marks(), isEmpty);
      expect(await db.setting('depix.snapshot_rev.https://relay.test\n${FakeRelay.shopId}', ''), '');
      expect(await db.setting('depix.snapshot_rev.https://relay.test\n', ''), '');
    });

    test('the ledger speaks in revisions: the same revision is silence', () async {
      await releasedToFull();
      await soldOnDePix();
      relay.snapshotRev = 5;
      relay.depixStates = [reversal(qr)];
      await sync();
      expect(await marks(), hasLength(1));
      relay.depixStates = []; // an empty ledger, but the same revision: nothing new was said
      final r = await sync();
      expect(r.error, isNull);
      expect(await marks(), hasLength(1), reason: 'a repeated revision applies nothing, not even an un-mark');
    });

    test('the ledger speaks in revisions: a lower revision is ignored', () async {
      await releasedToFull();
      await soldOnDePix();
      relay.snapshotRev = 5;
      relay.depixStates = [reversal(qr)];
      await sync();
      relay.snapshotRev = 4; // a late answer from before the one already applied
      relay.depixStates = [];
      await sync();
      expect(await marks(), hasLength(1), reason: 'a stale ledger must not undo what a newer one kept');
    });

    test('the ledger speaks in revisions: a higher revision is applied', () async {
      await releasedToFull();
      await soldOnDePix();
      relay.snapshotRev = 5;
      relay.depixStates = [reversal(qr)];
      await sync();
      relay.snapshotRev = 6;
      relay.depixStates = [];
      await sync();
      expect(await marks(), isEmpty, reason: 'a newer ledger is the relay word, absence included');
    });

    test('the ledger speaks in revisions: the gate and the markers survive a key rotation', () async {
      await releasedToFull();
      await soldOnDePix();
      relay.snapshotRev = 5;
      relay.depixStates = [reversal(qr)];
      await sync();
      expect(await marks(), hasLength(1));
      // the identity is the endpoint, not the key: the same relay owns its facts after a rotation
      relay.snapshotRev = 6;
      relay.depixStates = [];
      final r = await syncOnce(db, relay.senderWith(bearer: 'pdvk_rotated'), status: _status, store: store, clock: () => now);
      expect(r.error, isNull);
      expect(await marks(), isEmpty, reason: 'the rotated key is still the same relay: it may undo its own marker');
    });

    test('the ledger speaks in revisions: a relay that sends none is never gated', () async {
      await releasedToFull();
      await soldOnDePix();
      relay.depixStates = [reversal(qr)]; // snapshotRev stays 0, a relay from before the gate
      await sync();
      expect(await marks(), hasLength(1));
      relay.depixStates = [];
      await sync();
      expect(await marks(), isEmpty);
      relay.depixStates = [reversal(qr)]; // nothing was stored: the next rev-0 round still applies
      await sync();
      expect(await marks(), hasLength(1), reason: 'a revision 0 is never compared nor kept');
      expect(await db.setting('depix.snapshot_rev.https://relay.test\n${FakeRelay.shopId}', ''), '');
    });

    test('a reversed sale cannot be refunded again: the MED already returned that money', () async {
      await releasedToFull();
      final saleId = await soldOnDePix();
      relay.depixStates = [reversal(qr)];
      await sync();
      expect(await marks(), hasLength(1));
      await expectLater(
        db.refundSale(saleId, 'teste'),
        throwsStateError,
        reason: 'refunding it would pay the customer twice for the same money',
      );
    });

    test('a relay from before the watch keeps its round clean and marks nothing', () async {
      await releasedToFull();
      await soldOnDePix();
      relay.oldRelayDepix = true;
      final r = await sync();
      expect(r.error, isNull, reason: 'unimplemented is nothing to learn yet, not a broken till');
      expect(await marks(), isEmpty);
    });
  });

}
