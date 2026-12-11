#!/usr/bin/env bash
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "[1/6] Installation des paquets CLI & Pentest..."
sudo apt update && sudo apt install -y \
  kitty fastfetch eza bat zoxide fzf ripgrep jq httpie btop \
  zsh-autosuggestions fonts-jetbrains-mono seclists curl unzip

echo "[2/6] Optimisation memoire & wordlists..."
grep -q "vm.swappiness" /etc/sysctl.conf || echo "vm.swappiness=10" | sudo tee -a /etc/sysctl.conf
sudo sysctl -p >/dev/null
[ -f /usr/share/wordlists/rockyou.txt.gz ] && sudo gunzip -k /usr/share/wordlists/rockyou.txt.gz 2>/dev/null || true

echo "[3/6] Configuration Xfce..."
xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/inactivity-on-ac -n -t int -s 0
xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/dpms-enabled -n -t bool -s false
xfconf-query -c xfce4-screensaver -p /saver/enabled -n -t bool -s false
xfconf-query -c xfce4-screensaver -p /lock/enabled -n -t bool -s false
xfconf-query -c xfwm4 -p /general/use_compositing -n -t bool -s true
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary><Alt>t" -n -t string -s "kitty --start-as=maximized"

mkdir -p ~/Pictures/Wallpapers
if [ -f "$DOTFILES_DIR/assets/wallpaper.jpg" ]; then
  cp "$DOTFILES_DIR/assets/wallpaper.jpg" ~/Pictures/Wallpapers/wallpaper.jpg
  for prop in $(xfconf-query -c xfce4-desktop -p /backdrop -l 2>/dev/null | grep last-image); do
    xfconf-query -c xfce4-desktop -p "$prop" -s "$HOME/Pictures/Wallpapers/wallpaper.jpg"
  done
fi

echo "[4/6] Installation JetBrainsMono Nerd Font..."
if ! fc-list | grep -qi "JetBrainsMono"; then
  mkdir -p ~/.local/share/fonts
  curl -fLo ~/.local/share/fonts/JetBrainsMono.zip https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
  unzip -o ~/.local/share/fonts/JetBrainsMono.zip -d ~/.local/share/fonts
  rm -f ~/.local/share/fonts/JetBrainsMono.zip
  fc-cache -fv >/dev/null
fi

echo "[5/6] Deploiement Kitty, Fastfetch et Zsh..."
mkdir -p ~/.config/kitty ~/.config/fastfetch
cp "$DOTFILES_DIR/kitty/kitty.conf" ~/.config/kitty/kitty.conf
cp "$DOTFILES_DIR/fastfetch/config.jsonc" ~/.config/fastfetch/config.jsonc
[ -f "$DOTFILES_DIR/assets/logo.webp" ] && cp "$DOTFILES_DIR/assets/logo.webp" ~/.config/fastfetch/logo.webp
cp "$DOTFILES_DIR/zsh/.zshrc" ~/.zshrc

echo "[6/6] Shell par defaut -> Zsh..."
sudo chsh -s /usr/bin/zsh "$USER"

echo "Fini ! Ferme ce terminal et appuie sur Ctrl+Alt+T."
