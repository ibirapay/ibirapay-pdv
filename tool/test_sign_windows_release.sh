#!/usr/bin/env bash
# Offline test of tool/sign-windows-release.sh in a throwaway git repo with a bare "origin", a fake Windows bundle, zip, installer and
# build attestation, and THROWAWAY ed25519 keys (no passphrase, temp dir, deleted at exit). Never touches the owner's key.
#   tool/test_sign_windows_release.sh
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd); src=$(cd "$here/.." && pwd)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
n=0
ok() { n=$((n+1)); echo "ok $n: $*"; }
die() { echo "FAIL: $*" >&2; [[ -f $T/out ]] && sed 's/^/    /' "$T/out" >&2; exit 1; }
# run <0|1> <text that must be in the output, or ''> <description> <command...>
run() {
  local want=$1 msg=$2 what=$3 rc=0; shift 3
  "$@" >"$T/out" 2>&1 </dev/null || rc=$?
  if [[ $want == 0 && $rc != 0 ]]; then die "$what: expected success, got exit $rc"; fi
  if [[ $want == 1 && $rc == 0 ]]; then die "$what: expected refusal, it passed"; fi
  if [[ -n $msg ]]; then grep -qF -- "$msg" "$T/out" || die "$what: output lacks '$msg'"; fi
  ok "$what"
}

# --- throwaway repo
R=$T/repo; git init -q --bare "$T/origin.git"; git init -q -b main "$R"; cd "$R"
git config user.email t@t; git config user.name t
mkdir tool installer
cp "$here/sign-windows-release.sh" tool/
cp "$src/pubspec.yaml" .
printf 'LEIA-ME of the release\n' >installer/LEIA-ME.txt
SDK=$(sed -n '/^  breez_sdk_spark_flutter:/,/^  [^ ]/s/^ *ref: *//p' pubspec.yaml | head -n 1)
PV=$(sed -n 's/^version: \([0-9]*\.[0-9]*\.[0-9]*\).*/\1/p' pubspec.yaml)
ssh-keygen -q -t ed25519 -N '' -f "$T/k1" -C throwaway1
ssh-keygen -q -t ed25519 -N '' -f "$T/k2" -C throwaway2
signers() { printf 'ibirapay-linux-release namespaces="ibirapay-release" %s\n' "$(cut -d' ' -f1,2 "$1.pub")" >"$2"; }
signers "$T/k1" "$T/s1"; signers "$T/k2" "$T/s2"
cp "$T/s1" tool/linux-release-signers
# the bundle: a few files, the "Spark DLL" among them
B=$T/bundle; mkdir -p "$B/data/flutter_assets"
printf 'exe\n' >"$B/ibirapay_pdv.exe"; printf 'the reviewed spark dll\n' >"$B/breez_sdk_spark_flutter.dll"; printf 'app\n' >"$B/data/app.so"; printf 'asset one\n' >"$B/data/flutter_assets/a.bin"
DLL=$(sha256sum "$B/breez_sdk_spark_flutter.dll" | cut -d' ' -f1)
printf '%s %s\n' "$SDK" "$DLL" >tool/spark-dll.sha256
git add -A; git commit -qm init; git remote add origin "$T/origin.git"; git push -q origin main
HEAD=$(git rev-parse HEAD); H7=${HEAD:0:7}
sign=$R/tool/sign-windows-release.sh
export IBIRAPAY_RELEASE_KEY=$T/k1 IBIRAPAY_RELEASE_SIGNERS=$T/s1 IBIRAPAY_SIGN_TEST_NO_TTY=1

