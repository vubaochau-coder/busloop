"""Draws the Pixel Bus Loop logo: Android launcher icons (with adaptive
icon), the Android splash (11 and below, 12+) and the store / Firebase logo.

Run: python3 tools/generate_icons.py   (needs Pillow)

Adapted from Pixel Akari's generator. The picture is kept plain so that
it stays sharp at 48 × 48 on a home screen: one big yellow bus in pixel
art, seen three-quarters from the front (a row of side windows, so it
reads as a bus and not a car), on a bright blue ground with a lighter
halo and a hard shadow. The gameplay (jammed lot, passengers by color) is
left to the store's feature graphic and screenshots.
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent

BACKGROUND = (64, 150, 240)
HALO = (110, 180, 250)
SHADOW = (36, 96, 180)
SPLASH_BG = "#2A2F36"  # the app's dark gray

OUTLINE = (30, 33, 40)
BODY = (246, 197, 49)
SHINE = (255, 228, 120)
SHADE = (214, 150, 30)
GLASS = (150, 214, 240)
GLASS_SHINE = (235, 248, 255)
GLASS_SHADE = (96, 150, 190)
SIGN_TEXT = (255, 214, 90)
HEADLIGHT = (255, 246, 200)
BUMPER = (240, 240, 240)
TAIL_LIGHT = (227, 60, 50)
TIRE = (34, 36, 44)
HUB = (150, 156, 166)

# The picture is drawn on a grid of SIZE × SIZE pixels, plus a margin of
# ground around it when a launcher crops the edges.
SIZE = 44

# The side of the bus in three flat steps, the far end a little lower:
# left, right, top and bottom of each step.
SIDE_STEPS = [(5, 11, 12, 34), (12, 19, 11, 35), (20, 27, 10, 36)]


def draw_scene(margin=0):
    """The picture on a (SIZE + 2 margin) grid: ground, halo, shadow, bus."""
    n = SIZE + 2 * margin
    img = Image.new("RGBA", (n, n), BACKGROUND + (255,))
    d = ImageDraw.Draw(img)

    def fill(x0, y0, x1, y1, color):
        d.rectangle([x0 + margin, y0 + margin, x1 + margin, y1 + margin],
                    fill=color + (255,))

    def oval(x0, y0, x1, y1, color):
        d.ellipse([x0 + margin, y0 + margin, x1 + margin, y1 + margin],
                  fill=color + (255,))

    oval(4, 4, 40, 40, HALO)
    oval(3, 34, 42, 41, SHADOW)
    _side(fill)
    _front(fill)
    for x, y in [(10, 34), (22, 36)]:
        oval(x - 3, y - 3, x + 3, y + 3, TIRE)
        fill(x - 1, y - 1, x, y, HUB)
    return img


def _side(fill):
    """Window over window along the side, a stripe, a tail light."""
    for x0, x1, top, bottom in SIDE_STEPS:
        fill(x0, top, x1, bottom, OUTLINE)
    for i, (x0, x1, top, bottom) in enumerate(SIDE_STEPS):
        left = x0 + 1 if i == 0 else x0
        if i > 0:  # the pillar between two steps, below the windows
            fill(x0 - 1, top + 12, x0 - 1, bottom - 1, SHADE)
        fill(left, top + 1, x1, bottom - 1, BODY)
        fill(left, top + 1, x1, top + 1, SHINE)
        fill(left, top + 3, x1, top + 11, OUTLINE)
        fill(left + 1, top + 4, x1 - 1, top + 10, GLASS)
        fill(left + 1, top + 4, left + 2, top + 4, GLASS_SHINE)
        fill(left + 1, top + 5, left + 1, top + 5, GLASS_SHINE)
        fill(left, top + 15, x1, top + 15, SHADE)
        fill(left, bottom - 1, x1, bottom - 1, SHADE)
    fill(6, 29, 6, 31, TAIL_LIGHT)


def _front(fill):
    """Destination sign, wide windshield, headlights, bumper, mirror."""
    fill(27, 9, 40, 37, OUTLINE)
    fill(28, 10, 39, 36, BODY)
    fill(28, 10, 39, 10, SHINE)
    fill(39, 11, 39, 36, SHADE)
    fill(29, 11, 38, 13, OUTLINE)
    fill(30, 12, 37, 12, SIGN_TEXT)
    fill(28, 15, 39, 25, OUTLINE)
    fill(29, 16, 38, 24, GLASS)
    fill(30, 17, 31, 17, GLASS_SHINE)
    fill(30, 18, 30, 18, GLASS_SHINE)
    fill(29, 24, 38, 24, GLASS_SHADE)
    for x in (29, 36):
        fill(x, 29, x + 2, 31, OUTLINE)
        fill(x + 1, 30, x + 1, 30, HEADLIGHT)
    fill(33, 30, 34, 31, OUTLINE)
    fill(27, 34, 41, 36, OUTLINE)
    fill(28, 35, 40, 35, BUMPER)
    fill(41, 14, 42, 19, OUTLINE)
    fill(42, 15, 42, 15, BODY)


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
