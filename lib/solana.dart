// USDC/USDT on Solana (Solana Pay): the money goes straight to the shop's own wallet, the relay only builds the
// unsigned transaction the customer's wallet signs (sale + the IBIRAPAY fee as a second transfer). The till finds
// and checks every payment itself, on its own nodes, at finalized commitment: the relay's word never settles one.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/digests/sha256.dart';

import 'db.dart';
import 'gen/pdv.pb.dart';
import 'stable_feed.dart' show verifyingNote;
import 'stablecoin.dart';

const solanaGenesis = '5eykt4UsFv8P8NJdTREpY1vzqKqZKvdpKuc147dw2N9d'; // mainnet-beta
const _tokenProgram = 'TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA';

/// Default `solana.rpc`: two unrelated public operators; a payment counts only when both show it (10-25 measured).
const defaultSolanaRpcs = 'https://api.mainnet-beta.solana.com,https://solana-rpc.publicnode.com';

/// Coin -> mint (classic SPL Token), rate field and decimals; the relay symbol is the coin itself.
const solTokens = {
  'USDC': (mint: 'EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v', field: 'usdc_in_brl', decimals: 6, label: 'USDC'),
  'USDT': (mint: 'Es9vMFrzaCERmJfrF4H2FYD4KCoNkY11McCe8BenwNYB', field: 'usdt_in_brl', decimals: 6, label: 'USDT'),
};

/// Most finalized slots the till's nodes may differ by (~60 s at 400 ms) when fixing a charge's start.
const maxSlotSkew = 150;

const _alphabet = '123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz';

String base58Encode(List<int> bytes) {
  var n = BigInt.zero;
  for (final b in bytes) {
    n = (n << 8) | BigInt.from(b);
  }
  final out = StringBuffer();
  final b58 = BigInt.from(58);
  while (n > BigInt.zero) {
    out.write(_alphabet[(n % b58).toInt()]);
    n = n ~/ b58;
  }
  final zeros = bytes.takeWhile((b) => b == 0).length;
  return '1' * zeros + out.toString().split('').reversed.join();
}

/// Null for anything that is not base58.
Uint8List? base58Decode(String s) {
  var n = BigInt.zero;
  for (final ch in s.split('')) {
    final i = _alphabet.indexOf(ch);
    if (i < 0) return null;
    n = n * BigInt.from(58) + BigInt.from(i);
  }
  final body = <int>[];
  while (n > BigInt.zero) {
    body.add((n & BigInt.from(0xff)).toInt());
    n = n >> 8;
  }
  final zeros = s.split('').takeWhile((c) => c == '1').length;
  return Uint8List.fromList([...List.filled(zeros, 0), ...body.reversed]);
}

/// A Solana public key: base58 of exactly 32 bytes.
bool isSolAddress(String s) {
  final b = base58Decode(s);
  return b != null && b.length == 32;
}

const systemProgram = '11111111111111111111111111111111';

/// Why [address] cannot receive the shop's money, or null. The payout goes to the token account of this address, so
/// it must be a wallet a key can sign for: on the ed25519 curve (a PDA is not), and either no account yet (a fresh
/// wallet) or one owned by the System Program (a mint, a program or a token account is not a wallet).
String? solWalletProblem(String address, ({String owner, bool executable})? account) {
  if (!isSolAddress(address)) return 'o endereço precisa ser base58 de 32 bytes (chave pública)';
  if (!_onCurve(base58Decode(address)!)) {
    return 'esse é um endereço derivado (PDA), sem chave que assine: use o endereço da carteira';
  }
  if (account != null && (account.executable || account.owner != systemProgram)) {
    return 'esse endereço é de um programa ou de um token, não de uma carteira: use o endereço da carteira';
  }
  return null;
}

const _ataProgram = 'ATokenGPvbdGVxr1b2hvZbsiqW5xWH25efTNsLJA8knL';
final _p = BigInt.two.pow(255) - BigInt.from(19);
final _d = (-BigInt.from(121665) * BigInt.from(121666).modInverse(_p)) % _p;

