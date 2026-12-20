# Frost Desktop

A Plasma 6 Wayland session with a custom LunariaOS-inspired shell:

- **Dock** (bottom centre) — translucent rounded pill with a Frost logo and
  shortcuts for Files, Music, Weather, Notes, Calculator, Konsole and
  System Settings. Click the logo to open KRunner. The dock and a background
  layer start independently of the Plasma layout so they can be used while
  the first activity loads.
- **Status pill** (bottom right) — network, sound, battery and date/time
  rendered from `/run/user/$UID/frost/status.json` (kept fresh by
  `frost-statusd`).
- **Notification centre** (above the status pill) — a stack of rounded
  cards tailing `/run/user/$UID/frost/notifications.ndjson`. Push a toast
  with `frost-notify "Title" "Body" [icon-name]`.
- **Island** (top centre) — the existing dynamic media widget, unchanged.
- **Greeter** (SDDM theme) — translucent centred card over the Aurora
  wallpaper with avatar, user cycler, password field, session picker and
  power / restart / suspend row. Installed to
  `/usr/share/sddm/themes/frost/` with a drop-in `sddm.conf.d/10-frost.conf`
  that makes it the default.

## Shell wiring

`frost-shell` (ran as a KDE `OnlyShowIn=KDE` autostart):

1. Patches Plasma once, removing the stock panel and setting the wallpaper
   to `/usr/share/frost-desktop/Aurora.png` (`share/layout.js`).
2. Spawns `frost-statusd` to keep the status JSON fresh.
3. Starts four layer-shell QML windows in separate `qml6` processes:
   `Dock.qml`, `Status.qml`, `NotificationCenter.qml`, `Island.qml`.

Each QML window is pinned to the `Shell.Window.LayerTop` layer and owns
its own screen edge via `Shell.Window.anchors`. A crash in one window
does not take down the rest.

## Installing

```sh
./install.sh /target-root
```

The `install.sh` script lays out `usr/bin/`, `usr/share/frost-desktop/`,
`usr/share/applications/`, `usr/share/wayland-sessions/00-frost.desktop`
and the KDE autostart entry.

## Session selection

Inside the installed system:

```sh
frost-env change gnome      # or niri | hyprland | frost
frost-env setdefault
frost-env status
```

## Data files

```
/run/user/$UID/frost/status.json           # battery / wifi / sound / clock
/run/user/$UID/frost/notifications.ndjson  # one JSON record per toast
~/.config/frost/*.log                      # per-QML stderr
```
