# IBIRAPAY Caixa

Ponto de venda (Flutter) para Android, Linux e Windows: venda, cobre em Bitcoin pela Lightning (Breez SDK Spark), em stablecoins
(Polygon e Solana), por Pix e cartão via Mercado Pago ou InfinitePay, e acompanhe o caixa do dia.

Point of sale (Flutter) for Android, Linux and Windows: sell, charge in Bitcoin over Lightning (Breez SDK Spark), in stablecoins
(Polygon and Solana), by Pix and card through Mercado Pago or InfinitePay, and keep track of the day's cash.

Licença / License: GPL-3.0-or-later, see [LICENSE](LICENSE). Third-party notices: [THIRD_PARTY.md](THIRD_PARTY.md).
The IBIRAPAY name and logo are trademarks of IBIRAPAY TECNOLOGIA LTDA and are not covered by the software license.

Download: https://ibirapay.com/baixar

## Build

```
flutter pub get
flutter test
tool/build-linux.sh --test                  # Linux test build (BUILD_SPARK=1 builds the Spark library in Docker the first time)
tool\build-windows.ps1 -Test -BuildSpark    # Windows test build, in PowerShell
flutter build apk --debug                   # Android test build; release APKs need the publisher's key
```

The build scripts expect a clean git tree with a remote named `origin`. The relay stubs in `lib/gen/` are generated from
`protos/pdv.proto`.

## Network services

The till talks to IBIRAPAY services (`relay.ibirapay.com`, `rpc.pagcoin.org`, `so0`-`so2.ibirapay.com`), to Mercado Pago when
the shop configures it, and to public Polygon and Solana RPC endpoints. The keys that spend stay on the shop's device.

## Verifying a download (Linux and Windows)

Each release has `SHA256SUMS` and `SHA256SUMS.sig`, signed with the publisher's Ed25519 key (`tool/linux-release-signers`):

```
ssh-keygen -Y verify -f tool/linux-release-signers -I ibirapay-linux-release -n ibirapay-release -s SHA256SUMS.sig < SHA256SUMS
sha256sum -c --ignore-missing SHA256SUMS
```

## Reporting security issues

Write to contact@ibirapay.com. Please do not open a public issue for a vulnerability.
