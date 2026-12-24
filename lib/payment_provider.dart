// What the register needs from a shop's own payment provider (Mercado Pago today; PicPay, Stripe next).
// The money lands in the shop's account: the PDV only creates the charge and asks whether it was paid.
// The till polls, there is no webhook, so every state call must be safe to repeat.

class PixError implements Exception {
  PixError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// State of one card link: `settled` (exact amount paid), `expired`, or `pending`.
typedef ChargeMatch = ({String state, String? rail, String? paymentId});

/// The ref prefixes of a provider's rows in `payments.ref`: Pix `<key>:<id>`, card link `<key>card:<link>:<extRef>`,
/// and (Mercado Pago only) `mptap:`. Rows written before the provider interface keep these exact strings.
const _refKeys = ['mp', 'dp'];

/// The provider key of a payment ref, or null when the ref is not a provider charge (manual, Lightning...).
String? refProviderKey(String? ref) {
  if (ref == null) return null;
  for (final k in _refKeys) {
    if (ref.startsWith('$k:') || ref.startsWith('${k}card:') || ref.startsWith('${k}tap:')) return k;
  }
  return null;
}

bool isCardLinkRef(String ref, String key) => ref.startsWith('${key}card:');

/// Rows that keep being matched after their window ends (a late card payment still settles them):
/// card links and the Mercado Pago Tap.
bool staysMatchable(String? ref) {
  final k = refProviderKey(ref);
  return k != null && (isCardLinkRef(ref!, k) || ref == 'mptap:');
}

/// The provider key for a `pix.provider` / `card.provider` value, or null for manual.
String? providerKeyFor(String settingValue) => switch (settingValue) {
  'mercadopago' => 'mp',
  'depix' => 'dp',
  _ => null,
};

/// Whether that setting value's card rail can be a Tap in the provider's app (F6).
bool settingHasTap(String settingValue) => settingValue == 'mercadopago';

/// A shop's provider account. All amounts are integer centavos.
abstract class PaymentProvider {
  /// Short key of the ref prefixes and of the provider's settings (`<key>.token_file`, `<key>.test_mode`...).
  String get key;

  /// Value of `pix.provider` / `card.provider` that selects it.
  String get settingValue;

  /// Shown in messages.
  String get name;

  /// True when F6 can be a Tap in the provider's own app (no API starts it: the row waits for the payment to appear).
  bool get hasTap => false;

  /// New Pix charge: the provider's id (our `ref`) and the copia e cola to show as QR.
  /// DePix requires the payer's full name and CPF/CNPJ on every charge; the other providers ignore them.
  Future<({String id, String qr})> createPix(
    int cents,
    String idemKey,
    String memo,
    String payerEmail, {
    String payerFirstName = '',
    String payerName = '',
    String payerTax = '',
  });

  /// pending | settled | expired. An unknown status throws, so the row stays pending (fail closed).
  /// [cents] is the exact sale amount: a provider whose QR could receive a different amount (a partial or
  /// edited payment) answers settled ONLY when what was actually paid equals it; a provider whose charge
  /// fixes the amount itself (Mercado Pago) receives the same value and ignores it.
  Future<String> pixState(String id, {required int cents});

  /// Cancels a pending Pix and returns the resulting state (settled if it was paid meanwhile, under the
  /// same exact-amount rule as pixState).
  /// A provider that cannot cancel (DePix: the provider expires the QR itself) answers the read instead.
  Future<String> cancelPix(String id, String idemKey, {required int cents});

  /// Card payment link shown as a QR; the provider refuses payment after [until].
  Future<({String url, String linkId})> createCardLink(int cents, String extRef, String memo, DateTime until);

  /// Ends a card link now: the provider refuses any new payment on it.
  Future<void> expireCardLink(String linkId);

  /// State of one card link by our reference: an approved payment of exactly [cents] = settled; another amount = error.
  Future<ChargeMatch> cardState(String extRef, int cents, {required bool windowOver});

  /// True when the credentials are a TEST account: its QRs are refused by real banks.
  Future<bool> isTestSeller();

  void close();
}
