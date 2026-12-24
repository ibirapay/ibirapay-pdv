// USDT/USDC on Polygon through the IBIRAPAY relay (exchange path): the relay hands out per-sale forwarder
// addresses and says "look at this tx"; the till checks every answer and every transfer itself.
import 'dart:async';

import 'package:grpc/grpc.dart';

import 'db.dart';
import 'gen/pdv.pbgrpc.dart';
import 'identity.dart';
import 'relay_trust.dart';
import 'secret_store.dart';
import 'solana.dart';
import 'stablecoin.dart';

/// gRPC client of the relay, authenticated with the shop's `pdvk_` key (read from a file, header only).
/// What a relay refusal means for the owner. A key that may only sync is the one an activation makes, until the owner releases
/// payments; the relay's own English text would send him nowhere.
String relayProblem(GrpcError e) {
  final m = e.message ?? e.codeName;
  if (e.code == StatusCode.permissionDenied && m.contains('can only sync')) {
    return 'USDT/USDC ainda não liberado: o dono libera os pagamentos em Ajustes > Painel da loja > Liberar pagamentos';
  }
  return 'relay: $m';
}

class RelayClient {
  RelayClient._(this._channel, this._auth, this.bearerHash) : _stub = PdvRelayClient(_channel);

  factory RelayClient.fromSettings(String url, String key) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw StableError('relay.url precisa ser https://host:porta');
    }
    if (!RegExp(r'^pdvk_[A-Za-z0-9_-]+$').hasMatch(key)) throw StableError('a chave do relay não é uma pdvk_');
    final channel = ClientChannel(
      uri.host,
      port: uri.hasPort ? uri.port : 443,
      options: ChannelOptions(
        credentials: relayCredentials,
        connectTimeout: Duration(seconds: 10),
        // a dead connection (Wi-Fi drop) errors out instead of looking like a quiet stream
        keepAlive: ClientKeepAliveOptions(pingInterval: Duration(seconds: 15), timeout: Duration(seconds: 10)),
      ),
    );
    return RelayClient._(channel, CallOptions(metadata: {'authorization': 'Bearer $key'}), sha256HexOfText(key));
  }

  /// A client with NO key: for the one call that needs none (Enroll, where the activation code is the credential).
  factory RelayClient.anonymous(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw StableError('relay.url precisa ser https://host:porta');
    }
    final channel = ClientChannel(
      uri.host,
      port: uri.hasPort ? uri.port : 443,
      options: ChannelOptions(credentials: relayCredentials, connectTimeout: const Duration(seconds: 10)),
    );
    return RelayClient._(channel, CallOptions(), '');
  }

  /// Turns the activation code into this device's relay key, sealed to its key. GrpcError passes through.
  Future<EnrollResponse> enroll(EnrollRequest r) =>
      _stub.enroll(r, options: _auth.mergedWith(CallOptions(timeout: const Duration(seconds: 20))));

  final ClientChannel _channel;
  final CallOptions _auth;

  /// sha256 of the key in hex: part of everything a device signs, so a proof cannot move to another key.
  final String bearerHash;
  final PdvRelayClient _stub;

  Future<CreateChargeResponse> createCharge(CreateChargeRequest r) async {
    try {
      return await _stub.createCharge(r, options: _auth.mergedWith(CallOptions(timeout: const Duration(seconds: 20))));
    } on GrpcError catch (e) {
      throw StableError(relayProblem(e));
    }
  }

  /// DePix Pix (depix.dart): the relay holds the Eulen credential and the idempotency the provider lacks.
  /// The GrpcError passes through UNCHANGED: DepixProvider turns it into the operator's message, and the
  /// relay's codes (ALREADY_EXISTS, ABORTED, FAILED_PRECONDITION) each mean something specific there.
  Future<CreateDepixDepositResponse> createDepixDeposit(CreateDepixDepositRequest r) =>
      _stub.createDepixDeposit(r, options: _auth.mergedWith(CallOptions(timeout: const Duration(seconds: 25))));

  Future<GetDepixDepositStatusResponse> getDepixDepositStatus(GetDepixDepositStatusRequest r) =>
      _stub.getDepixDepositStatus(r, options: _auth.mergedWith(CallOptions(timeout: const Duration(seconds: 20))));

  /// What the relay observed about this shop's paid DePix deposits (migration 0029). No body: the key
  /// already says which shop is asking, and the answer is its own picture. A paid DePix can be reverted
  /// by MED for ~90 days, long after this till stopped polling the sale — the relay is the one who keeps
  /// watching, and this is the till learning from it.
  Future<GetDepixPaidStatesResponse> getDepixPaidStates() => _stub.getDepixPaidStates(
    GetDepixPaidStatesRequest(),
    options: _auth.mergedWith(CallOptions(timeout: const Duration(seconds: 20))),
  );

  /// The proof a bound installation must carry: this device's signature over the method, the installation, the time, the key
  /// and the request. None for an installation the relay does not know to be driven by a device.
  Future<CallOptions> _signed(
    Duration timeout,
    String method,
    String installId,
    List<int> body,
    DeviceIdentity? device,
  ) async {
    final header = device == null
        ? null
        : await device.callHeader(
            method: method,
            installId: installId,
            bearerHash: bearerHash,
            request: body,
            ts: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          );
    return _auth.mergedWith(CallOptions(timeout: timeout, metadata: {'x-pdv-device': ?header}));
  }

  /// The dashboard's change feed: a batch of changed rows (an empty one is the heartbeat). GrpcError passes through.
  Future<PushEventsResponse> pushEvents(PushEventsRequest r, {DeviceIdentity? device}) async => _stub.pushEvents(
    r,
    options: await _signed(const Duration(seconds: 30), pushMethod, r.installId, r.writeToBuffer(), device),
  );

  /// The settings and commands the dashboard asked this till to apply. GrpcError passes through.
  Future<PullConfigResponse> pullConfig(PullConfigRequest r, {DeviceIdentity? device}) async => _stub.pullConfig(
    r,
    options: await _signed(const Duration(seconds: 20), pullMethod, r.installId, r.writeToBuffer(), device),
  );

  /// Asks the relay to bind this device to the installation once the owner types the pairing code. GrpcError passes through.
  Future<RegisterDeviceResponse> registerDevice(RegisterDeviceRequest r) =>
      _stub.registerDevice(r, options: _auth.mergedWith(CallOptions(timeout: const Duration(seconds: 20))));

  Future<RefreshPairingResponse> refreshPairing(RefreshPairingRequest r) =>
      _stub.refreshPairing(r, options: _auth.mergedWith(CallOptions(timeout: const Duration(seconds: 20))));

  Future<RequestPaymentReleaseResponse> requestPaymentRelease(RequestPaymentReleaseRequest r) =>
      _stub.requestPaymentRelease(r, options: _auth.mergedWith(CallOptions(timeout: const Duration(seconds: 20))));

  Future<AckCommandResponse> ackCommand(AckCommandRequest r) =>
      _stub.ackCommand(r, options: _auth.mergedWith(CallOptions(timeout: const Duration(seconds: 20))));

  /// A Solana payment the till credited, for the relay's fee billing. GrpcError passes through (its code decides
  /// whether to retry).
  Future<ReportSolanaPaymentResponse> reportSolana(String chargeId, String signature, String instruction) =>
      _stub.reportSolanaPayment(
        ReportSolanaPaymentRequest(chargeId: chargeId, signature: signature, instruction: instruction),
        options: _auth.mergedWith(CallOptions(timeout: const Duration(seconds: 20))),
      );

  /// The relay's exchange lease of a Solana charge (one per shop address and coin, across every till). GrpcError
  /// passes through.
  Future<void> startExchange(String chargeId) => _stub.startSolanaExchange(
    SolanaExchangeRequest(chargeId: chargeId),
    options: _auth.mergedWith(CallOptions(timeout: const Duration(seconds: 20))),
  );

  Future<void> endExchange(String chargeId) => _stub.endSolanaExchange(
    SolanaExchangeRequest(chargeId: chargeId),
    options: _auth.mergedWith(CallOptions(timeout: const Duration(seconds: 20))),
  );

  /// A report to e-mail (the relay mails the addresses ops bound to this key). GrpcError passes through: its code decides
  /// whether the outbox retries.
  Future<SendReportResponse> sendReport(SendReportRequest r) =>
      _stub.sendReport(r, options: _auth.mergedWith(CallOptions(timeout: const Duration(seconds: 30))));

  /// Every charge from the start (after_event_id 0): the relay then sends caught-up markers for all of them.
  ResponseStream<ChargeEvent> watch(List<String> chargeIds) =>
      _stub.watch(WatchRequest(chargeIds: chargeIds), options: _auth);

  Future<void> close() => _channel.shutdown();
}

