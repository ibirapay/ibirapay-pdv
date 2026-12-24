// This is a generated file - do not edit.
//
// Generated from pdv.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:grpc/service_api.dart' as $grpc;
import 'package:protobuf/protobuf.dart' as $pb;

import 'pdv.pb.dart' as $0;

export 'pdv.pb.dart';

@$pb.GrpcServiceName('ibirapay.pdv.v1.PdvRelay')
class PdvRelayClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  PdvRelayClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.CreateChargeResponse> createCharge(
    $0.CreateChargeRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$createCharge, request, options: options);
  }

  $grpc.ResponseStream<$0.ChargeEvent> watch(
    $0.WatchRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(_$watch, $async.Stream.fromIterable([request]),
        options: options);
  }

  /// Solana: the till reports every payment it credited (wallet or exchange). The relay checks the signature on
  /// chain itself and records what the shop owes when the IBIRAPAY fee was not in it (billed with the plan).
  $grpc.ResponseFuture<$0.ReportSolanaPaymentResponse> reportSolanaPayment(
    $0.ReportSolanaPaymentRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$reportSolanaPayment, request, options: options);
  }

  /// Solana "Pagando de uma corretora?": an exchange sends a plain transfer (no reference), so at most ONE charge per
  /// (shop address, mint) may accept those at a time, across every till. The till takes the lease before it shows
  /// the shop address; an exchange-path report is accepted only for the lease holder and a transfer mined while it
  /// held the lease. A lease ends on EndSolanaExchange, when its charge is fully paid, or at the charge's expiry.
  $grpc.ResponseFuture<$0.SolanaExchangeResponse> startSolanaExchange(
    $0.SolanaExchangeRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$startSolanaExchange, request, options: options);
  }

  $grpc.ResponseFuture<$0.SolanaExchangeResponse> endSolanaExchange(
    $0.SolanaExchangeRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$endSolanaExchange, request, options: options);
  }

  /// The shift-closing report (or an extrato) by e-mail. The till never holds the mail key and never chooses the
  /// recipients: they are bound to its API key by ops. Fixed plain-text template, size caps, a daily cap per key.
  /// Idempotent by outbox_id: asking again after a lost reply never mails twice.
  $grpc.ResponseFuture<$0.SendReportResponse> sendReport(
    $0.SendReportRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$sendReport, request, options: options);
  }

  /// The dashboard's data path. The till pushes what changed in its own database since the last push (an empty batch
  /// is its heartbeat) and pulls the settings the dashboard asked it to apply. Both are scoped to the calling key.
  $grpc.ResponseFuture<$0.PushEventsResponse> pushEvents(
    $0.PushEventsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$pushEvents, request, options: options);
  }

  $grpc.ResponseFuture<$0.PullConfigResponse> pullConfig(
    $0.PullConfigRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$pullConfig, request, options: options);
  }

  /// Device identity. A till binds an Ed25519 signing key and an X25519 sealing key to its install_id: RegisterDevice makes it a
  /// CANDIDATE (proof of possession; nothing else changes), the owner types the pairing code shown on the till into the panel
  /// and only then the installation is bound. PushEvents/PullConfig of a bound installation must carry
  /// `x-pdv-device: v2.<install_id>.<unix seconds>.<base64url signature>` (see identity.rs for the signed bytes).
  $grpc.ResponseFuture<$0.RegisterDeviceResponse> registerDevice(
    $0.RegisterDeviceRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$registerDevice, request, options: options);
  }

  $grpc.ResponseFuture<$0.RefreshPairingResponse> refreshPairing(
    $0.RefreshPairingRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$refreshPairing, request, options: options);
  }

  $grpc.ResponseFuture<$0.AckCommandResponse> ackCommand(
    $0.AckCommandRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$ackCommand, request, options: options);
  }

  /// The till of an ACTIVATED installation (a `sync` key) asks to be allowed to take payments: it sends the hash of an 8-character code
  /// it shows on its own screen, signed by its device key. The owner types that code in the panel (with 2FA) and only then does the
  /// relay upgrade this same key to `full`. Any-scope key.
  $grpc.ResponseFuture<$0.RequestPaymentReleaseResponse> requestPaymentRelease(
    $0.RequestPaymentReleaseRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$requestPaymentRelease, request, options: options);
  }

  /// DePix (Pix ➜ DePix through Eulen): the till shows a normal Pix QR and the money lands as DePix on the
  /// shop's OWN Liquid address. The Eulen partner credential is held here, never in the till; the relay only
  /// creates deposits and reads their status, it never touches money. Eulen has NO idempotency (the docs are
  /// explicit: a retry repeats the operation), so the relay maps the till's idem_key to Eulen's qr id: asking
  /// again after a lost reply never shows the customer a second QR. Full keys only, like CreateCharge.
  $grpc.ResponseFuture<$0.CreateDepixDepositResponse> createDepixDeposit(
    $0.CreateDepixDepositRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$createDepixDeposit, request, options: options);
  }

  /// Every real answer read here is ALSO recorded for GetDepixPaidStates: a till asking about its own sale
  /// keeps the relay's picture of that deposit current for free.
  $grpc.ResponseFuture<$0.GetDepixDepositStatusResponse> getDepixDepositStatus(
    $0.GetDepixDepositStatusRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getDepixDepositStatus, request, options: options);
  }

  /// The shop's OPEN DePix REVERSALS: deposits the relay SAW PAID (Bacen: a Pix can be reverted for ~80
  /// days after it landed, the MED) whose reversal was never closed by a later PAID word — money the till
  /// already credited and must show as taken back. Transient answers (under_review, delayed, error)
  /// change nothing here: only a paid word closes a reversal (fail-closed). The relay keeps watching paid deposits on a sweep precisely
  /// because the till stopped polling the sale days ago. ABSENCE from this list is the other word: a
  /// deposit that left it had its reversal replaced by a non-reversal (a denied MED — un-mark it) or was
  /// never reversed. The list is the ledger, not a windowed view: a reversal stays listed until Eulen
  /// says otherwise, however long after the sale the till learns it. Every response carries a strict
  /// snapshot revision (GetDepixPaidStatesResponse): a till MUST ignore any snapshot whose revision
  /// is not greater than the newest it has already applied — absence is a word, so an old list
  /// arriving late would unsay it.
  $grpc.ResponseFuture<$0.GetDepixPaidStatesResponse> getDepixPaidStates(
    $0.GetDepixPaidStatesRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getDepixPaidStates, request, options: options);
  }

  /// NO API key: the activation code the owner got from the panel is the credential. A new device proves it holds its Ed25519 key,
  /// is bound to a terminal of the shop and receives its relay API key sealed to its X25519 key. Every refusal about the code (wrong,
  /// expired, used, canceled) is the same NOT_FOUND; failed attempts are throttled per client address, subnet and in total.
  $grpc.ResponseFuture<$0.EnrollResponse> enroll(
    $0.EnrollRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$enroll, request, options: options);
  }

  // method descriptors

  static final _$createCharge =
      $grpc.ClientMethod<$0.CreateChargeRequest, $0.CreateChargeResponse>(
          '/ibirapay.pdv.v1.PdvRelay/CreateCharge',
          ($0.CreateChargeRequest value) => value.writeToBuffer(),
          $0.CreateChargeResponse.fromBuffer);
  static final _$watch = $grpc.ClientMethod<$0.WatchRequest, $0.ChargeEvent>(
      '/ibirapay.pdv.v1.PdvRelay/Watch',
      ($0.WatchRequest value) => value.writeToBuffer(),
      $0.ChargeEvent.fromBuffer);
  static final _$reportSolanaPayment = $grpc.ClientMethod<
          $0.ReportSolanaPaymentRequest, $0.ReportSolanaPaymentResponse>(
      '/ibirapay.pdv.v1.PdvRelay/ReportSolanaPayment',
      ($0.ReportSolanaPaymentRequest value) => value.writeToBuffer(),
      $0.ReportSolanaPaymentResponse.fromBuffer);
  static final _$startSolanaExchange =
      $grpc.ClientMethod<$0.SolanaExchangeRequest, $0.SolanaExchangeResponse>(
          '/ibirapay.pdv.v1.PdvRelay/StartSolanaExchange',
          ($0.SolanaExchangeRequest value) => value.writeToBuffer(),
          $0.SolanaExchangeResponse.fromBuffer);
  static final _$endSolanaExchange =
      $grpc.ClientMethod<$0.SolanaExchangeRequest, $0.SolanaExchangeResponse>(
          '/ibirapay.pdv.v1.PdvRelay/EndSolanaExchange',
          ($0.SolanaExchangeRequest value) => value.writeToBuffer(),
          $0.SolanaExchangeResponse.fromBuffer);
  static final _$sendReport =
      $grpc.ClientMethod<$0.SendReportRequest, $0.SendReportResponse>(
          '/ibirapay.pdv.v1.PdvRelay/SendReport',
          ($0.SendReportRequest value) => value.writeToBuffer(),
          $0.SendReportResponse.fromBuffer);
  static final _$pushEvents =
      $grpc.ClientMethod<$0.PushEventsRequest, $0.PushEventsResponse>(
          '/ibirapay.pdv.v1.PdvRelay/PushEvents',
          ($0.PushEventsRequest value) => value.writeToBuffer(),
          $0.PushEventsResponse.fromBuffer);
  static final _$pullConfig =
      $grpc.ClientMethod<$0.PullConfigRequest, $0.PullConfigResponse>(
          '/ibirapay.pdv.v1.PdvRelay/PullConfig',
          ($0.PullConfigRequest value) => value.writeToBuffer(),
          $0.PullConfigResponse.fromBuffer);
  static final _$registerDevice =
      $grpc.ClientMethod<$0.RegisterDeviceRequest, $0.RegisterDeviceResponse>(
          '/ibirapay.pdv.v1.PdvRelay/RegisterDevice',
          ($0.RegisterDeviceRequest value) => value.writeToBuffer(),
          $0.RegisterDeviceResponse.fromBuffer);
  static final _$refreshPairing =
      $grpc.ClientMethod<$0.RefreshPairingRequest, $0.RefreshPairingResponse>(
          '/ibirapay.pdv.v1.PdvRelay/RefreshPairing',
          ($0.RefreshPairingRequest value) => value.writeToBuffer(),
          $0.RefreshPairingResponse.fromBuffer);
  static final _$ackCommand =
      $grpc.ClientMethod<$0.AckCommandRequest, $0.AckCommandResponse>(
          '/ibirapay.pdv.v1.PdvRelay/AckCommand',
          ($0.AckCommandRequest value) => value.writeToBuffer(),
          $0.AckCommandResponse.fromBuffer);
  static final _$requestPaymentRelease = $grpc.ClientMethod<
          $0.RequestPaymentReleaseRequest, $0.RequestPaymentReleaseResponse>(
      '/ibirapay.pdv.v1.PdvRelay/RequestPaymentRelease',
      ($0.RequestPaymentReleaseRequest value) => value.writeToBuffer(),
      $0.RequestPaymentReleaseResponse.fromBuffer);
  static final _$createDepixDeposit = $grpc.ClientMethod<
          $0.CreateDepixDepositRequest, $0.CreateDepixDepositResponse>(
      '/ibirapay.pdv.v1.PdvRelay/CreateDepixDeposit',
      ($0.CreateDepixDepositRequest value) => value.writeToBuffer(),
      $0.CreateDepixDepositResponse.fromBuffer);
  static final _$getDepixDepositStatus = $grpc.ClientMethod<
          $0.GetDepixDepositStatusRequest, $0.GetDepixDepositStatusResponse>(
      '/ibirapay.pdv.v1.PdvRelay/GetDepixDepositStatus',
      ($0.GetDepixDepositStatusRequest value) => value.writeToBuffer(),
      $0.GetDepixDepositStatusResponse.fromBuffer);
  static final _$getDepixPaidStates = $grpc.ClientMethod<
          $0.GetDepixPaidStatesRequest, $0.GetDepixPaidStatesResponse>(
      '/ibirapay.pdv.v1.PdvRelay/GetDepixPaidStates',
      ($0.GetDepixPaidStatesRequest value) => value.writeToBuffer(),
      $0.GetDepixPaidStatesResponse.fromBuffer);
  static final _$enroll =
      $grpc.ClientMethod<$0.EnrollRequest, $0.EnrollResponse>(
          '/ibirapay.pdv.v1.PdvRelay/Enroll',
          ($0.EnrollRequest value) => value.writeToBuffer(),
          $0.EnrollResponse.fromBuffer);
}

