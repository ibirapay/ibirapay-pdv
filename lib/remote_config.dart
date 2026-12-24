// Settings the dashboard may ask this till to change. The relay refuses anything else, and the till checks the same list
// again before it writes: a hostile or buggy relay can change the mode, language, receipt width, screen timeout or categories, never
// the PIN, a secret, a payment provider or address, a money limit or the relay itself.
import 'db.dart';
import 'screen_sleep.dart';
import 'till_mode.dart';
import 'ui/l10n.dart';

bool _control(int r) => r < 0x20 || (r >= 0x7f && r <= 0x9f);

/// Mirrors the relay's `dashboard::valid_setting`.
bool validRemoteSetting(String key, String value) => switch (key) {
  'till.mode' => const {'catalogo', 'pos', 'ambos'}.contains(value),
  'app.locale' => const {'pt', 'en', 'es'}.contains(value),
  'print.cols' => RegExp(r'^[1-9][0-9]{1,2}$').hasMatch(value) && (int.parse(value) >= 24 && int.parse(value) <= 64),
  'screen.timeout' => const {'0', '30', '60', '300'}.contains(value),
  // newline-separated names, empty clears the list
  'catalog.categories' =>
    value.isEmpty ||
        (value.split('\n').length <= 50 &&
            value
                .split('\n')
                .every((n) => n.runes.isNotEmpty && n.runes.length <= 40 && n.trim() == n && !n.runes.any(_control))),
  _ => false,
};

/// Writes the valid entries, ignores the rest. Returns the keys written.
Future<List<String>> applyRemoteConfig(AppDb db, Map<String, String> settings) async {
  final applied = <String>[];
  for (final e in settings.entries) {
    if (!validRemoteSetting(e.key, e.value)) continue;
    switch (e.key) {
      case 'till.mode':
        await saveTillMode(db, e.value);
      case 'app.locale':
        await saveLocale(db, e.value);
      case 'screen.timeout':
        await saveScreenTimeout(db, int.parse(e.value));
      default:
        await db.setSetting(e.key, e.value);
    }
    applied.add(e.key);
  }
  return applied;
}
