#!/usr/bin/env bash
# The Debian/Ubuntu package of the IBIRAPAY PDV: a second FORMAT of the very same app/ that tool/package-linux.sh puts in the tarball
# (nothing is compiled here), so the build attestation of that release build covers it exactly as it covers the tarball.
#   tool/package-deb.sh --stage <dir> --out <dir> [--glibc X.Y | --depends "<Depends line>"]
#     --depends skips the measurement and uses that (already validated) Depends line: the signer rebuilds the package with it and
#     refuses to sign unless the bytes are identical to the file it was given.
#     <dir> = the staged package tree of package-linux.sh: <dir>/app (the bundle plus the icon) and <dir>/VERSION.
#   tool/package-deb.sh --print-desktop           the .desktop file the package installs (the signer compares against it)
#   tool/package-deb.sh --print-depends-regex     what a Depends entry may look like (the signer enforces it)
# Output: <out>/ibirapay-pdv_<X.Y.Z>_amd64.deb. Installs /opt/ibirapay-pdv (the app), /usr/bin/ibirapay-pdv (link), the menu entry, the
# icon in the theme (hicolor, so the Software Center shows it for the package before it is installed), the AppStream metadata
# (/usr/share/metainfo: name, summary, description, version) and /usr/share/doc/ibirapay-pdv/{VERSION,copyright}. It has NO preinst/postinst/prerm/postrm and no conffiles: a .deb runs those as root,
# ours must never carry one (tool/sign-linux-release.sh refuses any that does). Depends is measured from the libraries the binaries link
# (dpkg -S on this host), so the Software Center installs GTK 3 and libsecret by itself. Reproducible: mtimes are clamped to the commit time.
set -euo pipefail
die() { echo "package-deb: $*" >&2; exit 1; }

# one library package name: system libraries only (no arbitrary package can ride in Depends)
DEP_NAME='lib[a-z0-9][a-z0-9.+-]*|zlib1g'
# one Depends entry: a library, or a library with a minimum version (libc6 only), or an alternative "a | b"
DEP_REGEX="^(libc6 \\(>= [0-9]+(\\.[0-9]+)*\\)|($DEP_NAME)( \\| ($DEP_NAME))*)\$"

desktop() {
  cat <<'DESK'
[Desktop Entry]
Type=Application
Version=1.0
Name=IBIRAPAY PDV
Comment=Ponto de venda IBIRAPAY
Exec=/usr/bin/ibirapay-pdv
Icon=com.ibirapay.ibirapay_pdv
Terminal=false
Categories=Office;Finance;
StartupWMClass=com.ibirapay.ibirapay_pdv
DESK
}
metainfo() { # $1 = X.Y.Z, $2 = release date (the commit date): what the Software Center shows for the package
  cat <<META
<?xml version="1.0" encoding="UTF-8"?>
<component type="desktop-application">
  <id>com.ibirapay.ibirapay_pdv</id>
  <name>IBIRAPAY PDV</name>
  <summary>Ponto de venda IBIRAPAY: receba em Bitcoin e stablecoins</summary>
  <metadata_license>CC0-1.0</metadata_license>
  <project_license>GPL-3.0-or-later</project_license>
  <developer_name>IBIRAPAY</developer_name>
  <description>
    <p>O caixa da sua loja no computador: venda, cobre em Bitcoin pela rede Lightning e em stablecoins, e acompanhe o caixa do dia.</p>
    <p>Os dados ficam na pasta pessoal do usuario. Os segredos nao saem do computador.</p>
  </description>
  <launchable type="desktop-id">com.ibirapay.ibirapay_pdv.desktop</launchable>
  <icon type="stock">com.ibirapay.ibirapay_pdv</icon>
  <categories>
    <category>Office</category>
    <category>Finance</category>
  </categories>
  <url type="homepage">https://ibirapay.com</url>
  <provides>
    <binary>ibirapay-pdv</binary>
  </provides>
  <releases>
    <release version="$1" date="$2"/>
  </releases>
  <content_rating type="oars-1.1"/>
</component>
META
}
copyright() {
  printf 'IBIRAPAY PDV\nCopyright (c) IBIRAPAY TECNOLOGIA LTDA.\nLicense: GPL-3.0-or-later.\nhttps://ibirapay.com\n'
}

