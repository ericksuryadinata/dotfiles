#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "== apt packages =="
sudo apt update
sudo apt install -y \
  git curl wget gnupg pinentry-curses openssh-client ca-certificates zsh jq \
  hyprland hyprland-qtutils hypridle hyprlock hyprpaper hyprpolkitagent xdg-desktop-portal-hyprland \
  waybar kitty fuzzel nautilus mako-notifier network-manager-gnome swaybg \
  grim slurp brightnessctl playerctl libinput-tools

echo "== google chrome & vscode (.deb resmi, selalu versi terbaru) =="
tmp="$(mktemp -d)"
wget -qO "$tmp/chrome.deb" https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
sudo apt install -y "$tmp/chrome.deb"
wget -qO "$tmp/vscode.deb" "https://code.visualstudio.com/sha/download?build=stable&os=linux-deb-x64"
sudo apt install -y "$tmp/vscode.deb"
rm -rf "$tmp"

echo "== repo pihak ketiga lain (php-sury, onlyoffice, claude-desktop) =="
echo "   script ini nggak nge-setup repo/GPG key-nya (biar nggak salah tebak instruksi vendor)."
echo "   kalau repo-nya udah ada di /etc/apt/sources.list.d/, paketnya otomatis ke-install:"
[ -f /etc/apt/sources.list.d/php.list ] && sudo apt install -y php8.2 php8.5 php8.2-cli php8.5-cli \
  || echo "   - skip php8.2/php8.5: /etc/apt/sources.list.d/php.list belum ada, setup dulu dari packages.sury.org"
[ -f /etc/apt/sources.list.d/onlyoffice.list ] && sudo apt install -y onlyoffice-desktopeditors \
  || echo "   - skip onlyoffice-desktopeditors: onlyoffice.list belum ada, setup dulu dari onlyoffice.com"
[ -f /etc/apt/sources.list.d/claude-desktop.list ] && sudo apt install -y claude-desktop \
  || echo "   - skip claude-desktop: claude-desktop.list belum ada, setup dulu dari claude.ai"

echo "== rclone (installer resmi, biar selalu versi terbaru bukan versi apt yang basi) =="
command -v rclone >/dev/null || curl -fsSL https://rclone.org/install.sh | sudo bash

echo "== composer =="
if ! command -v composer >/dev/null; then
  php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"
  php -r "if (hash_file('sha384', 'composer-setup.php') === file_get_contents('https://composer.github.io/installer.sig')) { echo 'installer verified'.PHP_EOL; } else { echo 'installer corrupt'.PHP_EOL; unlink('composer-setup.php'); exit(1); }"
  sudo php composer-setup.php --install-dir=/usr/local/bin --filename=composer
  rm -f composer-setup.php
fi

echo "== oh-my-zsh =="
[ -d "$HOME/.oh-my-zsh" ] || sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended

echo "== oh-my-zsh plugins =="
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
[ -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ] || git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
[ -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ] || git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"

echo "== oh-my-posh (installer resmi, biar selalu versi terbaru) =="
command -v oh-my-posh >/dev/null || curl -s https://ohmyposh.dev/install.sh | bash -s

echo "== fnm (installer resmi, biar selalu versi terbaru) =="
command -v fnm >/dev/null || curl -fsSL https://fnm.vercel.app/install | bash

echo "== identitas git (dipakai buat ssh & gpg key) =="
GIT_NAME="$(git config --global user.name || true)"
GIT_EMAIL="$(git config --global user.email || true)"
if [ -z "$GIT_NAME" ]; then
  read -rp "   git config --global user.name belum diset, isi nama: " GIT_NAME
  git config --global user.name "$GIT_NAME"
fi
if [ -z "$GIT_EMAIL" ]; then
  read -rp "   git config --global user.email belum diset, isi email: " GIT_EMAIL
  git config --global user.email "$GIT_EMAIL"
fi

echo "== ssh key =="
SSH_KEY="$HOME/.ssh/id_ed25519"
if [ -f "$SSH_KEY" ]; then
  echo "   ssh key udah ada: $SSH_KEY"
else
  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh"
  echo "   bikin ssh key baru, ikutin prompt buat isi passphrase-nya:"
  ssh-keygen -t ed25519 -C "$GIT_EMAIL" -f "$SSH_KEY"
fi
eval "$(ssh-agent -s)" >/dev/null
ssh-add "$SSH_KEY"
echo "   public key (copas ke github/gitlab/dll):"
cat "$SSH_KEY.pub"

echo "== gpg key =="
GPG_KEY_ID="$(gpg --list-secret-keys --with-colons "$GIT_EMAIL" 2>/dev/null | awk -F: '/^sec/ {print $5; exit}')"
if [ -n "$GPG_KEY_ID" ]; then
  echo "   gpg key udah ada: $GPG_KEY_ID"
else
  echo "   bikin gpg key baru, ikutin prompt buat isi passphrase-nya:"
  gpg --quick-generate-key "$GIT_NAME <$GIT_EMAIL>" future-default default 1y
  GPG_KEY_ID="$(gpg --list-secret-keys --with-colons "$GIT_EMAIL" 2>/dev/null | awk -F: '/^sec/ {print $5; exit}')"
fi
if [ -n "$GPG_KEY_ID" ]; then
  if [ -z "$(git config --global user.signingkey || true)" ]; then
    git config --global user.signingkey "$GPG_KEY_ID"
    git config --global commit.gpgsign true
    echo "   git di-config buat sign commit pakai key $GPG_KEY_ID"
  fi
  echo "   public gpg key (copas ke github/gitlab/dll):"
  gpg --armor --export "$GPG_KEY_ID"
fi

echo "== symlink config dotfiles =="
"$DOTFILES/install.sh"

echo
echo "bootstrap selesai. buka shell baru (atau 'exec zsh') buat load semuanya, terus login-manager/reboot buat masuk sesi Hyprland."
