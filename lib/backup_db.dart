// Backup + CSV (plan section 15, slice F): an encrypted copy of the sales database to a folder/USB, a restore that is
// applied at the next start, and spreadsheets (CSV) of sales, payments, shifts, stock and refunds.
// The encryption is backup_crypto.dart's (Argon2id + AES-GCM) with its own AAD, so a seed backup never opens as a
// database backup nor the other way round.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';

import 'backup_crypto.dart';
import 'db.dart';

const dbBackupId = 'sales-db';

String dbBackupName(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return 'ibirapay-vendas-${t.year}${two(t.month)}${two(t.day)}-${two(t.hour)}${two(t.minute)}${two(t.second)}.ibirapaydb';
}

/// What a backup file holds, read back from the decrypted copy opened by the app itself.
typedef BackupInfo = ({int sales, int payments, int products, int userVersion, DateTime? lastSale});

/// Consistent copy of the live database (VACUUM INTO: no half-written page, WAL folded in).
Future<Uint8List> snapshotDb(AppDb db) async {
  final tmp = await Directory.systemTemp.createTemp('pdv_snap');
  try {
    final f = '${tmp.path}/snap.sqlite';
    await db.customStatement('VACUUM INTO ?', [f]);
    return await File(f).readAsBytes();
  } finally {
    await tmp.delete(recursive: true);
  }
}

/// Opens a decrypted database copy with the app's own schema (so it migrates like a real upgrade) and checks it.
Future<BackupInfo> inspectDb(Uint8List bytes) async {
  final tmp = await Directory.systemTemp.createTemp('pdv_check');
  AppDb? db;
  try {
    final f = File('${tmp.path}/check.sqlite');
    await f.writeAsBytes(bytes, flush: true);
    db = AppDb(NativeDatabase(f));
    final check = (await db.customSelect('PRAGMA integrity_check').get()).map((r) => r.data.values.first).toList();
    if (check.length != 1 || check.first != 'ok') throw BackupError('o banco do backup está corrompido: $check');
    Future<int> count(String table) async =>
        (await db!.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle()).read<int>('n');
    final v = (await db.customSelect('PRAGMA user_version').getSingle()).data.values.first as int;
    final last = (await db.customSelect('SELECT MAX(created_at) AS t FROM sales').getSingle()).read<int?>('t');
    return (
      sales: await count('sales'),
      payments: await count('payments'),
      products: await count('products'),
      userVersion: v,
      lastSale: last == null ? null : DateTime.fromMillisecondsSinceEpoch(last * 1000),
    );
  } on BackupError {
    rethrow;
  } catch (e) {
    throw BackupError('o banco do backup não abre neste aplicativo: $e');
  } finally {
    await db?.close();
    await tmp.delete(recursive: true);
  }
}

Future<Uint8List> _decryptDb(String blob, String password) async {
  final words = await decryptBackup(blob, password, shopId: dbBackupId);
  try {
    return Uint8List.fromList(base64Decode(words.join()));
  } catch (_) {
    throw BackupError('backup inválido');
  }
}

/// Encrypts a snapshot of [db] into a NEW file of [dir] (never over an existing one), then reads it back, decrypts and
/// opens it: the path is returned only when the file on disk restores a database that passes the integrity check.
Future<String> writeDbBackup(
  AppDb db,
  String password, {
  required Directory dir,
  DateTime? now,
  Argon2Params params = Argon2Params.standard,
}) async {
  final bytes = await snapshotDb(db);
  final blob = await encryptBackup([base64Encode(bytes)], password, shopId: dbBackupId, params: params);
  await dir.create(recursive: true);
  final f = File('${dir.path}/${dbBackupName(now ?? DateTime.now())}');
  await f.create(exclusive: true);
  if (!Platform.isAndroid && !Platform.isWindows) await Process.run('chmod', ['600', f.path]); // Windows: Documents is user-only by ACL
  try {
    await f.writeAsString(blob, flush: true);
    final back = await _decryptDb(await f.readAsString(), password);
    if (back.length != bytes.length) throw BackupError('o arquivo gravado devolve outro banco');
    await inspectDb(back);
  } catch (e) {
    await f.delete();
    throw BackupError('o arquivo gravado não devolve o banco ($e): use outra pasta ou tente de novo');
  }
  return f.path;
}

/// Decrypts and checks a backup without touching the live database.
Future<BackupInfo> verifyDbBackup(File file, String password) async =>
    inspectDb(await _decryptDb(await file.readAsString(), password));

/// Backups in [dir], newest first. After a reinstall Android hides files this install did not create.
Future<List<File>> listDbBackups(Directory dir) async {
  try {
    final files = await dir.list().where((e) => e is File && e.path.endsWith('.ibirapaydb')).cast<File>().toList();
    return files..sort((a, b) => b.path.compareTo(a.path));
  } on FileSystemException {
    return [];
  }
}

