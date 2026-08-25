alias ws='systemctl --user start --no-block sync-work.service && echo "sinkron jalan di background"'
alias wsl='tail -50 ~/.local/state/rclone/work.log'
alias wss='systemctl --user status sync-work.service'
alias wsw='~/.local/bin/sync-work-watch'

alias php82='sudo update-alternatives --set php /usr/bin/php8.2'
alias php85='sudo update-alternatives --set php /usr/bin/php8.5'
alias composer82='php8.2 /usr/local/bin/composer'
