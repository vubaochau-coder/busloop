"""Draws the Pixel Bus Loop logo: Android launcher icons (with adaptive
icon), the Android splash (11 and below, 12+) and the store / Firebase logo.

Run: python3 tools/generate_icons.py   (needs Pillow)

Adapted from Pixel Akari's generator. The picture is kept as plain as
possible so that it stays sharp at 48 × 48 on a home screen: one yellow
bus seen from above, a white arrow on its roof (as on the game's buses),
driving up a blue road between two dashed lane lines, with a hard shadow.
The gameplay (jammed lot, passengers by color) is left to the store's
feature graphic and screenshots.
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent

ROAD = (46, 92, 160)
LANE = (112, 152, 208)
SHADOW = (30, 62, 115)
SPLASH_BG = "#2A2F36"  # the app's dark gray

PALETTE = {
    "k": (30, 33, 40),  # outline
    "c": (246, 197, 49),  # yellow body
    "l": (255, 228, 120),  # light edge
    "d": (214, 150, 30),  # shaded edge
    "g": (52, 66, 86),  # glass
    "G": (106, 136, 168),  # glass shine
    "w": (255, 255, 255),  # arrow
    "y": (255, 243, 176),  # headlights
    "r": (227, 60, 50),  # tail lights
}

# The bus from above, front at the top: 14 × 24, mirrors on rows 4–6.
BUS = [
    "..kkkkkkkkkk..",
    ".kyllllllllyk.",
    ".klccccccccdk.",
    ".klkkkkkkkkdk.",
    "kklkGGggggkdkk",
    "cklkGgggggkdkc",
    "kklkkkkkkkkdkk",
    ".klccccccccdk.",
    ".klcccwwcccdk.",
    ".klccwwwwccdk.",
    ".klcwwwwwwcdk.",
    ".klwwwwwwwwdk.",
    ".klcccwwcccdk.",
    ".klcccwwcccdk.",
    ".klcccwwcccdk.",
    ".klcccwwcccdk.",
    ".klccccccccdk.",
    ".klccccccccdk.",
    ".klccccccccdk.",
    ".klkkkkkkkkdk.",
    ".klkggggggkdk.",
    ".kddddddddddk.",
    ".krddddddddrk.",
    "..kkkkkkkkkk..",
]

# The picture is drawn on a grid of SIZE × SIZE pixels, plus a margin of
# road around it when a launcher crops the edges.
SIZE = 32
BUS_X, BUS_Y = 9, 4
LANE_EVERY = 21  # pixels between two lane lines
LANE_X = 5  # the first lane line, left of the bus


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
        for y in range((o - 1) % 6 - 6, n, 6):
            d.rectangle([x, y, x, y + 2], fill=LANE + (255,))
    shadow = {ch: SHADOW for ch in PALETTE}
    stamp(img, BUS, o + BUS_X + 1, o + BUS_Y + 1, shadow)
    stamp(img, BUS, o + BUS_X, o + BUS_Y, PALETTE)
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
    # SIZE / (SIZE + 2 margin) = 66 / 108 gives a margin of 10.
    adaptive_scene = draw_scene(margin=10)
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