/// Whether 32 bytes decode to an ed25519 point (a program-derived address must not): curve25519-dalek's decompress,
/// the rule Solana uses: y = low 255 bits, on the curve iff (y² - 1) / (d·y² + 1) is a square mod p.
bool _onCurve(List<int> b) {
  var y = BigInt.zero;
  for (var i = 31; i >= 0; i--) {
    y = (y << 8) | BigInt.from(i == 31 ? b[i] & 0x7f : b[i]);
  }
  final y2 = y * y % _p;
  final x2 = (y2 - BigInt.one) * ((_d * y2 + BigInt.one) % _p).modInverse(_p) % _p;
  return x2 == BigInt.zero || x2.modPow((_p - BigInt.one) >> 1, _p) == BigInt.one;
}

/// The [owner]'s associated token account of [mint] (classic SPL Token): where wallets and exchanges send that coin.
/// Derived, so it is known before it exists and never needs a (rate-limited) account listing.
String ataAddress(String owner, String mint) {
  final seeds = [...base58Decode(owner)!, ...base58Decode(_tokenProgram)!, ...base58Decode(mint)!];
  final tail = [...base58Decode(_ataProgram)!, ...utf8.encode('ProgramDerivedAddress')];
  for (var bump = 255; bump >= 0; bump--) {
    final h = SHA256Digest().process(Uint8List.fromList([...seeds, bump, ...tail]));
    if (!_onCurve(h)) return base58Encode(h);
  }
  throw StableError('conta de token sem endereço derivado');
}

/// The Solana Pay `reference` of a new charge: 32 CSPRNG bytes (only ever a readonly account key, never signs).
String newReference() {
  final r = Random.secure();
  return base58Encode([for (var i = 0; i < 32; i++) r.nextInt(256)]);
}

/// What one node says about a finalized transaction, reduced to what settles a charge.
class SolPayment {
  SolPayment({
    required this.slot,
    required this.at,
    required this.credit,
    required this.keys,
    this.transfers = const {},
  });
  final int slot;
  final DateTime at;
  final BigInt credit; // what the shop's token accounts of the mint gained (0 if the tx failed)
  final Set<String> keys; // every account the tx names: where a Solana Pay reference shows up
  final Map<String, SolTransfer> transfers; // instruction id -> its SPL Token transfer ("0", "0.1": outer, outer.inner)
}

/// One SPL Token (classic program) Transfer or TransferChecked of a transaction.
class SolTransfer {
  SolTransfer(this.source, this.destination, this.mint, this.amount, [this.extras = const []]);
  final String source, destination;
  final String? mint; // TransferChecked only
  final BigInt amount;
  final List<String> extras; // accounts after the instruction's own: where a Solana Pay reference sits

  @override
  bool operator ==(Object other) =>
      other is SolTransfer &&
      other.source == source &&
      other.destination == destination &&
      other.mint == mint &&
      other.amount == amount &&
      other.extras.length == extras.length &&
      other.extras.indexed.every((e) => extras[e.$1] == e.$2);

  @override
  int get hashCode => Object.hash(source, destination, mint, amount, extras.length);
}

/// Reads one instruction as an SPL Token transfer, or null (another program, another instruction, Token-2022).
SolTransfer? _splTransfer(Map<String, dynamic> ix, List<String> keys) {
  final program = ix['programIdIndex'];
  if (program is! int || program >= keys.length || keys[program] != _tokenProgram) return null;
  final data = base58Decode('${ix['data']}');
  final accounts = [for (final a in (ix['accounts'] as List)) keys[a as int]];
  if (data == null) return null;
  BigInt amount() {
    var n = BigInt.zero;
    for (var i = 8; i >= 1; i--) {
      n = (n << 8) | BigInt.from(data[i]);
    }
    return n;
  }

  // Transfer = tag 3, u64 amount; accounts source, destination, authority
  if (data.length == 9 && data[0] == 3 && accounts.length >= 3) {
    return SolTransfer(accounts[0], accounts[1], null, amount(), accounts.sublist(3));
  }
  // TransferChecked = tag 12, u64 amount, u8 decimals; accounts source, mint, destination, authority
  if (data.length == 10 && data[0] == 12 && accounts.length >= 4) {
    return SolTransfer(accounts[0], accounts[2], accounts[1], amount(), accounts.sublist(4));
  }
  return null;
}

