// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get langPt => 'Português';

  @override
  String get langEn => 'English';

  @override
  String get langEs => 'Español';

  @override
  String get paymentVia => 'Pagamento via';

  @override
  String get payTitle => 'Cobrar';

  @override
  String payTitleSale(String id) {
    return 'Cobrar · venda #$id';
  }

  @override
  String get payTotal => 'Total a receber';

  @override
  String get payRemaining => 'Falta receber';

  @override
  String payTotalPaid(String total, String paid) {
    return 'Total $total · pago $paid';
  }

  @override
  String get payChoose => 'Escolha a forma de pagamento';

  @override
  String get payBackToCart => 'Voltar ao carrinho';

  @override
  String get payVia => 'Pagamento via';

  @override
  String get railPix => 'Pix';

  @override
  String get railPixSub => 'Confirmação em segundos';

  @override
  String get railCard => 'Cartão';

  @override
  String get railCardSub => 'Crédito ou débito';

  @override
  String get railDebit => 'Cartão débito';

  @override
  String get railCredit => 'Cartão crédito';

  @override
  String get railCardTap => 'Cartão · Tap no app MP';

  @override
  String get railCardQr => 'Cartão · QR no celular';

  @override
  String get railBitcoin => 'Bitcoin';

  @override
  String get railBitcoinSub => 'Lightning';

  @override
  String get railStable => 'Stablecoin';

  @override
  String get railStableSub => 'USDT ou USDC';

  @override
  String get railCash => 'Dinheiro';

  @override
  String get railCashSub => 'Calcula o troco';

  @override
  String get cardWhich => 'Débito ou crédito?';

  @override
  String get statusPending => 'aguardando';

  @override
  String get statusSettled => 'recebido';

  @override
  String get statusExpired => 'expirado';

  @override
  String get statusLate => 'fora da venda';

  @override
  String detailChange(String received, String change) {
    return 'recebido $received, troco $change';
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
  String get cancelCharge => 'Cancelar cobrança';

  @override
  String get endCharge => 'Encerrar cobrança';

  @override
  String get exchangeToConfirm => 'Depósito de corretora a confirmar';

  @override
  String get exchangeDeposit => 'Depósito de corretora';

  @override
  String get close => 'Fechar';

  @override
  String get back => 'Voltar';

  @override
  String saleNotFinished(String error) {
    return 'Venda NÃO finalizada: $error';
  }

  @override
  String get mpStillProcessing =>
      'O Mercado Pago ainda está processando um pagamento dessa cobrança: aguarde.';

  @override
  String cancelFailed(String error) {
    return 'Não consegui cancelar: $error';
  }

  @override
  String amountTitle(String rail, String amount) {
    return '$rail · falta $amount';
  }

  @override
  String get amountReceived => 'Valor recebido';

  @override
  String get amountValue => 'Valor';

  @override
  String get amountInvalid => 'Valor inválido';

  @override
  String amountChange(String amount) {
    return 'Troco $amount';
  }

  @override
  String get amountOver => 'Maior que o restante';

  @override
  String amountWillRemain(String amount) {
    return 'Restará $amount para outra forma';
  }

  @override
  String get refNsu => 'NSU / autorização (opcional)';

  @override
  String get refPix => 'ID da transação Pix (opcional)';

  @override
  String get confirmCash => 'Recebido';

  @override
  String get confirmPixQr => 'Gerar QR Pix';

  @override
  String get confirmPixBank => 'Pix conferido no app do banco';

  @override
  String get confirmLn => 'Gerar QR Lightning';

  @override
  String get confirmStable => 'Escolher USDT ou USDC';

  @override
  String get confirmCardQr => 'Gerar QR do cartão';

  @override
  String get confirmTap => 'Cobrar no app (Tap)';

  @override
  String get confirmCardMachine => 'Aprovado na maquininha';

  @override
  String lnTitle(String amount, String sats) {
    return 'Bitcoin Lightning · $amount = $sats sats';
  }

  @override
  String get copy => 'Copiar';

  @override
  String get copyInvoice => 'Copiar invoice';

  @override
  String get copyAddress => 'Copiar endereço';

  @override
  String get copyPix => 'Copiar Pix copia e cola';

  @override
  String get copyLink => 'Copiar link';

  @override
  String stablePayWith(String amount) {
    return 'Pagar $amount com';
  }

  @override
  String stableWhichNetwork(String coin) {
    return '$coin · em qual rede?';
  }

  @override
  String get noShopAddress => 'sem endereço da loja';

  @override
  String polygonTitle(String coin, String amount) {
    return '$coin Polygon · $amount';
  }

  @override
  String polygonHint(String units, String fee) {
    return 'Envie $units pela rede POLYGON. O valor que chega precisa ser esse: a taxa de saque da corretora é por conta do cliente. Inclui taxa de rede de $fee.';
  }

  @override
  String solanaTitle(String coin, String amount) {
    return '$coin Solana · $amount';
  }

  @override
  String solanaHint(String units, String fee) {
    return 'Leia com a carteira (Phantom, Solflare, Backpack): $units para a loja + taxa IBIRAPAY de $fee, mais a taxa da rede em SOL.';
  }

  @override
  String get solanaExchange => 'Pagando de uma corretora?';

  @override
  String solanaExchangeHint(String units) {
    return 'Envie exatamente $units pela rede SOLANA para este endereço. O valor que chega precisa ser esse: a taxa de saque da corretora é por conta do cliente.';
  }

  @override
  String exchangeBusyAny(String coin) {
    return 'Outra cobrança de corretora em $coin está aberta (neste ou em outro caixa): receba ou encerre aquela primeiro.';
  }

  @override
  String exchangeBusy(String coin) {
    return 'Outra cobrança de corretora em $coin está aberta: receba ou encerre aquela primeiro.';
  }

  @override
  String get endChargeTitle => 'Encerrar a cobrança?';

  @override
  String get endChargeBody =>
      'Só encerre se o cliente NÃO vai enviar mais nada. O restante da venda fica livre agora para outra forma de pagamento. O que ele já enviou até agora ainda entra na venda (a rede é conferida em cerca de 3 minutos). O que for enviado depois fica registrado fora da venda.';

  @override
  String get lnStopBody =>
      'Só encerre se o cliente NÃO vai pagar este QR. O valor fica livre agora para outra forma de pagamento. A cobrança continua no nó Lightning: se ele pagar antes de outra forma cobrir o valor, ela entra nesta venda; se pagar depois, fica registrada fora da venda.';

  @override
  String get showQr => 'Mostrar o QR de novo';

  @override
  String get cancelTapTitle => 'Cancelar o Tap?';

  @override
  String cancelTapBody(String amount) {
    return 'Só cancele se você NÃO cobrou $amount no app Mercado Pago. Um Tap cobrado depois disso não entra nesta venda.';
  }

  @override
  String get confirmIpTap => 'Cobrar no app InfinitePay';

  @override
  String ipTapTitle(String amount) {
    return 'Aproximação · $amount';
  }

  @override
  String get ipTapHint =>
      'Conclua no app InfinitePay: o cliente aproxima o cartão. Esta tela fecha sozinha quando a InfinitePay responder.';

  @override
  String cancelIpTapBody(String amount) {
    return 'Só cancele se a InfinitePay NÃO cobrou $amount: confira no app InfinitePay. Uma cobrança aprovada que chegar depois ainda entra nesta venda.';
  }

  @override
  String get ipTapFailed =>
      'A InfinitePay não aprovou a cobrança. Tente de novo ou use outra forma de pagamento.';

  @override
  String get testNoMoney => 'TESTE, SEM DINHEIRO REAL · ';

  @override
  String get testShort => 'TESTE · ';

  @override
  String pixTitle(String amount) {
    return 'Pix · $amount';
  }

  @override
  String cardTitle(String amount) {
    return 'Cartão · $amount';
  }

  @override
  String get cardHint =>
      'O cliente aponta a câmera e paga com o cartão no próprio celular';

  @override
  String tapTitle(String amount) {
    return 'Tap · $amount';
  }

  @override
  String tapHint(String amount) {
    return 'Cobre exatamente $amount no app Mercado Pago (Cobrar > Tap) e aproxime o cartão';
  }

  @override
  String stableReceived(String got, String total, String coin) {
    return 'Recebido $got de $total $coin';
  }

  @override
  String stableMissing(String missing) {
    return ' · faltam $missing';
  }

  @override
  String partialPaid(String got, String total, String missing) {
    return 'Pagamento PARCIAL: $got de $total. Falta $missing em outra forma de pagamento.';
  }

  @override
  String get chargeOverdue =>
      'Cobrança vencida: o que já foi enviado ainda está sendo conferido';

  @override
  String get paymentReceived => 'Pagamento recebido';

  @override
  String get chargeExpired => 'Cobrança expirada';

  @override
  String waitingExpires(String time) {
    return 'Aguardando pagamento · expira em $time';
  }

  @override
  String get understood => 'Entendi';

  @override
  String get closeQr => 'Fechar QR';

  @override
  String offerArrived(String units, String coin, String time) {
    return 'Chegou $units$coin de corretora às $time. Confirme só se o cliente mostrou este saque.';
  }

  @override
  String get notThisSale => 'Não é desta venda';

  @override
  String get confirm => 'Confirmar';

  @override
  String get productsTitle => 'Produtos';

  @override
  String get newGroupTooltip => 'Novo produto com variações (tamanho, cor)';

  @override
  String get stockCount => 'Contagem de estoque';

  @override
  String countSaved(String n) {
    return 'Contagem salva: $n produto(s) ajustado(s)';
  }

  @override
  String get countShort => 'Contagem';

  @override
  String get newProduct => 'Novo produto';

  @override
  String get searchHint => 'Buscar por nome ou código';

  @override
  String get noProducts => 'Nenhum produto';

  @override
  String get groupSub => 'Produto com variações (tamanho, cor)';

  @override
  String get newVariant => 'Nova variação';

  @override
  String addedOne(String name) {
    return '+1 $name';
  }

  @override
  String get moveStock => 'Movimentar estoque';

  @override
  String get edit => 'Editar';

  @override
  String get tagLow => 'Estoque acabando';

  @override
  String get tagNegative => 'Estoque negativo';

  @override
  String get tagExpiredLot => 'Lote vencido';

  @override
  String get editProduct => 'Editar produto';

  @override
  String newWeighed(String plu) {
    return 'Novo produto pesado (PLU da balança $plu)';
  }

  @override
  String get photo => 'Foto';

  @override
  String get addPhoto => 'Adicionar foto';

  @override
  String get changePhoto => 'Trocar foto';

  @override
  String get gtinBad =>
      'Dígito verificador não confere: será usado como código interno';

  @override
  String get nameLabel => 'Nome';

  @override
  String get pricePerKg => 'Preço por kg (R\$)';

  @override
  String get priceLabel => 'Preço (R\$)';

  @override
  String get soldBy => 'Vendido por';

  @override
  String get unitUn => 'Unidade';

  @override
  String get unitKg => 'Quilo (kg)';

  @override
  String get costPerKg => 'Custo por kg (R\$), opcional';

  @override
  String get costLabel => 'Custo (R\$), opcional';

  @override
  String get costHelp => 'Para o lucro no extrato';

  @override
  String get initStockKg => 'Estoque inicial (kg)';

  @override
  String get initStockUn => 'Estoque inicial (unidades)';

  @override
  String stockUseMove(String qty) {
    return 'Estoque: $qty (use \"Movimentar estoque\")';
  }

  @override
  String get trackLots => 'Controlar lote e validade';

  @override
  String get trackLotsSub =>
      'A entrada pede o lote; a venda sai primeiro do que vence antes';

  @override
  String get minKg => 'Avisar quando restar até (kg)';

  @override
  String get minUn => 'Avisar quando restar até (un)';

  @override
  String get formInvalid =>
      'Preencha código, nome, preço, custo e estoque válidos';

  @override
  String get codeTaken => 'Código já cadastrado';

  @override
  String saveError(String error) {
    return 'Erro ao salvar: $error';
  }

  @override
  String photoError(String error) {
    return 'Não consegui obter a foto: $error';
  }

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Salvar';

  @override
  String get kindPurchase => 'Compra';

  @override
  String get kindLoss => 'Perda';

  @override
  String get kindReturn => 'Devolução';

  @override
  String get kindAdjust => 'Ajuste';

  @override
  String get kindCount => 'Contagem';

  @override
  String get kindSale => 'Venda';

  @override
  String get kindRefund => 'Estorno';

  @override
  String get kindBox => 'Compra por caixa';

  @override
  String stockNowOf(String name) {
    return '$name · estoque agora ';
  }

  @override
  String get box => 'Caixa';

  @override
  String packChip(String label, String n) {
    return '$label · $n un';
  }

  @override
  String get howManyBoxes => 'Quantas caixas';

  @override
  String get boxCost => 'Custo da caixa (R\$), opcional';

  @override
  String get boxCostHelp => 'Atualiza o custo de cada unidade';

  @override
  String get qtyKg => 'Quantidade (kg)';

  @override
  String get qtyUn => 'Quantidade (unidades)';

  @override
  String get adjustHelp => 'Use - para tirar';

  @override
  String get lot => 'Lote';

  @override
  String get expiryOptional => 'Validade (dia/mês/ano), opcional';

  @override
  String get noteOptional => 'Observação (opcional)';

  @override
  String get lots => 'Lotes';

  @override
  String expiresOn(String date) {
    return ' · vence $date';
  }

  @override
  String get lastMoves => 'Últimos movimentos';

  @override
  String get lastMovesNone => 'Últimos movimentos: nenhum';

  @override
  String get enterLot => 'Informe o lote';

  @override
  String get badExpiry => 'Validade inválida: use dia/mês/ano, ex.: 30/11/2026';

  @override
  String get enterBoxes => 'Informe quantas caixas';

  @override
  String get badBoxCost => 'Custo da caixa inválido';

  @override
  String get enterQty => 'Informe a quantidade';

  @override
  String get saveCount => 'Salvar contagem';

  @override
  String systemQty(String qty) {
    return 'sistema: $qty';
  }

  @override
  String badQtyIn(String name) {
    return 'Quantidade inválida em $name';
  }

  @override
  String boxOf(String name) {
    return 'Caixa de $name';
  }

  @override
  String get boxBarcode => 'Código de barras da caixa';

  @override
  String get unitsInBox => 'Unidades dentro da caixa';

  @override
  String get boxNameOpt => 'Nome (opcional), ex.: fardo';

  @override
  String get boxesTitle => 'Caixas (compra por caixa, venda por unidade)';

  @override
  String get removeBox => 'Remover caixa';

  @override
  String get addBox => 'Adicionar caixa';

  @override
  String get groupTitle => 'Produto com variações';

  @override
  String get groupNameLabel => 'Nome (ex.: Camiseta)';

  @override
  String get groupNameHelp =>
      'Depois você cadastra tamanho/cor, cada um com seu código e preço';

  @override
  String get continueLabel => 'Continuar';

  @override
  String newVariantOf(String name) {
    return 'Nova variação de $name';
  }

  @override
  String get variantLabel => 'Variação (ex.: M, azul)';

  @override
  String get barcodeOrInternal => 'Código de barras ou interno';

  @override
  String get variantNumbers => 'Preço, custo e estoque precisam ser números';

  @override
  String noVariantsYet(String name) {
    return '$name ainda não tem variações';
  }

  @override
  String get scanTitle => 'Ler código';

  @override
  String get torch => 'Lanterna';

  @override
  String scanCameraOff(String code) {
    return 'Câmera indisponível ($code). Libere a permissão de câmera do app.';
  }

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String lastCode(String code) {
    return 'Último código: $code';
  }

  @override
  String get scanDone => 'Concluir';

  @override
  String get scanHint => 'Aponte para o código de barras';

  @override
  String get photoTitle => 'Foto do produto';

  @override
  String cameraOff(String error) {
    return 'Câmera indisponível: $error';
  }

  @override
  String shotFailed(String error) {
    return 'Não consegui tirar a foto: $error';
  }

  @override
  String get takePhoto => 'Tirar foto';

  @override
  String get centerProduct => 'Centralize o produto no quadro';

  @override
  String get salesTitle => 'Vendas e estornos';

  @override
  String get periodToday => 'Hoje';

  @override
  String get periodYesterday => 'Ontem';

  @override
  String get periodWeek => '7 dias';

  @override
  String owedTitle(String n) {
    return 'Devoluções a enviar ($n)';
  }

  @override
  String get salesSection => 'Vendas';

  @override
  String saleNo(String id) {
    return 'Venda #$id';
  }

  @override
  String get tagPaid => 'Paga';

  @override
  String get tagRefunded => 'Estornada';

  @override
  String get tagDepixReversed => 'Pix revertida';

  @override
  String get noSales => 'Nenhuma venda no período';

  @override
  String get alreadySent => 'Já enviei';

  @override
  String owedRefundOf(String id) {
    return 'Devolução da venda #$id';
  }

  @override
  String sendRef(String rail) {
    return 'Referência do envio ($rail)';
  }

  @override
  String get sendRefHelp => 'Pix: código E2E · cripto: hash da transação';

  @override
  String get ownerActionSent => 'confirmar devolução enviada';

  @override
  String get ownerActionRefund => 'estornar venda';

  @override
  String ownerPin(String action) {
    return 'PIN do dono: $action';
  }

  @override
  String get settingsPin => 'PIN das configurações';

  @override
  String get fieldRequired => 'Campo obrigatório';

  @override
  String get fieldBadNumber => 'Valor inválido';

  @override
  String get pinForgotHint =>
      'Esqueceu o PIN? Só um reset de fábrica reabre as configurações.';

  @override
  String get galleryTab => 'Galeria do aparelho';

  @override
  String get cameraTab => 'Câmera';

  @override
  String get galleryEmpty => 'Nenhuma imagem no aparelho';

  @override
  String get galleryPerm =>
      'Toque para permitir o acesso às imagens do aparelho';

  @override
  String get galleryDenied =>
      'Acesso às imagens negado. Libere nas configurações do aparelho ou reprovisione o caixa.';

  @override
  String get noPinTitle => 'Este caixa não tem PIN';

  @override
  String get noPinBody =>
      'As configurações e as ações do dono ficam fechadas até o PIN ser definido pelo provisionamento do aparelho (tool/provision.py, com o aparelho no cabo).';

  @override
  String get pinLabel => 'PIN';

  @override
  String get pinEnter => 'Entrar';

  @override
  String get total => 'Total';

  @override
  String refundAt(String when, String reason) {
    return 'Estorno em $when: $reason';
  }

  @override
  String get refundDrawerOut => 'saiu da gaveta';

  @override
  String refundSentRef(String ref) {
    return 'enviado $ref';
  }

  @override
  String get refundToSend => 'a enviar';

  @override
  String get refundSale => 'Estornar venda';

  @override
  String get refundThisSale => 'Estornar esta venda?';

  @override
  String get refundReason => 'Motivo do estorno';

  @override
  String get reasonQuit => 'Cliente desistiu';

  @override
  String get reasonDefect => 'Produto com defeito';

  @override
  String get reasonTypo => 'Erro de digitação';

  @override
  String get reasonOther => 'Outro';

  @override
  String get reasonWhich => 'Qual o motivo?';

  @override
  String get reasonDetail => 'Detalhe (opcional)';

  @override
  String refundDrawer(String amount) {
    return 'Sai $amount do dinheiro da gaveta agora.';
  }

  @override
  String refundManual(String amount) {
    return 'Você precisa devolver $amount por fora (Pix, cartão, Lightning, cripto) e anotar a referência.';
  }

  @override
  String get refundFinal => 'O estoque volta. Isso não pode ser desfeito.';

  @override
  String refundAmount(String amount) {
    return 'Estornar $amount';
  }

  @override
  String get saleRefundedDone => 'Venda estornada';

  @override
  String get tabSale => 'Venda';

  @override
  String get tabCash => 'Caixa';

  @override
  String get tabStatement => 'Extrato';

  @override
  String get tabStock => 'Estoque';

  @override
  String get tabSettings => 'Ajustes';

  @override
  String get modeCatalog => 'Catálogo';

  @override
  String get modePos => 'POS';

  @override
  String get shiftClosed => 'Caixa fechado · toque para abrir';

  @override
  String shiftSince(String who, String when) {
    return '$who · caixa desde $when';
  }

  @override
  String shiftStale(String who, String when) {
    return '$who · caixa desde $when · feche e confira';
  }

  @override
  String get searchProductHint => 'Buscar produto ou código';

  @override
  String get catAll => 'Todos';

  @override
  String get catNew => 'Categoria';

  @override
  String cartItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n itens',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get cartView => 'Ver carrinho';

  @override
  String get charge => 'Cobrar';

  @override
  String chargeAmount(String amount) {
    return 'Cobrar $amount';
  }

  @override
  String get chargeF2 => 'Cobrar (F2)';

  @override
  String get cartTitle => 'Carrinho';

  @override
  String get cartEmpty => 'Carrinho vazio';

  @override
  String get cartEmptyHint => 'Leia um código de barras';

  @override
  String get cancelSale => 'Cancelar venda';

  @override
  String cartEach(String price) {
    return '$price cada';
  }

  @override
  String get removeOne => 'Tirar um';

  @override
  String get addOne => 'Mais um';

  @override
  String get posAmountLabel => 'Valor da venda';

  @override
  String get posDescription => '+ Descrição';

  @override
  String get posDescriptionHide => 'Ocultar descrição';

  @override
  String get posDescriptionHint => 'Descrição (opcional)';

  @override
  String get deskKeysIntro => 'Também vale o teclado numérico:';

  @override
  String get deskKeyCharge => 'cobra';

  @override
  String get deskKeyErase => 'apaga';

  @override
  String get deskKeyClear => 'limpa';

  @override
  String get deskLastSales => 'Últimas vendas';

  @override
  String get posMax => 'Valor máximo: R\$ 99.999,99';

  @override
  String get posClear => 'Apagar tudo';

  @override
  String get posBackspace => 'Apagar um dígito';

  @override
  String batteryLow(String pct) {
    return 'Bateria fraca ($pct%). Conecte o carregador.';
  }

  @override
  String avisosCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n avisos do caixa',
      one: '1 aviso do caixa',
    );
    return '$_temp0';
  }

  @override
  String get avisosView => 'Ver';

  @override
  String get avisosTitle => 'Avisos do caixa';

  @override
  String resumeSale(String id) {
    return 'Venda #$id tem pagamento recebido e não foi finalizada';
  }

  @override
  String get resume => 'Retomar';

  @override
  String latePaid(String n) {
    return '$n pagamento(s) recebido(s) fora da venda: confira no extrato';
  }

  @override
  String offersPending(String n) {
    return 'Depósito de corretora a confirmar ($n)';
  }

  @override
  String get offersDialogTitle => 'Depósitos de corretora';

  @override
  String get restoreTitle => 'Restauração de backup';

  @override
  String get staleTitle => 'Caixa de outro dia ainda aberto';

  @override
  String staleBody(String who, String id, String when) {
    return '$who abriu o caixa #$id em $when. Feche e confira o dinheiro antes de seguir.';
  }

  @override
  String get later => 'Depois';

  @override
  String get closeNow => 'Fechar agora';

  @override
  String stableOff(String error) {
    return 'USDT/USDC desligado: $error';
  }

  @override
  String scanReadError(String error) {
    return 'Erro na leitura: $error';
  }

  @override
  String scanBox(String n, String name) {
    return 'Caixa com $n $name';
  }

  @override
  String pluNotKg(String plu) {
    return 'PLU $plu está cadastrado como \"un\", mude para kg';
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
    return 'PLU $code da balança não cadastrado';
  }

  @override
  String codeUnknown(String code) {
    return 'Código $code não cadastrado';
  }

  @override
  String get pickVariant => 'Escolha a variação (tamanho, cor)';

  @override
  String soldByKg(String name) {
    return '$name é vendido por kg: leia a etiqueta da balança';
  }

  @override
  String get expiredTitle => 'Produto vencido no carrinho';

  @override
  String expiredLine(String name, String qty) {
    return '$name: $qty vencido(s)';
  }

  @override
  String get sellAnyway => 'Vender mesmo assim';

  @override
  String get sellAnywayAsk => 'Vender mesmo assim?';

  @override
  String saleDone(String id) {
    return 'Venda #$id finalizada';
  }

  @override
  String saleDoneTotal(String id, String total) {
    return 'Venda #$id finalizada. Total $total';
  }

  @override
  String saleDoneChange(String id, String total, String change) {
    return 'Venda #$id finalizada. Total $total, troco $change';
  }

  @override
  String get change => 'Troco';

  @override
  String get print => 'Imprimir';

  @override
  String get newSale => 'Nova venda';

  @override
  String printFailed(String error) {
    return 'Não imprimi: $error';
  }

  @override
  String lnCheckFailed(String error) {
    return 'Não consegui conferir pagamentos Lightning pendentes: $error';
  }

  @override
  String mpCheckFailed(String error) {
    return 'Não consegui conferir Pix Mercado Pago pendentes: $error';
  }

  @override
  String totalAmount(String amount) {
    return 'Total $amount';
  }

  @override
  String get stockTitle => 'Estoque';

  @override
  String get catName => 'Nome da categoria';

  @override
  String get chargingNow =>
      'Finalizando a cobrança, tente de novo em instantes';

  @override
  String get shiftOpenTitle => 'Abrir caixa';

  @override
  String get shiftWho => 'Quem está no caixa?';

  @override
  String get yourName => 'Seu nome';

  @override
  String get floatLabel => 'Dinheiro na gaveta agora (fundo de caixa)';

  @override
  String get floatInvalid => 'Fundo de caixa inválido';

  @override
  String get tapYourName => 'Toque no seu nome';

  @override
  String get moveSangria => 'Sangria (tirar dinheiro)';

  @override
  String get moveSuprimento => 'Suprimento (pôr dinheiro)';

  @override
  String get reasonLabel => 'Motivo';

  @override
  String get reasonBank => 'Depósito no banco';

  @override
  String get reasonSupplier => 'Pagamento de fornecedor';

  @override
  String get reasonOwner => 'Retirada do dono';

  @override
  String get reasonChange => 'Reforço de troco';

  @override
  String get reasonFloat => 'Fundo adicional';

  @override
  String get registerPrint => 'Registrar e imprimir';

  @override
  String get closeShiftTitle => 'Fechar caixa';

  @override
  String get changeShiftTitle => 'Trocar turno';

  @override
  String get expectedCash => 'Dinheiro esperado na gaveta';

  @override
  String get countedCash => 'Dinheiro contado';

  @override
  String get invalidValue => 'Valor inválido';

  @override
  String get diffOk => 'Confere';

  @override
  String diffOver(String amount) {
    return 'Sobra $amount';
  }

  @override
  String diffShort(String amount) {
    return 'Falta $amount';
  }

  @override
  String get diffReason => 'Motivo da diferença';

  @override
  String whoTakesOver(String amount) {
    return 'Quem assume o caixa? (começa com $amount)';
  }

  @override
  String get theCountedValue => 'o valor contado';

  @override
  String get changeAndPrint => 'Trocar e imprimir';

  @override
  String get closeAndPrint => 'Fechar e imprimir';

  @override
  String shiftClosedReport(String id) {
    return 'Caixa #$id fechado';
  }

  @override
  String get printAgain => 'Imprimir de novo';

  @override
  String get shiftClosedTitle => 'Caixa fechado';

  @override
  String shiftHeader(String id, String who, String when) {
    return 'Caixa #$id · $who · desde $when';
  }

  @override
  String get rowFloat => 'Fundo de caixa';

  @override
  String get rowCashSales => 'Vendas em dinheiro';

  @override
  String get rowSuprimentos => 'Suprimentos';

  @override
  String get rowSangrias => 'Sangrias';

  @override
  String get rowRefundsCash => 'Estornos em dinheiro';

  @override
  String receivedHere(String n) {
    return 'Recebido neste caixa ($n vendas)';
  }

  @override
  String parkedSales(String list) {
    return 'Vendas em aberto: $list';
  }

  @override
  String get movesTitle => 'Movimentos';

  @override
  String get kindSangriaWord => 'Sangria';

  @override
  String get kindSuprimentoWord => 'Suprimento';

  @override
  String get pastShifts => 'Caixas anteriores';

  @override
  String get pastMatched => 'conferiu';

  @override
  String pastDiff(String diff, String why) {
    return 'diferença $diff: $why';
  }

  @override
  String get addAttendantFirst =>
      'Cadastre outro atendente em Ajustes > Atendentes';

  @override
  String mailNotQueued(String error) {
    return 'E-mail do fechamento não enfileirado ($error): será tentado de novo ao abrir o aplicativo';
  }

  @override
  String shiftTitle(String id) {
    return 'Caixa #$id';
  }

  @override
  String get stmtMail => 'Enviar por e-mail';

  @override
  String get stmtShiftNow => 'Caixa atual';

  @override
  String get kpiNet => 'Faturamento líquido';

  @override
  String get kpiProfit => 'Lucro';

  @override
  String get kpiSales => 'Vendas';

  @override
  String get kpiRefunds => 'Estornos';

  @override
  String get profitNoCost => 'vendido sem custo cadastrado';

  @override
  String get receivedByRail => 'Recebido por forma';

  @override
  String get receivedTotal => 'Total recebido';

  @override
  String returnedRail(String rail) {
    return 'Devolvido $rail';
  }

  @override
  String outsideSales(String n) {
    return 'Fora de venda ($n)';
  }

  @override
  String get topSold => 'Mais vendidos';

  @override
  String get expiringTitle => 'Vencimentos';

  @override
  String get lotWord => 'lote';

  @override
  String get reconcileTitle => 'Conferência';

  @override
  String get canceledSales => 'Vendas canceladas';

  @override
  String diffLine(String id, String who, String why) {
    return 'Caixa #$id · $who: $why';
  }

  @override
  String get mailQueued => 'Extrato na fila para o seu e-mail';

  @override
  String mailLimit(String n) {
    return 'Limite de $n extratos por dia no e-mail (o fechamento do caixa não é afetado)';
  }

  @override
  String get mailDup =>
      'Este extrato já foi enviado ou está na fila nesta hora';

  @override
  String get secReceiving => 'Recebimento';

  @override
  String get secStore => 'Loja';

  @override
  String get secData => 'Dados';

  @override
  String get secSecurity => 'Segurança';

  @override
  String get secFiscal => 'Fiscal';

  @override
  String get rowBank => 'Banco (Pix e cartão)';

  @override
  String get rowNetworks => 'Redes (USDT/USDC)';

  @override
  String get rowTillMode => 'Modo do caixa';

  @override
  String get rowScreen => 'Tela apaga depois de';

  @override
  String get screenNever => 'Nunca';

  @override
  String get screen30 => '30 segundos';

  @override
  String get screen60 => '1 minuto';

  @override
  String get screen300 => '5 minutos';

  @override
  String get rowAttendants => 'Atendentes';

  @override
  String get rowAttendantsSub => 'Quem pode abrir o caixa';

  @override
  String get rowRails => 'Formas de pagamento';

  @override
  String get rowRailsSub => 'Ocultar formas na tela deste caixa';

  @override
  String get rowPrintTest => 'Imprimir teste';

  @override
  String get rowPrintTestSub => 'Comprovante de exemplo, sem venda';

  @override
  String get rowBackup => 'Backup e planilhas';

  @override
  String get rowBackupSub => 'Cópia cifrada, restaurar, CSV';

  @override
  String get rowMail => 'Relatórios por e-mail';

  @override
  String get rowMailSub => 'Fechamento e extrato para o dono';

  @override
  String get rowPin => 'Trocar PIN';

  @override
  String get rowLanguage => 'Idioma';

  @override
  String get rowFiscal => 'Impostos e nota fiscal';

  @override
  String get soon => 'Em breve';

  @override
  String get savedMsg => 'Salvo';

  @override
  String printTestSent(String cols) {
    return 'Teste enviado à impressora ($cols colunas)';
  }

  @override
  String get modeBoth => 'Ambos';

  @override
  String get modeCatalogSub => 'Carrinho e produtos';

  @override
  String get modePosSub => 'Só o valor, como a maquininha';

  @override
  String get modeBothSub => 'Os dois, com a chave Catálogo | POS no topo';

  @override
  String get secBank => 'Banco';

  @override
  String get secNetworksShort => 'Redes';

  @override
  String wizardStep(String n, String total, String title) {
    return 'Configuração inicial $n/$total: $title';
  }

  @override
  String get wizardTitle => 'Configuração inicial';

  @override
  String get wizardPin => 'Digite o PIN para continuar';

  @override
  String get wizardSaveContinue => 'Salvar e continuar';

  @override
  String get wizardFinish => 'Concluir';

  @override
  String get rowPanel => 'Painel da loja';

  @override
  String get rowPanelSub => 'Ligação deste aparelho ao painel';

  @override
  String get panelNotLinked => 'Este aparelho ainda não está ligado ao painel.';

  @override
  String get panelWaiting => 'Aguardando a confirmação da dona no painel';

  @override
  String get panelWaitingHow =>
      'No painel, abra Aparelhos e digite este código:';

  @override
  String panelCodeUntil(String time) {
    return 'Vale até $time.';
  }

  @override
  String get panelBound => 'Ligado ao painel';

  @override
  String get panelRetired => 'Este aparelho foi desativado pelo painel.';

  @override
  String get panelDraining =>
      'Este aparelho está sendo desativado pelo painel: termine o que está aberto';

  @override
  String panelLate(int n) {
    return '$n registros ficaram sem enviar ao painel: guarde este aparelho e fale com o suporte IBIRAPAY';
  }

  @override
  String get drainTitle =>
      'Aparelho em desativação: nenhuma venda nova começa aqui';

  @override
  String drainOpen(String what) {
    return 'Termine: $what';
  }

  @override
  String get drainReady => 'Tudo certo, falta só o painel concluir.';

  @override
  String get drainSales => 'vendas abertas';

  @override
  String get drainPayments => 'pagamentos esperando';

  @override
  String get drainExpired => 'pagamentos vencidos que ainda podem entrar';

  @override
  String get drainRefunds => 'estornos a enviar';

  @override
  String get drainOffers => 'ofertas Solana a decidir';

  @override
  String get drainShift => 'caixa aberto';

  @override
  String get drainMail => 'relatórios por enviar';

  @override
  String get rowActivate => 'Ativar este aparelho com código';

  @override
  String get rowActivateSub => 'Código do painel da loja';

  @override
  String get activateRelay => 'Endereço do relay';

  @override
  String get activateCode => 'Código de ativação';

  @override
  String get activateScan => 'Ler QR do painel';

  @override
  String get activatePaste => 'Colar link do painel';

  @override
  String get activatePasteBad =>
      'O que foi colado não é um link de ativação do painel.';

  @override
  String activateHost(String host) {
    return 'Este aparelho vai se ligar a $host';
  }

  @override
  String get activateGo => 'Ativar';

  @override
  String get activateResuming => 'Concluindo a ativação que ficou pela metade…';

  @override
  String activateDone(String terminal, String shop) {
    return 'Ativado: $terminal, loja $shop.';
  }

  @override
  String get activateSyncOnly =>
      'Este aparelho já sincroniza com o painel. Receber pagamentos depende de configurar a loja no painel.';

  @override
  String get panelFingerprint => 'Impressão digital do aparelho';

  @override
  String get panelFingerprintHint =>
      'O painel mostra a mesma sequência: confira antes de confirmar.';

  @override
  String get panelDamaged =>
      'A identidade deste aparelho está danificada. Fale com o suporte IBIRAPAY.';

  @override
  String get qrScanTitle => 'Ler QR';

  @override
  String get qrNotRecognised =>
      'Este QR não é o esperado aqui. Aponte para o QR certo.';

  @override
  String get welcomeSubtitle => 'Vamos configurar este caixa em poucos passos.';

  @override
  String get welcomeStart => 'Começar';

  @override
  String get releaseTitle => 'Liberar pagamentos';

  @override
  String get releaseExplain =>
      'Este aparelho sincroniza com o painel, mas ainda não recebe pagamentos (USDT/USDC). Gere um código aqui e o dono o digita no painel.';

  @override
  String get releaseGenerate => 'Gerar código';

  @override
  String get releaseGenerateAgain => 'Gerar outro código';

  @override
  String get releaseHow =>
      'No painel da loja, abra Aparelhos, escolha este aparelho e digite este código:';

  @override
  String get releaseDone =>
      'Pagamentos liberados: este aparelho já pode receber.';

  @override
  String get secWallet => 'Carteira';

  @override
  String get walletIntro =>
      'Uma carteira de 12 palavras guarda o Bitcoin (Lightning, via Spark) e os USDT e USDC (Polygon e Solana). Um papel só para guardar.';

  @override
  String get walletNew => 'Gerar 12 palavras novas';

  @override
  String get walletRestore => 'Restaurar de arquivo';

  @override
  String get walletTyped => 'ou digite as 12 palavras separadas por espaço';

  @override
  String get walletOwn => 'Usar minhas próprias carteiras';

  @override
  String get walletCreated => 'Carteira criada';

  @override
  String get walletLightning => 'Lightning (Spark)';

  @override
  String get walletReady => 'pronta';

  @override
  String get walletPolygon => 'USDT e USDC na Polygon';

  @override
  String get walletSolana => 'USDT e USDC na Solana';

  @override
  String get walletLiquid => 'Liquid (recebimento DePix)';

  @override
  String get walletKept =>
      'Este aparelho guarda só a chave do Spark. As chaves de USDT e USDC não ficam aqui: o dinheiro delas vai direto para a sua carteira.';

  @override
  String get walletOther => 'Usar outra carteira';

  @override
  String get walletOwnNote =>
      'Você vai informar suas próprias carteiras nos próximos passos: a seed do Spark (ou outro Lightning) e os endereços de USDT e USDC.';

  @override
  String get walletBackToWords => 'Voltar para a carteira de 12 palavras';

  @override
  String get walletNeed =>
      'Gere ou restaure a carteira de 12 palavras, ou escolha usar suas próprias carteiras.';

  @override
  String get sparkUsesWallet =>
      'O Spark usa a carteira de 12 palavras do passo anterior.';

  @override
  String get networksFromWallet =>
      'Endereços da sua carteira de 12 palavras. O USDT e o USDC recebidos caem direto neles.';

  @override
  String get fromWalletTag => 'da carteira';

  @override
  String get signupAsk => 'Você ainda não tem cadastro na ibirapay?';

  @override
  String get signupLink => 'Acesse aqui';

  @override
  String get signupRest => 'e faça seu cadastro.';

  @override
  String get signupDialogHint =>
      'Aponte a câmera de um celular para o QR, ou digite o endereço em outro aparelho.';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get activateHowTitle => 'Como ativar este aparelho';

  @override
  String activateHow1(String host) {
    return 'Entre no painel da sua loja: $host.';
  }

  @override
  String get activateHow2 => 'Abra Aparelhos e escolha Adicionar aparelho.';

  @override
  String get activateHow3Desktop =>
      'O painel mostra o código de ativação. Digite o código abaixo.';

  @override
  String get activateHow3Phone =>
      'O painel mostra o código de ativação. Toque em Ler QR do painel ou digite o código abaixo.';

  @override
  String get activateHow4 =>
      'Toque em Ativar. Se o código não funcionar, gere outro no painel.';

  @override
  String get recvBannerTitle => 'Troca de conta pedida pelo painel';

  @override
  String recvBannerBody(String who) {
    return '$who pediu para trocar onde o dinheiro cai (carteira na rede ou Lightning). Confira o destino e confirme com o PIN.';
  }

  @override
  String get recvBannerWaiting =>
      'Confirmado. O dinheiro só muda de conta quando o painel concluir a troca.';

  @override
  String get recvReview => 'Revisar';

  @override
  String get recvDialogTitle => 'Trocar a carteira de recebimento';

  @override
  String get recvNewAddress =>
      'Novo endereço (confira com o painel, caractere por caractere)';

  @override
  String get recvPolygon => 'Polygon (USDT/USDC)';

  @override
  String get recvSolana => 'Solana (USDT/USDC)';

  @override
  String get recvPin => 'PIN do dono';

  @override
  String get recvConfirm => 'Confirmar';

  @override
  String get recvDecline => 'Recusar';

  @override
  String get recvLater => 'Depois';

  @override
  String get lnFenced =>
      'Há uma troca do backend Lightning esperando o painel. Confirme ou recuse a troca antes de cobrar por Lightning.';

  @override
  String get recvLightning => 'Lightning';

  @override
  String recvLndHost(String host) {
    return 'LND remoto em $host';
  }

  @override
  String recvCertFp(String fp) {
    return 'Impressão do certificado: $fp';
  }

  @override
  String recvLndhubHost(String host) {
    return 'Carteira LndHub em $host';
  }

  @override
  String get recvSparkNote =>
      'Cada aparelho usa a própria carteira Spark; o seed nunca viaja.';

  @override
  String get recvLnPermissions =>
      'A nova chave pode criar e consultar faturas, não pode pagar.';

  @override
  String get panelKeyTitle => 'Chave do painel';

  @override
  String get panelKeyNone =>
      'Nenhuma chave do painel guardada: este aparelho recusa trocas de conta pedidas pelo painel. Cole a chave que o painel mostra em Recebimento.';

  @override
  String get panelKeyPaste => 'Colar a chave do painel';

  @override
  String get panelKeyHint => 'ibirapay-panel-key-v1:…';

  @override
  String get panelKeyScan => 'Ler o QR do painel';

  @override
  String get panelFingerprintQrHint =>
      'Abra o painel em Recebimento, toque em \"Ler QR do aparelho\" e aponte a câmera para este código.';

  @override
  String panelKeyPinned(String fingerprint) {
    return 'Chave guardada: $fingerprint. Confira com o que o painel mostra.';
  }

  @override
  String get panelKeySave => 'Guardar';

  @override
  String updateAvailable(String version) {
    return 'Nova versão $version disponível';
  }

  @override
  String get updateConfirmBody =>
      'A atualização acontece quando não houver pagamento em andamento: nenhuma venda é perdida.';

  @override
  String get updateAction => 'Atualizar';

  @override
  String get updateWaiting => 'Esperando um momento sem pagamentos…';

  @override
  String get updateDownloading => 'Baixando a atualização…';

  @override
  String get updateInstalling =>
      'Instalando a atualização. O caixa reabre sozinho.';

  @override
  String updateFailed(String why) {
    return 'A atualização não concluiu: $why';
  }

  @override
  String get updateMissingFiles =>
      'o site não publicou os arquivos desta versão';

  @override
  String get updateDownloadFailed => 'o download falhou ou não conferiu';

  @override
  String get updateSignatureFailed => 'a assinatura da release não confere';

  @override
  String updateAptHint(String version) {
    return 'Versão $version disponível. Esta instalação é do apt: rode sudo apt update && sudo apt install ibirapay-pdv';
  }

  @override
  String get depixPayerTitle => 'Dados do pagador (o DePix exige)';

  @override
  String get depixPayerName => 'Nome completo do pagador';

  @override
  String get depixPayerTax => 'CPF ou CNPJ (só números)';
}
