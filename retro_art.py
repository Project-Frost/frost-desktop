"""Draw the art of Frost Retro: window frames, buttons, the start orb and the wallpaper.

Run it after changing something here: python retro_art.py (needs numpy and Pillow).
"""
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).parent / "share/retro"
THEME = OUT / "theme"
SHADOW, SIDE, TOP, ROUND = 22, 8, 30, 7


class Sheet:
    """Named SVG pieces, laid out next to each other. KWin stretches them around a window."""
    def __init__(self):
        self.parts, self.x = [], 10

    def add(self, name, width, height, shapes):
        body = "".join(shapes)
        self.parts.append(f'<g transform="translate({self.x} 10)"><g id="{name}">'
                          f'<rect width="{width}" height="{height}" fill="#000" fill-opacity="0.004"/>{body}</g></g>')
        self.x += width + 10

    def save(self, path, height=80):
        path.write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.x}" height="{height}" '
                        f'viewBox="0 0 {self.x} {height}">\n' + "\n".join(self.parts) + "\n</svg>\n", newline="\n")


def fill(path, color, opacity):
    return f'<path d="{path}" fill="{color}" fill-opacity="{opacity:.3f}" fill-rule="evenodd"/>'


def box(x, y, w, h, color, opacity):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{color}" fill-opacity="{opacity:.3f}"/>'


def corner(width, height, across, down, layers):
    """One corner. Layers are (outer, inner, colour, opacity, clip) rings, measured inward from the frame."""
    flip = across != down
    def at(x, y):
        return f"{width - x if across else x:g} {height - y if down else y:g}"
    def edge(d, back=False):
        a, r = SHADOW + d, max(0.01, ROUND - d)
        first, last = at(a, height), at(width, a)
        p, q = at(a, a + r), at(a + r, a)
        sweep = 0 if flip else 1
        if back:
            return f"L{last} L{q} A{r:g} {r:g} 0 0 {1 - sweep} {p} L{first}"
        return f"M{first} L{p} A{r:g} {r:g} 0 0 {sweep} {q} L{last}"
    shapes = []
    for outer, inner, color, opacity in layers:
        if inner is None:
            shapes.append(fill(edge(outer) + f" L{at(width, height)} Z", color, opacity))
        else:
            shapes.append(fill(edge(outer) + edge(inner, True) + " Z", color, opacity))
    return shapes


def frame(sheet, prefix, glass, opacity, dark, strength):
    rings = [(-i, -i + 1, "#000814", strength * ((SHADOW - i) / SHADOW) ** 2.3) for i in range(SHADOW, 0, -1)]
    lines = [(0, 1, dark, .78), (1, 2, "#ffffff", .62)]
    layers = rings + lines + [(2, None, glass, opacity)]
    w, top, low = SHADOW + SIDE, SHADOW + TOP, SHADOW + SIDE
    sheen = 13
    for name, across in (("topleft", False), ("topright", True)):
        shapes = corner(w, top, across, False, layers)
        x = w - (SHADOW + 4) - (w - SHADOW - 4) if across else SHADOW + 4
        shapes.append(box(0 if across else SHADOW + 4, SHADOW + 2, w - SHADOW - 4, sheen, "#ffffff", .30))
        sheet.add(prefix + name, w, top, shapes)
    flat = [box(0, SHADOW + a, 8, 1, c, o) for a, b, c, o in rings + lines]
    glassy = [box(0, SHADOW + 2, 8, TOP - 2, glass, opacity), box(0, SHADOW + 2, 8, sheen, "#ffffff", .30),
              box(0, SHADOW + TOP - 2, 8, 1, "#ffffff", .45), box(0, SHADOW + TOP - 1, 8, 1, dark, .55)]
    sheet.add(prefix + "top", 8, top, flat + glassy)
    for name, across in (("left", False), ("right", True)):
        def bar(a, width, color, value):
            return box(w - SHADOW - a - width if across else SHADOW + a, 0, width, 8, color, value)
        sheet.add(prefix + name, w, 8, [bar(a, 1, c, o) for a, b, c, o in rings + lines] +
                  [bar(2, SIDE - 2, glass, opacity), bar(SIDE - 2, 1, "#ffffff", .45), bar(SIDE - 1, 1, dark, .55)])
    for name, across in (("bottomleft", False), ("bottomright", True)):
        sheet.add(prefix + name, w, low, corner(w, low, across, True, layers))
    sheet.add(prefix + "bottom", 8, low, [box(0, low - SHADOW - a - 1, 8, 1, c, o) for a, b, c, o in rings + lines] +
              [box(0, 0, 8, SIDE - 2, glass, opacity), box(0, 1, 8, 1, "#ffffff", .45), box(0, 0, 8, 1, dark, .55)])
    sheet.add(prefix + "center", 8, 8, [box(0, 0, 8, 8, glass, opacity)])


