"""Draw the backgrounds of Frost Zero, one set for each theme, and list the emoji for its picker.

Run it after changing share/zero/themes.json: python zero_art.py (needs numpy and Pillow).
"""
import json
import math
import unicodedata
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).parent / "share/zero"
W, H = 2560, 1440


def rgb(color):
    return np.array([int(color[i:i + 2], 16) for i in (1, 3, 5)], np.float32)


def mix(a, b, amount):
    return a + (b - a) * amount


def noise(rng, width, height, cells, octaves=4):
    """Smooth noise between 0 and 1."""
    total, weight = np.zeros((height, width), np.float32), 0
    for step in range(octaves):
        size = cells * 2 ** step
        grid = rng.random((max(2, round(size * height / width)) + 3, size + 3)).astype(np.float32)
        layer = Image.fromarray(grid).resize((width, height), Image.BICUBIC)
        total += np.asarray(layer) / 2 ** step
        weight += 1 / 2 ** step
    total /= weight
    return (total - total.min()) / (total.max() - total.min())


def save(image, name, rng):
    image = image + rng.normal(0, 1.1, (*image.shape[:2], 1))
    Image.fromarray(np.clip(image, 0, 255).astype(np.uint8)).save(OUT / "backgrounds" / name, quality=88, subsampling=0)


def ridges(c, rng):
    """Mountains behind mountains, each a step darker, with a low sun."""
    bg, accent, second = rgb(c["bg"]), rgb(c["accent"]), rgb(c["accent2"])
    y, x = np.mgrid[0:H, 0:W].astype(np.float32)
    v = y / H
    light = c.get("light", False)
    top, low = (mix(bg, accent, .10), mix(bg, second, .62)) if not light else (mix(bg, accent, .22), mix(bg, second, .55))
    image = mix(top, low, np.clip(v / .72, 0, 1)[..., None] ** 1.7)
    cx, cy, r = W * rng.uniform(.58, .74), H * .40, 118
    d = np.hypot(x - cx, y - cy)
    image += (np.exp(-(d / 520) ** 1.4) * 46)[..., None] * second / 255
    disc = np.clip(r - d + .5, 0, 1)[..., None]
    image = mix(image, mix(second, np.full(3, 255.), .55), disc * .94)
    count = 7
    for k in range(count):
        t = k / (count - 1)
        # Sharp summits come from folding smooth noise at the middle.
        folds = [1 - np.abs(noise(rng, W, 8, (3 + k) * 2 ** n, 1)[4] * 2 - 1) for n in range(6)]
        line = sum(f / 2.1 ** n for n, f in enumerate(folds)) / 1.85
        edge = H * (.62 + .36 * t ** 1.1) - line * H * (.30 - .13 * t)
        shade = mix(mix(low, accent, .25), mix(bg, np.zeros(3), .28 if not light else 0), t ** .62) if not light \
            else mix(mix(low, bg, .35), mix(accent, rgb(c["fg"]), .35), t ** .8)
        cover = np.clip(y - edge[None, :], 0, 1)[..., None]
        haze = np.exp(-np.clip(y - edge[None, :], 0, None) / 190)[..., None] * (1 - t) * .30
        image = mix(image, mix(np.broadcast_to(shade, image.shape), low, haze), cover)
    save(image, c["slug"] + "-ridges.jpg", rng)


def contours(c, rng):
    """The lines of a map, brighter near the summits."""
    bg, accent, second = rgb(c["bg"]), rgb(c["accent"]), rgb(c["accent2"])
    field = noise(rng, W, H, 4, 3)
    level = field * 17
    dy, dx = np.gradient(level)
    slope = np.hypot(dx, dy) + 1e-4
    away = np.abs(level - np.round(level)) / slope
    major = np.round(level) % 4 == 0
    line = np.clip(np.where(major, 1.7, 1.0) - away + .5, 0, 1)
    image = mix(bg, mix(bg, accent, .22), (field ** 1.6)[..., None])
    ink = mix(accent, second, np.clip((field - .3) / .6, 0, 1)[..., None])
    image = mix(image, ink, (line * np.where(major, .80, .34) * (.22 + .78 * field))[..., None])
    save(image, c["slug"] + "-map.jpg", rng)


