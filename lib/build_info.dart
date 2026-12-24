// Which build is running, stamped by tool/build-apk.sh. A device build made any other way shows a warning
// strip in the till: a branch build must never pass for the shop's release (the 10-26 lost product photo).
const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '?');
const appBuild = String.fromEnvironment('APP_BUILD', defaultValue: '?');
const appCommit = String.fromEnvironment('APP_COMMIT');
const appChannel = String.fromEnvironment('APP_CHANNEL');

/// "Versão 0.2.0 (build 57, a1b2c3d)".
String buildLabel() => 'Versão $appVersion (build $appBuild, ${appCommit.isEmpty ? 'sem commit' : appCommit})';

/// The till's warning strip: null for a release from main, else what this build is.
String? buildWarning({String commit = appCommit, String channel = appChannel}) {
  if (commit.isEmpty) return 'BUILD FORA DO SCRIPT: versão desconhecida';
  if (channel != 'main') return 'TESTE: $channel ($commit)';
  return null;
}
