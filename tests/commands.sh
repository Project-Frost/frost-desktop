#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export XDG_CONFIG_HOME=$tmp PATH="$tmp:$PATH"
unset FROST_BUS
for name in niri Hyprland gnome-shell kwin_wayland plasmashell; do
    printf '#!/bin/sh\nexit 0\n' >"$tmp/$name"
    chmod +x "$tmp/$name"
done
for name in gnome niri hyprland kde; do
    bash bin/frost-env change "$name"
    test "$(bash bin/frost-env status)" = "$name"
done
for alias in plasma kde-plasma; do
    bash bin/frost-env change "$alias"
    test "$(bash bin/frost-env status)" = kde
done
bash bin/frost-env setdefault
! bash bin/frost-env change unknown
test "$(bash bin/frost-env status)" = frost
cat >"$tmp/gdbus" <<'STUB'
#!/bin/bash
[[ $DBUS_SESSION_BUS_ADDRESS == test-host && ${!#} == niri ]]
STUB
chmod +x "$tmp/gdbus"
export FROST_BUS=test-host
bash bin/frost-env change niri
printf '#!/bin/sh\nexit 1\n' >"$tmp/sudo"
printf '#!/bin/sh\ntest "$1" = /usr/bin/frost-gnome-seat\n' >"$tmp/pkexec"
chmod +x "$tmp/sudo" "$tmp/pkexec"
bash bin/frost-env change gnome
test "$(bash bin/frost-env status)" = gnome
printf '#!/bin/sh\nexit 1\n' >"$tmp/pkexec"
! bash bin/frost-env change gnome
test "$(bash bin/frost-env status)" = gnome
unset FROST_BUS
bash bin/frost-env setdefault
test "$(bash bin/frost-env status)" = frost
bash install.sh "$tmp/root"
test -x "$tmp/root/usr/bin/frost-app"
test -x "$tmp/root/usr/bin/frost-action"
test -s "$tmp/root/usr/share/frost-desktop/icons/files.svg"
test -s "$tmp/root/usr/share/kwin/scripts/frosttasks/contents/code/main.js"
for asset in hyprland.lua hyprlock.conf foot.ini frost_hypr.py Dock.qml Panel.qml Overview.qml Alpenglow.png; do
    test -s "$tmp/root/usr/share/frost-desktop/$asset"
done
grep -q '^DesktopNames=Hyprland' "$tmp/root/usr/share/wayland-sessions/00-frost.desktop"
config="$tmp/root/usr/share/frost-desktop/hyprland.lua"
test -x "$tmp/root/usr/bin/frost-serpantinum"
test -s "$tmp/root/usr/share/frost-desktop/darkshadows.lua"
test -x "$tmp/root/usr/share/frost-desktop/serpantinum.sh"
# Switching shells with sudo stubbed: the old shell goes only after the new one works.
if (( EUID != 0 )); then
    printf '#!/bin/sh\necho "$*" >>"%s/calls"\nexit "$(cat "%s/result")"\n' "$tmp" "$tmp" >"$tmp/sudo"
    export HOME=$tmp/home
    mkdir -p "$HOME"
    test "$(bash bin/frost-changeshell)" = serpantinum
    ! bash bin/frost-changeshell unknown
    echo 1 >"$tmp/result"
    ! bash bin/frost-changeshell darkshadows
    ! grep -q 'remove serpantinum' "$tmp/calls"
    test "$(bash bin/frost-changeshell)" = serpantinum
    echo 0 >"$tmp/result"
    mkdir -p "$HOME"/.config/{hypr,quickshell/rice-desktop} "$HOME/.local/bin"
    touch "$HOME/.config/hypr/hyprland.lua" "$HOME/.config/quickshell/rice-desktop/shell.qml" "$HOME/.local/bin/rice-desktop"
    chmod +x "$HOME/.local/bin/rice-desktop"
    bash bin/frost-changeshell darkshadows
    test "$(tail -1 "$tmp/calls")" = '/usr/bin/frost-shell-files remove serpantinum'
    test "$(bash bin/frost-changeshell)" = darkshadows
fi
test -x "$tmp/root/usr/bin/frost-welcome"
test -s "$tmp/root/usr/share/frost-desktop/Welcome.qml"
grep -Fxq 'run("SUPER + Q", "kitty")' "$config"
grep -Fxq 'hl.bind("SUPER + C", d.window.close())' "$config"
grep -Fxq 'run("SUPER + E", "frost-app files")' "$config"
grep -Fxq 'run("SUPER + R", "frost-action apps")' "$config"
test "$(grep -Fc '"SUPER + SHIFT + S"' "$config")" = 1
grep -Fq 'workspace = "special:magic"' "$config"
if grep -Ei 'konsole|dolphin|krunner|systemsettings' "$config"; then exit 1; fi
