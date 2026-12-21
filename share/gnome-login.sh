if [ -t 0 ] && [ "$(tty)" = /dev/tty8 ] && [ -f "/run/frost-gnome-$(id -u)" ]; then
    exec /usr/bin/frost-gnome >"$HOME/frost-gnome.log" 2>&1
fi
if [ -t 0 ] && [ "$(tty)" = /dev/tty9 ] && [ -f "/run/frost-kde-$(id -u)" ]; then
    for attempt in $(seq 1 100); do
        [ "$(cat /sys/class/tty/tty0/active)" = tty9 ] && break
        sleep .1
    done
    [ "$(cat /sys/class/tty/tty0/active)" = tty9 ] || exit 1
    export XDG_CURRENT_DESKTOP=KDE XDG_SESSION_TYPE=wayland KDE_FULL_SESSION=true KDE_SESSION_VERSION=6
    if grep -qs '^QEMU' /sys/class/dmi/id/sys_vendor; then
        export QT_QUICK_BACKEND=software LIBGL_ALWAYS_SOFTWARE=1 LP_NUM_THREADS=2
    fi
    exec dbus-run-session -- kwin_wayland --xwayland --no-kactivities plasmashell >"$HOME/frost-kde.log" 2>&1
fi