def windows():
    sheet = Sheet()
    frame(sheet, "decoration-", "#8fbbe8", .46, "#0e2540", .34)
    frame(sheet, "decoration-inactive-", "#c3d6ea", .40, "#44566c", .20)
    for name, color, value in (("decoration-maximized-", "#7fabd8", .62), ("decoration-maximized-inactive-", "#b9cde2", .55)):
        sheet.add(name + "center", 8, 30, [box(0, 0, 8, 30, color, value), box(0, 0, 8, 13, "#ffffff", .30),
                                           box(0, 29, 8, 1, "#0e2540", .5)])
    # The blurred area: the frame without its shadow.
    solid = [(0, None, "#000", 1)]
    w = SHADOW + SIDE
    for name, across, down, h in (("topleft", False, False, SHADOW + TOP), ("topright", True, False, SHADOW + TOP),
                                  ("bottomleft", False, True, w), ("bottomright", True, True, w)):
        sheet.add("mask-" + name, w, h, corner(w, h, across, down, solid))
    sheet.add("mask-top", 8, SHADOW + TOP, [box(0, SHADOW, 8, TOP, "#000", 1)])
    sheet.add("mask-bottom", 8, w, [box(0, 0, 8, SIDE, "#000", 1)])
    sheet.add("mask-left", w, 8, [box(SHADOW, 0, SIDE, 8, "#000", 1)])
    sheet.add("mask-right", w, 8, [box(0, 0, SIDE, 8, "#000", 1)])
    sheet.add("mask-center", 8, 8, [box(0, 0, 8, 8, "#000", 1)])
    sheet.save(THEME / "decoration.svg")


def button(name, width, sign, tone, left=0, right=0):
    """A glossy title bar button with a flat top. left and right round the lower corners."""
    height = 19
    sheet = Sheet()
    states = [("active-center", *tone, 1), ("inactive-center", "#dfe9f4", "#c2d3e6", .55),
              ("hover-center", *(("#ff9c7d", "#e0381c") if name == "close" else ("#b9e6ff", "#2f9fe0")), 1),
              ("hover-inactive-center", *(("#ff9c7d", "#e0381c") if name == "close" else ("#b9e6ff", "#2f9fe0")), 1),
              ("pressed-center", *(("#b95a42", "#8c1a0a") if name == "close" else ("#6fa8cf", "#1b6397")), 1),
              ("deactivated-center", "#dfe9f4", "#c2d3e6", .3)]
    shape = (f"M.5 0 H{width - .5} V{height - .5 - right} Q{width - .5} {height - .5} {width - .5 - right} {height - .5} "
             f"H{.5 + left} Q.5 {height - .5} .5 {height - .5 - left} Z")
    gloss = f"M1.5 0 H{width - 1.5} V8.5 H1.5 Z"
    for state, light, deep, value in states:
        ink = "#ffffff" if "inactive" not in state and "deactivated" not in state else "#5a6b7f"
        mark = "".join(f'<path d="{d}" fill="none" stroke="#1d3049" stroke-opacity="{.75 if ink == "#ffffff" else 0}" '
                       f'stroke-width="{s + 1.7}" stroke-linejoin="round"/>' for d, s in sign)
        mark += "".join(f'<path d="{d}" fill="none" stroke="{ink}" stroke-width="{s}"/>' for d, s in sign)
        sheet.add(state, width, height, [
            f'<path d="{shape}" fill="{deep}" fill-opacity="{.92 * value:.2f}" stroke="#132a45" stroke-opacity=".7"/>',
            f'<path d="{gloss}" fill="{light}" fill-opacity="{.85 * value:.2f}"/>',
            f'<path d="M1.5 .5 H{width - 1.5}" stroke="#fff" stroke-opacity=".6"/>', mark])
    sheet.save(THEME / f"{name}.svg", 40)


