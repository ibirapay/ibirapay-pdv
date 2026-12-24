import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// No description provided for @langPt.
  ///
  /// In pt, this message translates to:
  /// **'Português'**
  String get langPt;

  /// No description provided for @langEn.
  ///
  /// In pt, this message translates to:
  /// **'English'**
  String get langEn;

  /// No description provided for @langEs.
  ///
  /// In pt, this message translates to:
  /// **'Español'**
  String get langEs;

  /// Before the ibirapay wordmark on customer-facing payment screens
  ///
  /// In pt, this message translates to:
  /// **'Pagamento via'**
  String get paymentVia;

  /// No description provided for @payTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cobrar'**
  String get payTitle;

  /// No description provided for @payTitleSale.
  ///
  /// In pt, this message translates to:
  /// **'Cobrar · venda #{id}'**
  String payTitleSale(String id);

  /// No description provided for @payTotal.
  ///
  /// In pt, this message translates to:
  /// **'Total a receber'**
  String get payTotal;

  /// No description provided for @payRemaining.
  ///
  /// In pt, this message translates to:
  /// **'Falta receber'**
  String get payRemaining;

  /// No description provided for @payTotalPaid.
  ///
  /// In pt, this message translates to:
  /// **'Total {total} · pago {paid}'**
  String payTotalPaid(String total, String paid);

  /// No description provided for @payChoose.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a forma de pagamento'**
  String get payChoose;

  /// No description provided for @payBackToCart.
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao carrinho'**
  String get payBackToCart;

  /// No description provided for @payVia.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento via'**
  String get payVia;

  /// No description provided for @railPix.
  ///
  /// In pt, this message translates to:
  /// **'Pix'**
  String get railPix;

  /// No description provided for @railPixSub.
  ///
  /// In pt, this message translates to:
  /// **'Confirmação em segundos'**
  String get railPixSub;

  /// No description provided for @railCard.
  ///
  /// In pt, this message translates to:
  /// **'Cartão'**
  String get railCard;

  /// No description provided for @railCardSub.
  ///
  /// In pt, this message translates to:
  /// **'Crédito ou débito'**
  String get railCardSub;

  /// No description provided for @railDebit.
  ///
  /// In pt, this message translates to:
  /// **'Cartão débito'**
  String get railDebit;

  /// No description provided for @railCredit.
  ///
  /// In pt, this message translates to:
  /// **'Cartão crédito'**
  String get railCredit;

  /// No description provided for @railCardTap.
  ///
  /// In pt, this message translates to:
  /// **'Cartão · Tap no app MP'**
  String get railCardTap;

  /// No description provided for @railCardQr.
  ///
  /// In pt, this message translates to:
  /// **'Cartão · QR no celular'**
  String get railCardQr;

  /// No description provided for @railBitcoin.
  ///
  /// In pt, this message translates to:
  /// **'Bitcoin'**
  String get railBitcoin;

  /// No description provided for @railBitcoinSub.
  ///
  /// In pt, this message translates to:
  /// **'Lightning'**
  String get railBitcoinSub;

  /// No description provided for @railStable.
  ///
  /// In pt, this message translates to:
  /// **'Stablecoin'**
  String get railStable;

  /// No description provided for @railStableSub.
  ///
  /// In pt, this message translates to:
  /// **'USDT ou USDC'**
  String get railStableSub;

  /// No description provided for @railCash.
  ///
  /// In pt, this message translates to:
  /// **'Dinheiro'**
  String get railCash;

  /// No description provided for @railCashSub.
  ///
  /// In pt, this message translates to:
  /// **'Calcula o troco'**
  String get railCashSub;

  /// No description provided for @cardWhich.
  ///
  /// In pt, this message translates to:
  /// **'Débito ou crédito?'**
  String get cardWhich;

  /// No description provided for @statusPending.
  ///
  /// In pt, this message translates to:
  /// **'aguardando'**
  String get statusPending;

  /// No description provided for @statusSettled.
  ///
  /// In pt, this message translates to:
  /// **'recebido'**
  String get statusSettled;

  /// No description provided for @statusExpired.
  ///
  /// In pt, this message translates to:
  /// **'expirado'**
  String get statusExpired;

  /// No description provided for @statusLate.
  ///
  /// In pt, this message translates to:
  /// **'fora da venda'**
  String get statusLate;

  /// No description provided for @detailChange.
  ///
  /// In pt, this message translates to:
  /// **'recebido {received}, troco {change}'**
  String detailChange(String received, String change);

  /// No description provided for @detailSats.
  ///
  /// In pt, this message translates to:
  /// **'{sats} sats'**
  String detailSats(String sats);

  /// No description provided for @detailRef.
  ///
  /// In pt, this message translates to:
  /// **'ref {ref}'**
  String detailRef(String ref);

  /// No description provided for @cancelCharge.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar cobrança'**
  String get cancelCharge;

  /// No description provided for @endCharge.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar cobrança'**
  String get endCharge;

  /// No description provided for @exchangeToConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Depósito de corretora a confirmar'**
  String get exchangeToConfirm;

  /// No description provided for @exchangeDeposit.
  ///
  /// In pt, this message translates to:
  /// **'Depósito de corretora'**
  String get exchangeDeposit;

  /// No description provided for @close.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get close;

  /// No description provided for @back.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get back;

  /// No description provided for @saleNotFinished.
  ///
  /// In pt, this message translates to:
  /// **'Venda NÃO finalizada: {error}'**
  String saleNotFinished(String error);

  /// No description provided for @mpStillProcessing.
  ///
  /// In pt, this message translates to:
  /// **'O Mercado Pago ainda está processando um pagamento dessa cobrança: aguarde.'**
  String get mpStillProcessing;

  /// No description provided for @cancelFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui cancelar: {error}'**
  String cancelFailed(String error);

  /// No description provided for @amountTitle.
  ///
  /// In pt, this message translates to:
  /// **'{rail} · falta {amount}'**
  String amountTitle(String rail, String amount);

  /// No description provided for @amountReceived.
  ///
  /// In pt, this message translates to:
  /// **'Valor recebido'**
  String get amountReceived;

  /// No description provided for @amountValue.
  ///
  /// In pt, this message translates to:
  /// **'Valor'**
  String get amountValue;

  /// No description provided for @amountInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Valor inválido'**
  String get amountInvalid;

  /// No description provided for @amountChange.
  ///
  /// In pt, this message translates to:
  /// **'Troco {amount}'**
  String amountChange(String amount);

  /// No description provided for @amountOver.
  ///
  /// In pt, this message translates to:
  /// **'Maior que o restante'**
  String get amountOver;

  /// No description provided for @amountWillRemain.
  ///
  /// In pt, this message translates to:
  /// **'Restará {amount} para outra forma'**
  String amountWillRemain(String amount);

  /// No description provided for @refNsu.
  ///
  /// In pt, this message translates to:
  /// **'NSU / autorização (opcional)'**
  String get refNsu;

  /// No description provided for @refPix.
  ///
  /// In pt, this message translates to:
  /// **'ID da transação Pix (opcional)'**
  String get refPix;

  /// No description provided for @confirmCash.
  ///
  /// In pt, this message translates to:
  /// **'Recebido'**
  String get confirmCash;

  /// No description provided for @confirmPixQr.
  ///
  /// In pt, this message translates to:
  /// **'Gerar QR Pix'**
  String get confirmPixQr;

  /// No description provided for @confirmPixBank.
  ///
  /// In pt, this message translates to:
  /// **'Pix conferido no app do banco'**
  String get confirmPixBank;

  /// No description provided for @confirmLn.
  ///
  /// In pt, this message translates to:
  /// **'Gerar QR Lightning'**
  String get confirmLn;

  /// No description provided for @confirmStable.
  ///
  /// In pt, this message translates to:
  /// **'Escolher USDT ou USDC'**
  String get confirmStable;

  /// No description provided for @confirmCardQr.
  ///
  /// In pt, this message translates to:
  /// **'Gerar QR do cartão'**
  String get confirmCardQr;

  /// No description provided for @confirmTap.
  ///
  /// In pt, this message translates to:
  /// **'Cobrar no app (Tap)'**
  String get confirmTap;

  /// No description provided for @confirmCardMachine.
  ///
  /// In pt, this message translates to:
  /// **'Aprovado na maquininha'**
  String get confirmCardMachine;

  /// No description provided for @lnTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bitcoin Lightning · {amount} = {sats} sats'**
  String lnTitle(String amount, String sats);

  /// No description provided for @copy.
  ///
  /// In pt, this message translates to:
  /// **'Copiar'**
  String get copy;

  /// No description provided for @copyInvoice.
  ///
  /// In pt, this message translates to:
  /// **'Copiar invoice'**
  String get copyInvoice;

  /// No description provided for @copyAddress.
  ///
  /// In pt, this message translates to:
  /// **'Copiar endereço'**
  String get copyAddress;

  /// No description provided for @copyPix.
  ///
  /// In pt, this message translates to:
  /// **'Copiar Pix copia e cola'**
  String get copyPix;

  /// No description provided for @copyLink.
  ///
  /// In pt, this message translates to:
  /// **'Copiar link'**
  String get copyLink;

  /// No description provided for @stablePayWith.
  ///
  /// In pt, this message translates to:
  /// **'Pagar {amount} com'**
  String stablePayWith(String amount);

  /// No description provided for @stableWhichNetwork.
  ///
  /// In pt, this message translates to:
  /// **'{coin} · em qual rede?'**
  String stableWhichNetwork(String coin);

  /// No description provided for @noShopAddress.
  ///
  /// In pt, this message translates to:
  /// **'sem endereço da loja'**
  String get noShopAddress;

  /// No description provided for @polygonTitle.
  ///
  /// In pt, this message translates to:
  /// **'{coin} Polygon · {amount}'**
  String polygonTitle(String coin, String amount);

  /// No description provided for @polygonHint.
  ///
  /// In pt, this message translates to:
  /// **'Envie {units} pela rede POLYGON. O valor que chega precisa ser esse: a taxa de saque da corretora é por conta do cliente. Inclui taxa de rede de {fee}.'**
  String polygonHint(String units, String fee);

  /// No description provided for @solanaTitle.
  ///
  /// In pt, this message translates to:
  /// **'{coin} Solana · {amount}'**
  String solanaTitle(String coin, String amount);

  /// No description provided for @solanaHint.
  ///
  /// In pt, this message translates to:
  /// **'Leia com a carteira (Phantom, Solflare, Backpack): {units} para a loja + taxa IBIRAPAY de {fee}, mais a taxa da rede em SOL.'**
  String solanaHint(String units, String fee);

  /// No description provided for @solanaExchange.
  ///
  /// In pt, this message translates to:
  /// **'Pagando de uma corretora?'**
  String get solanaExchange;

  /// No description provided for @solanaExchangeHint.
  ///
  /// In pt, this message translates to:
  /// **'Envie exatamente {units} pela rede SOLANA para este endereço. O valor que chega precisa ser esse: a taxa de saque da corretora é por conta do cliente.'**
  String solanaExchangeHint(String units);

  /// No description provided for @exchangeBusyAny.
  ///
  /// In pt, this message translates to:
  /// **'Outra cobrança de corretora em {coin} está aberta (neste ou em outro caixa): receba ou encerre aquela primeiro.'**
  String exchangeBusyAny(String coin);

  /// No description provided for @exchangeBusy.
  ///
  /// In pt, this message translates to:
  /// **'Outra cobrança de corretora em {coin} está aberta: receba ou encerre aquela primeiro.'**
  String exchangeBusy(String coin);

  /// No description provided for @endChargeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar a cobrança?'**
  String get endChargeTitle;

  /// No description provided for @endChargeBody.
  ///
  /// In pt, this message translates to:
  /// **'Só encerre se o cliente NÃO vai enviar mais nada. O restante da venda fica livre agora para outra forma de pagamento. O que ele já enviou até agora ainda entra na venda (a rede é conferida em cerca de 3 minutos). O que for enviado depois fica registrado fora da venda.'**
  String get endChargeBody;

  /// No description provided for @lnStopBody.
  ///
  /// In pt, this message translates to:
  /// **'Só encerre se o cliente NÃO vai pagar este QR. O valor fica livre agora para outra forma de pagamento. A cobrança continua no nó Lightning: se ele pagar antes de outra forma cobrir o valor, ela entra nesta venda; se pagar depois, fica registrada fora da venda.'**
  String get lnStopBody;

  /// No description provided for @showQr.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar o QR de novo'**
  String get showQr;

  /// No description provided for @cancelTapTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar o Tap?'**
  String get cancelTapTitle;

  /// No description provided for @cancelTapBody.
  ///
  /// In pt, this message translates to:
  /// **'Só cancele se você NÃO cobrou {amount} no app Mercado Pago. Um Tap cobrado depois disso não entra nesta venda.'**
  String cancelTapBody(String amount);

  /// No description provided for @confirmIpTap.
  ///
  /// In pt, this message translates to:
  /// **'Cobrar no app InfinitePay'**
  String get confirmIpTap;

  /// No description provided for @ipTapTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aproximação · {amount}'**
  String ipTapTitle(String amount);

  /// No description provided for @ipTapHint.
  ///
  /// In pt, this message translates to:
  /// **'Conclua no app InfinitePay: o cliente aproxima o cartão. Esta tela fecha sozinha quando a InfinitePay responder.'**
  String get ipTapHint;

  /// No description provided for @cancelIpTapBody.
  ///
  /// In pt, this message translates to:
  /// **'Só cancele se a InfinitePay NÃO cobrou {amount}: confira no app InfinitePay. Uma cobrança aprovada que chegar depois ainda entra nesta venda.'**
  String cancelIpTapBody(String amount);

  /// No description provided for @ipTapFailed.
  ///
  /// In pt, this message translates to:
  /// **'A InfinitePay não aprovou a cobrança. Tente de novo ou use outra forma de pagamento.'**
  String get ipTapFailed;

  /// No description provided for @testNoMoney.
  ///
  /// In pt, this message translates to:
  /// **'TESTE, SEM DINHEIRO REAL · '**
  String get testNoMoney;

  /// No description provided for @testShort.
  ///
  /// In pt, this message translates to:
  /// **'TESTE · '**
  String get testShort;

  /// No description provided for @pixTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pix · {amount}'**
  String pixTitle(String amount);

  /// No description provided for @cardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cartão · {amount}'**
  String cardTitle(String amount);

  /// No description provided for @cardHint.
  ///
  /// In pt, this message translates to:
  /// **'O cliente aponta a câmera e paga com o cartão no próprio celular'**
  String get cardHint;

  /// No description provided for @tapTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tap · {amount}'**
  String tapTitle(String amount);

  /// No description provided for @tapHint.
  ///
  /// In pt, this message translates to:
  /// **'Cobre exatamente {amount} no app Mercado Pago (Cobrar > Tap) e aproxime o cartão'**
  String tapHint(String amount);

  /// No description provided for @stableReceived.
  ///
  /// In pt, this message translates to:
  /// **'Recebido {got} de {total} {coin}'**
  String stableReceived(String got, String total, String coin);

  /// No description provided for @stableMissing.
  ///
  /// In pt, this message translates to:
  /// **' · faltam {missing}'**
  String stableMissing(String missing);

  /// No description provided for @partialPaid.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento PARCIAL: {got} de {total}. Falta {missing} em outra forma de pagamento.'**
  String partialPaid(String got, String total, String missing);

  /// No description provided for @chargeOverdue.
  ///
  /// In pt, this message translates to:
  /// **'Cobrança vencida: o que já foi enviado ainda está sendo conferido'**
  String get chargeOverdue;

  /// No description provided for @paymentReceived.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento recebido'**
  String get paymentReceived;

  /// No description provided for @chargeExpired.
  ///
  /// In pt, this message translates to:
  /// **'Cobrança expirada'**
  String get chargeExpired;

  /// No description provided for @waitingExpires.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando pagamento · expira em {time}'**
  String waitingExpires(String time);

  /// No description provided for @understood.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get understood;

  /// No description provided for @closeQr.
  ///
  /// In pt, this message translates to:
  /// **'Fechar QR'**
  String get closeQr;

  /// No description provided for @offerArrived.
  ///
  /// In pt, this message translates to:
  /// **'Chegou {units}{coin} de corretora às {time}. Confirme só se o cliente mostrou este saque.'**
  String offerArrived(String units, String coin, String time);

  /// No description provided for @notThisSale.
  ///
  /// In pt, this message translates to:
  /// **'Não é desta venda'**
  String get notThisSale;

  /// No description provided for @confirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @productsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Produtos'**
  String get productsTitle;

  /// No description provided for @newGroupTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Novo produto com variações (tamanho, cor)'**
  String get newGroupTooltip;

  /// No description provided for @stockCount.
  ///
  /// In pt, this message translates to:
  /// **'Contagem de estoque'**
  String get stockCount;

  /// No description provided for @countSaved.
  ///
  /// In pt, this message translates to:
  /// **'Contagem salva: {n} produto(s) ajustado(s)'**
  String countSaved(String n);

  /// No description provided for @countShort.
  ///
  /// In pt, this message translates to:
  /// **'Contagem'**
  String get countShort;

  /// No description provided for @newProduct.
  ///
  /// In pt, this message translates to:
  /// **'Novo produto'**
  String get newProduct;

  /// No description provided for @searchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar por nome ou código'**
  String get searchHint;

  /// No description provided for @noProducts.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum produto'**
  String get noProducts;

  /// No description provided for @groupSub.
  ///
  /// In pt, this message translates to:
  /// **'Produto com variações (tamanho, cor)'**
  String get groupSub;

  /// No description provided for @newVariant.
  ///
  /// In pt, this message translates to:
  /// **'Nova variação'**
  String get newVariant;

  /// No description provided for @addedOne.
  ///
  /// In pt, this message translates to:
  /// **'+1 {name}'**
  String addedOne(String name);

  /// No description provided for @moveStock.
  ///
  /// In pt, this message translates to:
  /// **'Movimentar estoque'**
  String get moveStock;

  /// No description provided for @edit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @tagLow.
  ///
  /// In pt, this message translates to:
  /// **'Estoque acabando'**
  String get tagLow;

  /// No description provided for @tagNegative.
  ///
  /// In pt, this message translates to:
  /// **'Estoque negativo'**
  String get tagNegative;

  /// No description provided for @tagExpiredLot.
  ///
  /// In pt, this message translates to:
  /// **'Lote vencido'**
  String get tagExpiredLot;

  /// No description provided for @editProduct.
  ///
  /// In pt, this message translates to:
  /// **'Editar produto'**
  String get editProduct;

  /// No description provided for @newWeighed.
  ///
  /// In pt, this message translates to:
  /// **'Novo produto pesado (PLU da balança {plu})'**
  String newWeighed(String plu);

  /// No description provided for @photo.
  ///
  /// In pt, this message translates to:
  /// **'Foto'**
  String get photo;

  /// No description provided for @addPhoto.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar foto'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Trocar foto'**
  String get changePhoto;

  /// No description provided for @gtinBad.
  ///
  /// In pt, this message translates to:
  /// **'Dígito verificador não confere: será usado como código interno'**
  String get gtinBad;

  /// No description provided for @nameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get nameLabel;

  /// No description provided for @pricePerKg.
  ///
  /// In pt, this message translates to:
  /// **'Preço por kg (R\$)'**
  String get pricePerKg;

  /// No description provided for @priceLabel.
  ///
  /// In pt, this message translates to:
  /// **'Preço (R\$)'**
  String get priceLabel;

  /// No description provided for @soldBy.
  ///
  /// In pt, this message translates to:
  /// **'Vendido por'**
  String get soldBy;

  /// No description provided for @unitUn.
  ///
  /// In pt, this message translates to:
  /// **'Unidade'**
  String get unitUn;

  /// No description provided for @unitKg.
  ///
  /// In pt, this message translates to:
  /// **'Quilo (kg)'**
  String get unitKg;

  /// No description provided for @costPerKg.
  ///
  /// In pt, this message translates to:
  /// **'Custo por kg (R\$), opcional'**
  String get costPerKg;

  /// No description provided for @costLabel.
  ///
  /// In pt, this message translates to:
  /// **'Custo (R\$), opcional'**
  String get costLabel;

  /// No description provided for @costHelp.
  ///
  /// In pt, this message translates to:
  /// **'Para o lucro no extrato'**
  String get costHelp;

  /// No description provided for @initStockKg.
  ///
  /// In pt, this message translates to:
  /// **'Estoque inicial (kg)'**
  String get initStockKg;

  /// No description provided for @initStockUn.
  ///
  /// In pt, this message translates to:
  /// **'Estoque inicial (unidades)'**
  String get initStockUn;

  /// No description provided for @stockUseMove.
  ///
  /// In pt, this message translates to:
  /// **'Estoque: {qty} (use \"Movimentar estoque\")'**
  String stockUseMove(String qty);

  /// No description provided for @trackLots.
  ///
  /// In pt, this message translates to:
  /// **'Controlar lote e validade'**
  String get trackLots;

  /// No description provided for @trackLotsSub.
  ///
  /// In pt, this message translates to:
  /// **'A entrada pede o lote; a venda sai primeiro do que vence antes'**
  String get trackLotsSub;

  /// No description provided for @minKg.
  ///
  /// In pt, this message translates to:
  /// **'Avisar quando restar até (kg)'**
  String get minKg;

  /// No description provided for @minUn.
  ///
  /// In pt, this message translates to:
  /// **'Avisar quando restar até (un)'**
  String get minUn;

  /// No description provided for @formInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Preencha código, nome, preço, custo e estoque válidos'**
  String get formInvalid;

  /// No description provided for @codeTaken.
  ///
  /// In pt, this message translates to:
  /// **'Código já cadastrado'**
  String get codeTaken;

  /// No description provided for @saveError.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao salvar: {error}'**
  String saveError(String error);

  /// No description provided for @photoError.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui obter a foto: {error}'**
  String photoError(String error);

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get save;

  /// No description provided for @kindPurchase.
  ///
  /// In pt, this message translates to:
  /// **'Compra'**
  String get kindPurchase;

  /// No description provided for @kindLoss.
  ///
  /// In pt, this message translates to:
  /// **'Perda'**
  String get kindLoss;

  /// No description provided for @kindReturn.
  ///
  /// In pt, this message translates to:
  /// **'Devolução'**
  String get kindReturn;

  /// No description provided for @kindAdjust.
  ///
  /// In pt, this message translates to:
  /// **'Ajuste'**
  String get kindAdjust;

  /// No description provided for @kindCount.
  ///
  /// In pt, this message translates to:
  /// **'Contagem'**
  String get kindCount;

  /// No description provided for @kindSale.
  ///
  /// In pt, this message translates to:
  /// **'Venda'**
  String get kindSale;

  /// No description provided for @kindRefund.
  ///
  /// In pt, this message translates to:
  /// **'Estorno'**
  String get kindRefund;

  /// No description provided for @kindBox.
  ///
  /// In pt, this message translates to:
  /// **'Compra por caixa'**
  String get kindBox;

  /// No description provided for @stockNowOf.
  ///
  /// In pt, this message translates to:
  /// **'{name} · estoque agora '**
  String stockNowOf(String name);

  /// No description provided for @box.
  ///
  /// In pt, this message translates to:
  /// **'Caixa'**
  String get box;

  /// No description provided for @packChip.
  ///
  /// In pt, this message translates to:
  /// **'{label} · {n} un'**
  String packChip(String label, String n);

  /// No description provided for @howManyBoxes.
  ///
  /// In pt, this message translates to:
  /// **'Quantas caixas'**
  String get howManyBoxes;

  /// No description provided for @boxCost.
  ///
  /// In pt, this message translates to:
  /// **'Custo da caixa (R\$), opcional'**
  String get boxCost;

  /// No description provided for @boxCostHelp.
  ///
  /// In pt, this message translates to:
  /// **'Atualiza o custo de cada unidade'**
  String get boxCostHelp;

  /// No description provided for @qtyKg.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade (kg)'**
  String get qtyKg;

  /// No description provided for @qtyUn.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade (unidades)'**
  String get qtyUn;

  /// No description provided for @adjustHelp.
  ///
  /// In pt, this message translates to:
  /// **'Use - para tirar'**
  String get adjustHelp;

  /// No description provided for @lot.
  ///
  /// In pt, this message translates to:
  /// **'Lote'**
  String get lot;

  /// No description provided for @expiryOptional.
  ///
  /// In pt, this message translates to:
  /// **'Validade (dia/mês/ano), opcional'**
  String get expiryOptional;

  /// No description provided for @noteOptional.
  ///
  /// In pt, this message translates to:
  /// **'Observação (opcional)'**
  String get noteOptional;

  /// No description provided for @lots.
  ///
  /// In pt, this message translates to:
  /// **'Lotes'**
  String get lots;

  /// No description provided for @expiresOn.
  ///
  /// In pt, this message translates to:
  /// **' · vence {date}'**
  String expiresOn(String date);

  /// No description provided for @lastMoves.
  ///
  /// In pt, this message translates to:
  /// **'Últimos movimentos'**
  String get lastMoves;

  /// No description provided for @lastMovesNone.
  ///
  /// In pt, this message translates to:
  /// **'Últimos movimentos: nenhum'**
  String get lastMovesNone;

  /// No description provided for @enterLot.
  ///
  /// In pt, this message translates to:
  /// **'Informe o lote'**
  String get enterLot;

  /// No description provided for @badExpiry.
  ///
  /// In pt, this message translates to:
  /// **'Validade inválida: use dia/mês/ano, ex.: 30/11/2026'**
  String get badExpiry;

  /// No description provided for @enterBoxes.
  ///
  /// In pt, this message translates to:
  /// **'Informe quantas caixas'**
  String get enterBoxes;

  /// No description provided for @badBoxCost.
  ///
  /// In pt, this message translates to:
  /// **'Custo da caixa inválido'**
  String get badBoxCost;

  /// No description provided for @enterQty.
  ///
  /// In pt, this message translates to:
  /// **'Informe a quantidade'**
  String get enterQty;

  /// No description provided for @saveCount.
  ///
  /// In pt, this message translates to:
  /// **'Salvar contagem'**
  String get saveCount;

  /// No description provided for @systemQty.
  ///
  /// In pt, this message translates to:
  /// **'sistema: {qty}'**
  String systemQty(String qty);

  /// No description provided for @badQtyIn.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade inválida em {name}'**
  String badQtyIn(String name);

  /// No description provided for @boxOf.
  ///
  /// In pt, this message translates to:
  /// **'Caixa de {name}'**
  String boxOf(String name);

  /// No description provided for @boxBarcode.
  ///
  /// In pt, this message translates to:
  /// **'Código de barras da caixa'**
  String get boxBarcode;

  /// No description provided for @unitsInBox.
  ///
  /// In pt, this message translates to:
  /// **'Unidades dentro da caixa'**
  String get unitsInBox;

  /// No description provided for @boxNameOpt.
  ///
  /// In pt, this message translates to:
  /// **'Nome (opcional), ex.: fardo'**
  String get boxNameOpt;

  /// No description provided for @boxesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Caixas (compra por caixa, venda por unidade)'**
  String get boxesTitle;

  /// No description provided for @removeBox.
  ///
  /// In pt, this message translates to:
  /// **'Remover caixa'**
  String get removeBox;

  /// No description provided for @addBox.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar caixa'**
  String get addBox;

  /// No description provided for @groupTitle.
  ///
  /// In pt, this message translates to:
  /// **'Produto com variações'**
  String get groupTitle;

  /// No description provided for @groupNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome (ex.: Camiseta)'**
  String get groupNameLabel;

  /// No description provided for @groupNameHelp.
  ///
  /// In pt, this message translates to:
  /// **'Depois você cadastra tamanho/cor, cada um com seu código e preço'**
  String get groupNameHelp;

  /// No description provided for @continueLabel.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get continueLabel;

  /// No description provided for @newVariantOf.
  ///
  /// In pt, this message translates to:
  /// **'Nova variação de {name}'**
  String newVariantOf(String name);

  /// No description provided for @variantLabel.
  ///
  /// In pt, this message translates to:
  /// **'Variação (ex.: M, azul)'**
  String get variantLabel;

  /// No description provided for @barcodeOrInternal.
  ///
  /// In pt, this message translates to:
  /// **'Código de barras ou interno'**
  String get barcodeOrInternal;

  /// No description provided for @variantNumbers.
  ///
  /// In pt, this message translates to:
  /// **'Preço, custo e estoque precisam ser números'**
  String get variantNumbers;

  /// No description provided for @noVariantsYet.
  ///
  /// In pt, this message translates to:
  /// **'{name} ainda não tem variações'**
  String noVariantsYet(String name);

  /// No description provided for @scanTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ler código'**
  String get scanTitle;

  /// No description provided for @torch.
  ///
  /// In pt, this message translates to:
  /// **'Lanterna'**
  String get torch;

  /// No description provided for @scanCameraOff.
  ///
  /// In pt, this message translates to:
  /// **'Câmera indisponível ({code}). Libere a permissão de câmera do app.'**
  String scanCameraOff(String code);

  /// No description provided for @tryAgain.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get tryAgain;

  /// No description provided for @lastCode.
  ///
  /// In pt, this message translates to:
  /// **'Último código: {code}'**
  String lastCode(String code);

  /// No description provided for @scanDone.
  ///
  /// In pt, this message translates to:
  /// **'Concluir'**
  String get scanDone;

  /// No description provided for @scanHint.
  ///
  /// In pt, this message translates to:
  /// **'Aponte para o código de barras'**
  String get scanHint;

  /// No description provided for @photoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Foto do produto'**
  String get photoTitle;

  /// No description provided for @cameraOff.
  ///
  /// In pt, this message translates to:
  /// **'Câmera indisponível: {error}'**
  String cameraOff(String error);

  /// No description provided for @shotFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui tirar a foto: {error}'**
  String shotFailed(String error);

  /// No description provided for @takePhoto.
  ///
  /// In pt, this message translates to:
  /// **'Tirar foto'**
  String get takePhoto;

  /// No description provided for @centerProduct.
  ///
  /// In pt, this message translates to:
  /// **'Centralize o produto no quadro'**
  String get centerProduct;

  /// No description provided for @salesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vendas e estornos'**
  String get salesTitle;

  /// No description provided for @periodToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get periodToday;

  /// No description provided for @periodYesterday.
  ///
  /// In pt, this message translates to:
  /// **'Ontem'**
  String get periodYesterday;

  /// No description provided for @periodWeek.
  ///
  /// In pt, this message translates to:
  /// **'7 dias'**
  String get periodWeek;

  /// No description provided for @owedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Devoluções a enviar ({n})'**
  String owedTitle(String n);

  /// No description provided for @salesSection.
  ///
  /// In pt, this message translates to:
  /// **'Vendas'**
  String get salesSection;

  /// No description provided for @saleNo.
  ///
  /// In pt, this message translates to:
  /// **'Venda #{id}'**
  String saleNo(String id);

  /// No description provided for @tagPaid.
  ///
  /// In pt, this message translates to:
  /// **'Paga'**
  String get tagPaid;

  /// No description provided for @tagRefunded.
  ///
  /// In pt, this message translates to:
  /// **'Estornada'**
  String get tagRefunded;

  /// No description provided for @tagDepixReversed.
  ///
  /// In pt, this message translates to:
  /// **'Pix revertida'**
  String get tagDepixReversed;

  /// No description provided for @noSales.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma venda no período'**
  String get noSales;

  /// No description provided for @alreadySent.
  ///
  /// In pt, this message translates to:
  /// **'Já enviei'**
  String get alreadySent;

  /// No description provided for @owedRefundOf.
  ///
  /// In pt, this message translates to:
  /// **'Devolução da venda #{id}'**
  String owedRefundOf(String id);

  /// No description provided for @sendRef.
  ///
  /// In pt, this message translates to:
  /// **'Referência do envio ({rail})'**
  String sendRef(String rail);

  /// No description provided for @sendRefHelp.
  ///
  /// In pt, this message translates to:
  /// **'Pix: código E2E · cripto: hash da transação'**
  String get sendRefHelp;

  /// No description provided for @ownerActionSent.
  ///
  /// In pt, this message translates to:
  /// **'confirmar devolução enviada'**
  String get ownerActionSent;

  /// No description provided for @ownerActionRefund.
  ///
  /// In pt, this message translates to:
  /// **'estornar venda'**
  String get ownerActionRefund;

  /// No description provided for @ownerPin.
  ///
  /// In pt, this message translates to:
  /// **'PIN do dono: {action}'**
  String ownerPin(String action);

  /// No description provided for @settingsPin.
  ///
  /// In pt, this message translates to:
  /// **'PIN das configurações'**
  String get settingsPin;

  /// No description provided for @fieldRequired.
  ///
  /// In pt, this message translates to:
  /// **'Campo obrigatório'**
  String get fieldRequired;

  /// No description provided for @fieldBadNumber.
  ///
  /// In pt, this message translates to:
  /// **'Valor inválido'**
  String get fieldBadNumber;

  /// No description provided for @pinForgotHint.
  ///
  /// In pt, this message translates to:
  /// **'Esqueceu o PIN? Só um reset de fábrica reabre as configurações.'**
  String get pinForgotHint;

  /// No description provided for @galleryTab.
  ///
  /// In pt, this message translates to:
  /// **'Galeria do aparelho'**
  String get galleryTab;

  /// No description provided for @cameraTab.
  ///
  /// In pt, this message translates to:
  /// **'Câmera'**
  String get cameraTab;

  /// No description provided for @galleryEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma imagem no aparelho'**
  String get galleryEmpty;

  /// No description provided for @galleryPerm.
  ///
  /// In pt, this message translates to:
  /// **'Toque para permitir o acesso às imagens do aparelho'**
  String get galleryPerm;

  /// No description provided for @galleryDenied.
  ///
  /// In pt, this message translates to:
  /// **'Acesso às imagens negado. Libere nas configurações do aparelho ou reprovisione o caixa.'**
  String get galleryDenied;

  /// No description provided for @noPinTitle.
  ///
  /// In pt, this message translates to:
  /// **'Este caixa não tem PIN'**
  String get noPinTitle;

  /// No description provided for @noPinBody.
  ///
  /// In pt, this message translates to:
  /// **'As configurações e as ações do dono ficam fechadas até o PIN ser definido pelo provisionamento do aparelho (tool/provision.py, com o aparelho no cabo).'**
  String get noPinBody;

  /// No description provided for @pinLabel.
  ///
  /// In pt, this message translates to:
  /// **'PIN'**
  String get pinLabel;

  /// No description provided for @pinEnter.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get pinEnter;

  /// No description provided for @total.
  ///
  /// In pt, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @refundAt.
  ///
  /// In pt, this message translates to:
  /// **'Estorno em {when}: {reason}'**
  String refundAt(String when, String reason);

  /// No description provided for @refundDrawerOut.
  ///
  /// In pt, this message translates to:
  /// **'saiu da gaveta'**
  String get refundDrawerOut;

  /// No description provided for @refundSentRef.
  ///
  /// In pt, this message translates to:
  /// **'enviado {ref}'**
  String refundSentRef(String ref);

  /// No description provided for @refundToSend.
  ///
  /// In pt, this message translates to:
  /// **'a enviar'**
  String get refundToSend;

  /// No description provided for @refundSale.
  ///
  /// In pt, this message translates to:
  /// **'Estornar venda'**
  String get refundSale;

  /// No description provided for @refundThisSale.
  ///
  /// In pt, this message translates to:
  /// **'Estornar esta venda?'**
  String get refundThisSale;

  /// No description provided for @refundReason.
  ///
  /// In pt, this message translates to:
  /// **'Motivo do estorno'**
  String get refundReason;

  /// No description provided for @reasonQuit.
  ///
  /// In pt, this message translates to:
  /// **'Cliente desistiu'**
  String get reasonQuit;

  /// No description provided for @reasonDefect.
  ///
  /// In pt, this message translates to:
  /// **'Produto com defeito'**
  String get reasonDefect;

  /// No description provided for @reasonTypo.
  ///
  /// In pt, this message translates to:
  /// **'Erro de digitação'**
  String get reasonTypo;

  /// No description provided for @reasonOther.
  ///
  /// In pt, this message translates to:
  /// **'Outro'**
  String get reasonOther;

  /// No description provided for @reasonWhich.
  ///
  /// In pt, this message translates to:
  /// **'Qual o motivo?'**
  String get reasonWhich;

  /// No description provided for @reasonDetail.
  ///
  /// In pt, this message translates to:
  /// **'Detalhe (opcional)'**
  String get reasonDetail;

  /// No description provided for @refundDrawer.
  ///
  /// In pt, this message translates to:
  /// **'Sai {amount} do dinheiro da gaveta agora.'**
  String refundDrawer(String amount);

  /// No description provided for @refundManual.
  ///
  /// In pt, this message translates to:
  /// **'Você precisa devolver {amount} por fora (Pix, cartão, Lightning, cripto) e anotar a referência.'**
  String refundManual(String amount);

  /// No description provided for @refundFinal.
  ///
  /// In pt, this message translates to:
  /// **'O estoque volta. Isso não pode ser desfeito.'**
  String get refundFinal;

  /// No description provided for @refundAmount.
  ///
  /// In pt, this message translates to:
  /// **'Estornar {amount}'**
  String refundAmount(String amount);

  /// No description provided for @saleRefundedDone.
  ///
  /// In pt, this message translates to:
  /// **'Venda estornada'**
  String get saleRefundedDone;

  /// No description provided for @tabSale.
  ///
  /// In pt, this message translates to:
  /// **'Venda'**
  String get tabSale;

  /// No description provided for @tabCash.
  ///
  /// In pt, this message translates to:
  /// **'Caixa'**
  String get tabCash;

  /// No description provided for @tabStatement.
  ///
  /// In pt, this message translates to:
  /// **'Extrato'**
  String get tabStatement;

  /// No description provided for @tabStock.
  ///
  /// In pt, this message translates to:
  /// **'Estoque'**
  String get tabStock;

  /// No description provided for @tabSettings.
  ///
  /// In pt, this message translates to:
  /// **'Ajustes'**
  String get tabSettings;

  /// No description provided for @modeCatalog.
  ///
  /// In pt, this message translates to:
  /// **'Catálogo'**
  String get modeCatalog;

  /// No description provided for @modePos.
  ///
  /// In pt, this message translates to:
  /// **'POS'**
  String get modePos;

  /// No description provided for @shiftClosed.
  ///
  /// In pt, this message translates to:
  /// **'Caixa fechado · toque para abrir'**
  String get shiftClosed;

  /// No description provided for @shiftSince.
  ///
  /// In pt, this message translates to:
  /// **'{who} · caixa desde {when}'**
  String shiftSince(String who, String when);

  /// No description provided for @shiftStale.
  ///
  /// In pt, this message translates to:
  /// **'{who} · caixa desde {when} · feche e confira'**
  String shiftStale(String who, String when);

  /// No description provided for @searchProductHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar produto ou código'**
  String get searchProductHint;

  /// No description provided for @catAll.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get catAll;

  /// No description provided for @catNew.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get catNew;

  /// No description provided for @cartItems.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 item} other{{n} itens}}'**
  String cartItems(int n);

  /// No description provided for @cartView.
  ///
  /// In pt, this message translates to:
  /// **'Ver carrinho'**
  String get cartView;

  /// No description provided for @charge.
  ///
  /// In pt, this message translates to:
  /// **'Cobrar'**
  String get charge;

  /// No description provided for @chargeAmount.
  ///
  /// In pt, this message translates to:
  /// **'Cobrar {amount}'**
  String chargeAmount(String amount);

  /// No description provided for @chargeF2.
  ///
  /// In pt, this message translates to:
  /// **'Cobrar (F2)'**
  String get chargeF2;

  /// No description provided for @cartTitle.
  ///
  /// In pt, this message translates to:
  /// **'Carrinho'**
  String get cartTitle;

  /// No description provided for @cartEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Carrinho vazio'**
  String get cartEmpty;

  /// No description provided for @cartEmptyHint.
  ///
  /// In pt, this message translates to:
  /// **'Leia um código de barras'**
  String get cartEmptyHint;

  /// No description provided for @cancelSale.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar venda'**
  String get cancelSale;

  /// No description provided for @cartEach.
  ///
  /// In pt, this message translates to:
  /// **'{price} cada'**
  String cartEach(String price);

  /// No description provided for @removeOne.
  ///
  /// In pt, this message translates to:
  /// **'Tirar um'**
  String get removeOne;

  /// No description provided for @addOne.
  ///
  /// In pt, this message translates to:
  /// **'Mais um'**
  String get addOne;

  /// No description provided for @posAmountLabel.
  ///
  /// In pt, this message translates to:
  /// **'Valor da venda'**
  String get posAmountLabel;

  /// No description provided for @posDescription.
  ///
  /// In pt, this message translates to:
  /// **'+ Descrição'**
  String get posDescription;

  /// No description provided for @posDescriptionHide.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar descrição'**
  String get posDescriptionHide;

  /// No description provided for @posDescriptionHint.
  ///
  /// In pt, this message translates to:
  /// **'Descrição (opcional)'**
  String get posDescriptionHint;

  /// No description provided for @deskKeysIntro.
  ///
  /// In pt, this message translates to:
  /// **'Também vale o teclado numérico:'**
  String get deskKeysIntro;

  /// No description provided for @deskKeyCharge.
  ///
  /// In pt, this message translates to:
  /// **'cobra'**
  String get deskKeyCharge;

  /// No description provided for @deskKeyErase.
  ///
  /// In pt, this message translates to:
  /// **'apaga'**
  String get deskKeyErase;

  /// No description provided for @deskKeyClear.
  ///
  /// In pt, this message translates to:
  /// **'limpa'**
  String get deskKeyClear;

  /// No description provided for @deskLastSales.
  ///
  /// In pt, this message translates to:
  /// **'Últimas vendas'**
  String get deskLastSales;

  /// No description provided for @posMax.
  ///
  /// In pt, this message translates to:
  /// **'Valor máximo: R\$ 99.999,99'**
  String get posMax;

  /// No description provided for @posClear.
  ///
  /// In pt, this message translates to:
  /// **'Apagar tudo'**
  String get posClear;

  /// No description provided for @posBackspace.
  ///
  /// In pt, this message translates to:
  /// **'Apagar um dígito'**
  String get posBackspace;

  /// No description provided for @batteryLow.
  ///
  /// In pt, this message translates to:
  /// **'Bateria fraca ({pct}%). Conecte o carregador.'**
  String batteryLow(String pct);

  /// No description provided for @avisosCount.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 aviso do caixa} other{{n} avisos do caixa}}'**
  String avisosCount(int n);

  /// No description provided for @avisosView.
  ///
  /// In pt, this message translates to:
  /// **'Ver'**
  String get avisosView;

  /// No description provided for @avisosTitle.
  ///
  /// In pt, this message translates to:
  /// **'Avisos do caixa'**
  String get avisosTitle;

  /// No description provided for @resumeSale.
  ///
  /// In pt, this message translates to:
  /// **'Venda #{id} tem pagamento recebido e não foi finalizada'**
  String resumeSale(String id);

  /// No description provided for @resume.
  ///
  /// In pt, this message translates to:
  /// **'Retomar'**
  String get resume;

  /// No description provided for @latePaid.
  ///
  /// In pt, this message translates to:
  /// **'{n} pagamento(s) recebido(s) fora da venda: confira no extrato'**
  String latePaid(String n);

  /// No description provided for @offersPending.
  ///
  /// In pt, this message translates to:
  /// **'Depósito de corretora a confirmar ({n})'**
  String offersPending(String n);

  /// No description provided for @offersDialogTitle.
  ///
  /// In pt, this message translates to:
  /// **'Depósitos de corretora'**
  String get offersDialogTitle;

  /// No description provided for @restoreTitle.
  ///
  /// In pt, this message translates to:
  /// **'Restauração de backup'**
  String get restoreTitle;

  /// No description provided for @staleTitle.
  ///
  /// In pt, this message translates to:
  /// **'Caixa de outro dia ainda aberto'**
  String get staleTitle;

  /// No description provided for @staleBody.
  ///
  /// In pt, this message translates to:
  /// **'{who} abriu o caixa #{id} em {when}. Feche e confira o dinheiro antes de seguir.'**
  String staleBody(String who, String id, String when);

  /// No description provided for @later.
  ///
  /// In pt, this message translates to:
  /// **'Depois'**
  String get later;

  /// No description provided for @closeNow.
  ///
  /// In pt, this message translates to:
  /// **'Fechar agora'**
  String get closeNow;

  /// No description provided for @stableOff.
  ///
  /// In pt, this message translates to:
  /// **'USDT/USDC desligado: {error}'**
  String stableOff(String error);

  /// No description provided for @scanReadError.
  ///
  /// In pt, this message translates to:
  /// **'Erro na leitura: {error}'**
  String scanReadError(String error);

  /// No description provided for @scanBox.
  ///
  /// In pt, this message translates to:
  /// **'Caixa com {n} {name}'**
  String scanBox(String n, String name);

  /// No description provided for @pluNotKg.
  ///
  /// In pt, this message translates to:
  /// **'PLU {plu} está cadastrado como \"un\", mude para kg'**
  String pluNotKg(String plu);

  /// No description provided for @scanned.
  ///
  /// In pt, this message translates to:
  /// **'{name} escaneado'**
  String scanned(String name);

  /// No description provided for @scannedKg.
  ///
  /// In pt, this message translates to:
  /// **'{name} {qty} escaneado'**
  String scannedKg(String name, String qty);

  /// No description provided for @pluUnknown.
  ///
  /// In pt, this message translates to:
  /// **'PLU {code} da balança não cadastrado'**
  String pluUnknown(String code);

  /// No description provided for @codeUnknown.
  ///
  /// In pt, this message translates to:
  /// **'Código {code} não cadastrado'**
  String codeUnknown(String code);

  /// No description provided for @pickVariant.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a variação (tamanho, cor)'**
  String get pickVariant;

  /// No description provided for @soldByKg.
  ///
  /// In pt, this message translates to:
  /// **'{name} é vendido por kg: leia a etiqueta da balança'**
  String soldByKg(String name);

  /// No description provided for @expiredTitle.
  ///
  /// In pt, this message translates to:
  /// **'Produto vencido no carrinho'**
  String get expiredTitle;

  /// No description provided for @expiredLine.
  ///
  /// In pt, this message translates to:
  /// **'{name}: {qty} vencido(s)'**
  String expiredLine(String name, String qty);

  /// No description provided for @sellAnyway.
  ///
  /// In pt, this message translates to:
  /// **'Vender mesmo assim'**
  String get sellAnyway;

  /// No description provided for @sellAnywayAsk.
  ///
  /// In pt, this message translates to:
  /// **'Vender mesmo assim?'**
  String get sellAnywayAsk;

  /// No description provided for @saleDone.
  ///
  /// In pt, this message translates to:
  /// **'Venda #{id} finalizada'**
  String saleDone(String id);

  /// No description provided for @saleDoneTotal.
  ///
  /// In pt, this message translates to:
  /// **'Venda #{id} finalizada. Total {total}'**
  String saleDoneTotal(String id, String total);

  /// No description provided for @saleDoneChange.
  ///
  /// In pt, this message translates to:
  /// **'Venda #{id} finalizada. Total {total}, troco {change}'**
  String saleDoneChange(String id, String total, String change);

  /// No description provided for @change.
  ///
  /// In pt, this message translates to:
  /// **'Troco'**
  String get change;

  /// No description provided for @print.
  ///
  /// In pt, this message translates to:
  /// **'Imprimir'**
  String get print;

  /// No description provided for @newSale.
  ///
  /// In pt, this message translates to:
  /// **'Nova venda'**
  String get newSale;

  /// No description provided for @printFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não imprimi: {error}'**
  String printFailed(String error);

  /// No description provided for @lnCheckFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui conferir pagamentos Lightning pendentes: {error}'**
  String lnCheckFailed(String error);

  /// No description provided for @mpCheckFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui conferir Pix Mercado Pago pendentes: {error}'**
  String mpCheckFailed(String error);

  /// No description provided for @totalAmount.
  ///
  /// In pt, this message translates to:
  /// **'Total {amount}'**
  String totalAmount(String amount);

  /// No description provided for @stockTitle.
  ///
  /// In pt, this message translates to:
  /// **'Estoque'**
  String get stockTitle;

  /// No description provided for @catName.
  ///
  /// In pt, this message translates to:
  /// **'Nome da categoria'**
  String get catName;

  /// No description provided for @chargingNow.
  ///
  /// In pt, this message translates to:
  /// **'Finalizando a cobrança, tente de novo em instantes'**
  String get chargingNow;

  /// No description provided for @shiftOpenTitle.
  ///
  /// In pt, this message translates to:
  /// **'Abrir caixa'**
  String get shiftOpenTitle;

  /// No description provided for @shiftWho.
  ///
  /// In pt, this message translates to:
  /// **'Quem está no caixa?'**
  String get shiftWho;

  /// No description provided for @yourName.
  ///
  /// In pt, this message translates to:
  /// **'Seu nome'**
  String get yourName;

  /// No description provided for @floatLabel.
  ///
  /// In pt, this message translates to:
  /// **'Dinheiro na gaveta agora (fundo de caixa)'**
  String get floatLabel;

  /// No description provided for @floatInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Fundo de caixa inválido'**
  String get floatInvalid;

  /// No description provided for @tapYourName.
  ///
  /// In pt, this message translates to:
  /// **'Toque no seu nome'**
  String get tapYourName;

  /// No description provided for @moveSangria.
  ///
  /// In pt, this message translates to:
  /// **'Sangria (tirar dinheiro)'**
  String get moveSangria;

  /// No description provided for @moveSuprimento.
  ///
  /// In pt, this message translates to:
  /// **'Suprimento (pôr dinheiro)'**
  String get moveSuprimento;

  /// No description provided for @reasonLabel.
  ///
  /// In pt, this message translates to:
  /// **'Motivo'**
  String get reasonLabel;

  /// No description provided for @reasonBank.
  ///
  /// In pt, this message translates to:
  /// **'Depósito no banco'**
  String get reasonBank;

  /// No description provided for @reasonSupplier.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento de fornecedor'**
  String get reasonSupplier;

  /// No description provided for @reasonOwner.
  ///
  /// In pt, this message translates to:
  /// **'Retirada do dono'**
  String get reasonOwner;

  /// No description provided for @reasonChange.
  ///
  /// In pt, this message translates to:
  /// **'Reforço de troco'**
  String get reasonChange;

  /// No description provided for @reasonFloat.
  ///
  /// In pt, this message translates to:
  /// **'Fundo adicional'**
  String get reasonFloat;

  /// No description provided for @registerPrint.
  ///
  /// In pt, this message translates to:
  /// **'Registrar e imprimir'**
  String get registerPrint;

  /// No description provided for @closeShiftTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fechar caixa'**
  String get closeShiftTitle;

  /// No description provided for @changeShiftTitle.
  ///
  /// In pt, this message translates to:
  /// **'Trocar turno'**
  String get changeShiftTitle;

  /// No description provided for @expectedCash.
  ///
  /// In pt, this message translates to:
  /// **'Dinheiro esperado na gaveta'**
  String get expectedCash;

  /// No description provided for @countedCash.
  ///
  /// In pt, this message translates to:
  /// **'Dinheiro contado'**
  String get countedCash;

  /// No description provided for @invalidValue.
  ///
  /// In pt, this message translates to:
  /// **'Valor inválido'**
  String get invalidValue;

  /// No description provided for @diffOk.
  ///
  /// In pt, this message translates to:
  /// **'Confere'**
  String get diffOk;

  /// No description provided for @diffOver.
  ///
  /// In pt, this message translates to:
  /// **'Sobra {amount}'**
  String diffOver(String amount);

  /// No description provided for @diffShort.
  ///
  /// In pt, this message translates to:
  /// **'Falta {amount}'**
  String diffShort(String amount);

  /// No description provided for @diffReason.
  ///
  /// In pt, this message translates to:
  /// **'Motivo da diferença'**
  String get diffReason;

  /// No description provided for @whoTakesOver.
  ///
  /// In pt, this message translates to:
  /// **'Quem assume o caixa? (começa com {amount})'**
  String whoTakesOver(String amount);

  /// No description provided for @theCountedValue.
  ///
  /// In pt, this message translates to:
  /// **'o valor contado'**
  String get theCountedValue;

  /// No description provided for @changeAndPrint.
  ///
  /// In pt, this message translates to:
  /// **'Trocar e imprimir'**
  String get changeAndPrint;

  /// No description provided for @closeAndPrint.
  ///
  /// In pt, this message translates to:
  /// **'Fechar e imprimir'**
  String get closeAndPrint;

  /// No description provided for @shiftClosedReport.
  ///
  /// In pt, this message translates to:
  /// **'Caixa #{id} fechado'**
  String shiftClosedReport(String id);

  /// No description provided for @printAgain.
  ///
  /// In pt, this message translates to:
  /// **'Imprimir de novo'**
  String get printAgain;

  /// No description provided for @shiftClosedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Caixa fechado'**
  String get shiftClosedTitle;

  /// No description provided for @shiftHeader.
  ///
  /// In pt, this message translates to:
  /// **'Caixa #{id} · {who} · desde {when}'**
  String shiftHeader(String id, String who, String when);

  /// No description provided for @rowFloat.
  ///
  /// In pt, this message translates to:
  /// **'Fundo de caixa'**
  String get rowFloat;

  /// No description provided for @rowCashSales.
  ///
  /// In pt, this message translates to:
  /// **'Vendas em dinheiro'**
  String get rowCashSales;

  /// No description provided for @rowSuprimentos.
  ///
  /// In pt, this message translates to:
  /// **'Suprimentos'**
  String get rowSuprimentos;

  /// No description provided for @rowSangrias.
  ///
  /// In pt, this message translates to:
  /// **'Sangrias'**
  String get rowSangrias;

  /// No description provided for @rowRefundsCash.
  ///
  /// In pt, this message translates to:
  /// **'Estornos em dinheiro'**
  String get rowRefundsCash;

  /// No description provided for @receivedHere.
  ///
  /// In pt, this message translates to:
  /// **'Recebido neste caixa ({n} vendas)'**
  String receivedHere(String n);

  /// No description provided for @parkedSales.
  ///
  /// In pt, this message translates to:
  /// **'Vendas em aberto: {list}'**
  String parkedSales(String list);

  /// No description provided for @movesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Movimentos'**
  String get movesTitle;

  /// No description provided for @kindSangriaWord.
  ///
  /// In pt, this message translates to:
  /// **'Sangria'**
  String get kindSangriaWord;

  /// No description provided for @kindSuprimentoWord.
  ///
  /// In pt, this message translates to:
  /// **'Suprimento'**
  String get kindSuprimentoWord;

  /// No description provided for @pastShifts.
  ///
  /// In pt, this message translates to:
  /// **'Caixas anteriores'**
  String get pastShifts;

  /// No description provided for @pastMatched.
  ///
  /// In pt, this message translates to:
  /// **'conferiu'**
  String get pastMatched;

  /// No description provided for @pastDiff.
  ///
  /// In pt, this message translates to:
  /// **'diferença {diff}: {why}'**
  String pastDiff(String diff, String why);

  /// No description provided for @addAttendantFirst.
  ///
  /// In pt, this message translates to:
  /// **'Cadastre outro atendente em Ajustes > Atendentes'**
  String get addAttendantFirst;

  /// No description provided for @mailNotQueued.
  ///
  /// In pt, this message translates to:
  /// **'E-mail do fechamento não enfileirado ({error}): será tentado de novo ao abrir o aplicativo'**
  String mailNotQueued(String error);

  /// No description provided for @shiftTitle.
  ///
  /// In pt, this message translates to:
  /// **'Caixa #{id}'**
  String shiftTitle(String id);

  /// No description provided for @stmtMail.
  ///
  /// In pt, this message translates to:
  /// **'Enviar por e-mail'**
  String get stmtMail;

  /// No description provided for @stmtShiftNow.
  ///
  /// In pt, this message translates to:
  /// **'Caixa atual'**
  String get stmtShiftNow;

  /// No description provided for @kpiNet.
  ///
  /// In pt, this message translates to:
  /// **'Faturamento líquido'**
  String get kpiNet;

  /// No description provided for @kpiProfit.
  ///
  /// In pt, this message translates to:
  /// **'Lucro'**
  String get kpiProfit;

  /// No description provided for @kpiSales.
  ///
  /// In pt, this message translates to:
  /// **'Vendas'**
  String get kpiSales;

  /// No description provided for @kpiRefunds.
  ///
  /// In pt, this message translates to:
  /// **'Estornos'**
  String get kpiRefunds;

  /// No description provided for @profitNoCost.
  ///
  /// In pt, this message translates to:
  /// **'vendido sem custo cadastrado'**
  String get profitNoCost;

  /// No description provided for @receivedByRail.
  ///
  /// In pt, this message translates to:
  /// **'Recebido por forma'**
  String get receivedByRail;

  /// No description provided for @receivedTotal.
  ///
  /// In pt, this message translates to:
  /// **'Total recebido'**
  String get receivedTotal;

  /// No description provided for @returnedRail.
  ///
  /// In pt, this message translates to:
  /// **'Devolvido {rail}'**
  String returnedRail(String rail);

  /// No description provided for @outsideSales.
  ///
  /// In pt, this message translates to:
  /// **'Fora de venda ({n})'**
  String outsideSales(String n);

  /// No description provided for @topSold.
  ///
  /// In pt, this message translates to:
  /// **'Mais vendidos'**
  String get topSold;

  /// No description provided for @expiringTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vencimentos'**
  String get expiringTitle;

  /// No description provided for @lotWord.
  ///
  /// In pt, this message translates to:
  /// **'lote'**
  String get lotWord;

  /// No description provided for @reconcileTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conferência'**
  String get reconcileTitle;

  /// No description provided for @canceledSales.
  ///
  /// In pt, this message translates to:
  /// **'Vendas canceladas'**
  String get canceledSales;

  /// No description provided for @diffLine.
  ///
  /// In pt, this message translates to:
  /// **'Caixa #{id} · {who}: {why}'**
  String diffLine(String id, String who, String why);

  /// No description provided for @mailQueued.
  ///
  /// In pt, this message translates to:
  /// **'Extrato na fila para o seu e-mail'**
  String get mailQueued;

  /// No description provided for @mailLimit.
  ///
  /// In pt, this message translates to:
  /// **'Limite de {n} extratos por dia no e-mail (o fechamento do caixa não é afetado)'**
  String mailLimit(String n);

  /// No description provided for @mailDup.
  ///
  /// In pt, this message translates to:
  /// **'Este extrato já foi enviado ou está na fila nesta hora'**
  String get mailDup;

  /// No description provided for @secReceiving.
  ///
  /// In pt, this message translates to:
  /// **'Recebimento'**
  String get secReceiving;

  /// No description provided for @secStore.
  ///
  /// In pt, this message translates to:
  /// **'Loja'**
  String get secStore;

  /// No description provided for @secData.
  ///
  /// In pt, this message translates to:
  /// **'Dados'**
  String get secData;

  /// No description provided for @secSecurity.
  ///
  /// In pt, this message translates to:
  /// **'Segurança'**
  String get secSecurity;

  /// No description provided for @secFiscal.
  ///
  /// In pt, this message translates to:
  /// **'Fiscal'**
  String get secFiscal;

  /// No description provided for @rowBank.
  ///
  /// In pt, this message translates to:
  /// **'Banco (Pix e cartão)'**
  String get rowBank;

  /// No description provided for @rowNetworks.
  ///
  /// In pt, this message translates to:
  /// **'Redes (USDT/USDC)'**
  String get rowNetworks;

  /// No description provided for @rowTillMode.
  ///
  /// In pt, this message translates to:
  /// **'Modo do caixa'**
  String get rowTillMode;

  /// No description provided for @rowScreen.
  ///
  /// In pt, this message translates to:
  /// **'Tela apaga depois de'**
  String get rowScreen;

  /// No description provided for @screenNever.
  ///
  /// In pt, this message translates to:
  /// **'Nunca'**
  String get screenNever;

  /// No description provided for @screen30.
  ///
  /// In pt, this message translates to:
  /// **'30 segundos'**
  String get screen30;

  /// No description provided for @screen60.
  ///
  /// In pt, this message translates to:
  /// **'1 minuto'**
  String get screen60;

  /// No description provided for @screen300.
  ///
  /// In pt, this message translates to:
  /// **'5 minutos'**
  String get screen300;

  /// No description provided for @rowAttendants.
  ///
  /// In pt, this message translates to:
  /// **'Atendentes'**
  String get rowAttendants;

  /// No description provided for @rowAttendantsSub.
  ///
  /// In pt, this message translates to:
  /// **'Quem pode abrir o caixa'**
  String get rowAttendantsSub;

  /// No description provided for @rowRails.
  ///
  /// In pt, this message translates to:
  /// **'Formas de pagamento'**
  String get rowRails;

  /// No description provided for @rowRailsSub.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar formas na tela deste caixa'**
  String get rowRailsSub;

  /// No description provided for @rowPrintTest.
  ///
  /// In pt, this message translates to:
  /// **'Imprimir teste'**
  String get rowPrintTest;

  /// No description provided for @rowPrintTestSub.
  ///
  /// In pt, this message translates to:
  /// **'Comprovante de exemplo, sem venda'**
  String get rowPrintTestSub;

  /// No description provided for @rowBackup.
  ///
  /// In pt, this message translates to:
  /// **'Backup e planilhas'**
  String get rowBackup;

  /// No description provided for @rowBackupSub.
  ///
  /// In pt, this message translates to:
  /// **'Cópia cifrada, restaurar, CSV'**
  String get rowBackupSub;

  /// No description provided for @rowMail.
  ///
  /// In pt, this message translates to:
  /// **'Relatórios por e-mail'**
  String get rowMail;

  /// No description provided for @rowMailSub.
  ///
  /// In pt, this message translates to:
  /// **'Fechamento e extrato para o dono'**
  String get rowMailSub;

  /// No description provided for @rowPin.
  ///
  /// In pt, this message translates to:
  /// **'Trocar PIN'**
  String get rowPin;

  /// No description provided for @rowLanguage.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get rowLanguage;

  /// No description provided for @rowFiscal.
  ///
  /// In pt, this message translates to:
  /// **'Impostos e nota fiscal'**
  String get rowFiscal;

  /// No description provided for @soon.
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get soon;

  /// No description provided for @savedMsg.
  ///
  /// In pt, this message translates to:
  /// **'Salvo'**
  String get savedMsg;

  /// No description provided for @printTestSent.
  ///
  /// In pt, this message translates to:
  /// **'Teste enviado à impressora ({cols} colunas)'**
  String printTestSent(String cols);

  /// No description provided for @modeBoth.
  ///
  /// In pt, this message translates to:
  /// **'Ambos'**
  String get modeBoth;

  /// No description provided for @modeCatalogSub.
  ///
  /// In pt, this message translates to:
  /// **'Carrinho e produtos'**
  String get modeCatalogSub;

  /// No description provided for @modePosSub.
  ///
  /// In pt, this message translates to:
  /// **'Só o valor, como a maquininha'**
  String get modePosSub;

  /// No description provided for @modeBothSub.
  ///
  /// In pt, this message translates to:
  /// **'Os dois, com a chave Catálogo | POS no topo'**
  String get modeBothSub;

  /// No description provided for @secBank.
  ///
  /// In pt, this message translates to:
  /// **'Banco'**
  String get secBank;

  /// No description provided for @secNetworksShort.
  ///
  /// In pt, this message translates to:
  /// **'Redes'**
  String get secNetworksShort;

  /// No description provided for @wizardStep.
  ///
  /// In pt, this message translates to:
  /// **'Configuração inicial {n}/{total}: {title}'**
  String wizardStep(String n, String total, String title);

  /// No description provided for @wizardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Configuração inicial'**
  String get wizardTitle;

  /// No description provided for @wizardPin.
  ///
  /// In pt, this message translates to:
  /// **'Digite o PIN para continuar'**
  String get wizardPin;

  /// No description provided for @wizardSaveContinue.
  ///
  /// In pt, this message translates to:
  /// **'Salvar e continuar'**
  String get wizardSaveContinue;

  /// No description provided for @wizardFinish.
  ///
  /// In pt, this message translates to:
  /// **'Concluir'**
  String get wizardFinish;

  /// No description provided for @rowPanel.
  ///
  /// In pt, this message translates to:
  /// **'Painel da loja'**
  String get rowPanel;

  /// No description provided for @rowPanelSub.
  ///
  /// In pt, this message translates to:
  /// **'Ligação deste aparelho ao painel'**
  String get rowPanelSub;

  /// No description provided for @panelNotLinked.
  ///
  /// In pt, this message translates to:
  /// **'Este aparelho ainda não está ligado ao painel.'**
  String get panelNotLinked;

  /// No description provided for @panelWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando a confirmação da dona no painel'**
  String get panelWaiting;

  /// No description provided for @panelWaitingHow.
  ///
  /// In pt, this message translates to:
  /// **'No painel, abra Aparelhos e digite este código:'**
  String get panelWaitingHow;

  /// No description provided for @panelCodeUntil.
  ///
  /// In pt, this message translates to:
  /// **'Vale até {time}.'**
  String panelCodeUntil(String time);

  /// No description provided for @panelBound.
  ///
  /// In pt, this message translates to:
  /// **'Ligado ao painel'**
  String get panelBound;

  /// No description provided for @panelRetired.
  ///
  /// In pt, this message translates to:
  /// **'Este aparelho foi desativado pelo painel.'**
  String get panelRetired;

  /// No description provided for @panelDraining.
  ///
  /// In pt, this message translates to:
  /// **'Este aparelho está sendo desativado pelo painel: termine o que está aberto'**
  String get panelDraining;

  /// No description provided for @panelLate.
  ///
  /// In pt, this message translates to:
  /// **'{n} registros ficaram sem enviar ao painel: guarde este aparelho e fale com o suporte IBIRAPAY'**
  String panelLate(int n);

  /// No description provided for @drainTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aparelho em desativação: nenhuma venda nova começa aqui'**
  String get drainTitle;

  /// No description provided for @drainOpen.
  ///
  /// In pt, this message translates to:
  /// **'Termine: {what}'**
  String drainOpen(String what);

  /// No description provided for @drainReady.
  ///
  /// In pt, this message translates to:
  /// **'Tudo certo, falta só o painel concluir.'**
  String get drainReady;

  /// No description provided for @drainSales.
  ///
  /// In pt, this message translates to:
  /// **'vendas abertas'**
  String get drainSales;

  /// No description provided for @drainPayments.
  ///
  /// In pt, this message translates to:
  /// **'pagamentos esperando'**
  String get drainPayments;

  /// No description provided for @drainExpired.
  ///
  /// In pt, this message translates to:
  /// **'pagamentos vencidos que ainda podem entrar'**
  String get drainExpired;

  /// No description provided for @drainRefunds.
  ///
  /// In pt, this message translates to:
  /// **'estornos a enviar'**
  String get drainRefunds;

  /// No description provided for @drainOffers.
  ///
  /// In pt, this message translates to:
  /// **'ofertas Solana a decidir'**
  String get drainOffers;

  /// No description provided for @drainShift.
  ///
  /// In pt, this message translates to:
  /// **'caixa aberto'**
  String get drainShift;

  /// No description provided for @drainMail.
  ///
  /// In pt, this message translates to:
  /// **'relatórios por enviar'**
  String get drainMail;

  /// No description provided for @rowActivate.
  ///
  /// In pt, this message translates to:
  /// **'Ativar este aparelho com código'**
  String get rowActivate;

  /// No description provided for @rowActivateSub.
  ///
  /// In pt, this message translates to:
  /// **'Código do painel da loja'**
  String get rowActivateSub;

  /// No description provided for @activateRelay.
  ///
  /// In pt, this message translates to:
  /// **'Endereço do relay'**
  String get activateRelay;

  /// No description provided for @activateCode.
  ///
  /// In pt, this message translates to:
  /// **'Código de ativação'**
  String get activateCode;

  /// No description provided for @activateScan.
  ///
  /// In pt, this message translates to:
  /// **'Ler QR do painel'**
  String get activateScan;

  /// No description provided for @activatePaste.
  ///
  /// In pt, this message translates to:
  /// **'Colar link do painel'**
  String get activatePaste;

  /// No description provided for @activatePasteBad.
  ///
  /// In pt, this message translates to:
  /// **'O que foi colado não é um link de ativação do painel.'**
  String get activatePasteBad;

  /// No description provided for @activateHost.
  ///
  /// In pt, this message translates to:
  /// **'Este aparelho vai se ligar a {host}'**
  String activateHost(String host);

  /// No description provided for @activateGo.
  ///
  /// In pt, this message translates to:
  /// **'Ativar'**
  String get activateGo;

  /// No description provided for @activateResuming.
  ///
  /// In pt, this message translates to:
  /// **'Concluindo a ativação que ficou pela metade…'**
  String get activateResuming;

  /// No description provided for @activateDone.
  ///
  /// In pt, this message translates to:
  /// **'Ativado: {terminal}, loja {shop}.'**
  String activateDone(String terminal, String shop);

  /// No description provided for @activateSyncOnly.
  ///
  /// In pt, this message translates to:
  /// **'Este aparelho já sincroniza com o painel. Receber pagamentos depende de configurar a loja no painel.'**
  String get activateSyncOnly;

  /// No description provided for @panelFingerprint.
  ///
  /// In pt, this message translates to:
  /// **'Impressão digital do aparelho'**
  String get panelFingerprint;

  /// No description provided for @panelFingerprintHint.
  ///
  /// In pt, this message translates to:
  /// **'O painel mostra a mesma sequência: confira antes de confirmar.'**
  String get panelFingerprintHint;

  /// No description provided for @panelDamaged.
  ///
  /// In pt, this message translates to:
  /// **'A identidade deste aparelho está danificada. Fale com o suporte IBIRAPAY.'**
  String get panelDamaged;

  /// No description provided for @qrScanTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ler QR'**
  String get qrScanTitle;

  /// No description provided for @qrNotRecognised.
  ///
  /// In pt, this message translates to:
  /// **'Este QR não é o esperado aqui. Aponte para o QR certo.'**
  String get qrNotRecognised;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Vamos configurar este caixa em poucos passos.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeStart.
  ///
  /// In pt, this message translates to:
  /// **'Começar'**
  String get welcomeStart;

  /// No description provided for @releaseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Liberar pagamentos'**
  String get releaseTitle;

  /// No description provided for @releaseExplain.
  ///
  /// In pt, this message translates to:
  /// **'Este aparelho sincroniza com o painel, mas ainda não recebe pagamentos (USDT/USDC). Gere um código aqui e o dono o digita no painel.'**
  String get releaseExplain;

  /// No description provided for @releaseGenerate.
  ///
  /// In pt, this message translates to:
  /// **'Gerar código'**
  String get releaseGenerate;

  /// No description provided for @releaseGenerateAgain.
  ///
  /// In pt, this message translates to:
  /// **'Gerar outro código'**
  String get releaseGenerateAgain;

  /// No description provided for @releaseHow.
  ///
  /// In pt, this message translates to:
  /// **'No painel da loja, abra Aparelhos, escolha este aparelho e digite este código:'**
  String get releaseHow;

  /// No description provided for @releaseDone.
  ///
  /// In pt, this message translates to:
  /// **'Pagamentos liberados: este aparelho já pode receber.'**
  String get releaseDone;

  /// No description provided for @secWallet.
  ///
  /// In pt, this message translates to:
  /// **'Carteira'**
  String get secWallet;

  /// No description provided for @walletIntro.
  ///
  /// In pt, this message translates to:
  /// **'Uma carteira de 12 palavras guarda o Bitcoin (Lightning, via Spark) e os USDT e USDC (Polygon e Solana). Um papel só para guardar.'**
  String get walletIntro;

  /// No description provided for @walletNew.
  ///
  /// In pt, this message translates to:
  /// **'Gerar 12 palavras novas'**
  String get walletNew;

  /// No description provided for @walletRestore.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar de arquivo'**
  String get walletRestore;

  /// No description provided for @walletTyped.
  ///
  /// In pt, this message translates to:
  /// **'ou digite as 12 palavras separadas por espaço'**
  String get walletTyped;

  /// No description provided for @walletOwn.
  ///
  /// In pt, this message translates to:
  /// **'Usar minhas próprias carteiras'**
  String get walletOwn;

  /// No description provided for @walletCreated.
  ///
  /// In pt, this message translates to:
  /// **'Carteira criada'**
  String get walletCreated;

  /// No description provided for @walletLightning.
  ///
  /// In pt, this message translates to:
  /// **'Lightning (Spark)'**
  String get walletLightning;

  /// No description provided for @walletReady.
  ///
  /// In pt, this message translates to:
  /// **'pronta'**
  String get walletReady;

  /// No description provided for @walletPolygon.
  ///
  /// In pt, this message translates to:
  /// **'USDT e USDC na Polygon'**
  String get walletPolygon;

  /// No description provided for @walletSolana.
  ///
  /// In pt, this message translates to:
  /// **'USDT e USDC na Solana'**
  String get walletSolana;

  /// No description provided for @walletLiquid.
  ///
  /// In pt, this message translates to:
  /// **'Liquid (recebimento DePix)'**
  String get walletLiquid;

  /// No description provided for @walletKept.
  ///
  /// In pt, this message translates to:
  /// **'Este aparelho guarda só a chave do Spark. As chaves de USDT e USDC não ficam aqui: o dinheiro delas vai direto para a sua carteira.'**
  String get walletKept;

  /// No description provided for @walletOther.
  ///
  /// In pt, this message translates to:
  /// **'Usar outra carteira'**
  String get walletOther;

  /// No description provided for @walletOwnNote.
  ///
  /// In pt, this message translates to:
  /// **'Você vai informar suas próprias carteiras nos próximos passos: a seed do Spark (ou outro Lightning) e os endereços de USDT e USDC.'**
  String get walletOwnNote;

  /// No description provided for @walletBackToWords.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para a carteira de 12 palavras'**
  String get walletBackToWords;

  /// No description provided for @walletNeed.
  ///
  /// In pt, this message translates to:
  /// **'Gere ou restaure a carteira de 12 palavras, ou escolha usar suas próprias carteiras.'**
  String get walletNeed;

  /// No description provided for @sparkUsesWallet.
  ///
  /// In pt, this message translates to:
  /// **'O Spark usa a carteira de 12 palavras do passo anterior.'**
  String get sparkUsesWallet;

  /// No description provided for @networksFromWallet.
  ///
  /// In pt, this message translates to:
  /// **'Endereços da sua carteira de 12 palavras. O USDT e o USDC recebidos caem direto neles.'**
  String get networksFromWallet;

  /// No description provided for @fromWalletTag.
  ///
  /// In pt, this message translates to:
  /// **'da carteira'**
  String get fromWalletTag;

  /// No description provided for @signupAsk.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não tem cadastro na ibirapay?'**
  String get signupAsk;

  /// No description provided for @signupLink.
  ///
  /// In pt, this message translates to:
  /// **'Acesse aqui'**
  String get signupLink;

  /// No description provided for @signupRest.
  ///
  /// In pt, this message translates to:
  /// **'e faça seu cadastro.'**
  String get signupRest;

  /// No description provided for @signupDialogHint.
  ///
  /// In pt, this message translates to:
  /// **'Aponte a câmera de um celular para o QR, ou digite o endereço em outro aparelho.'**
  String get signupDialogHint;

  /// No description provided for @privacyPolicy.
  ///
  /// In pt, this message translates to:
  /// **'Política de privacidade'**
  String get privacyPolicy;

  /// No description provided for @activateHowTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como ativar este aparelho'**
  String get activateHowTitle;

  /// No description provided for @activateHow1.
  ///
  /// In pt, this message translates to:
  /// **'Entre no painel da sua loja: {host}.'**
  String activateHow1(String host);

  /// No description provided for @activateHow2.
  ///
  /// In pt, this message translates to:
  /// **'Abra Aparelhos e escolha Adicionar aparelho.'**
  String get activateHow2;

  /// No description provided for @activateHow3Desktop.
  ///
  /// In pt, this message translates to:
  /// **'O painel mostra o código de ativação. Digite o código abaixo.'**
  String get activateHow3Desktop;

  /// No description provided for @activateHow3Phone.
  ///
  /// In pt, this message translates to:
  /// **'O painel mostra o código de ativação. Toque em Ler QR do painel ou digite o código abaixo.'**
  String get activateHow3Phone;

  /// No description provided for @activateHow4.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Ativar. Se o código não funcionar, gere outro no painel.'**
  String get activateHow4;

  /// No description provided for @recvBannerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Troca de conta pedida pelo painel'**
  String get recvBannerTitle;

  /// No description provided for @recvBannerBody.
  ///
  /// In pt, this message translates to:
  /// **'{who} pediu para trocar onde o dinheiro cai (carteira na rede ou Lightning). Confira o destino e confirme com o PIN.'**
  String recvBannerBody(String who);

  /// No description provided for @recvBannerWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Confirmado. O dinheiro só muda de conta quando o painel concluir a troca.'**
  String get recvBannerWaiting;

  /// No description provided for @recvReview.
  ///
  /// In pt, this message translates to:
  /// **'Revisar'**
  String get recvReview;

  /// No description provided for @recvDialogTitle.
  ///
  /// In pt, this message translates to:
  /// **'Trocar a carteira de recebimento'**
  String get recvDialogTitle;

  /// No description provided for @recvNewAddress.
  ///
  /// In pt, this message translates to:
  /// **'Novo endereço (confira com o painel, caractere por caractere)'**
  String get recvNewAddress;

  /// No description provided for @recvPolygon.
  ///
  /// In pt, this message translates to:
  /// **'Polygon (USDT/USDC)'**
  String get recvPolygon;

  /// No description provided for @recvSolana.
  ///
  /// In pt, this message translates to:
  /// **'Solana (USDT/USDC)'**
  String get recvSolana;

  /// No description provided for @recvPin.
  ///
  /// In pt, this message translates to:
  /// **'PIN do dono'**
  String get recvPin;

  /// No description provided for @recvConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get recvConfirm;

  /// No description provided for @recvDecline.
  ///
  /// In pt, this message translates to:
  /// **'Recusar'**
  String get recvDecline;

  /// No description provided for @recvLater.
  ///
  /// In pt, this message translates to:
  /// **'Depois'**
  String get recvLater;

  /// No description provided for @lnFenced.
  ///
  /// In pt, this message translates to:
  /// **'Há uma troca do backend Lightning esperando o painel. Confirme ou recuse a troca antes de cobrar por Lightning.'**
  String get lnFenced;

  /// No description provided for @recvLightning.
  ///
  /// In pt, this message translates to:
  /// **'Lightning'**
  String get recvLightning;

  /// No description provided for @recvLndHost.
  ///
  /// In pt, this message translates to:
  /// **'LND remoto em {host}'**
  String recvLndHost(String host);

  /// No description provided for @recvCertFp.
  ///
  /// In pt, this message translates to:
  /// **'Impressão do certificado: {fp}'**
  String recvCertFp(String fp);

  /// No description provided for @recvLndhubHost.
  ///
  /// In pt, this message translates to:
  /// **'Carteira LndHub em {host}'**
  String recvLndhubHost(String host);

  /// No description provided for @recvSparkNote.
  ///
  /// In pt, this message translates to:
  /// **'Cada aparelho usa a própria carteira Spark; o seed nunca viaja.'**
  String get recvSparkNote;

  /// No description provided for @recvLnPermissions.
  ///
  /// In pt, this message translates to:
  /// **'A nova chave pode criar e consultar faturas, não pode pagar.'**
  String get recvLnPermissions;

  /// No description provided for @panelKeyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Chave do painel'**
  String get panelKeyTitle;

  /// No description provided for @panelKeyNone.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma chave do painel guardada: este aparelho recusa trocas de conta pedidas pelo painel. Cole a chave que o painel mostra em Recebimento.'**
  String get panelKeyNone;

  /// No description provided for @panelKeyPaste.
  ///
  /// In pt, this message translates to:
  /// **'Colar a chave do painel'**
  String get panelKeyPaste;

  /// No description provided for @panelKeyHint.
  ///
  /// In pt, this message translates to:
  /// **'ibirapay-panel-key-v1:…'**
  String get panelKeyHint;

  /// No description provided for @panelKeyScan.
  ///
  /// In pt, this message translates to:
  /// **'Ler o QR do painel'**
  String get panelKeyScan;

  /// No description provided for @panelFingerprintQrHint.
  ///
  /// In pt, this message translates to:
  /// **'Abra o painel em Recebimento, toque em \"Ler QR do aparelho\" e aponte a câmera para este código.'**
  String get panelFingerprintQrHint;

  /// No description provided for @panelKeyPinned.
  ///
  /// In pt, this message translates to:
  /// **'Chave guardada: {fingerprint}. Confira com o que o painel mostra.'**
  String panelKeyPinned(String fingerprint);

  /// No description provided for @panelKeySave.
  ///
  /// In pt, this message translates to:
  /// **'Guardar'**
  String get panelKeySave;

  /// No description provided for @updateAvailable.
  ///
  /// In pt, this message translates to:
  /// **'Nova versão {version} disponível'**
  String updateAvailable(String version);

  /// No description provided for @updateConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'A atualização acontece quando não houver pagamento em andamento: nenhuma venda é perdida.'**
  String get updateConfirmBody;

  /// No description provided for @updateAction.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar'**
  String get updateAction;

  /// No description provided for @updateWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Esperando um momento sem pagamentos…'**
  String get updateWaiting;

  /// No description provided for @updateDownloading.
  ///
  /// In pt, this message translates to:
  /// **'Baixando a atualização…'**
  String get updateDownloading;

  /// No description provided for @updateInstalling.
  ///
  /// In pt, this message translates to:
  /// **'Instalando a atualização. O caixa reabre sozinho.'**
  String get updateInstalling;

  /// No description provided for @updateFailed.
  ///
  /// In pt, this message translates to:
  /// **'A atualização não concluiu: {why}'**
  String updateFailed(String why);

  /// No description provided for @updateMissingFiles.
  ///
  /// In pt, this message translates to:
  /// **'o site não publicou os arquivos desta versão'**
  String get updateMissingFiles;

  /// No description provided for @updateDownloadFailed.
  ///
  /// In pt, this message translates to:
  /// **'o download falhou ou não conferiu'**
  String get updateDownloadFailed;

  /// No description provided for @updateSignatureFailed.
  ///
  /// In pt, this message translates to:
  /// **'a assinatura da release não confere'**
  String get updateSignatureFailed;

  /// No description provided for @updateAptHint.
  ///
  /// In pt, this message translates to:
  /// **'Versão {version} disponível. Esta instalação é do apt: rode sudo apt update && sudo apt install ibirapay-pdv'**
  String updateAptHint(String version);

  /// No description provided for @depixPayerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Dados do pagador (o DePix exige)'**
  String get depixPayerTitle;

  /// No description provided for @depixPayerName.
  ///
  /// In pt, this message translates to:
  /// **'Nome completo do pagador'**
  String get depixPayerName;

  /// No description provided for @depixPayerTax.
  ///
  /// In pt, this message translates to:
  /// **'CPF ou CNPJ (só números)'**
  String get depixPayerTax;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
