if [ -t 0 ] && [ "$(tty)" = /dev/tty8 ] && [ -f "/run/frost-gnome-$(id -u)" ]; then
    exec /usr/bin/frost-gnome >"$HOME/frost-gnome.log" 2>&1
fi
