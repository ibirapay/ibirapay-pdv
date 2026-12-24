// The till's side of the dashboard data path. SQLite triggers (sync_triggers.dart) copy every changed row into
// `event_outbox`; a pump pushes them to the relay (`PdvRelay.PushEvents`) and pulls the settings the dashboard asked for
// (`PullConfig`). Nothing here ever blocks a sale: a failed push stays queued and is retried.
//
// A POS is (shop, install_id): a random UUID made once on this device. An event's identity is its outbox id, stable across
// retries, so the relay stores it once even when a reply is lost or the API key was replaced meanwhile.
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter/services.dart';
import 'package:grpc/grpc.dart';

import 'build_info.dart';
import 'db.dart';
import 'drain.dart';
import 'gen/pdv.pbgrpc.dart';
import 'identity.dart';
import 'payment_release.dart' show clearRelease;
import 'receiving.dart';
import 'remote_config.dart';
import 'secret_store.dart';
import 'stable_feed.dart' show RelayClient;
import 'sync_triggers.dart';

const syncBatchEvents = 200, syncBatchBytes = 400000;

typedef SyncResult = ({int sent, int pending, int dead, List<String> applied, String? error});

typedef SyncSender = ({
  Future<PushEventsResponse> Function(PushEventsRequest, {DeviceIdentity? device}) push,
  Future<PullConfigResponse> Function(PullConfigRequest, {DeviceIdentity? device}) pull,
  Future<RegisterDeviceResponse> Function(RegisterDeviceRequest) register,
  Future<RefreshPairingResponse> Function(RefreshPairingRequest) refresh,
  Future<AckCommandResponse> Function(AckCommandRequest) ack,
  // what the relay observed about this shop's paid DePix deposits (the reversal watch)
  Future<GetDepixPaidStatesResponse> Function() depixStates,
  String bearerHash,
  Future<void> Function() close,
});

/// Apply the relay's reversal ledger (GetDepixPaidStates): the list is exactly this shop's DePix
/// deposits whose last real word is a reversal — money this till credited and must show as taken back.
/// ABSENCE from the list is the other word: a marker whose deposit left the ledger had a denied MED,
/// and the money is back — the marker goes, the sale does not change (closed days are never rewritten
/// here, the marker is a separate fact). Only money this till counted as settled or late is markable:
/// a row that never credited money has nothing to take back. [identity] is one shop's ledger at one
/// endpoint: the configured relay.url plus the shop id that relay gave for it (identity.shop), newline-joined.
/// A key rotation changes neither part, so the till's own relay keeps its facts across a rotation; a till that
/// changed relays keeps the old relay's facts standing, because absence from a ledger that never held the fact
/// does not speak about it (review HIGH 11-17). A typed key of another shop at the same endpoint is a different
/// identity, and its ledger — empty or foreign — can neither mark nor un-mark this till's facts.
/// [snapshotRev] is the ledger's revision: one at or below the highest already applied for this identity
/// is a stale or repeated answer and applies NOTHING (a late answer must not un-mark what a newer one
/// kept). 0 is a relay from before the gate: applied as always and nothing stored or compared — old relays
/// stay tolerated. Idempotent by construction — the table is keyed by deposit id, marking checks
/// existence, and un-marking only touches own rows.
Future<List<String>> applyDepixStates(
  AppDb db,
  List<DepixPaidState> states, {
  required String identity,
  required int snapshotRev,
}) async {
  final revKey = 'depix.snapshot_rev.$identity';
  if (snapshotRev > 0 && snapshotRev <= (int.tryParse(await db.setting(revKey, '0')) ?? 0)) return [];
  final applied = <String>[];
  final open = {for (final st in states) st.qrId};
  for (final st in states) {
    if (st.qrId.isEmpty) continue;
    final marked =
        await (db.select(db.depixReversals)..where((r) => r.qrId.equals(st.qrId))).getSingleOrNull();
    if (marked != null) continue; // already a fact here
    final pays = await (db.select(db.payments)..where((p) => p.ref.equals('dp:${st.qrId}'))).get();
    final paid = pays.where((p) => p.status == 'settled' || p.status == 'late').firstOrNull;
    if (paid == null) continue; // not this till's deposit, or it never credited money
    await db.into(db.depixReversals).insert(
      DepixReversalsCompanion.insert(
        qrId: st.qrId,
        paymentId: paid.id,
        saleId: paid.saleId,
        detectedAt: Value(DateTime.fromMillisecondsSinceEpoch(st.observedAtSecs.toInt() * 1000)),
        word: st.status,
        identity: identity,
      ),
    );
    applied.add('pix revertido na venda #${paid.saleId}');
  }
  for (final m in await db.select(db.depixReversals).get()) {
    if (m.identity != identity) continue; // another relay's fact: this ledger cannot undo it
    if (open.contains(m.qrId)) continue;
    // the ledger says this money is where it was: the marker was the same fact, and it is undone
    await (db.delete(db.depixReversals)..where((r) => r.qrId.equals(m.qrId))).go();
    applied.add('reversão desfeita na venda #${m.saleId}');
  }
  if (snapshotRev > 0) await db.setSetting(revKey, '$snapshotRev');
  return applied;
}

