# Frost Desktop

Frost is a Wayland desktop for Hyprland. The default login starts
`start-hyprland` with Frost's Lua configuration and
[Serpantinum](https://github.com/ilyamiro/serpantinum) (AGPL-3.0) on
Quickshell. Frost Linux ships the shell and its helpers. The first launch
sets Alpenglow and pins Files, Music, Notes, Game Mode and Kitty.
Personal settings live in `~/.config/serpantinum/settings.json`.

The first Serpantinum session opens a three-page Frost tour. Press Esc or
click Skip on any page to dismiss it. Run `frost-welcome` to see it again.
Use `serpantinum settings` to adjust the bar, dock and wallpaper. New
profiles get a dark floating bar with a centered clock and a compact dock.

Press Super + Space to search apps and Super + A for system controls.
Use `frost-notify "Title" "Message"` for notifications.
If the shell process exits unexpectedly or the dependencies are missing,
Frost uses its classic shell. To select it at the next login, run
`mkdir -p ~/.config/frost && echo classic > ~/.config/frost/shell`.
Use `echo serpantinum > ~/.config/frost/shell` to restore the default.

## Frost Zero

Tiling windows, a thin bar and one menu for everything, on Hyprland with its own
Quickshell (`share/zero`). The standard Hyprland keys work: Super + Q terminal,
Super + C close, Super + R apps, Super + E files, Super + V float, Super + 1-0 workspaces.

| Keys | Action |
| --- | --- |
| Super + Space | Apps, also a calculator |
| Super + Alt + Space | Frost menu |
| Super + K | Every key, searchable |
| Super + T, Super + W | Theme, background |
| Super + X, Print | Screenshots, recording, colour picker |
| Super + Shift + V, Super + . | Clipboard history, emoji |
| Super + Escape, Super + L | System menu, lock |

`frost-zero` does the same from a terminal. Midnight is the default theme. Your own
files go in `~/.config/frost-zero`: `hyprland.lua` and `kitty.conf` for settings,
`themes/NAME.json` (the keys of an entry in `share/zero/themes.json`), `backgrounds/`
and `logo.txt` for the screensaver. `zero_art.py` draws the backgrounds.

## Desktops on the sign-in screen

`frost-sessions` keeps the list in `/etc/frost-desktops`. The installer writes it and
Frost Store adds to it. Desktops installed with pacman appear by themselves.

## Frost Retro

A second desktop in the style of 2009: glass window frames, a taskbar with a
Start menu, desktop icons and a clock gadget. Pick **Frost Retro** at the bottom
of the sign-in screen. The sign-in screen changes with it (`share/sddm-theme/Retro.qml`).
It works offline and needs no extra packages on Frost Linux.

| Keys | Action |
| --- | --- |
| Super | Start menu. Type to search |
| Super + E, Super + R | Files, Run |
| Super + arrows | Maximize, minimize, snap to a side |
| Super + D, Super + L | Show the desktop, lock |

KWin draws the windows, Quickshell the rest. The code is in `share/retro` and
`bin/frost-retro`. `retro_art.py` draws the frames, the Start button and the
wallpaper. Settings are in `~/.config/frost-retro`, apart from those of Plasma.

## Frost Store

Type a name in `frost-store`, open the page of the app and press Install. It
searches the package lists of the mirrors in `/etc/pacman.conf`. Icons,
descriptions and screenshots come from `archlinux-appstream-data`. pacman does
the work through `frost-store-run`, which asks for your password.

An app is installed without touching the rest of the system. If the mirrors no
longer have the matching version, the system is upgraded first. Packages that
need systemd are refused, and so is removing what Frost itself runs on.

The desktops in `share/desktops.json` are offered in the store and in the
installer. Pick one at the bottom of the sign-in screen.

## Changing the shell

```sh
frost-env changeshell darkshadows   # DarkShadow Shell
frost-env changeshell serpantinum   # the default
frost-env changeshell classic       # Frost's own panels
frost-env changeshell               # show the current one
```

The command needs internet and your password. It installs the new shell,
removes the old one and asks you to log out. If the installation fails,
the old shell stays. Packages stay installed.

[DarkShadow Shell](https://github.com/shadowww-dev/DarkShadowShell) (MIT)
lives in the home folder and brings its own Hyprland config and shortcuts.
Super + U opens its settings. Files it replaces come back when you switch
away. What it added is moved to `~/darkshadows-shell-removed-<time>`.
Serpantinum is removed for every user of the computer. A user without a
shell gets the classic panels.

## Classic shell controls

- Click the snowflake for applications. Type to filter, press Tab to change
  category, use arrow keys to select an app and press Enter to launch it.
  The list icon changes the grid to a list. Escape closes the menu.
- Click a running application to minimise or restore it. Middle-click a pin
  to open another window. The upper left button opens the window list.
  Click a workspace number to switch or use the mouse wheel over the strip.
- Click the status area for network, volume, color mode and **Personalize**.
  Choose Alpenglow, Glacier or Dawn to change the wallpaper and shell colors.
  The clock can use a flower dial, digital digits or be hidden. Choices are
  saved per user in `~/.config/frost/appearance.ini`. Scroll on the time
  to adjust volume.
- Click the top pill for the calendar. Use its arrows to change month and
  click the month to return to today. An active MPRIS player replaces the
  calendar with track information and playback controls.
- Use `frost-notify "Title" "Message"` to show a Frost notification.

## Hyprland shortcuts

| Shortcut | Action |
| --- | --- |
| Super + Space / Tab / A | Apps / windows / quick settings |
| Super + Enter or Ctrl + Alt + T | Open Frost Terminal (foot) |
| Super + E / N / G | Files / Notes / Game Mode |
| Super + 1 through 0 | Switch to workspaces 1 through 10 |
| Super + Shift + number | Send the focused window to that workspace |
| Super + arrow / Super + Shift + arrow | Focus / move a tile |
| Super + left or right drag | Move or resize a window |
| Super + V / F / J | Toggle floating / fullscreen / split orientation |
| Super + Q / C / M | Open Kitty / close the focused window / exit Hyprland |
| Super + R / P | Open the app launcher / toggle pseudotiling |
| Super + S / Super + Shift + S | Toggle the special workspace / send a window there |
| Super + L | Lock an installed session with hyprlock |
| Print / Shift + Print | Capture the display / a selection |

Screenshots are saved in Pictures/Screenshots and copied to the clipboard.
Frost uses rounded tiles with a two-color border and a three-finger horizontal
workspace gesture. Software rendering disables blur, shadows and compositor
animations. The **safe graphics** boot entry uses KWin for recovery.

## Switching desktops

Use these terminal commands to select your default desktop.

```sh
frost-env change kde       # aliases: plasma, kde-plasma
frost-env change niri
frost-env change hyprland
frost-env change gnome
frost-env setdefault
frost-env status
```

`frost-env setdefault` restores Frost. In a native Frost session,
`frost-env change hyprland` hides the panels and desktop clock without
restarting Hyprland. Super + Space then opens fuzzel. Use Super + Enter for
a terminal. KDE Plasma runs on tty9 when switching from Frost on Hyprland. Niri runs
in a fullscreen Wayland window with a separate D-Bus session. The recovery desktop can run Plasma on KWin directly.
GNOME Shell runs as a native display server on tty8 via PAM and elogind.
The installed system may ask for administrator authentication. Console switching does not change the saved desktop. GNOME Shell runs without
GDM, so GNOME screen locking is unavailable. Switching consoles leaves both
sessions accessible. Applications stay in the desktop where
they started. Returning to Frost hides the other desktop and keeps its
applications in memory. Exit that desktop to release its resources.

The selected default persists across restarts for this user until another
`change` or `setdefault`. An unexpected exit leaves the preference intact.
A non-persistent live image loses user settings at reboot. Outside a Frost session the
command saves a preference for the next Frost sign-in. Switching does not
replace the compositor in an unrelated SDDM session.

## Game Mode

Press Super + G, open **Game Mode** from Games or run `frost-game`. It is a
full-screen launcher for a controller, keyboard or mouse. The cross layout is
inspired by [LineXinBar](https://github.com/Petexy/LineXinBar).

| Action | Controller | Keyboard |
|---|---|---|
| Change library | Left / Right, shoulder buttons | Left / Right |
| Pick a game | Up / Down | Up / Down, Page Up / Down |
| Play | A | Enter |
| Panel | B | Esc |
| Return from a game | Guide button | Super + G |

The panel has volume, brightness, the running game, exit and power. Closing a
game, restarting and shutting down need a second press. DarkShadow Shell uses
Super + G for its own game bar, so open Game Mode from the app menu there.

Libraries come from installed Steam games, RetroArch playlists and local Game
entries. Covers and backgrounds are the ones Steam and RetroArch have already
saved. Game Mode reads local files only and ships no game content. Run
`python3 tests/games.py` for its tests.

## Installation

Run `bash install.sh /target-root` on a Frost Linux desktop image.
The shell uses Hyprland with the 0.57 Lua API, Qt Quick, LayerShellQt, Kirigami, Plasma MPRIS,
Python with PyGObject, PipeWire, WirePlumber and NetworkManager. The
desktop image also provides Niri, Foot, Fuzzel, GNOME Shell, SDL2, GTK 3, RetroArch
and Hyprland. Run `bash tests/commands.sh` to check CLI selection and staging.

Session logs are in `~/.config/frost/`. The current window list, status and
notifications live in `$XDG_RUNTIME_DIR/frost/`. The `mem` field in
`status.json` reports system-wide MemTotal minus MemAvailable in MiB.
