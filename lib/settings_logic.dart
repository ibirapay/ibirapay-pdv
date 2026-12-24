// Validation and saving for the settings screen and the first-run wizard. Each failure throws SettingsError
// naming the field to fix; nothing is written until every check of that section has passed.
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'db.dart';
import 'infinitetap.dart' show tapHandle;
import 'ln_credentials.dart';
import 'ln_state.dart';
import 'payment_provider.dart';
import 'lndhub.dart';
import 'secret_store.dart';
import 'solana.dart';
import 'stablecoin.dart' show StableError;
import 'wallet.dart';
import 'wallet_seed.dart';

class SettingsError implements Exception {
  SettingsError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// A legacy till holding sats on the derived-key node was asked to migrate to the wallet of its own words: the sats
/// stay on the old node, recoverable forever from the same paper words, but out of this till. The owner confirms with
/// the number in front of him; the page asks, the logic only ever refuses until it does (owner 2026-11-19).
class SparkMigrationNeedsConfirm implements Exception {
  SparkMigrationNeedsConfirm(this.sats);
  final int sats;
  @override
  String toString() => 'migrar para a carteira das palavras: $sats sats ficariam no nó antigo';
}

/// The relay every IBIRAPAY till talks to unless support says otherwise (the provisioning tool uses the same one): the
/// Redes field starts with it so only the till's key has to come from the activation code.
const defaultRelayUrl = 'https://relay.ibirapay.com:7443';

/// The payer e-mail Mercado Pago's Pix order carries when the shop gave none. Its only job is to fill the order's `payer`
/// field; this address already carried real Pix on 10-23 (sale #9). A shop may still set its own in Ajustes.
const defaultPayerEmail = 'pdv@ibirapay.com';

/// The e-mail for a Pix order: the shop's own when set, else [defaultPayerEmail].
String payerEmailFor(String saved) => saved.trim().isEmpty ? defaultPayerEmail : saved.trim();

const providerManual = 'manual';
const providerMp = 'mercadopago';
const providerDepix = 'depix';

/// Card by InfiniteTap: the InfinitePay app on this Android phone charges by NFC (lib/infinitetap.dart). Card only.
const providerInfinitePay = 'infinitepay';

/// The shape of a Liquid confidential address (same shape check the relay enforces): lower-case lq1, bech32
/// characters, the length range of confidential addresses. Eulen is the final judge.
bool depixAddressValid(String address) => RegExp(r'^lq1[023456789acdefghjklmnpqrstuvwxyz]{52,99}$').hasMatch(address);

/// Which payment methods this till hides on its checkout screen (owner 11-14: the switch is per machine;
/// the rail stays configured, keeps settling QRs/links already issued, stays refundable, and other tills
/// are untouched). Stored as a csv of canonical rail names in the canonical order; empty = all shown.
const railsHiddenKey = 'rails.hidden';
const allRails = ['cash', 'card_debit', 'card_credit', 'pix', 'ln', 'stable'];

/// A stored list read by this version: unknown names (written by a newer app) are ignored.
Set<String> parseRailsHidden(String stored) => stored.split(',').where(allRails.contains).toSet();

/// Saves in canonical order. Refuses to hide every rail: the operator at this till must always be
/// able to pay a sale somehow (a screen with only "voltar ao carrinho" would trap it).
Future<void> saveRailsHidden(AppDb db, Set<String> hidden) async {
  if (allRails.every((r) => hidden.contains(r))) {
    throw SettingsError('não dá para ocultar todas: a tela de pagamento precisa de pelo menos uma forma');
  }
  await db.setSetting(
    railsHiddenKey,
    [
      for (final r in allRails)
        if (hidden.contains(r)) r,
    ].join(','),
  );
}

/// A seed phrase or a raw private key pasted where a public address belongs. Refused, and never echoed back.
bool looksLikeSecret(String s) {
  final t = s.trim();
  final words = t.split(RegExp(r'\s+'));
  final seed = (words.length == 12 || words.length == 24) && words.every((w) => RegExp(r'^[a-z]+$').hasMatch(w));
  return seed || RegExp(r'^(0x)?[0-9a-fA-F]{64}$').hasMatch(t);
}

const _secretWarning = 'isso parece uma seed ou chave privada: cole só o endereço público';

/// Bank section. Pix and card choose a provider each; Mercado Pago needs its token. The payer e-mail has no field: null
/// leaves the stored one alone (provisioning may have set it), and none stored means [defaultPayerEmail] at charge time.
Future<void> saveBank(
  AppDb db,
  SecretStore store, {
  required String pix,
  required String card,
  String mpToken = '',
  String? payerEmail,
  bool mpTokenIsTest = false,
  bool mpTestMode = false,
  String ipHandle = '',
}) async {
  for (final p in [pix, card]) {
    if (p != providerManual && p != providerMp && p != providerDepix && p != providerInfinitePay) {
      throw SettingsError('provedor "$p" desconhecido');
    }
  }
  if (card == providerDepix) throw SettingsError('o cartão não usa DePix');
  if (pix == providerInfinitePay) throw SettingsError('o Pix ainda não usa a InfinitePay');
  // the InfiniteTag makes the InfinitePay app refuse a Tap while logged into another account: the money cannot land elsewhere
  final handle = tapHandle(ipHandle);
  if (card == providerInfinitePay && !RegExp(r'^[A-Za-z0-9._-]{1,64}$').hasMatch(handle)) {
    throw SettingsError('InfinitePay: informe a InfiniteTag da loja (letras, números, ponto, hífen ou sublinhado)');
  }
  // The Liquid address is never typed. It comes from the wallet, so turning DePix on asks the device for its own
  // address (shopDepixAddress): a till that was configured with the shop's words needs no typing at all (owner 11-19).
  if (pix == providerDepix && !depixAddressValid(await shopDepixAddress(db, store))) {
    throw SettingsError(
      'DePix: esta caixa ainda não tem o endereço Liquid da loja. Ele vem das 12 palavras da carteira: digite-as em '
      'Configurações, Lightning, ou peça à ops para provisionar esta caixa com a seed da loja.',
    );
  }
  // Mercado Pago charges are reconciled with whatever token is saved: a new token (or Manual) while one is still
  // payable leaves a paid sale unpaid. Same set reconcilePending follows: pending ones, and card links / Tap
  // expired in the last 24 h (a late card payment is still matched).
  final open = [
    for (final rail in const ['pix', 'card_credit', 'card_debit']) ...[
      ...(await db.pending(rail)).where((p) => refProviderKey(p.ref) != null),
      ...(await db.recentlyExpired(rail, since: const Duration(hours: 24))).where((p) => staysMatchable(p.ref)),
    ],
  ];
  if (open.isNotEmpty) {
    final sales = open.map((p) => '#${p.saleId}').toSet().join(', ');
    throw SettingsError(
      'Banco: ${open.length} cobrança(s) de provedor (venda $sales) ainda podem ser pagas na conta atual: '
      'conclua ou cancele essas vendas antes de trocar (um link de cartão expirado conta por 24 h)',
    );
  }
  if (pix == providerMp || card == providerMp) {
    final token = mpToken.trim();
    if (token.isEmpty) throw SettingsError('Mercado Pago: informe o token de acesso');
    if (looksLikeSecret(token)) throw SettingsError('Mercado Pago: o token não pode ser uma seed ou chave privada');
    // only a caller that passes one (the provisioning import) is checked; blank means the default at charge time
    final email = payerEmail?.trim();
    if (email != null && email.isNotEmpty && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      throw SettingsError('Mercado Pago: e-mail do pagador inválido');
    }
    if (mpTokenIsTest && !mpTestMode) {
      throw SettingsError('Mercado Pago: este token é de TESTE. Use o token de produção ou marque o modo teste');
    }
    await store.write('mp.token', token);
    await db.setSetting('mp.token_file', '${secretPrefix}mp.token');
    if (email != null) await db.setSetting('mp.payer_email', email);
    await db.setSetting('mp.test_mode', mpTestMode ? 'true' : 'false');
  }
  if (card == providerInfinitePay) await db.setSetting('ip.handle', handle);
  await db.setSetting('pix.provider', pix);
  await db.setSetting('card.provider', card);
}

/// The Spark seed the shop imports: 12 or 24 BIP39 words with a valid checksum. Returns the words, lower case.
List<String> sparkWords(String seed) {
  final words = seed.trim().toLowerCase().split(RegExp(r'\s+'));
  if (words.length != 12 && words.length != 24) throw SettingsError('Spark: a seed tem 12 ou 24 palavras');
  if (!validMnemonic(words)) throw SettingsError('Spark: a seed não confere (checksum): confira as palavras');
  return words;
}

/// The 12 or 24 words typed for the one wallet: lower case, checksum verified.
List<String> walletWords(String phrase) {
  final words = phrase.trim().toLowerCase().split(RegExp(r'\s+'));
  if (words.length != 12 && words.length != 24) throw SettingsError('Carteira: são 12 ou 24 palavras');
  if (!validMnemonic(words)) throw SettingsError('Carteira: as palavras não conferem (checksum): confira cada uma');
  return words;
}

/// What the Spark backend stores and opens: the 12/24 words, or the `entropy:` key derived from the till's one wallet
/// (see wallet.dart). Anything else is refused.
String sparkCredential(String seed) {
  final t = seed.trim().toLowerCase();
  if (t.startsWith(sparkEntropyPrefix)) {
    if (sparkEntropyFromCredential(t) == null) throw SettingsError('Spark: a chave da carteira está inválida');
    return t;
  }
  return sparkWords(t).join(' ');
}

/// Lightning section. 'none' clears the LND and LndHub settings and counts as a choice; 'lnd' is the shop's own LND
/// over REST; 'lndhub' is its LNbits wallet, given as one lndhub:// URI. [sparkBalance] reads the stored Spark
/// wallet's synced balance (the page opens the SDK; tests fake it).
// the save runs under the issue lock: a panel commit or an invoice being issued must not interleave with a local backend switch
Future<void> saveLightning(
  AppDb db,
  SecretStore store, {
  required String backend,
  String rest = '',
  String certPem = '',
  String macaroonHex = '',
  String lndhubUri = '',
  String sparkSeed = '',
  String shopLiquid = '',
  Future<int> Function(String mnemonic)? sparkBalance,
  bool migrateConfirmed = false,
}) => lnIssueLock.run(
  () => _saveLightningSelected(
    db,
    store,
    backend: backend,
    rest: rest,
    certPem: certPem,
    macaroonHex: macaroonHex,
    lndhubUri: lndhubUri,
    sparkSeed: sparkSeed,
    shopLiquid: shopLiquid,
    sparkBalance: sparkBalance,
    migrateConfirmed: migrateConfirmed,
  ),
);

/// The address the shop's words give (docs/LIQUID-ADDRESS.md). '' when the imported seed is not a BIP39
/// phrase: an old `entropy:` key has no words behind it, and what it leaves behind is migrated by typing
/// the words again (the wizard and the panel both arrive with words).
/// [index] > 0: the same wallet's address further along its receiving chain (a rotating shop's order).
String shopLiquidAddress(String sparkSeed, {int index = 0}) {
  if (sparkSeed.trim().isEmpty) return ''; // a none/lndhub setup has no Spark seed at all
  final credential = sparkCredential(sparkSeed);
  if (credential.startsWith(sparkEntropyPrefix)) return '';
  final seed = mnemonicToSeed(sparkWords(credential));
  try {
    return liquidAddress(seed, index: index);
  } finally {
    wipe(seed);
  }
}

/// The DePix address THIS till uses: the one already stored, or the one the wallet on the device gives
/// (docs/LIQUID-ADDRESS.md). Every caller that needs the address goes through here, so a till that was configured
/// with the shop's words turns DePix on, sells with it and shows it in Banco without anyone typing anything.
/// The derived address is stored, so what the owner reads in Banco is exactly what a charge sends; and it is only
/// filled when nothing valid is there, which keeps an address a shop already has in charge of the rail.
/// '' is the honest answer in two cases only: no Spark credential on this device, or an old `entropy:` key, which is
/// one-way and has no words behind it (that till gets the words from the paper/backup or from provisioning).
Future<String> shopDepixAddress(AppDb db, SecretStore store) async {
  final stored = (await db.setting('depix.address', '')).trim().toLowerCase();
  final credential = await _sparkCredentialOf(db, store);
  final derived = _derivedOrEmpty(credential, 0);
  if (depixAddressValid(stored)) {
    // The one deliberate replacement (owner 2026-11-20, docs/LIQUID-ADDRESS.md): a till holding THIS wallet's own
    // pre-SLIP-77 string switches to the new spec's. No funds ever landed at those old strings, so switching is
    // free; anything else the shop already has stays — an address that is not its wallet's own is the relay's
    // equality check to refuse, not this screen's to move.
    if (derived.isNotEmpty && stored == _legacyShopLiquidAddress(credential)) {
      await db.setSetting('depix.address', derived);
      return derived;
    }
    return stored;
  }
  if (derived.isEmpty) return '';
  await db.setSetting('depix.address', derived);
  return derived;
}

/// The address at [index] of the wallet THIS till holds, for checking what the relay answered a rotating shop's
/// order (docs/LIQUID-ADDRESS.md "Rotation"). Never stored: the order's row at the relay is the record. '' when
/// this till has no words to derive from — the caller must then refuse, never trust the answer.
Future<String> shopDepixAddressAt(AppDb db, SecretStore store, int index) async =>
    _derivedOrEmpty(await _sparkCredentialOf(db, store), index);

Future<String> _sparkCredentialOf(AppDb db, SecretStore store) async {
  final ref = await db.setting('ln.spark', '');
  if (ref.isEmpty) return '';
  try {
    return await secretText(store, ref, 'ln.spark'); // the same pointer the Spark backend opens with
  } on SecretMissing {
    return '';
  }
}

String _derivedOrEmpty(String credential, int index) {
  if (credential.isEmpty) return '';
  try {
    return shopLiquidAddress(credential, index: index);
  } on SettingsError {
    return ''; // a stored credential that is not a phrase: nothing to derive, nothing to claim
  }
}

/// The address THIS credential's words derived under the pre-2026-11-20 spec — used only to recognize the till's
/// own old string (see shopDepixAddress). '' for the same honest cases shopLiquidAnswer answers ''.
String _legacyShopLiquidAddress(String sparkSeed) {
  if (sparkSeed.trim().isEmpty) return '';
  final credential = sparkCredential(sparkSeed);
  if (credential.startsWith(sparkEntropyPrefix)) return '';
  final seed = mnemonicToSeed(sparkWords(credential));
  try {
    return liquidAddressLegacy(seed);
  } finally {
    wipe(seed);
  }
}

Future<void> _saveLightningSelected(
  AppDb db,
  SecretStore store, {
  required String backend,
  String rest = '',
  String certPem = '',
  String macaroonHex = '',
  String lndhubUri = '',
  String sparkSeed = '',
  String shopLiquid = '',
  Future<int> Function(String mnemonic)? sparkBalance,
  bool migrateConfirmed = false,
}) async {
  const pointers = ['ln.tls_cert', 'ln.macaroon', 'ln.lndhub', 'ln.spark'];
  final before = {for (final k in pointers) k: await db.setting(k, '')};
  await _saveLightning(
    db,
    store,
    backend: backend,
    rest: rest,
    certPem: certPem,
    macaroonHex: macaroonHex,
    lndhubUri: lndhubUri,
    sparkSeed: sparkSeed,
    shopLiquid: shopLiquid,
    sparkBalance: sparkBalance,
    migrateConfirmed: migrateConfirmed,
  );
  // an open payment page must not keep paying through the backend that was just replaced
  await bumpLnGeneration(db);
  // credentials the store panel had put in slots are deleted once nothing points at them
  for (final e in before.entries) {
    if (await db.setting(e.key, '') != e.value) await dropLnSlots(store, [e.value]);
  }
}

Future<void> _saveLightning(
  AppDb db,
  SecretStore store, {
  required String backend,
  required String rest,
  required String certPem,
  required String macaroonHex,
  required String lndhubUri,
  required String sparkSeed,
  String shopLiquid = '',
  required Future<int> Function(String mnemonic)? sparkBalance,
  bool migrateConfirmed = false,
}) async {
  // a shop address that is not an address is refused before anything is written
  if (shopLiquid.isNotEmpty && !depixAddressValid(shopLiquid)) throw SettingsError('endereço Liquid da loja inválido');
  final busy = await lnSwitchProblem(db);
  if (busy != null) throw SettingsError(busy);
  // a seed the till generated may exist nowhere else but on the shop's paper: never drop one that holds sats.
  // Unreadable balance = refused (fail closed). The LndHub URI needs no check: it comes back from LNbits.
  final oldSeed = backend == 'none' || backend == 'spark' ? await store.read('spark.seed') : null;
  if (oldSeed != null && (backend == 'none' || sparkCredential(sparkSeed) != oldSeed)) {
    // A legacy till (a wallet the assistant made before the one-wallet release) stores only the `entropy:` key: our
    // HMAC of its BIP-39 seed. The SDK opens a node from the raw seed and another one from that key, so the till's
    // words DO name a second, the shop's, wallet: typing them migrates the till to it. The sats on the key's node
    // stay there, recoverable forever from the same paper words plus the public tag, but out of this till: with sats
    // the migration is the owner's choice, asked with the number in front of him (owner 2026-11-19). Words that do
    // not belong to this wallet keep the old rule: a real seed change transfers first.
    final entered = backend == 'spark' ? sparkCredential(sparkSeed) : '';
    final migratingOwnWords =
        backend == 'spark' &&
        oldSeed.startsWith(sparkEntropyPrefix) &&
        !entered.startsWith(sparkEntropyPrefix) &&
        sparkEntropyCredential(sparkWords(entered)) == oldSeed;
    int sats;
    try {
      if (sparkBalance == null) throw StateError('sem leitor de saldo');
      sats = await sparkBalance(oldSeed);
    } catch (e) {
      throw SettingsError('Spark: não consegui ler o saldo da carteira atual ($e): nada foi trocado');
    }
    if (migratingOwnWords) {
      if (sats > 0 && !migrateConfirmed) throw SparkMigrationNeedsConfirm(sats);
    } else if (sats > 0) {
      throw SettingsError('Spark: a carteira atual tem $sats sats; transfira antes de trocar a seed');
    }
    // empty at a point in time, yet kept: a retired wallet can still be paid (an old invoice, late) and the words
    // may exist nowhere else. Each one in its own slot, never overwritten.
    await retireSparkSeed(db, store, oldSeed);
  }
  // One wallet, one shop: the shop's 12 words derive its Liquid receiving address, and the address belongs to the
  // WALLET, not to a Lightning backend: a shop that receives DePix without any Spark money (backend none or lndhub)
  // still has one, and nothing else in the till can be paid without it (docs/LIQUID-ADDRESS.md pins the path).
  // Only a caller holding the SHOP'S wallet may supply shopLiquid: the wizard passes the address it derived in the
  // Carteira step, provisioning derives it from the words the panel imports. A settings-panel save supplies nothing:
  // what that till itself holds is covered by shopDepixAddress, which fills an address only where there is none.
  if (shopLiquid.isNotEmpty) await db.setSetting('depix.address', shopLiquid);
  if (backend == 'none') {
    for (final k in ['ln.rest', 'ln.tls_cert', 'ln.macaroon', 'ln.lndhub', 'ln.spark']) {
      await db.deleteSetting(k);
    }
    await store.delete('ln.cert');
    await store.delete('ln.macaroon');
    await store.delete('lndhub.uri');
    await store.delete('spark.seed');
    await db.setSetting('ln.backend', 'none');
    return;
  }
  if (backend == 'spark') {
    final credential = sparkCredential(sparkSeed);
    await store.write('spark.seed', credential);
    await db.setSetting('ln.spark', '${secretPrefix}spark.seed');
    // the credential pointers of the backends being left go with the switch; the Spark seed itself is retired above, never dropped here
    for (final dead in ['ln.tls_cert', 'ln.macaroon', 'ln.lndhub']) {
      await db.deleteSetting(dead);
    }
    await db.setSetting('ln.backend', 'spark');
    return;
  }
  if (backend == 'lndhub') {
    final problem = LndHubClient.uriProblem(lndhubUri);
    if (problem != null) throw SettingsError(problem);
    await store.write('lndhub.uri', lndhubUri.trim());
    await db.setSetting('ln.lndhub', '${secretPrefix}lndhub.uri');
    for (final dead in ['ln.tls_cert', 'ln.macaroon']) {
      await db.deleteSetting(dead);
    }
    await db.setSetting('ln.backend', 'lndhub');
    return;
  }
  if (backend != 'lnd') throw SettingsError('Lightning: a opção "$backend" ainda não está disponível');
  final uri = Uri.tryParse(rest.trim());
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
    throw SettingsError('LND: a URL REST precisa ser https://host:porta');
  }
  final cert = certPem.trim();
  if (!cert.contains('-----BEGIN CERTIFICATE-----')) {
    throw SettingsError('LND: o certificado precisa ser o tls.cert em PEM (BEGIN CERTIFICATE)');
  }
  final mac = macaroonHex.trim();
  if (mac.isEmpty || mac.length.isOdd || !RegExp(r'^[0-9a-fA-F]+$').hasMatch(mac)) {
    throw SettingsError('LND: o macaroon precisa estar em hexadecimal (o invoice.macaroon convertido)');
  }
  // the till only ever needs to create and look up invoices: a macaroon that can pay is not stored
  final unsafe = macaroonProblem([
    for (var i = 0; i < mac.length; i += 2) int.parse(mac.substring(i, i + 2), radix: 16),
  ]);
  if (unsafe != null) throw SettingsError('LND: $unsafe');
  await store.write('ln.cert', cert);
  await store.write('ln.macaroon', mac);
  await db.setSetting('ln.rest', uri.toString());
  await db.setSetting('ln.tls_cert', '${secretPrefix}ln.cert');
  await db.setSetting('ln.macaroon', '${secretPrefix}ln.macaroon');
  await db.deleteSetting('ln.lndhub');
  await db.setSetting('ln.backend', 'lnd');
}

