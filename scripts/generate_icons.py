"""Generates the Cookly logo and every app icon size from one drawing.

The logo is a fork, spoon and knife in cream on a matcha-green tile.

Run from the project root:
    "../Tools/venv/bin/python" scripts/generate_icons.py
"""

import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
S = 1024  # master drawing size
SS = 2  # supersampling factor for smooth edges

MATCHA_LIGHT = (176, 201, 142)
MATCHA_DARK = (104, 138, 82)
CREAM = (250, 245, 232)


def _gradient(size):
    """Diagonal matcha gradient, light top-left to deeper bottom-right."""
    img = Image.new("RGB", (size, size))
    px = img.load()
    for y in range(size):
        for x in range(size):
            t = (x * 0.35 + y * 0.65) / size
            px[x, y] = tuple(
                round(a + (b - a) * t) for a, b in zip(MATCHA_LIGHT, MATCHA_DARK)
            )
    return img


def _bezier(p0, p1, p2, steps=24):
    pts = []
    for i in range(steps + 1):
        t = i / steps
        x = (1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0]
        y = (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1]
        pts.append((x, y))
    return pts


def _utensils_mask(size):
    """White utensils on black, drawn in a 1024 grid scaled to `size`."""
    k = size / S
    m = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(m)

    def rr(x0, y0, x1, y1, r):
        d.rounded_rectangle([x0 * k, y0 * k, x1 * k, y1 * k], radius=r * k, fill=255)

    def poly(points):
        d.polygon([(x * k, y * k) for x, y in points], fill=255)

    # --- Fork (left) ---
    fx = 318
    for i in range(4):
        tx = fx - 85 + i * 48
        rr(tx, 200, tx + 26, 450, 13)
    rr(fx - 85, 400, fx + 85, 470, 34)
    poly([(fx - 62, 460), (fx + 62, 460), (fx + 26, 540), (fx - 26, 540)])
    rr(fx - 28, 520, fx + 28, 850, 28)

    # --- Spoon (center) ---
    sx = 512
    d.ellipse([(sx - 84) * k, 190 * k, (sx + 84) * k, 430 * k], fill=255)
    poly([(sx - 26, 410), (sx + 26, 410), (sx + 28, 540), (sx - 28, 540)])
    rr(sx - 28, 520, sx + 28, 850, 28)

    # --- Knife (right) ---
    kx = 706
    spine = kx - 30
    blade = [(spine, 540), (spine, 210)]
    blade += _bezier((spine, 210), (kx + 70, 230), (kx + 44, 540))[1:]
    poly(blade)
    rr(kx - 30, 520, kx + 28, 850, 28)
    return m


def render(size, rounded=True, scale=1.0):
    """Render the icon. `scale` < 1 shrinks the utensils (maskable safe zone)."""
    big = size * SS
    bg = _gradient(256).resize((big, big), Image.BILINEAR)

    inner = int(big * scale)
    mask = _utensils_mask(inner)
    full = Image.new("L", (big, big), 0)
    off = (big - inner) // 2
    full.paste(mask, (off, off))

    shadow = full.filter(ImageFilter.GaussianBlur(big * 0.012))
    shadow_layer = Image.new("RGB", (big, big), (70, 96, 56))
    bg.paste(shadow_layer, (0, int(big * 0.008)), shadow.point(lambda v: v * 0.45))
    bg.paste(Image.new("RGB", (big, big), CREAM), (0, 0), full)

    out = bg.convert("RGBA")
    if rounded:
        corner = Image.new("L", (big, big), 0)
        ImageDraw.Draw(corner).rounded_rectangle(
            [0, 0, big - 1, big - 1], radius=int(big * 0.225), fill=255
        )
        out.putalpha(corner)
    return out.resize((size, size), Image.LANCZOS)


def save(img, path, rgb=False):
    path.parent.mkdir(parents=True, exist_ok=True)
    (img.convert("RGB") if rgb else img).save(path, optimize=True)
    print("wrote", path.relative_to(ROOT))


def main():
    # In-app logo
    save(render(512), ROOT / "assets/branding/cookly_logo.png")

    # Web
    save(render(64), ROOT / "web/favicon.png")
    save(render(192), ROOT / "web/icons/Icon-192.png")
    save(render(512), ROOT / "web/icons/Icon-512.png")
    save(render(192, rounded=False, scale=0.78), ROOT / "web/icons/Icon-maskable-192.png")
    save(render(512, rounded=False, scale=0.78), ROOT / "web/icons/Icon-maskable-512.png")

    # Android launcher icons
    for folder, px in {
        "mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192,
    }.items():
        save(render(px), ROOT / f"android/app/src/main/res/mipmap-{folder}/ic_launcher.png")

    # iOS (full-bleed, no transparency; iOS applies its own rounded mask)
    iconset = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    contents = json.loads((iconset / "Contents.json").read_text())
    for entry in contents["images"]:
        base = float(entry["size"].split("x")[0])
        px = round(base * int(entry["scale"].rstrip("x")))
        save(render(px, rounded=False), iconset / entry["filename"], rgb=True)


if __name__ == "__main__":
    main()