/// Default `polygon.rpc`: IBIRAPAY's own relay, the till's only chain endpoint. The till never asks a public node:
/// the relay holds its own fallback (only the wallet app goes public), and no provider key ever sits on a till.
const defaultPolygonRpcs = 'https://rpc.pagcoin.org/api/rpc/polygon';

/// The previous default (two public operators that had to agree). A till that still holds exactly this value moves
/// to [defaultPolygonRpcs]; any other stored value is the operator's choice and stays.
const _previousPolygonRpcs = 'https://polygon.drpc.org,https://polygon.gateway.tenderly.co';

/// Relay + the till's own Polygon and Solana nodes + the shop's addresses, from settings; null when F10 is not
/// set up. A network without a shop address is off for new charges (its nodes still serve the old ones).
class StableSetup {
  StableSetup._(this.relay, this.relayUrl, this.chains, this.shop, this.sol, this.solShop, this.maxFeeCents);
  final RelayClient relay;

  /// the exact `relay.url` this till was configured with: what the Solana Pay QR must point at (H-2)
  final String relayUrl;
  final List<PolygonRpc> chains;
  final String? shop; // Polygon (EIP-55)
  final List<SolanaRpc> sol;
  final String? solShop; // Solana (base58)
  final int maxFeeCents;

  void close() {
    relay.close();
    for (final c in chains) {
      c.close();
    }
    for (final n in sol) {
      n.close();
    }
  }
}

