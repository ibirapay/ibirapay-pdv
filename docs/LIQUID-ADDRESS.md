# The shop's Liquid address (DePix receiving) — derivation spec

**The spending path is pinned forever. The blinding key switched exactly once — 2026-11-20, by owner
decision, done while no funds had ever landed at an `lq1` anywhere.** The till, the ibirapay wallet
app and ops (the address activated at DePix via `pdv-relay key set-depix-address`) must derive the
exact same string. If any of them changes this, the shop's DePix money lands somewhere nobody can
spend.

## Rule

One wallet per shop: the 12 words typed once in the till derive everything the shop owns. The Liquid
receiving address comes from those same words:

- BIP-39 seed (no passphrase) → BIP-32 **`m/84'/1776'/0'/0/0`** (secp256k1, hardened 84'/1776'/0',
  external chain, index 0). 84' is the P2WPKH purpose, 1776 is Liquid's BIP-44 coin type.
- Spending key `K` → witness program = **HASH160(K)** (standard P2WPKH, script `0014<hash160>`).
- Blinding key = **the SLIP-0077 key of that script** (owner decision 2026-11-20; before that, and
  since 11-18, it was K itself):
  - `root := HMAC-SHA512(key=b"Symmetric key seed", msg=seed)`
  - `node := HMAC-SHA512(key=root[0:32], msg=b"\x00" || b"SLIP-0077")`
  - `master_blinding_key := node[32:64]`
  - `blinding_private := HMAC-SHA256(key=master_blinding_key, msg=scriptPubKey)` where scriptPubKey
    is the full `0014<hash160>` bytes. The 32-byte scalar must be below the curve order — SLIP-0077
    says the derivation FAILS otherwise (~1 in 2^32 per script); we raise, never retry.
  - The address embeds `blinding_public = secp256k1_pubkey(blinding_private)` as the blech32 blinder.
- Encoding: **Elements blech32, HRP `lq`, witness v0** — data is `[witver] + convertbits(blinder‖program)`
  as one 5-bit stream, checksum is 12 characters over the 60-bit GF(32) polynomial with the plain
  BLECH32 constant (Elements Core `src/blech32.cpp`). NOT BIP-173 bech32: a wrong checksum variant
  or field order produces an address Elements rejects.

Result: an `lq1q…` address, 101 characters, reproducible from the words alone.

**Why the switch is the whole point:** the spending key stays the only key that can spend, while the
blinder alone can be handed to a viewing server (the wallet-app balance view, the P2 of
the wallet's Liquid plan): that server reads amounts without being able to move the
money. With the 11-18 rule (blinder = K) importing the blinder meant handing our server a key that
could spend every shop's money — custody by the back door. One mnemonic still derives every rail:
this is the same domain-separated-derivation pattern as `sparkEntropy`, just SLIP-0077's domain.

## Verification

- 2026-11-18 (encoder, still true): the blech32 encoder checked **byte-for-byte** against an address
  produced by our own `elementsd` (Elements Core 23.3.4, `liquidv1`): same blinder +
  program → identical string. A blinder=K address passed `validateaddress` on that node.
- 2026-11-18 legacy vector (`liquidAddressLegacy`, kept only so a till recognizes its own old
  string): words `abandon×11 about` → key `023f4e9c163c902c97b2c6a83ee0751157bf716dce8f5f6405f771bd6a44cf69d4`
  → `lq1qqgl5a8qk8jgze9ajc65racr4z9tm7utde6847eq97acm66jyea5agfe0247rp5h4yzmdftsahhw64uy8pzfe7gz344cw8jvf2`
  (independent pure-Python implementation, cross-checked by `validateaddress`; asserted in
  `test/wallet_seed_test.dart`).
- 2026-11-20 new vector, proven externally, not self-consistently: the same `elementsd` ACCEPTED this
  address's SLIP-0077 blinding secret via `importblindingkey` (a random key is refused with error -5
  "Address and key do not match"), so Elements' own secp256k1 agrees with our embedded blinding
  pubkey — throwaway probe wallet, cleaned up, no funds. Words `abandon×11 about` →
  `lq1qqvxk052kf3qtkxmrakx50a9gc3smqad2ync54hzntjt980kfej9kkfe0247rp5h4yzmdftsahhw64uy8pzfe7cpg4fgykm7cv`.
  The two vectors share the witness-program section: the spending script never changed, only the blinder.

## Ops consequence

