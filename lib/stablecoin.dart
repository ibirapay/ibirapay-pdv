import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

import 'ca_trust.dart';
import 'gen/pdv.pb.dart';
import 'lightning.dart' show readCapped;

class StableError implements Exception {
  StableError(this.message);

  final String message;

  @override
  String toString() => message;
}

class TokenTransfer {
  TokenTransfer({
    required this.txHash,
    required this.logIndex,
    required this.blockNumber,
    required this.blockHash,
    required this.from,
    required this.value,
  });

  final String txHash;
  final int logIndex;
  final int blockNumber;
  final String blockHash;
  final String from;
  final BigInt value;
}

const _transferTopic = '0xddf252ad1be2c89b69c2b068fc378daa952ba7f163c4a11628f55a4df523b3ef';
const polygonChainId = 137;
// ponytail: fixed BRL band per token; widen if BRL moves past it (fails closed meanwhile).
const _minRateE6 = 500000, _maxRateE6 = 50000000;

int parseUsdBrlE6(String json, String field) {
  if (field != 'usdt_in_brl' && field != 'usdc_in_brl') throw StableError('campo de cotação inválido');
  late Map<String, dynamic> payload;
  try {
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, dynamic>) throw const FormatException();
    payload = decoded;
  } catch (_) {
    throw StableError('cotação inválida');
  }
  final age = payload['cache_age_seconds'];
  if (age is! num || age < 0) throw StableError('cotação inválida');
  if (age > 900) throw StableError('cotação desatualizada');
  final rate = payload[field];
  if (rate is! num || rate <= 0) throw StableError('cotação inválida');
  // Floored to 1e-6: a lower rate asks more units and credits fewer cents, never shorting the shop.
  final scaled = _decimalScaled(rate.toString(), 6);
  if (scaled < BigInt.from(_minRateE6) || scaled > BigInt.from(_maxRateE6)) throw StableError('cotação fora da faixa');
  return scaled.toInt();
}

BigInt unitsFor(int cents, int rateE6, {int decimals = 6}) {
  if (cents <= 0 || rateE6 <= 0 || decimals < 0) throw StableError('valor inválido');
  final numerator = BigInt.from(cents) * _pow10(decimals + 4);
  final denominator = BigInt.from(rateE6);
  return (numerator + denominator - BigInt.one) ~/ denominator;
}

int centsFor(BigInt units, int rateE6, {int decimals = 6}) {
  if (units < BigInt.zero || rateE6 <= 0 || decimals < 0) throw StableError('valor inválido');
  final cents = units * BigInt.from(rateE6) ~/ _pow10(decimals + 4);
  if (cents > BigInt.from(0x7fffffffffffffff)) throw StableError('valor fora do limite');
  return cents.toInt();
}

/// Per-sale BitGo ForwarderV4 clone (pdv-contracts docs/ADDRESSING.md): [factory] is BitGo's
/// ForwarderFactoryV4 and [splitter] the ChargeSplitter that is both parent and fee address.
String forwarderAddress({
  required String factory,
  required String implementation,
  required String splitter,
  required String token,
  required String shop,
  required Uint8List chargeId,
  required BigInt fee,
}) {
  if (chargeId.length != 32 || fee < BigInt.zero || fee >= (BigInt.one << 256)) {
    throw StableError('parâmetros do encaminhador inválidos');
  }
  final implementationBytes = _addressBytes(implementation), splitterBytes = _addressBytes(splitter);
  final encoded = Uint8List(32 * 4)
    ..setRange(12, 32, _addressBytes(token))
    ..setRange(44, 64, _addressBytes(shop))
    ..setRange(64, 96, chargeId)
    ..setRange(96, 128, _bigIntBytes(fee, 32));
  // BitGo's factory re-salts with (parent, feeAddress): both are the splitter.
  final salt = _keccak(Uint8List.fromList([...splitterBytes, ...splitterBytes, ..._keccak(encoded)]));
  final initCode = Uint8List.fromList([
    ..._hexBytes('3d602d80600a3d3981f3363d3d373d3d3d363d73'),
    ...implementationBytes,
    ..._hexBytes('5af43d82803e903d91602b57fd5bf3'),
  ]);
  return create2Address(factory: factory, salt: salt, initCode: initCode);
}

