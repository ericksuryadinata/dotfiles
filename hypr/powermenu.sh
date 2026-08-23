#!/usr/bin/env bash
pilihan=$(printf "lock\nlogout\nsuspend\nreboot\nshutdown" | fuzzel --dmenu --prompt "power> ")
case "$pilihan" in
  lock)     hyprlock ;;
  logout)   hyprctl dispatch exit ;;
  suspend)  systemctl suspend ;;
  reboot)   systemctl reboot ;;
  shutdown) systemctl poweroff ;;
esac