/// [tx] = getTransaction (json, finalized). Credit = sum of post - pre token balances owned by [shop] in [mint].
SolPayment parseSolTx(Map<String, dynamic> tx, {required String shop, required String mint}) {
  try {
    final meta = tx['meta'] as Map<String, dynamic>;
    final slot = tx['slot'] as int, time = tx['blockTime'] as int;
    final msg = (tx['transaction'] as Map<String, dynamic>)['message'] as Map<String, dynamic>;
    final loaded = meta['loadedAddresses'] as Map<String, dynamic>?;
    // accountKeys ++ loaded writable ++ loaded readonly: what an instruction's account indexes resolve to
    final ordered = <String>[
      for (final k in msg['accountKeys'] as List) k as String,
      for (final k in (loaded?['writable'] as List?) ?? const []) k as String,
      for (final k in (loaded?['readonly'] as List?) ?? const []) k as String,
    ];
    final keys = ordered.toSet();
    final transfers = <String, SolTransfer>{};
    if (meta['err'] == null) {
      final outer = (msg['instructions'] as List?) ?? const [];
      final inner = (meta['innerInstructions'] as List?) ?? const [];
      for (var n = 0; n < outer.length; n++) {
        final t = _splTransfer(outer[n] as Map<String, dynamic>, ordered);
        if (t != null) transfers['$n'] = t;
        for (final group in inner) {
          if ((group as Map)['index'] != n) continue;
          final list = group['instructions'] as List;
          for (var m = 0; m < list.length; m++) {
            final t = _splTransfer(list[m] as Map<String, dynamic>, ordered);
            if (t != null) transfers['$n.$m'] = t;
          }
        }
      }
    }
    var credit = BigInt.zero;
    if (meta['err'] == null) {
      Map<int, BigInt> owned(String field) => {
        for (final b in (meta[field] as List?) ?? const [])
          if (b['owner'] == shop && b['mint'] == mint && (b['programId'] ?? _tokenProgram) == _tokenProgram)
            b['accountIndex'] as int: BigInt.parse((b['uiTokenAmount'] as Map)['amount'] as String),
      };
      final pre = owned('preTokenBalances'), post = owned('postTokenBalances');
      for (final i in {...pre.keys, ...post.keys}) {
        credit += (post[i] ?? BigInt.zero) - (pre[i] ?? BigInt.zero);
      }
    }
    return SolPayment(
      slot: slot,
      at: DateTime.fromMillisecondsSinceEpoch(time * 1000, isUtc: true),
      credit: credit,
      keys: keys,
      transfers: transfers,
    );
  } catch (_) {
    throw StableError('transação Solana inválida');
  }
}

/// The till's view of one Solana node (faked in tests).
abstract class SolReader {
  Future<String> genesisHash();
  Future<int> finalizedSlot();
  Future<DateTime?> blockTime(int slot);

  /// Finalized signatures naming [address] with slot >= [minSlot], newest first, failed ones included.
  Future<List<({String sig, int slot})>> signatures(String address, {required int minSlot});

  /// The finalized transaction, or null while it is not finalized (or unknown) on this node.
  Future<Map<String, dynamic>?> transaction(String sig);

  /// Whether the [owner]'s associated token account of [mint] exists, initialized, with that owner and mint.
  Future<bool> tokenAccountReady(String owner, String mint);
}

/// JSON-RPC to the till's OWN Solana node (setting `solana.rpc`), never the relay's.
class SolanaRpc implements SolReader {
  SolanaRpc(String url) : _url = Uri.parse(url), _http = HttpClient()..connectionTimeout = const Duration(seconds: 5) {
    if (_url.scheme != 'https' || _url.host.isEmpty) throw StableError('solana.rpc precisa ser https://');
  }

