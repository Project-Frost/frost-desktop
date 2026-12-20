# Frost Desktop

A KDE Plasma 6 Wayland session for Frost Linux with an ocean-blue wallpaper,
a floating launcher panel and a compact media island. Click the island to see
the date or control a compatible MPRIS player. The panel is configured once
per user so later customizations survive login.

## Apps

Run `frost-app` with one of these arguments or use the application launcher.

| App | Features |
| --- | --- |
| files | Browse folders, filter names, create folders and open files in associated apps |
| weather | Search for a city and view current conditions from Open-Meteo |
| notes | One autosaved scratchpad in ~/.local/share/frost/notes.txt |
| calc | Arithmetic, parentheses and keyboard input |
| music | Local audio playback, seeking, volume and multi-file playlists |

Weather sends the selected city name and resolved coordinates to Open-Meteo
when you submit a search. It does not request device location.

## Session switching

Select **Frost Desktop** at the login screen. The selector remembers the
choice in ~/.config/frost/session. The following commands take effect at
the next sign-in through Frost Desktop. Save your work and log out first
after changing the preference. Missing desktop packages require an online
package transaction using sudo and Packager.

```sh
frost-env change gnome
frost-env change niri
frost-env change hyprland
frost-env setdefault
frost-env status
```

The packaged Frost session is the default. GNOME, niri and Hyprland
depend on the compositor, graphics driver and init compatibility available
in your distribution. The selector does not install a second display manager.

## Development

Frost Linux ships these files in the Desktop image. Stage them with
`bash install.sh /path/to/empty/staging-root`. The installer copies into
usr and etc under the supplied directory. The runtime uses Bash, KDE Plasma
6, LayerShellQt, Qt 6 Declarative and Multimedia, Python 3, PyGObject, GTK 3,
SDDM and the Frost package frontend. The MPRIS import is a private Plasma API
tested against the Plasma 6.8 module layout. Run `bash tests/commands.sh`
to check selection and staging with temporary command stubs.

The original wallpaper is supplied as SVG and PNG. Run render.py inside
a staging root with librsvg and Cairo to regenerate the PNG.