/// Not a [GrpcError]: the answer or the local state made no sense (a network failure is a GrpcError, `unavailable`). It used to read
/// "sem conexão com o servidor", which hid a local failure behind a network one.
String _human(Object e) {
  if (e is! GrpcError) {
    final text = '$e'.replaceAll(RegExp(r'\s+'), ' ');
    return 'erro no aparelho: ${e.runtimeType}${text.isEmpty ? '' : ' ${text.length > 120 ? text.substring(0, 120) : text}'}';
  }
  final m = e.message ?? '';
  if (e.code == StatusCode.unauthenticated && m.contains('time outside')) {
    return 'o relógio do aparelho está fora de hora: acerte a data e a hora';
  }
  if (e.code == StatusCode.permissionDenied && m.contains('retired')) return 'aparelho desativado pelo painel';
  if (e.code == StatusCode.unauthenticated && (m.contains('signature not valid') || m.contains('sign the call'))) {
    return 'o painel não reconhece a chave deste aparelho: fale com o suporte IBIRAPAY';
  }
  return '${e.codeName}: $m'.trim();
}

/// The relay's event id for an outbox row: 8 to 80 of `A-Z a-z 0-9 . _ : -`.
String eventId(int outboxId) => 'e${outboxId.toString().padLeft(12, '0')}';

String _uuid4() {
  final r = Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
}

extension SyncLedger on AppDb {
  /// This device's POS id, made on first use.
  Future<String> installId() async {
    final have = await setting('sync.install_id', '');
    if (have.isNotEmpty) return have;
    final id = _uuid4();
    await setSetting('sync.install_id', id);
    return id;
  }

  /// Starts the change feed: the existing rows are queued once and the triggers take over from there, in ONE
  /// transaction, so a row is either in the backfill or caught by a trigger, never lost between the two.
  Future<void> startSync() => transaction(() async {
    if (await setting('sync.on', '') == '1') return;
    await backfillSync(this);
    await setSetting('sync.on', '1');
  });

  /// Forgets the reporting identity: a database restored from a backup is a different history, so it becomes a NEW POS
  /// (new install_id) that reports everything again; the dashboard retires the old one. Pending events are dropped.
  Future<void> resetSync() => transaction(() async {
    for (final k in [
      'sync.install_id',
      'sync.on',
      'sync.rev',
      'sync.last_command',
      'identity.state',
      'identity.supersedes',
      'identity.pair_expires',
      'identity.skip_until',
      'identity.shop',
      // a staged change belongs to the installation it was made for
      'receiving.staged',
    ]) {
      await deleteSetting(k);
    }
    await delete(eventOutbox).go();
  });

  /// Pending events, oldest first, within the relay's batch caps (always at least one).
  Future<List<EventOutboxData>> pendingEvents() async {
    final rows =
        await (select(eventOutbox)
              ..where((e) => e.state.equals('pending'))
              ..orderBy([(e) => OrderingTerm.asc(e.id)])
              ..limit(syncBatchEvents))
            .get();
    final out = <EventOutboxData>[];
    var bytes = 0;
    for (final r in rows) {
      bytes += utf8.encode(r.payload).length + 80;
      if (out.isNotEmpty && bytes > syncBatchBytes) break;
      out.add(r);
    }
    return out;
  }

