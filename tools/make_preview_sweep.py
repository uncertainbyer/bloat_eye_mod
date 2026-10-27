# -*- coding: utf-8 -*-
"""扫掠 mod 工坊预览图：暗红斜扫光束 + 红眼，1024x576。"""
import math
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

W, H = 1024, 576


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def radial_bg():
    img = Image.new("RGB", (W, H))
    px = img.load()
    cx, cy = W * 0.28, H * 0.42
    center, edge = (46, 14, 16), (10, 6, 7)
    for y in range(H):
        for x in range(0, W, 2):
            d = math.hypot(x - cx, y - cy) / max(W, H)
            c = lerp(center, edge, min(1.0, d * 1.5))
            px[x, y] = c
            if x + 1 < W:
                px[x + 1, y] = c
    return img


def eye_layer(ox, oy):
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    ew, eh = 64, 40
    d.ellipse([ox - ew, oy - eh, ox + ew, oy + eh], fill=(214, 202, 192, 255),
              outline=(60, 18, 16, 255), width=3)
    rng = random.Random(11)
    for _ in range(12):
        a = rng.uniform(0, 2 * math.pi)
        d.line([ox + math.cos(a) * ew * 0.95, oy + math.sin(a) * eh * 0.95,
                ox + math.cos(a) * ew * 0.45, oy + math.sin(a) * eh * 0.45],
               fill=(170, 48, 40, 200), width=2)
    d.ellipse([ox - 22, oy - 22, ox + 22, oy + 22], fill=(150, 22, 20, 255))
    d.ellipse([ox - 5, oy - 11, ox + 5, oy + 11], fill=(12, 6, 6, 255))
    return layer


def beam_layer(ox, oy, angle_deg, length, width):
    """粗硫磺火光束：暗红核心 + 亮边 + 泛光，从 (ox,oy) 指向 angle_deg。"""
    a = math.radians(angle_deg)
    dx, dy = math.cos(a), math.sin(a)
    ex, ey = ox + dx * length, oy + dy * length
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.line([ox, oy, ex, ey], fill=(96, 14, 12, 235), width=width + 14)
    d.line([ox, oy, ex, ey], fill=(26, 8, 8, 255), width=width)
    d.ellipse([ex - width * 0.7, ey - width * 0.7, ex + width * 0.7, ey + width * 0.7],
              fill=(130, 26, 22, 230))
    return layer.filter(ImageFilter.GaussianBlur(1.5))


def glow_layer(ox, oy, angle_deg, length, width):
    a = math.radians(angle_deg)
    ex, ey = ox + math.cos(a) * length, oy + math.sin(a) * length
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.line([ox, oy, ex, ey], fill=(190, 40, 34, 200), width=width + 20)
    return layer.filter(ImageFilter.GaussianBlur(24))


def main():
    import random
    img = radial_bg().convert("RGBA")
    ox, oy = W * 0.28, H * 0.42
    angle, length, width = 18, 640, 34
    img = Image.alpha_composite(img, glow_layer(ox, oy, angle, length, width))
    img = Image.alpha_composite(img, beam_layer(ox, oy, angle, length, width))
    img = Image.alpha_composite(img, eye_layer(ox, oy))

    draw = ImageDraw.Draw(img)
    try:
        f_en = ImageFont.truetype(r"C:\Windows\Fonts\arialbd.ttf", 46)
        f_zh = ImageFont.truetype(r"C:\Windows\Fonts\msyh.ttc", 28)
    except OSError:
        f_en = f_zh = ImageFont.load_default()
    draw.text((W / 2, 476), "BLOAT BRIMSTONE SWEEP", font=f_en,
              fill=(226, 214, 208, 255), anchor="mm")
    draw.text((W / 2, 524), "充血怪扫掠硫磺火", font=f_zh,
              fill=(190, 130, 120, 255), anchor="mm")

    out = sys.argv[1] if len(sys.argv) > 1 else "preview.png"
    img.convert("RGB").save(out, "PNG")
    print("saved", out)


if __name__ == "__main__":
    main()