def flake(cx, cy, size, width, color, opacity=1, wing=.30):
    lines = []
    for k in range(6):
        a = math.radians(60 * k - 90)
        ex, ey = cx + size * math.cos(a), cy + size * math.sin(a)
        lines.append((cx, cy, ex, ey))
        for part, reach in ((.52, wing), (.78, wing * .62)):
            px, py = cx + size * part * math.cos(a), cy + size * part * math.sin(a)
            for turn in (-52, 52):
                b = a + math.radians(turn)
                lines.append((px, py, px + size * reach * math.cos(b), py + size * reach * math.sin(b)))
    path = "".join(f"M{a:.2f} {b:.2f}L{c:.2f} {d:.2f}" for a, b, c, d in lines)
    return f'<path d="{path}" stroke="{color}" stroke-opacity="{opacity}" stroke-width="{width}" stroke-linecap="round" fill="none"/>', lines


def orb():
    for name, core, rim, glow in (("orb", "#2f86d6", "#0b2f63", .45), ("orb-hover", "#5cc0ff", "#1254a0", .85),
                                  ("orb-pressed", "#1f66ad", "#082349", .3)):
        art, _ = flake(32, 32, 16.5, 3.1, "#ffffff")
        halo, _ = flake(32, 32, 16.5, 6.5, "#bfe6ff", .35)
        (OUT / f"{name}.svg").write_text(f'''<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
<defs>
<radialGradient id="body" cx=".5" cy=".92" r=".85"><stop stop-color="#bff1ff"/><stop offset=".32" stop-color="{core}"/><stop offset="1" stop-color="{rim}"/></radialGradient>
<linearGradient id="gloss" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#fff" stop-opacity=".88"/><stop offset="1" stop-color="#fff" stop-opacity=".12"/></linearGradient>
<radialGradient id="glow"><stop offset=".78" stop-color="#d5f3ff" stop-opacity="{glow}"/><stop offset="1" stop-color="#d5f3ff" stop-opacity="0"/></radialGradient>
</defs>
<circle cx="32" cy="32" r="32" fill="url(#glow)"/>
<circle cx="32" cy="32" r="27" fill="url(#body)" stroke="#061c3c" stroke-opacity=".85" stroke-width="1.4"/>
<circle cx="32" cy="32" r="25.6" fill="none" stroke="#fff" stroke-opacity=".4"/>
{halo}{art}
<path d="M9.5 29 C9.5 15 19 7.6 32 7.6 S54.5 15 54.5 29 C46 34.500 18 34.500 9.500 29Z" fill="url(#gloss)" fill-opacity=".62"/>
</svg>
''', newline="\n")


def wallpaper(width=2560, height=1440):
    y, x = np.mgrid[0:height, 0:width].astype(np.float32)
    u, v = x / width, y / height
    cx, cy = .5, .52
    dist = np.hypot((u - cx) * 1.45, v - cy)
    light = np.exp(-(dist / .40) ** 1.7)
    base = np.stack([8 + 22 * (1 - v), 52 + 62 * (1 - v), 116 + 74 * (1 - v)], -1)
    glow = np.stack([92 * light, 176 * light, 200 * light], -1)
    image = base + glow
    angle = np.arctan2(v - 1.25, (u - .5) * 1.78)
    rays = np.zeros_like(u)
    rng = np.random.default_rng(7)
    for middle, wide, power in zip(np.linspace(-2.75, -.4, 15) + rng.normal(0, .045, 15), rng.uniform(.018, .06, 15), rng.uniform(.25, 1, 15)):
        rays += power * np.exp(-((angle - middle) / wide) ** 2)
    image += (rays * np.clip(1.05 - dist * 1.25, 0, 1) * 25)[..., None] * np.array([.7, 1, 1.05])
    # Two ribbons of light.
    for shift, bend, power, thick in ((.70, .16, 70, .020), (.78, -.12, 48, .034)):
        line = shift + bend * np.sin((u * 1.25 + shift) * math.pi) + .06 * (u - .5)
        edge = v - line
        image += (power * np.exp(-(edge / thick) ** 2) * (.35 + .65 * np.exp(-((u - .5) / .33) ** 2)))[..., None] * np.array([.55, .95, 1])
        image += (np.where(edge > 0, np.exp(-edge / .11), 0) * power * .28)[..., None] * np.array([.45, .85, 1])
    picture = Image.fromarray(np.clip(image, 0, 255).astype(np.uint8))
    size = 250
    _, lines = flake(width * cx, height * .47, size, 1, "")
    for blur, wide, value in ((46, 40, 120), (14, 26, 120), (1.2, 15, 238)):
        layer = Image.new("L", picture.size, 0)
        draw = ImageDraw.Draw(layer)
        for a, b, c, d in lines:
            draw.line((a, b, c, d), fill=value, width=wide)
            for px, py in ((a, b), (c, d)):
                draw.ellipse((px - wide / 2, py - wide / 2, px + wide / 2, py + wide / 2), fill=value)
        layer = layer.filter(ImageFilter.GaussianBlur(blur))
        picture.paste(Image.new("RGB", picture.size, (226, 247, 255)), (0, 0), layer)
    dust = Image.new("L", picture.size, 0)
    draw = ImageDraw.Draw(dust)
    for _ in range(170):
        px, py, r = rng.uniform(0, width), rng.uniform(0, height), rng.uniform(1, 5.5)
        draw.ellipse((px - r, py - r, px + r, py + r), fill=int(rng.uniform(25, 120)))
    picture.paste(Image.new("RGB", picture.size, (235, 250, 255)), (0, 0), dust.filter(ImageFilter.GaussianBlur(1.6)))
    grain = rng.normal(0, 1.1, (height, width, 1))
    picture = Image.fromarray(np.clip(np.asarray(picture) + grain, 0, 255).astype(np.uint8))
    picture.save(OUT / "wallpaper.jpg", quality=92, subsampling=0)


