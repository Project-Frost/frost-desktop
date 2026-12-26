#!/usr/bin/python3
"""Teach the installed DarkShadow Shell about Frost and its logo.

DarkShadow knows a fixed list of distributions. Its updates replace these files,
so frost-session runs this at each login. Text that is not found is left alone.
"""
import os
import pathlib
import re

home = pathlib.Path.home()
shell = pathlib.Path(os.environ.get("XDG_CONFIG_HOME") or home / ".config") / "quickshell"
programs = home / ".local/bin"
# A snowflake from the Nerd Font that DarkShadow already uses.
glyph = "0xF2DC"

changes = {
    shell / "rice-desktop/Bar.qml": [("tux: 0xF17C, arch:", f"tux: 0xF17C, frost: {glyph}, arch:")],
    shell / "rice-desktop/VBar.qml": [("tux: 0xF17C, arch:", f"tux: 0xF17C, frost: {glyph}, arch:")],
    shell / "rice-settings/shell.qml": [('nixos: "\\uf313", arch:', 'frost: "\\uf2dc", nixos: "\\uf313", arch:')],
    shell / "rice-settings/BarPage.qml": [('["tux", "Linux", 0xF17C], ["arch"', f'["tux", "Linux", 0xF17C], ["frost", "Frost", {glyph}], ["arch"')],
    shell / "rice-welcome/shell.qml": [("glyphs: ({\n        nixos:", 'glyphs: ({\n        frost: "\\uf2dc", nixos:')],
    programs / "rice-bar": [('"tux", "arch"', '"tux", "frost", "arch"')],
    programs / "waybar-set": [('DISTRO_GLYPHS = {\n    "nixos"', f'DISTRO_GLYPHS = {{\n    "frost": {glyph}, "nixos"')],
    programs / "rice-look": [('if "arch" in ids or "cachyos"', 'if "arch" in ids or "artix" in ids or "cachyos"')],
    programs / "rice-security": [('if "arch" in d:', 'if "arch" in d or "artix" in d:')],
    # Frost installs the packages itself, see frost-shell-files.
    programs / "rice-update": [('["./install.sh", "--update"] + args', '["./install.sh", "--update", "--no-packages", "--no-aur"] + args')],
}


def write(path, old, new):
    if new == old:
        return
    temp = path.with_name(f".{path.name}.frost")
    temp.write_text(new, encoding="utf-8")
    temp.chmod(path.stat().st_mode)
    temp.replace(path)


for path in changes:
    # A link leads to the user's own copy of the project.
    if path.is_symlink() or not path.is_file():
        continue
    try:
        old = path.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError):
        continue
    new = old
    for before, after in changes[path]:
        if after not in new:
            new = new.replace(before, after)
    write(path, old, new)

# Frost 0.6 made these files call packager, which is gone.
for path in set(programs.glob("rice-*")) | set(shell.glob("rice-*/*.qml")):
    if path.is_symlink() or not path.is_file():
        continue
    try:
        old = path.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError):
        continue
    write(path, old, re.sub(r"\bpackager\b", "pacman", old))
