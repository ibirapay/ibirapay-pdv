// The dashboard's change feed. SQLite triggers copy every inserted or updated row of the tables below into
// `event_outbox` as JSON, so NO write path (sale, refund, stock move, import, migration) can forget to report itself.
// They are made from the live columns at every open: a column added by a later schema version travels without edits here.
// Off until `sync.on` = '1' (the sync pump turns it on once a relay answers), so a till without a relay queues nothing.
import 'package:drift/drift.dart';

/// The tables whose rows travel, with the columns that stay home. Never here: settings, secrets, the mail and event
/// outboxes, the stablecoin/Solana tables. ponytail: deletes are not reported (the app never deletes these rows).
const syncKinds = <String, Set<String>>{
  'products': {},
  'sales': {},
  'sale_items': {},
  'payments': {},
  'refunds': {},
  'refund_lines': {},
  'cash_sessions': {'snapshot'}, // the frozen closing report: big, and derivable from the rows
  'cash_moves': {},
  'stock_moves': {},
  'stock_lots': {},
  'product_packs': {},
  'attendants': {},
};

/// Longest text a column sends. The relay refuses an event over 16384 bytes and the JSON escapes a control character into
/// 6 bytes, so the widest table (6 text columns) stays near 11 KB at 300 characters: a long reason typed by a cashier can
/// shorten the text of its event, never make the event (a withdrawal, a cash difference) unsendable. Numbers never are cut.
const syncTextChars = 300;

/// `json_object('id', NEW."id", ...)` over the table's current columns, or null when the table does not exist (a
/// database caught mid-migration: it gets its triggers at the next open).
Future<String?> _jsonOf(GeneratedDatabase db, String table, String row) async {
  final cols = [
    for (final r in await db.customSelect('PRAGMA table_info($table)').get())
      if (!syncKinds[table]!.contains(r.read<String>('name')))
        (r.read<String>('name'), r.read<String>('type').toUpperCase() == 'TEXT'),
  ];
  if (cols.isEmpty) return null;
  String value((String, bool) c) => c.$2 ? 'substr($row."${c.$1}", 1, $syncTextChars)' : '$row."${c.$1}"';
  return 'json_object(${cols.map((c) => "'${c.$1}', ${value(c)}").join(', ')})';
}

const _now = "CAST(strftime('%s', 'now') AS INTEGER)";

Future<void> installSyncTriggers(GeneratedDatabase db) async {
  // a trigger reads `settings` and writes `event_outbox`: with either missing (a database caught mid-migration) it would
  // break every write to the table it sits on
  final have = await db
      .customSelect("SELECT name FROM sqlite_master WHERE type = 'table' AND name IN ('settings', 'event_outbox')")
      .get();
  if (have.length < 2) return;
  for (final kind in syncKinds.keys) {
    final json = await _jsonOf(db, kind, 'NEW');
    if (json == null) continue;
    for (final op in ['insert', 'update']) {
      final name = 'ev_${kind}_$op';
      await db.customStatement('DROP TRIGGER IF EXISTS $name');
      await db.customStatement(
        "CREATE TRIGGER $name AFTER ${op.toUpperCase()} ON $kind "
        "WHEN (SELECT value FROM settings WHERE key = 'sync.on') = '1' "
        "BEGIN INSERT INTO event_outbox (kind, payload, occurred_at) VALUES ('$kind', $json, $_now); END",
      );
    }
  }
}

/// One event per existing row, for a till that starts reporting with history already in it.
Future<void> backfillSync(GeneratedDatabase db) async {
  for (final kind in syncKinds.keys) {
    final json = await _jsonOf(db, kind, 't');
    if (json == null) continue;
    await db.customStatement(
      "INSERT INTO event_outbox (kind, payload, occurred_at) SELECT '$kind', $json, $_now FROM $kind t ORDER BY t.id",
    );
  }
}
