import 'package:flutter/widgets.dart';

import '../db.dart';
import '../l10n/app_localizations.dart';

export '../l10n/app_localizations.dart';

/// The shop's language (setting `app.locale`: pt, en or es). MaterialApp listens to it, so Ajustes can switch live.
final appLocale = ValueNotifier<Locale>(const Locale('pt'));

const _codes = {'pt', 'en', 'es'};

Future<void> loadLocale(AppDb db) async {
  final code = await db.setting('app.locale', 'pt');
  appLocale.value = Locale(_codes.contains(code) ? code : 'pt');
}

Future<void> saveLocale(AppDb db, String code) async {
  if (!_codes.contains(code)) throw ArgumentError.value(code, 'code');
  await db.setSetting('app.locale', code);
  appLocale.value = Locale(code);
}

extension L10n on BuildContext {
  /// Strings in the shop's language; pt-BR when no Localizations is mounted (tests that pump a bare MaterialApp).
  AppLocalizations get l => AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('pt'));
}

/// A rail's name on screen. Receipts and reports keep printing `railNames` (payment_page.dart) as they always did.
String railLabel(AppLocalizations l, String rail) => switch (rail) {
  'cash' => l.railCash,
  'card_debit' => l.railDebit,
  'card_credit' => l.railCredit,
  'pix' => l.railPix,
  'ln' => l.railBitcoin,
  'stable' => l.railStable,
  _ => rail,
};
