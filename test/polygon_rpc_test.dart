import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/db.dart';
import 'package:ibirapay_pdv/stable_feed.dart';
import 'package:ibirapay_pdv/stablecoin.dart';

/// PolygonRpc against a local stand-in for the IBIRAPAY relay (rpc.pagcoin.org): its contract is HTTP 200 = the
/// node's own answer (a JSON-RPC error inside is definitive), 400/429/502 = the relay is not serving the call.
/// The till has ONE endpoint and never asks another host.
void main() {
  late HttpServer server;
  late PolygonRpc rpc;
  var replies = <(int, String)>[]; // scripted answers, in order; the last one repeats
  var requests = <Map<String, dynamic>>[];

  const usdt = '0xc2132D05D31c914a87C6611C10748AEb04B58e8F';
  const shop = '0x52908400098527886E0F7030069857D2E4169EE7';
  String ok(Object result) => jsonEncode({'jsonrpc': '2.0', 'id': 1, 'result': result});

  setUp(() async {
    replies = [(200, ok('0x89'))];
    requests = [];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      requests.add(jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>);
      final (status, body) = replies[requests.length > replies.length ? replies.length - 1 : requests.length - 1];
      req.response
        ..statusCode = status
        ..headers.set('retry-after', '1')
        ..write(body);
      await req.response.close();
    });
    rpc = PolygonRpc('http://127.0.0.1:${server.port}/api/rpc/polygon');
  });

  tearDown(() async {
    rpc.close();
    await server.close(force: true);
  });

  Future<String> failure(Future<Object?> call) async {
    try {
      await call;
    } on StableError catch (e) {
      return e.message;
    }
    fail('expected a StableError');
  }

  test('a 200 answer is the node\'s: the chain id is read from it', () async {
    expect(await rpc.chainId(), 137);
    expect(requests.single['method'], 'eth_chainId');
  });

  test('a JSON-RPC error inside a 200 is definitive: not retried, its code named, its text never echoed', () async {
    replies = [(200, jsonEncode({'jsonrpc': '2.0', 'id': 1, 'error': {'code': -32000, 'message': 'nonce too low https://k/SECRETKEY'}}))];
    final msg = await failure(rpc.chainId());
    expect(requests, hasLength(1));
    expect(msg, contains('erro em eth_chainId (código -32000)'));
    expect(msg, isNot(contains('SECRETKEY')));
  });

  test('the relay refusing a call (400) names its code and is not retried', () async {
    replies = [(400, jsonEncode({'jsonrpc': '2.0', 'id': 1, 'error': {'code': -32601, 'message': 'LOGS_RANGE'}}))];
    final msg = await failure(rpc.chainId());
    expect(requests, hasLength(1));
    expect(msg, contains('respondeu 400 (LOGS_RANGE)'));
  });

  test('a refusal body that is not a plain code never reaches the message', () async {
    replies = [(400, jsonEncode({'error': {'message': 'denied for https://x/KEY123 token'}}))];
    final msg = await failure(rpc.chainId());
    expect(msg, 'RPC Polygon respondeu 400');
    expect(relayCode('error code: 502'), '');
    expect(relayCode('[1]'), '');
    expect(relayCode(jsonEncode({'error': 'LOGS_RANGE'})), '', reason: 'the code lives in error.message');
    expect(relayCode(jsonEncode({'error': {'message': 'lower_case'}})), '');
    expect(relayCode(jsonEncode({'error': {'message': 'A' * 41}})), '');
    expect(relayCode(jsonEncode({'error': {'message': 'RPC_UPSTREAM_400'}})), ' (RPC_UPSTREAM_400)');
  });

  test('a 502 from the edge (plain text) is an error with its status and is not retried', () async {
    replies = [(502, 'error code: 502')];
    final msg = await failure(rpc.chainId());
    expect(requests, hasLength(1));
    expect(msg, 'RPC Polygon respondeu 502');
  });

  test('a rate limit (429) is waited out and the same relay answers on the next try', () async {
    replies = [(429, 'slow down'), (200, ok('0x89'))];
    expect(await rpc.chainId(), 137);
    expect(requests, hasLength(2));
  });

  test('a rate limit that never lifts stops after $rpcAttempts tries and says 429', () async {
    replies = [(429, 'slow down')];
    final msg = await failure(rpc.chainId());
    expect(requests, hasLength(rpcAttempts));
    expect(msg, contains('429'));
  });

  test('a dead relay is an error that names neither host nor port', () async {
    final port = server.port;
    final dead = PolygonRpc('http://127.0.0.1:$port/api/rpc/polygon');
    await server.close(force: true);
    final msg = await failure(dead.chainId());
    dead.close();
    expect(msg, startsWith('RPC Polygon indisponível'));
    expect(msg, isNot(contains('127.0.0.1')));
    expect(msg, isNot(contains('$port')));
  });

  test('the Transfer-log scan goes out in 2000-block windows pinned to the token and the recipient', () async {
    replies = [(200, ok(<Object>[]))];
    expect(await rpc.transferLogs(usdt, shop, 0, 4500), isEmpty);
    expect(requests, hasLength(3));
    final windows = [for (final r in requests) ((r['params'] as List).single as Map)];
    expect([for (final w in windows) (w['fromBlock'], w['toBlock'])], [('0x0', '0x7cf'), ('0x7d0', '0xf9f'), ('0xfa0', '0x1194')]);
    for (final w in windows) {
      expect(w['address'], usdt);
      final t = w['topics'] as List;
      expect(t, hasLength(3));
      expect(t[0], '0xddf252ad1be2c89b69c2b068fc378daa952ba7f163c4a11628f55a4df523b3ef');
      expect(t[1], isNull);
      expect(t[2], '0x000000000000000000000000${shop.substring(2).toLowerCase()}');
    }
  });

  test('plain http is accepted only to this machine', () {
    expect(() => PolygonRpc('http://polygon.example/rpc'), throwsA(isA<StableError>()));
    expect(() => PolygonRpc('ftp://127.0.0.1/rpc'), throwsA(isA<StableError>()));
    expect(() => PolygonRpc('https:///rpc'), throwsA(isA<StableError>()));
    PolygonRpc('https://rpc.pagcoin.org/api/rpc/polygon').close();
    PolygonRpc('http://localhost:1/rpc').close();
  });

  group('the endpoint setting', () {
    late AppDb db;
    setUp(() => db = AppDb(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('unset = the relay, and one endpoint is enough', () async {
      expect(await polygonNodes(db), ['https://rpc.pagcoin.org/api/rpc/polygon']);
      expect(defaultPolygonRpcs, 'https://rpc.pagcoin.org/api/rpc/polygon');
    });

    test('a till still holding the old public pair moves to the relay', () async {
      await db.setSetting('polygon.rpc', 'https://polygon.drpc.org,https://polygon.gateway.tenderly.co');
      expect(await polygonNodes(db), ['https://rpc.pagcoin.org/api/rpc/polygon']);
    });

    test('any other stored value is the operator\'s choice and stays', () async {
      await db.setSetting('polygon.rpc', 'https://a.example/x, https://b.example/y');
      expect(await polygonNodes(db), ['https://a.example/x', 'https://b.example/y']);
      await db.setSetting('polygon.rpc', 'https://polygon.drpc.org');
      expect(await polygonNodes(db), ['https://polygon.drpc.org']);
    });

    test('an empty setting is refused, not silently defaulted', () async {
      await db.setSetting('polygon.rpc', ' , ');
      await expectLater(polygonNodes(db), throwsA(isA<StableError>()));
    });
  });
}
