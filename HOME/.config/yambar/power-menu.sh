#!/bin/sh

choice=$(printf 'Lock\nSuspend\nReboot\nShutdown\n' | fuzzel --dmenu --lines=4 --only-match --prompt='session ▸ ' --placeholder='') || exit 0

case "$choice" in
    Lock)     exec wlock ;;
    Suspend)  exec loginctl suspend ;;
    Reboot)   exec loginctl reboot ;;
    Shutdown) exec loginctl poweroff ;;
esac
