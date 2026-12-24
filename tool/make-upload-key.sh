#!/usr/bin/env bash
# One-time: creates the Google Play UPLOAD key for IBIRAPAY Caixa (PDV). Run by the owner, never by an agent (production key material).
# Play App Signing keeps the real app-signing key; this key only proves "this upload came from IBIRAPAY". If it is ever lost,
# Play support can register a new one, so it is recoverable (the app-signing key is not, which is why Play holds that one).
# Output (all 0600, in ~/.config/ibirapay-pdv): upload-keystore.p12, upload-keystore.pass, upload-cert.pem (public, for Play Console).
set -euo pipefail
dir=${IBIRAPAY_PDV_KEYDIR:-$HOME/.config/ibirapay-pdv}
ks=$dir/upload-keystore.p12 pass=$dir/upload-keystore.pass cert=$dir/upload-cert.pem
JAVA_HOME=${JAVA_HOME:-$HOME/opt/mobile/jdk}
KEYTOOL=$JAVA_HOME/bin/keytool; [[ -x $KEYTOOL ]] || KEYTOOL=$(command -v keytool || true)
[[ -x $KEYTOOL ]] || { echo "make-upload-key: no keytool found (set JAVA_HOME or put keytool on PATH)" >&2; exit 1; }
for f in "$ks" "$pass"; do [[ ! -e $f ]] || { echo "make-upload-key: $f already exists; refusing to overwrite key material (move it away on purpose first)" >&2; exit 1; }; done
mkdir -p "$dir"; chmod 700 "$dir"; umask 077
trap '[[ -e $ks ]] || rm -f "$pass"' EXIT   # a failed keytool must not leave a pass file that blocks the rerun
openssl rand -base64 24 | tr -d '\n' > "$pass"
# the password goes in by file, never on argv (argv is world-readable)
"$KEYTOOL" -genkeypair -storetype PKCS12 -keystore "$ks" -alias upload -keyalg RSA -keysize 4096 -validity 9125 \
  -dname "CN=IBIRAPAY Caixa upload, O=IBIRAPAY, C=BR" -storepass:file "$pass" -keypass:file "$pass"
"$KEYTOOL" -exportcert -rfc -keystore "$ks" -alias upload -storepass:file "$pass" > "$cert"
chmod 600 "$ks" "$pass" "$cert"
echo "created $ks"
"$KEYTOOL" -list -v -keystore "$ks" -alias upload -storepass:file "$pass" | grep -E "SHA256:|Valid"
echo "BACK UP $ks and $pass together (off this disk). Upload $cert to Play Console only if asked for the upload certificate."