/// Archives a replaced Spark seed under its own key, `spark.seed.retired.<n>`, never overwriting one; the DB keeps only
/// the count (`spark.seed.retired`), never the words. The single `spark.seed.prev` slot of 10-26 is moved in first.
/// ponytail: no screen lists or restores them yet; reading one back is a Settings > Lightning > Spark import of its
/// words, which needs a reveal/export screen when a shop first asks.
Future<void> retireSparkSeed(AppDb db, SecretStore store, String seed) async {
  Future<void> archive(String words) async {
    var n = int.tryParse(await db.setting('spark.seed.retired', '')) ?? 0;
    while (await store.read('spark.seed.retired.$n') != null) {
      n++;
    }
    await store.write('spark.seed.retired.$n', words);
    await db.setSetting('spark.seed.retired', '${n + 1}');
  }

  final prev = await store.read('spark.seed.prev');
  if (prev != null) {
    await archive(prev);
    await store.delete('spark.seed.prev'); // only after its copy is written
  }
  await archive(seed);
}

/// The checksummed form of a Polygon address (what the shop typed in Redes, or the panel sent in a receiving change), '' for an
/// empty one. Throws [SettingsError] for a seed or key pasted by mistake, a wrong shape, a mixed-case address whose EIP-55
/// checksum does not match (never "corrected": a typo would get paid) and the zero address.
String normalizePolygon(String input) {
  final poly = input.trim();
  if (poly.isEmpty) return '';
  if (looksLikeSecret(poly)) throw SettingsError('Polygon: $_secretWarning');
  if (!RegExp(r'^(0x)?[0-9a-fA-F]{40}$').hasMatch(poly)) {
    throw SettingsError('Polygon: o endereço precisa ser 0x seguido de 40 caracteres hexadecimais');
  }
  final polyChecksum = checksumEvmAddress(poly);
  // mixed case carries an EIP-55 checksum: it must match. One case only carries none and is checksummed here.
  final hex = poly.startsWith('0x') ? poly.substring(2) : poly;
  if (hex != hex.toLowerCase() && hex != hex.toUpperCase() && polyChecksum.substring(2) != hex) {
    throw SettingsError('Polygon: o endereço não confere (checksum EIP-55): copie de novo da carteira');
  }
  if (BigInt.parse(hex, radix: 16) == BigInt.zero) throw SettingsError('Polygon: o endereço zero não recebe');
  return polyChecksum;
}

