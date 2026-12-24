import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/backup_page.dart';
import 'package:ibirapay_pdv/backup_crypto.dart';
import 'package:ibirapay_pdv/backup_db.dart';
import 'package:ibirapay_pdv/db.dart';

import 'shift_helper.dart';

void main() {
  late AppDb db;
  late Directory tmp;
  const fast = Argon2Params(memory: 8, iterations: 1);
  const pw = 'uma senha bem longa 123';

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('pdv_backup_test');
    db = AppDb(NativeDatabase.memory());
    await openTestShift(db, floatCents: 1000);
  });
  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  Future<int> sell(String name, int price, {String rail = 'cash'}) async {
    final p = await db.saveProduct(
      ProductsCompanion.insert(
        code: 'c${name.hashCode}',
        name: name,
        priceCents: price,
        stockMilli: const Value(9000),
        costCents: const Value(100),
      ),
    );
    final id = await db.openSale([CartLine(product: p, qtyMilli: 1000, totalCents: price)]);
    await db.addPayment(PaymentsCompanion.insert(saleId: id, rail: rail, amountCents: price));
    await db.commitSale(id);
    return id;
  }

  group('encrypted backup', () {
    test('writes a file that restores the database; the file is not readable without the password', () async {
      await sell('Pão de queijo SEGREDO', 550);
      final path = await writeDbBackup(db, pw, dir: tmp, params: fast, now: DateTime(2026, 10, 27, 9, 5, 7));
      expect(path, endsWith('ibirapay-vendas-20261027-090507.ibirapaydb'));
      final text = File(path).readAsStringSync();
      expect(text.contains('SEGREDO') || text.contains('Pão'), isFalse);
      expect(base64Decode(jsonDecode(text)['ct'] as String).length, greaterThan(1000));
      final info = await verifyDbBackup(File(path), pw);
      expect((info.sales, info.payments, info.products), (1, 1, 1));
      expect(info.userVersion, db.schemaVersion);
      await expectLater(verifyDbBackup(File(path), 'outra senha qualquer 1'), throwsA(isA<BackupError>()));
    });

    test('never overwrites an existing backup', () async {
      final t = DateTime(2026, 10, 27, 9, 5, 7);
      await writeDbBackup(db, pw, dir: tmp, params: fast, now: t);
      await expectLater(writeDbBackup(db, pw, dir: tmp, params: fast, now: t), throwsA(isA<FileSystemException>()));
    });

    test('a weak password is refused before anything is written', () async {
      await expectLater(writeDbBackup(db, 'curta', dir: tmp, params: fast), throwsA(isA<BackupError>()));
      expect(await listDbBackups(tmp), isEmpty);
    });

    test('a seed backup (another AAD) does not open as a database backup', () async {
      final blob = await encryptBackup([base64Encode(Uint8List(100))], pw, shopId: 'spark', params: fast);
      final f = File('${tmp.path}/x.ibirapaydb')..writeAsStringSync(blob);
      await expectLater(verifyDbBackup(f, pw), throwsA(isA<BackupError>()));
    });

    test('a real database backup encrypted as a seed backup does not open', () async {
      await sell('X', 100);
      final blob = await encryptBackup([base64Encode(await snapshotDb(db))], pw, shopId: 'spark', params: fast);
      final f = File('${tmp.path}/x.ibirapaydb')..writeAsStringSync(blob);
      await expectLater(verifyDbBackup(f, pw), throwsA(isA<BackupError>()));
    });

    test('a database with damaged pages is rejected', () async {
      for (var i = 0; i < 40; i++) {
        await sell('Produto numero $i', 100 + i);
      }
      final bytes = await snapshotDb(db);
      for (var i = 3 * 4096; i < bytes.length && i < 6 * 4096; i++) {
        bytes[i] = 0xFF;
      }
      final blob = await encryptBackup([base64Encode(bytes)], pw, shopId: dbBackupId, params: fast);
      final f = File('${tmp.path}/damaged.ibirapaydb')..writeAsStringSync(blob);
      await expectLater(verifyDbBackup(f, pw), throwsA(isA<BackupError>()));
    });

    test('bytes that are not a database are rejected on inspection', () async {
      final blob = await encryptBackup([base64Encode(List.filled(5000, 7))], pw, shopId: dbBackupId, params: fast);
      final f = File('${tmp.path}/junk.ibirapaydb')..writeAsStringSync(blob);
      await expectLater(verifyDbBackup(f, pw), throwsA(isA<BackupError>()));
    });

    test('listing is newest first and only .ibirapaydb', () async {
      for (final s in [1, 2, 3]) {
        await writeDbBackup(db, pw, dir: tmp, params: fast, now: DateTime(2026, 10, 27, 9, 5, s));
      }
      File('${tmp.path}/notes.txt').writeAsStringSync('x');
      expect(
        [for (final f in await listDbBackups(tmp)) f.uri.pathSegments.last.split('-').last.substring(0, 6)],
        ['090503', '090502', '090501'],
      );
    });
  });

  group('restore', () {
    test('a staged restore replaces the live file at the next start and keeps the old one', () async {
      await sell('Antigo', 100);
      final backup = await writeDbBackup(db, pw, dir: tmp, params: fast);
      final live = File('${tmp.path}/pdv.sqlite')..writeAsStringSync('live database v2');
      File('${live.path}-wal').writeAsStringSync('wal');
      expect(await applyPendingRestore(live), RestoreResult.none); // nothing staged: nothing happens
      expect(live.readAsStringSync(), 'live database v2');

      final info = await stageRestore(File(backup), pw, live);
      expect(info.sales, 1);
      expect(live.readAsStringSync(), 'live database v2'); // not swapped under a running app
      expect(await applyPendingRestore(live, now: DateTime.fromMillisecondsSinceEpoch(12345)), RestoreResult.applied);
      expect(File('${live.path}.pre-restore-12345').readAsStringSync(), 'live database v2');
      expect(File('${live.path}.pre-restore-12345-wal').readAsStringSync(), 'wal');
      expect(File('${live.path}-wal').existsSync(), isFalse);
      expect(File('${live.path}.restore').existsSync(), isFalse);
      final restored = AppDb(NativeDatabase(live));
      expect((await restored.select(restored.sales).get()).length, 1);
      await restored.close();
      expect(await applyPendingRestore(live), RestoreResult.none); // applied once
    });

    test('a restore interrupted while staging leaves nothing the next start would apply', () async {
      final backup = await writeDbBackup(db, pw, dir: tmp, params: fast);
      final live = File('${tmp.path}/pdv.sqlite')..writeAsStringSync('live');
      // the crash happened while the temporary copy was being written: only the .tmp exists
      File('${live.path}.restore.tmp').writeAsBytesSync([1, 2, 3]);
      expect(await applyPendingRestore(live), RestoreResult.none);
      expect(live.readAsStringSync(), 'live');
      await stageRestore(File(backup), pw, live); // a clean staging replaces the leftover temp
      expect(File('${live.path}.restore.tmp').existsSync(), isFalse);
      expect(File('${live.path}.restore').existsSync(), isTrue);
    });

    test('a damaged staged file is set aside and the live database stays', () async {
      final live = File('${tmp.path}/pdv.sqlite')..writeAsStringSync('live');
      File('${live.path}.restore').writeAsBytesSync(List.filled(3000, 9)); // truncated / not a database
      final notices = <String>[];
      expect(
        await applyPendingRestore(live, now: DateTime.fromMillisecondsSinceEpoch(7), notice: notices.add),
        RestoreResult.rejected,
      );
      expect(live.readAsStringSync(), 'live');
      expect(File('${live.path}.restore').existsSync(), isFalse);
      expect(File('${live.path}.restore.rejected-7').existsSync(), isTrue);
      expect(notices.single, contains('recusada'));
      expect(await applyPendingRestore(live), RestoreResult.none);
    });

    test('a swap interrupted between its two renames is finished at the next start, and the owner is told', () async {
      await sell('Antigo', 100);
      final backup = await writeDbBackup(db, pw, dir: tmp, params: fast);
      final live = File('${tmp.path}/pdv.sqlite')..writeAsStringSync('live');
      await stageRestore(File(backup), pw, live);
      live.renameSync('${live.path}.pre-restore-1'); // the first rename happened, the second did not
      final notices = <String>[];
      expect(await applyPendingRestore(live, notice: notices.add), RestoreResult.applied);
      expect(live.existsSync(), isTrue);
      expect(notices.single, allOf(contains('última venda em'), contains('depois dessa data')));
      expect(File('${live.path}.restore.note').existsSync(), isFalse);
    });

    test('a wrong password stages nothing', () async {
      final backup = await writeDbBackup(db, pw, dir: tmp, params: fast);
      final live = File('${tmp.path}/pdv.sqlite')..writeAsStringSync('live');
      await expectLater(stageRestore(File(backup), 'senha errada de novo 1', live), throwsA(isA<BackupError>()));
      expect(File('${live.path}.restore').existsSync(), isFalse);
    });
  });

  group('CSV', () {
    test('cells: quoting, and formula-looking text is neutralised but numbers are not', () {
      expect(csvCell('a;b'), '"a;b"');
      expect(csvCell('diz "oi"'), '"diz ""oi"""');
      expect(csvCell('linha\nnova'), '"linha\nnova"');
      expect(csvCell('=HYPERLINK("x")'), '"\'=HYPERLINK(""x"")"');
      expect(csvCell('+55 11'), "'+55 11");
      expect(csvCell('@cmd'), "'@cmd");
      expect(csvCell('-5,00'), '-5,00');
      expect(csvCell(null), '');
      expect(csvCell(42), '42');
      expect(csvMoney(12345), '123,45');
      expect(csvMoney(-5), '-0,05');
      expect(csvMoney(100000), '1000,00'); // no thousands separator
      expect(csvDecimal(142, 3), '0,142');
    });

    test('every file has its header and the books add up', () async {
      final id = await sell('Café; "forte"', 500);
      await sell('=SOMA(A1)', 250, rail: 'pix');
      final files = await buildCsv(db);
      expect(
        files.keys,
        containsAll([
          'vendas.csv',
          'itens.csv',
          'pagamentos.csv',
          'caixas.csv',
          'movimentos_caixa.csv',
          'estoque.csv',
          'estornos.csv',
        ]),
      );
      final vendas = files['vendas.csv']!.trim().split('\r\n');
      expect(vendas.first, 'venda;situacao;total;aberta_em;concluida_em;caixa');
      expect(vendas.length, 3);
      expect(vendas[1].startsWith('$id;committed;5,00;'), isTrue);
      expect(files['itens.csv'], contains('"Café; ""forte"""'));
      expect(files['itens.csv'], contains("'=SOMA(A1)"));
      expect(files['pagamentos.csv']!.trim().split('\r\n').length, 3);
      expect(files['estoque.csv'], contains('estoque inicial'));
      expect(files['caixas.csv'], contains('Teste;'));
      expect(files['caixas.csv']!.trim().split('\r\n').length, 2); // header + the open shift
    });

    test('since keeps only the recent rows', () async {
      final old = await sell('Velha', 100);
      final y = DateTime.now().subtract(const Duration(days: 40)).millisecondsSinceEpoch ~/ 1000;
      await db.customStatement('UPDATE sales SET created_at = ?, committed_at = ? WHERE id = ?', [y, y, old]);
      await db.customStatement('UPDATE payments SET settled_at = ?, created_at = ? WHERE sale_id = ?', [y, y, old]);
      await sell('Nova', 200);
      final recent = await buildCsv(db, since: DateTime.now().subtract(const Duration(days: 30)));
      expect(recent['vendas.csv']!.trim().split('\r\n').length, 2);
      expect(recent['itens.csv'], isNot(contains('Velha')));
      expect(recent['itens.csv'], contains('Nova'));
      expect((await buildCsv(db))['vendas.csv']!.trim().split('\r\n').length, 3);
    });

    test('until is exclusive: a period never carries the next one', () async {
      final old = await sell('Ontem', 100);
      final y = DateTime.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch ~/ 1000;
      await db.customStatement('UPDATE sales SET created_at = ?, committed_at = ? WHERE id = ?', [y, y, old]);
      await db.customStatement('UPDATE payments SET settled_at = ?, created_at = ? WHERE sale_id = ?', [y, y, old]);
      await sell('Hoje', 200);
      final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
      final yesterday = await buildCsv(db, since: today.subtract(const Duration(days: 1)), until: today);
      expect(yesterday['itens.csv'], contains('Ontem'));
      expect(yesterday['itens.csv'], isNot(contains('Hoje')));
      expect(yesterday['vendas.csv']!.trim().split('\r\n').length, 2);
    });

    test('committedOnly: a sale opened yesterday and committed today is today\'s, never both days\'', () async {
      final id = await sell('Virou o dia', 100);
      final y = DateTime.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch ~/ 1000;
      await db.customStatement('UPDATE sales SET created_at = ? WHERE id = ?', [y, id]);
      final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
      final yesterday = today.subtract(const Duration(days: 1));
      final both = await buildCsv(db, since: yesterday, until: today);
      expect(
        both['vendas.csv'],
        contains('Virou'.isEmpty ? '' : '$id;'),
      ); // the loose rule counts it on its creation day
      final strict = await buildCsv(db, since: yesterday, until: today, committedOnly: true);
      expect(strict['vendas.csv']!.trim().split('\r\n').length, 1); // header only
      final mine = await buildCsv(db, since: today, committedOnly: true);
      expect(mine['vendas.csv']!.trim().split('\r\n').length, 2);
    });

    test('writeCsv puts a BOM on every file so Excel reads the accents', () async {
      await sell('Pão', 100);
      final dir = await writeCsv(db, tmp, now: DateTime(2026, 10, 27, 9, 5, 7));
      expect(dir.path, endsWith('planilhas-20261027-090507'));
      final first = File('${dir.path}/itens.csv').readAsBytesSync().take(3).toList();
      expect(first, [0xEF, 0xBB, 0xBF]);
      expect(File('${dir.path}/itens.csv').readAsStringSync(), contains('Pão'));
      expect(dir.listSync().length, 7);
    });
  });

  testWidgets('Backup e planilhas fits the M3 and refuses a weak or unconfirmed password with a message', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.25;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: BackupSection(db: db),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.enterText(find.widgetWithText(TextField, 'Senha do backup'), 'curta');
    await tester.enterText(find.widgetWithText(TextField, 'Repita a senha (só para criar)'), 'curta');
    await tester.ensureVisible(find.text('Fazer backup agora'));
    await tester.tap(find.text('Fazer backup agora'));
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.textContaining('pelo menos 12 caracteres'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
