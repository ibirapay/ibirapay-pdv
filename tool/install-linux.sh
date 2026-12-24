#!/usr/bin/env bash
# Instalação por usuário do IBIRAPAY PDV: sem sudo, sem rede, pode rodar de novo (idempotente).
#   ./install.sh [--prefix DIR]               instala em DIR (padrão: ~/.local)
#   ./install.sh --uninstall [--prefix DIR]   remove o que a instalação criou (os dados do app ficam)
# Cria: DIR/opt/ibirapay-pdv/  DIR/bin/ibirapay-pdv (link)  DIR/share/applications/com.ibirapay.ibirapay_pdv.desktop
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
die() { echo "install: $*" >&2; exit 1; }

prefix=${HOME:?}/.local
action=install
while (($#)); do
  case $1 in
    --prefix) [[ $# -ge 2 ]] || die "--prefix pede um diretório"; prefix=$2; shift 2 ;;
    --prefix=*) prefix=${1#--prefix=}; shift ;;
    --uninstall) action=uninstall; shift ;;
    -h | --help) sed -n '2,6p' "$0"; exit 0 ;;
    *) die "argumento desconhecido: $1 (use --help)" ;;
  esac
done
[[ $prefix == /* ]] || die "--prefix precisa ser um caminho absoluto"
# O caminho vai para o Exec= do .desktop sem aspas: só caracteres que não precisam de escape.
[[ $prefix =~ ^[A-Za-z0-9._/+@-]+$ ]] || die "--prefix só pode ter letras, números e . _ / + @ - (sem espaços)"
prefix=${prefix%/}
app=$prefix/opt/ibirapay-pdv
link=$prefix/bin/ibirapay-pdv
desk=$prefix/share/applications/com.ibirapay.ibirapay_pdv.desktop

if [[ $action == uninstall ]]; then
  if [[ -L $link && $(readlink "$link") == "$app/ibirapay_pdv" ]]; then rm -f "$link"; fi
  rm -rf "$app"
  rm -f "$desk"
  echo "IBIRAPAY PDV removido de $prefix."
  echo "Os dados (banco, segredos, semente) ficam em ~/.local/share/com.ibirapay.ibirapay_pdv; apague à mão só se não precisar deles."
  exit 0
fi

[[ -x $here/app/ibirapay_pdv ]] || die "não achei app/ibirapay_pdv ao lado do install.sh: rode de dentro da pasta extraída"
[[ -f $here/app.sha256 ]] || die "falta app.sha256: pacote incompleto"
if ! (cd "$here/app" && sha256sum --quiet -c ../app.sha256); then die "arquivo do pacote não confere com app.sha256: baixe de novo"; fi

if [[ -e $link || -L $link ]]; then
  if [[ ! -L $link || $(readlink "$link") != "$app/ibirapay_pdv" ]]; then die "$link já existe e não é desta instalação: não vou sobrescrever"; fi
fi

# Avisa (sem barrar) se faltar biblioteca do sistema: o texto do ldd diz qual.
missing=$(ldd "$here/app/ibirapay_pdv" 2>&1 | grep -F 'not found' || true)
if [[ -n $missing ]]; then
  echo "AVISO: o sistema não atende todos os requisitos (veja README.txt):" >&2
  echo "$missing" >&2
fi

mkdir -p "$prefix/opt" "$prefix/bin" "$prefix/share/applications"
tmp=$(mktemp -d "$prefix/opt/.ibirapay-pdv.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
cp -a "$here/app/." "$tmp/"
cp "$here/install.sh" "$tmp/install.sh"
# Defensive: whatever the package carried, the installed tree has no setuid/setgid/sticky and nothing group/other-writable
# (chmod -R does not follow symlinks; the executable bits stay).
chmod -R u-s,g-s,o-t,go-w "$tmp"
chmod 755 "$tmp"
rm -rf "$app"
mv "$tmp" "$app"

ln -sfn "$app/ibirapay_pdv" "$link"

cat >"$desk.tmp" <<DESK
[Desktop Entry]
Type=Application
Version=1.0
Name=IBIRAPAY PDV
Comment=Ponto de venda IBIRAPAY
Exec=$link
Icon=$app/ibirapay-pdv.png
Terminal=false
Categories=Office;Finance;
StartupWMClass=com.ibirapay.ibirapay_pdv
DESK
mv "$desk.tmp" "$desk"

echo "IBIRAPAY PDV instalado em $app"
echo "Abra pelo menu de aplicativos, ou rode: $link"
case ":$PATH:" in *":$prefix/bin:"*) ;; *) echo "(para digitar só 'ibirapay-pdv', ponha $prefix/bin no PATH)" ;; esac
echo "Para remover: $app/install.sh --uninstall"
