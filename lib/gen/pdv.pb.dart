// This is a generated file - do not edit.
//
// Generated from pdv.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class CreateChargeRequest extends $pb.GeneratedMessage {
  factory CreateChargeRequest({
    $core.String? requestId,
    $core.String? tokenSymbol,
    $core.String? shopAddress,
    $core.String? units,
    $core.String? chargeId,
    $core.String? network,
    $core.String? reference,
  }) {
    final result = CreateChargeRequest._();
    if (requestId != null) result.requestId = requestId;
    if (tokenSymbol != null) result.tokenSymbol = tokenSymbol;
    if (shopAddress != null) result.shopAddress = shopAddress;
    if (units != null) result.units = units;
    if (chargeId != null) result.chargeId = chargeId;
    if (network != null) result.network = network;
    if (reference != null) result.reference = reference;
    return result;
  }

  CreateChargeRequest._();

  factory CreateChargeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateChargeRequest()..mergeFromBuffer(data, registry);
  factory CreateChargeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateChargeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateChargeRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: CreateChargeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'requestId')
    ..aOS(2, _omitFieldNames ? '' : 'tokenSymbol')
    ..aOS(3, _omitFieldNames ? '' : 'shopAddress')
    ..aOS(4, _omitFieldNames ? '' : 'units')
    ..aOS(5, _omitFieldNames ? '' : 'chargeId')
    ..aOS(6, _omitFieldNames ? '' : 'network')
    ..aOS(7, _omitFieldNames ? '' : 'reference')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateChargeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateChargeRequest copyWith(void Function(CreateChargeRequest) updates) =>
      super.copyWith((message) => updates(message as CreateChargeRequest))
          as CreateChargeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CreateChargeRequest() / CreateChargeRequest.new instead')
  static CreateChargeRequest create() => CreateChargeRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateChargeRequest._();
  @$core.override
  CreateChargeRequest createEmptyInstance() => CreateChargeRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateChargeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateChargeRequest>(
          CreateChargeRequest.$_createMessage);
  static CreateChargeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get requestId => $_getSZ(0);
  @$pb.TagNumber(1)
  set requestId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRequestId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRequestId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get tokenSymbol => $_getSZ(1);
  @$pb.TagNumber(2)
  set tokenSymbol($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTokenSymbol() => $_has(1);
  @$pb.TagNumber(2)
  void clearTokenSymbol() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get shopAddress => $_getSZ(2);
  @$pb.TagNumber(3)
  set shopAddress($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasShopAddress() => $_has(2);
  @$pb.TagNumber(3)
  void clearShopAddress() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get units => $_getSZ(3);
  @$pb.TagNumber(4)
  set units($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUnits() => $_has(3);
  @$pb.TagNumber(4)
  void clearUnits() => $_clearField(4);

  /// Optional: the charge id chosen by the till (a random UUID). The relay uses exactly it, or refuses: a relay
  /// can then neither reuse a paid charge nor hand one charge (one pay address) to two tills. Empty = the relay
  /// generates one.
  @$pb.TagNumber(5)
  $core.String get chargeId => $_getSZ(4);
  @$pb.TagNumber(5)
  set chargeId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasChargeId() => $_has(4);
  @$pb.TagNumber(5)
  void clearChargeId() => $_clearField(5);

  /// "" or "polygon" = the CREATE2 forwarder charge above. "solana" = a Solana Pay charge: shop_address is the shop's
  /// base58 wallet, token_symbol USDC|USDT, and reference is required.
  @$pb.TagNumber(6)
  $core.String get network => $_getSZ(5);
  @$pb.TagNumber(6)
  set network($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasNetwork() => $_has(5);
  @$pb.TagNumber(6)
  void clearNetwork() => $_clearField(6);

  /// Solana only: a random base58 32-byte key chosen by the till. The relay puts it (readonly, non-signer) in the
  /// shop transfer of the transaction it builds, and the till finds the payment by it on its own nodes.
  @$pb.TagNumber(7)
  $core.String get reference => $_getSZ(6);
  @$pb.TagNumber(7)
  set reference($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasReference() => $_has(6);
  @$pb.TagNumber(7)
  void clearReference() => $_clearField(7);
}

class CreateChargeResponse extends $pb.GeneratedMessage {
  factory CreateChargeResponse({
    $core.String? chargeId,
    $fixnum.Int64? chainId,
    $core.String? tokenContract,
    $core.String? payAddress,
    $core.String? units,
    $core.String? feeUnits,
    $core.String? totalUnits,
    $core.String? expiresAt,
    $core.String? bitgoFactory,
    $core.String? implementation,
    $core.String? splitter,
    $core.String? network,
    $core.String? payUrl,
  }) {
    final result = CreateChargeResponse._();
    if (chargeId != null) result.chargeId = chargeId;
    if (chainId != null) result.chainId = chainId;
    if (tokenContract != null) result.tokenContract = tokenContract;
    if (payAddress != null) result.payAddress = payAddress;
    if (units != null) result.units = units;
    if (feeUnits != null) result.feeUnits = feeUnits;
    if (totalUnits != null) result.totalUnits = totalUnits;
    if (expiresAt != null) result.expiresAt = expiresAt;
    if (bitgoFactory != null) result.bitgoFactory = bitgoFactory;
    if (implementation != null) result.implementation = implementation;
    if (splitter != null) result.splitter = splitter;
    if (network != null) result.network = network;
    if (payUrl != null) result.payUrl = payUrl;
    return result;
  }

  CreateChargeResponse._();

  factory CreateChargeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateChargeResponse()..mergeFromBuffer(data, registry);
  factory CreateChargeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateChargeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateChargeResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: CreateChargeResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'chargeId')
    ..a<$fixnum.Int64>(2, _omitFieldNames ? '' : 'chainId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aOS(3, _omitFieldNames ? '' : 'tokenContract')
    ..aOS(4, _omitFieldNames ? '' : 'payAddress')
    ..aOS(5, _omitFieldNames ? '' : 'units')
    ..aOS(6, _omitFieldNames ? '' : 'feeUnits')
    ..aOS(7, _omitFieldNames ? '' : 'totalUnits')
    ..aOS(8, _omitFieldNames ? '' : 'expiresAt')
    ..aOS(9, _omitFieldNames ? '' : 'bitgoFactory')
    ..aOS(10, _omitFieldNames ? '' : 'implementation')
    ..aOS(11, _omitFieldNames ? '' : 'splitter')
    ..aOS(12, _omitFieldNames ? '' : 'network')
    ..aOS(13, _omitFieldNames ? '' : 'payUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateChargeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateChargeResponse copyWith(void Function(CreateChargeResponse) updates) =>
      super.copyWith((message) => updates(message as CreateChargeResponse))
          as CreateChargeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateChargeResponse() / CreateChargeResponse.new instead')
  static CreateChargeResponse create() => CreateChargeResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreateChargeResponse._();
  @$core.override
  CreateChargeResponse createEmptyInstance() => CreateChargeResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateChargeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateChargeResponse>(
          CreateChargeResponse.$_createMessage);
  static CreateChargeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get chargeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set chargeId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasChargeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearChargeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get chainId => $_getI64(1);
  @$pb.TagNumber(2)
  set chainId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasChainId() => $_has(1);
  @$pb.TagNumber(2)
  void clearChainId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get tokenContract => $_getSZ(2);
  @$pb.TagNumber(3)
  set tokenContract($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTokenContract() => $_has(2);
  @$pb.TagNumber(3)
  void clearTokenContract() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get payAddress => $_getSZ(3);
  @$pb.TagNumber(4)
  set payAddress($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPayAddress() => $_has(3);
  @$pb.TagNumber(4)
  void clearPayAddress() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get units => $_getSZ(4);
  @$pb.TagNumber(5)
  set units($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUnits() => $_has(4);
  @$pb.TagNumber(5)
  void clearUnits() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get feeUnits => $_getSZ(5);
  @$pb.TagNumber(6)
  set feeUnits($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasFeeUnits() => $_has(5);
  @$pb.TagNumber(6)
  void clearFeeUnits() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get totalUnits => $_getSZ(6);
  @$pb.TagNumber(7)
  set totalUnits($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasTotalUnits() => $_has(6);
  @$pb.TagNumber(7)
  void clearTotalUnits() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get expiresAt => $_getSZ(7);
  @$pb.TagNumber(8)
  set expiresAt($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasExpiresAt() => $_has(7);
  @$pb.TagNumber(8)
  void clearExpiresAt() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get bitgoFactory => $_getSZ(8);
  @$pb.TagNumber(9)
  set bitgoFactory($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasBitgoFactory() => $_has(8);
  @$pb.TagNumber(9)
  void clearBitgoFactory() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get implementation => $_getSZ(9);
  @$pb.TagNumber(10)
  set implementation($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasImplementation() => $_has(9);
  @$pb.TagNumber(10)
  void clearImplementation() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get splitter => $_getSZ(10);
  @$pb.TagNumber(11)
  set splitter($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasSplitter() => $_has(10);
  @$pb.TagNumber(11)
  void clearSplitter() => $_clearField(11);

  /// "polygon" or "solana". For solana: chain_id 0, token_contract = mint, pay_address = reference, fee_units = the
  /// flat fee the customer pays IBIRAPAY in a second transfer of the same transaction (outside the shop's amount),
  /// total_units = units + fee_units, bitgo/implementation/splitter empty, and pay_url = the Solana Pay transaction
  /// request URL (https) the till puts in the QR as "solana:" + the url-encoded pay_url.
  @$pb.TagNumber(12)
  $core.String get network => $_getSZ(11);
  @$pb.TagNumber(12)
  set network($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasNetwork() => $_has(11);
  @$pb.TagNumber(12)
  void clearNetwork() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get payUrl => $_getSZ(12);
  @$pb.TagNumber(13)
  set payUrl($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasPayUrl() => $_has(12);
  @$pb.TagNumber(13)
  void clearPayUrl() => $_clearField(13);
}

class WatchRequest extends $pb.GeneratedMessage {
  factory WatchRequest({
    $core.Iterable<$core.String>? chargeIds,
    $fixnum.Int64? afterEventId,
    $core.Iterable<$core.MapEntry<$core.String, $fixnum.Int64>>? afterEventIds,
  }) {
    final result = WatchRequest._();
    if (chargeIds != null) result.chargeIds.addAll(chargeIds);
    if (afterEventId != null) result.afterEventId = afterEventId;
    if (afterEventIds != null) result.afterEventIds.addEntries(afterEventIds);
    return result;
  }

  WatchRequest._();

  factory WatchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WatchRequest()..mergeFromBuffer(data, registry);
  factory WatchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WatchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WatchRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: WatchRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'chargeIds')
    ..aInt64(2, _omitFieldNames ? '' : 'afterEventId')
    ..m<$core.String, $fixnum.Int64>(3, _omitFieldNames ? '' : 'afterEventIds',
        entryClassName: 'WatchRequest.AfterEventIdsEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.O6,
        packageName: const $pb.PackageName('ibirapay.pdv.v1'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchRequest copyWith(void Function(WatchRequest) updates) =>
      super.copyWith((message) => updates(message as WatchRequest))
          as WatchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WatchRequest() / WatchRequest.new instead')
  static WatchRequest create() => WatchRequest._();
  static $pb.GeneratedMessage $_createMessage() => WatchRequest._();
  @$core.override
  WatchRequest createEmptyInstance() => WatchRequest._();
  @$core.pragma('dart2js:noInline')
  static WatchRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WatchRequest>(
          WatchRequest.$_createMessage);
  static WatchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get chargeIds => $_getList(0);

  /// Legacy: one checkpoint for every charge. Above 0 the stream sends NO markers (a global id cannot vouch for
  /// a charge added since). Exclusive with after_event_ids.
  @$pb.TagNumber(2)
  $fixnum.Int64 get afterEventId => $_getI64(1);
  @$pb.TagNumber(2)
  set afterEventId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAfterEventId() => $_has(1);
  @$pb.TagNumber(2)
  void clearAfterEventId() => $_clearField(2);

  /// Per-charge checkpoints, keys among charge_ids; a charge without one replays from the start. Markers then
  /// vouch for every charge's events after its own checkpoint.
  @$pb.TagNumber(3)
  $pb.PbMap<$core.String, $fixnum.Int64> get afterEventIds => $_getMap(2);
}

class ChargeEvent extends $pb.GeneratedMessage {
  factory ChargeEvent({
    $fixnum.Int64? eventId,
    $core.String? chargeId,
    $core.String? tokenContract,
    $core.String? txHash,
    $fixnum.Int64? logIndex,
    $core.String? units,
    $fixnum.Int64? blockNumber,
    $fixnum.Int64? scannedThroughBlock,
  }) {
    final result = ChargeEvent._();
    if (eventId != null) result.eventId = eventId;
    if (chargeId != null) result.chargeId = chargeId;
    if (tokenContract != null) result.tokenContract = tokenContract;
    if (txHash != null) result.txHash = txHash;
    if (logIndex != null) result.logIndex = logIndex;
    if (units != null) result.units = units;
    if (blockNumber != null) result.blockNumber = blockNumber;
    if (scannedThroughBlock != null)
      result.scannedThroughBlock = scannedThroughBlock;
    return result;
  }

  ChargeEvent._();

  factory ChargeEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ChargeEvent()..mergeFromBuffer(data, registry);
  factory ChargeEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ChargeEvent()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ChargeEvent',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: ChargeEvent.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'chargeId')
    ..aOS(3, _omitFieldNames ? '' : 'tokenContract')
    ..aOS(4, _omitFieldNames ? '' : 'txHash')
    ..aInt64(5, _omitFieldNames ? '' : 'logIndex')
    ..aOS(6, _omitFieldNames ? '' : 'units')
    ..aInt64(7, _omitFieldNames ? '' : 'blockNumber')
    ..aInt64(8, _omitFieldNames ? '' : 'scannedThroughBlock')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ChargeEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ChargeEvent copyWith(void Function(ChargeEvent) updates) =>
      super.copyWith((message) => updates(message as ChargeEvent))
          as ChargeEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ChargeEvent() / ChargeEvent.new instead')
  static ChargeEvent create() => ChargeEvent._();
  static $pb.GeneratedMessage $_createMessage() => ChargeEvent._();
  @$core.override
  ChargeEvent createEmptyInstance() => ChargeEvent._();
  @$core.pragma('dart2js:noInline')
  static ChargeEvent getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ChargeEvent>(
          ChargeEvent.$_createMessage);
  static ChargeEvent? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get eventId => $_getI64(0);
  @$pb.TagNumber(1)
  set eventId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get chargeId => $_getSZ(1);
  @$pb.TagNumber(2)
  set chargeId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasChargeId() => $_has(1);
  @$pb.TagNumber(2)
  void clearChargeId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get tokenContract => $_getSZ(2);
  @$pb.TagNumber(3)
  set tokenContract($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTokenContract() => $_has(2);
  @$pb.TagNumber(3)
  void clearTokenContract() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get txHash => $_getSZ(3);
  @$pb.TagNumber(4)
  set txHash($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTxHash() => $_has(3);
  @$pb.TagNumber(4)
  void clearTxHash() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get logIndex => $_getI64(4);
  @$pb.TagNumber(5)
  set logIndex($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLogIndex() => $_has(4);
  @$pb.TagNumber(5)
  void clearLogIndex() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get units => $_getSZ(5);
  @$pb.TagNumber(6)
  set units($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasUnits() => $_has(5);
  @$pb.TagNumber(6)
  void clearUnits() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get blockNumber => $_getI64(6);
  @$pb.TagNumber(7)
  set blockNumber($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasBlockNumber() => $_has(6);
  @$pb.TagNumber(7)
  void clearBlockNumber() => $_clearField(7);

  /// Marker, charge_id empty: every event of the watched charges at or below this finalized block was sent
  /// before it (the relay's sealed cursor: never rescanned, committed with its events). Sent after each replay and at least every 15 s, so a quiet stream proves it is alive.
  @$pb.TagNumber(8)
  $fixnum.Int64 get scannedThroughBlock => $_getI64(7);
  @$pb.TagNumber(8)
  set scannedThroughBlock($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasScannedThroughBlock() => $_has(7);
  @$pb.TagNumber(8)
  void clearScannedThroughBlock() => $_clearField(8);
}

/// Idempotent: the same (charge_id, signature) gets the same answer; a signature already reported for another
/// charge is refused (ALREADY_EXISTS), so one transfer is billed once.
class ReportSolanaPaymentRequest extends $pb.GeneratedMessage {
  factory ReportSolanaPaymentRequest({
    $core.String? chargeId,
    $core.String? signature,
    $core.String? instruction,
  }) {
    final result = ReportSolanaPaymentRequest._();
    if (chargeId != null) result.chargeId = chargeId;
    if (signature != null) result.signature = signature;
    if (instruction != null) result.instruction = instruction;
    return result;
  }

  ReportSolanaPaymentRequest._();

  factory ReportSolanaPaymentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportSolanaPaymentRequest()..mergeFromBuffer(data, registry);
  factory ReportSolanaPaymentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportSolanaPaymentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportSolanaPaymentRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: ReportSolanaPaymentRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'chargeId')
    ..aOS(2, _omitFieldNames ? '' : 'signature')
    ..aOS(3, _omitFieldNames ? '' : 'instruction')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportSolanaPaymentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportSolanaPaymentRequest copyWith(
          void Function(ReportSolanaPaymentRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ReportSolanaPaymentRequest))
          as ReportSolanaPaymentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReportSolanaPaymentRequest() / ReportSolanaPaymentRequest.new instead')
  static ReportSolanaPaymentRequest create() => ReportSolanaPaymentRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ReportSolanaPaymentRequest._();
  @$core.override
  ReportSolanaPaymentRequest createEmptyInstance() =>
      ReportSolanaPaymentRequest._();
  @$core.pragma('dart2js:noInline')
  static ReportSolanaPaymentRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReportSolanaPaymentRequest>(
          ReportSolanaPaymentRequest.$_createMessage);
  static ReportSolanaPaymentRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get chargeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set chargeId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasChargeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearChargeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get signature => $_getSZ(1);
  @$pb.TagNumber(2)
  set signature($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSignature() => $_has(1);
  @$pb.TagNumber(2)
  void clearSignature() => $_clearField(2);

  /// The transfer to claim: "<outer>" or "<outer>.<inner>" (a payment transfer of the transaction). A charge may settle several of one
  /// transaction, each claimed on its own; the answer repeats the instruction. Empty = the first eligible one not yet claimed.
  @$pb.TagNumber(3)
  $core.String get instruction => $_getSZ(2);
  @$pb.TagNumber(3)
  set instruction($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasInstruction() => $_has(2);
  @$pb.TagNumber(3)
  void clearInstruction() => $_clearField(3);
}

class ReportSolanaPaymentResponse extends $pb.GeneratedMessage {
  factory ReportSolanaPaymentResponse({
    $core.bool? viaReference,
    $core.bool? feePaid,
    $core.String? owedUnits,
    $core.String? instruction,
    $core.String? shopUnits,
  }) {
    final result = ReportSolanaPaymentResponse._();
    if (viaReference != null) result.viaReference = viaReference;
    if (feePaid != null) result.feePaid = feePaid;
    if (owedUnits != null) result.owedUnits = owedUnits;
    if (instruction != null) result.instruction = instruction;
    if (shopUnits != null) result.shopUnits = shopUnits;
    return result;
  }

  ReportSolanaPaymentResponse._();

  factory ReportSolanaPaymentResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportSolanaPaymentResponse()..mergeFromBuffer(data, registry);
  factory ReportSolanaPaymentResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportSolanaPaymentResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportSolanaPaymentResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: ReportSolanaPaymentResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'viaReference')
    ..aOB(2, _omitFieldNames ? '' : 'feePaid')
    ..aOS(3, _omitFieldNames ? '' : 'owedUnits')
    ..aOS(4, _omitFieldNames ? '' : 'instruction')
    ..aOS(5, _omitFieldNames ? '' : 'shopUnits')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportSolanaPaymentResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportSolanaPaymentResponse copyWith(
          void Function(ReportSolanaPaymentResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ReportSolanaPaymentResponse))
          as ReportSolanaPaymentResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReportSolanaPaymentResponse() / ReportSolanaPaymentResponse.new instead')
  static ReportSolanaPaymentResponse create() =>
      ReportSolanaPaymentResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ReportSolanaPaymentResponse._();
  @$core.override
  ReportSolanaPaymentResponse createEmptyInstance() =>
      ReportSolanaPaymentResponse._();
  @$core.pragma('dart2js:noInline')
  static ReportSolanaPaymentResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReportSolanaPaymentResponse>(
          ReportSolanaPaymentResponse.$_createMessage);
  static ReportSolanaPaymentResponse? _defaultInstance;

  /// the transaction names the charge's reference (wallet path) or not (exchange path)
  @$pb.TagNumber(1)
  $core.bool get viaReference => $_getBF(0);
  @$pb.TagNumber(1)
  set viaReference($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasViaReference() => $_has(0);
  @$pb.TagNumber(1)
  void clearViaReference() => $_clearField(1);

  /// the same transaction paid fee_units of the charge's mint to the IBIRAPAY fee recipient
  @$pb.TagNumber(2)
  $core.bool get feePaid => $_getBF(1);
  @$pb.TagNumber(2)
  set feePaid($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFeePaid() => $_has(1);
  @$pb.TagNumber(2)
  void clearFeePaid() => $_clearField(2);

  /// what the shop owes IBIRAPAY for this payment: 0 when fee_paid, else the charge's fee_units
  @$pb.TagNumber(3)
  $core.String get owedUnits => $_getSZ(2);
  @$pb.TagNumber(3)
  set owedUnits($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOwedUnits() => $_has(2);
  @$pb.TagNumber(3)
  void clearOwedUnits() => $_clearField(3);

  /// The transfer this claim settled, as the relay verified it on chain: the instruction ("<outer>" or "<outer>.<inner>") and ITS
  /// amount in token units. A till credits exactly this (never the transaction's total gain): one transaction may hold transfers
  /// that belong to other charges.
  @$pb.TagNumber(4)
  $core.String get instruction => $_getSZ(3);
  @$pb.TagNumber(4)
  set instruction($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasInstruction() => $_has(3);
  @$pb.TagNumber(4)
  void clearInstruction() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get shopUnits => $_getSZ(4);
  @$pb.TagNumber(5)
  set shopUnits($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasShopUnits() => $_has(4);
  @$pb.TagNumber(5)
  void clearShopUnits() => $_clearField(5);
}

class SolanaExchangeRequest extends $pb.GeneratedMessage {
  factory SolanaExchangeRequest({
    $core.String? chargeId,
  }) {
    final result = SolanaExchangeRequest._();
    if (chargeId != null) result.chargeId = chargeId;
    return result;
  }

  SolanaExchangeRequest._();

  factory SolanaExchangeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SolanaExchangeRequest()..mergeFromBuffer(data, registry);
  factory SolanaExchangeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SolanaExchangeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SolanaExchangeRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: SolanaExchangeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'chargeId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SolanaExchangeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SolanaExchangeRequest copyWith(
          void Function(SolanaExchangeRequest) updates) =>
      super.copyWith((message) => updates(message as SolanaExchangeRequest))
          as SolanaExchangeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SolanaExchangeRequest() / SolanaExchangeRequest.new instead')
  static SolanaExchangeRequest create() => SolanaExchangeRequest._();
  static $pb.GeneratedMessage $_createMessage() => SolanaExchangeRequest._();
  @$core.override
  SolanaExchangeRequest createEmptyInstance() => SolanaExchangeRequest._();
  @$core.pragma('dart2js:noInline')
  static SolanaExchangeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SolanaExchangeRequest>(
          SolanaExchangeRequest.$_createMessage);
  static SolanaExchangeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get chargeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set chargeId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasChargeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearChargeId() => $_clearField(1);
}

/// Start: FAILED_PRECONDITION while another charge holds the lease of that address and mint. Both are idempotent.
class SolanaExchangeResponse extends $pb.GeneratedMessage {
  factory SolanaExchangeResponse({
    $core.String? startedAt,
  }) {
    final result = SolanaExchangeResponse._();
    if (startedAt != null) result.startedAt = startedAt;
    return result;
  }

  SolanaExchangeResponse._();

  factory SolanaExchangeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SolanaExchangeResponse()..mergeFromBuffer(data, registry);
  factory SolanaExchangeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SolanaExchangeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SolanaExchangeResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: SolanaExchangeResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'startedAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SolanaExchangeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SolanaExchangeResponse copyWith(
          void Function(SolanaExchangeResponse) updates) =>
      super.copyWith((message) => updates(message as SolanaExchangeResponse))
          as SolanaExchangeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SolanaExchangeResponse() / SolanaExchangeResponse.new instead')
  static SolanaExchangeResponse create() => SolanaExchangeResponse._();
  static $pb.GeneratedMessage $_createMessage() => SolanaExchangeResponse._();
  @$core.override
  SolanaExchangeResponse createEmptyInstance() => SolanaExchangeResponse._();
  @$core.pragma('dart2js:noInline')
  static SolanaExchangeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SolanaExchangeResponse>(
          SolanaExchangeResponse.$_createMessage);
  static SolanaExchangeResponse? _defaultInstance;

  /// RFC 3339; the lease covers transfers mined from here until it ends
  @$pb.TagNumber(1)
  $core.String get startedAt => $_getSZ(0);
  @$pb.TagNumber(1)
  set startedAt($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStartedAt() => $_has(0);
  @$pb.TagNumber(1)
  void clearStartedAt() => $_clearField(1);
}

class SendReportRequest extends $pb.GeneratedMessage {
  factory SendReportRequest({
    $core.String? outboxId,
    $core.String? title,
    $core.String? body,
    $core.String? csvName,
    $core.List<$core.int>? csv,
  }) {
    final result = SendReportRequest._();
    if (outboxId != null) result.outboxId = outboxId;
    if (title != null) result.title = title;
    if (body != null) result.body = body;
    if (csvName != null) result.csvName = csvName;
    if (csv != null) result.csv = csv;
    return result;
  }

  SendReportRequest._();

  factory SendReportRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendReportRequest()..mergeFromBuffer(data, registry);
  factory SendReportRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendReportRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendReportRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: SendReportRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'outboxId')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'body')
    ..aOS(4, _omitFieldNames ? '' : 'csvName')
    ..a<$core.List<$core.int>>(
        5, _omitFieldNames ? '' : 'csv', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendReportRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendReportRequest copyWith(void Function(SendReportRequest) updates) =>
      super.copyWith((message) => updates(message as SendReportRequest))
          as SendReportRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SendReportRequest() / SendReportRequest.new instead')
  static SendReportRequest create() => SendReportRequest._();
  static $pb.GeneratedMessage $_createMessage() => SendReportRequest._();
  @$core.override
  SendReportRequest createEmptyInstance() => SendReportRequest._();
  @$core.pragma('dart2js:noInline')
  static SendReportRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SendReportRequest>(
          SendReportRequest.$_createMessage);
  static SendReportRequest? _defaultInstance;

  /// The till's own id for this report (its outbox row): 8 to 64 of A-Z a-z 0-9 . _ -
  @$pb.TagNumber(1)
  $core.String get outboxId => $_getSZ(0);
  @$pb.TagNumber(1)
  set outboxId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOutboxId() => $_has(0);
  @$pb.TagNumber(1)
  void clearOutboxId() => $_clearField(1);

  /// Goes after the fixed subject prefix; 1 to 80 characters.
  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  /// Plain text, at most 20000 bytes: the same lines as the printed report.
  @$pb.TagNumber(3)
  $core.String get body => $_getSZ(2);
  @$pb.TagNumber(3)
  set body($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBody() => $_has(2);
  @$pb.TagNumber(3)
  void clearBody() => $_clearField(3);

  /// Optional attachment (the CSV of the shift): a file name of A-Z a-z 0-9 . _ - and at most 512000 bytes.
  @$pb.TagNumber(4)
  $core.String get csvName => $_getSZ(3);
  @$pb.TagNumber(4)
  set csvName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCsvName() => $_has(3);
  @$pb.TagNumber(4)
  void clearCsvName() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.List<$core.int> get csv => $_getN(4);
  @$pb.TagNumber(5)
  set csv($core.List<$core.int> value) => $_setBytes(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCsv() => $_has(4);
  @$pb.TagNumber(5)
  void clearCsv() => $_clearField(5);
}

class SendReportResponse extends $pb.GeneratedMessage {
  factory SendReportResponse({
    $core.String? resendId,
    $core.bool? alreadySent,
    $core.Iterable<$core.String>? sentTo,
  }) {
    final result = SendReportResponse._();
    if (resendId != null) result.resendId = resendId;
    if (alreadySent != null) result.alreadySent = alreadySent;
    if (sentTo != null) result.sentTo.addAll(sentTo);
    return result;
  }

  SendReportResponse._();

  factory SendReportResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendReportResponse()..mergeFromBuffer(data, registry);
  factory SendReportResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendReportResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendReportResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: SendReportResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'resendId')
    ..aOB(2, _omitFieldNames ? '' : 'alreadySent')
    ..pPS(3, _omitFieldNames ? '' : 'sentTo')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendReportResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendReportResponse copyWith(void Function(SendReportResponse) updates) =>
      super.copyWith((message) => updates(message as SendReportResponse))
          as SendReportResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SendReportResponse() / SendReportResponse.new instead')
  static SendReportResponse create() => SendReportResponse._();
  static $pb.GeneratedMessage $_createMessage() => SendReportResponse._();
  @$core.override
  SendReportResponse createEmptyInstance() => SendReportResponse._();
  @$core.pragma('dart2js:noInline')
  static SendReportResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendReportResponse>(
          SendReportResponse.$_createMessage);
  static SendReportResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get resendId => $_getSZ(0);
  @$pb.TagNumber(1)
  set resendId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasResendId() => $_has(0);
  @$pb.TagNumber(1)
  void clearResendId() => $_clearField(1);

  /// This outbox_id had already been mailed: nothing was sent now.
  @$pb.TagNumber(2)
  $core.bool get alreadySent => $_getBF(1);
  @$pb.TagNumber(2)
  set alreadySent($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAlreadySent() => $_has(1);
  @$pb.TagNumber(2)
  void clearAlreadySent() => $_clearField(2);

  /// Where it went, masked ("d***@loja.example"): the till shows it, it never learns the full address.
  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get sentTo => $_getList(2);
}

/// One changed row of the till's database. The relay stores the payload as sent and never interprets it.
class TillEvent extends $pb.GeneratedMessage {
  factory TillEvent({
    $core.String? eventId,
    $core.String? kind,
    $core.String? occurredAt,
    $core.String? payloadJson,
  }) {
    final result = TillEvent._();
    if (eventId != null) result.eventId = eventId;
    if (kind != null) result.kind = kind;
    if (occurredAt != null) result.occurredAt = occurredAt;
    if (payloadJson != null) result.payloadJson = payloadJson;
    return result;
  }

  TillEvent._();

  factory TillEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TillEvent()..mergeFromBuffer(data, registry);
  factory TillEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TillEvent()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TillEvent',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: TillEvent.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'kind')
    ..aOS(3, _omitFieldNames ? '' : 'occurredAt')
    ..aOS(4, _omitFieldNames ? '' : 'payloadJson')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TillEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TillEvent copyWith(void Function(TillEvent) updates) =>
      super.copyWith((message) => updates(message as TillEvent)) as TillEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TillEvent() / TillEvent.new instead')
  static TillEvent create() => TillEvent._();
  static $pb.GeneratedMessage $_createMessage() => TillEvent._();
  @$core.override
  TillEvent createEmptyInstance() => TillEvent._();
  @$core.pragma('dart2js:noInline')
  static TillEvent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TillEvent>(TillEvent.$_createMessage);
  static TillEvent? _defaultInstance;

  /// The till's own id: 8 to 80 of A-Z a-z 0-9 . _ : -
  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  /// The table the row belongs to, one of a fixed list (INVALID_ARGUMENT otherwise).
  @$pb.TagNumber(2)
  $core.String get kind => $_getSZ(1);
  @$pb.TagNumber(2)
  set kind($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKind() => $_has(1);
  @$pb.TagNumber(2)
  void clearKind() => $_clearField(2);

  /// RFC 3339
  @$pb.TagNumber(3)
  $core.String get occurredAt => $_getSZ(2);
  @$pb.TagNumber(3)
  set occurredAt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOccurredAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearOccurredAt() => $_clearField(3);

  /// A JSON object, at most 16384 bytes.
  @$pb.TagNumber(4)
  $core.String get payloadJson => $_getSZ(3);
  @$pb.TagNumber(4)
  set payloadJson($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPayloadJson() => $_has(3);
  @$pb.TagNumber(4)
  void clearPayloadJson() => $_clearField(4);
}

class TillStatus extends $pb.GeneratedMessage {
  factory TillStatus({
    $core.String? appVersion,
    $core.int? build,
    $core.int? battery,
    $core.String? mode,
    $core.int? pendingEvents,
    $core.int? deadEvents,
    $core.int? pendingPayments,
    $core.int? statusVersion,
    $core.String? drainBlockers,
  }) {
    final result = TillStatus._();
    if (appVersion != null) result.appVersion = appVersion;
    if (build != null) result.build = build;
    if (battery != null) result.battery = battery;
    if (mode != null) result.mode = mode;
    if (pendingEvents != null) result.pendingEvents = pendingEvents;
    if (deadEvents != null) result.deadEvents = deadEvents;
    if (pendingPayments != null) result.pendingPayments = pendingPayments;
    if (statusVersion != null) result.statusVersion = statusVersion;
    if (drainBlockers != null) result.drainBlockers = drainBlockers;
    return result;
  }

  TillStatus._();

  factory TillStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TillStatus()..mergeFromBuffer(data, registry);
  factory TillStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TillStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TillStatus',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: TillStatus.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appVersion')
    ..aI(2, _omitFieldNames ? '' : 'build', fieldType: $pb.PbFieldType.OU3)
    ..aI(3, _omitFieldNames ? '' : 'battery')
    ..aOS(4, _omitFieldNames ? '' : 'mode')
    ..aI(5, _omitFieldNames ? '' : 'pendingEvents',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(6, _omitFieldNames ? '' : 'deadEvents', fieldType: $pb.PbFieldType.OU3)
    ..aI(7, _omitFieldNames ? '' : 'pendingPayments',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(8, _omitFieldNames ? '' : 'statusVersion',
        fieldType: $pb.PbFieldType.OU3)
    ..aOS(9, _omitFieldNames ? '' : 'drainBlockers')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TillStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TillStatus copyWith(void Function(TillStatus) updates) =>
      super.copyWith((message) => updates(message as TillStatus)) as TillStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TillStatus() / TillStatus.new instead')
  static TillStatus create() => TillStatus._();
  static $pb.GeneratedMessage $_createMessage() => TillStatus._();
  @$core.override
  TillStatus createEmptyInstance() => TillStatus._();
  @$core.pragma('dart2js:noInline')
  static TillStatus getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TillStatus>(TillStatus.$_createMessage);
  static TillStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appVersion => $_getSZ(0);
  @$pb.TagNumber(1)
  set appVersion($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppVersion() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get build => $_getIZ(1);
  @$pb.TagNumber(2)
  set build($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBuild() => $_has(1);
  @$pb.TagNumber(2)
  void clearBuild() => $_clearField(2);

  /// 0 to 100, or -1 when unknown
  @$pb.TagNumber(3)
  $core.int get battery => $_getIZ(2);
  @$pb.TagNumber(3)
  set battery($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBattery() => $_has(2);
  @$pb.TagNumber(3)
  void clearBattery() => $_clearField(3);

  /// catalogo | pos | ambos
  @$pb.TagNumber(4)
  $core.String get mode => $_getSZ(3);
  @$pb.TagNumber(4)
  set mode($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMode() => $_has(3);
  @$pb.TagNumber(4)
  void clearMode() => $_clearField(4);

  /// What the till says about its own backlog (a device assertion, not financial proof). Absent = an app that does not say.
  @$pb.TagNumber(5)
  $core.int get pendingEvents => $_getIZ(4);
  @$pb.TagNumber(5)
  set pendingEvents($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPendingEvents() => $_has(4);
  @$pb.TagNumber(5)
  void clearPendingEvents() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get deadEvents => $_getIZ(5);
  @$pb.TagNumber(6)
  set deadEvents($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDeadEvents() => $_has(5);
  @$pb.TagNumber(6)
  void clearDeadEvents() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get pendingPayments => $_getIZ(6);
  @$pb.TagNumber(7)
  set pendingPayments($core.int value) => $_setUnsignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasPendingPayments() => $_has(6);
  @$pb.TagNumber(7)
  void clearPendingPayments() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get statusVersion => $_getIZ(7);
  @$pb.TagNumber(8)
  set statusVersion($core.int value) => $_setUnsignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasStatusVersion() => $_has(7);
  @$pb.TagNumber(8)
  void clearStatusVersion() => $_clearField(8);

  /// draining only: a JSON object of what the till still has to settle (at most 1000 bytes)
  @$pb.TagNumber(9)
  $core.String get drainBlockers => $_getSZ(8);
  @$pb.TagNumber(9)
  set drainBlockers($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasDrainBlockers() => $_has(8);
  @$pb.TagNumber(9)
  void clearDrainBlockers() => $_clearField(9);
}

/// At most 200 events and 512000 bytes per call. Idempotent by (install_id, event_id) within the shop; the whole batch is stored or none of it.
class PushEventsRequest extends $pb.GeneratedMessage {
  factory PushEventsRequest({
    $core.Iterable<TillEvent>? events,
    TillStatus? status,
    $core.String? installId,
  }) {
    final result = PushEventsRequest._();
    if (events != null) result.events.addAll(events);
    if (status != null) result.status = status;
    if (installId != null) result.installId = installId;
    return result;
  }

  PushEventsRequest._();

  factory PushEventsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PushEventsRequest()..mergeFromBuffer(data, registry);
  factory PushEventsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PushEventsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PushEventsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: PushEventsRequest.$_createMessage)
    ..pPM<TillEvent>(1, _omitFieldNames ? '' : 'events',
        subBuilder: TillEvent.$_createMessage)
    ..aOM<TillStatus>(2, _omitFieldNames ? '' : 'status',
        subBuilder: TillStatus.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'installId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PushEventsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PushEventsRequest copyWith(void Function(PushEventsRequest) updates) =>
      super.copyWith((message) => updates(message as PushEventsRequest))
          as PushEventsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PushEventsRequest() / PushEventsRequest.new instead')
  static PushEventsRequest create() => PushEventsRequest._();
  static $pb.GeneratedMessage $_createMessage() => PushEventsRequest._();
  @$core.override
  PushEventsRequest createEmptyInstance() => PushEventsRequest._();
  @$core.pragma('dart2js:noInline')
  static PushEventsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PushEventsRequest>(
          PushEventsRequest.$_createMessage);
  static PushEventsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<TillEvent> get events => $_getList(0);

  @$pb.TagNumber(2)
  TillStatus get status => $_getN(1);
  @$pb.TagNumber(2)
  set status(TillStatus value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatus() => $_clearField(2);
  @$pb.TagNumber(2)
  TillStatus ensureStatus() => $_ensure(1);

  /// The POS: a random UUID (not the nil one) the app makes once on its own device. It is what the dashboard calls a
  /// POS, so a new API key for the same terminal (reprovisioning) never duplicates its events, and a factory-reset
  /// device with a new install_id never collides with its old history.
  @$pb.TagNumber(3)
  $core.String get installId => $_getSZ(2);
  @$pb.TagNumber(3)
  set installId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasInstallId() => $_has(2);
  @$pb.TagNumber(3)
  void clearInstallId() => $_clearField(3);
}

class PushEventsResponse extends $pb.GeneratedMessage {
  factory PushEventsResponse({
    $core.int? accepted,
    $core.int? duplicates,
  }) {
    final result = PushEventsResponse._();
    if (accepted != null) result.accepted = accepted;
    if (duplicates != null) result.duplicates = duplicates;
    return result;
  }

  PushEventsResponse._();

  factory PushEventsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PushEventsResponse()..mergeFromBuffer(data, registry);
  factory PushEventsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PushEventsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PushEventsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: PushEventsResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'accepted', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'duplicates', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PushEventsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PushEventsResponse copyWith(void Function(PushEventsResponse) updates) =>
      super.copyWith((message) => updates(message as PushEventsResponse))
          as PushEventsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PushEventsResponse() / PushEventsResponse.new instead')
  static PushEventsResponse create() => PushEventsResponse._();
  static $pb.GeneratedMessage $_createMessage() => PushEventsResponse._();
  @$core.override
  PushEventsResponse createEmptyInstance() => PushEventsResponse._();
  @$core.pragma('dart2js:noInline')
  static PushEventsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PushEventsResponse>(
          PushEventsResponse.$_createMessage);
  static PushEventsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get accepted => $_getIZ(0);
  @$pb.TagNumber(1)
  set accepted($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAccepted() => $_has(0);
  @$pb.TagNumber(1)
  void clearAccepted() => $_clearField(1);

  /// already stored by an earlier call
  @$pb.TagNumber(2)
  $core.int get duplicates => $_getIZ(1);
  @$pb.TagNumber(2)
  set duplicates($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDuplicates() => $_has(1);
  @$pb.TagNumber(2)
  void clearDuplicates() => $_clearField(2);
}

class PullConfigRequest extends $pb.GeneratedMessage {
  factory PullConfigRequest({
    $fixnum.Int64? sinceRev,
    $core.String? installId,
    $core.bool? commandsSupported,
    $core.Iterable<$core.String>? capabilities,
  }) {
    final result = PullConfigRequest._();
    if (sinceRev != null) result.sinceRev = sinceRev;
    if (installId != null) result.installId = installId;
    if (commandsSupported != null) result.commandsSupported = commandsSupported;
    if (capabilities != null) result.capabilities.addAll(capabilities);
    return result;
  }

  PullConfigRequest._();

  factory PullConfigRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PullConfigRequest()..mergeFromBuffer(data, registry);
  factory PullConfigRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PullConfigRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PullConfigRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: PullConfigRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'sinceRev')
    ..aOS(2, _omitFieldNames ? '' : 'installId')
    ..aOB(3, _omitFieldNames ? '' : 'commandsSupported')
    ..pPS(4, _omitFieldNames ? '' : 'capabilities')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PullConfigRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PullConfigRequest copyWith(void Function(PullConfigRequest) updates) =>
      super.copyWith((message) => updates(message as PullConfigRequest))
          as PullConfigRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PullConfigRequest() / PullConfigRequest.new instead')
  static PullConfigRequest create() => PullConfigRequest._();
  static $pb.GeneratedMessage $_createMessage() => PullConfigRequest._();
  @$core.override
  PullConfigRequest createEmptyInstance() => PullConfigRequest._();
  @$core.pragma('dart2js:noInline')
  static PullConfigRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PullConfigRequest>(
          PullConfigRequest.$_createMessage);
  static PullConfigRequest? _defaultInstance;

  /// The rev the till already applied (0 = none).
  @$pb.TagNumber(1)
  $fixnum.Int64 get sinceRev => $_getI64(0);
  @$pb.TagNumber(1)
  set sinceRev($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSinceRev() => $_has(0);
  @$pb.TagNumber(1)
  void clearSinceRev() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get installId => $_getSZ(1);
  @$pb.TagNumber(2)
  set installId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasInstallId() => $_has(1);
  @$pb.TagNumber(2)
  void clearInstallId() => $_clearField(2);

  /// Informational: a BOUND installation is always answered with `commands`, an unbound one with rev/settings.
  @$pb.TagNumber(3)
  $core.bool get commandsSupported => $_getBF(2);
  @$pb.TagNumber(3)
  set commandsSupported($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCommandsSupported() => $_has(2);
  @$pb.TagNumber(3)
  void clearCommandsSupported() => $_clearField(3);

  /// What this app can process: settings, drain. A graceful retire needs `drain`.
  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get capabilities => $_getList(3);
}

class PullConfigResponse extends $pb.GeneratedMessage {
  factory PullConfigResponse({
    $fixnum.Int64? rev,
    $core.bool? changed,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? settings,
    $core.Iterable<Command>? commands,
    $core.String? installState,
    $core.String? shopId,
    $core.String? keyScope,
  }) {
    final result = PullConfigResponse._();
    if (rev != null) result.rev = rev;
    if (changed != null) result.changed = changed;
    if (settings != null) result.settings.addEntries(settings);
    if (commands != null) result.commands.addAll(commands);
    if (installState != null) result.installState = installState;
    if (shopId != null) result.shopId = shopId;
    if (keyScope != null) result.keyScope = keyScope;
    return result;
  }

  PullConfigResponse._();

  factory PullConfigResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PullConfigResponse()..mergeFromBuffer(data, registry);
  factory PullConfigResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PullConfigResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PullConfigResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: PullConfigResponse.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'rev')
    ..aOB(2, _omitFieldNames ? '' : 'changed')
    ..m<$core.String, $core.String>(3, _omitFieldNames ? '' : 'settings',
        entryClassName: 'PullConfigResponse.SettingsEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('ibirapay.pdv.v1'))
    ..pPM<Command>(4, _omitFieldNames ? '' : 'commands',
        subBuilder: Command.$_createMessage)
    ..aOS(5, _omitFieldNames ? '' : 'installState')
    ..aOS(6, _omitFieldNames ? '' : 'shopId')
    ..aOS(7, _omitFieldNames ? '' : 'keyScope')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PullConfigResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PullConfigResponse copyWith(void Function(PullConfigResponse) updates) =>
      super.copyWith((message) => updates(message as PullConfigResponse))
          as PullConfigResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PullConfigResponse() / PullConfigResponse.new instead')
  static PullConfigResponse create() => PullConfigResponse._();
  static $pb.GeneratedMessage $_createMessage() => PullConfigResponse._();
  @$core.override
  PullConfigResponse createEmptyInstance() => PullConfigResponse._();
  @$core.pragma('dart2js:noInline')
  static PullConfigResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PullConfigResponse>(
          PullConfigResponse.$_createMessage);
  static PullConfigResponse? _defaultInstance;

  /// The current rev (0 = the dashboard never configured this till).
  @$pb.TagNumber(1)
  $fixnum.Int64 get rev => $_getI64(0);
  @$pb.TagNumber(1)
  set rev($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRev() => $_has(0);
  @$pb.TagNumber(1)
  void clearRev() => $_clearField(1);

  /// rev > since_rev: settings below are the full set to apply.
  @$pb.TagNumber(2)
  $core.bool get changed => $_getBF(1);
  @$pb.TagNumber(2)
  set changed($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasChanged() => $_has(1);
  @$pb.TagNumber(2)
  void clearChanged() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbMap<$core.String, $core.String> get settings => $_getMap(2);

  /// Bound installations only: the pending commands, oldest first, at most 20. A command stays here until it is acknowledged.
  @$pb.TagNumber(4)
  $pb.PbList<Command> get commands => $_getList(3);

  /// unbound | active: whether a device key drives this installation (the till shows it)
  @$pb.TagNumber(5)
  $core.String get installState => $_getSZ(4);
  @$pb.TagNumber(5)
  set installState($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasInstallState() => $_has(4);
  @$pb.TagNumber(5)
  void clearInstallState() => $_clearField(5);

  /// the shop of the calling key: part of what a command acknowledgement signs
  @$pb.TagNumber(6)
  $core.String get shopId => $_getSZ(5);
  @$pb.TagNumber(6)
  set shopId($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasShopId() => $_has(5);
  @$pb.TagNumber(6)
  void clearShopId() => $_clearField(6);

  /// full | sync: whether this key may take payments (a `sync` key cannot create or watch them until the owner releases it)
  @$pb.TagNumber(7)
  $core.String get keyScope => $_getSZ(6);
  @$pb.TagNumber(7)
  set keyScope($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasKeyScope() => $_has(6);
  @$pb.TagNumber(7)
  void clearKeyScope() => $_clearField(7);
}

class Command extends $pb.GeneratedMessage {
  factory Command({
    $core.String? id,
    $core.String? kind,
    $core.String? payloadJson,
    $fixnum.Int64? targetRev,
    $core.String? expiresAt,
    $fixnum.Int64? epoch,
  }) {
    final result = Command._();
    if (id != null) result.id = id;
    if (kind != null) result.kind = kind;
    if (payloadJson != null) result.payloadJson = payloadJson;
    if (targetRev != null) result.targetRev = targetRev;
    if (expiresAt != null) result.expiresAt = expiresAt;
    if (epoch != null) result.epoch = epoch;
    return result;
  }

  Command._();

  factory Command.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Command()..mergeFromBuffer(data, registry);
  factory Command.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Command()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Command',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: Command.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'kind')
    ..aOS(3, _omitFieldNames ? '' : 'payloadJson')
    ..aInt64(4, _omitFieldNames ? '' : 'targetRev')
    ..aOS(5, _omitFieldNames ? '' : 'expiresAt')
    ..aInt64(6, _omitFieldNames ? '' : 'epoch')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Command clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Command copyWith(void Function(Command) updates) =>
      super.copyWith((message) => updates(message as Command)) as Command;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Command() / Command.new instead')
  static Command create() => Command._();
  static $pb.GeneratedMessage $_createMessage() => Command._();
  @$core.override
  Command createEmptyInstance() => Command._();
  @$core.pragma('dart2js:noInline')
  static Command getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Command>(Command.$_createMessage);
  static Command? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// settings | drain | resume
  @$pb.TagNumber(2)
  $core.String get kind => $_getSZ(1);
  @$pb.TagNumber(2)
  set kind($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKind() => $_has(1);
  @$pb.TagNumber(2)
  void clearKind() => $_clearField(2);

  /// `settings`: the FULL configuration at target_rev (a JSON object of string values)
  @$pb.TagNumber(3)
  $core.String get payloadJson => $_getSZ(2);
  @$pb.TagNumber(3)
  set payloadJson($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPayloadJson() => $_has(2);
  @$pb.TagNumber(3)
  void clearPayloadJson() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get targetRev => $_getI64(3);
  @$pb.TagNumber(4)
  set targetRev($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTargetRev() => $_has(3);
  @$pb.TagNumber(4)
  void clearTargetRev() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get expiresAt => $_getSZ(4);
  @$pb.TagNumber(5)
  set expiresAt($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasExpiresAt() => $_has(4);
  @$pb.TagNumber(5)
  void clearExpiresAt() => $_clearField(5);

  /// drain / resume: the control epoch the command was made in (0 for settings)
  @$pb.TagNumber(6)
  $fixnum.Int64 get epoch => $_getI64(5);
  @$pb.TagNumber(6)
  set epoch($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasEpoch() => $_has(5);
  @$pb.TagNumber(6)
  void clearEpoch() => $_clearField(6);
}

/// All three carry their own proof of possession, signed by `sign_pub`, over bytes defined in identity.rs.
class RegisterDeviceRequest extends $pb.GeneratedMessage {
  factory RegisterDeviceRequest({
    $core.String? installId,
    $core.List<$core.int>? signPub,
    $core.List<$core.int>? sealPub,
    $core.String? supersedesInstallId,
    $core.List<$core.int>? pairHash,
    $fixnum.Int64? ts,
    $core.List<$core.int>? sig,
  }) {
    final result = RegisterDeviceRequest._();
    if (installId != null) result.installId = installId;
    if (signPub != null) result.signPub = signPub;
    if (sealPub != null) result.sealPub = sealPub;
    if (supersedesInstallId != null)
      result.supersedesInstallId = supersedesInstallId;
    if (pairHash != null) result.pairHash = pairHash;
    if (ts != null) result.ts = ts;
    if (sig != null) result.sig = sig;
    return result;
  }

  RegisterDeviceRequest._();

  factory RegisterDeviceRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RegisterDeviceRequest()..mergeFromBuffer(data, registry);
  factory RegisterDeviceRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RegisterDeviceRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RegisterDeviceRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: RegisterDeviceRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'installId')
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'signPub', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'sealPub', $pb.PbFieldType.OY)
    ..aOS(4, _omitFieldNames ? '' : 'supersedesInstallId')
    ..a<$core.List<$core.int>>(
        5, _omitFieldNames ? '' : 'pairHash', $pb.PbFieldType.OY)
    ..aInt64(6, _omitFieldNames ? '' : 'ts')
    ..a<$core.List<$core.int>>(
        7, _omitFieldNames ? '' : 'sig', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterDeviceRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterDeviceRequest copyWith(
          void Function(RegisterDeviceRequest) updates) =>
      super.copyWith((message) => updates(message as RegisterDeviceRequest))
          as RegisterDeviceRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RegisterDeviceRequest() / RegisterDeviceRequest.new instead')
  static RegisterDeviceRequest create() => RegisterDeviceRequest._();
  static $pb.GeneratedMessage $_createMessage() => RegisterDeviceRequest._();
  @$core.override
  RegisterDeviceRequest createEmptyInstance() => RegisterDeviceRequest._();
  @$core.pragma('dart2js:noInline')
  static RegisterDeviceRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RegisterDeviceRequest>(
          RegisterDeviceRequest.$_createMessage);
  static RegisterDeviceRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get installId => $_getSZ(0);
  @$pb.TagNumber(1)
  set installId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasInstallId() => $_has(0);
  @$pb.TagNumber(1)
  void clearInstallId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get signPub => $_getN(1);
  @$pb.TagNumber(2)
  set signPub($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSignPub() => $_has(1);
  @$pb.TagNumber(2)
  void clearSignPub() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get sealPub => $_getN(2);
  @$pb.TagNumber(3)
  set sealPub($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSealPub() => $_has(2);
  @$pb.TagNumber(3)
  void clearSealPub() => $_clearField(3);

  /// the installation this one replaces (a restore on the same device), or empty
  @$pb.TagNumber(4)
  $core.String get supersedesInstallId => $_getSZ(3);
  @$pb.TagNumber(4)
  set supersedesInstallId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSupersedesInstallId() => $_has(3);
  @$pb.TagNumber(4)
  void clearSupersedesInstallId() => $_clearField(4);

  /// sha256("ibirapay-pair-v1\n" || install_id || code); the code stays on the till
  @$pb.TagNumber(5)
  $core.List<$core.int> get pairHash => $_getN(4);
  @$pb.TagNumber(5)
  set pairHash($core.List<$core.int> value) => $_setBytes(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPairHash() => $_has(4);
  @$pb.TagNumber(5)
  void clearPairHash() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get ts => $_getI64(5);
  @$pb.TagNumber(6)
  set ts($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTs() => $_has(5);
  @$pb.TagNumber(6)
  void clearTs() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.List<$core.int> get sig => $_getN(6);
  @$pb.TagNumber(7)
  set sig($core.List<$core.int> value) => $_setBytes(6, value);
  @$pb.TagNumber(7)
  $core.bool hasSig() => $_has(6);
  @$pb.TagNumber(7)
  void clearSig() => $_clearField(7);
}

class RegisterDeviceResponse extends $pb.GeneratedMessage {
  factory RegisterDeviceResponse({
    $core.String? state,
    $core.String? pairExpires,
    $core.bool? codeUnusable,
  }) {
    final result = RegisterDeviceResponse._();
    if (state != null) result.state = state;
    if (pairExpires != null) result.pairExpires = pairExpires;
    if (codeUnusable != null) result.codeUnusable = codeUnusable;
    return result;
  }

  RegisterDeviceResponse._();

  factory RegisterDeviceResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RegisterDeviceResponse()..mergeFromBuffer(data, registry);
  factory RegisterDeviceResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RegisterDeviceResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RegisterDeviceResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: RegisterDeviceResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'state')
    ..aOS(2, _omitFieldNames ? '' : 'pairExpires')
    ..aOB(3, _omitFieldNames ? '' : 'codeUnusable')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterDeviceResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterDeviceResponse copyWith(
          void Function(RegisterDeviceResponse) updates) =>
      super.copyWith((message) => updates(message as RegisterDeviceResponse))
          as RegisterDeviceResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RegisterDeviceResponse() / RegisterDeviceResponse.new instead')
  static RegisterDeviceResponse create() => RegisterDeviceResponse._();
  static $pb.GeneratedMessage $_createMessage() => RegisterDeviceResponse._();
  @$core.override
  RegisterDeviceResponse createEmptyInstance() => RegisterDeviceResponse._();
  @$core.pragma('dart2js:noInline')
  static RegisterDeviceResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RegisterDeviceResponse>(
          RegisterDeviceResponse.$_createMessage);
  static RegisterDeviceResponse? _defaultInstance;

  /// candidate = waiting for the owner; bound = this key already drives the installation
  @$pb.TagNumber(1)
  $core.String get state => $_getSZ(0);
  @$pb.TagNumber(1)
  set state($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasState() => $_has(0);
  @$pb.TagNumber(1)
  void clearState() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get pairExpires => $_getSZ(1);
  @$pb.TagNumber(2)
  set pairExpires($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPairExpires() => $_has(1);
  @$pb.TagNumber(2)
  void clearPairExpires() => $_clearField(2);

  /// candidate only: the code the till shows is expired or burned (5 wrong tries): send RefreshPairing
  @$pb.TagNumber(3)
  $core.bool get codeUnusable => $_getBF(2);
  @$pb.TagNumber(3)
  set codeUnusable($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCodeUnusable() => $_has(2);
  @$pb.TagNumber(3)
  void clearCodeUnusable() => $_clearField(3);
}

class RefreshPairingRequest extends $pb.GeneratedMessage {
  factory RefreshPairingRequest({
    $core.String? installId,
    $core.List<$core.int>? signPub,
    $core.List<$core.int>? pairHash,
    $fixnum.Int64? ts,
    $core.List<$core.int>? sig,
  }) {
    final result = RefreshPairingRequest._();
    if (installId != null) result.installId = installId;
    if (signPub != null) result.signPub = signPub;
    if (pairHash != null) result.pairHash = pairHash;
    if (ts != null) result.ts = ts;
    if (sig != null) result.sig = sig;
    return result;
  }

  RefreshPairingRequest._();

  factory RefreshPairingRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RefreshPairingRequest()..mergeFromBuffer(data, registry);
  factory RefreshPairingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RefreshPairingRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RefreshPairingRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: RefreshPairingRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'installId')
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'signPub', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'pairHash', $pb.PbFieldType.OY)
    ..aInt64(4, _omitFieldNames ? '' : 'ts')
    ..a<$core.List<$core.int>>(
        5, _omitFieldNames ? '' : 'sig', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshPairingRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshPairingRequest copyWith(
          void Function(RefreshPairingRequest) updates) =>
      super.copyWith((message) => updates(message as RefreshPairingRequest))
          as RefreshPairingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RefreshPairingRequest() / RefreshPairingRequest.new instead')
  static RefreshPairingRequest create() => RefreshPairingRequest._();
  static $pb.GeneratedMessage $_createMessage() => RefreshPairingRequest._();
  @$core.override
  RefreshPairingRequest createEmptyInstance() => RefreshPairingRequest._();
  @$core.pragma('dart2js:noInline')
  static RefreshPairingRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RefreshPairingRequest>(
          RefreshPairingRequest.$_createMessage);
  static RefreshPairingRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get installId => $_getSZ(0);
  @$pb.TagNumber(1)
  set installId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasInstallId() => $_has(0);
  @$pb.TagNumber(1)
  void clearInstallId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get signPub => $_getN(1);
  @$pb.TagNumber(2)
  set signPub($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSignPub() => $_has(1);
  @$pb.TagNumber(2)
  void clearSignPub() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get pairHash => $_getN(2);
  @$pb.TagNumber(3)
  set pairHash($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPairHash() => $_has(2);
  @$pb.TagNumber(3)
  void clearPairHash() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get ts => $_getI64(3);
  @$pb.TagNumber(4)
  set ts($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTs() => $_has(3);
  @$pb.TagNumber(4)
  void clearTs() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.List<$core.int> get sig => $_getN(4);
  @$pb.TagNumber(5)
  set sig($core.List<$core.int> value) => $_setBytes(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSig() => $_has(4);
  @$pb.TagNumber(5)
  void clearSig() => $_clearField(5);
}

class RefreshPairingResponse extends $pb.GeneratedMessage {
  factory RefreshPairingResponse({
    $core.String? pairExpires,
  }) {
    final result = RefreshPairingResponse._();
    if (pairExpires != null) result.pairExpires = pairExpires;
    return result;
  }

  RefreshPairingResponse._();

  factory RefreshPairingResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RefreshPairingResponse()..mergeFromBuffer(data, registry);
  factory RefreshPairingResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RefreshPairingResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RefreshPairingResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: RefreshPairingResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'pairExpires')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshPairingResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshPairingResponse copyWith(
          void Function(RefreshPairingResponse) updates) =>
      super.copyWith((message) => updates(message as RefreshPairingResponse))
          as RefreshPairingResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RefreshPairingResponse() / RefreshPairingResponse.new instead')
  static RefreshPairingResponse create() => RefreshPairingResponse._();
  static $pb.GeneratedMessage $_createMessage() => RefreshPairingResponse._();
  @$core.override
  RefreshPairingResponse createEmptyInstance() => RefreshPairingResponse._();
  @$core.pragma('dart2js:noInline')
  static RefreshPairingResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RefreshPairingResponse>(
          RefreshPairingResponse.$_createMessage);
  static RefreshPairingResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get pairExpires => $_getSZ(0);
  @$pb.TagNumber(1)
  set pairExpires($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPairExpires() => $_has(0);
  @$pb.TagNumber(1)
  void clearPairExpires() => $_clearField(1);
}

class AckCommandRequest extends $pb.GeneratedMessage {
  factory AckCommandRequest({
    $core.String? installId,
    $core.String? commandId,
    $core.String? status,
    $core.String? resultJson,
    $core.List<$core.int>? sig,
  }) {
    final result = AckCommandRequest._();
    if (installId != null) result.installId = installId;
    if (commandId != null) result.commandId = commandId;
    if (status != null) result.status = status;
    if (resultJson != null) result.resultJson = resultJson;
    if (sig != null) result.sig = sig;
    return result;
  }

  AckCommandRequest._();

  factory AckCommandRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AckCommandRequest()..mergeFromBuffer(data, registry);
  factory AckCommandRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AckCommandRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AckCommandRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: AckCommandRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'installId')
    ..aOS(2, _omitFieldNames ? '' : 'commandId')
    ..aOS(3, _omitFieldNames ? '' : 'status')
    ..aOS(4, _omitFieldNames ? '' : 'resultJson')
    ..a<$core.List<$core.int>>(
        5, _omitFieldNames ? '' : 'sig', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AckCommandRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AckCommandRequest copyWith(void Function(AckCommandRequest) updates) =>
      super.copyWith((message) => updates(message as AckCommandRequest))
          as AckCommandRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AckCommandRequest() / AckCommandRequest.new instead')
  static AckCommandRequest create() => AckCommandRequest._();
  static $pb.GeneratedMessage $_createMessage() => AckCommandRequest._();
  @$core.override
  AckCommandRequest createEmptyInstance() => AckCommandRequest._();
  @$core.pragma('dart2js:noInline')
  static AckCommandRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AckCommandRequest>(
          AckCommandRequest.$_createMessage);
  static AckCommandRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get installId => $_getSZ(0);
  @$pb.TagNumber(1)
  set installId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasInstallId() => $_has(0);
  @$pb.TagNumber(1)
  void clearInstallId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get commandId => $_getSZ(1);
  @$pb.TagNumber(2)
  set commandId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCommandId() => $_has(1);
  @$pb.TagNumber(2)
  void clearCommandId() => $_clearField(2);

  /// applied | refused
  @$pb.TagNumber(3)
  $core.String get status => $_getSZ(2);
  @$pb.TagNumber(3)
  set status($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStatus() => $_has(2);
  @$pb.TagNumber(3)
  void clearStatus() => $_clearField(3);

  /// a JSON object of at most 4096 bytes, signed exactly as sent
  @$pb.TagNumber(4)
  $core.String get resultJson => $_getSZ(3);
  @$pb.TagNumber(4)
  set resultJson($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasResultJson() => $_has(3);
  @$pb.TagNumber(4)
  void clearResultJson() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.List<$core.int> get sig => $_getN(4);
  @$pb.TagNumber(5)
  set sig($core.List<$core.int> value) => $_setBytes(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSig() => $_has(4);
  @$pb.TagNumber(5)
  void clearSig() => $_clearField(5);
}

class AckCommandResponse extends $pb.GeneratedMessage {
  factory AckCommandResponse() => AckCommandResponse._();

  AckCommandResponse._();

  factory AckCommandResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AckCommandResponse()..mergeFromBuffer(data, registry);
  factory AckCommandResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AckCommandResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AckCommandResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: AckCommandResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AckCommandResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AckCommandResponse copyWith(void Function(AckCommandResponse) updates) =>
      super.copyWith((message) => updates(message as AckCommandResponse))
          as AckCommandResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AckCommandResponse() / AckCommandResponse.new instead')
  static AckCommandResponse create() => AckCommandResponse._();
  static $pb.GeneratedMessage $_createMessage() => AckCommandResponse._();
  @$core.override
  AckCommandResponse createEmptyInstance() => AckCommandResponse._();
  @$core.pragma('dart2js:noInline')
  static AckCommandResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AckCommandResponse>(
          AckCommandResponse.$_createMessage);
  static AckCommandResponse? _defaultInstance;
}

class RequestPaymentReleaseRequest extends $pb.GeneratedMessage {
  factory RequestPaymentReleaseRequest({
    $core.String? installId,
    $core.List<$core.int>? releaseHash,
    $fixnum.Int64? ts,
    $core.List<$core.int>? sig,
  }) {
    final result = RequestPaymentReleaseRequest._();
    if (installId != null) result.installId = installId;
    if (releaseHash != null) result.releaseHash = releaseHash;
    if (ts != null) result.ts = ts;
    if (sig != null) result.sig = sig;
    return result;
  }

  RequestPaymentReleaseRequest._();

  factory RequestPaymentReleaseRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestPaymentReleaseRequest()..mergeFromBuffer(data, registry);
  factory RequestPaymentReleaseRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestPaymentReleaseRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestPaymentReleaseRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: RequestPaymentReleaseRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'installId')
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'releaseHash', $pb.PbFieldType.OY)
    ..aInt64(3, _omitFieldNames ? '' : 'ts')
    ..a<$core.List<$core.int>>(
        4, _omitFieldNames ? '' : 'sig', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestPaymentReleaseRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestPaymentReleaseRequest copyWith(
          void Function(RequestPaymentReleaseRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RequestPaymentReleaseRequest))
          as RequestPaymentReleaseRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RequestPaymentReleaseRequest() / RequestPaymentReleaseRequest.new instead')
  static RequestPaymentReleaseRequest create() =>
      RequestPaymentReleaseRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      RequestPaymentReleaseRequest._();
  @$core.override
  RequestPaymentReleaseRequest createEmptyInstance() =>
      RequestPaymentReleaseRequest._();
  @$core.pragma('dart2js:noInline')
  static RequestPaymentReleaseRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestPaymentReleaseRequest>(
          RequestPaymentReleaseRequest.$_createMessage);
  static RequestPaymentReleaseRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get installId => $_getSZ(0);
  @$pb.TagNumber(1)
  set installId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasInstallId() => $_has(0);
  @$pb.TagNumber(1)
  void clearInstallId() => $_clearField(1);

  /// sha256("ibirapay-release-v1\n" || install_id || code); the code stays on the till
  @$pb.TagNumber(2)
  $core.List<$core.int> get releaseHash => $_getN(1);
  @$pb.TagNumber(2)
  set releaseHash($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReleaseHash() => $_has(1);
  @$pb.TagNumber(2)
  void clearReleaseHash() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get ts => $_getI64(2);
  @$pb.TagNumber(3)
  set ts($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTs() => $_has(2);
  @$pb.TagNumber(3)
  void clearTs() => $_clearField(3);

  /// Ed25519 by the installation's device key over `release_message` (identity.rs)
  @$pb.TagNumber(4)
  $core.List<$core.int> get sig => $_getN(3);
  @$pb.TagNumber(4)
  set sig($core.List<$core.int> value) => $_setBytes(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSig() => $_has(3);
  @$pb.TagNumber(4)
  void clearSig() => $_clearField(4);
}

class RequestPaymentReleaseResponse extends $pb.GeneratedMessage {
  factory RequestPaymentReleaseResponse({
    $core.String? expiresAt,
  }) {
    final result = RequestPaymentReleaseResponse._();
    if (expiresAt != null) result.expiresAt = expiresAt;
    return result;
  }

  RequestPaymentReleaseResponse._();

  factory RequestPaymentReleaseResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestPaymentReleaseResponse()..mergeFromBuffer(data, registry);
  factory RequestPaymentReleaseResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestPaymentReleaseResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestPaymentReleaseResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: RequestPaymentReleaseResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'expiresAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestPaymentReleaseResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestPaymentReleaseResponse copyWith(
          void Function(RequestPaymentReleaseResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RequestPaymentReleaseResponse))
          as RequestPaymentReleaseResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RequestPaymentReleaseResponse() / RequestPaymentReleaseResponse.new instead')
  static RequestPaymentReleaseResponse create() =>
      RequestPaymentReleaseResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RequestPaymentReleaseResponse._();
  @$core.override
  RequestPaymentReleaseResponse createEmptyInstance() =>
      RequestPaymentReleaseResponse._();
  @$core.pragma('dart2js:noInline')
  static RequestPaymentReleaseResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestPaymentReleaseResponse>(
          RequestPaymentReleaseResponse.$_createMessage);
  static RequestPaymentReleaseResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get expiresAt => $_getSZ(0);
  @$pb.TagNumber(1)
  set expiresAt($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasExpiresAt() => $_has(0);
  @$pb.TagNumber(1)
  void clearExpiresAt() => $_clearField(1);
}

/// amount_in_cents: the exact BRL the customer will pay in Pix (1 to 1000000000 = R$ 0,01 to R$ 10.000.000).
/// payer_name and payer_tax_number (CPF or CNPJ, digits only) are REQUIRED by Eulen on every Pix.
/// depix_address: the shop's own Liquid address (lq1...), configured on the till by the store owner. It must
/// equal the address ops set for the shop (`pdv-relay key set-depix-address`), which happens BEFORE the shop's
/// first deposit: a till can neither establish the address nor move it (11-17 review), and a deposit that
/// arrives with no address set, or a different one, is refused. A changed pin never breaks a replay: a QR
/// already created keeps being returned under the idem_key it was created with.
/// Idempotent by (shop, idem_key): the same idem_key with the same amount/payer/address answers with the
/// same qr id; with any of them different it answers ALREADY_EXISTS (that key belongs to another sale).
/// idem_key must be UNIQUE IN THE SHOP — tills prefix it with their install id, because every till of a
/// shop shares one namespace and the relay cannot tell the tills apart (the key only fixes the shop).
/// A shop whose DePix deposits follow a receiving CHAIN (relay migration 0031) sends an EMPTY depix_address and
/// is served one new address per order — never a reused one — in the response. The order the address is named
/// for is this request's own idem_key. A till that still sends an address is refused rather than served with an
/// address it never derived.
class CreateDepixDepositRequest extends $pb.GeneratedMessage {
  factory CreateDepixDepositRequest({
    $core.String? idemKey,
    $fixnum.Int64? amountInCents,
    $core.String? payerName,
    $core.String? payerTaxNumber,
    $core.String? depixAddress,
  }) {
    final result = CreateDepixDepositRequest._();
    if (idemKey != null) result.idemKey = idemKey;
    if (amountInCents != null) result.amountInCents = amountInCents;
    if (payerName != null) result.payerName = payerName;
    if (payerTaxNumber != null) result.payerTaxNumber = payerTaxNumber;
    if (depixAddress != null) result.depixAddress = depixAddress;
    return result;
  }

  CreateDepixDepositRequest._();

  factory CreateDepixDepositRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateDepixDepositRequest()..mergeFromBuffer(data, registry);
  factory CreateDepixDepositRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateDepixDepositRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateDepixDepositRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: CreateDepixDepositRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'idemKey')
    ..aInt64(2, _omitFieldNames ? '' : 'amountInCents')
    ..aOS(3, _omitFieldNames ? '' : 'payerName')
    ..aOS(4, _omitFieldNames ? '' : 'payerTaxNumber')
    ..aOS(5, _omitFieldNames ? '' : 'depixAddress')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateDepixDepositRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateDepixDepositRequest copyWith(
          void Function(CreateDepixDepositRequest) updates) =>
      super.copyWith((message) => updates(message as CreateDepixDepositRequest))
          as CreateDepixDepositRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateDepixDepositRequest() / CreateDepixDepositRequest.new instead')
  static CreateDepixDepositRequest create() => CreateDepixDepositRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateDepixDepositRequest._();
  @$core.override
  CreateDepixDepositRequest createEmptyInstance() =>
      CreateDepixDepositRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateDepixDepositRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateDepixDepositRequest>(
          CreateDepixDepositRequest.$_createMessage);
  static CreateDepixDepositRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get idemKey => $_getSZ(0);
  @$pb.TagNumber(1)
  set idemKey($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIdemKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearIdemKey() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get amountInCents => $_getI64(1);
  @$pb.TagNumber(2)
  set amountInCents($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAmountInCents() => $_has(1);
  @$pb.TagNumber(2)
  void clearAmountInCents() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get payerName => $_getSZ(2);
  @$pb.TagNumber(3)
  set payerName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPayerName() => $_has(2);
  @$pb.TagNumber(3)
  void clearPayerName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get payerTaxNumber => $_getSZ(3);
  @$pb.TagNumber(4)
  set payerTaxNumber($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPayerTaxNumber() => $_has(3);
  @$pb.TagNumber(4)
  void clearPayerTaxNumber() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get depixAddress => $_getSZ(4);
  @$pb.TagNumber(5)
  set depixAddress($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDepixAddress() => $_has(4);
  @$pb.TagNumber(5)
  void clearDepixAddress() => $_clearField(5);
}

class CreateDepixDepositResponse extends $pb.GeneratedMessage {
  factory CreateDepixDepositResponse({
    $core.String? qrId,
    $core.String? qrCopyPaste,
    $core.String? qrImageUrl,
    $core.String? expiresAt,
    $core.bool? duplicate,
    $core.String? depixAddress,
    $fixnum.Int64? chainIndex,
  }) {
    final result = CreateDepixDepositResponse._();
    if (qrId != null) result.qrId = qrId;
    if (qrCopyPaste != null) result.qrCopyPaste = qrCopyPaste;
    if (qrImageUrl != null) result.qrImageUrl = qrImageUrl;
    if (expiresAt != null) result.expiresAt = expiresAt;
    if (duplicate != null) result.duplicate = duplicate;
    if (depixAddress != null) result.depixAddress = depixAddress;
    if (chainIndex != null) result.chainIndex = chainIndex;
    return result;
  }

  CreateDepixDepositResponse._();

  factory CreateDepixDepositResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateDepixDepositResponse()..mergeFromBuffer(data, registry);
  factory CreateDepixDepositResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateDepixDepositResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateDepixDepositResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: CreateDepixDepositResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'qrId')
    ..aOS(2, _omitFieldNames ? '' : 'qrCopyPaste')
    ..aOS(3, _omitFieldNames ? '' : 'qrImageUrl')
    ..aOS(4, _omitFieldNames ? '' : 'expiresAt')
    ..aOB(5, _omitFieldNames ? '' : 'duplicate')
    ..aOS(6, _omitFieldNames ? '' : 'depixAddress')
    ..aInt64(7, _omitFieldNames ? '' : 'chainIndex')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateDepixDepositResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateDepixDepositResponse copyWith(
          void Function(CreateDepixDepositResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CreateDepixDepositResponse))
          as CreateDepixDepositResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateDepixDepositResponse() / CreateDepixDepositResponse.new instead')
  static CreateDepixDepositResponse create() => CreateDepixDepositResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateDepixDepositResponse._();
  @$core.override
  CreateDepixDepositResponse createEmptyInstance() =>
      CreateDepixDepositResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateDepixDepositResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateDepixDepositResponse>(
          CreateDepixDepositResponse.$_createMessage);
  static CreateDepixDepositResponse? _defaultInstance;

  /// Eulen's qr id: the only handle GetDepixDepositStatus takes
  @$pb.TagNumber(1)
  $core.String get qrId => $_getSZ(0);
  @$pb.TagNumber(1)
  set qrId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQrId() => $_has(0);
  @$pb.TagNumber(1)
  void clearQrId() => $_clearField(1);

  /// the Pix copia e cola: the till renders the QR from THIS when qr_image_url is empty
  @$pb.TagNumber(2)
  $core.String get qrCopyPaste => $_getSZ(1);
  @$pb.TagNumber(2)
  set qrCopyPaste($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQrCopyPaste() => $_has(1);
  @$pb.TagNumber(2)
  void clearQrCopyPaste() => $_clearField(2);

  /// may be empty: an image of the QR, if Eulen rendered one
  @$pb.TagNumber(3)
  $core.String get qrImageUrl => $_getSZ(2);
  @$pb.TagNumber(3)
  set qrImageUrl($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasQrImageUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearQrImageUrl() => $_clearField(3);

  /// RFC 3339: after this the QR is expired; the till stops accepting it
  @$pb.TagNumber(4)
  $core.String get expiresAt => $_getSZ(3);
  @$pb.TagNumber(4)
  set expiresAt($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasExpiresAt() => $_has(3);
  @$pb.TagNumber(4)
  void clearExpiresAt() => $_clearField(4);

  /// true when this answer repeats an earlier call's (the idem_key had been seen)
  @$pb.TagNumber(5)
  $core.bool get duplicate => $_getBF(4);
  @$pb.TagNumber(5)
  set duplicate($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDuplicate() => $_has(4);
  @$pb.TagNumber(5)
  void clearDuplicate() => $_clearField(5);

  /// The Liquid address THIS deposit was created for, always: the shop's pinned one, or the one the relay
  /// asked the allocator for this order. The till re-derives chain_index from the wallet it already holds and
  /// shows the QR only when it lands on THIS address — a mismatch is a state ("that address is not ours"),
  /// never a number. A replay answers the address the row was created with, so a chain that moved on since
  /// does not move an old QR.
  @$pb.TagNumber(6)
  $core.String get depixAddress => $_getSZ(5);
  @$pb.TagNumber(6)
  set depixAddress($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDepixAddress() => $_has(5);
  @$pb.TagNumber(6)
  void clearDepixAddress() => $_clearField(6);

  /// The receiving-chain index [depix_address] came from. 0 = none: this shop pins one address, or the deposit
  /// predates rotation (its address is then the one the request named, which is what the row was created with).
  @$pb.TagNumber(7)
  $fixnum.Int64 get chainIndex => $_getI64(6);
  @$pb.TagNumber(7)
  set chainIndex($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasChainIndex() => $_has(6);
  @$pb.TagNumber(7)
  void clearChainIndex() => $_clearField(7);
}

class GetDepixDepositStatusRequest extends $pb.GeneratedMessage {
  factory GetDepixDepositStatusRequest({
    $core.String? qrId,
  }) {
    final result = GetDepixDepositStatusRequest._();
    if (qrId != null) result.qrId = qrId;
    return result;
  }

  GetDepixDepositStatusRequest._();

  factory GetDepixDepositStatusRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDepixDepositStatusRequest()..mergeFromBuffer(data, registry);
  factory GetDepixDepositStatusRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDepixDepositStatusRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDepixDepositStatusRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: GetDepixDepositStatusRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'qrId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDepixDepositStatusRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDepixDepositStatusRequest copyWith(
          void Function(GetDepixDepositStatusRequest) updates) =>
      super.copyWith(
              (message) => updates(message as GetDepixDepositStatusRequest))
          as GetDepixDepositStatusRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetDepixDepositStatusRequest() / GetDepixDepositStatusRequest.new instead')
  static GetDepixDepositStatusRequest create() =>
      GetDepixDepositStatusRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetDepixDepositStatusRequest._();
  @$core.override
  GetDepixDepositStatusRequest createEmptyInstance() =>
      GetDepixDepositStatusRequest._();
  @$core.pragma('dart2js:noInline')
  static GetDepixDepositStatusRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetDepixDepositStatusRequest>(
          GetDepixDepositStatusRequest.$_createMessage);
  static GetDepixDepositStatusRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get qrId => $_getSZ(0);
  @$pb.TagNumber(1)
  set qrId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQrId() => $_has(0);
  @$pb.TagNumber(1)
  void clearQrId() => $_clearField(1);
}

class GetDepixDepositStatusResponse extends $pb.GeneratedMessage {
  factory GetDepixDepositStatusResponse({
    $core.String? status,
    $fixnum.Int64? valueInCents,
    $core.String? blockchainTxId,
    $core.String? rejectionReasons,
  }) {
    final result = GetDepixDepositStatusResponse._();
    if (status != null) result.status = status;
    if (valueInCents != null) result.valueInCents = valueInCents;
    if (blockchainTxId != null) result.blockchainTxId = blockchainTxId;
    if (rejectionReasons != null) result.rejectionReasons = rejectionReasons;
    return result;
  }

  GetDepixDepositStatusResponse._();

  factory GetDepixDepositStatusResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDepixDepositStatusResponse()..mergeFromBuffer(data, registry);
  factory GetDepixDepositStatusResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDepixDepositStatusResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDepixDepositStatusResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: GetDepixDepositStatusResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..aInt64(2, _omitFieldNames ? '' : 'valueInCents')
    ..aOS(3, _omitFieldNames ? '' : 'blockchainTxId')
    ..aOS(4, _omitFieldNames ? '' : 'rejectionReasons')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDepixDepositStatusResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDepixDepositStatusResponse copyWith(
          void Function(GetDepixDepositStatusResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetDepixDepositStatusResponse))
          as GetDepixDepositStatusResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetDepixDepositStatusResponse() / GetDepixDepositStatusResponse.new instead')
  static GetDepixDepositStatusResponse create() =>
      GetDepixDepositStatusResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetDepixDepositStatusResponse._();
  @$core.override
  GetDepixDepositStatusResponse createEmptyInstance() =>
      GetDepixDepositStatusResponse._();
  @$core.pragma('dart2js:noInline')
  static GetDepixDepositStatusResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetDepixDepositStatusResponse>(
          GetDepixDepositStatusResponse.$_createMessage);
  static GetDepixDepositStatusResponse? _defaultInstance;

  /// exactly Eulen's vocabulary: pending | under_review | approved | depix_sent | delayed |
  /// expired | refunded | canceled | error. The till maps approved/depix_sent to settled and
  /// expired/canceled/refunded to failed. EVERYTHING ELSE KEEPS THE ROW PENDING: under_review/delayed are
  /// review holds, and Eulen documents `error` as REVERSIBLE (a deposit in error has reached approved after
  /// a poll said error) — treating it as failed could start a second collection for a paid sale. Keep
  /// polling and show the operator a manual-review state; only the three words above close a sale.
  /// Unknown to an older till: keep pending (fail closed).
  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);

  /// what was actually paid into the QR, cents: the till credits ONLY an exact match of the sale
  @$pb.TagNumber(2)
  $fixnum.Int64 get valueInCents => $_getI64(1);
  @$pb.TagNumber(2)
  set valueInCents($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasValueInCents() => $_has(1);
  @$pb.TagNumber(2)
  void clearValueInCents() => $_clearField(2);

  /// set once depix_sent: the Liquid (or Spark/Arkade) txid the DePix landed with
  @$pb.TagNumber(3)
  $core.String get blockchainTxId => $_getSZ(2);
  @$pb.TagNumber(3)
  set blockchainTxId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBlockchainTxId() => $_has(2);
  @$pb.TagNumber(3)
  void clearBlockchainTxId() => $_clearField(3);

  /// present on under_review/refunded: Eulen's reason codes (PAST_DAILY_LIMIT, BLOCKED_USER,
  /// HIGH_VELOCITY, PAYER_MISMATCH), space separated
  @$pb.TagNumber(4)
  $core.String get rejectionReasons => $_getSZ(3);
  @$pb.TagNumber(4)
  set rejectionReasons($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRejectionReasons() => $_has(3);
  @$pb.TagNumber(4)
  void clearRejectionReasons() => $_clearField(4);
}

class GetDepixPaidStatesRequest extends $pb.GeneratedMessage {
  factory GetDepixPaidStatesRequest() => GetDepixPaidStatesRequest._();

  GetDepixPaidStatesRequest._();

  factory GetDepixPaidStatesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDepixPaidStatesRequest()..mergeFromBuffer(data, registry);
  factory GetDepixPaidStatesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDepixPaidStatesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDepixPaidStatesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: GetDepixPaidStatesRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDepixPaidStatesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDepixPaidStatesRequest copyWith(
          void Function(GetDepixPaidStatesRequest) updates) =>
      super.copyWith((message) => updates(message as GetDepixPaidStatesRequest))
          as GetDepixPaidStatesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetDepixPaidStatesRequest() / GetDepixPaidStatesRequest.new instead')
  static GetDepixPaidStatesRequest create() => GetDepixPaidStatesRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetDepixPaidStatesRequest._();
  @$core.override
  GetDepixPaidStatesRequest createEmptyInstance() =>
      GetDepixPaidStatesRequest._();
  @$core.pragma('dart2js:noInline')
  static GetDepixPaidStatesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetDepixPaidStatesRequest>(
          GetDepixPaidStatesRequest.$_createMessage);
  static GetDepixPaidStatesRequest? _defaultInstance;
}

class DepixPaidState extends $pb.GeneratedMessage {
  factory DepixPaidState({
    $core.String? qrId,
    $core.String? status,
    $fixnum.Int64? observedAtSecs,
  }) {
    final result = DepixPaidState._();
    if (qrId != null) result.qrId = qrId;
    if (status != null) result.status = status;
    if (observedAtSecs != null) result.observedAtSecs = observedAtSecs;
    return result;
  }

  DepixPaidState._();

  factory DepixPaidState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DepixPaidState()..mergeFromBuffer(data, registry);
  factory DepixPaidState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DepixPaidState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DepixPaidState',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: DepixPaidState.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'qrId')
    ..aOS(2, _omitFieldNames ? '' : 'status')
    ..aInt64(3, _omitFieldNames ? '' : 'observedAtSecs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DepixPaidState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DepixPaidState copyWith(void Function(DepixPaidState) updates) =>
      super.copyWith((message) => updates(message as DepixPaidState))
          as DepixPaidState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DepixPaidState() / DepixPaidState.new instead')
  static DepixPaidState create() => DepixPaidState._();
  static $pb.GeneratedMessage $_createMessage() => DepixPaidState._();
  @$core.override
  DepixPaidState createEmptyInstance() => DepixPaidState._();
  @$core.pragma('dart2js:noInline')
  static DepixPaidState getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DepixPaidState>(
          DepixPaidState.$_createMessage);
  static DepixPaidState? _defaultInstance;

  /// the same qr id CreateDepixDeposit returned (the till's payment ref carries it)
  @$pb.TagNumber(1)
  $core.String get qrId => $_getSZ(0);
  @$pb.TagNumber(1)
  set qrId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQrId() => $_has(0);
  @$pb.TagNumber(1)
  void clearQrId() => $_clearField(1);

  /// the reversal word Eulen ACTUALLY answered (always refunded or canceled here)
  @$pb.TagNumber(2)
  $core.String get status => $_getSZ(1);
  @$pb.TagNumber(2)
  set status($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatus() => $_clearField(2);

  /// when that word was observed, epoch seconds
  @$pb.TagNumber(3)
  $fixnum.Int64 get observedAtSecs => $_getI64(2);
  @$pb.TagNumber(3)
  set observedAtSecs($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasObservedAtSecs() => $_has(2);
  @$pb.TagNumber(3)
  void clearObservedAtSecs() => $_clearField(3);
}

class GetDepixPaidStatesResponse extends $pb.GeneratedMessage {
  factory GetDepixPaidStatesResponse({
    $core.Iterable<DepixPaidState>? states,
    $fixnum.Int64? snapshotRev,
  }) {
    final result = GetDepixPaidStatesResponse._();
    if (states != null) result.states.addAll(states);
    if (snapshotRev != null) result.snapshotRev = snapshotRev;
    return result;
  }

  GetDepixPaidStatesResponse._();

  factory GetDepixPaidStatesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDepixPaidStatesResponse()..mergeFromBuffer(data, registry);
  factory GetDepixPaidStatesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDepixPaidStatesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDepixPaidStatesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: GetDepixPaidStatesResponse.$_createMessage)
    ..pPM<DepixPaidState>(1, _omitFieldNames ? '' : 'states',
        subBuilder: DepixPaidState.$_createMessage)
    ..aInt64(2, _omitFieldNames ? '' : 'snapshotRev')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDepixPaidStatesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDepixPaidStatesResponse copyWith(
          void Function(GetDepixPaidStatesResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetDepixPaidStatesResponse))
          as GetDepixPaidStatesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetDepixPaidStatesResponse() / GetDepixPaidStatesResponse.new instead')
  static GetDepixPaidStatesResponse create() => GetDepixPaidStatesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetDepixPaidStatesResponse._();
  @$core.override
  GetDepixPaidStatesResponse createEmptyInstance() =>
      GetDepixPaidStatesResponse._();
  @$core.pragma('dart2js:noInline')
  static GetDepixPaidStatesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetDepixPaidStatesResponse>(
          GetDepixPaidStatesResponse.$_createMessage);
  static GetDepixPaidStatesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<DepixPaidState> get states => $_getList(0);

  /// The order THIS list was taken in: a strictly increasing token from the database itself, read
  /// with the rows in one snapshot. ABSENCE is a word ("not reversed"), so a stale snapshot applied
  /// after a fresh one would unsay it: the till keeps the highest revision it has applied and
  /// IGNORES any response whose revision is not greater. An empty list with a newer revision is the
  /// word; an older revision is silence, and changes nothing.
  @$pb.TagNumber(2)
  $fixnum.Int64 get snapshotRev => $_getI64(1);
  @$pb.TagNumber(2)
  set snapshotRev($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSnapshotRev() => $_has(1);
  @$pb.TagNumber(2)
  void clearSnapshotRev() => $_clearField(2);
}

class EnrollRequest extends $pb.GeneratedMessage {
  factory EnrollRequest({
    $core.String? code,
    $core.String? installId,
    $core.List<$core.int>? signPub,
    $core.List<$core.int>? sealPub,
    $core.String? serial,
    $fixnum.Int64? ts,
    $core.List<$core.int>? sig,
    $core.bool? replacing,
  }) {
    final result = EnrollRequest._();
    if (code != null) result.code = code;
    if (installId != null) result.installId = installId;
    if (signPub != null) result.signPub = signPub;
    if (sealPub != null) result.sealPub = sealPub;
    if (serial != null) result.serial = serial;
    if (ts != null) result.ts = ts;
    if (sig != null) result.sig = sig;
    if (replacing != null) result.replacing = replacing;
    return result;
  }

  EnrollRequest._();

  factory EnrollRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnrollRequest()..mergeFromBuffer(data, registry);
  factory EnrollRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnrollRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EnrollRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: EnrollRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'installId')
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'signPub', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        4, _omitFieldNames ? '' : 'sealPub', $pb.PbFieldType.OY)
    ..aOS(5, _omitFieldNames ? '' : 'serial')
    ..aInt64(6, _omitFieldNames ? '' : 'ts')
    ..a<$core.List<$core.int>>(
        7, _omitFieldNames ? '' : 'sig', $pb.PbFieldType.OY)
    ..aOB(8, _omitFieldNames ? '' : 'replacing')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnrollRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnrollRequest copyWith(void Function(EnrollRequest) updates) =>
      super.copyWith((message) => updates(message as EnrollRequest))
          as EnrollRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EnrollRequest() / EnrollRequest.new instead')
  static EnrollRequest create() => EnrollRequest._();
  static $pb.GeneratedMessage $_createMessage() => EnrollRequest._();
  @$core.override
  EnrollRequest createEmptyInstance() => EnrollRequest._();
  @$core.pragma('dart2js:noInline')
  static EnrollRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EnrollRequest>(
          EnrollRequest.$_createMessage);
  static EnrollRequest? _defaultInstance;

  /// as typed; the relay forgives case, spaces, hyphens and look-alike letters
  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get installId => $_getSZ(1);
  @$pb.TagNumber(2)
  set installId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasInstallId() => $_has(1);
  @$pb.TagNumber(2)
  void clearInstallId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get signPub => $_getN(2);
  @$pb.TagNumber(3)
  set signPub($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSignPub() => $_has(2);
  @$pb.TagNumber(3)
  void clearSignPub() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.List<$core.int> get sealPub => $_getN(3);
  @$pb.TagNumber(4)
  set sealPub($core.List<$core.int> value) => $_setBytes(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSealPub() => $_has(3);
  @$pb.TagNumber(4)
  void clearSealPub() => $_clearField(4);

  /// what the device calls itself (information only, at most 80 characters)
  @$pb.TagNumber(5)
  $core.String get serial => $_getSZ(4);
  @$pb.TagNumber(5)
  set serial($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSerial() => $_has(4);
  @$pb.TagNumber(5)
  void clearSerial() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get ts => $_getI64(5);
  @$pb.TagNumber(6)
  set ts($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTs() => $_has(5);
  @$pb.TagNumber(6)
  void clearTs() => $_clearField(6);

  /// Ed25519 by sign_pub over enroll_message (identity of the code, the installation, both keys, the serial and ts)
  @$pb.TagNumber(7)
  $core.List<$core.int> get sig => $_getN(6);
  @$pb.TagNumber(7)
  set sig($core.List<$core.int> value) => $_setBytes(6, value);
  @$pb.TagNumber(7)
  $core.bool hasSig() => $_has(6);
  @$pb.TagNumber(7)
  void clearSig() => $_clearField(7);

  /// The device already has a relay key and means to REPLACE it. The relay refuses a mismatch with the activation (a code made for
  /// another device, or a replacement code on a device that has no key) BEFORE the code is spent.
  @$pb.TagNumber(8)
  $core.bool get replacing => $_getBF(7);
  @$pb.TagNumber(8)
  set replacing($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasReplacing() => $_has(7);
  @$pb.TagNumber(8)
  void clearReplacing() => $_clearField(8);
}

class EnrollResponse extends $pb.GeneratedMessage {
  factory EnrollResponse({
    $core.String? shopId,
    $core.String? shopLabel,
    $core.String? terminalLabel,
    $core.String? keyId,
    $core.String? scope,
    $core.List<$core.int>? sealedKey,
  }) {
    final result = EnrollResponse._();
    if (shopId != null) result.shopId = shopId;
    if (shopLabel != null) result.shopLabel = shopLabel;
    if (terminalLabel != null) result.terminalLabel = terminalLabel;
    if (keyId != null) result.keyId = keyId;
    if (scope != null) result.scope = scope;
    if (sealedKey != null) result.sealedKey = sealedKey;
    return result;
  }

  EnrollResponse._();

  factory EnrollResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnrollResponse()..mergeFromBuffer(data, registry);
  factory EnrollResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnrollResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EnrollResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'ibirapay.pdv.v1'),
      createEmptyInstance: EnrollResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'shopId')
    ..aOS(2, _omitFieldNames ? '' : 'shopLabel')
    ..aOS(3, _omitFieldNames ? '' : 'terminalLabel')
    ..aOS(4, _omitFieldNames ? '' : 'keyId')
    ..aOS(5, _omitFieldNames ? '' : 'scope')
    ..a<$core.List<$core.int>>(
        6, _omitFieldNames ? '' : 'sealedKey', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnrollResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnrollResponse copyWith(void Function(EnrollResponse) updates) =>
      super.copyWith((message) => updates(message as EnrollResponse))
          as EnrollResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EnrollResponse() / EnrollResponse.new instead')
  static EnrollResponse create() => EnrollResponse._();
  static $pb.GeneratedMessage $_createMessage() => EnrollResponse._();
  @$core.override
  EnrollResponse createEmptyInstance() => EnrollResponse._();
  @$core.pragma('dart2js:noInline')
  static EnrollResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EnrollResponse>(
          EnrollResponse.$_createMessage);
  static EnrollResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get shopId => $_getSZ(0);
  @$pb.TagNumber(1)
  set shopId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasShopId() => $_has(0);
  @$pb.TagNumber(1)
  void clearShopId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get shopLabel => $_getSZ(1);
  @$pb.TagNumber(2)
  set shopLabel($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasShopLabel() => $_has(1);
  @$pb.TagNumber(2)
  void clearShopLabel() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get terminalLabel => $_getSZ(2);
  @$pb.TagNumber(3)
  set terminalLabel($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTerminalLabel() => $_has(2);
  @$pb.TagNumber(3)
  void clearTerminalLabel() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get keyId => $_getSZ(3);
  @$pb.TagNumber(4)
  set keyId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasKeyId() => $_has(3);
  @$pb.TagNumber(4)
  void clearKeyId() => $_clearField(4);

  /// full | sync: a sync key cannot create or watch payments
  @$pb.TagNumber(5)
  $core.String get scope => $_getSZ(4);
  @$pb.TagNumber(5)
  set scope($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasScope() => $_has(4);
  @$pb.TagNumber(5)
  void clearScope() => $_clearField(5);

  /// ephemeral X25519 public (32) || nonce (12) || ChaCha20-Poly1305 ciphertext of the API key; see enroll.rs for the derivation
  @$pb.TagNumber(6)
  $core.List<$core.int> get sealedKey => $_getN(5);
  @$pb.TagNumber(6)
  set sealedKey($core.List<$core.int> value) => $_setBytes(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSealedKey() => $_has(5);
  @$pb.TagNumber(6)
  void clearSealedKey() => $_clearField(6);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