LABEL=$PV-main.$H7
SETUP=ibirapay-pdv-$LABEL-windows-x64-setup.exe; ZIP=ibirapay-pdv-$LABEL-windows-x64.zip
# attestation exactly as tool\build-windows.ps1 writes it
mkatt() { # $1 = out file, $2 = bundle dir; extra header overrides in env: A_COMMIT A_CHANNEL
  { echo "commit=${A_COMMIT:-$HEAD}"; echo "build=207"; echo "channel=${A_CHANNEL:-main}"; echo "version=$PV"; echo "spark_sdk=$SDK"
    (cd "$2" && find . -type f | sed 's#^\./##' | LC_ALL=C sort | while read -r f; do printf '%s  %s\n' "$(sha256sum <"$f" | cut -d' ' -f1)" "$f"; done); } >"$1"
}
# mkrel <dir>: setup + zip (bundle under the top folder + LEIA-ME) + SHA256SUMS
mkrel() {
  local d=$1; rm -rf "$d" "$T/stage"; mkdir -p "$d" "$T/stage/ibirapay-pdv-$LABEL-windows-x64"
  cp -r "$B"/. "$T/stage/ibirapay-pdv-$LABEL-windows-x64/"; cp installer/LEIA-ME.txt "$T/stage/ibirapay-pdv-$LABEL-windows-x64/"
  (cd "$T/stage" && python3 -I -c "
import sys, zipfile, os
z = zipfile.ZipFile(sys.argv[1], 'w', zipfile.ZIP_DEFLATED)
for r, _, fs in os.walk('.'):
    for f in sorted(fs): z.write(os.path.join(r, f), os.path.join(r, f)[2:])
z.close()" "$d/$ZIP")
  printf 'fake installer\n' >"$d/$SETUP"
  (cd "$d" && sha256sum "$SETUP" "$ZIP" >SHA256SUMS)
}
mkatt "$T/att" "$B"
mkrel "$T/rel"
dosign() { "$sign" "$@"; }

echo "== the good release"
run 0 "o zip é exatamente o bundle atestado" "a release that matches its attestation is signed" dosign "$T/rel" "$T/att"
[[ -s $T/rel/SHA256SUMS.sig ]] || die "no .sig written"
ssh-keygen -Y verify -f "$T/s1" -I ibirapay-linux-release -n ibirapay-release -s "$T/rel/SHA256SUMS.sig" <"$T/rel/SHA256SUMS" >/dev/null 2>&1 || die "the .sig does not verify"
ok "the signature verifies with ssh-keygen -Y verify, as a user would"
! ssh-keygen -Y verify -f "$T/s2" -I ibirapay-linux-release -n ibirapay-release -s "$T/rel/SHA256SUMS.sig" <"$T/rel/SHA256SUMS" >/dev/null 2>&1 || die "another key verifies it"
ok "another key does not verify it"
rm -f "$T/rel/SHA256SUMS.sig"

echo "== provenance"
mkrel "$T/r2"; printf 'tampered\n' >>"$T/r2/$ZIP"; (cd "$T/r2" && sha256sum "$SETUP" "$ZIP" >SHA256SUMS)
run 1 "o conteúdo não passou" "a zip that is not the attested bundle (extra bytes, even with matching SHA256SUMS) is refused" dosign "$T/r2" "$T/att"
mkrel "$T/r3"; printf 'x\n' >>"$B/data/app.so"; mkrel "$T/r3"
run 1 "o zip não é o bundle atestado" "a bundle changed after the attestation is refused" dosign "$T/r3" "$T/att"
printf 'app\n' >"$B/data/app.so"
mkrel "$T/r4"; rm "$T/r4/$SETUP"; printf 'x\n' >"$T/r4/ibirapay-pdv-0.0.0-test-x.abc1234-windows-x64-setup.exe"
(cd "$T/r4" && sha256sum ibirapay-pdv-0.0.0-test-x.abc1234-windows-x64-setup.exe "$ZIP" >SHA256SUMS)
run 1 "que não é o instalador nem o zip" "a test-named file in SHA256SUMS is refused" dosign "$T/r4" "$T/att"
mkrel "$T/r5"; echo 'junk' >"$T/r5/$SETUP"
run 1 "não confere com os arquivos" "SHA256SUMS that does not match the files is refused" dosign "$T/r5" "$T/att"
mkrel "$T/r6"; (cd "$T/r6" && sha256sum "$SETUP" >SHA256SUMS)
run 1 "exatamente o instalador e o zip" "SHA256SUMS missing the zip is refused" dosign "$T/r6" "$T/att"
mkrel "$T/r7"; (A_COMMIT=0000000000000000000000000000000000000000 mkatt "$T/att-wrong" "$B")
run 1 "o atestado é do commit" "an attestation of another commit is refused" dosign "$T/r7" "$T/att-wrong"
(A_CHANNEL=test-x mkatt "$T/att-test" "$B")
run 1 "não é de um build de release" "an attestation of a test channel is refused" dosign "$T/r7" "$T/att-test"
printf 'a swapped spark dll\n' >"$B/breez_sdk_spark_flutter.dll"; mkatt "$T/att-dll" "$B"; mkrel "$T/r8"
run 1 "não está em tool/spark-dll.sha256" "a Spark DLL that is not in the manifest is refused" dosign "$T/r8" "$T/att-dll"
printf 'the reviewed spark dll\n' >"$B/breez_sdk_spark_flutter.dll"
mkrel "$T/r9"; printf 'extra\n' >"$T/extra"; (cd "$T/stage" && cp "$T/extra" "ibirapay-pdv-$LABEL-windows-x64/extra.dll" && python3 -I -c "
import sys, zipfile, os
z = zipfile.ZipFile(sys.argv[1], 'w')
for r, _, fs in os.walk('.'):
    for f in sorted(fs): z.write(os.path.join(r, f), os.path.join(r, f)[2:])
z.close()" "$T/r9/$ZIP"); (cd "$T/r9" && sha256sum "$SETUP" "$ZIP" >SHA256SUMS)
run 1 "o zip não é o bundle atestado" "an extra file inside the zip is refused" dosign "$T/r9" "$T/att"
mkrel "$T/r10"; (cd "$T/stage" && python3 -I -c "
import sys, zipfile
z = zipfile.ZipFile(sys.argv[1], 'w'); z.writestr('../evil.dll', 'x'); z.close()" "$T/r10/$ZIP"); (cd "$T/r10" && sha256sum "$SETUP" "$ZIP" >SHA256SUMS)
run 1 "entrada de zip insegura" "a zip entry that escapes the folder is refused" dosign "$T/r10" "$T/att"
mkrel "$T/r11"; echo 'other text' >installer/LEIA-ME.txt
run 1 "o repositório tem mudanças" "a dirty repository is refused" dosign "$T/r11" "$T/att"
git checkout -q installer/LEIA-ME.txt

echo "== the key and the environment"
mkrel "$T/r12"
run 1 "não confere com" "signing with a key that is not the registered one is refused" env IBIRAPAY_RELEASE_KEY="$T/k2" "$sign" "$T/r12" "$T/att"
[[ ! -e $T/r12/SHA256SUMS.sig ]] || die "a refused signature was left behind"
ok "the refused signature is not left behind"
run 1 "sem terminal" "no terminal: refused before touching anything" env IBIRAPAY_SIGN_TEST_NO_TTY=0 "$sign" "$T/r12" "$T/att"
printf '%s\n' 'ibirapay-linux-release namespaces="ibirapay-release" ssh-ed25519 PLACEHOLDER-NOT-A-KEY' >"$T/sph"
run 1 "PLACEHOLDER" "the placeholder signers file is refused" env IBIRAPAY_RELEASE_SIGNERS="$T/sph" "$sign" "$T/r12" "$T/att"
echo PASSOU