  Future<int> pendingEventCount() async =>
      (await customSelect("SELECT count(*) AS n FROM event_outbox WHERE state = 'pending'").getSingle()).read<int>('n');

  Future<int> pendingPaymentCount() async =>
      (await customSelect("SELECT count(*) AS n FROM payments WHERE status = 'pending'").getSingle()).read<int>('n');

  Future<int> deadEventCount() async =>
      (await customSelect("SELECT count(*) AS n FROM event_outbox WHERE state = 'dead'").getSingle()).read<int>('n');
}

TillEvent _event(EventOutboxData e) => TillEvent(
  eventId: eventId(e.id),
  kind: e.kind,
  occurredAt: e.occurredAt.toUtc().toIso8601String(),
  payloadJson: e.payload,
);

/// What this till says about itself with every push.
Future<TillStatus> tillStatus(AppDb db) async {
  var battery = -1;
  try {
    final r = await const MethodChannel('ibirapay/device').invokeMethod<Map>('battery');
    battery = (r?['percent'] as int?) ?? -1;
  } catch (_) {
    // no battery service (desktop, an old build): unknown
  }
  final mode = await db.setting('till.mode', 'catalogo');
  final version = appCommit.isEmpty ? appVersion : '$appVersion ($appCommit)';
  return TillStatus(
    appVersion: version.length > 40 ? version.substring(0, 40) : version,
    // null when the build is not stamped (a dev run): the relay re-encodes the request without a zero field, so a sent 0 breaks
    // the signature of the whole call (found on the first Windows run)
    build: int.tryParse(appBuild),
    battery: battery.clamp(-1, 100),
    mode: const {'catalogo', 'pos', 'ambos'}.contains(mode) ? mode : 'catalogo',
    // what this till says about its own backlog: an assertion for the panel's "números parciais", not financial proof
    pendingEvents: await db.pendingEventCount(),
    deadEvents: await db.deadEventCount(),
    pendingPayments: await db.pendingPaymentCount(),
    statusVersion: 1,
    drainBlockers: await db.isDraining() ? await db.setting('drain.blockers', '{}') : null,
  );
}

/// Makes this installation known to the relay: a CANDIDATE until the owner types the pairing code this device shows. Returns the
/// identity to sign with, or null when the till must go on without one (an older relay, or keys that cannot be read): its
/// sales still reach the dashboard as before.
///
/// While the device is only a candidate it registers EVERY round: a repeat is a no-op for the relay, but a candidate the relay
/// forgot (expired after a week, turned away by the owner) would otherwise leave every signed call refused for good. A BOUND
/// device has nothing to ask.
Future<DeviceIdentity?> _link(AppDb db, SyncSender s, SecretStore store, String install, DateTime now) async {
  final DeviceIdentity dev;
  try {
    dev = await DeviceIdentity.load(store);
  } on DeviceKeysDamaged {
    await db.setSetting('identity.state', 'damaged');
    return null;
  }
  // a till being retired is still a bound device: registering again would take it out of `draining`
  final state = await db.setting('identity.state', '');
  if ((state == 'bound' || state == 'draining') && await db.setting('identity.registered', '') == install) {
    return dev;
  }
  final secs = now.millisecondsSinceEpoch ~/ 1000;
  if (secs < (int.tryParse(await db.setting('identity.skip_until', '0')) ?? 0)) return null;
  // the code is kept BEFORE the call: a retry after a lost answer repeats the very same registration
  final stored = await store.read('device.pair.code') ?? '';
  var code = stored.startsWith('$install:') ? stored.substring(install.length + 1) : '';
  if (code.isEmpty) {
    code = newPairCode();
    await store.write('device.pair.code', '$install:$code');
  }
  // the installation this one replaces: the last one the relay ACCEPTED this device as bound (a restore), fixed when this one
  // is first registered and repeated unchanged afterwards
  var supersedes = await db.setting('identity.registered', '') == install
      ? await db.setting('identity.supersedes', '')
      : (await store.read('device.last_install') ?? '');
  if (supersedes == install) supersedes = '';
  Future<RegisterDeviceResponse> attempt(String replaces) async {
    final pair = pairHash(install, code);
    final sig = await dev.sign(
      registerMessage(
        installId: install,
        signPublic: dev.signPublic,
        sealPublic: dev.sealPublic,
        supersedes: replaces,
        pair: pair,
        ts: secs,
        bearerHash: s.bearerHash,
      ),
    );
    return s.register(
      RegisterDeviceRequest(
        installId: install,
        signPub: dev.signPublic,
        sealPub: dev.sealPublic,
        supersedesInstallId: replaces,
        pairHash: pair,
        ts: Int64(secs),
        sig: sig,
      ),
    );
  }

  RegisterDeviceResponse got;
  try {
    got = await attempt(supersedes);
  } on GrpcError catch (e) {
    if (e.code == StatusCode.unimplemented) {
      await db.setSetting('identity.skip_until', '${secs + 3600}');
      return null;
    }
    // the installation it replaced is not this device's bound one (nothing to replace): register as a plain new one
    if (e.code == StatusCode.failedPrecondition && supersedes.isNotEmpty && (e.message ?? '').contains('supersedes')) {
      supersedes = '';
      got = await attempt('');
    } else {
      rethrow;
    }
  }
  final bound = got.state == 'bound';
  // one step: `registered` is the last mark, so a crash in the middle leaves a state this function repairs by registering again
  await db.transaction(() async {
    await db.setSetting('identity.supersedes', supersedes);
    await db.setSetting('identity.state', bound ? 'bound' : 'candidate');
    await db.setSetting('identity.pair_expires', got.pairExpires);
    await db.setSetting('identity.registered', install);
  });
  if (bound) {
    await store.write('device.last_install', install);
    await store.delete('device.pair.code');
  } else if (got.codeUnusable) {
    await _newCode(db, s, store, dev, install, secs);
  }
  return dev;
}