String create2Address({required String factory, required Uint8List salt, required Uint8List initCode}) {
  if (salt.length != 32) throw StableError('salt CREATE2 inválido');
  final hash = _keccak(Uint8List.fromList([0xff, ..._addressBytes(factory), ...salt, ..._keccak(initCode)]));
  return _checksumAddress(_hex(Uint8List.sublistView(hash, 12)));
}

/// [rpcChainId] = `eth_chainId` of the SAME provider that returned the receipt: forwarder addresses are
/// identical on every chain, so a receipt from another chain must never count.
List<TokenTransfer> verifiedTransfers(
  String receiptJson, {
  required String txHash,
  required int rpcChainId,
  required String token,
  required String to,
}) {
  if (rpcChainId != polygonChainId) throw StableError('rede errada');
  if (!_isWord(txHash)) throw StableError('hash inválido');
  final wantHash = txHash.toLowerCase();
  late Map<String, dynamic> receipt;
  try {
    final decoded = jsonDecode(receiptJson);
    if (decoded is! Map<String, dynamic>) throw const FormatException();
    receipt = decoded;
  } catch (_) {
    throw StableError('recibo inválido');
  }
  if (receipt['status'] != '0x1') throw StableError('transação falhou');
  final tokenLower = '0x${_normalizedAddress(token)}';
  final toLower = _normalizedAddress(to);
  final logs = receipt['logs'];
  if (logs is! List) throw StableError('recibo inválido');
  final transfers = <TokenTransfer>[];
  for (final item in logs) {
    if (item is! Map<String, dynamic> || item['removed'] == true) continue;
    final address = item['address'];
    final topics = item['topics'];
    if (address is! String || address.toLowerCase() != tokenLower || topics is! List || topics.length != 3) continue;
    if (topics[0] is! String || (topics[0] as String).toLowerCase() != _transferTopic) continue;
    if (topics[2] is! String || !_topicAddressEquals(topics[2] as String, toLower)) continue;
    try {
      final fromTopic = topics[1] as String;
      final data = item['data'] as String;
      final from = _topicAddress(fromTopic);
      if (!_isWord(data)) throw const FormatException();
      final logTx = ((item['transactionHash'] ?? receipt['transactionHash']) as String).toLowerCase();
      final blockHash = ((item['blockHash'] ?? receipt['blockHash']) as String).toLowerCase();
      if (logTx != wantHash || !_isWord(blockHash)) throw const FormatException();
      transfers.add(
        TokenTransfer(
          txHash: logTx,
          logIndex: _hexInt(item['logIndex']),
          blockNumber: _hexInt(item['blockNumber'] ?? receipt['blockNumber']),
          blockHash: blockHash,
          from: _checksumAddress(from),
          value: BigInt.parse(data.substring(2), radix: 16),
        ),
      );
    } catch (_) {
      throw StableError('recibo inválido');
    }
  }
  return transfers;
}

bool isFinal(int blockNumber, int finalizedBlockNumber) => blockNumber <= finalizedBlockNumber;

/// Polygon contracts this till pays through (pdv-contracts deployments/137.json). The relay's answer
/// must name exactly these: a relay that swaps any of them never gets a QR on screen.
const polygonFactory = '0x1CBBB64c65576BDa4B44B1129C87fa7DeFdCb4D7';
const polygonImplementation = '0x6C983e032d76177cB6248D17D6093ae0fbe52f28';
const polygonSplitter = '0x3F5D899ba6454d07945FCC0A08d138C9dB42090f';

