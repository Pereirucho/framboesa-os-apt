#!/bin/bash
# Framboesa OS - instalador pela internet
#   bash instalar.sh            instala a Framboesa OS sobre o Linux Mint Xfce (e o Belisco)
#   bash instalar.sh belisco    instala so o Belisco (Ubuntu 24.04, Linux Mint 22 e derivados)
# Rode SEM sudo; a senha e pedida quando precisar.
set -e
URL="https://Pereirucho.github.io/framboesa-os-apt"
FPR="F4DA801DCF6B769B1BAC4B598635A17E9C8CE0A6"
MODO="${1:-sistema}"
[ "$(id -u)" = 0 ] && { echo "Rode sem sudo:  bash $0 $*"; exit 1; }
[ "$(uname -m)" = x86_64 ] || { echo "A Framboesa OS precisa de um computador de 64 bits (x86_64)."; exit 1; }
. /etc/os-release
BASE="${UBUNTU_CODENAME:-$VERSION_CODENAME}"
case "$BASE" in
  noble) ;;
  resolute) echo "Aviso: base nova ($BASE), ainda em teste na Framboesa OS." ;;
  *) echo "Este sistema ($PRETTY_NAME) nao e compativel. Use o Linux Mint 22 Xfce."; exit 1 ;;
esac
if [ "$MODO" = sistema ]; then
  [ "$ID" = linuxmint ] || { echo "A Framboesa OS instala sobre o Linux Mint Xfce. Este e: $PRETTY_NAME"; exit 1; }
  if ! command -v xfce4-session >/dev/null; then
    echo "Este Linux Mint nao e a edicao Xfce. A Framboesa OS foi feita para a edicao Xfce."
    read -r -p "Continuar mesmo assim? (s/N) " R </dev/tty
    [ "$R" = s ] || [ "$R" = S ] || exit 1
  fi
fi
curl -fsS -m 15 -o /dev/null "$URL/framboesa-os.gpg" || { echo "Sem acesso a $URL. Confira a internet."; exit 1; }

echo "== Ligando o repositorio da Framboesa OS"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
curl -fsSL "$URL/framboesa-os.gpg" -o "$T/k.gpg"
GOT=$(gpg --show-keys --with-colons "$T/k.gpg" 2>/dev/null | awk -F: '/^fpr:/{print $10; exit}')
[ "$GOT" = "$FPR" ] || { echo "A chave baixada nao e a da Framboesa OS. Nada foi mudado."; exit 1; }
sudo install -D -m 644 "$T/k.gpg" /usr/share/keyrings/framboesa-os.gpg
printf 'Types: deb\nURIs: %s\nSuites: estavel\nComponents: main\nSigned-By: /usr/share/keyrings/framboesa-os.gpg\nArchitectures: amd64\n' "$URL" \
  | sudo tee /etc/apt/sources.list.d/framboesa-os.sources >/dev/null
sudo apt-get update

if [ "$MODO" = belisco ]; then
  sudo apt-get install -y belisco
  echo
  echo "Pronto: o Belisco esta no menu de aplicativos. As versoes novas chegam pela Central de Atualizacoes."
  exit 0
fi

echo "== Baixando a Framboesa OS"
sudo apt-get install -y framboesa-os belisco
if [ -f /etc/fos-release ]; then
  echo "Este computador ja tem a Framboesa OS. Aplicando a versao do repositorio..."
  sudo systemctl start fos-atualizar.service
  echo "Pronto."
  exit 0
fi
echo "== Instalando a Framboesa OS (leva de 20 a 40 minutos; nao desligue o computador)"
sudo bash /usr/lib/fos/fos-install.sh </dev/tty
echo
echo "Terminou. Reinicie o computador para ver a Framboesa OS."
echo "As versoes novas chegam sozinhas pela Central de Atualizacoes."
