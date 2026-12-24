import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Keys and seeds never reach the log: the derived Spark credential and any long hex run (keys, macaroons, tokens).
String redactForLog(String s) =>
    s.replaceAll(RegExp(r'entropy:[0-9a-fA-F]+'), 'entropy:<redacted>').replaceAll(RegExp(r'[0-9a-fA-F]{40,}'), '<hex>');

/// Appends one entry to `errors.log` in the app's data directory (the screen shows an error once, then it is gone).
/// Never throws: logging a failure must not become a second one. One rotation, `errors.log.1`, past 512 KB.
Future<void> logError(String where, Object error, [StackTrace? stack]) async {
  try {
    final file = File('${(await getApplicationSupportDirectory()).path}/errors.log');
    if (file.existsSync() && file.lengthSync() > 512 * 1024) file.renameSync('${file.path}.1');
    final entry = redactForLog('${DateTime.now().toIso8601String()} [$where] $error${stack == null ? '' : '\n$stack'}\n');
    file.writeAsStringSync(entry, mode: FileMode.append, flush: true);
  } catch (_) {}
}
