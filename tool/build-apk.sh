#!/usr/bin/env bash
# The only way to build an APK for a device. Every build carries version, build number and commit (Settings shows
# them); anything not built from origin/main shows a red TESTE strip in the till.
#   tool/build-apk.sh          release: clean tree, on main, HEAD == origin/main
#   tool/build-apk.sh --test   test build of the current branch (still needs a clean tree: an APK = one commit)
# Output: TWO APKs, one per ABI, because the Breez native library makes a universal APK ~120 MB:
#   dist/ibirapay-pdv-<version>-<channel>.<sha>+<build>-arm64-v8a.apk     modern phones (64 bit)
#   dist/ibirapay-pdv-<version>-<channel>.<sha>+<build>-armeabi-v7a.apk   MHT-M3 till fleet and old devices (32 bit)
# Install one with tool/install-apk.sh. The LAST line printed is the armeabi-v7a path: it is the only one the
# update manifest takes (the publisher refuses the arm64 file; the fleet is armeabi-v7a).
#
# versionCode (PERMANENT, read this before touching it): `flutter build apk --split-per-abi` makes
#   versionCode = ABI_CODE * 1000 + <build>   with ABI_CODE armeabi-v7a = 1, arm64-v8a = 2
# so build +187 ships as 1187 (armeabi-v7a) and 2187 (arm64-v8a). Android never installs a lower versionCode over a
# higher one, so once a 1xxx code is live there is NO way back to the old universal 1xx codes, and an arm64 install
# (2xxx) can never be replaced by an armeabi-v7a APK (1xxx) without uninstalling. The scheme needs build < 1000
# (at 1000 the armeabi-v7a code would equal an arm64 one): this script refuses to build from there; the fix then is a
# deliberate change of scheme, not an override.
set -euo pipefail
cd "$(dirname "$0")/.."
# a chave de upload do Play perdida no ambiente nunca pode vazar para um build de APK
unset IBIRAPAY_UPLOAD_KEYSTORE IBIRAPAY_UPLOAD_PASS
FLUTTER=${FLUTTER:-$HOME/opt/mobile/flutter/bin/flutter}
die() { echo "build-apk: $*" >&2; exit 1; }

mode=${1:-release}
if [[ -n $(git status --porcelain) ]]; then die "há mudanças não commitadas: um APK precisa corresponder a um commit"; fi
git fetch -q origin
branch=$(git rev-parse --abbrev-ref HEAD)
sha=$(git rev-parse --short=7 HEAD)
version=$(sed -n 's/^version: \([0-9]*\.[0-9]*\.[0-9]*\).*/\1/p' pubspec.yaml)
[[ -n $version ]] || die "pubspec.yaml sem 'version: X.Y.Z'"

case $mode in
  release)
    if [[ $branch != main ]]; then die "release só sai do main (você está em $branch); para testar use --test"; fi
    if [[ $(git rev-parse HEAD) != $(git rev-parse origin/main) ]]; then die "main local difere de origin/main: git pull"; fi
    channel=main
    ;;
  --test)
    # never the bare branch name: a local branch literally called "main" must not pass for the release channel
    # (the till's TESTE strip and the auto-updater's publisher both key on channel == main)
    channel=test-${branch//\//-}
    ;;
  *) die "uso: tool/build-apk.sh [--test]" ;;
esac

# from origin/main in both modes: the next release always has a build number >= any test build before it,
# so Android never refuses it as a downgrade
build=$(git rev-list --count origin/main)
name="$version-$channel.$sha"

# stale outputs (a universal app-release.apk, an older split) must never be picked up as this build's
rm -f build/app/outputs/flutter-apk/app-*release.apk
# build_number * 1000 ABI scheme above: refuse to overflow into the next ABI's range
[[ $build -lt 1000 ]] || die "build $build >= 1000: o versionCode por ABI (ABI*1000 + build) colidiria; mude o esquema de versão, não force"

"$FLUTTER" build apk --release --split-per-abi --target-platform android-arm,android-arm64 \
  --build-name="$name" --build-number="$build" \
  --dart-define=APP_VERSION="$version" --dart-define=APP_BUILD="$build" \
  --dart-define=APP_COMMIT="$sha" --dart-define=APP_CHANNEL="$channel"