  final Uri _url;
  final HttpClient _http;

  Future<dynamic> _call(String method, List<Object> params) async {
    try {
      final req = await _http.postUrl(_url);
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode({'jsonrpc': '2.0', 'id': 1, 'method': method, 'params': params}));
      final res = await req.close().timeout(const Duration(seconds: 15));
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode != 200) throw StableError('RPC Solana respondeu ${res.statusCode}');
      final m = jsonDecode(body);
      if (m is! Map<String, dynamic>) throw StableError('RPC Solana: resposta inválida');
      if (m['error'] != null) throw StableError('RPC Solana: erro em $method');
      return m['result'];
    } on StableError {
      rethrow;
    } catch (e) {
      // never the URL: a node URL may carry an API key
      throw StableError('RPC Solana indisponível (${e.runtimeType})');
    }
  }

  static const _fin = {'commitment': 'finalized'};

  @override
  Future<String> genesisHash() async => (await _call('getGenesisHash', [])) as String;

  @override
  Future<int> finalizedSlot() async => (await _call('getSlot', [_fin])) as int;

  @override
  Future<DateTime?> blockTime(int slot) async {
    final t = await _call('getBlockTime', [slot]);
    return t is int ? DateTime.fromMillisecondsSinceEpoch(t * 1000, isUtc: true) : null;
  }

  @override
  Future<List<({String sig, int slot})>> signatures(String address, {required int minSlot}) async {
    final out = <({String sig, int slot})>[];
    String? before;
    while (true) {
      final page = await _call('getSignaturesForAddress', [
        address,
        {'limit': 1000, 'commitment': 'finalized', 'before': ?before},
      ]);
      if (page is! List) throw StableError('RPC Solana: lista de assinaturas inválida');
      for (final s in page) {
        final slot = s['slot'] as int;
        if (slot < minSlot) return out;
        out.add((sig: s['signature'] as String, slot: slot));
      }
      if (page.length < 1000) return out;
      before = out.last.sig;
    }
  }

  @override
  Future<Map<String, dynamic>?> transaction(String sig) async {
    final r = await _call('getTransaction', [
      sig,
      // any version: mainnet carries v1 since 2026 (measured 10-25: most USDC transfers), and a node refuses a
      // newer version than this with an error, which would keep a real payment "em verificação" forever
      {'commitment': 'finalized', 'encoding': 'json', 'maxSupportedTransactionVersion': 255},
    ]);
    return r as Map<String, dynamic>?;
  }

  @override
  Future<bool> tokenAccountReady(String owner, String mint) async {
    final r = await _call('getAccountInfo', [
      ataAddress(owner, mint),
      {'commitment': 'finalized', 'encoding': 'jsonParsed'},
    ]);
    final v = (r as Map)['value'];
    if (v == null) return false;
    final info = v['data']?['parsed']?['info'];
    return v['owner'] == _tokenProgram &&
        v['data']['parsed']['type'] == 'account' &&
        info['owner'] == owner &&
        info['mint'] == mint &&
        info['state'] == 'initialized';
  }

  /// The account at [address]: null when none exists yet (a fresh wallet), else its owner program and executable flag.
  Future<({String owner, bool executable})?> account(String address) async {
    final r = await _call('getAccountInfo', [
      address,
      {
        'commitment': 'finalized',
        'encoding': 'base64',
        'dataSlice': {'offset': 0, 'length': 0},
      },
    ]);
    final v = (r as Map)['value'];
    if (v == null) return null;
    return (owner: v['owner'] as String, executable: v['executable'] == true);
  }

  void close() => _http.close(force: true);
}

Future<void> requireSolanaOnAll(List<SolReader> nodes) async {
  for (final n in nodes) {
    if (await n.genesisHash() != solanaGenesis) throw StableError('nó Solana não é a mainnet');
  }
}

