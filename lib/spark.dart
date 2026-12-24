// Lightning through the Breez Spark SDK on IBIRAPAY's own Spark deployment (3 operators + SSP, mainnet firetest).
// The shop needs no channel of its own to receive: the SSP's node holds the liquidity. The wallet key is the mnemonic
// the shop imports (SecretStore, never the DB). The deployment below is public data; the shop never types it.
import 'dart:async';

import 'package:breez_sdk_spark_flutter/breez_sdk_spark.dart' as breez;
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path_provider/path_provider.dart';

import 'lightning.dart';
import 'wallet.dart' show sparkEntropyFromCredential;

/// Operators (public identity keys and addresses) and the SSP.
/// Identifiers follow the SDK's mainnet pattern: operator index + 1, as 32 bytes.
const sparkDeploymentJson = '''
{
  "coordinator_identifier": "0000000000000000000000000000000000000000000000000000000000000001",
  "threshold": 2,
  "signing_operators": [
    {
      "id": 0,
      "identifier": "0000000000000000000000000000000000000000000000000000000000000001",
      "address": "https://so0.ibirapay.com:8535",
      "identity_public_key": "0398d822e97c0c28837fc8994aad582aa7cc5c3a9ceb2951577d84345e9ff8dab2"
    },
    {
      "id": 1,
      "identifier": "0000000000000000000000000000000000000000000000000000000000000002",
      "address": "https://so1.ibirapay.com:8536",
      "identity_public_key": "022239a448bee910538fcda9d4717abe6ad8b3c04db25121981e4dd8db03dcc686"
    },
    {
      "id": 2,
      "identifier": "0000000000000000000000000000000000000000000000000000000000000003",
      "address": "https://so2.ibirapay.com:8537",
      "identity_public_key": "03b76b179afad94ccda293a5172ad07e9f14db6443a902cfe16d446c00db7d94d1"
    }
  ],
  "ssp_config": {
    "base_url": "https://api.ibirapay.com:9443",
    "identity_public_key": "02693f14e2151204af19ccffa8a9050029bd69fba865e5895433172cd93f752292"
  },
  "expected_withdraw_bond_sats": 10000,
  "expected_withdraw_relative_block_locktime": 1000
}
''';

/// Our invoices carry no Spark address, so every payment arrives over Lightning (through our SSP) and is listed as
/// PaymentDetails_Lightning with the invoice's hash, the only thing invoiceState matches. With it on, a payer on the same
/// Spark deployment could pay by Spark transfer, listed WITHOUT the hash: a paid sale would expire. Turning it on needs
/// that match first (checked in the SDK at the pinned commit: prepare/bolt11.rs, receive.rs).
const sparkPreferSparkRoute = false;

/// The most one Spark/Lightning sale may ask for, in sats: a guard against a runaway amount, never the
/// ceiling a shop feels. What really settles a sale is what IBIRAPAY funds on the rail: the SSP pays the
/// till out of its OWN Spark leaves and can only split them (open-ssp spark.rs ensure_exact_liquidity), so
/// the SSP's Spark float must be at or above the largest single sale. The Lightning channel is not the
/// limit (3,9M sats of inbound on the SSP's BR-LN-HUB channel, measured 2026-11-14) and receiving needs
/// no on-chain balance. Keep this at or under that float: a cap above it does not grant a bigger sale, it
/// only moves the failure to after the customer has scanned the QR. Sized for R$ 2.000 per sale with the
/// price falling to ~R$ 307 mil/BTC, not for today's price. A till overrides it through
/// `spark.max_sale_sats` (the provision tool).
const sparkMaxSaleSatsDefault = 650000;

void sparkCapCheck(int sats, int maxSats) {
  if (sats > maxSats) {
    throw LnError('Spark: venda de $sats sats acima do limite de valor por venda deste caixa '
        '($maxSats sats); use outra forma de pagamento');
  }
}

/// Spendable plus recoverable sats (those wait for an on-chain recovery but are the shop's). A token balance is never
/// counted as empty: it throws.
int sparkHeldSats({required BigInt balance, required BigInt recoverable, required Iterable<BigInt> tokens}) {
  final held = tokens.where((t) => t > BigInt.zero).length;
  if (held > 0) throw LnError('Spark: a carteira tem saldo em $held token(s)');
  return (balance + recoverable).toInt();
}

/// What a Spark receive means for a sale: completed = SETTLED; failed = CANCELED; pending past the QR window = CANCELED.
String sparkInvoiceState(breez.PaymentStatus status, {required int ageSec, required int windowSec}) {
  switch (status) {
    case breez.PaymentStatus.completed:
      return 'SETTLED';
    case breez.PaymentStatus.failed:
      return 'CANCELED';
    case breez.PaymentStatus.pending:
      return ageSec > windowSec ? 'CANCELED' : 'OPEN';
  }
}

/// One live connection per process: reused for the same key, and for another key the old one is closed (awaited)
/// before the new one opens. Opens run one at a time. The Breez SDK forbids two instances on one storage directory.
class OneConnection<T extends Object> {
  OneConnection(this._connect, this._disconnect);
  final Future<T> Function(String key) _connect;
  final Future<void> Function(T) _disconnect;
  T? _live;
  String? _key;
  Future<void> _queue = Future.value();

