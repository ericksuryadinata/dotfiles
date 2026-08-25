#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$HOME/.config"
LOCAL_BIN="$HOME/.local/bin"
SYSTEMD_USER="$CONFIG/systemd/user"

link() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$src" ]; then
    echo "ok: $dst"
    return
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    echo "backup: $dst -> $dst.bak"
    mv -f "$dst" "$dst.bak"
  fi
  ln -s "$src" "$dst"
  echo "linked: $dst -> $src"
}

# --- app configs ---
link "$DOTFILES/hypr" "$CONFIG/hypr"
link "$DOTFILES/kitty" "$CONFIG/kitty"
link "$DOTFILES/waybar" "$CONFIG/waybar"
link "$DOTFILES/oh-my-posh" "$CONFIG/oh-my-posh"

chmod +x "$DOTFILES/hypr/scripts/lid-handler" "$DOTFILES/hypr/powermenu.sh"

# --- sync-work scripts ---
mkdir -p "$LOCAL_BIN"
chmod +x "$DOTFILES/syncwork/sync-work" "$DOTFILES/syncwork/sync-work-status" "$DOTFILES/syncwork/sync-work-watch"
for f in sync-work sync-work-status sync-work-watch; do
  link "$DOTFILES/syncwork/$f" "$LOCAL_BIN/$f"
done

# --- systemd user units ---
for f in sync-work.service sync-work.timer; do
  link "$DOTFILES/syncwork/$f" "$SYSTEMD_USER/$f"
done

systemctl --user daemon-reload
systemctl --user enable --now sync-work.timer

# --- zsh ---
link "$DOTFILES/zsh/zshrc" "$HOME/.zshrc"

echo "done"