/// The start fence of a new charge: lowest finalized slot of all nodes + 1, read BEFORE the QR exists.
Future<int> startSlotOnAll(List<SolReader> nodes) async {
  await requireSolanaOnAll(nodes);
  final slots = [for (final n in nodes) await n.finalizedSlot()];
  final low = slots.reduce(min), high = slots.reduce(max);
  if (high - low > maxSlotSkew) throw StableError('nós Solana fora de sincronia ($low, $high)');
  return low + 1;
}

/// The lowest finalized slot of all nodes and its time, when every node gives the same time.
Future<(int, DateTime)?> finalizedOnAllSol(List<SolReader> nodes) async {
  final slot = [for (final n in nodes) await n.finalizedSlot()].reduce(min);
  DateTime? at;
  for (final n in nodes) {
    final t = await n.blockTime(slot);
    if (t == null || (at != null && t != at)) return null;
    at = t;
  }
  return (slot, at!);
}

bool _sameTransfers(Map<String, SolTransfer> a, Map<String, SolTransfer> b) =>
    a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

/// What the till credits for a claim the relay settled: the relay names the transfer ([instruction]) and its amount ([units]); the
/// till's own nodes must show that very transfer paying the shop's token account of the mint with that amount, inside what the
/// transaction credited the shop. null = they do not, and nothing is credited.
BigInt? solClaimedUnits(SolPayment p, String instruction, BigInt units, {required String shop, required String mint}) {
  final t = p.transfers[instruction];
  if (t == null || units <= BigInt.zero || t.amount != units || units > p.credit) return null;
  if (t.destination != ataAddress(shop, mint) || t.source == t.destination) return null;
  if (t.mint != null && t.mint != mint) return null;
  return units;
}

/// The instructions of [p] that pay the shop's token account of [mint] (in execution order): the transfers a claim can settle. With
/// [reference], only those that name it (the wallet path); without, the ones that name none of [known] (an exchange's plain
/// transfer).
List<String> solPaymentInstructions(
  SolPayment p, {
  required String shop,
  required String mint,
  String? reference,
  Set<String> known = const {},
}) {
  final ata = ataAddress(shop, mint);
  return [
    for (final e in p.transfers.entries)
      if (e.value.destination == ata &&
          e.value.source != e.value.destination &&
          e.value.amount > BigInt.zero &&
          (e.value.mint == null || e.value.mint == mint) &&
          (reference != null ? e.value.extras.contains(reference) : !e.value.extras.any(known.contains)))
        e.key,
  ];
}

/// The transaction as EVERY node sees it at finalized; null while any node does not have it yet. Nodes that
/// disagree on slot, time, credit or accounts are a transient error: never credited on one node's word.
Future<SolPayment?> verifySolOnAll(
  List<SolReader> nodes, {
  required String sig,
  required String shop,
  required String mint,
}) async {
  SolPayment? first;
  for (final n in nodes) {
    final tx = await n.transaction(sig);
    if (tx == null) return null;
    final p = parseSolTx(tx, shop: shop, mint: mint);
    if (first == null) {
      first = p;
    } else if (p.slot != first.slot ||
        p.at != first.at ||
        p.credit != first.credit ||
        p.keys.length != first.keys.length ||
        !p.keys.containsAll(first.keys) ||
        !_sameTransfers(p.transfers, first.transfers)) {
      throw StableError('nós Solana discordam da transação $sig');
    }
  }
  return first;
}

/// Whether a verified [p] belongs to [c]:
/// - it names [c]'s reference (the customer's wallet built it from the relay's transaction request), or
/// - [c] is in exchange mode and still [pending], and [p] names no reference of ANY charge of this till, landed
///   at or after the switch ([StableCharge.exchangeSlot]) and before [c] expired. At most one pending exchange
///   charge per coin exists (setSolanaExchange), so an unreferenced transfer has at most one claimant.
///   ponytail: one claimant per till; two tills on one shop address could cross-match (per-till addresses if a
///   shop needs that), and an exchange transfer after the charge closed is not noticed (it is in the shop's wallet).
bool solBelongs(SolPayment p, StableCharge c, Set<String> references, {required bool pending}) {
  if (p.keys.contains(c.payAddress)) return true;
  final from = c.exchangeSlot;
  return pending &&
      from != null &&
      p.slot >= from &&
      !p.at.isAfter(c.expiresAt) &&
      p.keys.intersection(references).isEmpty;
}

