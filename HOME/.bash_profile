[ "$(tty)" = "/dev/tty1" ] && exec "$HOME/start.sh" >/dev/null
[ -f "$HOME/.bashrc" ] && . "$HOME/.bashrc"
