[ "$(tty)" = "/dev/tty1" ] && exec dbus-run-session -- labwc >/dev/null
[ -f "$HOME/.bashrc" ] && . "$HOME/.bashrc"