The till writes the derived address into its own settings (`depix.address`) whenever the shop's words
are entered; the paste field is gone. Ops pins the same string at the relay (`pdv-relay key
set-depix-address <key> <lq1…>`) — the relay's equality check then passes by construction. Because of
the 11-20 switch, **every existing pin is re-pinned once** to the new string (only test devices ever
got pinned; no funds ever landed at an old string). A shop that previously pinned a hand-pasted
external-wallet address must be re-pinned to the derived one and the old key's holder moves anything
still landing there.

Reading that address is not an operation anyone asks the owner for (owner, 2026-11-19):
`shopDepixAddress` answers it from the wallet THIS till already holds, and every caller asks that one
function: the Banco screen, the DePix switch in `saveBank`, a sale in `DepixProvider.open`. A till that
was configured with the shop's words turns DePix on, shows its address and sells without typing
anything; the first thing that needs the address derives it and stores it, so the string shown in Banco
is the string a charge sends. Rules that keep that honest:

- The address belongs to the **wallet**, not to a Lightning backend: `saveLightning` records a supplied
  `shopLiquid` for any backend, so a shop that keeps no Spark money (`none`/`lndhub`) still has one.
- A settings-panel seed change never *moves* an address a shop already has: only a caller holding the
  shop's wallet supplies one, and the self-heal fills only an address that is missing. The single
  exception is the 11-20 spec switch: a till holding **its own** pre-switch string (computed with
  `liquidAddressLegacy` from the same words) replaces it with the new one, once. Anything else — a
  hand-pasted foreign address, any other wallet's string — stays; the relay's equality check, not
  this screen, is the gate that refuses a mismatch.
- A till whose Spark credential is an `entropy:` key (a wallet derived on an older build, the words
  never kept on the device) has nothing to derive from, says so, and gets the words from the
  paper/backup file or from provisioning. It never guesses one.
- Migrating that legacy till is re-typing **its own** paper words. The SDK opens a node from the raw
  BIP-39 seed and a different one from our tagged HMAC key, so the words name the shop's wallet and
  the `entropy:` key holds another: the sats on the old node stay there — the till keeps the retired
  credential, and the key stays re-derivable from the words and the public tag forever. With sats on
  the old node the app asks the owner to confirm with the number in front of him; empty, it is a
  plain seed change and the old credential is retired, never dropped. Words of a *different* wallet
  over sats still follow the transfer-first rule.

## Rotation (a shop whose addresses follow a receiving chain, 2026-11-27)

A shop that ops moved to a chain (`pdv-relay key set-depix-chain <key> <chain-id> <xpub> <mbk>`) gets a NEW
address per order instead of the pinned one. The chain is the same wallet one step further along its external
chain: **`m/84'/1776'/0'/0/<index>`**, every other rule above unchanged (P2WPKH, SLIP-0077 blinder of that script,
blech32 `lq`). Index 0 IS the pinned address, so a pinned shop is the chain's first step. Who does what:

- **The gateway (wallet-api) allocates**: `POST /liquid/chain/next` names the next index for an order. The relay
  asks it, with the chain key it stores (the master blinding key is never stored at the relay), records
  `chain_id` + `chain_index` + `depix_address` on the deposit row, and answers both in `CreateDepixDepositResponse`.
- **The till names no address** for such a shop (`depix_address = ""`) and never calls the gateway. It does not
  know the shop's mode in advance: the relay refuses the other shape with `INVALID_ARGUMENT` BEFORE writing any
  row or calling anyone ("inputs are checked before ANY row or call", relay `service.rs`), so the till sends the
  same request (same `idem_key`) once more in the other shape and remembers the shape for the next sale
  (`depixOrder`, `lib/depix.dart`). It keys on the relay's two wordings: `follow a chain` (the till sent an
  address to a rotating shop) and `depix_address must be a Liquid` (the till sent none to a pinned shop).
- **The till checks before it shows a QR** (`depixAnswerProblem`): a rotating answer must carry `chain_index > 0`
  and an address equal to `liquidAddress(seed, index: chain_index)` from THIS till's own words. A pinned answer
  must carry index 0 and the address the till sent (or none, from an older relay). Anything else — another
  address, no index, a till without the words to derive from — is a declared state, the QR is never shown, and
  a replay of the same order answers the same row, so it stays refused.

Verification: `test/wallet_seed_test.dart` checks indexes 1, 7 and 299 of `abandon×11 about` against the gateway's
own vectors (rust-elements, derived from the account xpub + master blinding key: a public-key derivation in another
language lands on the same string as this private one). `test/depix_test.dart` walks the shape learning, both
refusals and every mismatch with the relay's literal messages.
