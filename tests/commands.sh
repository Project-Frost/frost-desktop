#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export XDG_CONFIG_HOME=$tmp PATH="$tmp:$PATH"
for name in niri Hyprland gnome-session startplasma-wayland; do
    printf '#!/bin/sh\necho "%s"\n' "$name" >"$tmp/$name"
    chmod +x "$tmp/$name"
done
for name in gnome niri hyprland; do
    bash bin/frost-env change "$name"
    test "$(bash bin/frost-env status)" = "$name"
    case $name in
        gnome) test "$(bash bin/frost-session)" = gnome-session ;;
        hyprland) test "$(bash bin/frost-session)" = Hyprland ;;
        niri) test "$(bash bin/frost-session)" = niri ;;
    esac
done
bash bin/frost-env setdefault
! bash bin/frost-env change unknown
test "$(bash bin/frost-env status)" = frost
bash install.sh "$tmp/root"
test -x "$tmp/root/usr/bin/frost-app"
test -s "$tmp/root/usr/share/frost-desktop/Aurora.png"
