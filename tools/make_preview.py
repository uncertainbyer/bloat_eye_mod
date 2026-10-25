# -*- coding: utf-8 -*-
"""生成创意工坊预览图 preview.png：黑环 + 红眼主题，1024x576。"""
import math
import random
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

W, H = 1024, 576
CX, CY = 512, 250
R_OUT, R_IN = 205, 148  # 环外/内半径


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def radial_bg():
    img = Image.new("RGB", (W, H))
    px = img.load()
    center, edge = (46, 14, 16), (10, 6, 7)
    for y in range(H):
        for x in range(0, W, 2):
            d = math.hypot(x - CX, y - CY) / max(W, H)
            c = lerp(center, edge, min(1.0, d * 1.6))
            px[x, y] = c
            if x + 1 < W:
                px[x + 1, y] = c
    return img


def ring_layer():
    """黑环本体：暗红外沿 + 纯黑环体 + 内沿暗红，叠几道漩涡弧。"""
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for r, color, width in (
        (R_OUT + 6, (150, 30, 26, 255), 4),
        (R_OUT, (20, 6, 6, 255), 10),
        ((R_OUT + R_IN) // 2, (5, 3, 4, 255), R_OUT - R_IN - 14),
        (R_IN, (130, 24, 22, 255), 5),
    ):
        d.ellipse([CX - r, CY - r, CX + r, CY + r], outline=color, width=width)
    # 漩涡弧：三条渐隐弧线模拟 brimstone 旋纹
    for k, (a0, a1) in enumerate(((0, 110), (130, 240), (255, 350))):
        arc_r = (R_OUT + R_IN) // 2
        d.arc([CX - arc_r, CY - arc_r, CX + arc_r, CY + arc_r], a0, a1,
              fill=(120, 26, 24, 180), width=6)
    return layer.filter(ImageFilter.GaussianBlur(1.2))


def glow_layer():
    """环的红色泛光。"""
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    r = (R_OUT + R_IN) // 2
    d.ellipse([CX - r, CY - r, CX + r, CY + r],
              outline=(190, 40, 34, 220), width=(R_OUT - R_IN) + 16)
    return layer.filter(ImageFilter.GaussianBlur(26))


def eye_layer():
    """中央红眼：眼白 + 血丝 + 红虹膜 + 竖瞳。"""
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    ex, ey, ew, eh = CX, CY, 92, 58
    d.ellipse([ex - ew, ey - eh, ex + ew, ey + eh], fill=(214, 202, 192, 255),
              outline=(60, 18, 16, 255), width=3)
    rng = random.Random(7)
    for _ in range(14):  # 血丝
        a = rng.uniform(0, 2 * math.pi)
        x1 = ex + math.cos(a) * ew * 0.95
        y1 = ey + math.sin(a) * eh * 0.95
        x2 = ex + math.cos(a) * ew * 0.45
        y2 = ey + math.sin(a) * eh * 0.45
        d.line([x1, y1, x2, y2], fill=(170, 48, 40, 200), width=2)
    iris_r = 30
    d.ellipse([ex - iris_r, ey - iris_r, ex + iris_r, ey + iris_r],
              fill=(150, 22, 20, 255), outline=(70, 10, 10, 255), width=2)
    d.ellipse([ex - 7, ey - 15, ex + 7, ey + 15], fill=(12, 6, 6, 255))  # 竖瞳
    d.ellipse([ex - 20, ey - 24, ex - 10, ey - 16], fill=(236, 226, 216, 160))  # 高光
    return layer


def main():
    img = radial_bg().convert("RGBA")
    img = Image.alpha_composite(img, glow_layer())
    img = Image.alpha_composite(img, ring_layer())
    img = Image.alpha_composite(img, eye_layer())

    draw = ImageDraw.Draw(img)
    try:
        f_en = ImageFont.truetype(r"C:\Windows\Fonts\arialbd.ttf", 46)
        f_zh = ImageFont.truetype(r"C:\Windows\Fonts\msyh.ttc", 28)
    except OSError:
        f_en = f_zh = ImageFont.load_default()
    en = "BLOAT EYE MAW RING"
    zh = "充血怪的眼睛 · 虚空之喉黑环"
    draw.text((W / 2, 476), en, font=f_en, fill=(226, 214, 208, 255), anchor="mm")
    draw.text((W / 2, 524), zh, font=f_zh, fill=(176, 120, 112, 255), anchor="mm")

    out = sys.argv[1] if len(sys.argv) > 1 else "preview.png"
    img.convert("RGB").save(out, "PNG")
    print("saved", out)


if __name__ == "__main__":
    main()