/// Networks section: the relay (URL + till key), which every till may use for the dashboard sync and the e-mailed
/// reports, plus the Polygon (EVM) and Solana shop addresses that turn USDT/USDC on. Both addresses may be empty.
Future<void> saveNetworks(
  AppDb db,
  SecretStore store, {
  String polygon = '',
  String solana = '',
  String relayUrl = '',
  String relayKey = '',
  Future<({String owner, bool executable})?> Function(String address)? solanaAccount,
}) async {
  final poly = polygon.trim(), sol = solana.trim();
  final polyChecksum = normalizePolygon(poly);
  if (sol.isNotEmpty) {
    if (looksLikeSecret(sol)) throw SettingsError('Solana: $_secretWarning');
    // checked on the chain before saving: a mint, program or PDA here would lock every payout forever
    final shape = solWalletProblem(sol, null);
    if (shape != null) throw SettingsError('Solana: $shape');
    final ({String owner, bool executable})? account;
    try {
      account = await (solanaAccount ?? (a) => _solanaAccount(db, a))(sol);
    } on Exception catch (e) {
      throw SettingsError('Solana: não consegui conferir o endereço na rede ($e): tente de novo');
    }
    final problem = solWalletProblem(sol, account);
    if (problem != null) throw SettingsError('Solana: $problem');
  }
  final uri = Uri.tryParse(relayUrl.trim());
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
    throw SettingsError('Relay: a URL precisa ser https://host:porta');
  }
  var key = relayKey.trim();
  final storedRef = await db.setting('relay.key_file', '');
  if (key.isEmpty && storedRef.isNotEmpty) {
    // a till activated with a panel code already holds its key: leaving the field blank keeps it, on the relay it came from
    if (uri.toString() != await db.setting('relay.url', '')) {
      throw SettingsError('Relay: para usar outro endereço, informe também a chave desse relay');
    }
    try {
      key = (await secretText(store, storedRef, 'relay.key_file')).trim();
    } on Exception {
      throw SettingsError('Relay: não consegui ler a chave guardada: informe a chave de novo');
    }
  }
  if (key.isEmpty)
    throw SettingsError(
      'Relay: ative este aparelho com o código do painel (Ativar este aparelho com código) antes de salvar',
    );
  if (!RegExp(r'^pdvk_[A-Za-z0-9_-]+$').hasMatch(key)) throw SettingsError('Relay: a chave precisa começar com pdvk_');
  Future<int> openCharges() async => (await db.watchStableIds().first).length + (await db.openSolanaCharges()).length;
  // the USDT/USDC feed runs only while some address is set (it reconciles each charge by the address stored IN the
  // charge, so changing or dropping one network is fine): dropping the last one while a charge can still be paid would
  // stop the feed and leave the customer's payment uncredited
  final hadAddress =
      (await db.setting('stable.shop_address', '')).isNotEmpty ||
      (await db.setting('stable.sol_shop_address', '')).isNotEmpty;
  if (hadAddress && poly.isEmpty && sol.isEmpty) {
    final open = await openCharges();
    if (open > 0) {
      throw SettingsError(
        'Redes: $open cobrança(s) USDT/USDC ainda podem ser pagas: conclua ou cancele essas vendas e espere 24 h após o '
        'vencimento antes de remover os dois endereços',
      );
    }
  }
  // stablecoin charges are reconciled through the relay identity (URL + key) they were created with: a new one while a
  // charge can still be paid leaves the customer's payment uncredited. Addresses alone may change.
  final oldUrl = await db.setting('relay.url', '');
  if (oldUrl.isNotEmpty) {
    String? oldKey;
    try {
      oldKey = await secretText(store, await db.setting('relay.key_file', ''), 'relay.key_file');
    } on Exception {
      oldKey = null; // unreadable (maybe only for now): fail closed, count it as a change
    }
    if (oldUrl != uri.toString() || oldKey != key) {
      final open = await openCharges();
      if (open > 0) {
        throw SettingsError(
          'Relay: $open cobrança(s) USDT/USDC ainda podem ser pagas pela identidade atual do relay: '
          'conclua ou cancele essas vendas e espere 24 h após o vencimento antes de trocar a URL ou a chave',
        );
      }
      // DePix (review HIGH 11-17): a DePix QR is only known to the relay that created it, under the shop its
      // key belongs to. A new identity mid-QR leaves the till unable to ever credit the QR the customer pays.
      // The key may differ by URL alone or by shop behind one URL, so any identity change is the trigger.
      final dpOpen = [
        ...await db.pending('pix'),
        ...await db.recentlyExpired('pix', since: const Duration(hours: 24)),
      ].where((p) => refProviderKey(p.ref) == 'dp').length;
      if (dpOpen > 0) {
        throw SettingsError(
          'Relay: $dpOpen cobrança(s) DePix ainda podem ser pagas pela identidade atual do relay: '
          'conclua ou cancele essas vendas antes de trocar a URL ou a chave',
        );
      }
    }
  }
  await store.write('relay.key', key);
  await db.setSetting('relay.url', uri.toString());
  await db.setSetting('relay.key_file', '${secretPrefix}relay.key');
  await db.setSetting('stable.shop_address', polyChecksum);
  await db.setSetting('stable.sol_shop_address', sol);
}

