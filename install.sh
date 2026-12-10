#!/usr/bin/env bash
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
STAMP=$(date +%Y%m%d-%H%M%S)

echo "==> Dependências (Arch)"
echo "    sudo pacman -S hyprland kitty fastfetch networkmanager python python-pillow libnotify rsync jq imagemagick"
echo "    AUR: quickshell (ou quickshell-git), ttf-iosevka-nerd; opcional: inter-font, yazi, btop, cava"
read -rp "Continuar a instalação dos arquivos? [s/N] " r
[[ "$r" =~ ^[sS]$ ]] || exit 0

echo "==> Quickshell -> ~/.config/quickshell"
if [ -d ~/.config/quickshell ]; then
  mv ~/.config/quickshell ~/.config/quickshell.bak-$STAMP
  echo "    backup em ~/.config/quickshell.bak-$STAMP"
fi
mkdir -p ~/.config/quickshell
cp -r "$HERE"/quickshell/. ~/.config/quickshell/

echo "==> Scripts -> ~/.local/bin"
mkdir -p ~/.local/bin
cp "$HERE"/bin/* ~/.local/bin/
chmod +x ~/.local/bin/*

echo "==> Kitty"
mkdir -p ~/.config/kitty
cp "$HERE"/kitty/opacity.conf ~/.config/kitty/ 2>/dev/null || true
grep -q 'include opacity.conf' ~/.config/kitty/kitty.conf 2>/dev/null || echo 'include opacity.conf' >> ~/.config/kitty/kitty.conf

echo "==> Fastfetch"
mkdir -p ~/.config/fastfetch
[ -f "$HERE"/fastfetch/config.jsonc.orig ] && [ ! -f ~/.config/fastfetch/config.jsonc.orig ] && cp "$HERE"/fastfetch/config.jsonc.orig ~/.config/fastfetch/

# waybar-color exige este arquivo
mkdir -p ~/.config/waybar
[ -f ~/.config/waybar/style.css ] || echo '@define-color accent #89b4fa;' > ~/.config/waybar/style.css

echo "==> Yazi e Neovim"
for app in yazi nvim; do
  if [ -d "$HERE/$app" ]; then
    [ -d ~/.config/$app ] && mv ~/.config/$app ~/.config/$app.bak-$STAMP && echo "    backup de $app em ~/.config/$app.bak-$STAMP"
    mkdir -p ~/.config/$app
    cp -r "$HERE/$app"/. ~/.config/$app/
  fi
done

echo
echo "Inicie com: quickshell   (adicione 'exec-once' no Hyprland para iniciar com a sessão)"

# --- hyprnova-extras ---
HN_DIR="$(cd "$(dirname "$0")" && pwd)"
[ -f "$HOME/.config/wall-accents.conf" ] || cp "$HN_DIR/config/wall-accents.conf" "$HOME/.config/wall-accents.conf"

# --- hyprnova-hypr ---
echo "==> Hyprland -> ~/.config/hypr"
mkdir -p ~/.config/hypr
SRC="$HN_DIR/hypr/hyprland.lua"
[ -f "$SRC" ] || SRC="$HN_DIR/hypr/hyprland.lua.example"
if [ -f "$SRC" ]; then
  if [ -f ~/.config/hypr/hyprland.lua ]; then
    cp ~/.config/hypr/hyprland.lua ~/.config/hypr/hyprland.lua.bak-$STAMP
    echo "    backup em ~/.config/hypr/hyprland.lua.bak-$STAMP"
  fi
  cp "$SRC" ~/.config/hypr/hyprland.lua
fi
for f in hypridle.conf hyprpaper.conf; do
  if [ -f "$HN_DIR/hypr/$f" ]; then
    [ -f ~/.config/hypr/$f ] && cp ~/.config/hypr/$f ~/.config/hypr/$f.bak-$STAMP
    cp "$HN_DIR/hypr/$f" ~/.config/hypr/$f
  fi
done
echo "Pronto. Reinicie a sessão do Hyprland (ou rode: hyprctl reload)."