List<String> _nodes(String setting, String value, {int min = 2}) {
  final urls = value.split(',').map((u) => u.trim()).where((u) => u.isNotEmpty).toSet().toList();
  if (urls.length < min) {
    throw StableError(
      min == 1 ? '$setting precisa de um endereço' : '$setting precisa de dois nós diferentes, separados por vírgula',
    );
  }
  return urls;
}

/// The Polygon endpoints of the till: the stored `polygon.rpc`, or the relay when it is unset or still the old pair.
Future<List<String>> polygonNodes(AppDb db) async {
  var value = await db.setting('polygon.rpc', defaultPolygonRpcs);
  if (value.trim() == _previousPolygonRpcs) value = defaultPolygonRpcs;
  return _nodes('polygon.rpc', value, min: 1);
}

Future<StableSetup?> openStable(AppDb db) async {
  final url = await db.setting('relay.url', ''), keyRef = await db.setting('relay.key_file', '');
  final shop = await db.setting('stable.shop_address', ''), solShop = await db.setting('stable.sol_shop_address', '');
  // no shop address = USDT/USDC off, even with a relay (it may serve only the dashboard sync and the reports)
  if (shop.isEmpty && solShop.isEmpty) return null;
  if (url.isEmpty || keyRef.isEmpty) {
    throw StableError('USDT/USDC: configure relay.url e relay.key_file');
  }
  if (shop.isNotEmpty && !isChecksumAddress(shop)) {
    throw StableError('stable.shop_address inválido (use o endereço com checksum EIP-55)');
  }
  if (solShop.isNotEmpty && !isSolAddress(solShop)) throw StableError('stable.sol_shop_address inválido');
  final maxFee = int.tryParse(await db.setting('stable.max_fee_cents', '100'));
  if (maxFee == null || maxFee <= 0) throw StableError('stable.max_fee_cents inválido');
  final chains = [for (final u in await polygonNodes(db)) PolygonRpc(u)];
  final sol = [for (final u in _nodes('solana.rpc', await db.setting('solana.rpc', defaultSolanaRpcs))) SolanaRpc(u)];
  return StableSetup._(
    RelayClient.fromSettings(url, await secretText(SecretStore(), keyRef, 'relay.key_file')),
    url,
    chains,
    shop.isEmpty ? null : shop,
    sol,
    solShop.isEmpty ? null : solShop,
    maxFee,
  );
}

