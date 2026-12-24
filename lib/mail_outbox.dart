// Reports by e-mail (plan section 15, B2). The till queues a report in its own outbox and a pump sends it through the
// relay (`PdvRelay.SendReport`): the relay holds the mail key, binds the recipients to this till's key and mails a fixed
// template. Closing a shift never waits for the network; a failed send stays queued and is retried.
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart' show Sha256;
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:grpc/grpc.dart';

import 'backup_db.dart' show csvLine, csvMoney;
import 'db.dart';
import 'cash.dart';
import 'gen/pdv.pbgrpc.dart';
import 'payment_page.dart' show railNames;
import 'stable_feed.dart' show RelayClient;
import 'secret_store.dart';

const maxBodyBytes = 20000, maxCsvBytes = 512000, maxTitleChars = 80;

/// Manual extratos one till may queue per rolling 24 h: the relay's daily cap (30 by default) stays free for the shift
/// closings, which are never limited here.
const maxManualExtratosPerDay = 6;

const reportDuplicate = -1, reportLimit = -2;

/// What a flush did, for the screen.
typedef FlushResult = ({int sent, int pending, String? error});

/// Sends one report; throws [GrpcError] (the code decides what happens next).
typedef ReportSender = Future<SendReportResponse> Function(SendReportRequest request);

extension MailLedger on AppDb {
  /// Queues a report. Texts over the relay's caps are cut here (the relay refuses, never truncates).
  /// With [outboxId] the report has a deterministic identity (a shift's closing report is `shift-<id>`): queueing it
  /// twice is a no-op and returns -1, so a crash between closing a shift and queueing, or a retry, can never duplicate it.
  Future<int> enqueueReport({
    required String kind,
    required String title,
    required String body,
    String? csvName,
    Uint8List? csv,
    String? outboxId,
    String? relayId,
  }) async {
    if (outboxId != null &&
        await (select(mailOutbox)..where((m) => m.outboxId.equals(outboxId))).getSingleOrNull() != null) {
      return reportDuplicate; // already queued (the unique index is the backstop)
    }
    if (kind == 'extrato') {
      final since = DateTime.now().subtract(const Duration(hours: 24));
      final made = await (select(
        mailOutbox,
      )..where((m) => m.kind.equals('extrato') & m.createdAt.isBiggerOrEqualValue(since))).get();
      if (made.length >= maxManualExtratosPerDay) return reportLimit;
    }
    var t = title.replaceAll(RegExp(r'[\r\n\t]+'), ' ').trim();
    if (t.isEmpty) t = 'Relatório';
    if (t.runes.length > maxTitleChars) t = String.fromCharCodes(t.runes.take(maxTitleChars));
    var b = body;
    if (utf8.encode(b).length > maxBodyBytes) {
      final cut = utf8.decode(utf8.encode(b).sublist(0, maxBodyBytes - 200), allowMalformed: true);
      b = '$cut\n\n[texto cortado: era grande demais para o e-mail]';
    }
    final keepCsv = csv != null && csv.isNotEmpty && csv.length <= maxCsvBytes && csvName != null;
    final random = Random.secure();
    final id = outboxId ?? 'r${List.generate(20, (_) => random.nextInt(16).toRadixString(16)).join()}';
    return into(mailOutbox).insert(
      mode: InsertMode.insertOrIgnore,
      MailOutboxCompanion.insert(
        outboxId: id,
        kind: kind,
        title: t,
        body: b,
        csvName: Value(keepCsv ? csvName : null),
        csv: Value(keepCsv ? csv : null),
        relayId: Value(relayId),
      ),
    );
  }

  /// Pending reports, the shift closings FIRST (a pile of manual extratos must never delay the owner's shortage report
  /// behind the relay's daily cap), oldest first within each kind.
  Future<List<MailOutboxData>> pendingReports() async {
    final rows =
        await (select(mailOutbox)
              ..where((m) => m.state.equals('pending'))
              ..orderBy([(m) => OrderingTerm.asc(m.id)]))
            .get();
    return [...rows.where((r) => r.kind == 'shift'), ...rows.where((r) => r.kind != 'shift')];
  }

