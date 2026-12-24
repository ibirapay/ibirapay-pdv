import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/backup_crypto.dart';
import 'package:ibirapay_pdv/seed_backup.dart';
import 'package:ibirapay_pdv/wallet_seed.dart';

const fastParams = Argon2Params(memory: 1024, iterations: 1);
const pass = 'senha-segura-123';

void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('pdv_seed'));
  tearDown(() => tmp.deleteSync(recursive: true));

  test('check positions: distinct, in range, ascending, even from a random that repeats itself', () {
    for (var seed = 0; seed < 200; seed++) {
      final p = checkPositions(12, random: Random(seed));
      expect(p.length, 3);
      expect(p.toSet().length, 3);
      expect(p.every((i) => i >= 0 && i < 12), isTrue);
      expect(p, [...p]..sort());
    }
  });

  test('retyped words: all three must match, case and spaces ignored', () {
    final seed = newMnemonic();
    final pos = [0, 5, 11];
    final right = [for (final i in pos) seed[i]];
    expect(checkWords(seed, pos, [' ${right[0].toUpperCase()} ', right[1], right[2]]), isTrue);
    expect(checkWords(seed, pos, [right[0], right[1], 'zoo' == right[2] ? 'abandon' : 'zoo']), isFalse);
    expect(checkWords(seed, pos, [right[0], right[1]]), isFalse, reason: 'two of three is not a check');
  });

  test('file name: date and time to the second, never a path', () {
    expect(backupFileName(DateTime(2026, 10, 26, 9, 5, 7)), 'ibirapay-spark-20261026-090507.ibirapay');
  });

  test('a generated seed round-trips through the file it wrote', () async {
    final words = newMnemonic();
    expect(validMnemonic(words), isTrue);
    final path = await writeSparkBackup(words, pass, dir: Directory('${tmp.path}/IBIRAPAY'), params: fastParams);
    expect(path, endsWith('.ibirapay'));
    expect(await readSparkBackup(await File(path).readAsString(), pass), words);
    expect((await File(path).stat()).modeString(), 'rw-------');
    expect(await listSparkBackups(Directory('${tmp.path}/IBIRAPAY')), hasLength(1));
  });

  test('a file that does not restore the words is deleted and the seed refused', () async {
    final words = newMnemonic();
    await expectLater(
      writeSparkBackup(
        words,
        pass,
        dir: tmp,
        params: fastParams,
        write: (f, blob) => f.writeAsString(blob.replaceFirst('"ct":"', '"ct":"AAAA')),
      ),
      throwsA(isA<BackupError>().having((e) => e.message, 'message', contains('não devolve a seed'))),
    );
    expect(tmp.listSync(), isEmpty);
  });

  test('never over an existing backup', () async {
    final at = DateTime(2026, 10, 26, 9, 5, 7);
    final first = await writeSparkBackup(newMnemonic(), pass, dir: tmp, now: at, params: fastParams);
    final before = await File(first).readAsString();
    await expectLater(
      writeSparkBackup(newMnemonic(), pass, dir: tmp, now: at, params: fastParams),
      throwsA(isA<FileSystemException>()),
    );
    expect(await File(first).readAsString(), before);
  });

  test('wrong passphrase, and a stablecoin backup, do not open as a Spark seed', () async {
    final words = newMnemonic();
    final path = await writeSparkBackup(words, pass, dir: tmp, params: fastParams);
    final matcher = throwsA(
      isA<BackupError>().having((e) => e.message, 'message', 'senha errada ou backup corrompido'),
    );
    await expectLater(readSparkBackup(await File(path).readAsString(), 'outra-senha-123'), matcher);
    final stable = await encryptBackup(words, pass, shopId: 'loja-42', params: fastParams);
    await expectLater(readSparkBackup(stable, pass), matcher);
  });

  test('a missing backup dir lists nothing', () async {
    expect(await listSparkBackups(Directory('${tmp.path}/nada')), isEmpty);
  });

  group('the two kinds of backup never open as each other', () {
    final words = newMnemonic();

    test('a one-wallet file opens as a wallet, is named for it, and the Spark-only restore refuses it', () async {
      final path = await writeSparkBackup(words, pass, dir: tmp, params: fastParams, id: walletBackupId);
      expect(File(path).uri.pathSegments.last, startsWith('ibirapay-wallet-'));
      final json = await File(path).readAsString();
      expect(await openBackupAs(json, pass, expected: walletBackupId), words);
      await expectLater(
        openBackupAs(json, pass, expected: sparkBackupId),
        throwsA(isA<BackupError>().having((e) => e.message, 'message', contains('carteira de 12 palavras'))),
      );
    });

    test(
      'an old Spark-only file opens as Spark and the one-wallet restore refuses it, naming where to restore it',
      () async {
        final path = await writeSparkBackup(words, pass, dir: tmp, params: fastParams);
        final json = await File(path).readAsString();
        expect(await openBackupAs(json, pass, expected: sparkBackupId), words);
        await expectLater(
          openBackupAs(json, pass, expected: walletBackupId),
          throwsA(isA<BackupError>().having((e) => e.message, 'message', contains('Lightning > Spark'))),
        );
      },
    );

    test('a wrong passphrase is a wrong passphrase, whichever kind is expected', () async {
      final path = await writeSparkBackup(words, pass, dir: tmp, params: fastParams, id: walletBackupId);
      await expectLater(
        openBackupAs(await File(path).readAsString(), 'outra-senha-123', expected: walletBackupId),
        throwsA(isA<BackupError>().having((e) => e.message, 'message', contains('senha errada'))),
      );
    });
  });
}