/// Relay token symbol -> contract, rate field, decimals and the name customers know it by.
const stableTokens = {
  'USDT0': (contract: '0xc2132D05D31c914a87C6611C10748AEb04B58e8F', field: 'usdt_in_brl', decimals: 6, label: 'USDT'),
  'USDC': (contract: '0x3c499c542cEF5E3811e1192ce70d8cC03d5c3359', field: 'usdc_in_brl', decimals: 6, label: 'USDC'),
};

/// The longest charge validity the till accepts from the relay.
const maxChargeTtl = Duration(hours: 1);

/// A relay charge after [checkCharge]: every field here was checked or recomputed by the till.
class CheckedCharge {
  CheckedCharge({
    required this.chargeId,
    required this.token,
    required this.tokenContract,
    required this.payAddress,
    required this.units,
    required this.fee,
    required this.total,
    required this.expiresAt,
  });

  final String chargeId, token, tokenContract, payAddress;
  final BigInt units, fee, total;
  final DateTime expiresAt;
}

/// Refuses a relay answer that does not match what the till asked for and the pinned contracts, and
/// recomputes the pay address itself: the relay can never redirect the customer's money.
CheckedCharge checkCharge(
  CreateChargeResponse r, {
  required String chargeId,
  required String token,
  required String shop,
  required BigInt units,
  required BigInt maxFee,
  required DateTime now,
}) {
  final t = stableTokens[token];
  if (t == null) throw StableError('token não suportado: $token');
  if (r.chainId.toInt() != polygonChainId) throw StableError('relay: rede errada (${r.chainId})');
  if (!_sameAddress(r.bitgoFactory, polygonFactory) ||
      !_sameAddress(r.implementation, polygonImplementation) ||
      !_sameAddress(r.splitter, polygonSplitter)) {
    throw StableError('relay: contratos diferentes dos fixados no app');
  }
  if (!_sameAddress(r.tokenContract, t.contract)) throw StableError('relay: contrato do token diferente');
  final got = _decimalUnits(r.units), fee = _decimalUnits(r.feeUnits), total = _decimalUnits(r.totalUnits);
  if (got == null || fee == null || total == null) throw StableError('relay: valores inválidos');
  if (got != units) throw StableError('relay: valor diferente do pedido');
  if (total != units + fee) throw StableError('relay: total diferente de valor + taxa');
  if (fee > maxFee) throw StableError('relay: taxa de rede acima do limite (stable.max_fee_cents)');
  final expires = DateTime.tryParse(r.expiresAt);
  if (expires == null || !expires.isAfter(now) || expires.isAfter(now.add(maxChargeTtl))) {
    throw StableError('relay: validade da cobrança inválida');
  }
  final id = _uuidBytes(r.chargeId);
  if (id == null) throw StableError('relay: id de cobrança inválido');
  // the till chose the id: a relay can neither reuse a paid charge nor give one charge to two tills
  if (r.chargeId.toLowerCase() != chargeId.toLowerCase()) {
    throw StableError('relay: id de cobrança diferente do pedido');
  }
  final pay = forwarderAddress(
    factory: polygonFactory,
    implementation: polygonImplementation,
    splitter: polygonSplitter,
    token: t.contract,
    shop: shop,
    chargeId: Uint8List(32)..setRange(16, 32, id), // the relay's charge_id_word: UUID in the low 16 bytes
    fee: fee,
  );
  if (!_sameAddress(r.payAddress, pay)) throw StableError('relay: endereço de pagamento não confere');
  return CheckedCharge(
    chargeId: r.chargeId.toLowerCase(),
    token: token,
    tokenContract: t.contract,
    payAddress: pay,
    units: units,
    fee: fee,
    total: total,
    expiresAt: expires,
  );
}

/// A random version-4 UUID from the OS CSPRNG: the charge id the till asks the relay to use.
String newChargeId() {
  final rng = Random.secure();
  final b = Uint8List.fromList(List.generate(16, (_) => rng.nextInt(256)));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = _hex(b);
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
}

/// [units] raised so it ends on a multiple of [step]: exchanges often send only 2 decimals, and a
/// customer who cannot type the exact total would pay short.
BigInt roundUpTo(BigInt units, BigInt step) => (units + step - BigInt.one) ~/ step * step;