/// The code on the screen is burned or expired: a new one, proposed and kept BEFORE it is sent, so a lost answer is repeated with
/// the same code (the relay accepts an exact repeat) instead of leaving the screen and the relay with different codes.
Future<void> _newCode(AppDb db, SyncSender s, SecretStore store, DeviceIdentity dev, String install, int secs) async {
  final proposed = await store.read('device.pair.next') ?? '';
  var code = proposed.startsWith('$install:') ? proposed.substring(install.length + 1) : '';
  if (code.isEmpty) {
    code = newPairCode();
    await store.write('device.pair.next', '$install:$code');
  }
  final pair = pairHash(install, code);
  final sig = await dev.sign(
    refreshMessage(installId: install, signPublic: dev.signPublic, pair: pair, ts: secs, bearerHash: s.bearerHash),
  );
  try {
    final got = await s.refresh(
      RefreshPairingRequest(installId: install, signPub: dev.signPublic, pairHash: pair, ts: Int64(secs), sig: sig),
    );
    await store.write('device.pair.code', '$install:$code');
    await store.delete('device.pair.next');
    await db.setSetting('identity.pair_expires', got.pairExpires);
  } on GrpcError catch (e) {
    // refused: the shown code is still good after all (or today's limit is reached). The proposal is dropped.
    if (e.code != StatusCode.failedPrecondition && e.code != StatusCode.resourceExhausted) rethrow;
    await store.delete('device.pair.next');
  }
}

/// Signs and sends the answer to one command.
Future<void> _answer(
  SyncSender s,
  DeviceIdentity dev,
  String shopId,
  String install,
  String commandId,
  String status,
  Map<String, Object?> result,
) async {
  final text = jsonEncode(result);
  final sig = await dev.sign(
    ackMessage(shopId: shopId, installId: install, commandId: commandId, status: status, resultJson: text),
  );
  await s.ack(AckCommandRequest(installId: install, commandId: commandId, status: status, resultJson: text, sig: sig));
}

