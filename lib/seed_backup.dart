// The Spark seed the till generates: the shop writes the 12 words on paper and keeps a passphrase-encrypted file in
// the device's shared Documents/IBIRAPAY (it outlives an uninstall, unlike the Keystore and the app's own dirs).
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'backup_crypto.dart';

/// The backup's AAD, so one kind can never open as the other. 'spark': the words of a Spark-only wallet (a till set up before
/// the one-wallet change). 'wallet': the words of the one wallet, from which the Spark key and the USDT/USDC addresses
/// derive. The same words mean DIFFERENT Spark wallets in the two, so a restore must know which kind it opens.
const sparkBackupId = 'spark';
const walletBackupId = 'wallet';
const _channel = MethodChannel('ibirapay/seed_backup');

/// [count] distinct word positions (0-based, ascending) for the shop to retype from its paper.
List<int> checkPositions(int words, {int count = 3, Random? random}) {
  final r = random ?? Random.secure();
  final picked = <int>{};
  while (picked.length < count) {
    picked.add(r.nextInt(words));
  }
  return picked.toList()..sort();
}

/// The retyped words match the seed at [positions], every one of them.
bool checkWords(List<String> seed, List<int> positions, List<String> typed) {
  if (typed.length != positions.length) return false;
  for (var i = 0; i < positions.length; i++) {
    if (typed[i].trim().toLowerCase() != seed[positions[i]]) return false;
  }
  return true;
}

String backupFileName(DateTime t, {String id = sparkBackupId}) {
  String two(int n) => n.toString().padLeft(2, '0');
  return 'ibirapay-$id-${t.year}${two(t.month)}${two(t.day)}-${two(t.hour)}${two(t.minute)}${two(t.second)}.ibirapay';
}

/// Documents/IBIRAPAY: Android's shared Documents (Android 11+ lets an app create files there without a permission),
/// ~/Documents on Linux, the user's Documents folder on Windows (HOME does not exist there).
// ponytail: Android 10 and older would need WRITE_EXTERNAL_STORAGE; the write fails there and the seed is not used
Future<Directory> backupDir() async {
  final docs = Platform.isAndroid
      ? await _channel.invokeMethod<String>('documentsDir')
      : Platform.isWindows
          ? (await getApplicationDocumentsDirectory()).path
          : '${Platform.environment['HOME']}/Documents';
  return Directory('$docs/IBIRAPAY');
}

/// Encrypts [words], writes a new file in [dir] (never over an existing one), then reads it back and decrypts it: the
/// path comes back only when the file on disk restores the words. A file that does not is deleted.
Future<String> writeSparkBackup(
  List<String> words,
  String passphrase, {
  required Directory dir,
  DateTime? now,
  Argon2Params params = Argon2Params.standard,
  String id = sparkBackupId,
  Future<void> Function(File, String)? write, // tests: a disk that stores something else
}) async {
  final blob = await encryptBackup(words, passphrase, shopId: id, params: params);
  await dir.create(recursive: true);
  final f = File('${dir.path}/${backupFileName(now ?? DateTime.now(), id: id)}');
  await f.create(exclusive: true);
  if (!Platform.isAndroid && !Platform.isWindows) await Process.run('chmod', ['600', f.path]); // Windows: Documents is user-only by ACL
  await (write ?? (f, s) => f.writeAsString(s, flush: true))(f, blob);
  try {
    final back = await decryptBackup(await f.readAsString(), passphrase, shopId: id);
    if (back.join(' ') != words.join(' ')) throw BackupError('o arquivo gravado devolve outra seed');
  } catch (e) {
    await f.delete();
    throw BackupError('o arquivo gravado não devolve a seed ($e): use outra pasta ou tente de novo');
  }
  return f.path;
}

Future<List<String>> readSparkBackup(String json, String passphrase, {String id = sparkBackupId}) =>
    decryptBackup(json, passphrase, shopId: id);

/// Opens [json] as [expected], or as the other kind when it is not that one: which kind it was, and its words. Null when
/// neither opens (wrong passphrase or not a backup). The caller refuses a mismatch in words: the same words are a
/// different Spark wallet under each kind.
Future<(String, List<String>)?> readAnyBackup(String json, String passphrase, {required String expected}) async {
  for (final id in [expected, expected == walletBackupId ? sparkBackupId : walletBackupId]) {
    try {
      return (id, await decryptBackup(json, passphrase, shopId: id));
    } on BackupError {
      // not this kind (or a wrong passphrase): try the other
    }
  }
  return null;
}

/// The words of [json] when it is a backup of the [expected] kind. A file of the other kind is refused in words: the same
/// words are a different Spark wallet under each kind, so opening one as the other would "restore" an empty wallet.
Future<List<String>> openBackupAs(String json, String passphrase, {required String expected}) async {
  final got = await readAnyBackup(json, passphrase, expected: expected);
  if (got == null) throw BackupError('senha errada ou arquivo que não é um backup da IBIRAPAY');
  if (got.$1 != expected) {
    throw BackupError(
      expected == walletBackupId
          ? 'Este arquivo é de uma seed de Spark de antes da carteira única (sem USDT e USDC). Restaure-o em Lightning > Spark > Restaurar de arquivo.'
          : 'Este arquivo é de uma carteira de 12 palavras. Restaure-o no passo Carteira.',
    );
  }
  return got.$2;
}

/// The backups this install can list in [dir], newest first. After a reinstall Android hides them: use the picker.
Future<List<File>> listSparkBackups(Directory dir) async {
  try {
    final files = await dir.list().where((e) => e is File && e.path.endsWith('.ibirapay')).cast<File>().toList();
    return files..sort((a, b) => b.path.compareTo(a.path));
  } on FileSystemException {
    return [];
  }
}

/// Android's file picker: the bytes of the chosen file, or null when nothing was chosen.
Future<Uint8List?> pickBackupFile() => _channel.invokeMethod<Uint8List>('pick');

/// No screenshot, screen recording or recents thumbnail while the words are on screen (Android). Reference counted:
/// a section, a dialog and a section swap (initState before the old dispose) all hold at once, and only the last
/// release clears the flag.
int _secureHolds = 0;

Future<void> retainSecure() async {
  _secureHolds++;
  if (Platform.isAndroid) await _channel.invokeMethod<void>('secure', true);
}

Future<void> releaseSecure() async {
  if (_secureHolds > 0) _secureHolds--;
  if (_secureHolds == 0 && Platform.isAndroid) await _channel.invokeMethod<void>('secure', false);
}