/// What the owner is told about a database, to judge how old a backup is.
String describeBackup(BackupInfo i) =>
    '${i.sales} vendas, ${i.payments} pagamentos, ${i.products} produtos; ${i.lastSale == null ? 'nenhuma venda' : 'última venda em ${'${i.lastSale}'.substring(0, 16)}'}';

/// Stages [file] to replace the live database [live] at the NEXT start (the open connection is never swapped under
/// the running app). The backup is decrypted and checked first; nothing is staged when that fails. The staged copy is
/// written under a temporary name and renamed into place only when complete: a crash while writing leaves nothing the
/// next start would take for a restore.
Future<BackupInfo> stageRestore(File file, String password, File live) async {
  final bytes = await _decryptDb(await file.readAsString(), password);
  final info = await inspectDb(bytes);
  final tmp = File('${live.path}.restore.tmp');
  await tmp.writeAsBytes(bytes, flush: true);
  await File('${live.path}.restore.note').writeAsString(
    'Banco restaurado de um backup (${describeBackup(info)}). '
    'Pagamentos recebidos e devoluções enviadas depois dessa data não estão aqui: confira o Pix, a cripto e as devoluções.',
    flush: true,
  );
  await tmp.rename('${live.path}.restore');
  return info;
}

enum RestoreResult { none, applied, rejected }

/// At start, before the database opens: a staged restore replaces the live database; the old one (and its WAL files)
/// is kept next to it as `.pre-restore-<time>`. The staged file is checked again first (a damaged one is set aside as
/// `.restore.rejected-<time>` and the live database stays). A swap interrupted between its two renames (no live file,
/// staged file still there) is simply finished. [notice] receives the text for the owner.
Future<RestoreResult> applyPendingRestore(File live, {DateTime? now, void Function(String)? notice}) async {
  final staged = File('${live.path}.restore');
  if (!await staged.exists()) return RestoreResult.none;
  final stamp = (now ?? DateTime.now()).millisecondsSinceEpoch;
  final noteFile = File('${live.path}.restore.note');
  try {
    await inspectDb(await staged.readAsBytes());
  } catch (e) {
    await staged.rename('${live.path}.restore.rejected-$stamp');
    if (await noteFile.exists()) await noteFile.delete();
    notice?.call('A restauração foi recusada: o arquivo agendado estava danificado. O banco atual foi mantido. ($e)');
    return RestoreResult.rejected;
  }
  for (final suffix in ['', '-wal', '-shm']) {
    final f = File('${live.path}$suffix');
    if (await f.exists()) await f.rename('${live.path}.pre-restore-$stamp$suffix');
  }
  await staged.rename(live.path);
  if (await noteFile.exists()) {
    notice?.call(await noteFile.readAsString());
    await noteFile.delete();
  }
  return RestoreResult.applied;
}

// ---------------------------------------------------------------------------------------------------- CSV

/// One CSV cell for a spreadsheet: quoted when needed, and a text that starts like a formula gets a leading
/// apostrophe (a product named "=HYPERLINK(...)" must not run in the owner's Excel).
String csvCell(Object? v) {
  var s = v == null ? '' : '$v';
  if (s.isNotEmpty && '=+-@\t\r'.contains(s[0]) && num.tryParse(s.replaceAll(',', '.')) == null) s = "'$s";
  if (s.contains(';') || s.contains('"') || s.contains('\n') || s.contains('\r')) s = '"${s.replaceAll('"', '""')}"';
  return s;
}

String csvLine(List<Object?> cells) => cells.map(csvCell).join(';');

/// 12345 -> "123,45" (no thousands separator: a spreadsheet parses it as a number).
String csvMoney(int cents) => csvDecimal(cents, 2);

/// 142 -> "0,142" with [decimals] places.
String csvDecimal(int v, int decimals) {
  final neg = v < 0;
  final s = v.abs().toString().padLeft(decimals + 1, '0');
  return '${neg ? '-' : ''}${s.substring(0, s.length - decimals)},${s.substring(s.length - decimals)}';
}

String _t(DateTime? t) => t == null ? '' : '$t'.substring(0, 19);