/// Applies what the panel asked for and tells the relay, one command at a time. A command is applied once (its id is kept in the
/// same transaction as its effect) and answered with this device's signature; one that cannot be answered now stays at the relay
/// and comes again. [flush] sends the outbox (a drain needs everything out before it is answered).
Future<List<String>> _commands(
  AppDb db,
  SyncSender s,
  DeviceIdentity dev,
  String install,
  PullConfigResponse got,
  Future<void> Function() flush,
  SecretStore store,
  DateTime now,
) async {
  final done = <String>[];
  for (final c in got.commands) {
    if (c.kind == 'drain' || c.kind == 'resume') {
      await _control(db, s, dev, install, got, c, flush);
      continue;
    }
    if (c.kind.startsWith('receiving_')) {
      await handleReceivingCommand(
        db,
        store,
        c,
        shop: got.shopId,
        install: install,
        now: now,
        dev: dev,
        answer: (status, result) => _answer(s, dev, got.shopId, install, c.id, status, result),
      );
      continue;
    }
    var status = 'applied';
    var applied = <String>[];
    Map<String, Object?> before = {};
    if (c.kind != 'settings') {
      status = 'refused';
    } else if (await db.setting('sync.last_command', '') != c.id) {
      try {
        final decoded = jsonDecode(c.payloadJson);
        final settings = decoded is Map
            ? {
                for (final e in decoded.entries)
                  if (e.value is String) '${e.key}': e.value as String,
              }
            : <String, String>{};
        applied = await db.transaction(() async {
          // what each key held BEFORE this command, so the panel can offer to go back to exactly that
          for (final k in settings.keys) {
            if (validRemoteSetting(k, settings[k]!)) before[k] = await _currentSetting(db, k);
          }
          final keys = await applyRemoteConfig(db, settings);
          await db.setSetting('sync.rev', '${c.targetRev.toInt()}');
          await db.setSetting('sync.last_command', c.id);
          return keys;
        });
      } on FormatException {
        status = 'refused';
      }
    }
    done.addAll(applied);
    await _answer(
      s,
      dev,
      got.shopId,
      install,
      c.id,
      status,
      status == 'applied'
          ? {'applied': applied, 'rev': c.targetRev.toInt(), if (before.isNotEmpty) 'before': before}
          : {'refused': c.kind},
    );
  }
  return done;
}

/// The value a remotely settable key holds now, as the panel would have set it (null = never set).
Future<String?> _currentSetting(AppDb db, String key) async {
  final v = await db.setting(key, '\u0000');
  return v == '\u0000' ? null : v;
}

/// `drain` (the panel is retiring this till) and `resume` (it changed its mind). A command older than one already applied is answered
/// and ignored. A drain is answered only when nothing is left open: then the barrier goes out as the LAST outbox row and the answer
/// names it; if anything is written after it (a late payment), a new barrier is made and the answer waits for the next round.
Future<void> _control(
  AppDb db,
  SyncSender s,
  DeviceIdentity dev,
  String install,
  PullConfigResponse got,
  Command c,
  Future<void> Function() flush,
) async {
  final epoch = c.epoch.toInt();
  final have = int.tryParse(await db.setting('control.epoch', '0')) ?? 0;
  Future<void> answer(String status, Map<String, Object?> result) =>
      _answer(s, dev, got.shopId, install, c.id, status, result);
  if (epoch < have) return answer('applied', {'stale': epoch});
  if (c.kind == 'resume') {
    await db.endDrain(epoch: epoch);
    drainView.value = null;
    return answer('applied', {'epoch': epoch});
  }
  if (!await db.isDraining() || await db.setting('drain.command', '') != c.id) {
    await db.beginDrain(command: c.id, epoch: epoch);
  }
  final blockers = await db.refreshDrainView();
  if (blockers == null || blockers.isNotEmpty) return; // the heartbeat tells the panel what is left
  await flush();
  var barrier = int.tryParse(await db.setting('drain.barrier', ''));
  if (barrier == null || barrier != await db.outboxHighWater()) {
    barrier = await db.enqueueBarrier(command: c.id, epoch: epoch);
  }
  await flush();
  // something was written meanwhile, or the barrier did not leave: not the last row, try again next round
  if (await db.pendingEventCount() != 0 || barrier != await db.outboxHighWater()) return;
  // the last look before the answer: a payment that settled during the flush reopens the question
  if ((await db.drainBlockers()).isNotEmpty) return;
  try {
    await answer('applied', {'barrier': eventId(barrier), 'epoch': epoch, 'dead': await db.deadEventCount()});
    // Whatever was written between that look and the relay's reply is outside the barrier: the relay will not take it once the
    // installation is retired, so it is counted and shown instead of being lost without a trace.
    final late = await db.outboxHighWater() - barrier;
    if (late > 0) await db.setSetting('drain.late_events', '$late');
  } on GrpcError catch (e) {
    // the relay did not find the barrier last: a new one next round
    if (e.code != StatusCode.failedPrecondition) rethrow;
  }
}

