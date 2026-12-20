# Frost Desktop

Frost is a custom Wayland desktop built on KDE's KWin and Plasma libraries.
One Qt Quick process draws the Aurora background, taskbar, application menu,
Control Centre, media island and notifications. KWin supplies the window list,
focus and minimisation. The standard Plasma session remains a separate SDDM choice.

## Getting around

- Click the snowflake for applications. **Meta + Space** opens KRunner.
- Click a running application to minimise or restore it. Middle-click a pin
  to open another window. **Ctrl + Alt + T** opens Konsole.
- Click the clock for network settings, volume and desktop selection. Scroll
  over the clock to change volume. Click the island for MPRIS playback controls.
- Use `frost-notify "Title" "Message"` to show a Frost notification.

## Switching desktops

Choose **Frost Desktop** at sign-in. Use the menu or these commands.

```sh
frost-env change kde       # aliases: plasma, kde-plasma
frost-env change niri
frost-env change hyprland
frost-env change gnome
frost-env setdefault
frost-env status
```

**Meta + Shift + F** returns to Frost. KDE Plasma replaces the Frost shell
on the same KWin display. Open applications stay visible across that switch.
KWin keeps running and gives each
other compositor a separate D-Bus session in a fullscreen Wayland window.
GNOME Shell uses Mutter Devkit. Applications stay in the desktop where
they started. Returning to Frost hides the other desktop and keeps its
applications in memory. Exit that desktop to release its resources.

The selection is saved when a window appears. Outside a Frost session the
command saves a preference for the next Frost sign-in. Switching does not
replace the compositor in an unrelated SDDM session.

## Installation

Run `bash install.sh /target-root` on a Frost Linux desktop image.
The shell uses KWin 6, Qt Quick, LayerShellQt, Kirigami, Plasma MPRIS,
Python with PyGObject, PipeWire, WirePlumber and NetworkManager. The
desktop image also provides Niri, Foot, Fuzzel, GNOME Shell, Mutter Devkit
and Hyprland. Run `bash tests/commands.sh` to check CLI selection and staging.

Session logs are in `~/.config/frost/`. The current window list, status and
notifications live in `$XDG_RUNTIME_DIR/frost/`. The `mem` field in
`status.json` reports system-wide MemTotal minus MemAvailable in MiB.