/// [address]'s account on the till's Solana nodes, or null when the address has never been used on chain.
Future<({String owner, bool executable})?> solanaAccountOf(AppDb db, String address) => _solanaAccount(db, address);

/// [address]'s account from the till's Solana nodes (`solana.rpc`), the first that answers.
Future<({String owner, bool executable})?> _solanaAccount(AppDb db, String address) async {
  Object? last;
  for (final url in (await db.setting('solana.rpc', defaultSolanaRpcs)).split(',')) {
    if (url.trim().isEmpty) continue;
    final rpc = SolanaRpc(url.trim());
    try {
      return await rpc.account(address);
    } on StableError catch (e) {
      last = e;
    } finally {
      rpc.close();
    }
  }
  throw StableError('${last ?? 'nenhum nó Solana configurado'}');
}

/// PIN: 4 to 8 digits. Stored as `argon2id$<salt>$<hash>` in `app.pin`.
const pinKey = 'app.pin';
final _argon = Argon2id(memory: 19456, iterations: 2, parallelism: 1, hashLength: 32);

String? pinProblem(String pin) => RegExp(r'^[0-9]{4,8}$').hasMatch(pin) ? null : 'o PIN precisa ter de 4 a 8 dígitos';

Future<String> pinRecord(String pin) async {
  final salt = Uint8List.fromList(List.generate(16, (_) => Random.secure().nextInt(256)));
  final key = await _argon.deriveKey(secretKey: SecretKey(utf8.encode(pin)), nonce: salt);
  return 'argon2id\$${base64.encode(salt)}\$${base64.encode(await key.extractBytes())}';
}

