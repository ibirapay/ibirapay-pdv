#!/usr/bin/env bash
# Offline test of the Spark library provenance gate (tool/check-spark-so.sh, tool/spark-so.sha256, and how tool/build-linux.sh
# uses them): fake .so files, a fake flutter, a throwaway git repo. Builds nothing, touches nothing outside a temp dir.
#   tool/test_spark_so_gate.sh
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
n=0
ok() { n=$((n+1)); echo "ok $n: $*"; }
die() { echo "FAIL: $*" >&2; [[ -f $T/out ]] && sed 's/^/    /' "$T/out" >&2; exit 1; }
# run <expected exit: 0|1> <must appear in output, or ''> <description> <command...>
run() {
  local want=$1 msg=$2 what=$3 rc=0; shift 3
  "$@" >"$T/out" 2>&1 || rc=$?
  if [[ $want == 0 && $rc != 0 ]]; then die "$what: expected success, got exit $rc"; fi
  if [[ $want == 1 && $rc == 0 ]]; then die "$what: expected refusal, it passed"; fi
  if [[ -n $msg ]]; then grep -qF -- "$msg" "$T/out" || die "$what: output lacks '$msg'"; fi
  ok "$what"
}

SDK=$(printf 'ab%.0s' {1..20}); OTHER=$(printf 'cd%.0s' {1..20})
printf 'fake spark library A\n' >"$T/A.so"; printf 'fake spark library B\n' >"$T/B.so"
HA=$(sha256sum "$T/A.so" | cut -d' ' -f1); HB=$(sha256sum "$T/B.so" | cut -d' ' -f1)
chk=$here/check-spark-so.sh

echo "== check-spark-so.sh"
printf '# only a header\n' >"$T/m-empty"
printf '# c\n\n%s %s\n' "$SDK" "$HB" >"$T/m-wrong"
printf '%s %s\n%s %s\n' "$SDK" "$HB" "$SDK" "$HA" >"$T/m-good"
printf '%s %s\n' "$OTHER" "$HA" >"$T/m-othercommit"
printf '%s nothex\n' "$SDK" >"$T/m-bad"
run 1 "nenhuma linha para o commit" "manifest without an entry for the commit fails" "$chk" "$T/A.so" "$SDK" "$T/m-empty"
run 1 "NÃO é nenhum" "entry with another hash fails" "$chk" "$T/A.so" "$SDK" "$T/m-wrong"
run 0 "" "matching entry passes (second line of two for the commit)" "$chk" "$T/A.so" "$SDK" "$T/m-good"
run 1 "nenhuma linha para o commit" "right hash listed for ANOTHER commit fails" "$chk" "$T/A.so" "$SDK" "$T/m-othercommit"
run 1 "linha malformada" "malformed manifest line fails" "$chk" "$T/A.so" "$SDK" "$T/m-bad"
run 1 "spark-so.sha256" "message says where to add the line" "$chk" "$T/A.so" "$SDK" "$T/m-empty"
run 1 "" "missing .so fails" "$chk" "$T/none.so" "$SDK" "$T/m-good"
run 0 "" "the shipped manifest parses (header only)" bash -c "$chk '$T/A.so' $SDK '$here/spark-so.sha256' 2>&1 | grep -q 'nenhuma linha'"

echo "== build-linux.sh (fake flutter, throwaway repo)"
mkdir "$T/bin"
cat >"$T/bin/flutter" <<'S'
#!/usr/bin/env bash
echo "$*" >"$FAKE_LOG"
mkdir -p build/linux/x64/release/bundle/lib
echo app >build/linux/x64/release/bundle/ibirapay_pdv
[[ -n ${FAKE_SWAP:-} ]] && echo evil >"$FAKE_SWAP"
exit 0
S
chmod +x "$T/bin/flutter"
git init -q --bare "$T/origin.git"
R=$T/repo; git init -q -b main "$R"; cd "$R"
git config user.email t@t; git config user.name t
mkdir tool; cp "$here/build-linux.sh" "$here/check-spark-so.sh" "$here/attest-linux.sh" tool/
printf 'dist/\nbuild/\n' >.gitignore
cat >pubspec.yaml <<P
name: x
version: 0.2.2+1
dependencies:
  breez_sdk_spark_flutter:
    git:
      url: https://github.com/ibirapay/spark-sdk.git
      ref: $SDK
      path: packages/flutter
P
setm() { printf '%s\n' "$1" >tool/spark-so.sha256; git add -A; git commit -qm "manifest" ; git push -q origin HEAD:main 2>/dev/null || git push -q -f origin HEAD:main; }
git add -A; git commit -qm init; git remote add origin "$T/origin.git"; git push -q origin main
export FLUTTER=$T/bin/flutter FAKE_LOG=$T/flutter.args HOME=$T/home SPARK_OUT_ROOT=$T/sparkroot IBIRAPAY_ATTEST_DIR=$T/attest
SO=$SPARK_OUT_ROOT/${SDK:0:12}/libbreez_sdk_spark_flutter.so
mkdir -p "$(dirname "$SO")"
putso() { cp "$1" "$SO"; }
nodist() { [[ -z $(ls dist 2>/dev/null) ]] || die "$1: left files in dist/: $(ls dist)"; }
b() { rm -rf dist build; "$@"; }