  Future<T> get(String key) {
    final result = _queue.then((_) async {
      final live = _live;
      if (live != null && _key == key) return live;
      if (live != null) {
        _live = _key = null;
        await _disconnect(live);
      }
      final c = await _connect(key);
      _live = c;
      _key = key;
      return c;
    });
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }
}

class SparkBackend implements LnBackend {
  SparkBackend._(this._sdk, this._windowSec, this._maxSats);

  final breez.BreezSdk _sdk;
  final int _windowSec; // a pending invoice older than this is CANCELED, as the QR window says
  final int _maxSats;

  static bool _initialised = false;
  static final _wallet = OneConnection<breez.BreezSdk>(_connect, (sdk) => sdk.disconnect());

  static Future<breez.BreezSdk> _connect(String credential) async {
    if (!_initialised) {
      await breez.BreezSdkSparkLib.init();
      _initialised = true;
    }
    final config = breez
        .defaultConfig(network: breez.Network.mainnet)
        .copyWith(
          sparkConfig: breez.parseSparkConfig(json: sparkDeploymentJson),
          preferSparkOverLightning: sparkPreferSparkRoute,
        );
    final dir = '${(await getApplicationSupportDirectory()).path}/spark';
    return breez.connect(
      request: breez.ConnectRequest(config: config, seed: seedOf(credential), storageDir: dir),
    );
  }

  /// The shop's Spark wallet. The first open syncs with the operators (heavy); later ones reuse that connection.
  static Future<SparkBackend> open({required String credential, required int windowSec, required int maxSats}) async =>
      SparkBackend._(await _wallet.get(credential), windowSec, maxSats);

  /// The 12 words (a till set up before the one-wallet change) or the key derived from them (`entropy:`).
  @visibleForTesting
  static breez.Seed seedOf(String credential) {
    final entropy = sparkEntropyFromCredential(credential);
    return entropy != null ? breez.Seed.entropy(entropy) : breez.Seed.mnemonic(mnemonic: credential);
  }

  /// The balance in sats, for the settings test: proves the wallet reaches the operators and the SSP.
  Future<int> balanceSats() async {
    final info = await _sdk.getInfo(request: const breez.GetInfoRequest(ensureSynced: false));
    return info.balanceSats.toInt();
  }

  /// What replacing this wallet's seed could lose, read after a fresh sync: getInfo's ensureSynced only waits for the
  /// connection's FIRST sync, and the till keeps one connection all day. A forced sync that did not reach the
  /// operators throws (our SDK fork: upstream logs it and answers Ok), so a stale cached balance is never read here.
  Future<int> heldSats() async {
    await _sdk.syncWallet(request: const breez.SyncWalletRequest());
    final info = await _sdk.getInfo(request: const breez.GetInfoRequest(ensureSynced: false));
    return sparkHeldSats(
      balance: info.balanceSats,
      recoverable: info.recoverableFundsSats,
      tokens: info.tokenBalances.values.map((t) => t.balance),
    );
  }

  @override
  Future<({String hashHex, String bolt11})> createInvoice(int sats, String memo, {int expirySec = 600}) async {
    sparkCapCheck(sats, _maxSats);
    final r = await _sdk.receivePayment(
      request: breez.ReceivePaymentRequest(
        paymentMethod: breez.ReceivePaymentMethod.bolt11Invoice(
          description: memo,
          amountSats: BigInt.from(sats),
          expirySecs: expirySec,
        ),
      ),
    );
    final parsed = await _sdk.parse(input: r.paymentRequest);
    if (parsed is! breez.InputType_Bolt11Invoice) throw LnError('Spark: a resposta não é uma fatura BOLT11');
    return (hashHex: parsed.field0.paymentHash, bolt11: r.paymentRequest);
  }

  @override
  Future<String> invoiceState(String hashHex) async {
    final p = await findInPages(
      (offset) async => (await _sdk.listPayments(
        request: breez.ListPaymentsRequest(
          typeFilter: const [breez.PaymentType.receive],
          sortAscending: false,
          offset: offset,
          limit: 100,
        ),
      )).payments,
      100,
      (p) =>
          p.details is breez.PaymentDetails_Lightning &&
          (p.details as breez.PaymentDetails_Lightning).htlcDetails.paymentHash == hashHex,
    );
    // the SDK lists a receive only once it is paid: an unpaid invoice is simply absent. LnNotFound lets
    // reconcilePendingLn expire it after the QR window, as LND's deleted invoice, and keep checking it for 24 h:
    // a late payment shows up here and is credited.
    if (p == null) throw LnNotFound();
    final age = DateTime.now().millisecondsSinceEpoch ~/ 1000 - p.timestamp.toInt();
    return sparkInvoiceState(p.status, ageSec: age, windowSec: _windowSec);
  }

  /// Nothing: the connection is shared by every page and stays up (OneConnection closes it only for another seed).
  @override
  void close() {}
}
