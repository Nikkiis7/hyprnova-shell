#!/usr/bin/env bash
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
T=/usr/share/sddm/themes/sddm-astronaut-theme

if ! pacman -Q sddm >/dev/null 2>&1; then
  echo "sddm não está instalado: sudo pacman -S sddm"
  exit 1
fi
if [ ! -d "$T" ]; then
  echo "tema não instalado: yay -S sddm-astronaut-theme"
  exit 1
fi

sudo mkdir -p /etc/sddm.conf.d
sudo cp "$HERE"/conf.d/*.conf /etc/sddm.conf.d/
sudo cp "$HERE"/theme-config/metadata.desktop "$T"/
sudo cp "$HERE"/theme-config/Themes/*.conf "$T"/Themes/
sudo systemctl enable sddm
echo "Pronto. O tema aparece no próximo boot (ou teste antes, sem reiniciar:)"
echo "  sddm-greeter-qt6 --test-mode --theme $T"
