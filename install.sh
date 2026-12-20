#!/bin/bash
set -euo pipefail
root=${1:-/}
cd "$(dirname "$0")"
install -d "$root"/{usr/bin,usr/share/{applications,wayland-sessions,frost-desktop},etc/xdg/autostart}
install -m755 bin/* "$root/usr/bin/"
install -m644 share/* "$root/usr/share/frost-desktop/"
cat >"$root/usr/share/wayland-sessions/00-frost.desktop" <<'END'
[Desktop Entry]
Name=Frost Desktop
Comment=Frost session selector
Type=Application
Exec=/usr/bin/frost-session
DesktopNames=KDE
END
cat >"$root/etc/xdg/autostart/frost-shell.desktop" <<'END'
[Desktop Entry]
Type=Application
Name=Frost Island
OnlyShowIn=KDE;
Exec=/usr/bin/frost-shell
END
for app in files weather notes calc music; do
    case $app in
        files) icon=system-file-manager;;
        weather) icon=weather-clear;;
        notes) icon=accessories-text-editor;;
        calc) icon=accessories-calculator;;
        music) icon=audio-x-generic;;
    esac
    cat >"$root/usr/share/applications/frost-$app.desktop" <<END
[Desktop Entry]
Name=Frost ${app^}
Exec=/usr/bin/frost-app $app
Icon=$icon
Type=Application
Categories=Utility;
Terminal=false
StartupWMClass=frost-$app
END
done