Future<bool> pinMatches(String record, String pin) async {
  final parts = record.split(r'$');
  if (parts.length != 3 || parts[0] != 'argon2id') return false;
  final want = base64.decode(parts[2]);
  final key = await _argon.deriveKey(secretKey: SecretKey(utf8.encode(pin)), nonce: base64.decode(parts[1]));
  final got = await key.extractBytes();
  var diff = want.length ^ got.length;
  for (var i = 0; i < min(want.length, got.length); i++) {
    diff |= want[i] ^ got[i];
  }
  return diff == 0;
}

/// [finishSetup]: the wizard's last step writes the PIN and `setup.done` in one transaction, so a crash between them
/// can never leave a finished-looking till that reopens the wizard without its PIN.
Future<void> savePin(AppDb db, String pin, String confirm, {bool finishSetup = false}) async {
  final problem = pinProblem(pin);
  if (problem != null) throw SettingsError(problem);
  if (pin != confirm) throw SettingsError('a confirmação do PIN não bate');
  final record = await pinRecord(pin);
  await db.transaction(() async {
    await db.setSetting(pinKey, record);
    if (finishSetup) await db.setSetting('setup.done', 'true');
  });
}

/// Every five wrong PINs lock the settings: 30 s, then 5 min, then 1 h each time. The count lives in the DB, so
/// restarting the app does not reset it, and tries run one at a time.
const pinLockSteps = [Duration(seconds: 30), Duration(minutes: 5), Duration(hours: 1)];
Future<void> _pinQueue = Future.value();