/// The till's own check before an expired charge may close: every node lists the finalized Transfer logs of the
/// charge's token to its address, from its start block up to an agreed finalized block whose time is past the
/// expiry; each one not in the ledger is verified on all nodes and credited. True only when none is left
/// unresolved. The relay's events are hints: a relay that holds one back cannot get a paid charge closed unpaid.
Future<bool> scanBeforeClose(AppDb db, List<ChainReader> chains, StableCharge c) async {
  try {
    await requirePolygonOnAll(chains); // an empty scan of another chain must never close a charge
  } on StableError {
    return false;
  }
  final fin = await finalizedOnAll(chains);
  final at = await blockTimeOnAll(chains, fin);
  if (at == null || at.isBefore(c.expiresAt)) return false;
  final found = <(String, int)>{};
  for (final node in chains) {
    found.addAll(await node.transferLogs(c.tokenContract, c.payAddress, c.startBlock, fin));
  }
  for (final (tx, index) in found) {
    final txLog = '$tx:$index';
    if (await db.hasStableTransfer(txLog)) continue;
    try {
      final t = await verifyEventOnAll(
        chains,
        txHash: tx,
        logIndex: index,
        token: c.tokenContract,
        payAddress: c.payAddress,
      );
      if (t == null) return false;
      final minedAt = await blockTimeOnAll(chains, t.blockNumber, hash: t.blockHash);
      if (minedAt == null) return false;
      await db.creditStable(c.chargeId, txLog, t.value, t.blockNumber, minedAt);
    } on TransferRejected {
      continue; // a node listed a log the final receipt does not have: nothing to credit
    }
  }
  return true;
}

/// What to tell the operator about a charge settled over 30 min ago that still holds [left] of its token:
/// - fee not taken yet: the first flush never happened, the IBIRAPAY flusher is stuck;
/// - fee taken: a top-up left there BY DESIGN (no free top-ups, owner 10-24), support moves it by hand.
/// The money is safe either way: the forwarder can only pay that shop.
String? flushNotice(StableCharge c, BigInt left, bool feePaid) {
  if (left <= BigInt.zero) return null;
  final label = stableTokens[c.token]?.label ?? c.token;
  final amount = '${fmtUnits(left, decimals: stableTokens[c.token]?.decimals ?? 6)} $label';
  if (!feePaid) {
    return 'USDT/USDC: cobrança ${c.chargeId} recebida há mais de 30 min e ainda não repassada à loja ($amount). '
        'O dinheiro está seguro no endereço da cobrança; avise o suporte IBIRAPAY.';
  }
  return 'USDT/USDC: complemento de $amount da cobrança ${c.chargeId} ficou no endereço da cobrança '
      '(a taxa já foi paga; complementos não são repassados automaticamente). O dinheiro é da loja: '
      'peça o repasse ao suporte IBIRAPAY.';
}

/// A relay error on a Solana claim: only INVALID_ARGUMENT (its nodes say the tx does not pay the shop) and
/// ALREADY_EXISTS (the transfer is another charge's) are a final no. Auth, server, cancel, unavailable: try again,
/// so a claim (and its fee billing) is never dropped by a passing error.
SolClaim solClaimFor(int grpcCode) =>
    grpcCode == StatusCode.invalidArgument || grpcCode == StatusCode.alreadyExists ? SolClaim.refused : SolClaim.retry;

/// Shown on the charge while one of its transfers waits for the nodes for over a minute.
const verifyingNote = 'transferência recebida, em verificação na rede: aguarde (não cobre de novo)';

/// One open Watch stream: its charges and when it last heard anything (the relay beats every 15 s).
class _Stream {
  _Stream(this.ids, this.call);
  final List<String> ids;
  final ResponseStream<ChargeEvent> call;
  DateTime heard = DateTime.now();
}

/// One per app: watches every charge the relay may still report (one stream per 50), verifies each transfer on
/// all of the till's own nodes and credits the ledger. Watch replays from the start on every (re)connect: the
/// ledger is idempotent, so a restart, a dropped stream or the relay's 1 h stream cap never loses a payment.
class StableFeed {
  StableFeed(this.db, this.setup, {required this.onError});
  final AppDb db;
  final StableSetup setup;
  final void Function(String) onError;
  late final _sol = SolanaFeed(db, setup.sol, onError: onError, claim: _claim, endExchange: setup.relay.endExchange);
  final _claimErrors = <String>{};

