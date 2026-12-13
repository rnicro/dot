#[ "$(tty)" = "/dev/tty1" ] && exec "$HOME/start.sh" >/dev/null
[ "$(tty)" = "/dev/tty1" ] && exec labwc >/dev/null
[ -f "$HOME/.bashrc" ] && . "$HOME/.bashrc"
