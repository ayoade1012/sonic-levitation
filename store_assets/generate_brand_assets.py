#!/usr/bin/env python3
"""Generate Sonic Levitation brand assets with Pillow.

Outputs:
  store_assets/app-icon-512.png      master icon
  store_assets/feature-graphic.png   1024x500 Play/P partner graphic
  web/favicon.png
  web/icons/Icon-192.png
  web/icons/Icon-512.png
  web/icons/Icon-maskable-192.png
  web/icons/Icon-maskable-512.png
  android/app/src/main/res/mipmap-*/ic_launcher.png

Run from any directory after installing Pillow:
    python3 store_assets/generate_brand_assets.py
"""
from pathlib import Path
import math

from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
NAVY = (11, 16, 32)
BLUE = (67, 97, 238)
CYAN = (76, 201, 240)
GOLD = (249, 199, 79)
MUTED = (159, 179, 217)
WHITE = (232, 236, 248)

FONT_BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
FONT_REG = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"


def font(path, size):
    try:
        return ImageFont.truetype(path, size)
    except OSError:
        return ImageFont.load_default()


def draw_icon(size=512, maskable=False):
    scale = size / 512.0
    s = lambda v: max(1, round(v * scale))
    img = Image.new("RGBA", (size, size), NAVY + (255,))
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    cx, cy = size / 2, size / 2

    # Soft central glow.
    for r in range(s(210), s(30), -s(10)):
        alpha = max(0, 32 - int((s(210) - r) / max(1, s(10)) * 2))
        gd.ellipse([cx - r, cy - r, cx + r, cy + r], fill=BLUE + (alpha,))
    glow = glow.filter(ImageFilter.GaussianBlur(s(18)))
    img = Image.alpha_composite(img, glow)
    d = ImageDraw.Draw(img)

    content = 0.84 if maskable else 1.0
    R = s(168 * content)

    # Reflector line and standing-wave ripples.
    d.line([cx - s(120), cy + s(112), cx + s(120), cy + s(112)],
           fill=MUTED + (140,), width=s(6))
    for offset, alpha in ((0, 90), (16, 60), (32, 35)):
        for direction in (-1, 1):
            y = cy + direction * offset
            d.line([cx - s(105), y, cx + s(105), y],
                   fill=CYAN + (alpha,), width=s(3))

    # 19 emitters: 13 drums (cyan) then 6 trumpets (gold) over a 90 degree arc.
    for i in range(19):
        theta = math.radians(-45 + i * 5)
        x = cx + R * math.sin(theta)
        y = cy - R * math.cos(theta)
        color = CYAN if i < 13 else GOLD
        rad = s(9)
        d.ellipse([x - rad, y - rad, x + rad, y + rad],
                  fill=color + (255,), outline=NAVY + (255,), width=s(2))

    # Inner ring to suggest the trap chamber.
    d.arc([cx - s(112), cy - s(112), cx + s(112), cy + s(112)],
          start=200, end=340, fill=CYAN + (120,), width=s(4))

    # Trapped object.
    obj = s(26)
    d.ellipse([cx - obj, cy - obj, cx + obj, cy + obj],
              fill=GOLD + (255,), outline=WHITE + (220,), width=s(3))
    d.ellipse([cx - s(8), cy - s(9), cx - s(2), cy - s(4)],
              fill=WHITE + (180,))

    return img.convert("RGB")


def draw_feature():
    w, h = 1024, 500
    img = Image.new("RGB", (w, h), NAVY)
    d = ImageDraw.Draw(img, "RGBA")

    # Background sound waves.
    for k in range(7):
        points = []
        for x in range(0, w, 8):
            y = 250 + 90 * math.sin(x / 118.0 + k * 0.55) * (0.25 + k * 0.04)
            points.append((x, y))
        d.line(points, fill=CYAN + (18 + k * 5,), width=2)

    # Text block.
    d.text((70, 96), "SONIC", font=font(FONT_BOLD, 68), fill=WHITE)
    d.text((70, 168), "LEVITATION", font=font(FONT_BOLD, 68), fill=CYAN)
    d.text((74, 272), "Sound that holds objects.",
           font=font(FONT_REG, 27), fill=WHITE)
    d.text((74, 318), "Feather to mountain · 19-channel phase-locked lab",
           font=font(FONT_REG, 19), fill=MUTED)
    d.text((74, 356), "Sharp Studio", font=font(FONT_BOLD, 20), fill=GOLD)

    # Icon on the right.
    icon = draw_icon(400)
    img.paste(icon, (594, 50))
    d = ImageDraw.Draw(img, "RGBA")
    d.rounded_rectangle([594, 50, 994, 450], radius=32,
                        outline=CYAN + (90,), width=3)
    return img


def save_all():
    master = draw_icon(512)
    (ROOT / "store_assets").mkdir(exist_ok=True)
    master.save(ROOT / "store_assets/app-icon-512.png")

    draw_feature().save(ROOT / "store_assets/feature-graphic.png")

    web = ROOT / "web"
    (web / "icons").mkdir(parents=True, exist_ok=True)
    master.save(web / "icons/Icon-512.png")
    draw_icon(192).save(web / "icons/Icon-192.png")
    draw_icon(512, maskable=True).save(web / "icons/Icon-maskable-512.png")
    draw_icon(192, maskable=True).save(web / "icons/Icon-maskable-192.png")
    draw_icon(64).save(web / "favicon.png")

    for folder, size in (
        ("mipmap-mdpi", 48),
        ("mipmap-hdpi", 72),
        ("mipmap-xhdpi", 96),
        ("mipmap-xxhdpi", 144),
        ("mipmap-xxxhdpi", 192),
    ):
        out = ROOT / "android/app/src/main/res" / folder
        out.mkdir(parents=True, exist_ok=True)
        draw_icon(size).save(out / "ic_launcher.png")

    print("Generated icon, feature graphic, web icons and Android mipmaps.")


if __name__ == "__main__":
    save_all()
