import 'dart:typed_data';

/// Elements' blech32: the confidential (lq1…) address format of Liquid, from Elements Core
/// `src/blech32.cpp`. Same shape as bech32 but with its own generator, a 60-bit checksum (12 characters)
/// and a different layout: after the witness version the data is the 33-byte blinding pubkey followed by
/// the witness program, as one continuous 5-bit stream. Encoding is the plain BLECH32 variant (constant
/// 1); Elements uses the blech32m variant only for witness v1+, which a wallet never derives.
///
/// The till needs only the encoder: the address it shows is the one it derives (docs/LIQUID-ADDRESS.md),
/// and the relay compares it byte for byte.

const _charset = 'qpzry9x8gf2tvdw0s3jn54khce6mua7l';

// Elements' 60-bit generator g(x), as the five XOR masks of the polymod (blech32.cpp).
const _gen = [0x7d52fba40bd886, 0x5e8dbf1a03950c, 0x1c3a3c74072a18, 0x385d72fa0e5139, 0x7093e5a608865b];

String blech32Encode(String hrp, int witnessVersion, Uint8List blindingPublicKey, Uint8List witnessProgram) {
  if (witnessVersion < 0 || witnessVersion > 31) throw ArgumentError('versão de witness inválida');
  final data = [witnessVersion, ..._toFiveBits([...blindingPublicKey, ...witnessProgram])];
  var mod = _polyMod([..._expandHrp(hrp), ...data, ...List.filled(12, 0)]) ^ 1; // BLECH32 constant
  final values = [...data, for (var i = 0; i < 12; i++) (mod >> (5 * (11 - i))) & 31];
  return '$hrp' '1${values.map((v) => _charset[v]).join()}';
}

int _polyMod(List<int> values) {
  var c = 1;
  for (final v in values) {
    final top = c >> 55;
    c = ((c & 0x7fffffffffffff) << 5) ^ v;
    for (var i = 0; i < 5; i++) {
      if ((top >> i) & 1 == 1) c ^= _gen[i];
    }
  }
  return c;
}

List<int> _expandHrp(String hrp) => [
  for (final c in hrp.codeUnits) c >> 5,
  0,
  for (final c in hrp.codeUnits) c & 31,
];

List<int> _toFiveBits(List<int> bytes) {
  final out = <int>[];
  var acc = 0, bits = 0;
  for (final b in bytes) {
    acc = (acc << 8) | b;
    bits += 8;
    while (bits >= 5) {
      bits -= 5;
      out.add((acc >> bits) & 31);
    }
  }
  if (bits > 0) out.add((acc << (5 - bits)) & 31);
  return out;
}