/// pt-BR amount of token units, trailing zeros dropped (at least 2 decimals): 5030000 -> "5,03".
String fmtUnits(BigInt units, {int decimals = 6}) {
  final scale = _pow10(decimals);
  var frac = (units % scale).toString().padLeft(decimals, '0');
  while (frac.length > 2 && frac.endsWith('0')) {
    frac = frac.substring(0, frac.length - 1);
  }
  return '${units ~/ scale},$frac';
}

/// True for a non-zero address in its EIP-55 checksum form (what `stable.shop_address` must hold).
bool isChecksumAddress(String address) {
  if (!RegExp(r'^0x[0-9a-fA-F]{40}$').hasMatch(address) ||
      BigInt.parse(address.substring(2), radix: 16) == BigInt.zero) {
    return false;
  }
  return _checksumAddress(address.substring(2).toLowerCase()) == address;
}

bool sameAddress(String a, String b) => _sameAddress(a, b);

/// What the till reads from a Polygon node to verify a transfer itself.
abstract class ChainReader {
  Future<int> chainId();
  Future<String?> receipt(String txHash); // raw JSON of the receipt, null while unknown
  Future<int> finalizedBlock();
  Future<int> latestBlock();
  Future<({String hash, int timestamp})?> blockAt(int number);

  /// Every ERC-20 Transfer of [token] to [to] in blocks [from]..[toBlock], as (tx hash, log index).
  Future<List<(String, int)>> transferLogs(String token, String to, int from, int toBlock);

  /// ERC-20 balance of [holder] at the latest block.
  Future<BigInt> tokenBalance(String token, String holder);

  /// ChargeSplitter.feePaid([forwarder]) at the latest block: the first flush (which takes the fee) happened.
  Future<bool> feePaid(String forwarder);
}

/// Every node must be on Polygon: two nodes of another chain agree with each other just as well.
Future<void> requirePolygonOnAll(List<ChainReader> chains) async {
  if (chains.isEmpty) throw StableError('nenhum nó Polygon configurado');
  for (final c in chains) {
    final id = await c.chainId();
    if (id != polygonChainId) throw StableError('nó Polygon em outra rede ($id)');
  }
}

/// The chain shows, final and canonical, that this transfer is not what the relay said (failed tx, no such log,
/// other token or recipient): retrying will not change it.
class TransferRejected extends StableError {
  TransferRejected(super.message);
}

/// The transfer of [token] to [payAddress] at ([txHash], [logIndex]) once its receipt is final and canonical on
/// Polygon, read from [chain] alone (chain id, receipt, finalized head and block hash from one provider).
/// Null = not final yet, or the node's receipt is not on its canonical chain (retry later). Throws
/// [TransferRejected] when the final receipt does not show that transfer; any other error is transient.
Future<TokenTransfer?> verifyEvent(
  ChainReader chain, {
  required String txHash,
  required int logIndex,
  required String token,
  required String payAddress,
}) async {
  if (!_isWord(txHash) || logIndex < 0) throw TransferRejected('evento do relay inválido');
  final chainId = await chain.chainId();
  if (chainId != polygonChainId) throw StableError('nó Polygon em outra rede ($chainId)');
  final receipt = await chain.receipt(txHash);
  if (receipt == null) return null;
  final (number, hash) = _receiptBlock(receipt);
  if (!isFinal(number, await chain.finalizedBlock())) return null;
  final canonical = await chain.blockAt(number);
  if (canonical == null || canonical.hash.toLowerCase() != hash) return null; // a stale fork's receipt: ask again
  // final and canonical: from here on a mismatch is the chain's answer, not a timing issue
  List<TokenTransfer> transfers;
  try {
    transfers = verifiedTransfers(receipt, txHash: txHash, rpcChainId: chainId, token: token, to: payAddress);
  } on StableError catch (e) {
    throw TransferRejected(e.message);
  }
  final t = transfers.where((x) => x.logIndex == logIndex).firstOrNull;
  if (t == null) throw TransferRejected('transferência não está no recibo');
  return t;
}

