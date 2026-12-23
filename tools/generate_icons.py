"""Builds the Rumbus app logo from one source picture: Android launcher
icons (with adaptive icon), the Android splash (11 and below, 12+) and the
store / Firebase logo.

Run: python3 tools/generate_icons.py   (needs Pillow)

The source is assets/branding/icon_source.png (1024 x 1024, chosen by the
project owner): a yellow bus jumping in a 3/4 view, three cheering
passengers, exhaust puffs and sparkles on a sky-blue sunburst. It only
looks like pixel art (its "pixels" are not on one grid), so it is never
traced into a sprite: every output is that picture, only resized (Lanczos),
masked or placed on a canvas. To change the logo, replace the source and
run this script again.
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "assets/branding/icon_source.png"
SPLASH_BG = "#2A2F36"  # the app's dark gray

# Adaptive icon layer: 108 units, of which launchers show the middle 72 and
# always keep the middle 66 (any mask shape). The picture's own edge holds
# only sparkles and rays, so it is shown at 70 units: the bus stays in the
# safe zone and the crop matches the legacy round icon.
ADAPTIVE_LAYER = 108
ADAPTIVE_PICTURE = 70


def source():
    return Image.open(SOURCE).convert("RGBA")


def resized(img, size):
    return img.resize((size, size), Image.LANCZOS)


def rounded(img, radius=0.23):
    size = img.width
    mask = Image.new("L", (size * 4, size * 4), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, size * 4 - 1, size * 4 - 1], radius=int(size * 4 * radius), fill=255
    )
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(img, mask=mask.resize((size, size), Image.LANCZOS))
    return out


def icon(src, size, round_corners=False):
    img = resized(src, size)
    return rounded(img) if round_corners else img


def adaptive_background(src, size):
    """The picture at ADAPTIVE_PICTURE / 108 of the layer, centered.

    The sunburst rays come from the middle, so the ring around the picture
    is filled by carrying each ray outward: a pixel there takes the color
    of the picture's edge on the line from the center. Launchers that move
    or zoom the layer then show more rays, never a cut edge.
    """
    inner = size * ADAPTIVE_PICTURE // ADAPTIVE_LAYER
    offset = (size - inner) // 2
    picture = resized(src, inner)
    px = picture.load()
    layer = Image.new("RGBA", (size, size))
    out = layer.load()
    half = size / 2
    edge = inner / 2 - 2  # a little inside the edge, clear of resampling
    for y in range(size):
        for x in range(size):
            dx, dy = x + 0.5 - half, y + 0.5 - half
            scale = edge / max(abs(dx), abs(dy), 1e-6)
            if scale >= 1:
                continue
            sx = min(inner - 1, max(0, int(inner / 2 + dx * scale)))
            sy = min(inner - 1, max(0, int(inner / 2 + dy * scale)))
            out[x, y] = px[sx, sy]
    layer.paste(picture, (offset, offset))
    return layer


def save(img, rel, rgb=False):
    path = ROOT / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    (img.convert("RGB") if rgb else img).save(path)


def android(src, res):
    densities = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    for density, px in densities.items():
        save(icon(src, px), f"{res}/mipmap-{density}/ic_launcher.png", rgb=True)
        adaptive = px * ADAPTIVE_LAYER // 48
        # The whole picture sits in the background layer, so the foreground
        # stays empty and nothing can slide apart when the launcher animates.
        save(adaptive_background(src, adaptive), f"{res}/mipmap-{density}/ic_launcher_background.png", rgb=True)
        save(Image.new("RGBA", (adaptive, adaptive), (0, 0, 0, 0)),
             f"{res}/mipmap-{density}/ic_launcher_foreground.png")
    splash = {"mdpi": 160, "hdpi": 240, "xhdpi": 320, "xxhdpi": 480, "xxxhdpi": 640}
    for density, px in splash.items():
        save(icon(src, px, round_corners=True), f"{res}/drawable-{density}/splash_logo.png")
        size = px * 288 // 160
        # Android 12+ crops the splash icon to a circle: keep it in the middle.
        canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        logo = icon(src, int(size * 0.5), round_corners=True)
        canvas.alpha_composite(logo, ((size - logo.width) // 2,) * 2)
        save(canvas, f"{res}/drawable-{density}/splash_icon.png")
    (ROOT / f"{res}/values/colors.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        f'    <color name="splash_background">{SPLASH_BG}</color>\n</resources>\n'
    )


def main():
    src = source()
    android(src, "android/app/src/main/res")
    # Large logo for the store, Firebase and the README.
    save(icon(src, 1024, round_corners=True), "assets/branding/logo.png")
    save(icon(src, 512), "assets/branding/logo_square_512.png", rgb=True)


if __name__ == "__main__":
    main()
