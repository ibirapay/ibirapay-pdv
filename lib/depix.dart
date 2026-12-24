// Pix via DePix: the customer pays a normal Pix; Eulen settles the sale as DePix on the shop's OWN Liquid
// (lq1) address. The till never talks to Eulen: the relay holds the partner credential and stands in for the
// idempotency Eulen does not have. What this file owns is exactly the till's half: the settings check, the
// call pair through the relay, and the state mapping the merged proto documents.
import 'package:fixnum/fixnum.dart';
import 'package:grpc/grpc.dart';

import 'db.dart';
import 'gen/pdv.pbgrpc.dart';
import 'payment_provider.dart';
import 'secret_store.dart';
import 'settings_logic.dart' show providerDepix, shopDepixAddress, shopDepixAddressAt;
import 'stable_feed.dart' show RelayClient, relayProblem;

/// The state mapping the merged proto documents. Only these words close a sale, and settled needs BOTH
/// Eulen's final word and the exact amount: approved/depix_sent with valueInCents == the sale settles,
/// a paid status for a different amount (a partial or edited payment) stays pending for the operator: a
/// partial must not credit the whole sale, and the DePix that landed is money the shop really received,
/// never to be silently re-collected. expired/canceled/refunded close the row as expired. Everything else
/// keeps it pending: under_review/delayed are review holds, `error` is REVERSIBLE per Eulen, and a word
/// this app does not know is fail-closed too. The money is never guessed.
String depixRowState(String status, int paidCents, int saleCents) => switch (status) {
  'approved' || 'depix_sent' => paidCents == saleCents ? 'settled' : 'pending',
  'expired' || 'canceled' || 'refunded' => 'expired',
  _ => 'pending',
};

/// The relay refuses a request in the OTHER shop's shape before it writes anything (pdv-relay service.rs: "inputs
/// are checked before ANY row or call"), so the same idem_key may be sent again in the right shape. These are the
/// relay's own two wordings (depix.rs check_chain_request / check_request).
// ponytail: keyed on the relay's message text; a machine token in the refusal replaces this when the relay next changes
bool depixShapeRefused(GrpcError e, {required bool sentEmpty}) =>
    e.code == StatusCode.invalidArgument &&
    (e.message ?? '').contains(sentEmpty ? 'depix_address must be a Liquid' : 'follow a chain');

/// null = this answer's QR may be shown. A pinned shop's answer must name the address the till sent (an older relay
/// leaves it empty); a rotating shop's must name an index whose address THIS till's own words derive
/// ([derive] = shopDepixAddressAt). Anything else is an address the till never derived: the QR is not shown.
Future<String?> depixAnswerProblem(
  CreateDepixDepositResponse r, {
  required String sent,
  required Future<String> Function(int index) derive,
}) async {
  final index = r.chainIndex.toInt();
  final answered = r.depixAddress.trim().toLowerCase();
  if (sent.isNotEmpty) {
    if (index == 0 && (answered.isEmpty || answered == sent)) return null;
    return 'DePix: o relay respondeu um endereço que não é o desta caixa: QR não mostrado';
  }
  if (index <= 0 || index >= 0x80000000) {
    return 'DePix: o relay não disse de que índice é o endereço desta venda: QR não mostrado';
  }
  final mine = await derive(index);
  if (mine.isEmpty) return 'DePix: esta caixa não tem as 12 palavras da loja para conferir o endereço: QR não mostrado';
  if (answered != mine) {
    return 'DePix: o endereço desta venda (índice $index) não é da carteira da loja: QR não mostrado';
  }
  return null;
}

/// Whether the shop rotates (relay `key set-depix-chain`) is ops' setting, not the till's: the till learns it from the
/// relay's refusal of the other shape and remembers it for the next sale (one shop per till).
bool _depixRotating = false;

/// The till's half of one DePix order, shape and check: send in the shape the shop is known to take; if the relay
/// refuses the shape, the SAME request in the other one; then show nothing whose address this till did not derive.
Future<CreateDepixDepositResponse> depixOrder(
  CreateDepixDepositRequest request, {
  required String pinned,
  required Future<CreateDepixDepositResponse> Function(CreateDepixDepositRequest) send,
  required Future<String> Function(int index) derive,
}) async {
  // A till that cannot check a rotating answer must not ask for one: every empty-shape send costs the shop a
  // chain index and opens a deposit at Eulen, and its QR would never be shown (review 27/11).
  Future<void> named(String address) async {
    request.depixAddress = address;
    if (address.isEmpty && (await derive(1)).isEmpty) {
      throw PixError('DePix: esta caixa não tem as 12 palavras da loja para conferir o endereço: nenhuma venda criada');
    }
  }

  await named(_depixRotating ? '' : pinned); // a rotating shop's till names no address
  CreateDepixDepositResponse r;
  try {
    r = await send(request);
  } on GrpcError catch (e) {
    // what THIS call sent, not the module flag: another sale may have flipped it during the await (review 27/11)
    final sentEmpty = request.depixAddress.isEmpty;
    if (!depixShapeRefused(e, sentEmpty: sentEmpty)) throw PixError(relayProblem(e));
    _depixRotating = !sentEmpty; // nothing was written for the refused shape: same idem_key, other shape
    await named(sentEmpty ? pinned : '');
    try {
      r = await send(request);
    } on GrpcError catch (e) {
      throw PixError(relayProblem(e));
    }
  }
  final problem = await depixAnswerProblem(r, sent: request.depixAddress, derive: derive);
  if (problem != null) throw PixError(problem);
  return r;
}