/// [verifyEvent] on EVERY node: the transfer counts only when all of them show it final, canonical and
/// identical (value, block, block hash). All reject = rejected; any not final = null; nodes that disagree throw
/// a transient [StableError] (retried, never credited).
Future<TokenTransfer?> verifyEventOnAll(
  List<ChainReader> chains, {
  required String txHash,
  required int logIndex,
  required String token,
  required String payAddress,
}) async {
  if (chains.isEmpty) throw StableError('nenhum nó Polygon configurado');
  final seen = <TokenTransfer>[];
  var rejected = 0, notYet = false;
  String? why;
  for (final chain in chains) {
    try {
      final t = await verifyEvent(chain, txHash: txHash, logIndex: logIndex, token: token, payAddress: payAddress);
      if (t == null) {
        notYet = true;
      } else {
        seen.add(t);
      }
    } on TransferRejected catch (e) {
      rejected++;
      why = e.message;
    }
  }
  if (rejected == chains.length) throw TransferRejected(why ?? 'transferência recusada');
  if (rejected > 0 && seen.isNotEmpty) throw StableError('os nós Polygon discordam sobre $txHash');
  if (notYet) return null;
  final first = seen.first;
  for (final t in seen.skip(1)) {
    if (t.value != first.value || t.blockNumber != first.blockNumber || t.blockHash != first.blockHash) {
      throw StableError('os nós Polygon discordam sobre $txHash');
    }
  }
  return first;
}

/// The heads of [chains] may differ by at most this many blocks (~1 min) when a charge is created.
const maxHeadSkew = 30;

/// One past the LOWEST finalized block among [chains], once every node shows the same block at that height; read
/// after the charge was checked and before its QR exists. A node reporting a too-high head cannot push the fence
/// up (which would refuse a real payment), and a lagging node is refused beyond [maxHeadSkew]. Second line of
/// defense: a fresh till-chosen charge id already gives an address with no history.
Future<int> startBlockOnAll(List<ChainReader> chains) async {
  await requirePolygonOnAll(chains);
  // FINALIZED heads: a latest block can be reorged, and a payment in its replacement must still count
  final heads = [for (final c in chains) await c.finalizedBlock()];
  final low = heads.reduce((a, b) => a < b ? a : b), high = heads.reduce((a, b) => a > b ? a : b);
  if (high - low > maxHeadSkew) throw StableError('nós Polygon desencontrados ($low..$high): tente de novo');
  String? hash;
  for (final c in chains) {
    final b = await c.blockAt(low);
    if (b == null || (hash != null && b.hash.toLowerCase() != hash)) {
      throw StableError('nós Polygon discordam no bloco $low: tente de novo');
    }
    hash = b.hash.toLowerCase();
  }
  return low + 1;
}

/// Time of [block] once every node shows the SAME block there (same hash, same timestamp; [hash] too when
/// given): null while one does not know it or they disagree, so one node can never fake a block's time.
Future<DateTime?> blockTimeOnAll(List<ChainReader> chains, int block, {String? hash}) async {
  if (chains.isEmpty) return null;
  String? seenHash = hash?.toLowerCase();
  int? seenTime;
  for (final c in chains) {
    final b = await c.blockAt(block);
    if (b == null) return null;
    final h = b.hash.toLowerCase();
    if ((seenHash != null && h != seenHash) || (seenTime != null && b.timestamp != seenTime)) return null;
    seenHash = h;
    seenTime = b.timestamp;
  }
  return DateTime.fromMillisecondsSinceEpoch(seenTime! * 1000, isUtc: true);
}

/// The lowest finalized block among [chains].
Future<int> finalizedOnAll(List<ChainReader> chains) async {
  if (chains.isEmpty) throw StableError('nenhum nó Polygon configurado');
  final heads = [for (final c in chains) await c.finalizedBlock()];
  return heads.reduce((a, b) => a < b ? a : b);
}

