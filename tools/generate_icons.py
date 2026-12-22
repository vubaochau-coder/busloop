"""Draws the Pixel Bus Loop logo: Android launcher icons (with adaptive
icon), the Android splash (11 and below, 12+) and the store / Firebase logo.

Run: python3 tools/generate_icons.py   (needs Pillow)

Adapted from Pixel Akari's generator. The picture is kept as plain as
possible so that it stays sharp at 48 × 48 on a home screen: one big
yellow bus seen from above (windshield, side windows, tail lights), a bold
white arrow on its roof as on the game's buses, driving up a blue road between two dashed lane lines, with a hard shadow.
The gameplay (jammed lot, passengers by color) is left to the store's
feature graphic and screenshots.
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent

ROAD = (40, 86, 158)
LANE = (112, 152, 208)
SHADOW = (24, 54, 108)
SPLASH_BG = "#2A2F36"  # the app's dark gray

PALETTE = {
    "k": (30, 33, 40),  # outline
    "c": (246, 197, 49),  # yellow body
    "l": (255, 228, 120),  # light edge, roof shine
    "d": (214, 150, 30),  # shaded edge
    "D": (178, 118, 18),  # arrow shadow, bumper
    "g": (44, 56, 76),  # glass
    "G": (120, 150, 184),  # glass shine
    "w": (255, 255, 255),  # arrow
    "y": (255, 243, 176),  # headlights
    "r": (227, 60, 50),  # tail lights
}

# The picture is drawn on a grid of SIZE × SIZE pixels, plus a margin of
# road around it when a launcher crops the edges.
SIZE = 40
BUS_W, BUS_H = 20, 34
BUS_X, BUS_Y = 10, 2
LANE_EVERY = 31  # pixels between two lane lines
LANE_X = 4  # the first lane line, left of the bus


def bus_rows():
    """The bus from above, front at the top, BUS_W × BUS_H letters."""
    g = [["."] * BUS_W for _ in range(BUS_H)]

    def box(x0, y0, x1, y1, ch):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                g[y][x] = ch

    box(1, 0, 18, BUS_H - 1, "k")
    box(2, 1, 17, BUS_H - 2, "c")
    for x, y in [(1, 0), (2, 0), (1, 1), (17, 0), (18, 0), (18, 1),
                 (1, BUS_H - 1), (18, BUS_H - 1)]:
        g[y][x] = "."
    g[1][2] = g[1][17] = "k"
    box(2, 2, 2, BUS_H - 3, "l")  # light left edge
    box(17, 2, 17, BUS_H - 3, "d")  # shaded right edge
    box(3, 1, 16, 1, "l")  # front cap shine
    box(3, 2, 4, 3, "y")  # headlights
    box(15, 2, 16, 3, "y")
    box(0, 6, 1, 8, "k")  # mirrors
    box(18, 6, 19, 8, "k")
    g[7][0] = g[7][19] = "c"
    box(3, 5, 16, 11, "k")  # windshield
    box(4, 6, 15, 10, "g")
    for i in range(3):
        g[6 + i][5 + i] = g[6 + i][6 + i] = "G"
    for y in range(13, 29, 4):  # side windows
        box(2, y, 2, y + 2, "g")
        box(17, y, 17, y + 2, "g")
    box(4, 13, 15, 13, "l")  # roof shine
    _arrow(g)
    box(3, 28, 16, 31, "k")  # rear window
    box(4, 29, 15, 30, "g")
    box(2, 32, 17, 32, "D")  # bumper
    box(2, 31, 3, 32, "r")  # tail lights
    box(16, 31, 17, 32, "r")
    return ["".join(row) for row in g]


def _arrow(g):
    """A bold white arrow on the roof, with a dark gold shadow."""
    cells = []
    for i, half in enumerate(range(1, 6)):
        cells += [(9.5 + dx, 15 + i) for dx in range(-half, half)]
    cells += [(x, y) for y in range(20, 27) for x in (7.5, 8.5, 9.5, 10.5)]
    cells = [(int(x + 0.5), y) for x, y in cells]
    for x, y in cells:
        if (x + 1, y + 1) not in cells:
            g[y + 1][x + 1] = "D"
    for x, y in cells:
        g[y][x] = "w"


def stamp(img, rows, x0, y0, palette):
    px = img.load()
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch in palette:
                px[x0 + x, y0 + y] = palette[ch] + (255,)


def draw_scene(margin=0):
    """The picture on a (SIZE + 2 margin) grid: road, lanes, shadow, bus."""
    n = SIZE + 2 * margin
    o = margin
    img = Image.new("RGBA", (n, n), ROAD + (255,))
    d = ImageDraw.Draw(img)
    first = o + LANE_X - LANE_EVERY * ((o + LANE_X) // LANE_EVERY)
    for x in range(first, n, LANE_EVERY):
        for y in range((o - 1) % 7 - 7, n, 7):
            d.rectangle([x, y, x + 1, y + 3], fill=LANE + (255,))
    bus = bus_rows()
    shadow = {ch: SHADOW for ch in PALETTE}
    stamp(img, bus, o + BUS_X + 2, o + BUS_Y + 2, shadow)
    stamp(img, bus, o + BUS_X, o + BUS_Y, PALETTE)
    return img


def scaled(scene, size):
    """The scene at size px: whole-pixel blow-up, then a smooth shrink."""
    n = scene.width
    big = n * (size // n + 1) * 4
    return scene.resize((big, big), Image.NEAREST).resize((size, size), Image.LANCZOS)


def icon(size, rounded=False):
    # A small margin, so round launcher masks keep the bus whole.
    img = scaled(draw_scene(margin=2), size)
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
    # SIZE / (SIZE + 2 margin) = 66 / 108 gives a margin of 13.
    adaptive_scene = draw_scene(margin=13)
    for density, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        save(icon(px), f"{res}/mipmap-{density}/ic_launcher.png", rgb=True)
        adaptive = px * 108 // 48
        save(Image.new("RGB", (adaptive, adaptive), ROAD),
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
