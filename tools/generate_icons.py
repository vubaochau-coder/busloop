"""Draws the Pixel Bus Loop logo: Android launcher icons (with adaptive
icon), the Android splash (11 and below, 12+) and the store / Firebase logo.

Run: python3 tools/generate_icons.py   (needs Pillow)

Adapted from Pixel Akari's generator. The picture, in pixel art: a yellow
bus seen from the front, stopped at the game's terminal (brick front,
blue and cream awning, open doors) under a strip of sky, a passenger in
red and one in blue waiting by the doors. The passengers are the game's
own sprite, read from lib/game/sprites/passenger_pixels.dart; the bus
front and the terminal are drawn here, in the terminal's colors
(lib/game/painters/terminal_painter.dart).
"""
import re
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SPRITES = ROOT / "lib/game/sprites"

SKY = (143, 198, 232)  # the game's sky (terminal_painter.dart)
CLOUD = (244, 248, 251)
ROOF = (74, 79, 87)
TRIM = (233, 221, 190)
BRICK = (181, 101, 63)
MORTAR = (148, 80, 47)
FRAME = (110, 58, 38)
INSIDE = (43, 37, 51)
INSIDE_LIGHT = (61, 53, 71)
GLASS = (127, 168, 201)
AWNING = (79, 142, 219)
PAVING = (205, 209, 214)
PAVING_LIGHT = (218, 221, 225)
ROAD = (48, 52, 59)
SPLASH_BG = "#2A2F36"  # the app's dark gray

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
# Shirts of the passengers waiting by the bus: the game's red and blue.
SHIRTS = [((227, 60, 50), (160, 40, 34)), ((84, 142, 231), (39, 88, 176))]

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
GROUND = 48  # top of the road
ROOF_TOP = 5
AWNING_TOP = 24
PAVING_TOP = 42  # the sidewalk in front of the doors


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


def draw_scene(margin=0):
    """The picture on a (SIZE + 2 margin) grid: the game's terminal (brick
    front, striped awning, doors) under a strip of sky, a yellow bus seen
    from the front at the curb, a passenger in red and one in blue waiting
    by the doors. Margins carry the sky, the wall and the road outwards."""
    n = SIZE + 2 * margin
    o = margin
    img = Image.new("RGBA", (n, n), SKY + (255,))
    d = ImageDraw.Draw(img)
    _cloud(d, o + 3, o + 2)
    _cloud(d, o + 38, o - 3)
    d.rectangle([0, o + ROOF_TOP, n, o + ROOF_TOP + 3], fill=ROOF + (255,))
    d.rectangle([0, o + ROOF_TOP + 4, n, o + ROOF_TOP + 4], fill=TRIM + (255,))
    d.rectangle([0, o + ROOF_TOP + 5, n, o + PAVING_TOP - 1], fill=BRICK + (255,))
    _bricks(d, n, o)
    # A door every 42 pixels, a window over it; margins repeat them.
    for x in range(o + 1 - 42 * ((o + 41) // 42), n, 42):
        _window(d, x, o + ROOF_TOP + 8)
        _door(d, x - 2, o + AWNING_TOP + 5, o + PAVING_TOP - 1)
    _awning(d, n, o)
    d.rectangle([0, o + PAVING_TOP, n, o + GROUND - 1], fill=PAVING + (255,))
    d.rectangle([0, o + PAVING_TOP, n, o + PAVING_TOP], fill=PAVING_LIGHT + (255,))
    d.rectangle([0, o + GROUND, n, n], fill=ROAD + (255,))
    d.rectangle([0, o + GROUND, n, o + GROUND], fill=TRIM + (255,))
    rows = passenger_rows()
    for (shirt, dark), x in zip(SHIRTS, (o - 1, o + 41)):
        people = {**PALETTE, "c": shirt, "d": dark}
        stamp(img, rows, x, o + GROUND - 1 - len(rows), people)
    d.rectangle([o + 13, o + GROUND + 1, o + 40, o + GROUND + 2], fill=(28, 30, 36, 255))
    bus = [half + half[::-1] for half in BUS_FRONT_HALF]
    stamp(img, bus, o + 13, o + GROUND + 2 - len(bus), PALETTE)
    return img


def _cloud(d, x, y):
    white = CLOUD + (255,)
    d.rectangle([x + 3, y, x + 9, y + 1], fill=white)
    d.rectangle([x, y + 2, x + 13, y + 3], fill=white)


def _bricks(d, n, o):
    """Mortar lines every 4 rows, joints every 8 pixels, staggered."""
    mortar = MORTAR + (255,)
    for i, y in enumerate(range(o + ROOF_TOP + 9, o + PAVING_TOP, 4)):
        d.line([0, y, n, y], fill=mortar)
        shift = (o + 4 * (i % 2)) % 8
        for x in range(shift, n, 8):
            d.line([x, y - 3, x, y - 1], fill=mortar)


def _window(d, x, y):
    d.rectangle([x, y, x + 9, y + 7], fill=FRAME + (255,))
    d.rectangle([x + 1, y + 1, x + 8, y + 6], fill=GLASS + (255,))
    d.rectangle([x + 2, y + 2, x + 3, y + 2], fill=CLOUD + (255,))
    d.rectangle([x, y + 8, x + 9, y + 8], fill=TRIM + (255,))


def _door(d, x, top, bottom):
    """An open door with glass panes at both sides, as in the game."""
    d.rectangle([x, top, x + 13, bottom], fill=FRAME + (255,))
    d.rectangle([x + 1, top + 1, x + 12, bottom], fill=INSIDE + (255,))
    d.rectangle([x + 1, top + 1, x + 12, top + 3], fill=INSIDE_LIGHT + (255,))
    d.rectangle([x + 1, top + 1, x + 2, bottom], fill=GLASS + (255,))
    d.rectangle([x + 11, top + 1, x + 12, bottom], fill=GLASS + (255,))


def _awning(d, n, o):
    """Blue and cream stripes, 4 pixels each, scalloped, with a shadow."""
    top = o + AWNING_TOP
    d.rectangle([0, top, n, top + 3], fill=TRIM + (255,))
    for x in range((o % 8) - 8, n, 8):
        d.rectangle([x, top, x + 3, top + 3], fill=AWNING + (255,))
        d.rectangle([x + 1, top + 4, x + 2, top + 4], fill=AWNING + (255,))
        d.rectangle([x + 5, top + 4, x + 6, top + 4], fill=TRIM + (255,))
    d.line([0, top + 5, n, top + 5], fill=MORTAR + (255,))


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
        save(Image.new("RGB", (adaptive, adaptive), SKY),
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