  /// Only an answer is a claim; only INVALID_ARGUMENT (the relay's nodes say the tx does not pay the shop) and
  /// ALREADY_EXISTS (the transfer is another charge's) refuse it. Anything else is retried, the operator told once.
  Future<SolClaimAnswer> _claim(String chargeId, String signature, String instruction) async {
    try {
      final r = await setup.relay.reportSolana(chargeId, signature, instruction);
      // the relay names the transfer it settled and its amount; an answer without them (an older relay) settles nothing here
      final units = BigInt.tryParse(r.shopUnits);
      if (r.instruction.isEmpty || units == null || units <= BigInt.zero) {
        if (_claimErrors.add(signature))
          onError('USDC/USDT Solana: o relay não informou a transferência de $signature');
        return const SolClaimAnswer(SolClaim.retry);
      }
      return SolClaimAnswer(SolClaim.claimed, instruction: r.instruction, units: units);
    } on GrpcError catch (e) {
      final answer = solClaimFor(e.code);
      if (e.code != StatusCode.unavailable && _claimErrors.add(signature)) {
        final verb = answer == SolClaim.refused ? 'recusou' : 'não confirmou';
        onError('USDC/USDT Solana: relay $verb $signature: ${e.message ?? e.codeName}');
      }
      return SolClaimAnswer(answer);
    } catch (_) {
      return const SolClaimAnswer(SolClaim.retry); // network: next poll
    }
  }

  Timer? _solTimer;
  bool _solPolling = false;

  static const batch = 50; // the relay's limit per Watch
  static const deaf = Duration(seconds: 45); // no message (the relay beats every 15 s): dead stream, reconnect

  final _retry = <String, (ChargeEvent, DateTime)>{}; // txLog -> event not verified yet, first seen
  final _reported = <String>{};
  final _flushChecked = <String>{}; // settled charges already found flushed, or reported
  final _streams = <_Stream>[];
  List<String> _ids = [];
  int _generation = 0;
  StreamSubscription<List<String>>? _idsSub;
  Timer? _timer;
  bool _stopped = false, _ticking = false;