/// The CSV files of the shop's books, [since] (inclusive) and [until] (exclusive) filtering every dated table by its own
/// date. Returns name -> content.
/// With [committedOnly] a sale belongs to the period it was COMMITTED in (the extrato's rule), never to the one it was
/// merely opened in.
Future<Map<String, String>> buildCsv(AppDb db, {DateTime? since, DateTime? until, bool committedOnly = false}) async {
  bool ok(DateTime? t) =>
      (since == null && until == null) ||
      (t != null && (since == null || !t.isBefore(since)) && (until == null || t.isBefore(until)));
  final out = <String, String>{};
  String file(List<String> header, Iterable<List<Object?>> rows) =>
      '${[csvLine(header), for (final r in rows) csvLine(r)].join('\r\n')}\r\n';

  final sales = [
    for (final s in await db.select(db.sales).get())
      if (committedOnly ? ok(s.committedAt) : (ok(s.createdAt) || ok(s.committedAt))) s,
  ];
  final ids = {for (final s in sales) s.id};
  out['vendas.csv'] = file(
    ['venda', 'situacao', 'total', 'aberta_em', 'concluida_em', 'caixa'],
    [
      for (final s in sales) [s.id, s.status, csvMoney(s.totalCents), _t(s.createdAt), _t(s.committedAt), s.sessionId],
    ],
  );
  out['itens.csv'] = file(
    ['venda', 'produto', 'quantidade', 'preco_unitario', 'total', 'custo_unitario'],
    [
      for (final i in await db.select(db.saleItems).get())
        if (ids.contains(i.saleId))
          [
            i.saleId,
            i.name,
            csvDecimal(i.qtyMilli, 3),
            csvMoney(i.unitPriceCents),
            csvMoney(i.totalCents),
            i.unitCostCents == null ? '' : csvMoney(i.unitCostCents!),
          ],
    ],
  );
  out['pagamentos.csv'] = file(
    ['pagamento', 'venda', 'forma', 'valor', 'troco', 'situacao', 'referencia', 'criado_em', 'recebido_em', 'caixa'],
    [
      for (final p in await db.select(db.payments).get())
        if (ids.contains(p.saleId) || ok(p.settledAt))
          [
            p.id,
            p.saleId,
            p.rail,
            csvMoney(p.amountCents),
            csvMoney(p.changeCents),
            p.status,
            p.ref,
            _t(p.createdAt),
            _t(p.settledAt),
            p.sessionId,
          ],
    ],
  );
  final names = {for (final a in await db.select(db.attendants).get()) a.id: a.name};
  out['caixas.csv'] = file(
    ['caixa', 'atendente', 'aberto_em', 'fechado_em', 'fundo', 'esperado', 'contado', 'diferenca', 'motivo'],
    [
      for (final c in await db.select(db.cashSessions).get())
        if (ok(c.openedAt))
          [
            c.id,
            names[c.attendantId],
            _t(c.openedAt),
            _t(c.closedAt),
            csvMoney(c.floatCents),
            c.expectedCashCents == null ? '' : csvMoney(c.expectedCashCents!),
            c.countedCashCents == null ? '' : csvMoney(c.countedCashCents!),
            c.expectedCashCents == null ? '' : csvMoney(c.countedCashCents! - c.expectedCashCents!),
            c.diffReason,
          ],
    ],
  );
  out['movimentos_caixa.csv'] = file(
    ['movimento', 'caixa', 'tipo', 'valor', 'motivo', 'em'],
    [
      for (final m in await db.select(db.cashMoves).get())
        if (ok(m.at)) [m.id, m.sessionId, m.kind, csvMoney(m.amountCents), m.reason, _t(m.at)],
    ],
  );
  final prods = {for (final p in await db.select(db.products).get()) p.id: p};
  out['estoque.csv'] = file(
    ['movimento', 'produto_codigo', 'produto', 'quantidade', 'tipo', 'referencia', 'observacao', 'em', 'caixa'],
    [
      for (final m in await db.select(db.stockMoves).get())
        if (ok(m.at))
          [
            m.id,
            prods[m.productId]?.code,
            prods[m.productId]?.name,
            csvDecimal(m.qtyMilli, 3),
            m.kind,
            m.ref,
            m.note,
            _t(m.at),
            m.sessionId,
          ],
    ],
  );
  out['estornos.csv'] = file(
    ['estorno', 'venda', 'em', 'motivo', 'total', 'caixa'],
    [
      for (final r in await db.select(db.refunds).get())
        if (ok(r.at)) [r.id, r.saleId, _t(r.at), r.reason, csvMoney(r.totalCents), r.sessionId],
    ],
  );
  return out;
}

/// Writes the CSV files into a new folder of [dir] (UTF-8 with BOM: Excel reads the accents). Returns the folder.
Future<Directory> writeCsv(AppDb db, Directory dir, {DateTime? since, DateTime? now}) async {
  final t = now ?? DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  final out = Directory(
    '${dir.path}/planilhas-${t.year}${two(t.month)}${two(t.day)}-${two(t.hour)}${two(t.minute)}${two(t.second)}',
  );
  await out.create(recursive: true);
  for (final e in (await buildCsv(db, since: since)).entries) {
    await File('${out.path}/${e.key}').writeAsBytes([0xEF, 0xBB, 0xBF, ...utf8.encode(e.value)], flush: true);
  }
  return out;
}