/// One per app, next to StableFeed: polls every Solana charge the till may still be paid on, verifies each
/// transaction on all of its own nodes and credits the shared ledger (creditStable is idempotent per signature).
/// The relay's answer to a till's claim on a payment it verified (ReportSolanaPayment).
enum SolClaim {
  claimed, // this transfer is this charge's (and billed when the fee was not in it): credit it
  retry, // relay unreachable, not final there yet, or any other error: ask again on the next poll
  refused, // the transfer is another charge's, or the relay's nodes say it does not pay the shop: never credited
}

/// A claim's answer: when [kind] is claimed, the transfer the relay settled ([instruction]) and its [units].
class SolClaimAnswer {
  const SolClaimAnswer(this.kind, {this.instruction = '', this.units});
  final SolClaim kind;
  final String instruction;
  final BigInt? units;
}

class SolanaFeed {
  SolanaFeed(this.db, this.nodes, {required this.onError, required this.claim, required this.endExchange});
  final AppDb db;
  final List<SolReader> nodes;
  final void Function(String) onError;

  /// Claims a verified payment at the relay BEFORE it is credited: the relay hands each transfer to one charge only
  /// (across every till) and bills the fee-less ones. It never settles anything alone: the till verified it first.
  final Future<SolClaimAnswer> Function(String chargeId, String signature, String instruction) claim;

  /// Frees the relay's exchange lease of a charge that stopped taking payments (paid, closed, or "Encerrar"): the
  /// next exchange charge for that address may start at once. Retried each poll until it works; the relay also
  /// frees it by itself at full payment or expiry.
  final Future<void> Function(String chargeId) endExchange;
  final _ended = <String>{};

  final _done = <String>{}; // sig:chargeId pairs resolved for good (credited, failed tx, not this charge's)
  final _waiting = <String, DateTime>{}; // chargeId -> first time a payment to it was not verifiable yet
  final _reported = <String>{};