  Stream<List<MailOutboxData>> watchOutbox() =>
      (select(mailOutbox)
            ..orderBy([(m) => OrderingTerm.desc(m.id)])
            ..limit(30))
          .watch();

  /// Sends what is pending, oldest first, through [send]. A refusal that no retry can fix (INVALID_ARGUMENT) marks the
  /// report `dead` with the reason; anything else (network down, no address bound yet, daily cap, relay error) leaves it
  /// pending with the reason, and the flush STOPS: the next reports would meet the same wall.
  ///
  /// [identity] is the fingerprint of the relay key sending now: a report queued under another key (a database restored
  /// onto a device provisioned for another shop, a re-keyed till) is never sent by this one, it is marked dead and the
  /// owner is told; a report queued before any relay was configured is adopted by this key.
  Future<FlushResult> flushOutbox(ReportSender send, {DateTime? now, String? identity}) async {
    var sent = 0;
    for (final r in await pendingReports()) {
      if (identity != null) {
        if (r.relayId == null) {
          await (update(
            mailOutbox,
          )..where((m) => m.id.equals(r.id))).write(MailOutboxCompanion(relayId: Value(identity)));
        } else if (r.relayId != identity) {
          await (update(mailOutbox)..where((m) => m.id.equals(r.id))).write(
            const MailOutboxCompanion(
              state: Value('dead'),
              lastError: Value('queued under another relay key: not sent by this one'),
            ),
          );
          continue;
        }
      }
      try {
        final answer = await send(
          SendReportRequest(
            outboxId: r.outboxId,
            title: r.title,
            body: r.body,
            csvName: r.csvName ?? '',
            csv: r.csv ?? const <int>[],
          ),
        );
        await (update(mailOutbox)..where((m) => m.id.equals(r.id))).write(
          MailOutboxCompanion(
            state: const Value('sent'),
            sentAt: Value(now ?? DateTime.now()),
            attempts: Value(r.attempts + 1),
            lastError: const Value(null),
            sentTo: Value(answer.sentTo.join(', ')),
          ),
        );
        sent++;
      } on GrpcError catch (e) {
        final dead = e.code == StatusCode.invalidArgument;
        final why = '${e.codeName}: ${e.message ?? ''}'.trim();
        await (update(mailOutbox)..where((m) => m.id.equals(r.id))).write(
          MailOutboxCompanion(
            state: Value(dead ? 'dead' : 'pending'),
            attempts: Value(r.attempts + 1),
            lastError: Value(why),
          ),
        );
        if (!dead) return (sent: sent, pending: (await pendingReports()).length, error: _human(e));
      } catch (e) {
        await (update(mailOutbox)..where((m) => m.id.equals(r.id))).write(
          MailOutboxCompanion(attempts: Value(r.attempts + 1), lastError: Value('$e')),
        );
        return (sent: sent, pending: (await pendingReports()).length, error: 'sem conexão com o servidor');
      }
    }
    return (sent: sent, pending: (await pendingReports()).length, error: null);
  }
}

String _human(GrpcError e) => switch (e.code) {
  StatusCode.failedPrecondition => 'nenhum e-mail está vinculado a este caixa: peça ao suporte',
  StatusCode.resourceExhausted => 'limite diário de relatórios por e-mail atingido',
  StatusCode.unauthenticated => 'a chave do relay foi recusada',
  StatusCode.permissionDenied => 'pagamentos ainda não liberados: libere em Ajustes > Painel da loja',
  _ => 'servidor de e-mail indisponível, tentando de novo mais tarde',
};

