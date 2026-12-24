// Retiring this till from the store panel (graceful): the panel asks, the till stops starting anything new, settles what it has,
// writes ONE last event (the barrier) and only then says it is ready. See the relay's `retire_installation` / `ack_command`.
//   * `draining`: no new sale, shift or refund starts ([Draining]); what is already open can be finished (pay, commit, close the
//     shift, send a refund, decide an offer) and the reconcilers keep running, so late money is still recorded BEFORE the barrier;
//   * READY = no blockers. Then the barrier goes out as the last row of the outbox, and the answer names it.
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import 'db.dart';

/// An expired payment can still settle for this long (the reconcilers look back that far), so it blocks the retirement until then.
const lateWindow = Duration(hours: 24);

/// What the banner shows: null when this till is not being retired, otherwise what is still open (empty = ready).
final drainView = ValueNotifier<Map<String, int>?>(null);

extension DrainLedger on AppDb {
  Future<bool> isDraining() async => await setting('identity.state', '') == 'draining';

  /// Called inside the transaction of every write that starts something new.
  Future<void> guardNotDraining() async {
    if (await isDraining()) throw const Draining();
  }

  Future<int> _count(String sql, [List<Variable> variables = const []]) async =>
      (await customSelect('SELECT count(*) AS n FROM $sql', variables: variables).getSingle()).read<int>('n');

  /// What still has to be settled before the barrier, as counts (zero entries left out). Empty = ready.
  Future<Map<String, int>> drainBlockers({DateTime? now}) async {
    final since = Variable.withDateTime((now ?? DateTime.now()).subtract(lateWindow));
    final counts = {
      // a sale with money or a payment waiting: it must be finished
      'sales': await _count(
        "sales s WHERE s.status = 'open' AND EXISTS (SELECT 1 FROM payments p WHERE p.sale_id = s.id AND p.status IN ('settled', 'pending'))",
      ),
      'payments': await _count("payments WHERE status = 'pending' AND created_at >= ?", [since]),
      // an expired payment can still be paid: it blocks while the reconcilers still look at it
      'expired': await _count("payments WHERE status = 'expired' AND rail <> 'cash' AND created_at >= ?", [since]),
      'refunds': await _count("refund_lines WHERE status = 'owed'"),
      'offers': await _count("sol_offers WHERE state = 'offered'"),
      'shift': await _count('cash_sessions WHERE closed_at IS NULL'),
      'mail': await _count("mail_outbox WHERE state = 'pending'"),
    };
    return {
      for (final e in counts.entries)
        if (e.value > 0) e.key: e.value,
    };
  }

  /// The panel asked to retire this till. One transaction: the state, the epoch and the cleanup of what nobody will finish.
  Future<void> beginDrain({required String command, required int epoch}) => transaction(() async {
    await setSetting('identity.state', 'draining');
    await setSetting('control.epoch', '$epoch');
    await setSetting('drain.command', command);
    await deleteSetting('drain.barrier');
    // a cart with nothing paid and nothing waiting is abandoned; its events go out before the barrier
    await customUpdate(
      "UPDATE sales SET status = 'canceled' WHERE status = 'open' "
      "AND NOT EXISTS (SELECT 1 FROM payments p WHERE p.sale_id = sales.id AND p.status IN ('settled', 'pending'))",
      updates: {sales},
    );
    // a payment waiting for longer than any rail keeps it open is an abandoned row, not money on its way
    await customUpdate(
      "UPDATE payments SET status = 'expired' WHERE status = 'pending' AND created_at < ?",
      variables: [Variable.withDateTime(DateTime.now().subtract(lateWindow))],
      updates: {payments},
    );
  });

  /// The panel took the retirement back.
  Future<void> endDrain({required int epoch}) => transaction(() async {
    await setSetting('identity.state', 'bound');
    await setSetting('control.epoch', '$epoch');
    await deleteSetting('drain.command');
    await deleteSetting('drain.barrier');
    await deleteSetting('drain.blockers');
  });

  /// The highest outbox id ever used (rows are deleted once acknowledged, so the count of rows says nothing).
  Future<int> outboxHighWater() async {
    final r = await customSelect(
      "SELECT COALESCE((SELECT seq FROM sqlite_sequence WHERE name = 'event_outbox'), 0) AS n",
    ).getSingle();
    return r.read<int>('n');
  }

  /// Appends the barrier as the newest outbox row and remembers it. Returns its outbox id.
  Future<int> enqueueBarrier({required String command, required int epoch}) => transaction(() async {
    final id = await into(eventOutbox).insert(
      EventOutboxCompanion.insert(
        kind: 'barrier',
        payload: jsonEncode({'command': command, 'epoch': epoch}),
        occurredAt: DateTime.now(),
      ),
    );
    await setSetting('drain.barrier', '$id');
    return id;
  });

  /// Keeps [drainView] and the heartbeat's blockers in step with the database.
  Future<Map<String, int>?> refreshDrainView() async {
    if (!await isDraining()) {
      drainView.value = null;
      return null;
    }
    final blockers = await drainBlockers();
    await setSetting('drain.blockers', jsonEncode(blockers));
    drainView.value = blockers;
    return blockers;
  }
}
