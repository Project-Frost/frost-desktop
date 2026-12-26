#!/bin/bash
set -euo pipefail
root=${1:-/}
cd "$(dirname "$0")"
install -d "$root"/{usr/bin,usr/share/{applications,wayland-sessions,frost-desktop,sddm/themes/frost},etc/{xdg/autostart,sddm.conf.d}}
install -m755 bin/* "$root/usr/bin/"
install -Dm644 share/kitty.conf "$root/etc/xdg/kitty/kitty.conf"
install -m755 share/serpantinum.sh "$root/usr/share/frost-desktop/"
install -m644 share/hyprland.lua share/darkshadows.lua share/foot.ini share/hyprlock.conf share/frost_hypr.py share/darkshadows-frost.py "$root/usr/share/frost-desktop/"
install -m644 share/*.qml share/*.css share/*.js share/*.png share/*.svg \
    "$root/usr/share/frost-desktop/" 2>/dev/null || install -m644 share/* "$root/usr/share/frost-desktop/"

# SDDM greeter: ship the QML theme plus a tiny sddm.conf.d drop-in that
# makes it the default. Alpenglow.png and logo.png are copied into the theme
# directory so SDDM, which cannot escape its theme root, can find them.
install -m644 share/sddm-theme/* "$root/usr/share/sddm/themes/frost/"
install -m644 share/Alpenglow.png share/logo.png "$root/usr/share/sddm/themes/frost/"
install -m644 share/retro/{login.jpg,orb.svg} "$root/usr/share/sddm/themes/frost/"
cat >"$root/etc/sddm.conf.d/10-frost.conf" <<'END'
[Theme]
Current=frost
[General]
Numlock=on
[Wayland]
SessionDir=/var/lib/frost/sessions/wayland
[X11]
SessionDir=/var/lib/frost/sessions/x11
END
# frost-sessions fills these directories with the desktops that were chosen.
install -d "$root/var/lib/frost/sessions/"{wayland,x11} "$root/usr/share/libalpm/hooks"
cat >"$root/usr/share/libalpm/hooks/zz-frost-sessions.hook" <<'END'
[Trigger]
Operation = Install
Operation = Upgrade
Operation = Remove
Type = Path
Target = usr/share/wayland-sessions/*.desktop
Target = usr/share/xsessions/*.desktop

[Action]
Description = Listing your desktops for the sign-in screen...
When = PostTransaction
Exec = /usr/bin/frost-sessions sync
END
cat >"$root/usr/share/wayland-sessions/00-frost.desktop" <<'END'
[Desktop Entry]
Name=Frost Desktop
Comment=Frost session selector
Type=Application
Exec=/usr/bin/frost-session
DesktopNames=Hyprland
END
# Their own starters expect a systemd user session. Start them directly.
cat >"$root/usr/share/wayland-sessions/frost-gnome.desktop" <<'END'
[Desktop Entry]
Name=GNOME (Frost)
Type=Application
Exec=/usr/bin/frost-gnome
TryExec=gnome-shell
DesktopNames=GNOME
END
cat >"$root/usr/share/wayland-sessions/frost-niri.desktop" <<'END'
[Desktop Entry]
Name=niri (Frost)
Type=Application
Exec=dbus-run-session -- niri --session
TryExec=niri
DesktopNames=niri
END
# Frost Retro
cat >"$root/usr/share/wayland-sessions/frost-retro.desktop" <<'END'
[Desktop Entry]
Name=Frost Retro
Comment=Glass windows, a taskbar and a Start menu
Type=Application
Exec=/usr/bin/frost-retro
TryExec=/usr/bin/kwin_wayland
DesktopNames=KDE
END
retro="$root/usr/share/frost-desktop/retro"
install -d "$retro" "$root/usr/share/aurorae/themes/FrostRetro" "$root/usr/share/kwin/scripts/frostretro/contents/code"
install -m644 share/retro/*.* share/retro/{kwinrc,kdeglobals,kglobalshortcutsrc,kscreenlockerrc} "$retro/"
install -m644 share/retro/theme/* "$root/usr/share/aurorae/themes/FrostRetro/"
install -m644 share/retro/kwin/metadata.json "$root/usr/share/kwin/scripts/frostretro/"
install -m644 share/retro/kwin/main.js "$root/usr/share/kwin/scripts/frostretro/contents/code/"
# Frost Zero
cat >"$root/usr/share/wayland-sessions/frost-zero.desktop" <<'END'
[Desktop Entry]
Name=Frost Zero
Comment=Tiling windows, a thin bar and themes, made for the keyboard
Type=Application
Exec=/usr/bin/frost-zero-session
TryExec=/usr/bin/start-hyprland
DesktopNames=Hyprland
END
install -d "$root/usr/share/frost-desktop/zero/backgrounds"
install -m644 share/zero/*.* "$root/usr/share/frost-desktop/zero/"
install -m644 share/zero/backgrounds/midnight-ridges.jpg "$root/usr/share/sddm/themes/frost/zero.jpg"
install -m644 share/zero/backgrounds/*.jpg "$root/usr/share/frost-desktop/zero/backgrounds/"
# LXQt asks for a window manager at the first login unless one is set.
install -d "$root/etc/xdg/lxqt"
if [[ ! -e $root/etc/xdg/lxqt/session.conf ]]; then
    printf '[General]\nwindow_manager=openbox\n' >"$root/etc/xdg/lxqt/session.conf"
fi
install -m644 share/desktops.json "$root/usr/share/frost-desktop/"
install -d "$root/usr/share/frost-desktop/icons"
install -m644 share/icons/*.svg "$root/usr/share/frost-desktop/icons/"
script="$root/usr/share/kwin/scripts/frosttasks"
install -Dm644 share/layout.js "$script/contents/code/main.js"
install -Dm644 share/metadata.json "$script/metadata.json"
for app in files weather notes calc music; do
    category=Utility
    [[ $app != music ]] || category=AudioVideo
    cat >"$root/usr/share/applications/frost-$app.desktop" <<END
[Desktop Entry]
Name=Frost ${app^}
Exec=/usr/bin/frost-app $app
Icon=/usr/share/frost-desktop/icons/$app.svg
Type=Application
Categories=$category;
Terminal=false
StartupWMClass=frost-$app
END
done
cat >"$root/usr/share/applications/frost-game.desktop" <<'APP'
[Desktop Entry]
Type=Application
Name=Game Mode
Exec=/usr/bin/frost-game
Icon=/usr/share/frost-desktop/icons/game.svg
Categories=Game;
Keywords=Steam;RetroArch;Controller;
APP
cat >"$root/usr/share/applications/frost-store.desktop" <<'APP'
[Desktop Entry]
Type=Application
Name=Frost Store
Comment=Find, install and remove apps
Exec=/usr/bin/frost-store
Icon=/usr/share/frost-desktop/icons/store.svg
Categories=System;PackageManager;
Keywords=apps;install;software;packages;pacman;store;
StartupWMClass=frost-store
APP
install -Dm644 share/gnome-login.sh "$root/etc/profile.d/frost-gnome.sh"
install -d "$root/etc/dinit.d"
cat >"$root/etc/dinit.d/frost-gnome" <<'SERVICE'
type = process
command = /usr/bin/frost-gnome-seat --login
depends-on = elogind
restart = false
SERVICE
cat >"$root/etc/dinit.d/frost-kde" <<'SERVICE'
type = process
command = /usr/bin/frost-gnome-seat --login kde
depends-on = elogind
restart = false
SERVICE