def crystal(c, rng):
    """One large snow crystal, cut from thin lines."""
    bg, accent, second = rgb(c["bg"]), rgb(c["accent"]), rgb(c["accent2"])
    y, x = np.mgrid[0:H, 0:W].astype(np.float32)
    cx, cy = W * .5, H * .5
    d = np.hypot(x - cx, y - cy)
    image = mix(mix(bg, accent, .20), bg, np.clip(d / 1250, 0, 1)[..., None] ** .8)
    lines = []
    arms = sorted(rng.uniform(.2, .95, 6))
    lengths = [rng.uniform(.13, .34) * (1.15 - a * .6) for a in arms]
    size = 590
    for k in range(6):
        a = math.radians(60 * k - 90)
        tip = (cx + size * math.cos(a), cy + size * math.sin(a))
        lines.append(((cx, cy), tip, 5))
        for part, reach in zip(arms, lengths):
            px, py = cx + size * part * math.cos(a), cy + size * part * math.sin(a)
            for turn in (-60, 60):
                b = a + math.radians(turn)
                ex, ey = px + size * reach * math.cos(b), py + size * reach * math.sin(b)
                lines.append(((px, py), (ex, ey), 3))
                mx, my = (px + ex) / 2, (py + ey) / 2
                for twig in (0, turn * 2):
                    e = a + math.radians(twig)
                    lines.append(((mx, my), (mx + size * reach * .3 * math.cos(e), my + size * reach * .3 * math.sin(e)), 2))
    for ring in (.16, .30, .52):
        points = [(cx + size * ring * math.cos(math.radians(60 * k - 90)), cy + size * ring * math.sin(math.radians(60 * k - 90))) for k in range(7)]
        lines += [(p, q, 2) for p, q in zip(points, points[1:])]
    scale = 2
    for blur, wide, power in ((60, 7, .75), (14, 3, .6), (0, 1, .95)):
        layer = Image.new("L", (W * scale // (4 if blur else 1), H * scale // (4 if blur else 1)), 0)
        draw, f = ImageDraw.Draw(layer), layer.width / W
        for p, q, w in lines:
            draw.line([(p[0] * f, p[1] * f), (q[0] * f, q[1] * f)], fill=255, width=max(1, round(w * wide * f)))
        if blur:
            layer = layer.filter(ImageFilter.GaussianBlur(blur * f))
        cover = np.asarray(layer.resize((W, H), Image.LANCZOS), np.float32) / 255 * power
        image = mix(image, mix(accent, second, np.clip(d / size, 0, 1)[..., None]), cover[..., None])
    save(image, c["slug"] + "-crystal.jpg", rng)


def silk(c, rng):
    """Folds of light, like an aurora seen through ice."""
    bg, accent, second = rgb(c["bg"]), rgb(c["accent"]), rgb(c["accent2"])
    y, x = np.mgrid[0:H, 0:W].astype(np.float32)
    u, v = x / W, y / H
    image = np.broadcast_to(mix(bg, accent, .05), (H, W, 3)).copy()
    for k in range(5):
        t = k / 4
        wave = .24 + .15 * k + .13 * np.sin(u * math.pi * rng.uniform(1.0, 2.0) + rng.uniform(0, 6)) + .04 * np.sin(u * 9 + k * 2)
        away = v - wave
        glow = np.where(away > 0, np.exp(-np.maximum(away, 0) / (.10 + .05 * t)), np.exp(np.minimum(away, 0) / .006))
        image = mix(image, mix(accent, second, t), (glow * (.50 - .05 * k) * (.55 + .45 * np.sin(u * math.pi + k)))[..., None])
    image = mix(image, bg, np.clip((v - .72) / .5, 0, .8)[..., None])
    save(image, c["slug"] + "-silk.jpg", rng)


KINDS = {"ridges": ridges, "map": contours, "crystal": crystal, "silk": silk}


def paint(job):
    theme, kind = job
    KINDS[kind](theme, np.random.default_rng(sum(map(ord, theme["slug"] + kind))))


def emoji():
    ranges = [(0x1F600, 0x1F64F), (0x1F90C, 0x1F9FF), (0x1F400, 0x1F4FF), (0x1F300, 0x1F3FA), (0x1F500, 0x1F53D),
              (0x1F680, 0x1F6D7), (0x1FA70, 0x1FAF8), (0x2600, 0x27BF), (0x2B50, 0x2B55)]
    rows = []
    for first, last in ranges:
        for code in range(first, last + 1):
            name = unicodedata.name(chr(code), "")
            wide = unicodedata.east_asian_width(chr(code)) == "W"
            if name and "MODIFIER" not in name and (wide or code == 0x2764):
                rows.append([chr(code) + ("\ufe0f" if code == 0x2764 else ""), name.lower()])
    (OUT / "emoji.json").write_text(json.dumps(rows, ensure_ascii=False, separators=(",", ":")), encoding="utf-8", newline="\n")


if __name__ == "__main__":
    themes = json.loads((OUT / "themes.json").read_text(encoding="utf-8"))
    with ProcessPoolExecutor(6) as pool:
        list(pool.map(paint, [(theme, kind) for theme in themes for kind in theme["backgrounds"]]))
    emoji()
