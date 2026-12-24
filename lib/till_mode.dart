import 'package:flutter/foundation.dart';

import 'db.dart';

/// What this shop's till offers (setting `till.mode`): the catalogue with a cart, only the amount keypad, or both.
final tillMode = ValueNotifier<String>('catalogo');

const _modes = {'catalogo', 'pos', 'ambos'};

Future<void> loadTillMode(AppDb db) async {
  final m = await db.setting('till.mode', 'catalogo');
  tillMode.value = _modes.contains(m) ? m : 'catalogo';
}

Future<void> saveTillMode(AppDb db, String mode) async {
  if (!_modes.contains(mode)) throw ArgumentError.value(mode, 'mode');
  await db.setSetting('till.mode', mode);
  tillMode.value = mode;
}