mkdir -p dist

# C-1 gate: an APK is only shippable if its signing cert is THE release cert. The expected digest is a
# constant here (caller overrides cannot make a debug-key APK pass); gradle independently enforces the
# same pin at signing. Each apk lands in dist/ only after the gate passed for BOTH of them (atomic rename),
# so a failed second APK never leaves the first one behind as if the build had worked.
EXPECTED_CERT=73ce99c9b2b9ad02c1fa511eab2b4cdfdafe1a372759a13ccd8933cb847287f8
PINS=${PINS:-$HOME/src/ibirapay-pdv-provision/artifacts/SIGNERS}
APKSIGNER=${APKSIGNER:-$HOME/fk-sdk/build-tools/35.0.0/apksigner}
AAPT2=${AAPT2:-$(dirname "$APKSIGNER")/aapt2}
JDK=${JDK:-$HOME/fk-sdk/jdk17}
[[ -x "$APKSIGNER" ]] || die "apksigner não encontrado em $APKSIGNER"
[[ -x "$AAPT2" ]] || die "aapt2 não encontrado em $AAPT2"
[[ -f $PINS ]] || die "arquivo de pins não encontrado em $PINS"
pin=$(sed -n 's/^\([a-f0-9]\{64\}\)  pdv$/\1/p' "$PINS")
[[ $pin == "$EXPECTED_CERT" ]] || die "SIGNERS pdv ($pin) difere da constante do build ($EXPECTED_CERT): alinhamento quebrado"

declare -A ABI_CODE=([armeabi-v7a]=1 [arm64-v8a]=2)   # Flutter's ABI_VERSION; keep in sync with the header
ABIS=(arm64-v8a armeabi-v7a)                          # armeabi-v7a LAST: the final line is the publishable one
trap 'rm -f "dist/.staging-$name+$build-"*.apk' EXIT
for abi in "${ABIS[@]}"; do
  src="build/app/outputs/flutter-apk/app-$abi-release.apk"
  [[ -f $src ]] || die "o flutter não produziu $src"
  tmp="dist/.staging-$name+$build-$abi.apk"
  cp "$src" "$tmp"
  cert=$(JAVA_HOME="$JDK" PATH="$JDK/bin:$PATH" "$APKSIGNER" verify --print-certs "$tmp" | sed -n 's/^Signer #1 certificate SHA-256 digest: //p' | tr -d '[:space:]')
  [[ ${#cert} -eq 64 ]] || die "$abi: apksigner não imprimiu o SHA-256 do cert: $cert"
  [[ $cert == "$EXPECTED_CERT" ]] || die "$abi: ASSINATURA NÃO BATE COM A CHAVE DE RELEASE: apk=$cert - este APK não sai daqui"
  # what the APK really is, from the APK (never from its name): the ABI it carries and its versionCode
  badge=$("$AAPT2" dump badging "$tmp")
  vcode=$(sed -n "s/^package: .*versionCode='\([0-9]*\)'.*/\1/p" <<<"$badge")
  native=$(sed -n "s/^native-code: *//p" <<<"$badge" | tr -d "'")
  [[ $native == "$abi" ]] || die "$abi: o APK carrega código nativo '$native', esperado só '$abi'"
  [[ $vcode == "$(( ${ABI_CODE[$abi]} * 1000 + build ))" ]] || die "$abi: versionCode $vcode, esperado $(( ${ABI_CODE[$abi]} * 1000 + build )) (ABI*1000 + build)"
  echo "assinatura ok ($abi, versionCode $vcode): cert $cert == chave de release"
done

outs=()
for abi in "${ABIS[@]}"; do
  out="dist/ibirapay-pdv-$name+$build-$abi.apk"
  mv "dist/.staging-$name+$build-$abi.apk" "$out"
  echo "$abi: $(stat -c %s "$out") bytes"
  outs+=("$out")
done
trap - EXIT
printf '%s\n' "${outs[@]}"