(int, String) _receiptBlock(String receiptJson) {
  try {
    final r = jsonDecode(receiptJson) as Map<String, dynamic>;
    final hash = (r['blockHash'] as String).toLowerCase();
    if (!_isWord(hash)) throw const FormatException();
    return (_hexInt(r['blockNumber']), hash);
  } catch (_) {
    throw StableError('recibo inválido');
  }
}

// ponytail: the relay limits requests per IP (several tills behind one shop router share it): a burst of checks waits out
// 429 a few times, then says so. A busier shop needs a higher limit on the relay, not another provider on the till.
const rpcAttempts = 3;

/// The relay's own refusal code (METHOD_NOT_ALLOWED, LOGS_RANGE, RPC_UPSTREAM_400...) out of a non-200 body, as
/// " (CODE)"; empty for any other body, so no upstream text or URL can ever reach a message.
String relayCode(String body) {
  try {
    final e = (jsonDecode(body) as Map<String, dynamic>)['error'];
    final code = e is Map ? e['message'] : null;
    return code is String && RegExp(r'^[A-Z][A-Z0-9_]{2,39}$').hasMatch(code) ? ' ($code)' : '';
  } catch (_) {
    return '';
  }
}

/// The pause before retrying a rate-limited node: its Retry-After (seconds) when it gives one, else 1 s, then 2 s.
/// Capped at 5 s, because a sale waits for the answer.
Duration rpcRetryDelay(int attempt, String? retryAfter) {
  final asked = int.tryParse(retryAfter ?? '');
  final seconds = asked ?? (1 << (attempt - 1));
  return Duration(seconds: seconds < 1 ? 1 : (seconds > 5 ? 5 : seconds));
}

/// JSON-RPC to the till's Polygon endpoint (setting `polygon.rpc`, by default the IBIRAPAY relay rpc.pagcoin.org).
/// It asks only that endpoint: a refusal or an outage is an error here, never a reason to try another host.
class PolygonRpc implements ChainReader {
  PolygonRpc(String url) : _url = Uri.parse(url), _http = HttpClient()..connectionTimeout = const Duration(seconds: 5) {
    // plain http only to this machine (tests); a node URL elsewhere may carry a key and must be https
    final loopback = _url.host == '127.0.0.1' || _url.host == 'localhost' || _url.host == '::1';
    if (_url.host.isEmpty || !(_url.scheme == 'https' || (_url.scheme == 'http' && loopback))) {
      throw StableError('polygon.rpc precisa ser https://');
    }
  }

  final Uri _url;
  final HttpClient _http;

  Future<dynamic> _call(String method, List<Object> params) async {
    for (var attempt = 1;; attempt++) {
      try {
        final req = await _http.postUrl(_url);
        req.headers.contentType = ContentType.json;
        req.write(jsonEncode({'jsonrpc': '2.0', 'id': 1, 'method': method, 'params': params}));
        final res = await req.close().timeout(const Duration(seconds: 15));
        final body = await res.transform(utf8.decoder).join();
        if (res.statusCode == 429) {
          // a public node rate-limits a burst of checks: wait as it asks, a few times, then say so
          if (attempt >= rpcAttempts) {
            throw StableError('RPC Polygon: nó com limite de requisições (429) após $attempt tentativas');
          }
          await Future<void>.delayed(rpcRetryDelay(attempt, res.headers.value('retry-after')));
          continue;
        }
        if (res.statusCode != 200) throw StableError('RPC Polygon respondeu ${res.statusCode}${relayCode(body)}');
        final m = jsonDecode(body);
        if (m is! Map<String, dynamic>) throw StableError('RPC Polygon: resposta inválida');
        if (m['error'] != null) {
          // the node's own definitive answer (a revert, a bad filter): its code, never its text
          final c = m['error'] is Map ? (m['error'] as Map)['code'] : null;
          throw StableError('RPC Polygon: erro em $method${c is int ? ' (código $c)' : ''}');
        }
        return m['result'];
      } on StableError {
        rethrow;
      } catch (e) {
        // never the URL: a node URL may carry an API key
        throw StableError('RPC Polygon indisponível (${e.runtimeType})');
      }
    }
  }

