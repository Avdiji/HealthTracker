"""Draws the FitRep app icon (kettlebell, shape from mockups/icons/round6/42-shine.svg) with Pillow.

Outputs into health_tracker/assets/branding/:
  icon.png             1024 px, full icon (teal square + light mark), legacy launcher icon
  icon_foreground.png  1024 px, transparent, mark sized for the adaptive-icon safe zone
  icon_monochrome.png  1024 px, transparent, same mark in one colour (Android 13 themed icons tint it)
  splash.png           1024 px, transparent, teal mark for the light splash screen
  splash_dark.png      1024 px, transparent, bright teal mark for the dark splash screen
and tools/branding/preview.png (launcher masks, themed icon, both splash screens) for review.

Run from the repo root: python tools/branding/make_icon.py
"""

from math import cos, radians, sin
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "health_tracker" / "assets" / "branding"
SIZE = 1024
SS = 4  # supersampling for smooth edges

# Colours of the app theme (lib/config/theme.dart) and softer tints of them for the grip.
WHITE = (255, 255, 255, 255)
TEAL = (15, 157, 138, 255)  # accent, light
TEAL_SOFT = (108, 197, 184, 255)
TEAL_DARK = (61, 214, 192, 255)  # accent, dark
TEAL_DARK_SOFT = (42, 143, 129, 255)
MINT = (169, 227, 217, 255)
ICON_BG = TEAL  # also adaptive_icon_background in flutter_launcher_icons.yaml
BG_LIGHT = (251, 252, 252, 255)
BG_DARK = (18, 24, 23, 255)

CENTER = (512, 495)  # middle of the mark in the SVG's 1024 px canvas
BODY = (512, 628)  # centre of the round body


def quad(a, c, b, n=48):
    """Points on a quadratic Bezier curve from a to b with control point c."""
    ts = [i / n for i in range(n + 1)]
    return [tuple((1 - t) ** 2 * a[k] + 2 * t * (1 - t) * c[k] + t * t * b[k] for k in (0, 1)) for t in ts]


def arc(r, start, end, n=240):
    """Points on a circle around the body's centre, angles in degrees, clockwise from the right."""
    angles = [radians(start + (end - start) * i / n) for i in range(n + 1)]
    return [(BODY[0] + r * cos(a), BODY[1] + r * sin(a)) for a in angles]


def mark(body, grip, scale=1.0):
    """A kettlebell: coloured grip, round body with a flat base, and a highlight cut out of the body."""
    s = SIZE * SS
    k = SS * scale

    def at(p):
        return (s / 2 + (p[0] - CENTER[0]) * k, s / 2 + (p[1] - CENTER[1]) * k)

    def stroke(mask, points, width, fill):
        d, r = ImageDraw.Draw(mask), width * k / 2
        pts = [at(p) for p in points]
        d.line(pts, fill=fill, width=round(2 * r))
        for x, y in pts:
            d.ellipse([x - r, y - r, x + r, y + r], fill=fill)

    grip_mask = Image.new("L", (s, s), 0)
    handle = [(372, 470), *quad((338, 292), (318, 180), (430, 180)), *quad((594, 180), (706, 180), (686, 292)), (652, 470)]
    stroke(grip_mask, handle, 92, 255)
    ImageDraw.Draw(grip_mask).polygon([at(p) for p in arc(300, 0, 360)], fill=0)  # gap between grip and body

    body_mask = Image.new("L", (s, s), 0)
    outline = [*arc(272, 126, 414), *quad((672, 848), (660, 856), (640, 856)), *quad((384, 856), (364, 856), (352, 848))]
    ImageDraw.Draw(body_mask).polygon([at(p) for p in outline], fill=255)
    stroke(body_mask, arc(196, 188, 238), 40, 0)  # highlight

    # Scale the masks, not the colours, so the edges stay clean on every background.
    grip_mask, body_mask = (m.resize((SIZE, SIZE), Image.LANCZOS) for m in (grip_mask, body_mask))
    img = Image.new("RGBA", (SIZE, SIZE), body)
    img.paste(grip, (0, 0), grip_mask)
    img.putalpha(ImageChops.lighter(grip_mask, body_mask))
    return img


def on(bg, fg):
    img = Image.new("RGBA", (SIZE, SIZE), bg)
    img.alpha_composite(fg)
    return img


def masked(img, shape, px):
    img = img.resize((px, px), Image.LANCZOS)
    m = Image.new("L", (px * SS, px * SS), 0)
    d = ImageDraw.Draw(m)
    if shape == "circle":
        d.ellipse([0, 0, px * SS - 1, px * SS - 1], fill=255)
    else:
        d.rounded_rectangle([0, 0, px * SS - 1, px * SS - 1], radius=px * SS * 0.3, fill=255)
    out = Image.new("RGBA", (px, px), (0, 0, 0, 0))
    out.paste(img, (0, 0), m.resize((px, px), Image.LANCZOS))
    return out


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    # Adaptive foreground: flutter_launcher_icons adds a 16 % inset, so the canvas is about what the launcher shows.
    icon = on(ICON_BG, mark(BG_LIGHT, MINT, 0.76))
    mono = mark(WHITE, WHITE, 0.76)
    splash, splash_dark = mark(TEAL, TEAL_SOFT, 0.6), mark(TEAL_DARK, TEAL_DARK_SOFT, 0.6)
    icon.save(OUT / "icon.png")
    mark(BG_LIGHT, MINT, 0.76).save(OUT / "icon_foreground.png")
    mono.save(OUT / "icon_monochrome.png")
    splash.save(OUT / "splash.png")
    splash_dark.save(OUT / "splash_dark.png")

    # Preview sheet: round, squircle and themed icon plus the splash, on light (top) and dark (bottom).
    px, gap = 220, 60
    sheet = Image.new("RGBA", (gap + 4 * (px + gap), 2 * (px + gap) + gap), BG_LIGHT)
    ImageDraw.Draw(sheet).rectangle([0, px + gap * 1.5, sheet.width, sheet.height], fill=BG_DARK)
    themed = on((52, 75, 70, 255), mono)
    for y, launch in ((gap, splash), (px + 2 * gap, splash_dark)):
        tiles = [masked(icon, "circle", px), masked(icon, "squircle", px), masked(themed, "circle", px)]
        tiles.append(launch.resize((px, px), Image.LANCZOS))
        for col, tile in enumerate(tiles):
            sheet.alpha_composite(tile, (gap + col * (px + gap), y))
    sheet.save(Path(__file__).with_name("preview.png"))
    print("written:", *sorted(p.name for p in OUT.iterdir()))


if __name__ == "__main__":
    main()
