// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get langPt => 'Português';

  @override
  String get langEn => 'English';

  @override
  String get langEs => 'Español';

  @override
  String get paymentVia => 'Payment via';

  @override
  String get payTitle => 'Charge';

  @override
  String payTitleSale(String id) {
    return 'Charge · sale #$id';
  }

  @override
  String get payTotal => 'Total due';

  @override
  String get payRemaining => 'Still due';

  @override
  String payTotalPaid(String total, String paid) {
    return 'Total $total · paid $paid';
  }

  @override
  String get payChoose => 'Choose how to pay';

  @override
  String get payBackToCart => 'Back to cart';

  @override
  String get payVia => 'Payment via';

  @override
  String get railPix => 'Pix';

  @override
  String get railPixSub => 'Confirmed in seconds';

  @override
  String get railCard => 'Card';

  @override
  String get railCardSub => 'Credit or debit';

  @override
  String get railDebit => 'Debit card';

  @override
  String get railCredit => 'Credit card';

  @override
  String get railCardTap => 'Card · Tap in the MP app';

  @override
  String get railCardQr => 'Card · QR on the phone';

  @override
  String get railBitcoin => 'Bitcoin';

  @override
  String get railBitcoinSub => 'Lightning';

  @override
  String get railStable => 'Stablecoin';

  @override
  String get railStableSub => 'USDT or USDC';

  @override
  String get railCash => 'Cash';

  @override
  String get railCashSub => 'Works out the change';

  @override
  String get cardWhich => 'Debit or credit?';

  @override
  String get statusPending => 'waiting';

  @override
  String get statusSettled => 'received';

  @override
  String get statusExpired => 'expired';

  @override
  String get statusLate => 'outside the sale';

  @override
  String detailChange(String received, String change) {
    return 'received $received, change $change';
  }

  @override
  String detailSats(String sats) {
    return '$sats sats';
  }

  @override
  String detailRef(String ref) {
    return 'ref $ref';
  }

  @override
  String get cancelCharge => 'Cancel charge';

  @override
  String get endCharge => 'End charge';

  @override
  String get exchangeToConfirm => 'Exchange deposit to confirm';

  @override
  String get exchangeDeposit => 'Exchange deposit';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String saleNotFinished(String error) {
    return 'Sale NOT finished: $error';
  }

  @override
  String get mpStillProcessing =>
      'Mercado Pago is still processing a payment of this charge: wait.';

  @override
  String cancelFailed(String error) {
    return 'Could not cancel: $error';
  }

  @override
  String amountTitle(String rail, String amount) {
    return '$rail · $amount due';
  }

  @override
  String get amountReceived => 'Amount received';

  @override
  String get amountValue => 'Amount';

  @override
  String get amountInvalid => 'Invalid amount';

  @override
  String amountChange(String amount) {
    return 'Change $amount';
  }

  @override
  String get amountOver => 'More than what is due';

  @override
  String amountWillRemain(String amount) {
    return '$amount will be left for another method';
  }

  @override
  String get refNsu => 'NSU / authorization (optional)';

  @override
  String get refPix => 'Pix transaction ID (optional)';

  @override
  String get confirmCash => 'Received';

  @override
  String get confirmPixQr => 'Make Pix QR';

  @override
  String get confirmPixBank => 'Pix checked in the bank app';

  @override
  String get confirmLn => 'Make Lightning QR';

  @override
  String get confirmStable => 'Choose USDT or USDC';

  @override
  String get confirmCardQr => 'Make card QR';

  @override
  String get confirmTap => 'Charge in the app (Tap)';

  @override
  String get confirmCardMachine => 'Approved on the card machine';

  @override
  String lnTitle(String amount, String sats) {
    return 'Bitcoin Lightning · $amount = $sats sats';
  }

  @override
  String get copy => 'Copy';

  @override
  String get copyInvoice => 'Copy invoice';

  @override
  String get copyAddress => 'Copy address';

  @override
  String get copyPix => 'Copy Pix code';

  @override
  String get copyLink => 'Copy link';

  @override
  String stablePayWith(String amount) {
    return 'Pay $amount with';
  }

  @override
  String stableWhichNetwork(String coin) {
    return '$coin · which network?';
  }

  @override
  String get noShopAddress => 'no shop address';

  @override
  String polygonTitle(String coin, String amount) {
    return '$coin Polygon · $amount';
  }

  @override
  String polygonHint(String units, String fee) {
    return 'Send $units on the POLYGON network. That exact amount must arrive: the exchange\'s withdrawal fee is the customer\'s. Includes a network fee of $fee.';
  }

  @override
  String solanaTitle(String coin, String amount) {
    return '$coin Solana · $amount';
  }

  @override
  String solanaHint(String units, String fee) {
    return 'Scan with the wallet (Phantom, Solflare, Backpack): $units to the shop + IBIRAPAY fee of $fee, plus the network fee in SOL.';
  }

  @override
  String get solanaExchange => 'Paying from an exchange?';

  @override
  String solanaExchangeHint(String units) {
    return 'Send exactly $units on the SOLANA network to this address. That exact amount must arrive: the exchange\'s withdrawal fee is the customer\'s.';
  }

  @override
  String exchangeBusyAny(String coin) {
    return 'Another exchange charge in $coin is open (on this or another till): receive or end that one first.';
  }

  @override
  String exchangeBusy(String coin) {
    return 'Another exchange charge in $coin is open: receive or end that one first.';
  }

  @override
  String get endChargeTitle => 'End the charge?';

  @override
  String get endChargeBody =>
      'Only end it if the customer will NOT send anything else. The rest of the sale is free right now for another payment method. What was already sent still counts for the sale (the network is checked for about 3 minutes). Anything sent later is recorded outside the sale.';

  @override
  String get lnStopBody =>
      'Only end it if the customer will NOT pay this QR. The amount is free right now for another payment method. The charge stays on the Lightning node: if they pay before another method covers the sale, it still counts for this sale; if they pay later, it is recorded outside the sale.';

  @override
  String get showQr => 'Show the QR again';

  @override
  String get cancelTapTitle => 'Cancel the Tap?';

  @override
  String cancelTapBody(String amount) {
    return 'Only cancel if you did NOT charge $amount in the Mercado Pago app. A Tap charged after this does not count for this sale.';
  }

  @override
  String get confirmIpTap => 'Charge in the InfinitePay app';

  @override
  String ipTapTitle(String amount) {
    return 'Contactless · $amount';
  }

  @override
  String get ipTapHint =>
      'Finish in the InfinitePay app: the customer taps the card. This screen closes by itself when InfinitePay answers.';

  @override
  String cancelIpTapBody(String amount) {
    return 'Only cancel if InfinitePay did NOT charge $amount: check the InfinitePay app. An approved charge that arrives later still counts for this sale.';
  }

  @override
  String get ipTapFailed =>
      'InfinitePay did not approve the charge. Try again or use another payment method.';

  @override
  String get testNoMoney => 'TEST, NO REAL MONEY · ';

  @override
  String get testShort => 'TEST · ';

  @override
  String pixTitle(String amount) {
    return 'Pix · $amount';
  }

  @override
  String cardTitle(String amount) {
    return 'Card · $amount';
  }

  @override
  String get cardHint =>
      'The customer scans it and pays by card on their own phone';

  @override
  String tapTitle(String amount) {
    return 'Tap · $amount';
  }

  @override
  String tapHint(String amount) {
    return 'Charge exactly $amount in the Mercado Pago app (Cobrar > Tap) and tap the card';
  }

  @override
  String stableReceived(String got, String total, String coin) {
    return 'Received $got of $total $coin';
  }

  @override
  String stableMissing(String missing) {
    return ' · $missing missing';
  }

  @override
  String partialPaid(String got, String total, String missing) {
    return 'PARTIAL payment: $got of $total. $missing is due by another method.';
  }

  @override
  String get chargeOverdue =>
      'Charge expired: what was already sent is still being checked';

  @override
  String get paymentReceived => 'Payment received';

  @override
  String get chargeExpired => 'Charge expired';

  @override
  String waitingExpires(String time) {
    return 'Waiting for payment · expires in $time';
  }

  @override
  String get understood => 'Got it';

  @override
  String get closeQr => 'Close QR';

  @override
  String offerArrived(String units, String coin, String time) {
    return '$units$coin arrived from an exchange at $time. Confirm only if the customer showed this withdrawal.';
  }

  @override
  String get notThisSale => 'Not from this sale';

  @override
  String get confirm => 'Confirm';

  @override
  String get productsTitle => 'Products';

  @override
  String get newGroupTooltip => 'New product with variants (size, colour)';

  @override
  String get stockCount => 'Stock count';

  @override
  String countSaved(String n) {
    return 'Count saved: $n product(s) adjusted';
  }

  @override
  String get countShort => 'Count';

  @override
  String get newProduct => 'New product';

  @override
  String get searchHint => 'Search by name or code';

  @override
  String get noProducts => 'No products';

  @override
  String get groupSub => 'Product with variants (size, colour)';

  @override
  String get newVariant => 'New variant';

  @override
  String addedOne(String name) {
    return '+1 $name';
  }

  @override
  String get moveStock => 'Move stock';

  @override
  String get edit => 'Edit';

  @override
  String get tagLow => 'Running low';

  @override
  String get tagNegative => 'Negative stock';

  @override
  String get tagExpiredLot => 'Expired lot';

  @override
  String get editProduct => 'Edit product';

  @override
  String newWeighed(String plu) {
    return 'New weighed product (scale PLU $plu)';
  }

  @override
  String get photo => 'Photo';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get gtinBad =>
      'Check digit does not match: it will be used as an internal code';

  @override
  String get nameLabel => 'Name';

  @override
  String get pricePerKg => 'Price per kg (R\$)';

  @override
  String get priceLabel => 'Price (R\$)';

  @override
  String get soldBy => 'Sold by';

  @override
  String get unitUn => 'Unit';

  @override
  String get unitKg => 'Kilo (kg)';

  @override
  String get costPerKg => 'Cost per kg (R\$), optional';

  @override
  String get costLabel => 'Cost (R\$), optional';

  @override
  String get costHelp => 'For the profit in the statement';

  @override
  String get initStockKg => 'Opening stock (kg)';

  @override
  String get initStockUn => 'Opening stock (units)';

  @override
  String stockUseMove(String qty) {
    return 'Stock: $qty (use \"Move stock\")';
  }

  @override
  String get trackLots => 'Track lot and expiry';

  @override
  String get trackLotsSub =>
      'Receiving asks for the lot; sales take the soonest to expire first';

  @override
  String get minKg => 'Warn when down to (kg)';

  @override
  String get minUn => 'Warn when down to (units)';

  @override
  String get formInvalid => 'Fill in a valid code, name, price, cost and stock';

  @override
  String get codeTaken => 'Code already registered';

  @override
  String saveError(String error) {
    return 'Could not save: $error';
  }

  @override
  String photoError(String error) {
    return 'Could not get the photo: $error';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get kindPurchase => 'Purchase';

  @override
  String get kindLoss => 'Loss';

  @override
  String get kindReturn => 'Return';

  @override
  String get kindAdjust => 'Adjustment';

  @override
  String get kindCount => 'Count';

  @override
  String get kindSale => 'Sale';

  @override
  String get kindRefund => 'Refund';

  @override
  String get kindBox => 'Purchase by box';

  @override
  String stockNowOf(String name) {
    return '$name · stock now ';
  }

  @override
  String get box => 'Box';

  @override
  String packChip(String label, String n) {
    return '$label · $n units';
  }

  @override
  String get howManyBoxes => 'How many boxes';

  @override
  String get boxCost => 'Box cost (R\$), optional';

  @override
  String get boxCostHelp => 'Updates the cost of each unit';

  @override
  String get qtyKg => 'Quantity (kg)';

  @override
  String get qtyUn => 'Quantity (units)';

  @override
  String get adjustHelp => 'Use - to take out';

  @override
  String get lot => 'Lot';

  @override
  String get expiryOptional => 'Expiry (day/month/year), optional';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get lots => 'Lots';

  @override
  String expiresOn(String date) {
    return ' · expires $date';
  }

  @override
  String get lastMoves => 'Latest moves';

  @override
  String get lastMovesNone => 'Latest moves: none';

  @override
  String get enterLot => 'Enter the lot';

  @override
  String get badExpiry => 'Invalid expiry: use day/month/year, e.g. 30/11/2026';

  @override
  String get enterBoxes => 'Enter how many boxes';

  @override
  String get badBoxCost => 'Invalid box cost';

  @override
  String get enterQty => 'Enter the quantity';

  @override
  String get saveCount => 'Save count';

  @override
  String systemQty(String qty) {
    return 'system: $qty';
  }

  @override
  String badQtyIn(String name) {
    return 'Invalid quantity for $name';
  }

  @override
  String boxOf(String name) {
    return 'Box of $name';
  }

  @override
  String get boxBarcode => 'Box barcode';

  @override
  String get unitsInBox => 'Units inside the box';

  @override
  String get boxNameOpt => 'Name (optional), e.g. pack';

  @override
  String get boxesTitle => 'Boxes (bought by the box, sold by the unit)';

  @override
  String get removeBox => 'Remove box';

  @override
  String get addBox => 'Add box';

  @override
  String get groupTitle => 'Product with variants';

  @override
  String get groupNameLabel => 'Name (e.g. T-shirt)';

  @override
  String get groupNameHelp =>
      'Then add each size/colour with its own code and price';

  @override
  String get continueLabel => 'Continue';

  @override
  String newVariantOf(String name) {
    return 'New variant of $name';
  }

  @override
  String get variantLabel => 'Variant (e.g. M, blue)';

  @override
  String get barcodeOrInternal => 'Barcode or internal code';

  @override
  String get variantNumbers => 'Price, cost and stock must be numbers';

  @override
  String noVariantsYet(String name) {
    return '$name has no variants yet';
  }

  @override
  String get scanTitle => 'Scan code';

  @override
  String get torch => 'Flashlight';

  @override
  String scanCameraOff(String code) {
    return 'Camera unavailable ($code). Allow the app to use the camera.';
  }

  @override
  String get tryAgain => 'Try again';

  @override
  String lastCode(String code) {
    return 'Last code: $code';
  }

  @override
  String get scanDone => 'Done';

  @override
  String get scanHint => 'Point at the barcode';

  @override
  String get photoTitle => 'Product photo';

  @override
  String cameraOff(String error) {
    return 'Camera unavailable: $error';
  }

  @override
  String shotFailed(String error) {
    return 'Could not take the photo: $error';
  }

  @override
  String get takePhoto => 'Take photo';

  @override
  String get centerProduct => 'Center the product in the frame';

  @override
  String get salesTitle => 'Sales and refunds';

  @override
  String get periodToday => 'Today';

  @override
  String get periodYesterday => 'Yesterday';

  @override
  String get periodWeek => '7 days';

  @override
  String owedTitle(String n) {
    return 'Refunds to send ($n)';
  }

  @override
  String get salesSection => 'Sales';

  @override
  String saleNo(String id) {
    return 'Sale #$id';
  }

  @override
  String get tagPaid => 'Paid';

  @override
  String get tagRefunded => 'Refunded';

  @override
  String get tagDepixReversed => 'Pix reversed';

  @override
  String get noSales => 'No sales in this period';

  @override
  String get alreadySent => 'Already sent';

  @override
  String owedRefundOf(String id) {
    return 'Refund of sale #$id';
  }

  @override
  String sendRef(String rail) {
    return 'Transfer reference ($rail)';
  }

  @override
  String get sendRefHelp => 'Pix: E2E code · crypto: transaction hash';

  @override
  String get ownerActionSent => 'confirm refund sent';

  @override
  String get ownerActionRefund => 'refund sale';

  @override
  String ownerPin(String action) {
    return 'Owner PIN: $action';
  }

  @override
  String get settingsPin => 'Settings PIN';

  @override
  String get fieldRequired => 'Required field';

  @override
  String get fieldBadNumber => 'Invalid value';

  @override
  String get pinForgotHint =>
      'Forgot the PIN? Only a factory reset reopens the settings.';

  @override
  String get galleryTab => 'Device gallery';

  @override
  String get cameraTab => 'Camera';

  @override
  String get galleryEmpty => 'No images on this device';

  @override
  String get galleryPerm => 'Tap to allow access to the device images';

  @override
  String get galleryDenied =>
      'Image access denied. Enable it in the device settings or reprovision the till.';

  @override
  String get noPinTitle => 'This till has no PIN';

  @override
  String get noPinBody =>
      'Settings and owner actions stay locked until the PIN is set by provisioning the device (tool/provision.py, with the device on the cable).';

  @override
  String get pinLabel => 'PIN';

  @override
  String get pinEnter => 'Enter';

  @override
  String get total => 'Total';

  @override
  String refundAt(String when, String reason) {
    return 'Refunded $when: $reason';
  }

  @override
  String get refundDrawerOut => 'left the drawer';

  @override
  String refundSentRef(String ref) {
    return 'sent $ref';
  }

  @override
  String get refundToSend => 'to send';

  @override
  String get refundSale => 'Refund sale';

  @override
  String get refundThisSale => 'Refund this sale?';

  @override
  String get refundReason => 'Refund reason';

  @override
  String get reasonQuit => 'Customer gave up';

  @override
  String get reasonDefect => 'Defective product';

  @override
  String get reasonTypo => 'Typing error';

  @override
  String get reasonOther => 'Other';

  @override
  String get reasonWhich => 'What is the reason?';

  @override
  String get reasonDetail => 'Detail (optional)';

  @override
  String refundDrawer(String amount) {
    return '$amount leaves the cash drawer now.';
  }

  @override
  String refundManual(String amount) {
    return 'You must return $amount outside the till (Pix, card, Lightning, crypto) and note the reference.';
  }

  @override
  String get refundFinal => 'The stock comes back. This cannot be undone.';

  @override
  String refundAmount(String amount) {
    return 'Refund $amount';
  }

  @override
  String get saleRefundedDone => 'Sale refunded';

  @override
  String get tabSale => 'Sale';

  @override
  String get tabCash => 'Cash drawer';

  @override
  String get tabStatement => 'Statement';

  @override
  String get tabStock => 'Stock';

  @override
  String get tabSettings => 'Settings';

  @override
  String get modeCatalog => 'Catalog';

  @override
  String get modePos => 'POS';

  @override
  String get shiftClosed => 'Till closed · tap to open';

  @override
  String shiftSince(String who, String when) {
    return '$who · till since $when';
  }

  @override
  String shiftStale(String who, String when) {
    return '$who · till since $when · close and check';
  }

  @override
  String get searchProductHint => 'Search product or code';

  @override
  String get catAll => 'All';

  @override
  String get catNew => 'Category';

  @override
  String cartItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get cartView => 'View cart';

  @override
  String get charge => 'Charge';

  @override
  String chargeAmount(String amount) {
    return 'Charge $amount';
  }

  @override
  String get chargeF2 => 'Charge (F2)';

  @override
  String get cartTitle => 'Cart';

  @override
  String get cartEmpty => 'Cart is empty';

  @override
  String get cartEmptyHint => 'Scan a barcode';

  @override
  String get cancelSale => 'Cancel sale';

  @override
  String cartEach(String price) {
    return '$price each';
  }

  @override
  String get removeOne => 'Remove one';

  @override
  String get addOne => 'Add one';

  @override
  String get posAmountLabel => 'Sale amount';

  @override
  String get posDescription => '+ Description';

  @override
  String get posDescriptionHide => 'Hide description';

  @override
  String get posDescriptionHint => 'Description (optional)';

  @override
  String get deskKeysIntro => 'The numeric keypad works too:';

  @override
  String get deskKeyCharge => 'charges';

  @override
  String get deskKeyErase => 'erases';

  @override
  String get deskKeyClear => 'clears';

  @override
  String get deskLastSales => 'Last sales';

  @override
  String get posMax => 'Maximum amount: R\$ 99,999.99';

  @override
  String get posClear => 'Clear all';

  @override
  String get posBackspace => 'Delete one digit';

  @override
  String batteryLow(String pct) {
    return 'Low battery ($pct%). Plug in the charger.';
  }

  @override
  String avisosCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n till notices',
      one: '1 till notice',
    );
    return '$_temp0';
  }

  @override
  String get avisosView => 'View';

  @override
  String get avisosTitle => 'Till notices';

  @override
  String resumeSale(String id) {
    return 'Sale #$id has a payment received and was not finished';
  }

  @override
  String get resume => 'Resume';

  @override
  String latePaid(String n) {
    return '$n payment(s) received outside a sale: check the statement';
  }

  @override
  String offersPending(String n) {
    return 'Exchange deposit to confirm ($n)';
  }

  @override
  String get offersDialogTitle => 'Exchange deposits';

  @override
  String get restoreTitle => 'Backup restore';

  @override
  String get staleTitle => 'Till from another day still open';

  @override
  String staleBody(String who, String id, String when) {
    return '$who opened till #$id on $when. Close it and check the cash before continuing.';
  }

  @override
  String get later => 'Later';

  @override
  String get closeNow => 'Close now';

  @override
  String stableOff(String error) {
    return 'USDT/USDC is off: $error';
  }

  @override
  String scanReadError(String error) {
    return 'Read error: $error';
  }

  @override
  String scanBox(String n, String name) {
    return 'Box with $n $name';
  }

  @override
  String pluNotKg(String plu) {
    return 'PLU $plu is registered as \"un\", change it to kg';
  }

  @override
  String scanned(String name) {
    return '$name scanned';
  }

  @override
  String scannedKg(String name, String qty) {
    return '$name $qty scanned';
  }

  @override
  String pluUnknown(String code) {
    return 'Scale PLU $code is not registered';
  }

  @override
  String codeUnknown(String code) {
    return 'Code $code is not registered';
  }

  @override
  String get pickVariant => 'Choose the variant (size, colour)';

  @override
  String soldByKg(String name) {
    return '$name is sold by the kilo: scan the scale label';
  }

  @override
  String get expiredTitle => 'Expired product in the cart';

  @override
  String expiredLine(String name, String qty) {
    return '$name: $qty expired';
  }

  @override
  String get sellAnyway => 'Sell anyway';

  @override
  String get sellAnywayAsk => 'Sell anyway?';

  @override
  String saleDone(String id) {
    return 'Sale #$id finished';
  }

  @override
  String saleDoneTotal(String id, String total) {
    return 'Sale #$id finished. Total $total';
  }

  @override
  String saleDoneChange(String id, String total, String change) {
    return 'Sale #$id finished. Total $total, change $change';
  }

  @override
  String get change => 'Change';

  @override
  String get print => 'Print';

  @override
  String get newSale => 'New sale';

  @override
  String printFailed(String error) {
    return 'Could not print: $error';
  }

  @override
  String lnCheckFailed(String error) {
    return 'Could not check pending Lightning payments: $error';
  }

  @override
  String mpCheckFailed(String error) {
    return 'Could not check pending Mercado Pago Pix: $error';
  }

  @override
  String totalAmount(String amount) {
    return 'Total $amount';
  }

  @override
  String get stockTitle => 'Stock';

  @override
  String get catName => 'Category name';

  @override
  String get chargingNow => 'Finishing the charge, try again in a moment';

  @override
  String get shiftOpenTitle => 'Open till';

  @override
  String get shiftWho => 'Who is on the till?';

  @override
  String get yourName => 'Your name';

  @override
  String get floatLabel => 'Cash in the drawer now (opening float)';

  @override
  String get floatInvalid => 'Invalid opening float';

  @override
  String get tapYourName => 'Tap your name';

  @override
  String get moveSangria => 'Cash out (take money)';

  @override
  String get moveSuprimento => 'Cash in (add money)';

  @override
  String get reasonLabel => 'Reason';

  @override
  String get reasonBank => 'Bank deposit';

  @override
  String get reasonSupplier => 'Supplier payment';

  @override
  String get reasonOwner => 'Owner withdrawal';

  @override
  String get reasonChange => 'Change top-up';

  @override
  String get reasonFloat => 'Extra float';

  @override
  String get registerPrint => 'Record and print';

  @override
  String get closeShiftTitle => 'Close till';

  @override
  String get changeShiftTitle => 'Change shift';

  @override
  String get expectedCash => 'Expected cash in the drawer';

  @override
  String get countedCash => 'Counted cash';

  @override
  String get invalidValue => 'Invalid amount';

  @override
  String get diffOk => 'Matches';

  @override
  String diffOver(String amount) {
    return 'Over by $amount';
  }

  @override
  String diffShort(String amount) {
    return 'Short by $amount';
  }

  @override
  String get diffReason => 'Reason for the difference';

  @override
  String whoTakesOver(String amount) {
    return 'Who takes over the till? (starts with $amount)';
  }

  @override
  String get theCountedValue => 'the counted amount';

  @override
  String get changeAndPrint => 'Change and print';

  @override
  String get closeAndPrint => 'Close and print';

  @override
  String shiftClosedReport(String id) {
    return 'Till #$id closed';
  }

  @override
  String get printAgain => 'Print again';

  @override
  String get shiftClosedTitle => 'Till closed';

  @override
  String shiftHeader(String id, String who, String when) {
    return 'Till #$id · $who · since $when';
  }

  @override
  String get rowFloat => 'Opening float';

  @override
  String get rowCashSales => 'Cash sales';

  @override
  String get rowSuprimentos => 'Cash in';

  @override
  String get rowSangrias => 'Cash out';

  @override
  String get rowRefundsCash => 'Cash refunds';

  @override
  String receivedHere(String n) {
    return 'Received on this till ($n sales)';
  }

  @override
  String parkedSales(String list) {
    return 'Open sales: $list';
  }

  @override
  String get movesTitle => 'Movements';

  @override
  String get kindSangriaWord => 'Cash out';

  @override
  String get kindSuprimentoWord => 'Cash in';

  @override
  String get pastShifts => 'Previous tills';

  @override
  String get pastMatched => 'matched';

  @override
  String pastDiff(String diff, String why) {
    return 'difference $diff: $why';
  }

  @override
  String get addAttendantFirst => 'Register another attendant in Settings';

  @override
  String mailNotQueued(String error) {
    return 'Closing e-mail not queued ($error): it will be tried again when the app opens';
  }

  @override
  String shiftTitle(String id) {
    return 'Till #$id';
  }

  @override
  String get stmtMail => 'Send by e-mail';

  @override
  String get stmtShiftNow => 'Current till';

  @override
  String get kpiNet => 'Net revenue';

  @override
  String get kpiProfit => 'Profit';

  @override
  String get kpiSales => 'Sales';

  @override
  String get kpiRefunds => 'Refunds';

  @override
  String get profitNoCost => 'sold without a registered cost';

  @override
  String get receivedByRail => 'Received by method';

  @override
  String get receivedTotal => 'Total received';

  @override
  String returnedRail(String rail) {
    return 'Returned $rail';
  }

  @override
  String outsideSales(String n) {
    return 'Outside a sale ($n)';
  }

  @override
  String get topSold => 'Best sellers';

  @override
  String get expiringTitle => 'Expiring lots';

  @override
  String get lotWord => 'lot';

  @override
  String get reconcileTitle => 'Reconciliation';

  @override
  String get canceledSales => 'Canceled sales';

  @override
  String diffLine(String id, String who, String why) {
    return 'Till #$id · $who: $why';
  }

  @override
  String get mailQueued => 'Statement queued for your e-mail';

  @override
  String mailLimit(String n) {
    return 'Limit of $n statements a day by e-mail (the till closing is not affected)';
  }

  @override
  String get mailDup =>
      'This statement was already sent or is queued for this hour';

  @override
  String get secReceiving => 'Receiving';

  @override
  String get secStore => 'Shop';

  @override
  String get secData => 'Data';

  @override
  String get secSecurity => 'Security';

  @override
  String get secFiscal => 'Tax';

  @override
  String get rowBank => 'Bank (Pix and card)';

  @override
  String get rowNetworks => 'Networks (USDT/USDC)';

  @override
  String get rowTillMode => 'Till mode';

  @override
  String get rowScreen => 'Screen turns off after';

  @override
  String get screenNever => 'Never';

  @override
  String get screen30 => '30 seconds';

  @override
  String get screen60 => '1 minute';

  @override
  String get screen300 => '5 minutes';

  @override
  String get rowAttendants => 'Attendants';

  @override
  String get rowAttendantsSub => 'Who can open the till';

  @override
  String get rowRails => 'Payment methods';

  @override
  String get rowRailsSub => 'Hide methods on this till\'s screen';

  @override
  String get rowPrintTest => 'Print test';

  @override
  String get rowPrintTestSub => 'Sample receipt, no sale';

  @override
  String get rowBackup => 'Backup and spreadsheets';

  @override
  String get rowBackupSub => 'Encrypted copy, restore, CSV';

  @override
  String get rowMail => 'Reports by e-mail';

  @override
  String get rowMailSub => 'Closing and statement for the owner';

  @override
  String get rowPin => 'Change PIN';

  @override
  String get rowLanguage => 'Language';

  @override
  String get rowFiscal => 'Taxes and invoices';

  @override
  String get soon => 'Coming soon';

  @override
  String get savedMsg => 'Saved';

  @override
  String printTestSent(String cols) {
    return 'Test sent to the printer ($cols columns)';
  }

  @override
  String get modeBoth => 'Both';

  @override
  String get modeCatalogSub => 'Cart and products';

  @override
  String get modePosSub => 'Just the amount, like a card machine';

  @override
  String get modeBothSub => 'Both, with a Catalog | POS switch on top';

  @override
  String get secBank => 'Bank';

  @override
  String get secNetworksShort => 'Networks';

  @override
  String wizardStep(String n, String total, String title) {
    return 'First setup $n/$total: $title';
  }

  @override
  String get wizardTitle => 'First setup';

  @override
  String get wizardPin => 'Enter the PIN to continue';

  @override
  String get wizardSaveContinue => 'Save and continue';

  @override
  String get wizardFinish => 'Finish';

  @override
  String get rowPanel => 'Store panel';

  @override
  String get rowPanelSub => 'This device\'s link to the panel';

  @override
  String get panelNotLinked => 'This device is not linked to the panel yet.';

  @override
  String get panelWaiting => 'Waiting for the owner to confirm in the panel';

  @override
  String get panelWaitingHow =>
      'In the panel, open Aparelhos and type this code:';

  @override
  String panelCodeUntil(String time) {
    return 'Valid until $time.';
  }

  @override
  String get panelBound => 'Linked to the panel';

  @override
  String get panelRetired => 'This device was deactivated by the panel.';

  @override
  String get panelDraining =>
      'This device is being retired from the panel: finish what is open';

  @override
  String panelLate(int n) {
    return '$n records were not sent to the panel: keep this device and contact IBIRAPAY support';
  }

  @override
  String get drainTitle => 'Device being retired: no new sale starts here';

  @override
  String drainOpen(String what) {
    return 'Finish: $what';
  }

  @override
  String get drainReady => 'All settled, only the panel has to finish.';

  @override
  String get drainSales => 'open sales';

  @override
  String get drainPayments => 'payments waiting';

  @override
  String get drainExpired => 'expired payments that can still arrive';

  @override
  String get drainRefunds => 'refunds to send';

  @override
  String get drainOffers => 'Solana offers to decide';

  @override
  String get drainShift => 'open shift';

  @override
  String get drainMail => 'reports to send';

  @override
  String get rowActivate => 'Activate this till with a code';

  @override
  String get rowActivateSub => 'Code from the store panel';

  @override
  String get activateRelay => 'Relay address';

  @override
  String get activateCode => 'Activation code';

  @override
  String get activateScan => 'Scan the panel\'s QR';

  @override
  String get activatePaste => 'Paste the panel link';

  @override
  String get activatePasteBad =>
      'What was pasted is not an activation link from the panel.';

  @override
  String activateHost(String host) {
    return 'This device will connect to $host';
  }

  @override
  String get activateGo => 'Activate';

  @override
  String get activateResuming =>
      'Finishing the activation that was interrupted…';

  @override
  String activateDone(String terminal, String shop) {
    return 'Activated: $terminal, store $shop.';
  }

  @override
  String get activateSyncOnly =>
      'This device now syncs with the panel. Taking payments needs the store set up in the panel.';

  @override
  String get panelFingerprint => 'Device fingerprint';

  @override
  String get panelFingerprintHint =>
      'The panel shows the same sequence: compare before confirming.';

  @override
  String get panelDamaged =>
      'This device\'s identity is damaged. Contact IBIRAPAY support.';

  @override
  String get qrScanTitle => 'Scan QR';

  @override
  String get qrNotRecognised =>
      'This is not the QR expected here. Point at the right one.';

  @override
  String get welcomeSubtitle => 'Let\'s set up this till in a few steps.';

  @override
  String get welcomeStart => 'Start';

  @override
  String get releaseTitle => 'Release payments';

  @override
  String get releaseExplain =>
      'This device syncs with the panel but cannot take payments yet (USDT/USDC). Make a code here and the owner types it in the panel.';

  @override
  String get releaseGenerate => 'Make a code';

  @override
  String get releaseGenerateAgain => 'Make another code';

  @override
  String get releaseHow =>
      'In the store panel open Aparelhos, pick this device and type this code:';

  @override
  String get releaseDone => 'Payments released: this device can take payments.';

  @override
  String get secWallet => 'Wallet';

  @override
  String get walletIntro =>
      'One 12-word wallet holds your Bitcoin (Lightning, via Spark) and your USDT and USDC (Polygon and Solana). One paper to keep.';

  @override
  String get walletNew => 'Generate 12 new words';

  @override
  String get walletRestore => 'Restore from file';

  @override
  String get walletTyped => 'or type the 12 words separated by spaces';

  @override
  String get walletOwn => 'Use my own wallets';

  @override
  String get walletCreated => 'Wallet created';

  @override
  String get walletLightning => 'Lightning (Spark)';

  @override
  String get walletReady => 'ready';

  @override
  String get walletPolygon => 'USDT and USDC on Polygon';

  @override
  String get walletSolana => 'USDT and USDC on Solana';

  @override
  String get walletLiquid => 'Liquid (DePix receiving)';

  @override
  String get walletKept =>
      'This device keeps only the Spark key. The USDT and USDC keys are not kept here: that money goes straight to your wallet.';

  @override
  String get walletOther => 'Use another wallet';

  @override
  String get walletOwnNote =>
      'You will enter your own wallets in the next steps: the Spark seed (or another Lightning) and the USDT and USDC addresses.';

  @override
  String get walletBackToWords => 'Back to the 12-word wallet';

  @override
  String get walletNeed =>
      'Generate or restore the 12-word wallet, or choose to use your own wallets.';

  @override
  String get sparkUsesWallet =>
      'Spark uses the 12-word wallet from the previous step.';

  @override
  String get networksFromWallet =>
      'Addresses of your 12-word wallet. The USDT and USDC you receive land straight in them.';

  @override
  String get fromWalletTag => 'from the wallet';

  @override
  String get signupAsk => 'Don\'t have an ibirapay account yet?';

  @override
  String get signupLink => 'Go here';

  @override
  String get signupRest => 'and sign up.';

  @override
  String get signupDialogHint =>
      'Point a phone camera at the QR, or type the address on another device.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get activateHowTitle => 'How to activate this till';

  @override
  String activateHow1(String host) {
    return 'Open your store panel: $host.';
  }

  @override
  String get activateHow2 => 'Open Aparelhos and choose Add device.';

  @override
  String get activateHow3Desktop =>
      'The panel shows the activation code. Type it below.';

  @override
  String get activateHow3Phone =>
      'The panel shows the activation code. Tap Scan the panel QR or type the code below.';

  @override
  String get activateHow4 =>
      'Tap Activate. If the code does not work, generate another in the panel.';

  @override
  String get recvBannerTitle => 'Account change requested by the panel';

  @override
  String recvBannerBody(String who) {
    return '$who asked to change where the money lands (on-chain wallet or Lightning). Check the destination and confirm with the PIN.';
  }

  @override
  String get recvBannerWaiting =>
      'Confirmed. Money only changes account when the panel completes the change.';

  @override
  String get recvReview => 'Review';

  @override
  String get recvDialogTitle => 'Change the receiving wallet';

  @override
  String get recvNewAddress =>
      'New address (compare with the panel, character by character)';

  @override
  String get recvPolygon => 'Polygon (USDT/USDC)';

  @override
  String get recvSolana => 'Solana (USDT/USDC)';

  @override
  String get recvPin => 'Owner PIN';

  @override
  String get recvConfirm => 'Confirm';

  @override
  String get recvDecline => 'Decline';

  @override
  String get recvLater => 'Later';

  @override
  String get lnFenced =>
      'A Lightning backend change is waiting for the panel. Confirm or decline it before charging by Lightning.';

  @override
  String get recvLightning => 'Lightning';

  @override
  String recvLndHost(String host) {
    return 'Remote LND at $host';
  }

  @override
  String recvCertFp(String fp) {
    return 'Certificate fingerprint: $fp';
  }

  @override
  String recvLndhubHost(String host) {
    return 'LndHub wallet at $host';
  }

  @override
  String get recvSparkNote =>
      'Each device uses its own Spark wallet; the seed never travels.';

  @override
  String get recvLnPermissions =>
      'The new key can create and look up invoices, it cannot pay.';

  @override
  String get panelKeyTitle => 'Panel key';

  @override
  String get panelKeyNone =>
      'No panel key stored: this device refuses account changes asked by the panel. Paste the key the panel shows under Receiving.';

  @override
  String get panelKeyPaste => 'Paste the panel key';

  @override
  String get panelKeyHint => 'ibirapay-panel-key-v1:…';

  @override
  String get panelKeyScan => 'Scan the panel\'s QR';

  @override
  String get panelFingerprintQrHint =>
      'On the panel, open Recebimento, choose \"Ler QR do aparelho\" and point the camera at this code.';

  @override
  String panelKeyPinned(String fingerprint) {
    return 'Key stored: $fingerprint. Compare it with what the panel shows.';
  }

  @override
  String get panelKeySave => 'Save';

  @override
  String updateAvailable(String version) {
    return 'New version $version available';
  }

  @override
  String get updateConfirmBody =>
      'The update runs only when no payment is in progress: no sale is lost.';

  @override
  String get updateAction => 'Update';

  @override
  String get updateWaiting => 'Waiting for a moment without payments…';

  @override
  String get updateDownloading => 'Downloading the update…';

  @override
  String get updateInstalling =>
      'Installing the update. The till reopens by itself.';

  @override
  String updateFailed(String why) {
    return 'The update did not finish: $why';
  }

  @override
  String get updateMissingFiles =>
      'the site did not publish this version\'s files';

  @override
  String get updateDownloadFailed => 'the download failed or did not match';

  @override
  String get updateSignatureFailed => 'the release signature does not verify';

  @override
  String updateAptHint(String version) {
    return 'Version $version available. This install came from apt: run sudo apt update && sudo apt install ibirapay-pdv';
  }

  @override
  String get depixPayerTitle => 'Payer details (required by DePix)';

  @override
  String get depixPayerName => 'Payer\'s full name';

  @override
  String get depixPayerTax => 'CPF or CNPJ (digits only)';
}
