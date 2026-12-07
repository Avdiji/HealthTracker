"""Draws the HealthTracker app icon ("Calm Timeline" mark) with Pillow.

Outputs into health_tracker/assets/branding/:
  icon.png             1024 px, full icon (teal square + white mark), legacy launcher icon / splash
  icon_foreground.png  1024 px, transparent, white mark sized for the adaptive-icon safe zone
  icon_monochrome.png  1024 px, transparent, same mark (Android 13 themed icons tint it)
  splash.png           1024 px, transparent, teal mark for the splash screen
and tools/branding/preview.png (light/dark, round/squircle masks) for review.

Run from the repo root: python tools/branding/make_icon.py
"""

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "health_tracker" / "assets" / "branding"
SIZE = 1024
SS = 4  # supersampling for smooth edges

TEAL = (15, 157, 138, 255)  # accent, light
TEAL_DARK = (61, 214, 192, 255)  # accent, dark
WHITE = (255, 255, 255, 255)
BG_LIGHT = (251, 252, 252, 255)
BG_DARK = (18, 24, 23, 255)


def mark(color, scale=1.0):
    """A day as a timeline: a rail with two done events (filled dots) and the next one (ring) at the bottom,
    each with an event bar beside it. Centred as a whole, drawn in one colour."""
    s = SIZE * SS
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    u = s * scale  # all sizes relative to the canvas, then scaled
    gap = 0.20 * u  # distance between events
    r = 0.046 * u  # dot radius
    ring_w = 0.02 * u
    line_w = 0.018 * u
    bar_h = 0.046 * u
    bar_gap = 0.075 * u  # dot → bar
    bars = [0.30 * u, 0.22 * u, 0.26 * u]
    width = 2 * r + bar_gap + max(bars)
    x0 = (s - width) / 2  # left edge of the dots
    cx = x0 + r
    ys = [s / 2 - gap, s / 2, s / 2 + gap]

    # rail between the events
    pad = r + 0.022 * u
    for a, b in zip(ys, ys[1:]):
        d.rounded_rectangle([cx - line_w / 2, a + pad, cx + line_w / 2, b - pad], radius=line_w / 2, fill=color)
    for i, (y, length) in enumerate(zip(ys, bars)):
        if i < 2:
            d.ellipse([cx - r, y - r, cx + r, y + r], fill=color)  # done
        else:
            d.ellipse([cx - r, y - r, cx + r, y + r], outline=color, width=int(ring_w))  # next
        bx = cx + r + bar_gap
        d.rounded_rectangle([bx, y - bar_h / 2, bx + length, y + bar_h / 2], radius=bar_h / 2, fill=color)
    return img.resize((SIZE, SIZE), Image.LANCZOS)


def full_icon(bg, fg, scale):
    img = Image.new("RGBA", (SIZE, SIZE), bg)
    img.alpha_composite(mark(fg, scale))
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
    # Adaptive foreground: launchers crop to the inner ~66 %, so the mark is sized for that (flutter_launcher_icons adds a 16 % inset).
    full_icon(TEAL, WHITE, 1.05).save(OUT / "icon.png")
    mark(WHITE, 0.95).save(OUT / "icon_foreground.png")
    mark(WHITE, 0.95).save(OUT / "icon_monochrome.png")
    mark(TEAL, 0.5).save(OUT / "splash.png")

    # Preview sheet: light + dark home screen, round + squircle, plus the dark-theme variant.
    px, gap = 220, 60
    sheet = Image.new("RGBA", (gap + 4 * (px + gap), 2 * (px + gap) + gap), BG_LIGHT)
    d = ImageDraw.Draw(sheet)
    d.rectangle([0, px + gap * 1.5, sheet.width, sheet.height], fill=BG_DARK)
    light = full_icon(TEAL, WHITE, 1.05)
    dark = full_icon(TEAL_DARK, BG_DARK, 1.05)
    for row, y in enumerate([gap, px + 2 * gap]):
        for col, (img, shape) in enumerate(
            [(light, "circle"), (light, "squircle"), (dark, "circle"), (dark, "squircle")]
        ):
            sheet.alpha_composite(masked(img, shape, px), (gap + col * (px + gap), y))
    sheet.save(Path(__file__).with_name("preview.png"))
    print("written:", *sorted(p.name for p in OUT.iterdir()))


if __name__ == "__main__":
    main()