/// The CSV of one shift: every payment that arrived in it, with its sale. Totals and rails only: no customer data.
Future<Uint8List> shiftCsv(AppDb db, int sessionId) async {
  final rows = await (db.select(db.payments)..where((p) => p.sessionId.equals(sessionId))).get();
  final lines = [
    csvLine(['pagamento', 'venda', 'forma', 'situacao', 'valor', 'troco', 'recebido_em']),
    for (final p in rows)
      csvLine([
        p.id,
        p.saleId,
        p.rail,
        p.status,
        csvMoney(p.amountCents),
        csvMoney(p.changeCents),
        p.settledAt == null ? '' : '${p.settledAt}'.substring(0, 19),
      ]),
  ];
  return Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode('${lines.join('\r\n')}\r\n')]);
}

/// Queues the closing report of shift [shiftId] from its frozen snapshot, once (`shift-<id>-<opened at>`). Used right after a close
/// and again at start for every shift closed in the last [days] days: a crash or a failure between the close and the
/// queueing is repaired, never silently lost, and the owner's shortage report cannot be skipped by killing the app.
Future<bool> enqueueShiftReport(AppDb db, int shiftId, {String? snapshot}) async {
  final shift = await (db.select(db.cashSessions)..where((s) => s.id.equals(shiftId))).getSingleOrNull();
  final snap = snapshot ?? shift?.snapshot;
  if (shift == null || snap == null) return false;
  final summary = ShiftSummary.fromJson(snap);
  // the opening instant is part of the id: after a restore of an older database a NEW shift can reuse an id the relay
  // already saw, and must not be answered "already sent" for somebody else's report
  final id = await db.enqueueReport(
    kind: 'shift',
    title: 'Fechamento do caixa #$shiftId · ${summary.attendant}',
    body: closingText(shiftId, summary, railNames, cols: 40),
    csvName: 'caixa-$shiftId.csv',
    csv: await shiftCsv(db, shiftId),
    outboxId: 'shift-$shiftId-${shift.openedAt.millisecondsSinceEpoch ~/ 1000}',
    relayId: await relayIdentity(db),
  );
  return id > 0;
}

/// At start: every shift closed in the last [days] days gets its report queued if it has none. Returns how many were added.
Future<int> reconcileShiftReports(AppDb db, {int days = 14, DateTime? now}) async {
  final since = (now ?? DateTime.now()).subtract(Duration(days: days));
  var added = 0;
  for (final s in await db.recentShifts(500)) {
    final closed = s.closedAt;
    if (closed == null || closed.isBefore(since) || s.snapshot == null) continue;
    if (await enqueueShiftReport(db, s.id, snapshot: s.snapshot)) added++;
  }
  return added;
}

/// Fingerprint of the relay key this till uses (first 16 hex of its sha256), or null when no relay is configured or the key
/// cannot be read. Reports are tied to it: they are only ever mailed under the key that queued them.
Future<String?> relayIdentity(AppDb db) async {
  try {
    final keyRef = await db.setting('relay.key_file', '');
    if (keyRef.isEmpty) return null;
    final key = await secretText(SecretStore(), keyRef, 'relay.key_file');
    return await _fingerprint(key);
  } catch (_) {
    return null;
  }
}

Future<String> _fingerprint(String key) async =>
    (await Sha256().hash(utf8.encode(key))).bytes.take(8).map((b) => b.toRadixString(16).padLeft(2, '0')).join();

typedef MailSender = ({ReportSender send, Future<void> Function() close, String? identity});

/// Builds the sender from the relay settings; null when the till has no relay configured (reports then wait).
Future<MailSender?> openMailSender(AppDb db) async {
  final url = await db.setting('relay.url', ''), keyRef = await db.setting('relay.key_file', '');
  if (url.isEmpty || keyRef.isEmpty) return null;
  final key = await secretText(SecretStore(), keyRef, 'relay.key_file');
  final client = RelayClient.fromSettings(url, key);
  return (send: client.sendReport, close: client.close, identity: await _fingerprint(key));
}

