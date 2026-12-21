"""Draws the Pixel Bus Loop logo: Android launcher icons (with adaptive
icon), the Android splash (11 and below, 12+) and the store / Firebase logo.

Run: python3 tools/generate_icons.py   (needs Pillow)

Adapted from Pixel Akari's generator. The picture, in pixel art: a yellow
bus seen from the front, stopped at a bus stop under a plain blue sky, two
passengers in yellow (the bus's color) waiting on the sidewalk by the stop
sign. The passengers are the game's own sprite, read from
lib/game/sprites/passenger_pixels.dart; the bus front is drawn here.
"""
import re
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SPRITES = ROOT / "lib/game/sprites"

SKY_TOP = (96, 180, 246)
SKY_BOTTOM = (190, 230, 255)
ROAD = (64, 70, 82)
SIDEWALK = (196, 190, 176)
SIDEWALK_TOP = (222, 216, 202)
CURB_SIDE = (150, 144, 132)
POLE = (110, 116, 128)
SIGN = (84, 142, 231)
SPLASH_BG = "#2A2F36"  # the home screen

PALETTE = {
    "k": (30, 33, 40),  # outline
    "c": (246, 197, 49),  # yellow body
    "d": (196, 146, 20),  # dark body
    "l": (255, 228, 120),  # roof shine
    "g": (150, 214, 240),  # glass
    "w": (240, 250, 255),  # glass shine
    "y": (255, 246, 200),  # headlight
    "m": (140, 146, 156),  # grille, mirrors
    "n": (44, 52, 72),  # destination sign
    "e": (255, 214, 90),  # sign text
    "q": (240, 240, 240),  # bumper
    "b": (34, 36, 44),  # tires
    "h": (90, 58, 34),  # hair
    "s": (242, 201, 160),  # skin
}
SHIRT = (246, 197, 49)
SHIRT_DARK = (184, 138, 18)

# The left half of the bus front (28 × 30), mirrored for the right half.
BUS_FRONT_HALF = [
    ".....kkkkkkkkk",
    "....klllllllll",
    "...klccccccccc",
    "..klcckkkkkkkk",
    "..kccknnnneeee",
    "..kcckkkkkkkkk",
    "..kccccccccccc",
    "kkkcckkkkkkkkk",
    "kmkckgwwgggggg",
    "kmkckgwggggggg",
    "kkkckggggggggg",
    "..kckggggggggg",
    "..kckggggggggg",
    "..kckggggggggg",
    "..kckggggggggg",
    "..kckkkkkkkkkk",
    "..kccccccccccc",
    "..kcclllcccccc",
    "..kckkkkcccccc",
    "..kckyykckkkkk",
    "..kckyykckmkmk",
    "..kcckkccckkkk",
    "..kccccccccccc",
    "..kddddddddddd",
    "..kkkkkkkkkkkk",
    "..kqqqqqqqqqqq",
    "..kkkkkkkkkkkk",
    "...kbbbk......",
    "...kbbbk......",
    "...kkkkk......",
]

# The picture is drawn on a grid of SIZE × SIZE pixels, plus a margin of
# sky and ground around it when a launcher crops the edges.
SIZE = 54
GROUND = 46  # top of the road


def passenger_rows():
    """The passenger sprite (passenger_pixels.dart), its 12 visible rows."""
    source = (SPRITES / "passenger_pixels.dart").read_text()
    match = re.search(r"const _body = (\[.*?\]);", source, re.S)
    return re.findall(r"'([^']*)'", match.group(1))[4:]


def stamp(img, rows, x0, y0, palette):
    px = img.load()
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch in palette:
                px[x0 + x, y0 + y] = palette[ch] + (255,)


def lerp(a, b, t):
    return tuple(round(p + (q - p) * t) for p, q in zip(a, b))


def draw_scene(margin=0):
    """The picture on a (SIZE + 2 margin) grid, sky and ground filling it."""
    n = SIZE + 2 * margin
    img = Image.new("RGBA", (n, n))
    d = ImageDraw.Draw(img)
    for y in range(n):
        d.line([0, y, n, y], fill=lerp(SKY_TOP, SKY_BOTTOM, y / (n - 1)) + (255,))
    o = margin
    ground = o + GROUND
    curb = o + 31
    d.rectangle([0, ground, n, n], fill=ROAD + (255,))
    d.rectangle([curb, ground - 2, n, n], fill=SIDEWALK + (255,))
    d.rectangle([curb, ground - 2, n, ground - 1], fill=SIDEWALK_TOP + (255,))
    d.rectangle([curb - 1, ground - 2, curb - 1, n], fill=CURB_SIDE + (255,))
    _stop_sign(d, o)
    d.rectangle([o + 2, ground, o + 29, ground + 1], fill=lerp(ROAD, (0, 0, 0), 0.4) + (255,))
    bus = [half + half[::-1] for half in BUS_FRONT_HALF]
    stamp(img, bus, o + 2, ground + 1 - len(bus), PALETTE)
    people = {**PALETTE, "c": SHIRT, "d": SHIRT_DARK}
    rows = passenger_rows()
    stamp(img, rows, o + 40, ground - 2 - len(rows), people)
    stamp(img, rows, o + 32, ground - 2 - len(rows), people)
    return img


def _stop_sign(d, o):
    """A round blue bus stop sign on a pole, at the curb."""
    white = (255, 255, 255, 255)
    d.rectangle([o + 33, o + 18, o + 34, o + GROUND - 2], fill=POLE + (255,))
    d.ellipse([o + 29, o + 9, o + 38, o + 18], fill=PALETTE["k"] + (255,))
    d.ellipse([o + 30, o + 10, o + 37, o + 17], fill=SIGN + (255,))
    d.rectangle([o + 32, o + 12, o + 35, o + 14], fill=white)
    d.point((o + 32, o + 15), fill=white)
    d.point((o + 35, o + 15), fill=white)


def scaled(scene, size):
    """The scene at size px: whole-pixel blow-up, then a smooth shrink."""
    n = scene.width
    big = n * (size // n + 1) * 4
    return scene.resize((big, big), Image.NEAREST).resize((size, size), Image.LANCZOS)


def icon(size, rounded=False):
    # A small margin, so round launcher masks keep the passengers whole.
    img = scaled(draw_scene(margin=3), size)
    if not rounded:
        return img
    mask = Image.new("L", (size * 4, size * 4), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, size * 4 - 1, size * 4 - 1], radius=int(size * 4 * 0.23), fill=255
    )
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(img, mask=mask.resize((size, size), Image.LANCZOS))
    return out


def save(img, rel, rgb=False):
    path = ROOT / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    (img.convert("RGB") if rgb else img).save(path)


def android(res):
    # The adaptive icon shows the middle 72/108 and keeps 66/108 safe:
    # SIZE / (SIZE + 2 margin) = 66 / 108 gives a margin of 17.
    adaptive_scene = draw_scene(margin=17)
    for density, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        save(icon(px), f"{res}/mipmap-{density}/ic_launcher.png", rgb=True)
        adaptive = px * 108 // 48
        save(Image.new("RGB", (adaptive, adaptive), SKY_TOP),
             f"{res}/mipmap-{density}/ic_launcher_background.png")
        save(scaled(adaptive_scene, adaptive), f"{res}/mipmap-{density}/ic_launcher_foreground.png")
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