  @override
  Future<int> chainId() async => _rpcInt(await _call('eth_chainId', []));

  @override
  Future<String?> receipt(String txHash) async {
    final r = await _call('eth_getTransactionReceipt', [txHash]);
    return r == null ? null : jsonEncode(r);
  }

  @override
  Future<int> finalizedBlock() async {
    final b = await _call('eth_getBlockByNumber', ['finalized', false]);
    if (b is! Map<String, dynamic>) throw StableError('RPC Polygon sem bloco finalizado');
    return _rpcInt(b['number']);
  }

  @override
  Future<int> latestBlock() async => _rpcInt(await _call('eth_blockNumber', []));

  @override
  Future<bool> feePaid(String forwarder) async {
    final data = '0x1a561d7d${_normalizedAddress(forwarder).padLeft(64, '0')}'; // feePaid(address)
    final r = await _call('eth_call', [
      {'to': polygonSplitter, 'data': data},
      'latest',
    ]);
    if (r is! String || !_isWord(r)) throw StableError('RPC Polygon: feePaid inválido');
    final v = BigInt.parse(r.substring(2), radix: 16);
    if (v > BigInt.one) throw StableError('RPC Polygon: feePaid inválido');
    return v == BigInt.one;
  }

  @override
  Future<BigInt> tokenBalance(String token, String holder) async {
    final data = '0x70a08231${_normalizedAddress(holder).padLeft(64, '0')}'; // balanceOf(address)
    final r = await _call('eth_call', [
      {'to': token, 'data': data},
      'latest',
    ]);
    if (r is! String || !_isWord(r)) throw StableError('RPC Polygon: saldo inválido');
    return BigInt.parse(r.substring(2), radix: 16);
  }

  @override
  Future<List<(String, int)>> transferLogs(String token, String to, int from, int toBlock) async {
    final out = <(String, int)>[];
    final recipient = '0x${_normalizedAddress(to).padLeft(64, '0')}';
    for (var start = from; start <= toBlock; start += 2000) {
      final end = start + 1999 < toBlock ? start + 1999 : toBlock; // public nodes cap the range
      final logs = await _call('eth_getLogs', [
        {
          'fromBlock': '0x${start.toRadixString(16)}',
          'toBlock': '0x${end.toRadixString(16)}',
          'address': token,
          'topics': [_transferTopic, null, recipient],
        },
      ]);
      if (logs is! List) throw StableError('RPC Polygon: logs inválidos');
      for (final l in logs) {
        if (l is! Map<String, dynamic> || l['removed'] == true) continue;
        final tx = l['transactionHash'];
        if (tx is! String || !_isWord(tx)) throw StableError('RPC Polygon: log inválido');
        out.add((tx.toLowerCase(), _rpcInt(l['logIndex'])));
      }
    }
    return out;
  }

  @override
  Future<({String hash, int timestamp})?> blockAt(int number) async {
    final b = await _call('eth_getBlockByNumber', ['0x${number.toRadixString(16)}', false]);
    if (b is! Map<String, dynamic>) return null;
    final h = b['hash'];
    if (h is! String || !_isWord(h)) return null;
    return (hash: h, timestamp: _rpcInt(b['timestamp']));
  }

  void close() => _http.close(force: true);
}

/// USDT/USDC in BRL x 1e6 from our own quote proxy. Fail closed: no quote = no charge.
Future<int> fetchStableBrlE6(String field) async {
  // H-1 (firetest 2026-11-06): a fake-CA proxy answering this feed could price the sale wrong; the quote proxy is
  // ours (ibirapay.com), so its client trusts only the CAs in httpCaTrust, not the OS store.
  final http = HttpClient(context: httpCaTrust())..connectionTimeout = const Duration(seconds: 5);
  try {
    final res = await (await http.getUrl(Uri.parse('https://ibirapay.com/api/crypto/rates')))
        .close()
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw StableError('cotação indisponível (HTTP ${res.statusCode})');
    // the quote proxy gets the same bounded read as the Lightning nodes: no unbounded body, and a stalled one ends
    return parseUsdBrlE6(await readCapped(res, max: 1 << 20), field);
  } on StableError {
    rethrow;
  } catch (e) {
    throw StableError('cotação indisponível ($e)');
  } finally {
    http.close();
  }
}