class DepixProvider implements PaymentProvider {
  DepixProvider._(this._relay, this._address, this._idemPrefix, this._derive);

  final Future<String> Function(int index) _derive;

  /// From this till's settings. The relay is the only door to Eulen (the partner credential lives there);
  /// the lq1 address is DERIVED from the wallet this till already holds (shopDepixAddress, docs/LIQUID-ADDRESS.md), so
  /// a till that was configured with the shop's words sells DePix without anyone typing an address. The address still
  /// has to be the one OPS activated for the shop (pdv-relay key set-depix-address, before the first sale) — or, for a
  /// rotating shop (set-depix-chain), each order's own address, checked by depixOrder before its QR is shown — and
  /// the install id namespaces idem_key: one shop shares a single idempotency space at the relay, and a
  /// second till of the same shop must never replay the first one's QR.
  static Future<DepixProvider> open(AppDb db, {SecretStore? secrets}) async {
    final store = secrets ?? SecretStore(); // a caller (or a test) that has the store already passes it
    final url = await db.setting('relay.url', '');
    final keyRef = await db.setting('relay.key_file', '');
    if (url.isEmpty || keyRef.isEmpty) {
      throw PixError('DePix sem relay configurado (pareie o caixa com o painel primeiro)');
    }
    final address = await shopDepixAddress(db, store);
    if (address.isEmpty) {
      throw PixError('DePix: sem endereço Liquid da loja: as 12 palavras da carteira da loja não estão nesta caixa');
    }
    final install = (await db.setting('sync.install_id', '')).replaceAll('-', '');
    if (install.length < 12) throw PixError('DePix sem instalação registrada');
    final key = await secretText(store, keyRef, 'relay.key_file');
    return DepixProvider._(
      RelayClient.fromSettings(url, key),
      address,
      install.substring(0, 12),
      (i) => shopDepixAddressAt(db, store, i),
    );
  }

  final RelayClient _relay;
  final String _address;
  final String _idemPrefix;

  @override
  String get key => 'dp';

  @override
  String get settingValue => providerDepix;

  @override
  String get name => 'DePix';

  @override
  bool get hasTap => false; // no app-side tap: F6 is always the QR

  @override
  Future<({String id, String qr})> createPix(
    int cents,
    String idemKey,
    String memo,
    String payerEmail, {
    String payerFirstName = '',
    String payerName = '',
    String payerTax = '',
  }) async {
    final request = CreateDepixDepositRequest()
      ..idemKey =
          'dp-$_idemPrefix-$idemKey' // the relay maps this to Eulen's id: a retry never shows a second QR
      ..amountInCents = Int64(cents)
      ..payerName = payerName
          .trim() // required by Eulen on every Pix, exactly as the bank document reads it
      ..payerTaxNumber = payerTax.replaceAll(RegExp(r'\D'), '');
    final r = await depixOrder(request, pinned: _address, send: _relay.createDepixDeposit, derive: _derive);
    return (id: r.qrId, qr: r.qrCopyPaste); // the EMV copia e cola goes into the QR as is
  }

  @override
  Future<String> pixState(String id, {required int cents}) async {
    GetDepixDepositStatusResponse s;
    try {
      s = await _relay.getDepixDepositStatus(GetDepixDepositStatusRequest()..qrId = id);
    } on GrpcError catch (e) {
      throw PixError(relayProblem(e));
    }
    return depixRowState(s.status, s.valueInCents.toInt(), cents);
  }

  /// Eulen has no cancel for a deposit: reading after the window answers what there is, and Eulen expires the
  /// QR itself. (The shared reconcile loop treats expired-on-read as expired, which is exactly this.)
  @override
  Future<String> cancelPix(String id, String idemKey, {required int cents}) => pixState(id, cents: cents);

  @override
  Future<({String url, String linkId})> createCardLink(int cents, String extRef, String memo, DateTime until) =>
      throw PixError('DePix não faz cobrança de cartão');

  @override
  Future<void> expireCardLink(String linkId) => throw PixError('DePix não faz cobrança de cartão');

  @override
  Future<ChargeMatch> cardState(String extRef, int cents, {required bool windowOver}) =>
      throw PixError('DePix não faz cobrança de cartão');

  @override
  Future<bool> isTestSeller() async => false; // Eulen has no sandbox account

  @override
  void close() => _relay.close();
}