/// Tests only: each widget test runs in its own fake-async zone, and a queue left by the previous one never completes.
void resetPinQueue() => _pinQueue = Future.value();

/// Checks [pin] against the stored PIN at [now]: null = right, else what to show (wrong, or locked and how long).
Future<String?> tryPin(AppDb db, String pin, DateTime now) {
  final result = _pinQueue.then((_) => _tryPin(db, pin, now));
  _pinQueue = result.then((_) {}, onError: (_) {});
  return result;
}

Future<String?> _tryPin(AppDb db, String pin, DateTime now) async {
  final left = (int.tryParse(await db.setting('pin.locked_until', '')) ?? 0) - now.millisecondsSinceEpoch;
  if (left > 0) return 'PIN bloqueado: aguarde ${_wait(left)}';
  if (await pinMatches(await db.setting(pinKey, ''), pin)) {
    for (final k in ['pin.fails', 'pin.lockouts', 'pin.locked_until']) {
      await db.deleteSetting(k);
    }
    return null;
  }
  final fails = (int.tryParse(await db.setting('pin.fails', '')) ?? 0) + 1;
  if (fails < 5) {
    await db.setSetting('pin.fails', '$fails');
    return 'PIN errado';
  }
  final lockouts = int.tryParse(await db.setting('pin.lockouts', '')) ?? 0;
  final lock = pinLockSteps[min(lockouts, pinLockSteps.length - 1)];
  await db.setSetting('pin.fails', '0');
  await db.setSetting('pin.lockouts', '${lockouts + 1}');
  await db.setSetting('pin.locked_until', '${now.add(lock).millisecondsSinceEpoch}');
  return 'PIN errado: bloqueado por ${_wait(lock.inMilliseconds)}';
}

String _wait(int ms) => ms >= 60000 ? '${(ms / 60000).ceil()} min' : '${(ms / 1000).ceil()} s';

/// True on a shop that never finished the wizard. A till configured by hand before the wizard existed already has
/// its keys: it counts as done and is marked so the check stops running. A wizard that started and was interrupted
/// also has keys (each step saves), so `setup.started` sends it back: restarting must never skip the PIN step.
Future<bool> setupNeeded(AppDb db) async {
  if (await db.setting('setup.done', '') == 'true') return false;
  if (await db.setting('setup.started', '') != 'true') {
    for (final k in ['pix.provider', 'card.provider', 'ln.rest', 'stable.shop_address', 'relay.url']) {
      if ((await db.setting(k, '')).isNotEmpty) {
        await db.setSetting('setup.done', 'true');
        return false;
      }
    }
  }
  await db.setSetting('setup.started', 'true');
  return true;
}
