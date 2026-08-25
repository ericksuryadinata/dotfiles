# dotfiles

Hyprland desktop config (multi-monitor + laptop lid docking) plus a Work-folder
sync setup (rclone + systemd timer, status shown in waybar).

New machine setup: `./bootstrap.sh` — installs apt packages, Chrome/VSCode,
rclone, composer, oh-my-zsh (+ zsh-autosuggestions, zsh-syntax-highlighting),
oh-my-posh, fnm, then calls `install.sh`.

`./install.sh` (also runs standalone if tools are already installed) —
symlinks configs into `~/.config` (hypr, kitty, waybar, oh-my-posh), `.zshrc`,
scripts into `~/.local/bin`, systemd units into `~/.config/systemd/user`.

Repo is assumed to live at `~/dotfiles` — scripts/configs reference that path
directly (e.g. hyprland.conf's lid-switch bind, zshrc's aliases source line).

php-sury, onlyoffice, and claude-desktop apt repos are NOT set up by
bootstrap.sh (avoids guessing vendor GPG-key instructions) — add those
manually first if you need php8.2/php8.5, OnlyOffice, or Claude Desktop.

## Shorthand commands

- **"push"** — commit the relevant changes, `git pull`, then `git push`. Still
  confirm with the user before the actual push, per standard git safety rules.
