import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/stablecoin.dart';

const token = '0x1111111111111111111111111111111111111111';
const shop = '0x2222222222222222222222222222222222222222';
const other = '0x3333333333333333333333333333333333333333';
const tx = '0xabababababababababababababababababababababababababababababababab';
const transferTopic = '0xddf252ad1be2c89b69c2b068fc378daa952ba7f163c4a11628f55a4df523b3ef';

String addressTopic(String address) => '0x${address.substring(2).padLeft(64, '0')}';
String word(BigInt value) => '0x${value.toRadixString(16).padLeft(64, '0')}';

Map<String, dynamic> transferLog({
  required String tokenAddress,
  required String recipient,
  required int index,
  required BigInt value,
  bool removed = false,
}) => {
  'address': tokenAddress,
  'topics': [transferTopic, addressTopic('0x5aaeb6053f3e94c9b9a09f33669435e7ef1beaed'), addressTopic(recipient)],
  'data': word(value),
  'logIndex': '0x${index.toRadixString(16)}',
  'blockNumber': '0x64',
  'blockHash': '0xcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcd',
  'transactionHash': tx,
  'removed': removed,
};

void main() {
  test('rate JSON is floored to 1e-6 (never in the customer\'s favour)', () {
    const payload = '{"usdt_in_brl":5.0576,"usdc_in_brl":5.064073727999999,"cache_age_seconds":38}';
    expect(parseUsdBrlE6(payload, 'usdt_in_brl'), 5057600);
    expect(parseUsdBrlE6(payload, 'usdc_in_brl'), 5064073);
    expect(parseUsdBrlE6('{"usdt_in_brl":1.2345675,"cache_age_seconds":0}', 'usdt_in_brl'), 1234567);
  });

  test('stale and invalid rates are rejected', () {
    expect(
      () => parseUsdBrlE6('{"usdt_in_brl":5,"cache_age_seconds":901}', 'usdt_in_brl'),
      throwsA(isA<StableError>().having((error) => error.message, 'message', 'cotação desatualizada')),
    );
    expect(() => parseUsdBrlE6('{"usdt_in_brl":0,"cache_age_seconds":1}', 'usdt_in_brl'), throwsA(isA<StableError>()));
  });

  test('token unit conversion favors the shop at both rounding boundaries', () {
    expect(unitsFor(1000, 5057600), BigInt.from(1977223));
    expect(centsFor(BigInt.from(1977223), 5057600), 1000);
    expect(centsFor(BigInt.from(1977222), 5057600), 999);
  });

  test('generic CREATE2 matches EIP-1014 example 0', () {
    expect(
      create2Address(
        factory: '0x0000000000000000000000000000000000000000',
        salt: Uint8List(32),
        initCode: Uint8List(1),
      ),
      '0x4D1A2e2bB4F88F0250f26Ffff098B0b30B26BF38',
    );
  });

  test('forwarder address matches the contracts repo worked example (BitGo clone via splitter)', () {
    expect(
      forwarderAddress(
        factory: '0x1111111111111111111111111111111111111111',
        implementation: '0x2222222222222222222222222222222222222222',
        splitter: '0x5555555555555555555555555555555555555555',
        token: '0x3333333333333333333333333333333333333333',
        shop: '0x4444444444444444444444444444444444444444',
        chargeId: Uint8List(32)..setRange(30, 32, [0x04, 0xd2]), // 1234
        fee: BigInt.from(250000),
      ),
      '0xB14498166E7A13EA75C229194851C63e1b6C4393',
    );
  });

  test('receipt returns both USDT0 transfers to the shop and ignores unrelated logs', () {
    final receipt = {
      'status': '0x1',
      'transactionHash': tx,
      'blockNumber': '0x64',
      'blockHash': '0xcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcd',
      'logs': [
        transferLog(tokenAddress: token.toUpperCase(), recipient: shop, index: 1, value: BigInt.from(1500000)),
        transferLog(tokenAddress: token, recipient: other, index: 2, value: BigInt.from(2000000)),
        transferLog(
          tokenAddress: '0x4444444444444444444444444444444444444444',
          recipient: shop,
          index: 3,
          value: BigInt.one,
        ),
        transferLog(tokenAddress: token, recipient: shop, index: 4, value: BigInt.from(750000)),
        transferLog(tokenAddress: token, recipient: shop, index: 5, value: BigInt.one, removed: true),
      ],
    };
    final transfers = verifiedTransfers(jsonEncode(receipt), txHash: tx, rpcChainId: 137, token: token, to: shop);
    expect(transfers, hasLength(2));
    expect(transfers.map((transfer) => transfer.value), [BigInt.from(1500000), BigInt.from(750000)]);
    expect(transfers.map((transfer) => transfer.logIndex), [1, 4]);
    expect(transfers.first.blockNumber, 100);
    expect(transfers.first.blockHash, '0xcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcd');
    expect(transfers.first.txHash, tx);
    expect(transfers.first.from, '0x5aAeb6053F3E94C9b9A09f33669435E7Ef1BeAed');
  });

  test('receipt from another chain, for another tx, or with a bad hash is rejected', () {
    final receipt = jsonEncode({
      'status': '0x1',
      'transactionHash': tx,
      'blockNumber': '0x64',
      'blockHash': '0x${'cd' * 32}',
      'logs': [transferLog(tokenAddress: token, recipient: shop, index: 1, value: BigInt.from(1500000))],
    });
    Matcher fails(String message) => throwsA(isA<StableError>().having((e) => e.message, 'message', message));
    expect(
      () => verifiedTransfers(receipt, txHash: tx, rpcChainId: 80002, token: token, to: shop),
      fails('rede errada'),
    );
    final otherTx = '0x${'ef' * 32}';
    expect(
      () => verifiedTransfers(receipt, txHash: otherTx, rpcChainId: 137, token: token, to: shop),
      fails('recibo inválido'),
    );
    expect(
      () => verifiedTransfers(receipt, txHash: '0xtx', rpcChainId: 137, token: token, to: shop),
      fails('hash inválido'),
    );
    // the same tx asked in upper case maps to ONE lowercase hash, so dedup by (txHash, logIndex) holds
    final upper = '0x${tx.substring(2).toUpperCase()}';
    expect(verifiedTransfers(receipt, txHash: upper, rpcChainId: 137, token: token, to: shop).single.txHash, tx);
    // a node that answers in upper case still yields the canonical lowercase hash
    final shouting = receipt.replaceAll(tx.substring(2), tx.substring(2).toUpperCase());
    expect(verifiedTransfers(shouting, txHash: tx, rpcChainId: 137, token: token, to: shop).single.txHash, tx);
  });

  test('rate with a duplicated key, out of the BRL band, or a zero sale fails closed', () {
    // jsonDecode keeps the LAST duplicate; the value validated is the value charged
    expect(parseUsdBrlE6('{"usdt_in_brl":99,"usdt_in_brl":5.1,"cache_age_seconds":1}', 'usdt_in_brl'), 5100000);
    expect(
      () => parseUsdBrlE6('{"usdt_in_brl":100,"cache_age_seconds":1}', 'usdt_in_brl'),
      throwsA(isA<StableError>()),
    );
    expect(
      () => parseUsdBrlE6('{"usdt_in_brl":0.01,"cache_age_seconds":1}', 'usdt_in_brl'),
      throwsA(isA<StableError>()),
    );
    expect(() => unitsFor(0, 5057600), throwsA(isA<StableError>()));
  });

  test('failed receipt is rejected', () {
    expect(
      () => verifiedTransfers('{"status":"0x0","logs":[]}', txHash: tx, rpcChainId: 137, token: token, to: shop),
      throwsA(isA<StableError>().having((error) => error.message, 'message', 'transação falhou')),
    );
  });

  test('finality compares the inclusion block with the finalized head', () {
    expect(isFinal(100, 100), isTrue);
    expect(isFinal(101, 100), isFalse);
  });
}