/// One round: register the device if the relay has not met it, heartbeat, the pending events in batches, then the settings and
/// commands the dashboard asked for. Never throws.
Future<SyncResult> syncOnce(
  AppDb db,
  SyncSender s, {
  Future<TillStatus> Function(AppDb)? status,
  SecretStore? store,
  DateTime Function()? clock,
}) async {
  var sent = 0;
  final applied = <String>[];
  Future<SyncResult> done(String? error) async => (
    sent: sent,
    pending: await db.pendingEventCount(),
    dead: await db.deadEventCount(),
    applied: applied,
    error: error,
  );
  // where a failure happened, said with it: a round that dies after the heartbeat looks the same from the relay's side as one that works
  var step = 'registro do aparelho';
  try {
    // a retired POS stays quiet: nothing is sent, nothing is lost (the database is untouched)
    if (await db.setting('identity.state', '') == 'retired') return await done('aparelho desativado pelo painel');
    final install = await db.installId();
    final secrets = store ?? SecretStore();
    final now = (clock ?? DateTime.now)();
    final dev = await _link(db, s, secrets, install, now);
    step = 'sinal de vida';
    final st = await (status ?? tillStatus)(db);
    PushEventsRequest request(Iterable<TillEvent> events) =>
        PushEventsRequest(events: events, status: st, installId: install);
    // the heartbeat comes first: a relay that cannot be reached (or does not know the RPC yet) must not start the feed
    await s.push(request(const []), device: dev);
    step = 'envio dos eventos';
    await db.startSync();
    Future<void> flush() async {
      while (true) {
        final batch = await db.pendingEvents();
        if (batch.isEmpty) break;
        try {
          await s.push(request(batch.map(_event)), device: dev);
          await _acked(db, batch);
          sent += batch.length;
        } on GrpcError catch (e) {
          if (e.code != StatusCode.invalidArgument) rethrow;
          // the batch is refused whole: find the event(s) the relay cannot take, send the rest
          for (final one in batch) {
            try {
              await s.push(request([_event(one)]), device: dev);
              await _acked(db, [one]);
              sent++;
            } on GrpcError catch (e) {
              if (e.code != StatusCode.invalidArgument) rethrow;
              await (db.update(db.eventOutbox)..where((x) => x.id.equals(one.id))).write(
                EventOutboxCompanion(
                  state: const Value('dead'),
                  attempts: Value(one.attempts + 1),
                  lastError: Value('${e.codeName}: ${e.message ?? ''}'.trim()),
                ),
              );
            }
          }
        }
      }
    }

    await flush();
    step = 'busca da configuração';
    final since = int.tryParse(await db.setting('sync.rev', '0')) ?? 0;
    final got = await s.pull(
      PullConfigRequest(
        sinceRev: Int64(since),
        installId: install,
        commandsSupported: dev != null,
        capabilities: dev != null ? const ['settings', 'drain', receivingCapability] : const [],
      ),
      device: dev,
    );
    step = 'resposta da configuração';
    if (dev != null) {
      if (got.installState == 'active') {
        // a till being retired stays `draining` until the panel resumes or retires it
        if (!await db.isDraining()) {
          await db.setSetting('identity.state', 'bound');
        }
        // from here this installation is the one a restore replaces
        await secrets.write('device.last_install', install);
        await secrets.delete('device.pair.code');
        await secrets.delete('device.pair.next');
      }
      if (got.shopId.isNotEmpty) await db.setSetting('identity.shop', got.shopId);
    }
    // whether this key may take payments (an activated till starts `sync`): the owner's release shows up here
    if (got.keyScope == 'sync' || got.keyScope == 'full') await db.setSetting('relay.scope', got.keyScope);
    if (got.keyScope == 'full') await clearRelease(secrets);
    if (got.changed && got.rev.toInt() > since) {
      applied.addAll(await applyRemoteConfig(db, got.settings));
      await db.setSetting('sync.rev', '${got.rev.toInt()}');
    }
    step = 'comandos do painel';
    if (dev != null) {
      // an expired change clears on EVERY sync round, not only one with commands to run: the relay sends nothing, yet its slots and banner must not outlive the date
      await expireStagedChange(db, secrets, now);
      if (got.commands.isNotEmpty) applied.addAll(await _commands(db, s, dev, install, got, flush, secrets, now));
    }
    step = 'reversões do DePix';
    // money-side work, and a full-key call: a till the panel has not released for payments has no DePix
    // to learn about, and a relay older than this feature must not break the round — unimplemented is
    // simply nothing to learn yet. Any other answer travels as the round's error, like every step does.
    if (await db.setting('relay.scope', '') == 'full') {
      final url = await db.setting('relay.url', ''), shopId = await db.setting('identity.shop', '');
      // a till that cannot say which shop it is cannot apply a ledger where absence is a word: no fetch, nothing applied
      if (shopId.isNotEmpty) {
        try {
          final resp = await s.depixStates();
          applied.addAll(
            await applyDepixStates(
              db,
              resp.states,
              identity: '$url\n$shopId', // newline-joined: a URL can never collide across the concatenation
              snapshotRev: resp.snapshotRev.toInt(),
            ),
          );
        } on GrpcError catch (e) {
          if (e.code != StatusCode.unimplemented) rethrow;
        }
      }
    }
    return await done(null);
  } catch (e) {
    if (e is GrpcError && e.code == StatusCode.permissionDenied && (e.message ?? '').contains('retired')) {
      await db.setSetting('identity.state', 'retired');
    }
    return await done('${_human(e)} (etapa: $step)');
  }
}

