import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';

/// The team is editable at the counter (owner 11-13): a person who left is removed, and the cash history of the
/// shifts they worked reads exactly as before.
void main() {
  late AppDb db;
  late Directory tmp;
  late File file;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('pdv-attendants');
    file = File('${tmp.path}/pdv.sqlite');
    db = AppDb(NativeDatabase(file));
  });
  tearDown(() async {
    try {
      await db.close();
    } finally {
      await tmp.delete(recursive: true);
    }
  });

  test('removing an attendant: not while in a shift, and closed shifts keep the name', () async {
    final ana = await db.addAttendant('Ana');
    final shift = await db.openShift(ana, 500);
    await expectLater(db.deleteAttendant(ana), throwsStateError); // their money is in the drawer now

    await db.closeShift(shift, countedCents: 500);
    await db.deleteAttendant(ana);
    expect(await db.activeAttendants(), isEmpty);
    // the report of the shift they worked still reads "Ana": the name is the one frozen when it closed
    expect((await db.shiftSummary(shift)).attendant, 'Ana');
  });

  test('the v16 upgrade keeps every shift and drops the FK that held the team in place', () async {
    final bia = await db.addAttendant('Bia');
    final shift = await db.openShift(bia, 500);
    await db.closeShift(shift, countedCents: 500); // the real row, with the real frozen snapshot

    // put the same file back into the v16 shape: cash_sessions WITH the FK to attendants, user_version 16
    await db.customStatement('DROP INDEX cash_one_open_shift');
    await db.customStatement('CREATE TABLE cash_sessions_v16 (id INTEGER PRIMARY KEY AUTOINCREMENT, attendant_id '
      'INTEGER NOT NULL REFERENCES attendants (id), opened_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, closed_at '
      'TEXT, float_cents INTEGER NOT NULL, expected_cash_cents INTEGER, counted_cash_cents INTEGER, diff_reason '
      'TEXT, snapshot TEXT)');
    await db.customStatement(
      'INSERT INTO cash_sessions_v16 (id, attendant_id, opened_at, closed_at, float_cents, expected_cash_cents, '
      'counted_cash_cents, diff_reason, snapshot) SELECT id, attendant_id, opened_at, closed_at, float_cents, '
      'expected_cash_cents, counted_cash_cents, diff_reason, snapshot FROM cash_sessions',
    );
    await db.customStatement('DROP TABLE cash_sessions');
    await db.customStatement('ALTER TABLE cash_sessions_v16 RENAME TO cash_sessions');
    await db.customStatement('PRAGMA user_version = 16');
    await db.close();

    db = AppDb(NativeDatabase(file)); // opening it again runs the 16 -> 17 migration
    final kept = (await db.select(db.cashSessions).get()).single;
    expect(kept.id, shift);
    expect(kept.snapshot, isNotNull); // the copy carried the history over
    await db.deleteAttendant(bia); // the FK is gone: the removal no longer needs the team row
    expect((await db.shiftSummary(shift)).attendant, 'Bia');
  });
}
