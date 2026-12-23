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
cat >"$root/etc/sddm.conf.d/10-frost.conf" <<'END'
[Theme]
Current=frost
[General]
Numlock=on
END
cat >"$root/usr/share/wayland-sessions/00-frost.desktop" <<'END'
[Desktop Entry]
Name=Frost Desktop
Comment=Frost session selector
Type=Application
Exec=/usr/bin/frost-session
DesktopNames=Hyprland
END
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