  void start() {
    _idsSub = db.watchStableIds().listen((ids) {
      if (ids.join(',') == _ids.join(',')) return;
      _ids = ids;
      _restart();
    });
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => _tick());
    // Solana finalizes in ~13 s and has no relay stream: the till polls its own nodes
    _solTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (_solPolling || _stopped) return;
      _solPolling = true;
      try {
        await _sol.poll();
      } finally {
        _solPolling = false;
      }
    });
  }

  void stop() {
    _stopped = true;
    _generation++;
    for (final s in [..._streams]) {
      s.call.cancel();
    }
    _idsSub?.cancel();
    _timer?.cancel();
    _solTimer?.cancel();
    setup.close();
  }

  void _restart() {
    final gen = ++_generation;
    for (final s in [..._streams]) {
      s.call.cancel();
    }
    for (var i = 0; i < _ids.length; i += batch) {
      _watch(gen, _ids.sublist(i, i + batch > _ids.length ? _ids.length : i + batch));
    }
  }

  /// The close gate: no transfer of [c] still being verified here, and the till's own scan of the chain complete.
  Future<bool> ready(StableCharge c) async => c.network == 'solana'
      ? await _sol.ready(c)
      : !_retry.values.any((r) => r.$1.chargeId.toLowerCase() == c.chargeId) &&
            await scanBeforeClose(db, setup.chains, c);

  Future<void> _watch(int gen, List<String> ids) async {
    var backoff = 1;
    while (!_stopped && gen == _generation) {
      final s = _Stream(ids, setup.relay.watch(ids));
      _streams.add(s);
      try {
        await for (final e in s.call) {
          s.heard = DateTime.now();
          if (e.chargeId.isNotEmpty) await _handle(e); // empty = the relay's caught-up beat: only keeps us listening
          backoff = 1;
        }
      } on GrpcError catch (e) {
        // cancelled = set changed, stop or deaf stream; the relay ends every stream after 1 h by design
        if (e.code != StatusCode.cancelled && !(e.message ?? '').contains('stream lifetime')) {
          onError('USDT/USDC: ${relayProblem(e)}');
        }
      } catch (e) {
        onError('USDT/USDC: $e');
      } finally {
        _streams.remove(s);
      }
      if (_stopped || gen != _generation) return;
      await Future<void>.delayed(Duration(seconds: backoff));
      backoff = backoff >= 60 ? 60 : backoff * 2;
    }
  }

  Future<void> _handle(ChargeEvent e) async {
    if (!RegExp(r'^0x[0-9a-fA-F]{64}$').hasMatch(e.txHash) || e.logIndex < 0 || e.logIndex > 0x7fffffff) {
      return; // malformed event: never sent to a node, never shown
    }
    final c = await db.stableCharge(e.chargeId);
    if (c == null) return;
    final txLog = '${e.txHash.toLowerCase()}:${e.logIndex}';
    if (await db.hasStableTransfer(txLog)) {
      _retry.remove(txLog);
      return;
    }
    final wrongToken = !sameAddress(e.tokenContract, c.tokenContract);
    try {
      final t = await verifyEventOnAll(
        setup.chains,
        txHash: e.txHash,
        logIndex: e.logIndex.toInt(),
        token: wrongToken ? e.tokenContract : c.tokenContract,
        payAddress: c.payAddress,
      );
      if (t == null) {
        await _waiting(txLog, e, c);
        return;
      }
      _retry.remove(txLog);
      if (wrongToken) {
        // verified on chain, but not the charged token: shown, never counted
        await db.noteStable(
          c.chargeId,
          'token errado recebido: não conta para a venda (vai para a loja só por resgate manual)',
        );
        return;
      }
      final minedAt = await blockTimeOnAll(setup.chains, t.blockNumber, hash: t.blockHash);
      if (minedAt == null) {
        await _waiting(txLog, e, c);
        return;
      }
      await db.creditStable(c.chargeId, txLog, t.value, t.blockNumber, minedAt);
      if ((await db.stableCharge(c.chargeId))?.note == verifyingNote) await db.noteStable(c.chargeId, null);
    } on TransferRejected {
      _retry.remove(txLog); // the chain's final answer; the relay replays it on every reconnect anyway
    } catch (err) {
      // never credited on the relay's word: retried until the nodes confirm it, the operator told once
      await _waiting(txLog, e, c);
      if (_reported.add(txLog)) onError('USDT/USDC: transferência ${e.txHash} ainda não confere na rede: $err');
    }
  }

  /// Keeps [e] for retry (it holds the close gate) and, after a minute, tells the operator not to charge again.
  Future<void> _waiting(String txLog, ChargeEvent e, StableCharge c) async {
    final (_, since) = _retry.putIfAbsent(txLog, () => (e, DateTime.now()));
    if (DateTime.now().difference(since) > const Duration(minutes: 1) && c.note == null) {
      await db.noteStable(c.chargeId, verifyingNote);
    }
  }

  /// The sale settled at the transfer's finality: the forwarder can only pay that shop (plus the fixed fee) and
  /// flush() is permissionless, so the money is the shop's. Still, a charge left unflushed for 30 min means the
  /// IBIRAPAY flusher is stuck: tell the operator once (the money is safe at the charge address).
  Future<void> _checkFlushed(DateTime now) async {
    for (final c in await db.settledStableSince(now.subtract(const Duration(minutes: 30)))) {
      if (!_flushChecked.add(c.chargeId)) continue;
      final chain = setup.chains.first;
      final left = await chain.tokenBalance(c.tokenContract, c.payAddress);
      final notice = flushNotice(c, left, left > BigInt.zero && await chain.feePaid(c.payAddress));
      if (notice != null) onError(notice);
    }
  }

  Future<void> _tick() async {
    if (_ticking || _stopped) return;
    _ticking = true;
    try {
      final now = DateTime.now();
      for (final s in [..._streams]) {
        if (now.difference(s.heard) > deaf) s.call.cancel(); // no beat: dead stream, its loop reconnects
      }
      for (final r in [..._retry.values]) {
        await _handle(r.$1);
      }
      await db.closeExpiredStable(DateTime.now(), ready: ready);
      await _checkFlushed(DateTime.now());
    } catch (e) {
      onError('USDT/USDC: $e');
    } finally {
      _ticking = false;
    }
  }
}
