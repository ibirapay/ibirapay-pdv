// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get langPt => 'Português';

  @override
  String get langEn => 'English';

  @override
  String get langEs => 'Español';

  @override
  String get paymentVia => 'Pago vía';

  @override
  String get payTitle => 'Cobrar';

  @override
  String payTitleSale(String id) {
    return 'Cobrar · venta #$id';
  }

  @override
  String get payTotal => 'Total a cobrar';

  @override
  String get payRemaining => 'Falta cobrar';

  @override
  String payTotalPaid(String total, String paid) {
    return 'Total $total · pagado $paid';
  }

  @override
  String get payChoose => 'Elija la forma de pago';

  @override
  String get payBackToCart => 'Volver al carrito';

  @override
  String get payVia => 'Pago vía';

  @override
  String get railPix => 'Pix';

  @override
  String get railPixSub => 'Confirmación en segundos';

  @override
  String get railCard => 'Tarjeta';

  @override
  String get railCardSub => 'Crédito o débito';

  @override
  String get railDebit => 'Tarjeta de débito';

  @override
  String get railCredit => 'Tarjeta de crédito';

  @override
  String get railCardTap => 'Tarjeta · Tap en la app MP';

  @override
  String get railCardQr => 'Tarjeta · QR en el celular';

  @override
  String get railBitcoin => 'Bitcoin';

  @override
  String get railBitcoinSub => 'Lightning';

  @override
  String get railStable => 'Stablecoin';

  @override
  String get railStableSub => 'USDT o USDC';

  @override
  String get railCash => 'Efectivo';

  @override
  String get railCashSub => 'Calcula el cambio';

  @override
  String get cardWhich => '¿Débito o crédito?';

  @override
  String get statusPending => 'esperando';

  @override
  String get statusSettled => 'recibido';

  @override
  String get statusExpired => 'vencido';

  @override
  String get statusLate => 'fuera de la venta';

  @override
  String detailChange(String received, String change) {
    return 'recibido $received, cambio $change';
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
  String get cancelCharge => 'Cancelar cobro';

  @override
  String get endCharge => 'Cerrar cobro';

  @override
  String get exchangeToConfirm => 'Depósito de exchange por confirmar';

  @override
  String get exchangeDeposit => 'Depósito de exchange';

  @override
  String get close => 'Cerrar';

  @override
  String get back => 'Volver';

  @override
  String saleNotFinished(String error) {
    return 'Venta NO finalizada: $error';
  }

  @override
  String get mpStillProcessing =>
      'Mercado Pago todavía está procesando un pago de este cobro: espere.';

  @override
  String cancelFailed(String error) {
    return 'No se pudo cancelar: $error';
  }

  @override
  String amountTitle(String rail, String amount) {
    return '$rail · falta $amount';
  }

  @override
  String get amountReceived => 'Monto recibido';

  @override
  String get amountValue => 'Monto';

  @override
  String get amountInvalid => 'Monto inválido';

  @override
  String amountChange(String amount) {
    return 'Cambio $amount';
  }

  @override
  String get amountOver => 'Mayor que lo que falta';

  @override
  String amountWillRemain(String amount) {
    return 'Quedará $amount para otra forma';
  }

  @override
  String get refNsu => 'NSU / autorización (opcional)';

  @override
  String get refPix => 'ID de la transacción Pix (opcional)';

  @override
  String get confirmCash => 'Recibido';

  @override
  String get confirmPixQr => 'Generar QR Pix';

  @override
  String get confirmPixBank => 'Pix verificado en la app del banco';

  @override
  String get confirmLn => 'Generar QR Lightning';

  @override
  String get confirmStable => 'Elegir USDT o USDC';

  @override
  String get confirmCardQr => 'Generar QR de tarjeta';

  @override
  String get confirmTap => 'Cobrar en la app (Tap)';

  @override
  String get confirmCardMachine => 'Aprobado en la terminal';

  @override
  String lnTitle(String amount, String sats) {
    return 'Bitcoin Lightning · $amount = $sats sats';
  }

  @override
  String get copy => 'Copiar';

  @override
  String get copyInvoice => 'Copiar invoice';

  @override
  String get copyAddress => 'Copiar dirección';

  @override
  String get copyPix => 'Copiar código Pix';

  @override
  String get copyLink => 'Copiar enlace';

  @override
  String stablePayWith(String amount) {
    return 'Pagar $amount con';
  }

  @override
  String stableWhichNetwork(String coin) {
    return '$coin · ¿en qué red?';
  }

  @override
  String get noShopAddress => 'sin dirección de la tienda';

  @override
  String polygonTitle(String coin, String amount) {
    return '$coin Polygon · $amount';
  }

  @override
  String polygonHint(String units, String fee) {
    return 'Envíe $units por la red POLYGON. Debe llegar ese monto exacto: la comisión de retiro del exchange es del cliente. Incluye comisión de red de $fee.';
  }

  @override
  String solanaTitle(String coin, String amount) {
    return '$coin Solana · $amount';
  }

  @override
  String solanaHint(String units, String fee) {
    return 'Escanee con la billetera (Phantom, Solflare, Backpack): $units para la tienda + comisión IBIRAPAY de $fee, más la comisión de red en SOL.';
  }

  @override
  String get solanaExchange => '¿Paga desde un exchange?';

  @override
  String solanaExchangeHint(String units) {
    return 'Envíe exactamente $units por la red SOLANA a esta dirección. Debe llegar ese monto exacto: la comisión de retiro del exchange es del cliente.';
  }

  @override
  String exchangeBusyAny(String coin) {
    return 'Otro cobro de exchange en $coin está abierto (en esta u otra caja): reciba o cierre ese primero.';
  }

  @override
  String exchangeBusy(String coin) {
    return 'Otro cobro de exchange en $coin está abierto: reciba o cierre ese primero.';
  }

  @override
  String get endChargeTitle => '¿Cerrar el cobro?';

  @override
  String get endChargeBody =>
      'Cierre solo si el cliente NO va a enviar nada más. El resto de la venta queda libre ahora para otra forma de pago. Lo ya enviado entra en la venta (la red se verifica por unos 3 minutos). Lo enviado después queda registrado fuera de la venta.';

  @override
  String get lnStopBody =>
      'Cierre solo si el cliente NO va a pagar este QR. El importe queda libre ahora para otra forma de pago. El cobro sigue en el nodo Lightning: si paga antes de que otra forma cubra la venta, entra en esta venta; si paga después, queda registrado fuera de la venta.';

  @override
  String get showQr => 'Mostrar el QR de nuevo';

  @override
  String get cancelTapTitle => '¿Cancelar el Tap?';

  @override
  String cancelTapBody(String amount) {
    return 'Cancele solo si NO cobró $amount en la app Mercado Pago. Un Tap cobrado después no entra en esta venta.';
  }

  @override
  String get confirmIpTap => 'Cobrar en la app InfinitePay';

  @override
  String ipTapTitle(String amount) {
    return 'Aproximación · $amount';
  }

  @override
  String get ipTapHint =>
      'Termine en la app InfinitePay: el cliente acerca la tarjeta. Esta pantalla se cierra sola cuando InfinitePay responda.';

  @override
  String cancelIpTapBody(String amount) {
    return 'Cancele solo si InfinitePay NO cobró $amount: revise la app InfinitePay. Un cobro aprobado que llegue después todavía entra en esta venta.';
  }

  @override
  String get ipTapFailed =>
      'InfinitePay no aprobó el cobro. Intente de nuevo o use otro medio de pago.';

  @override
  String get testNoMoney => 'PRUEBA, SIN DINERO REAL · ';

  @override
  String get testShort => 'PRUEBA · ';

  @override
  String pixTitle(String amount) {
    return 'Pix · $amount';
  }

  @override
  String cardTitle(String amount) {
    return 'Tarjeta · $amount';
  }

  @override
  String get cardHint =>
      'El cliente lo escanea y paga con tarjeta en su propio celular';

  @override
  String tapTitle(String amount) {
    return 'Tap · $amount';
  }

  @override
  String tapHint(String amount) {
    return 'Cobre exactamente $amount en la app Mercado Pago (Cobrar > Tap) y acerque la tarjeta';
  }

  @override
  String stableReceived(String got, String total, String coin) {
    return 'Recibido $got de $total $coin';
  }

  @override
  String stableMissing(String missing) {
    return ' · faltan $missing';
  }

  @override
  String partialPaid(String got, String total, String missing) {
    return 'Pago PARCIAL: $got de $total. Falta $missing en otra forma de pago.';
  }

  @override
  String get chargeOverdue =>
      'Cobro vencido: lo ya enviado todavía se está verificando';

  @override
  String get paymentReceived => 'Pago recibido';

  @override
  String get chargeExpired => 'Cobro vencido';

  @override
  String waitingExpires(String time) {
    return 'Esperando el pago · vence en $time';
  }

  @override
  String get understood => 'Entendido';

  @override
  String get closeQr => 'Cerrar QR';

  @override
  String offerArrived(String units, String coin, String time) {
    return 'Llegó $units$coin de un exchange a las $time. Confirme solo si el cliente mostró este retiro.';
  }

  @override
  String get notThisSale => 'No es de esta venta';

  @override
  String get confirm => 'Confirmar';

  @override
  String get productsTitle => 'Productos';

  @override
  String get newGroupTooltip => 'Nuevo producto con variantes (talla, color)';

  @override
  String get stockCount => 'Conteo de inventario';

  @override
  String countSaved(String n) {
    return 'Conteo guardado: $n producto(s) ajustado(s)';
  }

  @override
  String get countShort => 'Conteo';

  @override
  String get newProduct => 'Nuevo producto';

  @override
  String get searchHint => 'Buscar por nombre o código';

  @override
  String get noProducts => 'Ningún producto';

  @override
  String get groupSub => 'Producto con variantes (talla, color)';

  @override
  String get newVariant => 'Nueva variante';

  @override
  String addedOne(String name) {
    return '+1 $name';
  }

  @override
  String get moveStock => 'Mover inventario';

  @override
  String get edit => 'Editar';

  @override
  String get tagLow => 'Stock bajo';

  @override
  String get tagNegative => 'Stock negativo';

  @override
  String get tagExpiredLot => 'Lote vencido';

  @override
  String get editProduct => 'Editar producto';

  @override
  String newWeighed(String plu) {
    return 'Nuevo producto pesado (PLU de la balanza $plu)';
  }

  @override
  String get photo => 'Foto';

  @override
  String get addPhoto => 'Agregar foto';

  @override
  String get changePhoto => 'Cambiar foto';

  @override
  String get gtinBad =>
      'El dígito verificador no coincide: se usará como código interno';

  @override
  String get nameLabel => 'Nombre';

  @override
  String get pricePerKg => 'Precio por kg (R\$)';

  @override
  String get priceLabel => 'Precio (R\$)';

  @override
  String get soldBy => 'Se vende por';

  @override
  String get unitUn => 'Unidad';

  @override
  String get unitKg => 'Kilo (kg)';

  @override
  String get costPerKg => 'Costo por kg (R\$), opcional';

  @override
  String get costLabel => 'Costo (R\$), opcional';

  @override
  String get costHelp => 'Para la ganancia en el extracto';

  @override
  String get initStockKg => 'Stock inicial (kg)';

  @override
  String get initStockUn => 'Stock inicial (unidades)';

  @override
  String stockUseMove(String qty) {
    return 'Stock: $qty (use \"Mover inventario\")';
  }

  @override
  String get trackLots => 'Controlar lote y vencimiento';

  @override
  String get trackLotsSub =>
      'La entrada pide el lote; la venta sale primero de lo que vence antes';

  @override
  String get minKg => 'Avisar cuando queden (kg)';

  @override
  String get minUn => 'Avisar cuando queden (unidades)';

  @override
  String get formInvalid =>
      'Complete código, nombre, precio, costo y stock válidos';

  @override
  String get codeTaken => 'Código ya registrado';

  @override
  String saveError(String error) {
    return 'Error al guardar: $error';
  }

  @override
  String photoError(String error) {
    return 'No pude obtener la foto: $error';
  }

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get kindPurchase => 'Compra';

  @override
  String get kindLoss => 'Pérdida';

  @override
  String get kindReturn => 'Devolución';

  @override
  String get kindAdjust => 'Ajuste';

  @override
  String get kindCount => 'Conteo';

  @override
  String get kindSale => 'Venta';

  @override
  String get kindRefund => 'Reembolso';

  @override
  String get kindBox => 'Compra por caja';

  @override
  String stockNowOf(String name) {
    return '$name · stock actual ';
  }

  @override
  String get box => 'Caja';

  @override
  String packChip(String label, String n) {
    return '$label · $n un';
  }

  @override
  String get howManyBoxes => 'Cuántas cajas';

  @override
  String get boxCost => 'Costo de la caja (R\$), opcional';

  @override
  String get boxCostHelp => 'Actualiza el costo de cada unidad';

  @override
  String get qtyKg => 'Cantidad (kg)';

  @override
  String get qtyUn => 'Cantidad (unidades)';

  @override
  String get adjustHelp => 'Use - para quitar';

  @override
  String get lot => 'Lote';

  @override
  String get expiryOptional => 'Vencimiento (día/mes/año), opcional';

  @override
  String get noteOptional => 'Observación (opcional)';

  @override
  String get lots => 'Lotes';

  @override
  String expiresOn(String date) {
    return ' · vence $date';
  }

  @override
  String get lastMoves => 'Últimos movimientos';

  @override
  String get lastMovesNone => 'Últimos movimientos: ninguno';

  @override
  String get enterLot => 'Ingrese el lote';

  @override
  String get badExpiry =>
      'Vencimiento inválido: use día/mes/año, ej.: 30/11/2026';

  @override
  String get enterBoxes => 'Ingrese cuántas cajas';

  @override
  String get badBoxCost => 'Costo de la caja inválido';

  @override
  String get enterQty => 'Ingrese la cantidad';

  @override
  String get saveCount => 'Guardar conteo';

  @override
  String systemQty(String qty) {
    return 'sistema: $qty';
  }

  @override
  String badQtyIn(String name) {
    return 'Cantidad inválida en $name';
  }

  @override
  String boxOf(String name) {
    return 'Caja de $name';
  }

  @override
  String get boxBarcode => 'Código de barras de la caja';

  @override
  String get unitsInBox => 'Unidades dentro de la caja';

  @override
  String get boxNameOpt => 'Nombre (opcional), ej.: fardo';

  @override
  String get boxesTitle => 'Cajas (compra por caja, venta por unidad)';

  @override
  String get removeBox => 'Quitar caja';

  @override
  String get addBox => 'Agregar caja';

  @override
  String get groupTitle => 'Producto con variantes';

  @override
  String get groupNameLabel => 'Nombre (ej.: Camiseta)';

  @override
  String get groupNameHelp =>
      'Luego registra talla/color, cada uno con su código y precio';

  @override
  String get continueLabel => 'Continuar';

  @override
  String newVariantOf(String name) {
    return 'Nueva variante de $name';
  }

  @override
  String get variantLabel => 'Variante (ej.: M, azul)';

  @override
  String get barcodeOrInternal => 'Código de barras o interno';

  @override
  String get variantNumbers => 'Precio, costo y stock deben ser números';

  @override
  String noVariantsYet(String name) {
    return '$name aún no tiene variantes';
  }

  @override
  String get scanTitle => 'Leer código';

  @override
  String get torch => 'Linterna';

  @override
  String scanCameraOff(String code) {
    return 'Cámara no disponible ($code). Permita que la app use la cámara.';
  }

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String lastCode(String code) {
    return 'Último código: $code';
  }

  @override
  String get scanDone => 'Terminar';

  @override
  String get scanHint => 'Apunte al código de barras';

  @override
  String get photoTitle => 'Foto del producto';

  @override
  String cameraOff(String error) {
    return 'Cámara no disponible: $error';
  }

  @override
  String shotFailed(String error) {
    return 'No pude tomar la foto: $error';
  }

  @override
  String get takePhoto => 'Tomar foto';

  @override
  String get centerProduct => 'Centre el producto en el recuadro';

  @override
  String get salesTitle => 'Ventas y reembolsos';

  @override
  String get periodToday => 'Hoy';

  @override
  String get periodYesterday => 'Ayer';

  @override
  String get periodWeek => '7 días';

  @override
  String owedTitle(String n) {
    return 'Reembolsos por enviar ($n)';
  }

  @override
  String get salesSection => 'Ventas';

  @override
  String saleNo(String id) {
    return 'Venta #$id';
  }

  @override
  String get tagPaid => 'Pagada';

  @override
  String get tagRefunded => 'Reembolsada';

  @override
  String get tagDepixReversed => 'Pix revertida';

  @override
  String get noSales => 'Ninguna venta en el período';

  @override
  String get alreadySent => 'Ya envié';

  @override
  String owedRefundOf(String id) {
    return 'Reembolso de la venta #$id';
  }

  @override
  String sendRef(String rail) {
    return 'Referencia del envío ($rail)';
  }

  @override
  String get sendRefHelp => 'Pix: código E2E · cripto: hash de la transacción';

  @override
  String get ownerActionSent => 'confirmar reembolso enviado';

  @override
  String get ownerActionRefund => 'reembolsar venta';

  @override
  String ownerPin(String action) {
    return 'PIN del dueño: $action';
  }

  @override
  String get settingsPin => 'PIN de la configuración';

  @override
  String get fieldRequired => 'Campo obligatorio';

  @override
  String get fieldBadNumber => 'Valor inválido';

  @override
  String get pinForgotHint =>
      '¿Olvidaste el PIN? Solo un restablecimiento de fábrica reabre la configuración.';

  @override
  String get galleryTab => 'Galería del aparato';

  @override
  String get cameraTab => 'Cámara';

  @override
  String get galleryEmpty => 'Ninguna imagen en el aparato';

  @override
  String get galleryPerm =>
      'Toca para permitir el acceso a las imágenes del aparato';

  @override
  String get galleryDenied =>
      'Acceso a las imágenes denegado. Habilítalo en los ajustes del aparato o reprovisiona el terminal.';

  @override
  String get noPinTitle => 'Esta caja no tiene PIN';

  @override
  String get noPinBody =>
      'La configuración y las acciones del dueño quedan cerradas hasta que el PIN se defina al aprovisionar el equipo (tool/provision.py, con el equipo en el cable).';

  @override
  String get pinLabel => 'PIN';

  @override
  String get pinEnter => 'Entrar';

  @override
  String get total => 'Total';

  @override
  String refundAt(String when, String reason) {
    return 'Reembolso el $when: $reason';
  }

  @override
  String get refundDrawerOut => 'salió de la caja';

  @override
  String refundSentRef(String ref) {
    return 'enviado $ref';
  }

  @override
  String get refundToSend => 'por enviar';

  @override
  String get refundSale => 'Reembolsar venta';

  @override
  String get refundThisSale => '¿Reembolsar esta venta?';

  @override
  String get refundReason => 'Motivo del reembolso';

  @override
  String get reasonQuit => 'El cliente desistió';

  @override
  String get reasonDefect => 'Producto con defecto';

  @override
  String get reasonTypo => 'Error de digitación';

  @override
  String get reasonOther => 'Otro';

  @override
  String get reasonWhich => '¿Cuál es el motivo?';

  @override
  String get reasonDetail => 'Detalle (opcional)';

  @override
  String refundDrawer(String amount) {
    return 'Salen $amount del efectivo de la caja ahora.';
  }

  @override
  String refundManual(String amount) {
    return 'Debe devolver $amount por fuera (Pix, tarjeta, Lightning, cripto) y anotar la referencia.';
  }

  @override
  String get refundFinal => 'El stock vuelve. Esto no se puede deshacer.';

  @override
  String refundAmount(String amount) {
    return 'Reembolsar $amount';
  }

  @override
  String get saleRefundedDone => 'Venta reembolsada';

  @override
  String get tabSale => 'Venta';

  @override
  String get tabCash => 'Caja';

  @override
  String get tabStatement => 'Extracto';

  @override
  String get tabStock => 'Inventario';

  @override
  String get tabSettings => 'Ajustes';

  @override
  String get modeCatalog => 'Catálogo';

  @override
  String get modePos => 'POS';

  @override
  String get shiftClosed => 'Caja cerrada · toque para abrir';

  @override
  String shiftSince(String who, String when) {
    return '$who · caja desde $when';
  }

  @override
  String shiftStale(String who, String when) {
    return '$who · caja desde $when · cierre y revise';
  }

  @override
  String get searchProductHint => 'Buscar producto o código';

  @override
  String get catAll => 'Todos';

  @override
  String get catNew => 'Categoría';

  @override
  String cartItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n artículos',
      one: '1 artículo',
    );
    return '$_temp0';
  }

  @override
  String get cartView => 'Ver carrito';

  @override
  String get charge => 'Cobrar';

  @override
  String chargeAmount(String amount) {
    return 'Cobrar $amount';
  }

  @override
  String get chargeF2 => 'Cobrar (F2)';

  @override
  String get cartTitle => 'Carrito';

  @override
  String get cartEmpty => 'Carrito vacío';

  @override
  String get cartEmptyHint => 'Lea un código de barras';

  @override
  String get cancelSale => 'Cancelar venta';

  @override
  String cartEach(String price) {
    return '$price c/u';
  }

  @override
  String get removeOne => 'Quitar uno';

  @override
  String get addOne => 'Agregar uno';

  @override
  String get posAmountLabel => 'Valor de la venta';

  @override
  String get posDescription => '+ Descripción';

  @override
  String get posDescriptionHide => 'Ocultar descripción';

  @override
  String get posDescriptionHint => 'Descripción (opcional)';

  @override
  String get deskKeysIntro => 'También vale el teclado numérico:';

  @override
  String get deskKeyCharge => 'cobra';

  @override
  String get deskKeyErase => 'borra';

  @override
  String get deskKeyClear => 'limpia';

  @override
  String get deskLastSales => 'Últimas ventas';

  @override
  String get posMax => 'Valor máximo: R\$ 99.999,99';

  @override
  String get posClear => 'Borrar todo';

  @override
  String get posBackspace => 'Borrar un dígito';

  @override
  String batteryLow(String pct) {
    return 'Batería baja ($pct%). Conecte el cargador.';
  }

  @override
  String avisosCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n avisos de la caja',
      one: '1 aviso de la caja',
    );
    return '$_temp0';
  }

  @override
  String get avisosView => 'Ver';

  @override
  String get avisosTitle => 'Avisos de la caja';

  @override
  String resumeSale(String id) {
    return 'La venta #$id tiene un pago recibido y no se terminó';
  }

  @override
  String get resume => 'Retomar';

  @override
  String latePaid(String n) {
    return '$n pago(s) recibido(s) fuera de una venta: revise el extracto';
  }

  @override
  String offersPending(String n) {
    return 'Depósito de exchange por confirmar ($n)';
  }

  @override
  String get offersDialogTitle => 'Depósitos de exchange';

  @override
  String get restoreTitle => 'Restauración de respaldo';

  @override
  String get staleTitle => 'Caja de otro día aún abierta';

  @override
  String staleBody(String who, String id, String when) {
    return '$who abrió la caja #$id el $when. Ciérrela y revise el efectivo antes de seguir.';
  }

  @override
  String get later => 'Después';

  @override
  String get closeNow => 'Cerrar ahora';

  @override
  String stableOff(String error) {
    return 'USDT/USDC apagado: $error';
  }

  @override
  String scanReadError(String error) {
    return 'Error de lectura: $error';
  }

  @override
  String scanBox(String n, String name) {
    return 'Caja con $n $name';
  }

  @override
  String pluNotKg(String plu) {
    return 'El PLU $plu está registrado como \"un\", cámbielo a kg';
  }

  @override
  String scanned(String name) {
    return '$name escaneado';
  }

  @override
  String scannedKg(String name, String qty) {
    return '$name $qty escaneado';
  }

  @override
  String pluUnknown(String code) {
    return 'PLU $code de la balanza no registrado';
  }

  @override
  String codeUnknown(String code) {
    return 'Código $code no registrado';
  }

  @override
  String get pickVariant => 'Elija la variante (talla, color)';

  @override
  String soldByKg(String name) {
    return '$name se vende por kilo: lea la etiqueta de la balanza';
  }

  @override
  String get expiredTitle => 'Producto vencido en el carrito';

  @override
  String expiredLine(String name, String qty) {
    return '$name: $qty vencido(s)';
  }

  @override
  String get sellAnyway => 'Vender de todos modos';

  @override
  String get sellAnywayAsk => '¿Vender de todos modos?';

  @override
  String saleDone(String id) {
    return 'Venta #$id finalizada';
  }

  @override
  String saleDoneTotal(String id, String total) {
    return 'Venta #$id finalizada. Total $total';
  }

  @override
  String saleDoneChange(String id, String total, String change) {
    return 'Venta #$id finalizada. Total $total, cambio $change';
  }

  @override
  String get change => 'Cambio';

  @override
  String get print => 'Imprimir';

  @override
  String get newSale => 'Nueva venta';

  @override
  String printFailed(String error) {
    return 'No imprimí: $error';
  }

  @override
  String lnCheckFailed(String error) {
    return 'No pude revisar los pagos Lightning pendientes: $error';
  }

  @override
  String mpCheckFailed(String error) {
    return 'No pude revisar los Pix de Mercado Pago pendientes: $error';
  }

  @override
  String totalAmount(String amount) {
    return 'Total $amount';
  }

  @override
  String get stockTitle => 'Inventario';

  @override
  String get catName => 'Nombre de la categoría';

  @override
  String get chargingNow =>
      'Finalizando el cobro, intente de nuevo en un momento';

  @override
  String get shiftOpenTitle => 'Abrir caja';

  @override
  String get shiftWho => '¿Quién está en la caja?';

  @override
  String get yourName => 'Su nombre';

  @override
  String get floatLabel => 'Efectivo en el cajón ahora (fondo de caja)';

  @override
  String get floatInvalid => 'Fondo de caja inválido';

  @override
  String get tapYourName => 'Toque su nombre';

  @override
  String get moveSangria => 'Retiro (sacar dinero)';

  @override
  String get moveSuprimento => 'Aporte (poner dinero)';

  @override
  String get reasonLabel => 'Motivo';

  @override
  String get reasonBank => 'Depósito en el banco';

  @override
  String get reasonSupplier => 'Pago a proveedor';

  @override
  String get reasonOwner => 'Retiro del dueño';

  @override
  String get reasonChange => 'Refuerzo de cambio';

  @override
  String get reasonFloat => 'Fondo adicional';

  @override
  String get registerPrint => 'Registrar e imprimir';

  @override
  String get closeShiftTitle => 'Cerrar caja';

  @override
  String get changeShiftTitle => 'Cambiar turno';

  @override
  String get expectedCash => 'Efectivo esperado en el cajón';

  @override
  String get countedCash => 'Efectivo contado';

  @override
  String get invalidValue => 'Valor inválido';

  @override
  String get diffOk => 'Coincide';

  @override
  String diffOver(String amount) {
    return 'Sobra $amount';
  }

  @override
  String diffShort(String amount) {
    return 'Falta $amount';
  }

  @override
  String get diffReason => 'Motivo de la diferencia';

  @override
  String whoTakesOver(String amount) {
    return '¿Quién asume la caja? (empieza con $amount)';
  }

  @override
  String get theCountedValue => 'el valor contado';

  @override
  String get changeAndPrint => 'Cambiar e imprimir';

  @override
  String get closeAndPrint => 'Cerrar e imprimir';

  @override
  String shiftClosedReport(String id) {
    return 'Caja #$id cerrada';
  }

  @override
  String get printAgain => 'Imprimir de nuevo';

  @override
  String get shiftClosedTitle => 'Caja cerrada';

  @override
  String shiftHeader(String id, String who, String when) {
    return 'Caja #$id · $who · desde $when';
  }

  @override
  String get rowFloat => 'Fondo de caja';

  @override
  String get rowCashSales => 'Ventas en efectivo';

  @override
  String get rowSuprimentos => 'Aportes';

  @override
  String get rowSangrias => 'Retiros';

  @override
  String get rowRefundsCash => 'Reembolsos en efectivo';

  @override
  String receivedHere(String n) {
    return 'Recibido en esta caja ($n ventas)';
  }

  @override
  String parkedSales(String list) {
    return 'Ventas abiertas: $list';
  }

  @override
  String get movesTitle => 'Movimientos';

  @override
  String get kindSangriaWord => 'Retiro';

  @override
  String get kindSuprimentoWord => 'Aporte';

  @override
  String get pastShifts => 'Cajas anteriores';

  @override
  String get pastMatched => 'coincidió';

  @override
  String pastDiff(String diff, String why) {
    return 'diferencia $diff: $why';
  }

  @override
  String get addAttendantFirst => 'Registre otro cajero en Ajustes';

  @override
  String mailNotQueued(String error) {
    return 'Correo del cierre no encolado ($error): se intentará de nuevo al abrir la aplicación';
  }

  @override
  String shiftTitle(String id) {
    return 'Caja #$id';
  }

  @override
  String get stmtMail => 'Enviar por correo';

  @override
  String get stmtShiftNow => 'Caja actual';

  @override
  String get kpiNet => 'Facturación neta';

  @override
  String get kpiProfit => 'Ganancia';

  @override
  String get kpiSales => 'Ventas';

  @override
  String get kpiRefunds => 'Reembolsos';

  @override
  String get profitNoCost => 'vendido sin costo registrado';

  @override
  String get receivedByRail => 'Recibido por medio';

  @override
  String get receivedTotal => 'Total recibido';

  @override
  String returnedRail(String rail) {
    return 'Devuelto $rail';
  }

  @override
  String outsideSales(String n) {
    return 'Fuera de una venta ($n)';
  }

  @override
  String get topSold => 'Más vendidos';

  @override
  String get expiringTitle => 'Vencimientos';

  @override
  String get lotWord => 'lote';

  @override
  String get reconcileTitle => 'Conciliación';

  @override
  String get canceledSales => 'Ventas canceladas';

  @override
  String diffLine(String id, String who, String why) {
    return 'Caja #$id · $who: $why';
  }

  @override
  String get mailQueued => 'Extracto en cola para su correo';

  @override
  String mailLimit(String n) {
    return 'Límite de $n extractos por día por correo (el cierre de caja no se ve afectado)';
  }

  @override
  String get mailDup => 'Este extracto ya se envió o está en cola esta hora';

  @override
  String get secReceiving => 'Cobros';

  @override
  String get secStore => 'Tienda';

  @override
  String get secData => 'Datos';

  @override
  String get secSecurity => 'Seguridad';

  @override
  String get secFiscal => 'Fiscal';

  @override
  String get rowBank => 'Banco (Pix y tarjeta)';

  @override
  String get rowNetworks => 'Redes (USDT/USDC)';

  @override
  String get rowTillMode => 'Modo de la caja';

  @override
  String get rowScreen => 'La pantalla se apaga después de';

  @override
  String get screenNever => 'Nunca';

  @override
  String get screen30 => '30 segundos';

  @override
  String get screen60 => '1 minuto';

  @override
  String get screen300 => '5 minutos';

  @override
  String get rowAttendants => 'Cajeros';

  @override
  String get rowAttendantsSub => 'Quién puede abrir la caja';

  @override
  String get rowRails => 'Formas de pago';

  @override
  String get rowRailsSub => 'Ocultar formas en la pantalla de esta caja';

  @override
  String get rowPrintTest => 'Imprimir prueba';

  @override
  String get rowPrintTestSub => 'Comprobante de ejemplo, sin venta';

  @override
  String get rowBackup => 'Respaldo y planillas';

  @override
  String get rowBackupSub => 'Copia cifrada, restaurar, CSV';

  @override
  String get rowMail => 'Informes por correo';

  @override
  String get rowMailSub => 'Cierre y extracto para el dueño';

  @override
  String get rowPin => 'Cambiar PIN';

  @override
  String get rowLanguage => 'Idioma';

  @override
  String get rowFiscal => 'Impuestos y factura';

  @override
  String get soon => 'Próximamente';

  @override
  String get savedMsg => 'Guardado';

  @override
  String printTestSent(String cols) {
    return 'Prueba enviada a la impresora ($cols columnas)';
  }

  @override
  String get modeBoth => 'Ambos';

  @override
  String get modeCatalogSub => 'Carrito y productos';

  @override
  String get modePosSub => 'Solo el valor, como la terminal';

  @override
  String get modeBothSub => 'Los dos, con el interruptor Catálogo | POS arriba';

  @override
  String get secBank => 'Banco';

  @override
  String get secNetworksShort => 'Redes';

  @override
  String wizardStep(String n, String total, String title) {
    return 'Configuración inicial $n/$total: $title';
  }

  @override
  String get wizardTitle => 'Configuración inicial';

  @override
  String get wizardPin => 'Ingrese el PIN para continuar';

  @override
  String get wizardSaveContinue => 'Guardar y continuar';

  @override
  String get wizardFinish => 'Terminar';

  @override
  String get rowPanel => 'Panel de la tienda';

  @override
  String get rowPanelSub => 'Vínculo de este dispositivo con el panel';

  @override
  String get panelNotLinked =>
      'Este dispositivo aún no está vinculado al panel.';

  @override
  String get panelWaiting => 'Esperando que la dueña confirme en el panel';

  @override
  String get panelWaitingHow =>
      'En el panel, abra Aparelhos y escriba este código:';

  @override
  String panelCodeUntil(String time) {
    return 'Vale hasta $time.';
  }

  @override
  String get panelBound => 'Vinculado al panel';

  @override
  String get panelRetired => 'Este dispositivo fue desactivado por el panel.';

  @override
  String get panelDraining =>
      'Este equipo se está desactivando desde el panel: termine lo que está abierto';

  @override
  String panelLate(int n) {
    return '$n registros no se enviaron al panel: conserve este equipo y hable con el soporte IBIRAPAY';
  }

  @override
  String get drainTitle =>
      'Equipo en desactivación: no empieza ninguna venta nueva';

  @override
  String drainOpen(String what) {
    return 'Termine: $what';
  }

  @override
  String get drainReady => 'Todo en orden, solo falta que el panel termine.';

  @override
  String get drainSales => 'ventas abiertas';

  @override
  String get drainPayments => 'pagos esperando';

  @override
  String get drainExpired => 'pagos vencidos que aún pueden llegar';

  @override
  String get drainRefunds => 'reembolsos por enviar';

  @override
  String get drainOffers => 'ofertas Solana por decidir';

  @override
  String get drainShift => 'caja abierta';

  @override
  String get drainMail => 'informes por enviar';

  @override
  String get rowActivate => 'Activar este equipo con un código';

  @override
  String get rowActivateSub => 'Código del panel de la tienda';

  @override
  String get activateRelay => 'Dirección del relay';

  @override
  String get activateCode => 'Código de activación';

  @override
  String get activateScan => 'Leer el QR del panel';

  @override
  String get activatePaste => 'Pegar el enlace del panel';

  @override
  String get activatePasteBad =>
      'Lo pegado no es un enlace de activación del panel.';

  @override
  String activateHost(String host) {
    return 'Este equipo se conectará a $host';
  }

  @override
  String get activateGo => 'Activar';

  @override
  String get activateResuming => 'Terminando la activación que quedó a medias…';

  @override
  String activateDone(String terminal, String shop) {
    return 'Activado: $terminal, tienda $shop.';
  }

  @override
  String get activateSyncOnly =>
      'Este equipo ya sincroniza con el panel. Recibir pagos depende de configurar la tienda en el panel.';

  @override
  String get panelFingerprint => 'Huella del dispositivo';

  @override
  String get panelFingerprintHint =>
      'El panel muestra la misma secuencia: compare antes de confirmar.';

  @override
  String get panelDamaged =>
      'La identidad de este dispositivo está dañada. Hable con el soporte de IBIRAPAY.';

  @override
  String get qrScanTitle => 'Leer QR';

  @override
  String get qrNotRecognised =>
      'Este no es el QR esperado aquí. Apunte al QR correcto.';

  @override
  String get welcomeSubtitle => 'Vamos a configurar esta caja en pocos pasos.';

  @override
  String get welcomeStart => 'Empezar';

  @override
  String get releaseTitle => 'Liberar pagos';

  @override
  String get releaseExplain =>
      'Este dispositivo sincroniza con el panel pero aún no recibe pagos (USDT/USDC). Genere un código aquí y el dueño lo escribe en el panel.';

  @override
  String get releaseGenerate => 'Generar código';

  @override
  String get releaseGenerateAgain => 'Generar otro código';

  @override
  String get releaseHow =>
      'En el panel de la tienda abra Aparelhos, elija este dispositivo y escriba este código:';

  @override
  String get releaseDone =>
      'Pagos liberados: este dispositivo ya puede recibir.';

  @override
  String get secWallet => 'Cartera';

  @override
  String get walletIntro =>
      'Una cartera de 12 palabras guarda tu Bitcoin (Lightning, vía Spark) y tus USDT y USDC (Polygon y Solana). Un solo papel para guardar.';

  @override
  String get walletNew => 'Generar 12 palabras nuevas';

  @override
  String get walletRestore => 'Restaurar desde archivo';

  @override
  String get walletTyped => 'o escribe las 12 palabras separadas por espacios';

  @override
  String get walletOwn => 'Usar mis propias carteras';

  @override
  String get walletCreated => 'Cartera creada';

  @override
  String get walletLightning => 'Lightning (Spark)';

  @override
  String get walletReady => 'lista';

  @override
  String get walletPolygon => 'USDT y USDC en Polygon';

  @override
  String get walletSolana => 'USDT y USDC en Solana';

  @override
  String get walletLiquid => 'Liquid (recepción DePix)';

  @override
  String get walletKept =>
      'Este equipo guarda solo la clave de Spark. Las claves de USDT y USDC no quedan aquí: ese dinero va directo a tu cartera.';

  @override
  String get walletOther => 'Usar otra cartera';

  @override
  String get walletOwnNote =>
      'Ingresarás tus propias carteras en los siguientes pasos: la seed de Spark (u otro Lightning) y las direcciones de USDT y USDC.';

  @override
  String get walletBackToWords => 'Volver a la cartera de 12 palabras';

  @override
  String get walletNeed =>
      'Genera o restaura la cartera de 12 palabras, o elige usar tus propias carteras.';

  @override
  String get sparkUsesWallet =>
      'Spark usa la cartera de 12 palabras del paso anterior.';

  @override
  String get networksFromWallet =>
      'Direcciones de tu cartera de 12 palabras. Los USDT y USDC que recibas caen directo en ellas.';

  @override
  String get fromWalletTag => 'de la cartera';

  @override
  String get signupAsk => '¿Aún no tienes cuenta en ibirapay?';

  @override
  String get signupLink => 'Entra aquí';

  @override
  String get signupRest => 'y regístrate.';

  @override
  String get signupDialogHint =>
      'Apunta la cámara de un celular al QR, o escribe la dirección en otro equipo.';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get activateHowTitle => 'Cómo activar este equipo';

  @override
  String activateHow1(String host) {
    return 'Entra al panel de tu tienda: $host.';
  }

  @override
  String get activateHow2 => 'Abre Aparelhos y elige Agregar equipo.';

  @override
  String get activateHow3Desktop =>
      'El panel muestra el código de activación. Escríbelo abajo.';

  @override
  String get activateHow3Phone =>
      'El panel muestra el código de activación. Toca Leer QR del panel o escribe el código abajo.';

  @override
  String get activateHow4 =>
      'Toca Activar. Si el código no funciona, genera otro en el panel.';

  @override
  String get recvBannerTitle => 'Cambio de cuenta pedido por el panel';

  @override
  String recvBannerBody(String who) {
    return '$who pidió cambiar dónde cae el dinero (billetera on-chain o Lightning). Revise el destino y confirme con el PIN.';
  }

  @override
  String get recvBannerWaiting =>
      'Confirmado. El dinero solo cambia de cuenta cuando el panel concluya el cambio.';

  @override
  String get recvReview => 'Revisar';

  @override
  String get recvDialogTitle => 'Cambiar la billetera de recepción';

  @override
  String get recvNewAddress =>
      'Nueva dirección (compárela con el panel, carácter por carácter)';

  @override
  String get recvPolygon => 'Polygon (USDT/USDC)';

  @override
  String get recvSolana => 'Solana (USDT/USDC)';

  @override
  String get recvPin => 'PIN del dueño';

  @override
  String get recvConfirm => 'Confirmar';

  @override
  String get recvDecline => 'Rechazar';

  @override
  String get recvLater => 'Después';

  @override
  String get lnFenced =>
      'Hay un cambio del backend Lightning esperando al panel. Confírmelo o recházelo antes de cobrar por Lightning.';

  @override
  String get recvLightning => 'Lightning';

  @override
  String recvLndHost(String host) {
    return 'LND remoto en $host';
  }

  @override
  String recvCertFp(String fp) {
    return 'Huella del certificado: $fp';
  }

  @override
  String recvLndhubHost(String host) {
    return 'Billetera LndHub en $host';
  }

  @override
  String get recvSparkNote =>
      'Cada dispositivo usa su propia billetera Spark; el seed nunca viaja.';

  @override
  String get recvLnPermissions =>
      'La nueva clave puede crear y consultar facturas, no puede pagar.';

  @override
  String get panelKeyTitle => 'Clave del panel';

  @override
  String get panelKeyNone =>
      'No hay clave del panel guardada: este equipo rechaza cambios de cuenta pedidos por el panel. Pegue la clave que muestra el panel en Recebimento.';

  @override
  String get panelKeyPaste => 'Pegar la clave del panel';

  @override
  String get panelKeyHint => 'ibirapay-panel-key-v1:…';

  @override
  String get panelKeyScan => 'Leer el QR del panel';

  @override
  String get panelFingerprintQrHint =>
      'En el panel, abra Recebimento, elija \"Ler QR do aparelho\" y apunte la cámara a este código.';

  @override
  String panelKeyPinned(String fingerprint) {
    return 'Clave guardada: $fingerprint. Compárela con lo que muestra el panel.';
  }

  @override
  String get panelKeySave => 'Guardar';

  @override
  String updateAvailable(String version) {
    return 'Nueva versión $version disponible';
  }

  @override
  String get updateConfirmBody =>
      'La actualización ocurre cuando no hay ningún pago en curso: ninguna venta se pierde.';

  @override
  String get updateAction => 'Actualizar';

  @override
  String get updateWaiting => 'Esperando un momento sin pagos…';

  @override
  String get updateDownloading => 'Descargando la actualización…';

  @override
  String get updateInstalling =>
      'Instalando la actualización. La caja se reabre sola.';

  @override
  String updateFailed(String why) {
    return 'La actualización no terminó: $why';
  }

  @override
  String get updateMissingFiles =>
      'el sitio no publicó los archivos de esta versión';

  @override
  String get updateDownloadFailed => 'la descarga falló o no coincidió';

  @override
  String get updateSignatureFailed => 'la firma de la release no coincide';

  @override
  String updateAptHint(String version) {
    return 'Versión $version disponible. Esta instalación viene de apt: ejecute sudo apt update && sudo apt install ibirapay-pdv';
  }

  @override
  String get depixPayerTitle => 'Datos del pagador (DePix lo exige)';

  @override
  String get depixPayerName => 'Nombre completo del pagador';

  @override
  String get depixPayerTax => 'CPF o CNPJ (solo números)';
}
