# Frost Desktop

Frost is a custom Wayland desktop built on KDE's KWin and Plasma libraries.
One Qt Quick process draws the Aurora background, taskbar, application menu,
Control Centre, media island and notifications. KWin supplies the window list,
focus and minimisation. The standard Plasma session remains a separate SDDM choice.

## Getting around

- Click the snowflake for applications. **Meta + Space** opens KRunner.
- Click a running application to minimise or restore it. Middle-click a pin
  to open another window. **Ctrl + Alt + T** opens Konsole.
- Click the clock for network settings and volume. Scroll
  over the clock to change volume. Click the island for MPRIS playback controls.
- Use `frost-notify "Title" "Message"` to show a Frost notification.

## Switching desktops

Choose **Frost Desktop** at sign-in. Use these terminal commands to select your default desktop.

```sh
frost-env change kde       # aliases: plasma, kde-plasma
frost-env change niri
frost-env change hyprland
frost-env change gnome
frost-env setdefault
frost-env status
```

`frost-env setdefault` restores Frost. KDE Plasma replaces the Frost shell
on the same KWin display. Open applications stay visible across that switch.
Niri and Hyprland have separate D-Bus sessions in fullscreen Wayland windows.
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

Open **Game Mode** from Games or run `frost-game`. Select a library with
Left/Right or the shoulder buttons. Use the D-pad or left stick to select a
title and A to launch. B or Escape exits. With a mouse, click a platform,
a title, then Play. The launcher scans installed Steam manifests, RetroArch
JSON playlists and local Game entries on startup. It ships no game content.
Use `python3 tests/games.py` for the library fixtures.

## Installation

Run `bash install.sh /target-root` on a Frost Linux desktop image.
The shell uses KWin 6, Qt Quick, LayerShellQt, Kirigami, Plasma MPRIS,
Python with PyGObject, PipeWire, WirePlumber and NetworkManager. The
desktop image also provides Niri, Foot, Fuzzel, GNOME Shell, SDL2, GTK 3, RetroArch
and Hyprland. Run `bash tests/commands.sh` to check CLI selection and staging.

Session logs are in `~/.config/frost/`. The current window list, status and
notifications live in `$XDG_RUNTIME_DIR/frost/`. The `mem` field in
`status.json` reports system-wide MemTotal minus MemAvailable in MiB.