int _rpcInt(dynamic value) {
  try {
    return _hexInt(value);
  } catch (_) {
    throw StableError('RPC Polygon: número inválido');
  }
}

bool _sameAddress(String a, String b) {
  try {
    return _normalizedAddress(a) == _normalizedAddress(b);
  } on StableError {
    return false;
  }
}

BigInt? _decimalUnits(String s) => RegExp(r'^\d{1,78}$').hasMatch(s) ? BigInt.parse(s) : null;

Uint8List? _uuidBytes(String id) {
  if (!RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$').hasMatch(id)) {
    return null;
  }
  return _hexBytes(id.replaceAll('-', ''));
}

BigInt _decimalScaled(String source, int scale) {
  final match = RegExp(r'^(-?)(\d+)(?:\.(\d+))?(?:[eE]([+-]?\d+))?$').firstMatch(source);
  if (match == null) throw StableError('cotação inválida');
  final negative = match[1] == '-';
  final fraction = match[3] ?? '';
  final digits = BigInt.parse('${match[2]}$fraction');
  final exponent = int.tryParse(match[4] ?? '0');
  if (exponent == null || exponent.abs() > 1000) throw StableError('cotação inválida');
  final shift = scale + exponent - fraction.length;
  BigInt rounded;
  if (shift >= 0) {
    rounded = digits * _pow10(shift);
  } else {
    final divisor = _pow10(-shift);
    rounded = digits ~/ divisor; // floor (only rates come through here)
  }
  return negative ? -rounded : rounded;
}

BigInt _pow10(int exponent) => BigInt.from(10).pow(exponent);

bool _topicAddressEquals(String topic, String address) {
  try {
    return _topicAddress(topic) == address;
  } catch (_) {
    return false;
  }
}

String _topicAddress(String topic) {
  if (!_isWord(topic) || topic.substring(2, 26) != '000000000000000000000000') throw const FormatException();
  return topic.substring(26).toLowerCase();
}

bool _isWord(String value) => RegExp(r'^0x[0-9a-fA-F]{64}$').hasMatch(value);

int _hexInt(dynamic value) {
  if (value is! String || !RegExp(r'^0x[0-9a-fA-F]+$').hasMatch(value)) throw const FormatException();
  return int.parse(value.substring(2), radix: 16);
}

String _normalizedAddress(String address) => _hex(_addressBytes(address));

Uint8List _addressBytes(String address) {
  final source = address.startsWith('0x') ? address.substring(2) : address;
  if (!RegExp(r'^[0-9a-fA-F]{40}$').hasMatch(source)) throw StableError('endereço inválido');
  return _hexBytes(source);
}

Uint8List _bigIntBytes(BigInt value, int length) => _hexBytes(value.toRadixString(16).padLeft(length * 2, '0'));

Uint8List _hexBytes(String source) =>
    Uint8List.fromList([for (var i = 0; i < source.length; i += 2) int.parse(source.substring(i, i + 2), radix: 16)]);

Uint8List _keccak(Uint8List data) => KeccakDigest(256).process(data);

String _checksumAddress(String lowercase) {
  final hash = _hex(_keccak(Uint8List.fromList(ascii.encode(lowercase))));
  final out = StringBuffer('0x');
  for (var i = 0; i < lowercase.length; i++) {
    final ch = lowercase[i];
    out.write(int.parse(hash[i], radix: 16) >= 8 ? ch.toUpperCase() : ch);
  }
  return out.toString();
}

String _hex(Uint8List bytes) => bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
