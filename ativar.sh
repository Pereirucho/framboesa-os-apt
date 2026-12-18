#!/bin/bash
# Liga as atualizacoes da Framboesa OS pela Central de Atualizacoes.
# Rode SEM sudo:  bash ativar.sh
set -e
URL="https://Pereirucho.github.io/framboesa-os-apt"
FPR="F4DA801DCF6B769B1BAC4B598635A17E9C8CE0A6"
[ "$(id -u)" = 0 ] && { echo "Rode sem sudo: bash $0"; exit 1; }
[ -f /etc/fos-release ] || { echo "Este computador nao tem a Framboesa OS."; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
curl -fsSL "$URL/framboesa-os.gpg" -o "$T/k.gpg"
GOT=$(gpg --show-keys --with-colons "$T/k.gpg" 2>/dev/null | awk -F: '/^fpr:/{print $10; exit}')
[ "$GOT" = "$FPR" ] || { echo "A chave baixada nao e a da Framboesa OS. Nada foi mudado."; exit 1; }
sudo install -D -m 644 "$T/k.gpg" /usr/share/keyrings/framboesa-os.gpg
printf 'Types: deb\nURIs: %s\nSuites: estavel\nComponents: main\nSigned-By: /usr/share/keyrings/framboesa-os.gpg\n' "$URL" \
  | sudo tee /etc/apt/sources.list.d/framboesa-os.sources >/dev/null
sudo apt-get update
sudo apt-get install -y framboesa-os belisco
echo "Pronto. As proximas versoes chegam pela Central de Atualizacoes."
