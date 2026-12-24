#!/usr/bin/env bash
# A única forma de buildar o bundle do Google Play. Assinado com a chave de UPLOAD do Play (nunca a chave de
# release do F-Droid — são chaves diferentes de propósito).
#   tool/build-aab.sh              release: árvore limpa, no main, HEAD == origin/main
#   tool/build-aab.sh --internal   só para a track de teste interno do Play: qualquer branch, árvore limpa
# Saída: dist/ibirapay-pdv-<versão>-<canal>.<sha>+<build>.aab (a ÚLTIMA linha impressa é o caminho).
# versionCode = commits em origin/main; o Play rejeita um versionCode que já viu — para re-submeter o mesmo
# commit é preciso um commit novo primeiro.
#
# Chave de upload: ~/.config/ibirapay-pdv/upload-keystore.p12 (alias 'upload') e a senha em upload-keystore.pass.
# IBIRAPAY_PDV_KEYDIR aponta outro diretório, só com --internal.
set -euo pipefail
cd "$(dirname "$0")/.."
FLUTTER=${FLUTTER:-$HOME/opt/mobile/flutter/bin/flutter}
# O SDK Android completo desta máquina fica em ~/tools/android-sdk (platforms + build-tools + licenses);
# ~/opt/mobile/android-sdk só tem build-tools. O export espelha o tool/build-aab.sh da wallet.
export ANDROID_HOME=${ANDROID_HOME:-$HOME/tools/android-sdk}
die() { echo "build-aab: $*" >&2; exit 1; }

mode=${1:-release}
[[ $# -le 1 ]] || die "uso: tool/build-aab.sh [--internal]"
if [[ -n $(git status --porcelain) ]]; then die "há mudanças não commitadas: um AAB precisa corresponder a um commit"; fi
git fetch -q origin
branch=$(git rev-parse --abbrev-ref HEAD)
sha=$(git rev-parse --short=7 HEAD)
version=$(sed -n 's/^version: \([0-9]*\.[0-9]*\.[0-9]*\).*/\1/p' pubspec.yaml)
[[ -n $version ]] || die "pubspec.yaml sem 'version: X.Y.Z'"

case $mode in
  release)
    if [[ $branch != main ]]; then die "release só sai do main (você está em $branch); para o teste interno use --internal"; fi
    if [[ $(git rev-parse HEAD) != $(git rev-parse origin/main) ]]; then die "main local difere de origin/main: git pull"; fi
    # uma chave descartável/de teste nunca assina um bundle de release
    [[ -z ${IBIRAPAY_PDV_KEYDIR:-} ]] || die "release não aceita IBIRAPAY_PDV_KEYDIR: só a chave em ~/.config/ibirapay-pdv"
    channel=main
    ;;
  --internal)
    # nunca o nome puro do branch: um branch local chamado "main" não pode passar por canal de release
    channel=internal-${branch//\//-}
    ;;
  *) die "uso: tool/build-aab.sh [--internal]" ;;
esac

build=$(git rev-list --count origin/main)
name="$version-$channel.$sha"

keydir=$(realpath -m "${IBIRAPAY_PDV_KEYDIR:-$HOME/.config/ibirapay-pdv}")
ks=$keydir/upload-keystore.p12
pw=$keydir/upload-keystore.pass
[[ -f $ks && -f $pw ]] || die "sem chave de upload em $keydir: gere com keytool (alias 'upload') — o dono faz"
export IBIRAPAY_UPLOAD_KEYSTORE=$ks
IBIRAPAY_UPLOAD_PASS=$(<"$pw")
export IBIRAPAY_UPLOAD_PASS

# um AAB antigo nunca pode ser tomado como o deste build
src=build/app/outputs/bundle/release/app-release.aab
rm -f "$src"

"$FLUTTER" build appbundle --release --target-platform android-arm,android-arm64 --build-name="$name" --build-number="$build" \
  --dart-define=APP_VERSION="$version" --dart-define=APP_BUILD="$build" \
  --dart-define=APP_COMMIT="$sha" --dart-define=APP_CHANNEL="$channel"

# SEM pin de certificado, ao contrário do build-apk.sh, e é de propósito: a chave de upload do Play NÃO é o
# certificado de release do F-Droid. Não "conserte" isto exigindo aqui o pin do build-apk.sh.
[[ -f $src ]] || die "o flutter não produziu $src"
mkdir -p dist
out="dist/ibirapay-pdv-$name+$build.aab"
trap 'rm -f "$out.tmp"' EXIT
cp "$src" "$out.tmp"
mv "$out.tmp" "$out"
trap - EXIT
echo "$out"