@$pb.GrpcServiceName('ibirapay.pdv.v1.PdvRelay')
abstract class PdvRelayServiceBase extends $grpc.Service {
  $core.String get $name => 'ibirapay.pdv.v1.PdvRelay';

  PdvRelayServiceBase() {
    $addMethod(
        $grpc.ServiceMethod<$0.CreateChargeRequest, $0.CreateChargeResponse>(
            'CreateCharge',
            createCharge_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.CreateChargeRequest.fromBuffer(value),
            ($0.CreateChargeResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.WatchRequest, $0.ChargeEvent>(
        'Watch',
        watch_Pre,
        false,
        true,
        ($core.List<$core.int> value) => $0.WatchRequest.fromBuffer(value),
        ($0.ChargeEvent value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ReportSolanaPaymentRequest,
            $0.ReportSolanaPaymentResponse>(
        'ReportSolanaPayment',
        reportSolanaPayment_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ReportSolanaPaymentRequest.fromBuffer(value),
        ($0.ReportSolanaPaymentResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SolanaExchangeRequest,
            $0.SolanaExchangeResponse>(
        'StartSolanaExchange',
        startSolanaExchange_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.SolanaExchangeRequest.fromBuffer(value),
        ($0.SolanaExchangeResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SolanaExchangeRequest,
            $0.SolanaExchangeResponse>(
        'EndSolanaExchange',
        endSolanaExchange_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.SolanaExchangeRequest.fromBuffer(value),
        ($0.SolanaExchangeResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SendReportRequest, $0.SendReportResponse>(
        'SendReport',
        sendReport_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.SendReportRequest.fromBuffer(value),
        ($0.SendReportResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.PushEventsRequest, $0.PushEventsResponse>(
        'PushEvents',
        pushEvents_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.PushEventsRequest.fromBuffer(value),
        ($0.PushEventsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.PullConfigRequest, $0.PullConfigResponse>(
        'PullConfig',
        pullConfig_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.PullConfigRequest.fromBuffer(value),
        ($0.PullConfigResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.RegisterDeviceRequest,
            $0.RegisterDeviceResponse>(
        'RegisterDevice',
        registerDevice_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.RegisterDeviceRequest.fromBuffer(value),
        ($0.RegisterDeviceResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.RefreshPairingRequest,
            $0.RefreshPairingResponse>(
        'RefreshPairing',
        refreshPairing_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.RefreshPairingRequest.fromBuffer(value),
        ($0.RefreshPairingResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.AckCommandRequest, $0.AckCommandResponse>(
        'AckCommand',
        ackCommand_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.AckCommandRequest.fromBuffer(value),
        ($0.AckCommandResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.RequestPaymentReleaseRequest,
            $0.RequestPaymentReleaseResponse>(
        'RequestPaymentRelease',
        requestPaymentRelease_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.RequestPaymentReleaseRequest.fromBuffer(value),
        ($0.RequestPaymentReleaseResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.CreateDepixDepositRequest,
            $0.CreateDepixDepositResponse>(
        'CreateDepixDeposit',
        createDepixDeposit_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.CreateDepixDepositRequest.fromBuffer(value),
        ($0.CreateDepixDepositResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetDepixDepositStatusRequest,
            $0.GetDepixDepositStatusResponse>(
        'GetDepixDepositStatus',
        getDepixDepositStatus_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetDepixDepositStatusRequest.fromBuffer(value),
        ($0.GetDepixDepositStatusResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetDepixPaidStatesRequest,
            $0.GetDepixPaidStatesResponse>(
        'GetDepixPaidStates',
        getDepixPaidStates_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetDepixPaidStatesRequest.fromBuffer(value),
        ($0.GetDepixPaidStatesResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.EnrollRequest, $0.EnrollResponse>(
        'Enroll',
        enroll_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.EnrollRequest.fromBuffer(value),
        ($0.EnrollResponse value) => value.writeToBuffer()));
  }

  $async.Future<$0.CreateChargeResponse> createCharge_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.CreateChargeRequest> $request) async {
    return createCharge($call, await $request);
  }

  $async.Future<$0.CreateChargeResponse> createCharge(
      $grpc.ServiceCall call, $0.CreateChargeRequest request);

  $async.Stream<$0.ChargeEvent> watch_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.WatchRequest> $request) async* {
    yield* watch($call, await $request);
  }

  $async.Stream<$0.ChargeEvent> watch(
      $grpc.ServiceCall call, $0.WatchRequest request);

  $async.Future<$0.ReportSolanaPaymentResponse> reportSolanaPayment_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ReportSolanaPaymentRequest> $request) async {
    return reportSolanaPayment($call, await $request);
  }

  $async.Future<$0.ReportSolanaPaymentResponse> reportSolanaPayment(
      $grpc.ServiceCall call, $0.ReportSolanaPaymentRequest request);

  $async.Future<$0.SolanaExchangeResponse> startSolanaExchange_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.SolanaExchangeRequest> $request) async {
    return startSolanaExchange($call, await $request);
  }

  $async.Future<$0.SolanaExchangeResponse> startSolanaExchange(
      $grpc.ServiceCall call, $0.SolanaExchangeRequest request);

  $async.Future<$0.SolanaExchangeResponse> endSolanaExchange_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.SolanaExchangeRequest> $request) async {
    return endSolanaExchange($call, await $request);
  }

  $async.Future<$0.SolanaExchangeResponse> endSolanaExchange(
      $grpc.ServiceCall call, $0.SolanaExchangeRequest request);

  $async.Future<$0.SendReportResponse> sendReport_Pre($grpc.ServiceCall $call,
      $async.Future<$0.SendReportRequest> $request) async {
    return sendReport($call, await $request);
  }

  $async.Future<$0.SendReportResponse> sendReport(
      $grpc.ServiceCall call, $0.SendReportRequest request);

  $async.Future<$0.PushEventsResponse> pushEvents_Pre($grpc.ServiceCall $call,
      $async.Future<$0.PushEventsRequest> $request) async {
    return pushEvents($call, await $request);
  }

  $async.Future<$0.PushEventsResponse> pushEvents(
      $grpc.ServiceCall call, $0.PushEventsRequest request);

  $async.Future<$0.PullConfigResponse> pullConfig_Pre($grpc.ServiceCall $call,
      $async.Future<$0.PullConfigRequest> $request) async {
    return pullConfig($call, await $request);
  }

  $async.Future<$0.PullConfigResponse> pullConfig(
      $grpc.ServiceCall call, $0.PullConfigRequest request);

  $async.Future<$0.RegisterDeviceResponse> registerDevice_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.RegisterDeviceRequest> $request) async {
    return registerDevice($call, await $request);
  }

  $async.Future<$0.RegisterDeviceResponse> registerDevice(
      $grpc.ServiceCall call, $0.RegisterDeviceRequest request);

  $async.Future<$0.RefreshPairingResponse> refreshPairing_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.RefreshPairingRequest> $request) async {
    return refreshPairing($call, await $request);
  }

  $async.Future<$0.RefreshPairingResponse> refreshPairing(
      $grpc.ServiceCall call, $0.RefreshPairingRequest request);

  $async.Future<$0.AckCommandResponse> ackCommand_Pre($grpc.ServiceCall $call,
      $async.Future<$0.AckCommandRequest> $request) async {
    return ackCommand($call, await $request);
  }

  $async.Future<$0.AckCommandResponse> ackCommand(
      $grpc.ServiceCall call, $0.AckCommandRequest request);

  $async.Future<$0.RequestPaymentReleaseResponse> requestPaymentRelease_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.RequestPaymentReleaseRequest> $request) async {
    return requestPaymentRelease($call, await $request);
  }

  $async.Future<$0.RequestPaymentReleaseResponse> requestPaymentRelease(
      $grpc.ServiceCall call, $0.RequestPaymentReleaseRequest request);

  $async.Future<$0.CreateDepixDepositResponse> createDepixDeposit_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.CreateDepixDepositRequest> $request) async {
    return createDepixDeposit($call, await $request);
  }

  $async.Future<$0.CreateDepixDepositResponse> createDepixDeposit(
      $grpc.ServiceCall call, $0.CreateDepixDepositRequest request);

  $async.Future<$0.GetDepixDepositStatusResponse> getDepixDepositStatus_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetDepixDepositStatusRequest> $request) async {
    return getDepixDepositStatus($call, await $request);
  }

  $async.Future<$0.GetDepixDepositStatusResponse> getDepixDepositStatus(
      $grpc.ServiceCall call, $0.GetDepixDepositStatusRequest request);

  $async.Future<$0.GetDepixPaidStatesResponse> getDepixPaidStates_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetDepixPaidStatesRequest> $request) async {
    return getDepixPaidStates($call, await $request);
  }

  $async.Future<$0.GetDepixPaidStatesResponse> getDepixPaidStates(
      $grpc.ServiceCall call, $0.GetDepixPaidStatesRequest request);

  $async.Future<$0.EnrollResponse> enroll_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.EnrollRequest> $request) async {
    return enroll($call, await $request);
  }

  $async.Future<$0.EnrollResponse> enroll(
      $grpc.ServiceCall call, $0.EnrollRequest request);
}