  /// Every signature that may pay [c], up to [upTo] when given: its reference and, in exchange mode, the shop's
  /// token accounts of the mint. Returns false when any of them could not be resolved yet.
  Future<bool> scan(StableCharge c, {int? upTo}) async {
    final shop = c.shop;
    if (shop == null) return false;
    final addresses = [c.payAddress];
    final pending = await db.paymentStatus(c.paymentId) == 'pending';
    // derived, not listed: exchanges pay the associated token account, known even before it exists
    if (pending && c.exchangeSlot != null) addresses.add(ataAddress(shop, c.tokenContract));
    // an offer stays this charge's whatever happens to the sale: an undecided one is shown until the operator
    // answers, a confirmed one is claimed and credited (change, or a late notice once the sale is closed)
    final sigs = <String>{...await db.openOfferSignatures(c.chargeId)};
    for (final a in addresses) {
      for (final n in nodes) {
        for (final s in await n.signatures(a, minSlot: c.startBlock)) {
          if (upTo == null || s.slot <= upTo) sigs.add(s.sig);
        }
      }
    }
    var complete = true;
    Set<String>? refs;
    for (final sig in sigs) {
      if (_done.contains('$sig:${c.chargeId}') || await db.hasStableTransfer('sol:$sig'))
        continue; // done, or credited the old way
      final p = await verifySolOnAll(nodes, sig: sig, shop: shop, mint: c.tokenContract);
      if (p == null) {
        complete = false;
        continue;
      }
      refs ??= await db.solanaReferences();
      final named = p.keys.contains(c.payAddress);
      final offer = named ? null : await db.solOfferState(sig, c.chargeId);
      if (p.credit > BigInt.zero && (offer != null || solBelongs(p, c, refs, pending: pending))) {
        if (!named) {
          // no reference: only the operator, who sees the customer's withdrawal, can say it is this sale's
          switch (offer) {
            case null:
              await db.offerSolana(sig, c.chargeId, p.credit, p.at);
              complete = false;
              continue;
            case 'offered':
              complete = false; // holds the close gate until the operator decides
              continue;
            case 'rejected':
              _done.add('$sig:${c.chargeId}');
              continue;
          }
        }
        // A charge may settle several transfers of one transaction: each is claimed by name and credited on its own.
        final instructions = solPaymentInstructions(
          p,
          shop: shop,
          mint: c.tokenContract,
          reference: named ? c.payAddress : null,
          known: refs,
        );
        if (instructions.isEmpty) {
          await db.noteStable(c.chargeId, 'não achei no balanço da transação a transferência para a loja: não conta');
        }
        var asking = false;
        for (final instruction in instructions) {
          if (_done.contains('$sig:$instruction:${c.chargeId}') ||
              await db.solanaSettled(c.chargeId, sig, instruction)) {
            continue;
          }
          final answer = await claim(c.chargeId, sig, instruction);
          switch (answer.kind) {
            case SolClaim.retry:
              asking = true; // holds the close gate until the relay answers
            case SolClaim.refused:
              _done.add('$sig:$instruction:${c.chargeId}');
              await db.noteStable(
                c.chargeId,
                'transferência recusada pelo relay (já usada em outra cobrança?): não conta',
              );
            case SolClaim.claimed:
              _done.add('$sig:$instruction:${c.chargeId}');
              // the relay settled the transfer it was asked for; the till credits its amount once its own nodes show it
              final units = answer.instruction == instruction
                  ? solClaimedUnits(p, instruction, answer.units ?? BigInt.zero, shop: shop, mint: c.tokenContract)
                  : null;
              if (units == null) {
                await db.noteStable(
                  c.chargeId,
                  'o relay indicou uma transferência que os nós deste caixa não confirmam: não conta',
                );
              } else {
                await db.creditStable(c.chargeId, 'sol:$sig:$instruction', units, p.slot, p.at);
              }
          }
        }
        if (asking) {
          complete = false;
          continue;
        }
      }
      _done.add('$sig:${c.chargeId}');
    }
    return complete;
  }

  /// The close gate (same rule as Polygon's scanBeforeClose): an agreed finalized slot whose time is past the
  /// expiry, and every signature up to it resolved on all nodes. A node that stays silent never closes it unpaid.
  Future<bool> ready(StableCharge c) async {
    try {
      await requireSolanaOnAll(nodes);
      final fin = await finalizedOnAllSol(nodes);
      if (fin == null || fin.$2.isBefore(c.expiresAt)) return false;
      return await scan(c, upTo: fin.$1);
    } on StableError {
      return false;
    }
  }

  /// One pass over the open (and recently expired) Solana charges; the operator is told once per charge when a
  /// payment stays unverifiable for over a minute.
  Future<void> poll() async {
    final now = DateTime.now();
    for (final c in await db.openSolanaCharges()) {
      if (c.exchangeSlot == null || _ended.contains(c.chargeId)) continue;
      if (await db.paymentStatus(c.paymentId) == 'pending' && now.isBefore(c.expiresAt)) continue;
      try {
        await endExchange(c.chargeId);
        _ended.add(c.chargeId);
      } catch (_) {
        break; // relay unreachable: next poll
      }
    }
    for (final c in await db.openSolanaCharges()) {
      try {
        if (await scan(c)) {
          _waiting.remove(c.chargeId);
          if (c.note == verifyingNote) await db.noteStable(c.chargeId, null);
          continue;
        }
        final since = _waiting.putIfAbsent(c.chargeId, DateTime.now);
        if (DateTime.now().difference(since) > const Duration(minutes: 1) && c.note == null) {
          await db.noteStable(c.chargeId, verifyingNote);
        }
      } catch (e) {
        if (_reported.add(c.chargeId)) onError('USDC/USDT Solana: cobrança ${c.chargeId}: $e');
      }
    }
  }
}

