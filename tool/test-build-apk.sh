#!/usr/bin/env bash
# Offline test for tool/build-apk.sh: a throwaway git repo, a fake flutter / apksigner / aapt2 (env overrides the script
# already supports). Builds nothing, touches nothing outside a temp dir. Run: tool/test-build-apk.sh
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
CERT=73ce99c9b2b9ad02c1fa511eab2b4cdfdafe1a372759a13ccd8933cb847287f8   # the constant pinned in build-apk.sh
BAD=$(printf 'b2%.0s' {1..32})
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin" "$T/jdk/bin"

# fake flutter: one file per ABI. Content = what the other fakes "read" from the APK. Knobs:
#   FAKE_CERT_<abi>, FAKE_NATIVE_<abi>, FAKE_VC_<abi> override the honest value; FAKE_NOBUILD=1 produces nothing.
cat > "$T/bin/flutter" <<'S'
#!/usr/bin/env bash
echo "$*" > "$FAKE_LOG"
[[ ${FAKE_NOBUILD:-0} == 1 ]] && exit 0
for a in "$@"; do [[ $a == --build-number=* ]] && n=${a#--build-number=}; done
mkdir -p build/app/outputs/flutter-apk
for abi in arm64-v8a armeabi-v7a; do
  v=${abi//-/_}; code=2; [[ $abi == armeabi-v7a ]] && code=1
  c=FAKE_CERT_$v; k=FAKE_NATIVE_$v; m=FAKE_VC_$v
  printf 'cert=%s\nnative=%s\nvc=%s\n' "${!c:-$FAKE_GOOD}" "${!k:-$abi}" "${!m:-$((code*1000+n))}" > "build/app/outputs/flutter-apk/app-$abi-release.apk"
done
S
cat > "$T/bin/apksigner" <<'S'
#!/usr/bin/env bash
echo "Signer #1 certificate SHA-256 digest: $(sed -n 's/^cert=//p' "${@: -1}")"
S
cat > "$T/bin/aapt2" <<'S'
#!/usr/bin/env bash
f=${@: -1}
echo "package: name='com.ibirapay.ibirapay_pdv' versionCode='$(sed -n 's/^vc=//p' "$f")' versionName='0.2.2-x.abc1234' platformBuildVersionName='14'"
echo "native-code: '$(sed -n 's/^native=//p' "$f")'"
S
chmod +x "$T/bin/"*
printf '%s  pdv\n' "$CERT" > "$T/SIGNERS"
export FLUTTER=$T/bin/flutter APKSIGNER=$T/bin/apksigner AAPT2=$T/bin/aapt2 JDK=$T/jdk PINS=$T/SIGNERS FAKE_LOG=$T/flutter.args FAKE_GOOD=$CERT

git init -q --bare "$T/origin.git"
R=$T/repo; git init -q -b main "$R"; cd "$R"
git config user.email t@t; git config user.name t
mkdir tool; cp "$here/build-apk.sh" tool/
printf 'dist/\nbuild/\n' > .gitignore; printf 'name: x\nversion: 0.2.2+1\n' > pubspec.yaml
git add -A; git commit -qm init; git remote add origin "$T/origin.git"; git push -q origin main
SHA=$(git rev-parse --short=7 HEAD)
n=0; ok() { n=$((n+1)); echo "ok $n: $*"; }
die() { echo "FAIL: $*" >&2; [[ -f $T/out ]] && sed 's/^/    /' "$T/out" >&2; exit 1; }
B=$(git rev-list --count origin/main)
A64=dist/ibirapay-pdv-0.2.2-main.$SHA+$B-arm64-v8a.apk; A32=dist/ibirapay-pdv-0.2.2-main.$SHA+$B-armeabi-v7a.apk
clean() { rm -rf dist build; }
refuse() { local why=$1 msg=$2; shift 2; clean; if env "$@" tool/build-apk.sh >"$T/out" 2>&1; then die "$why: expected refusal"; fi
  grep -q -- "$msg" "$T/out" || die "$why: refused, but not with '$msg'"
  [[ -z $(ls dist 2>/dev/null) ]] || die "$why: left files in dist/: $(ls -A dist)"; ok "refused: $why (dist/ empty)"; }

# 1 release from main: two APKs, split flags, names, last line = armeabi-v7a, sizes printed, no staging leftovers
clean; tool/build-apk.sh >"$T/out" 2>&1 || die "good build failed"
grep -q -- '--split-per-abi' "$T/flutter.args" && grep -q -- '--target-platform android-arm,android-arm64' "$T/flutter.args" || die "flutter flags: $(cat "$T/flutter.args")"
[[ -f $A64 && -f $A32 ]] || die "expected $A64 and $A32, got: $(ls dist)"
[[ $(ls dist | wc -l) == 2 ]] || die "dist should hold exactly the two apks"
[[ $(tail -1 "$T/out") == "$A32" ]] || die "last line must be the armeabi-v7a path, got: $(tail -1 "$T/out")"
grep -qF "$A64" "$T/out" && grep -q 'arm64-v8a: [0-9]* bytes' "$T/out" && grep -q 'armeabi-v7a: [0-9]* bytes' "$T/out" || die "paths/sizes not printed"
grep -q "versionCode $((2000+B))" "$T/out" && grep -q "versionCode $((1000+B))" "$T/out" || die "versionCodes not reported"
ok "release: both APKs gated and staged, flags, names, last line = armeabi-v7a"

# 2 the wrong certificate on EITHER file stops everything, and the good file is not left behind
refuse "wrong cert on the second file (armeabi-v7a)" "armeabi-v7a: ASSINATURA NÃO BATE" FAKE_CERT_armeabi_v7a=$BAD
refuse "wrong cert on the first file (arm64-v8a)" "arm64-v8a: ASSINATURA NÃO BATE" FAKE_CERT_arm64_v8a=$BAD
# 3 the APK must really be what its name says
refuse "armeabi-v7a file carrying arm64 code" "código nativo" FAKE_NATIVE_armeabi_v7a=arm64-v8a
refuse "universal file in the arm64 slot" "código nativo" "FAKE_NATIVE_arm64_v8a=arm64-v8a armeabi-v7a"
refuse "versionCode not ABI*1000+build" "versionCode" FAKE_VC_armeabi_v7a=$B
refuse "a split output missing, stale one ignored" "não produziu" FAKE_NOBUILD=1
clean; mkdir -p build/app/outputs/flutter-apk; echo "cert=$CERT" > build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
FAKE_NOBUILD=1 tool/build-apk.sh >"$T/out" 2>&1 && die "stale output was used"; grep -q "não produziu" "$T/out" || die "stale: wrong message"
ok "stale output from an older build is deleted, never gated"

# 4 existing gates still hold
clean; git checkout -q -b feat/x; if tool/build-apk.sh >"$T/out" 2>&1; then die "release from a branch passed"; fi
grep -q "release só sai do main" "$T/out" || die "branch gate message"
clean; tool/build-apk.sh --test >"$T/out" 2>&1 || die "--test build failed"
[[ -f dist/ibirapay-pdv-0.2.2-test-feat-x.$SHA+$B-arm64-v8a.apk && -f dist/ibirapay-pdv-0.2.2-test-feat-x.$SHA+$B-armeabi-v7a.apk ]] || die "--test names: $(ls dist)"
git checkout -q main
printf '%s  pdv\n' "$BAD" > "$T/SIGNERS"; clean
if tool/build-apk.sh >"$T/out" 2>&1; then die "SIGNERS mismatch passed"; fi; grep -q "alinhamento quebrado" "$T/out" || die "SIGNERS message"
printf '%s  pdv\n' "$CERT" > "$T/SIGNERS"
echo dirty >> pubspec.yaml; if tool/build-apk.sh >"$T/out" 2>&1; then die "dirty tree passed"; fi; git checkout -q pubspec.yaml
ok "branch gate, --test names, SIGNERS pin, clean-tree gate unchanged"

# 5 build >= 1000 would make the ABI*1000 codes overlap: refused before flutter runs
python3 - "$R" <<'PY' | git -C "$R" fast-import --quiet --force
import sys
for i in range(1000):
    print(f"commit refs/heads/main\ncommitter t <t@t> {1700000000+i} +0000\ndata 1\nx" + ("\nfrom refs/heads/main^0\n" if i == 0 else "\n"))
PY
git reset -q --hard main; git push -q origin main; git fetch -q origin
rm -f "$T/flutter.args"; clean
if tool/build-apk.sh >"$T/out" 2>&1; then die "build >= 1000 passed"; fi
grep -q ">= 1000" "$T/out" && [[ ! -e $T/flutter.args ]] || die "build>=1000 should refuse before flutter"
ok "build >= 1000 refused before flutter runs"
echo "ALL $n OK"
