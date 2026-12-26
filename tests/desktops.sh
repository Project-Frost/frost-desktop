#!/bin/bash
# The list of desktops on the sign-in screen, in a directory of its own. Run it as a normal user.
set -euo pipefail
cd "$(dirname "$0")/.."
(( EUID != 0 ))
r=$(mktemp -d); trap 'rm -rf -- "$r"' EXIT
export FROST_ROOT=$r
bash install.sh "$r" >/dev/null
mkdir -p "$r"/usr/share/xsessions "$r"/var/lib/sddm "$r"/home/a/.config/frost
touch "$r"/usr/share/wayland-sessions/{plasma,gnome,niri,hyprland,hyprland-uwsm,sway}.desktop "$r/usr/share/xsessions/xfce.desktop"
printf '[Last]\nSession=/usr/share/wayland-sessions/frost-retro.desktop\nUser=a\n' >"$r/var/lib/sddm/state.conf"
mkdir "$r/stub"
printf '#!/bin/sh\nexit 1\n' >"$r/stub/pacman"
chmod +x "$r/stub/pacman"
export PATH=$r/stub:$PATH
sessions() { python3 bin/frost-sessions "$@"; }
is() {
    test "$(cd "$r/var/lib/frost/sessions" && echo {wayland,x11}/*.desktop)" = "$1"
    grep -qx "Session=/var/lib/frost/sessions/$2.desktop" "$r/var/lib/sddm/state.conf"
}
echo hyprland-serpantinum >"$r/etc/frost-flavor"
echo kde >"$r/home/a/.config/frost/session"
sessions migrate
is 'wayland/00-frost.desktop wayland/frost-retro.desktop wayland/plasma.desktop wayland/sway.desktop x11/xfce.desktop' wayland/frost-retro
sessions add frost-zero
sessions remove frost-retro
rm "$r/usr/share/wayland-sessions/sway.desktop"
sessions sync
is 'wayland/00-frost.desktop wayland/frost-zero.desktop wayland/plasma.desktop x11/xfce.desktop' wayland/00-frost
sessions remove kde
sessions remove frost
! sessions remove frost-zero 2>/dev/null
! sessions add nope 2>/dev/null
is 'wayland/frost-zero.desktop x11/xfce.desktop' wayland/frost-zero
echo 'desktops: ok'