/// A relay Solana charge after [checkSolCharge]: everything the till did not choose itself was checked.
class SolCharge {
  SolCharge({required this.fee, required this.expiresAt, required this.payUrl});
  final BigInt fee; // the IBIRAPAY fee the customer's wallet shows as a second transfer (outside the shop ledger)
  final DateTime expiresAt;
  final String payUrl;
}

BigInt? _units(String s) => RegExp(r'^[0-9]{1,30}$').hasMatch(s) ? BigInt.parse(s) : null;

/// Refuses a relay answer that does not echo what the till chose (charge id, reference, coin, amount) or whose
/// fee, validity or Solana Pay URL is out of bounds. The shop's money cannot be redirected through these: the
/// till only counts what reaches the shop's own wallet, and the customer's wallet shows every transfer.
SolCharge checkSolCharge(
  CreateChargeResponse r, {
  required String chargeId,
  required String coin,
  required String reference,
  required BigInt units,
  required BigInt maxFee,
  required DateTime now,
  required String relayUrl,
}) {
  final t = solTokens[coin];
  if (t == null) throw StableError('moeda não suportada na Solana: $coin');
  if (r.network != 'solana') throw StableError('relay: rede errada (${r.network})');
  if (r.chargeId.toLowerCase() != chargeId.toLowerCase()) {
    throw StableError('relay: id de cobrança diferente do pedido');
  }
  if (r.tokenContract != t.mint) throw StableError('relay: mint do token diferente');
  if (r.payAddress != reference) throw StableError('relay: referência diferente da pedida');
  final got = _units(r.units), fee = _units(r.feeUnits), total = _units(r.totalUnits);
  if (got == null || fee == null || total == null) throw StableError('relay: valores inválidos');
  if (got != units) throw StableError('relay: valor diferente do pedido');
  if (total != units + fee) throw StableError('relay: total diferente de valor + taxa');
  if (fee > maxFee) throw StableError('relay: taxa acima do limite (stable.max_fee_cents)');
  final expires = DateTime.tryParse(r.expiresAt);
  if (expires == null || !expires.isAfter(now) || expires.isAfter(now.add(maxChargeTtl))) {
    throw StableError('relay: validade da cobrança inválida');
  }
  final url = Uri.tryParse(r.payUrl);
  final relay = Uri.tryParse(relayUrl);
  if (url == null ||
      url.scheme != 'https' ||
      url.host.isEmpty ||
      url.userInfo.isNotEmpty ||
      url.hasQuery ||
      url.hasFragment ||
      !url.path.endsWith('/sol/tx/${chargeId.toLowerCase()}')) {
    throw StableError('relay: link Solana Pay inválido');
  }
  // H-2 (firetest 2026-11-06): the QR the customer scans must point at the relay this till itself talks to.
  // A MITM with a fake CA could otherwise hand back https://evil.tld/sol/tx/<id>: the till would not credit it,
  // but the customer pays the attacker at the counter while the shop shows pending. The whole https origin counts,
  // effective port included: the live pay page is served by the relay on its own :7443 (the probe of 2026-11-07
  // found 443 closed) - a same-host different-port answer is a different server.
  int? effPort(Uri u) {
    if (!u.hasPort) return 443; // https://x and https://x:443 are ONE origin
    try {
      return u.port;
    } on FormatException {
      return null; // https://x:abc/ is not a port, not our relay
    }
  }

  final payPort = effPort(url), relayPort = relay == null ? null : effPort(relay);
  if (relay == null ||
      relay.scheme != 'https' ||
      relay.host.isEmpty ||
      payPort == null ||
      relayPort == null ||
      url.host.toLowerCase() != relay.host.toLowerCase() ||
      payPort != relayPort) {
    throw StableError('relay: link Solana Pay de outro servidor');
  }
  return SolCharge(fee: fee, expiresAt: expires, payUrl: r.payUrl);
}