def login(width=1920, height=1080):
    """The picture behind the sign-in and lock screens. Calm in the middle, frost in two corners."""
    y, x = np.mgrid[0:height, 0:width].astype(np.float32)
    u, v = x / width, y / height
    light = np.exp(-(np.hypot((u - .5) * 1.5, v - .42) / .46) ** 2)
    image = np.stack([10 + 34 * light, 62 + 72 * light + 14 * (1 - v), 112 + 76 * light + 24 * (1 - v)], -1)
    for shift, bend, power, thick in ((.80, .13, 40, .05), (.16, -.10, 26, .07)):
        edge = v - (shift + bend * np.sin((u * 1.2 + shift) * math.pi))
        image += (power * np.exp(-(edge / thick) ** 2))[..., None] * np.array([.35, .9, 1])
        image += (np.where(edge > 0, np.exp(-edge / .2), 0) * power * .4)[..., None] * np.array([.3, .85, 1])
    picture = Image.fromarray(np.clip(image, 0, 255).astype(np.uint8))
    rng = np.random.default_rng(3)
    for px, py, size, value, blur in ((.93, .80, 250, 62, 1.2), (.80, 1.0, 150, 44, 2), (.985, .50, 95, 40, 1.5),
                                      (.07, .13, 170, 46, 1.6), (.19, .015, 95, 36, 2), (.015, .40, 70, 30, 2)):
        _, lines = flake(width * px, height * py, size, 1, "")
        for soft, wide, power in ((size * .07, size * .10, .8), (blur, size * .036, 1)):
            layer = Image.new("L", picture.size, 0)
            draw = ImageDraw.Draw(layer)
            for a, b, c, d in lines:
                draw.line((a, b, c, d), fill=int(value * power), width=max(2, int(wide)))
            picture.paste(Image.new("RGB", picture.size, (214, 246, 255)), (0, 0), layer.filter(ImageFilter.GaussianBlur(soft)))
    dust = Image.new("L", picture.size, 0)
    draw = ImageDraw.Draw(dust)
    for _ in range(90):
        px, py, r = rng.uniform(0, width), rng.uniform(0, height), rng.uniform(1, 4)
        draw.ellipse((px - r, py - r, px + r, py + r), fill=int(rng.uniform(15, 70)))
    picture.paste(Image.new("RGB", picture.size, (235, 250, 255)), (0, 0), dust.filter(ImageFilter.GaussianBlur(1.4)))
    grain = rng.normal(0, 1.2, (height, width, 1))
    Image.fromarray(np.clip(np.asarray(picture) + grain, 0, 255).astype(np.uint8)).save(OUT / "login.jpg", quality=91, subsampling=0)


if __name__ == "__main__":
    THEME.mkdir(parents=True, exist_ok=True)
    windows()
    grey = ("#e6f0fa", "#8fadcb")
    button("minimize", 29, [("M9.500 12 H19.500", 2.6)], grey, left=4)
    button("maximize", 27, [("M9.500 6 H17.500 V13 H9.500 Z M9.500 7 H17.500", 1.7)], grey)
    button("restore", 27, [("M11.500 5.500 H18.500 V11 M8.500 8 H15.500 V13.500 H8.500 Z", 1.6)], grey)
    button("close", 47, [("M19.500 5.500 L27.500 13.500 M27.500 5.500 L19.500 13.500", 2.6)], ("#f0b3a4", "#c1412b"), right=4)
    orb()
    wallpaper()
    login()
