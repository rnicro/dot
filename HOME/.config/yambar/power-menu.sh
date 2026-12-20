#!/bin/sh

choice=$(printf 'Lock\nLogout\nSuspend\nReboot\nShutdown\n' | fuzzel --dmenu \
    --prompt="session ▸ " \
    --background="150e10f0" \
    --text-color="ebd8d3ff" \
    --prompt-color="e89f43ff" \
    --input-color="ebd8d3ff" \
    --match-color="e89f43ff" \
    --selection-color="7d1a2eff" \
    --selection-text-color="ebd8d3ff" \
    --border-color="47353bff" \
    --border-width=1 \
    --border-radius=0)

case "$choice" in
    Lock)     swaylock -c 150e10 ;; # swap for your locker if different
    Logout)   labwc --exit ;;
    Suspend)  loginctl suspend ;;
    Reboot)   loginctl reboot ;;
    Shutdown) loginctl poweroff ;;
esac
