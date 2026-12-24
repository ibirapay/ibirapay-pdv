import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'solana.dart' show base58Encode;
import 'wallet_seed.dart';

/// The Spark credential a till stores when its wallet was derived from the 12 words: `entropy:` + 64 hex. An older till
/// (or one that typed its own Spark seed) stores the words themselves.
const sparkEntropyPrefix = 'entropy:';

/// What ONE 12-word wallet gives the till: the Spark key, and the PUBLIC Polygon, Solana and Liquid
/// addresses. The USDT/USDC keys are derived to read the addresses and dropped; they are never stored.
class DerivedWallet {
  const DerivedWallet({
    required this.sparkCredential,
    required this.polygon,
    required this.solana,
    required this.liquid,
  });
  final String sparkCredential;
  final String polygon;
  final String solana;

  /// The DePix receiving address (docs/LIQUID-ADDRESS.md): shown to the owner, written to
  /// `depix.address` when the words are saved, pinned at the relay by ops — all the same string.
  final String liquid;
}

Future<DerivedWallet> deriveWallet(List<String> words) async {
  final seed = mnemonicToSeed(words);
  Uint8List? solKey;
  Uint8List? spark;
  try {
    final evm = deriveEvm(seed); // m/44'/60'/0'/0/0: the address MetaMask shows for these words
    solKey = slip10Ed25519(seed, const [44, 501, 0, 0]); // the address Phantom shows
    final pub = await (await Ed25519().newKeyPairFromSeed(solKey)).extractPublicKey();
    spark = sparkEntropy(seed);
    return DerivedWallet(
      sparkCredential: '$sparkEntropyPrefix${_hex(spark)}',
      polygon: evm.address,
      solana: base58Encode(pub.bytes),
      liquid: liquidAddress(seed), // m/84'/1776'/0'/0/0: what DePix pays and the wallet app will show
    );
  } finally {
    wipe(seed);
    if (solKey != null) wipe(solKey);
    if (spark != null) wipe(spark);
  }
}

/// The `entropy:` credential the wallet of [words] is — the exact string [deriveWallet] stores. Words that give this
/// string ARE that wallet: re-typing them changes no wallet and moves no sats (settings migrates an old till).
String sparkEntropyCredential(List<String> words) {
  final seed = mnemonicToSeed(words);
  try {
    final key = sparkEntropy(seed);
    try {
      return '$sparkEntropyPrefix${_hex(key)}';
    } finally {
      wipe(key);
    }
  } finally {
    wipe(seed);
  }
}

/// The 32 key bytes of an `entropy:` credential, or null when [credential] is not one (or is malformed).
Uint8List? sparkEntropyFromCredential(String credential) {
  if (!credential.startsWith(sparkEntropyPrefix)) return null;
  final h = credential.substring(sparkEntropyPrefix.length);
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(h)) return null;
  return Uint8List.fromList([for (var i = 0; i < 64; i += 2) int.parse(h.substring(i, i + 2), radix: 16)]);
}

String _hex(Uint8List b) => b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