Future<void> _acked(AppDb db, List<EventOutboxData> batch) =>
    (db.delete(db.eventOutbox)..where((e) => e.id.isIn(batch.map((b) => b.id)))).go();

/// Builds the sender from the relay settings; null when the till has no relay configured (nothing is queued then).
Future<SyncSender?> openSyncSender(AppDb db) async {
  final url = await db.setting('relay.url', ''), keyRef = await db.setting('relay.key_file', '');
  if (url.isEmpty || keyRef.isEmpty) return null;
  final client = RelayClient.fromSettings(url, await secretText(SecretStore(), keyRef, 'relay.key_file'));
  return (
    push: client.pushEvents,
    pull: client.pullConfig,
    register: client.registerDevice,
    refresh: client.refreshPairing,
    ack: client.ackCommand,
    depixStates: () => client.getDepixPaidStates(),
    bearerHash: client.bearerHash,
    close: client.close,
  );
}

/// Runs the sync: once at start and every [every] while the app is open (the dashboard's "last seen" is this cadence).
class SyncPump {
  SyncPump._(this.db);
  final AppDb db;
  static final _pumps = Expando<SyncPump>();
  static SyncPump of(AppDb db) => _pumps[db] ??= SyncPump._(db);

  Timer? _timer;
  bool _running = false;
  SyncResult? last;

  /// Overridable for tests: how a sender is made, and where the device keys live.
  static Future<SyncSender?> Function(AppDb db) opener = openSyncSender;
  static SecretStore Function() secrets = SecretStore.new;

  void start({Duration every = const Duration(minutes: 1)}) {
    _timer ??= Timer.periodic(every, (_) => kick());
    kick().ignore();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Syncs now unless a round is already running. Never throws: the outcome is in [last].
  Future<SyncResult?> kick() async {
    if (_running) return last;
    _running = true;
    try {
      final s = await opener(db);
      if (s == null) return last = (sent: 0, pending: 0, dead: 0, applied: const [], error: 'relay não configurado');
      try {
        return last = await syncOnce(db, s, store: secrets());
      } finally {
        await s.close();
        await db.refreshReceivingView(); // a change that arrived (or was taken back) in this round
      }
    } catch (e) {
      return last = (sent: 0, pending: 0, dead: 0, applied: const [], error: _human(e));
    } finally {
      _running = false;
    }
  }
}