case ${1:-} in
  --print-desktop) desktop; exit 0 ;;
  --print-depends-regex) printf '%s\n' "$DEP_REGEX"; exit 0 ;;
esac

stage=""; out=""; glibc=""; given=""
while (($#)); do
  case $1 in
    --stage) [[ $# -ge 2 ]] || die "--stage pede um diretório"; stage=$2; shift 2 ;;
    --out) [[ $# -ge 2 ]] || die "--out pede um diretório"; out=$2; shift 2 ;;
    --glibc) [[ $# -ge 2 ]] || die "--glibc pede um valor"; glibc=$2; shift 2 ;;
    --depends) [[ $# -ge 2 ]] || die "--depends pede um valor"; given=$2; shift 2 ;;
    *) die "uso: tool/package-deb.sh --stage <dir> --out <dir> [--glibc X.Y | --depends LINHA]" ;;
  esac
done
[[ -d $stage/app && -f $stage/VERSION && -n $out ]] || die "uso: tool/package-deb.sh --stage <dir> --out <dir> [--glibc X.Y | --depends LINHA]"
command -v dpkg-deb >/dev/null || die "dpkg-deb não encontrado (pacote dpkg)"
repo=$(cd "$(dirname "$0")/.." && pwd)
stage=$(cd "$stage" && pwd); mkdir -p "$out"; out=$(cd "$out" && pwd)
field() { sed -n "s/^$1=//p" "$stage/VERSION" | head -n 1; }
version=$(field version)
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "o .deb só sai com versão X.Y.Z limpa (VERSION diz '$version': build de teste?)"
[[ -x $stage/app/ibirapay_pdv && -f $stage/app/lib/libbreez_sdk_spark_flutter.so && -f $stage/app/ibirapay-pdv.png ]] || die "$stage/app não parece o bundle do PDV (ibirapay_pdv, lib/libbreez_sdk_spark_flutter.so, ibirapay-pdv.png)"
[[ $glibc =~ ^[0-9]+(\.[0-9]+)*$ || -z $glibc ]] || die "--glibc '$glibc' inválido"

# --- Depends, measured: the system libraries the ELF files link, mapped to the package that owns each one on this host
if [[ -n $given ]]; then
  [[ -z $glibc ]] || die "--depends e --glibc juntos não fazem sentido"
  depends=$given
  IFS=, read -r -a parts <<<"$depends"
  for d in "${parts[@]}"; do d=${d# }; [[ $d =~ $DEP_REGEX ]] || die "Depends fora do permitido: '$d'"; done
else
elfs=()
while IFS= read -r -d '' f; do readelf -h "$f" >/dev/null 2>&1 && elfs+=("$f"); done < <(find "$stage/app" -type f -print0)
needed=$(for f in "${elfs[@]}"; do readelf -d "$f" 2>/dev/null | sed -n 's/.*(NEEDED).*\[\(.*\)\]/\1/p'; done | sort -u || true)
deps=()
if [[ -n $glibc ]]; then deps+=("libc6 (>= $glibc)"); else deps+=("libc6"); fi
add() { local p=$1 e; for e in "${deps[@]}"; do [[ $e == "$p" ]] && return; done; deps+=("$p"); }
while IFS= read -r so; do
  [[ -n $so ]] || continue
  [[ -e $stage/app/lib/$so ]] && continue                                   # shipped in the bundle
  case $so in ld-linux*|libc.so.*|libm.so.*|libdl.so.*|libpthread.so.*|librt.so.*) continue ;; esac   # libc6
  path=$(ldconfig -p | sed -n "s|^[[:space:]]*$so (libc6,x86-64) => ||p" | head -n 1)
  [[ -n $path ]] || die "não achei $so neste sistema para saber de qual pacote ele é"
  # as ldconfig prints it first; on a merged-/usr system the package may be registered under /lib while readlink -f says /usr/lib
  pkg=$(dpkg -S "$path" 2>/dev/null | head -n 1 | sed 's/:.*//; s/:amd64$//')
  [[ -n $pkg ]] || pkg=$(dpkg -S "$(readlink -f "$path")" 2>/dev/null | head -n 1 | sed 's/:.*//; s/:amd64$//')
  [[ -n $pkg ]] || die "nenhum pacote dono de $path"
  if [[ $pkg == *t64 ]]; then add "$pkg | ${pkg%t64}"; else add "$pkg"; fi
done <<<"$needed"
depends=$(printf '%s\n' "${deps[@]}" | LC_ALL=C sort | paste -sd, - | sed 's/,/, /g')
for d in "${deps[@]}"; do [[ $d =~ $DEP_REGEX ]] || die "Depends fora do permitido: '$d'"; done
fi

# --- the tree of the package
epoch=${SOURCE_DATE_EPOCH:-$(git -C "$repo" log -1 --format=%ct 2>/dev/null || echo 0)}
export SOURCE_DATE_EPOCH=$epoch
w=$(mktemp -d); trap 'rm -rf "$w"' EXIT
d=$w/pkg
mkdir -p "$d/DEBIAN" "$d/opt" "$d/usr/bin" "$d/usr/share/applications" "$d/usr/share/doc/ibirapay-pdv" "$d/usr/share/metainfo" "$d/usr/share/icons/hicolor/512x512/apps"
cp -a "$stage/app" "$d/opt/ibirapay-pdv"
ln -s /opt/ibirapay-pdv/ibirapay_pdv "$d/usr/bin/ibirapay-pdv"
desktop >"$d/usr/share/applications/com.ibirapay.ibirapay_pdv.desktop"
cp "$stage/app/ibirapay-pdv.png" "$d/usr/share/icons/hicolor/512x512/apps/com.ibirapay.ibirapay_pdv.png"
metainfo "$version" "$(date -u -d "@$epoch" +%Y-%m-%d)" >"$d/usr/share/metainfo/com.ibirapay.ibirapay_pdv.metainfo.xml"
cp "$stage/VERSION" "$d/usr/share/doc/ibirapay-pdv/VERSION"
copyright >"$d/usr/share/doc/ibirapay-pdv/copyright"
chmod -R go-w,u-s,g-s,o-t "$d"
find "$d" -type d -exec chmod 755 {} +
chmod 644 "$d/usr/share/applications/com.ibirapay.ibirapay_pdv.desktop" "$d/usr/share/doc/ibirapay-pdv/VERSION" "$d/usr/share/doc/ibirapay-pdv/copyright" \
  "$d/usr/share/metainfo/com.ibirapay.ibirapay_pdv.metainfo.xml" "$d/usr/share/icons/hicolor/512x512/apps/com.ibirapay.ibirapay_pdv.png"
size=$(du -sk --apparent-size "$d/opt" "$d/usr" | awk '{s+=$1} END {print s}')
cat >"$d/DEBIAN/control" <<CTL
Package: ibirapay-pdv
Version: $version
Architecture: amd64
Maintainer: IBIRAPAY <contact@ibirapay.com>
Installed-Size: $size
Depends: $depends
Section: utils
Priority: optional
Homepage: https://ibirapay.com
Description: IBIRAPAY PDV, ponto de venda
 Ponto de venda IBIRAPAY para computador (Linux, x86_64). Recebe em Bitcoin
 (Lightning) e stablecoins; os dados ficam na pasta pessoal do usuario.
CTL
chmod 755 "$d/DEBIAN"; chmod 644 "$d/DEBIAN/control"
find "$d" -exec touch -h -d "@$epoch" {} +

deb=ibirapay-pdv_${version}_amd64.deb
dpkg-deb --root-owner-group -Zxz --build "$d" "$out/$deb" >/dev/null
echo "$out/$deb"
echo "package-deb: Depends: $depends" >&2
