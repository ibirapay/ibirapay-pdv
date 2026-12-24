// Live check of the till's Solana readers (read-only, no money): PDV_SOL_LIVE=1 runs it against the default
// solana.rpc nodes; skipped otherwise.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/solana.dart';

void main() {
  final live = Platform.environment['PDV_SOL_LIVE'] == '1';

  test('both default nodes: mainnet, in sync, and agree on a real finalized USDC transfer', () async {
    final nodes = [for (final u in defaultSolanaRpcs.split(',')) SolanaRpc(u)];
    try {
      final start = await startSlotOnAll(nodes);
      final mint = solTokens['USDC']!.mint;
      // the mint is named by every TransferChecked: a busy address, a few slots back is plenty
      final sigs = await nodes.first.signatures(mint, minSlot: start - 20);
      expect(sigs, isNotEmpty);
      for (final s in sigs.take(15)) {
        final tx = await nodes.first.transaction(s.sig);
        if (tx == null) continue;
        final bal = (tx['meta']['postTokenBalances'] as List).where((b) => b['mint'] == mint && b['owner'] != null);
        if (bal.isEmpty) continue;
        final owner = bal.first['owner'] as String;
        final p = await verifySolOnAll(nodes, sig: s.sig, shop: owner, mint: mint);
        if (p == null) continue; // the second node has not finalized it yet
        expect(p.slot, s.slot);
        expect(isSolAddress(owner), isTrue);
        // the test store's USDC account (created 10-25): derived address, read on every node
        for (final n in nodes) {
          expect(await n.tokenAccountReady('HTWZGfk86cgs3z8Qgpbpgkk3Pwjt98PCqpbknQ5wjqiQ', mint), isTrue);
          expect(
            await n.tokenAccountReady('HTWZGfk86cgs3z8Qgpbpgkk3Pwjt98PCqpbknQ5wjqiQ', solTokens['USDT']!.mint),
            isFalse,
          );
        }
        final fin = await finalizedOnAllSol(nodes);
        expect(fin, isNotNull);
        return;
      }
      fail('no transfer both nodes agree on in the last 15 signatures');
    } finally {
      for (final n in nodes) {
        n.close();
      }
    }
  }, skip: live ? false : 'set PDV_SOL_LIVE=1');
}
