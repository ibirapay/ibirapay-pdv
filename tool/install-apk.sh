#!/usr/bin/env bash
# Installs a tool/build-apk.sh APK on a device, keeping its data (install -r), and REFUSES to replace the installed
# build when the new APK does not contain its commit: that is how the product photo of an unmerged branch vanished
# from the M3 on 10-26 (a main build went over a branch build nobody could see).
#   tool/install-apk.sh <adb-serial> <apk> [--force]
# tool/build-apk.sh makes one APK per ABI (...-arm64-v8a.apk, ...-armeabi-v7a.apk): pick the one the device runs
# (MHT-M3 = armeabi-v7a). A wrong-ABI APK is refused here with a clear message instead of adb's NO_MATCHING_ABIS.
set -euo pipefail
cd "$(dirname "$0")/.."
PKG=com.ibirapay.ibirapay_pdv
AAPT2=${AAPT2:-$(ls -d "$HOME"/opt/mobile/android-sdk/build-tools/*/aapt2 | sort -V | tail -1)}
die() { echo "install-apk: $*" >&2; exit 1; }

serial=${1:?uso: tool/install-apk.sh <adb-serial> <apk> [--force]}
apk=${2:?uso: tool/install-apk.sh <adb-serial> <apk> [--force]}
force=${3:-}
[[ -f $apk ]] || die "$apk não existe"

# <version>-<channel>.<sha>: the commit is what follows the last dot
commit_of() { [[ $1 =~ -[^[:space:]]+\.([0-9a-f]{7})$ ]] && echo "${BASH_REMATCH[1]}"; }
installed_name() { adb -s "$serial" shell dumpsys package "$PKG" | sed -n 's/^ *versionName=//p' | head -1 | tr -d '\r'; }

new=$("$AAPT2" dump badging "$apk" | sed -n "s/.*versionName='\([^']*\)'.*/\1/p")
# the ABI the APK carries (aapt2 lists its native code) must be one the device can run
abi=$("$AAPT2" dump badging "$apk" | sed -n "s/^native-code: *//p" | tr -d "'")
if [[ -n $abi ]]; then
  supported=$(adb -s "$serial" shell getprop ro.product.cpu.abilist | tr -d '\r')
  [[ ",$supported," == *",$abi,"* ]] || die "este APK é $abi; o aparelho roda só: ${supported:-?}. Instale o APK da ABI certa (arm64-v8a ou armeabi-v7a)"
fi
new_sha=$(commit_of "$new") || die "$apk não veio do tool/build-apk.sh (versionName '$new' sem commit)"
old=$(installed_name)

if [[ -n $old && $force != --force ]]; then
  old_sha=$(commit_of "$old") ||
    die "o aparelho roda '$old', sem commit (anterior ao versionamento): não dá para saber o que se perde. Confira e use --force"
  git fetch -q origin
  git cat-file -e "$old_sha^{commit}" 2>/dev/null || die "o commit instalado $old_sha não existe neste repositório: git fetch"
  if ! git merge-base --is-ancestor "$old_sha" "$new_sha"; then
    where=$(git branch -a --contains "$old_sha" | tr -d ' *' | paste -sd, -)
    die "o aparelho roda '$old'; o commit $old_sha (em: ${where:-nenhum branch}) NÃO está em '$new': instalar remove o que só existe lá. Faça o merge primeiro, ou use --force"
  fi
fi

adb -s "$serial" install -r "$apk" | tail -1
echo "instalado: '${old:-nada}' -> '$(installed_name)'"
