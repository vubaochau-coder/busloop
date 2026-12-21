"""Draws the Pixel Bus Loop logo: Android launcher icons (with adaptive
icon), the Android splash (11 and below, 12+) and the store / Firebase logo.

Run: python3 tools/generate_icons.py   (needs Pillow)

Adapted from Pixel Akari's generator. The picture is the game itself, in its
own pixels: passengers at the curb on top, and below them three buses in the
lot, the yellow one pulling out toward them. Bus and passenger pixels are
read from lib/game/sprites/, so the icon follows the sprites.
"""
import re
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SPRITES = ROOT / "lib/game/sprites"

BACKGROUND = (42, 47, 54)  # the home screen (#2A2F36)
ASPHALT = (58, 64, 72)  # the lot (#3A4048)
CURB = (184, 178, 163)  # the curb (#B8B2A3)
SPLASH_BG = "#2A2F36"

COMMON = {
    "k": (30, 33, 40),  # outline
    "h": (90, 58, 34),  # hair
    "s": (242, 201, 160),  # skin
    "g": (207, 232, 245),  # glass
    "w": (255, 255, 255),  # glass shine
    "y": (255, 243, 176),  # headlight
    "r": (255, 106, 92),  # tail light
}
# (body, dark body) of each color, as lib/game/bus_palette.dart.
COLORS = {
    "red": ((227, 60, 50), (160, 40, 34)),
    "blue": ((84, 142, 231), (39, 88, 176)),
    "yellow": ((246, 197, 49), (184, 138, 18)),
    "green": ((59, 170, 80), (34, 112, 47)),
    "purple": ((134, 48, 203), (83, 35, 131)),
}

# The picture is drawn on a grid of SIZE × SIZE sprite pixels.
SIZE = 48


def _dart_strings(source, name):
    """The string list `const name = [...]` (or a single string) in source."""
    match = re.search(rf"const {name} = (\[.*?\]|'[^']*');", source, re.S)
    return re.findall(r"'([^']*)'", match.group(1))


def bus_rows(length):
    """The bus sprite of [length] tiles, front at the top (bus_pixels.dart)."""
    source = (SPRITES / "bus_pixels.dart").read_text()
    front = _dart_strings(source, "_front")
    side = _dart_strings(source, "_side")[0]
    rear = _dart_strings(source, "_rear")
    middle = 16 * length - 2 - len(front) - len(rear)
    return front + [side] * middle + rear


def passenger_rows():
    source = (SPRITES / "passenger_pixels.dart").read_text()
    return _dart_strings(source, "_body")


def stamp(img, rows, x0, y0, color):
    body, dark = COLORS[color]
    palette = {**COMMON, "c": body, "d": dark}
    px = img.load()
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch in palette:
                px[x0 + x, y0 + y] = palette[ch] + (255,)


def draw_scene():
    """The picture on a transparent SIZE × SIZE grid."""
    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rectangle([0, 15, SIZE - 1, SIZE - 1], fill=ASPHALT + (255,))
    d.rectangle([0, 13, SIZE - 1, 14], fill=CURB + (255,))
    people = passenger_rows()
    # Three passengers waiting, cropped to their 12 visible rows.
    for i, color in enumerate(("yellow", "yellow", "red")):
        stamp(img, people[4:], 1 + i * 15, 1, color)
    bus = bus_rows(2)
    stamp(img, bus, 2, 17, "red")
    stamp(img, bus, 32, 17, "blue")
    # The yellow bus pulls out over the curb, toward its passengers.
    stamp(img, bus, 17, 12, "yellow")
    return img


def art(size, fraction):
    """The picture scaled with sharp pixels, centred, fraction wide."""
    scene = draw_scene()
    side = int(size * fraction)
    # Whole-pixel blow-up first, then a smooth shrink: sharp, even pixels.
    big = SIZE * (side // SIZE + 1) * 4
    scaled = scene.resize((big, big), Image.NEAREST).resize((side, side), Image.LANCZOS)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.alpha_composite(scaled, ((size - side) // 2,) * 2)
    return out


def icon(size, rounded=False):
    bg = Image.new("RGBA", (size, size), BACKGROUND + (255,))
    # A margin, so round launcher masks do not cut the picture.
    pic = art(size, 0.84)
    bg.alpha_composite(pic)
    if not rounded:
        return bg
    mask = Image.new("L", (size * 4, size * 4), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, size * 4 - 1, size * 4 - 1], radius=int(size * 4 * 0.23), fill=255
    )
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(bg, mask=mask.resize((size, size), Image.LANCZOS))
    return out


def save(img, rel, rgb=False):
    path = ROOT / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    (img.convert("RGB") if rgb else img).save(path)


def android(res):
    for density, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        save(icon(px), f"{res}/mipmap-{density}/ic_launcher.png", rgb=True)
        adaptive = px * 108 // 48
        save(Image.new("RGB", (adaptive, adaptive), BACKGROUND),
             f"{res}/mipmap-{density}/ic_launcher_background.png")
        # The adaptive icon's safe zone is the middle 66/108.
        save(art(adaptive, 0.62), f"{res}/mipmap-{density}/ic_launcher_foreground.png")
    for density, px in {"mdpi": 160, "hdpi": 240, "xhdpi": 320, "xxhdpi": 480, "xxxhdpi": 640}.items():
        save(icon(px, rounded=True), f"{res}/drawable-{density}/splash_logo.png")
        size = px * 288 // 160
        # Android 12+ crops the splash icon to a circle: keep it in the middle.
        canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        logo = icon(int(size * 0.5), rounded=True)
        canvas.alpha_composite(logo, ((size - logo.width) // 2,) * 2)
        save(canvas, f"{res}/drawable-{density}/splash_icon.png")
    (ROOT / f"{res}/values/colors.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        f'    <color name="splash_background">{SPLASH_BG}</color>\n</resources>\n'
    )


def main():
    android("android/app/src/main/res")
    # Large logo for the store, Firebase and the README.
    save(icon(1024, rounded=True), "assets/branding/logo.png")
    save(icon(512), "assets/branding/logo_square_512.png", rgb=True)


if __name__ == "__main__":
    main()