/// Runs the outbox: once at start, every [every] while the app is open, and right after something is queued.
class MailPump {
  MailPump._(this.db);
  final AppDb db;
  static final _pumps = Expando<MailPump>();
  static MailPump of(AppDb db) => _pumps[db] ??= MailPump._(db);

  Timer? _timer;
  bool _running = false;
  FlushResult? last;

  /// Overridable for tests: how a sender is made.
  static Future<MailSender?> Function(AppDb db) opener = openMailSender;

  void start({Duration every = const Duration(minutes: 5)}) {
    _timer ??= Timer.periodic(every, (_) => kick());
    () async {
      // a close that was never queued (crash, failure) is queued now, then everything pending goes out
      try {
        await reconcileShiftReports(db);
      } catch (_) {}
      await kick();
    }();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Flushes now unless a flush is already running. Never throws: the outcome is in [last] and in the outbox rows.
  Future<FlushResult?> kick() async {
    if (_running) return last;
    _running = true;
    try {
      if ((await db.pendingReports()).isEmpty) return last = (sent: 0, pending: 0, error: null);
      final s = await opener(db);
      if (s == null) {
        return last = (
          sent: 0,
          pending: (await db.pendingReports()).length,
          error: 'relay não configurado neste aparelho',
        );
      }
      try {
        return last = await db.flushOutbox(s.send, identity: s.identity);
      } finally {
        await s.close();
      }
    } catch (e) {
      return last = (sent: 0, pending: (await db.pendingReports()).length, error: 'erro ao enviar: $e');
    } finally {
      _running = false;
    }
  }
}

/// Settings > Relatórios por e-mail: what is waiting, what the relay said, and a manual "enviar agora".
class MailSection extends StatefulWidget {
  const MailSection({super.key, required this.db});
  final AppDb db;

  @override
  State<MailSection> createState() => _MailSectionState();
}

class _MailSectionState extends State<MailSection> {
  bool _busy = false;
  FlushResult? _result;

  Future<void> _now() async {
    setState(() => _busy = true);
    final r = await MailPump.of(widget.db).kick();
    if (mounted) {
      setState(() {
        _busy = false;
        _result = r;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return StreamBuilder<List<MailOutboxData>>(
      stream: widget.db.watchOutbox(),
      builder: (context, snap) {
        final rows = snap.data ?? const <MailOutboxData>[];
        final pending = rows.where((r) => r.state == 'pending').toList();
        final dead = rows.where((r) => r.state == 'dead').toList();
        final lastSent = rows.where((r) => r.state == 'sent').firstOrNull;
        final lastError = pending.map((r) => r.lastError).whereType<String>().firstOrNull;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'O fechamento do caixa e o extrato vão para o e-mail do dono, já vinculado a este aparelho pelo suporte. '
              'O relatório passa pelo servidor da IBIRAPAY e pelo Resend (só totais e nomes de produtos, nenhum dado de cliente).',
            ),
            const SizedBox(height: 16),
            Text(
              lastSent == null
                  ? 'Nenhum relatório enviado ainda.'
                  : 'Último envio: ${'${lastSent.sentAt}'.substring(0, 16)} para ${lastSent.sentTo ?? 'o e-mail do dono'}',
              style: t.titleSmall,
            ),
            const SizedBox(height: 8),
            Text(
              pending.isEmpty ? 'Nada pendente.' : 'E-mail pendente: ${pending.length} relatório(s) na fila',
              style: t.titleSmall?.copyWith(color: pending.isEmpty ? null : Theme.of(context).colorScheme.error),
            ),
            if (pending.isNotEmpty && lastError != null) Text('Motivo: $lastError', style: t.bodySmall),
            if (_result?.error != null)
              Text(_result!.error!, style: t.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error)),
            if (dead.isNotEmpty)
              Text('${dead.length} relatório(s) recusado(s) pelo servidor (não serão reenviados).', style: t.bodySmall),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : _now,
              icon: const Icon(Icons.send_outlined),
              label: const Text('Enviar agora'),
            ),
            if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
          ],
        );
      },
    );
  }
}
