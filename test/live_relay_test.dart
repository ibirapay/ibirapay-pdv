// Live check of the till's relay path (no money): PDV_RELAY_URL + PDV_KEY_FILE set by
// the relay deploy smoke test; skipped otherwise.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/gen/pdv.pb.dart';
import 'package:ibirapay_pdv/stable_feed.dart';
import 'package:ibirapay_pdv/stablecoin.dart';

void main() {
  final url = Platform.environment['PDV_RELAY_URL'], keyFile = Platform.environment['PDV_KEY_FILE'];
  const shop = '0x5110000000000000000000000000000000000E2e';

  test('CreateCharge answer passes checkCharge and a Watch stream connects', () async {
    final relay = RelayClient.fromSettings(url!, keyFile!);
    try {
      final units = BigInt.from(1000000);
      final chargeId = newChargeId();
      final r = await relay.createCharge(
        CreateChargeRequest(
          chargeId: chargeId,
          requestId: 'till-smoke-${DateTime.now().microsecondsSinceEpoch}',
          tokenSymbol: 'USDT0',
          shopAddress: shop,
          units: units.toString(),
        ),
      );
      final c = checkCharge(
        r,
        chargeId: chargeId,
        token: 'USDT0',
        shop: shop,
        units: units,
        maxFee: BigInt.from(1000000),
        now: DateTime.now(),
      );
      final call = relay.watch([c.chargeId]);
      // an unpaid charge: the first message is the relay's caught-up marker (empty replay)
      final first = await call.first.timeout(const Duration(seconds: 10));
      expect(first.chargeId, isEmpty);
      expect(first.scannedThroughBlock.toInt(), greaterThan(0));
      // both default nodes know that block's time (a few minutes old at most) and agree on a start block
      final nodes = [for (final u in defaultPolygonRpcs.split(',')) PolygonRpc(u)];
      try {
        final at = await blockTimeOnAll(nodes, first.scannedThroughBlock.toInt());
        expect(at, isNotNull);
        expect(DateTime.now().difference(at!).inMinutes, lessThan(10));
        expect(await startBlockOnAll(nodes), greaterThan(first.scannedThroughBlock.toInt()));
      } finally {
        for (final n in nodes) {
          n.close();
        }
      }
      // read by the ops script for the on-chain addressOf cross-check
      stdout.writeln('TILL-SMOKE ${c.chargeId} ${c.payAddress} ${c.fee} ${c.total}');
    } finally {
      await relay.close();
    }
  }, skip: url == null || keyFile == null ? 'live relay check: run via pdv-relay-deploy.sh till-smoke' : false);
}
