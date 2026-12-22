"""Draws the Pixel Bus Loop logo: Android launcher icons (with adaptive
icon), the Android splash (11 and below, 12+) and the store / Firebase logo.

Run: python3 tools/generate_icons.py   (needs Pillow)

Adapted from Pixel Akari's generator. The picture is kept plain so that
it stays sharp at 48 × 48 on a home screen: one big yellow bus in pixel
art, seen from the front (destination sign, two-pane windshield,
mirrors, headlights, bumper), on a bright blue ground with a lighter halo
and a shadow under the wheels. The gameplay (jammed lot, passengers by
color) is left to the store's feature graphic and screenshots.
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent

BACKGROUND = (58, 140, 235)
HALO = (115, 185, 250)
SHADOW = (34, 92, 175)
SPLASH_BG = "#2A2F36"  # the app's dark gray

PALETTE = {
    "k": (30, 33, 40),  # outline
    "c": (255, 200, 40),  # yellow body
    "l": (255, 232, 130),  # roof shine
    "d": (222, 150, 20),  # dark body
    "g": (120, 200, 240),  # glass
    "G": (80, 150, 205),  # glass shade
    "w": (240, 250, 255),  # glass shine
    "y": (255, 250, 210),  # headlights
    "m": (150, 156, 168),  # mirrors, grille
    "n": (44, 52, 72),  # destination sign
    "e": (255, 214, 90),  # sign text
    "q": (245, 245, 245),  # bumper
    "Q": (190, 195, 205),  # bumper shade
    "b": (40, 42, 50),  # tires
    "B": (90, 94, 104),  # tire shine
}

# The left half of the bus front (16 × 33), mirrored for the right half.
BUS_FRONT_HALF = [
 "......kkkkkkkkkk",
 "....kkllllllllll",
 "...klllccccccccc",
 "..klcckkkkkkkkkk",
 "..klcckneeeeeeee",
 "..klcckkkkkkkkkk",
 "..klcccccccccccc",
 "kkklckkkkkkkkkkk",
 "kmkckgwwgggggggk",
 "kmkckgwggggggggk",
 "kmkckgggggggggGk",
 "kkkckggggggggGGk",
 "..kckgggggggGGGk",
 "..kckggggggGGGGk",
 "..kckgggggGGGGGk",
 "..kckGGGGGGGGGGk",
 "..kckkkkkkkkkkkk",
 "..kccccccccccccc",
 "..kcclllcccccccc",
 "..kckkkkkcckkkkk",
 "..kckyyykckmmmmm",
 "..kckyyykckkkkkk",
 "..kckkkkkckmmmmm",
 "..kccccccckkkkkk",
 "..kccccccccccccc",
 "..kddddddddddddd",
 "..kkkkkkkkkkkkkk",
 "..kqqqqqqqqqqqqq",
 "..kQQQQQQQQQQQQQ",
 "..kkkkkkkkkkkkkk",
 "...kbbbBk.......",
 "...kbbbbk.......",
 "....kkkk........",
]

# The picture is drawn on a grid of SIZE × SIZE pixels, plus a margin of
# ground around it when a launcher crops the edges.
SIZE = 44


def stamp(img, rows, x0, y0, palette):
    px = img.load()
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch in palette:
                px[x0 + x, y0 + y] = palette[ch] + (255,)


def draw_scene(margin=0):
    """The picture on a (SIZE + 2 margin) grid: ground, halo, shadow, bus."""
    n = SIZE + 2 * margin
    m = margin
    img = Image.new("RGBA", (n, n), BACKGROUND + (255,))
    d = ImageDraw.Draw(img)
    d.ellipse([m + 3, m + 3, m + SIZE - 4, m + SIZE - 4], fill=HALO + (255,))
    bus = [half + half[::-1] for half in BUS_FRONT_HALF]
    w, h = len(bus[0]), len(bus)
    x0 = m + (SIZE - w) // 2
    y0 = m + (SIZE - h) // 2 + 1
    d.ellipse([x0 - 2, y0 + h - 4, x0 + w + 1, y0 + h + 2], fill=SHADOW + (255,))
    stamp(img, bus, x0, y0, PALETTE)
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
    # SIZE / (SIZE + 2 margin) = 66 / 108 gives a margin of 14.
    adaptive_scene = draw_scene(margin=14)
    for density, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        save(icon(px), f"{res}/mipmap-{density}/ic_launcher.png", rgb=True)
        adaptive = px * 108 // 48
        save(Image.new("RGB", (adaptive, adaptive), BACKGROUND),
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