setm "# header only"
putso "$T/A.so"
run 1 "tool/spark-so.sha256" "release, no manifest entry: refused, message says how to add it" b tool/build-linux.sh
nodist "release without entry"
setm "$SDK $HB"
run 1 "NÃO é nenhum" "release, library hash differs from the manifest: refused" b tool/build-linux.sh
nodist "release with wrong hash"
setm "$SDK $HA"
run 0 "" "release, matching manifest: builds" b tool/build-linux.sh
[[ -f dist/ibirapay-pdv-linux-0.2.2-main.$(git rev-parse --short=7 HEAD)+$(git rev-list --count origin/main)/lib/libbreez_sdk_spark_flutter.so ]] || die "release bundle lacks the .so"
grep -q 'APP_CHANNEL=main' "$FAKE_LOG" || die "release channel should be plain main: $(cat "$FAKE_LOG")"
ok "release bundle has the verified .so and the plain main stamp"
BN=$(git rev-list --count origin/main); AT=$T/attest/pdv-linux/$(git rev-parse --short=7 HEAD)+$BN.sha256
[[ -f $AT ]] || die "release did not write the attestation $AT"
[[ $(stat -c %a "$T/attest") == 700 && $(stat -c %a "$T/attest/pdv-linux") == 700 && $(stat -c %a "$AT") == 600 ]] || die "attestation modes: $(stat -c %a "$T/attest" "$T/attest/pdv-linux" "$AT" | tr '\n' ' ')"
[[ $(ls -A "$T/attest/pdv-linux" | wc -l) == 1 ]] || die "temp files left in the attestation dir"
bundle=$(ls -d dist/*/)
tool/attest-linux.sh "$bundle" 0.2.2 "$BN" "$(git rev-parse --short=7 HEAD)" "$SDK" | cmp -s - "$AT" || die "attestation differs from a recomputation over the bundle"
grep -q "^F [0-7]\{3,4\} .* ./lib/libbreez_sdk_spark_flutter.so$" "$AT" && grep -q "^sdk $SDK$" "$AT" && grep -q "^F [0-7]\{3,4\} .* ./ibirapay_pdv$" "$AT" || die "attestation content: $(cat "$AT")"
ok "release wrote the attestation (0700 dir, 0600 file, every bundle file, header), equal to a recomputation"
rm -rf "$T/attest"
run 1 "SPARK_SO não vale em release" "release with SPARK_SO (even the right file) is refused" b env SPARK_SO="$T/A.so" tool/build-linux.sh
nodist "release with SPARK_SO"
[[ ! -e $T/attest ]] || die "a refused release wrote an attestation"
rm "$SO"
cat >tool/build-spark-linux.sh <<'S'
#!/usr/bin/env bash
mkdir -p "$(dirname "$FAKE_BUILT")"; cp "$FAKE_A" "$FAKE_BUILT"; echo "$FAKE_BUILT"
S
chmod +x tool/build-spark-linux.sh; git add -A; git commit -qm "fake spark builder"; git push -q origin HEAD:main
run 1 "devolveu" "release, BUILD_SPARK path differs from the expected one: refused" b env BUILD_SPARK=1 FAKE_A="$T/A.so" FAKE_BUILT="$T/elsewhere/lib.so" tool/build-linux.sh
nodist "BUILD_SPARK mismatch"
rm -f "$SO"
run 0 "" "release, BUILD_SPARK at the expected path with a listed hash: builds" b env BUILD_SPARK=1 FAKE_A="$T/A.so" FAKE_BUILT="$SO" tool/build-linux.sh
putso "$T/A.so"
run 1 "mudou durante o build" "release, library swapped during the flutter build: refused, bundle deleted" b env FAKE_SWAP="$SO" tool/build-linux.sh
nodist "swap during build"
putso "$T/A.so"

rm -rf "$T/attest"
git checkout -q -b feat/x
run 0 "" "--test with a verified library: builds" b tool/build-linux.sh --test
if grep -q AVISO "$T/out"; then die "--test with a verified library should not warn"; fi
grep -q 'APP_CHANNEL=feat-x$' "$FAKE_LOG" || grep -q 'APP_CHANNEL=feat-x ' "$FAKE_LOG" || die "verified --test stamp: $(cat "$FAKE_LOG")"
ok "--test verified: no warning, no unverified stamp"
run 0 "SPARK_SO=$T/B.so" "--test with SPARK_SO (not in the manifest): builds" b env SPARK_SO="$T/B.so" tool/build-linux.sh --test
grep -q 'AVISO: SPARK_SO' "$T/out" && grep -q 'NÃO VERIFICADA' "$T/out" || die "--test override should warn loudly"
ok "--test override: loud warning (override and unverified)"
grep -q 'APP_CHANNEL=feat-x-unverified-spark' "$FAKE_LOG" || die "stamp lacks unverified-spark: $(cat "$FAKE_LOG")"
ls dist | grep -q 'feat-x-unverified-spark' || die "bundle name lacks unverified-spark: $(ls dist)"
ok "--test override: channel, build name and bundle dir say unverified-spark"
[[ ! -e $T/attest ]] || die "a --test build wrote an attestation"
ok "refused releases and --test builds write no attestation"
echo "PASSOU"
