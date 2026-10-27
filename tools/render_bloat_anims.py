# -*- coding: utf-8 -*-
"""把 Bloat 的 anm2 动画逐帧渲染成拼图，用于肉眼确认哪段动画是"张嘴向下喷硫磺火"。

anm2 关键帧语义（实测该文件）：
  - LayerAnimation 下每个 <Frame> 是一个关键帧，Delay = 持续帧数（不是每帧一条）
  - XPivot/YPivot 是"源图像素"单位；XScale/YScale 是百分比（100 = 1.0）
  - XCrop/YCrop 才是源图矩形左上角
用法:
  python tools/render_bloat_anims.py            # 全部动画
  python tools/render_bloat_anims.py Attack01   # 只渲染指定动画
输出: artifacts/anim_<Name>.png
"""
import os
import sys
import xml.etree.ElementTree as ET

from PIL import Image, ImageDraw

ANM2 = r"D:\dsh-workspace\tmp\dump_abp\afterbirthp\xml\AnimatedActor_05da848e_7b30ba65.xml"
PNG = r"D:\dsh-workspace\tmp\extracted\resources\gfx\bosses\classic\boss_060_bloat.png"
OUTDIR = r"D:\dsh-workspace\bloat_eye_mod\artifacts"

CELL = 300
ORIGIN_X = CELL // 2
ORIGIN_Y = CELL // 2 + 30   # 原点（脚底）偏下，给向上生长的身体留空间
COLS = 6
ZOOM = 3.0                  # 渲染放大，方便肉眼看嘴


def fnum(f, key, default=0.0):
    v = f.get(key)
    return float(v) if v not in (None, "") else default


def load():
    root = ET.parse(ANM2).getroot()
    sheet = Image.open(PNG).convert("RGBA")
    layers = [(int(l.get("Id")), l.get("Name")) for l in root.iter("Layer")]
    layers.sort()
    anims = {}
    for a in root.iter("Animation"):
        per_layer = {}
        for la in a.iter("LayerAnimation"):
            lid = int(la.get("LayerId"))
            vis = la.get("Visible", "true") == "true"
            seq = []
            for f in la.iter("Frame"):
                delay = max(1, int(fnum(f, "Delay", 1)))
                seq.extend([{
                    "x": int(fnum(f, "XCrop")), "y": int(fnum(f, "YCrop")),
                    "w": int(fnum(f, "Width")), "h": int(fnum(f, "Height")),
                    "px": fnum(f, "XPivot"), "py": fnum(f, "YPivot"),
                    "ox": fnum(f, "XPosition"), "oy": fnum(f, "YPosition"),
                    "sx": fnum(f, "XScale", 100) / 100.0,
                    "sy": fnum(f, "YScale", 100) / 100.0,
                }] * delay)
            per_layer[lid] = (vis, seq)
        anims[a.get("Name")] = (int(a.get("FrameNum", 0)), per_layer)
    return sheet, layers, anims


def render_frame(sheet, layers, anim, idx):
    canvas = Image.new("RGBA", (CELL, CELL), (26, 26, 30, 255))
    _, per_layer = anim
    for lid, _name in layers:
        if lid not in per_layer:
            continue
        vis, seq = per_layer[lid]
        if not vis or not seq:
            continue
        f = seq[min(idx, len(seq) - 1)]
        if f["w"] <= 0 or f["h"] <= 0:
            continue
        sub = sheet.crop((f["x"], f["y"], f["x"] + f["w"], f["y"] + f["h"]))
        w = max(1, int(round(f["w"] * f["sx"] * ZOOM)))
        h = max(1, int(round(f["h"] * f["sy"] * ZOOM)))
        sub = sub.resize((w, h), Image.NEAREST)
        dx = int(round(ORIGIN_X + f["ox"] * ZOOM - f["px"] * f["sx"] * ZOOM))
        dy = int(round(ORIGIN_Y + f["oy"] * ZOOM - f["py"] * f["sy"] * ZOOM))
        canvas.alpha_composite(sub, (dx, dy)) if (dx >= 0 and dy >= 0) else canvas.paste(sub, (dx, dy), sub)
    return canvas


def build(sheet, layers, name, anim):
    num = anim[0]
    rows = (num + COLS - 1) // COLS
    out = Image.new("RGBA", (COLS * CELL, rows * (CELL + 18)), (14, 14, 16, 255))
    d = ImageDraw.Draw(out)
    for i in range(num):
        img = render_frame(sheet, layers, anim, i)
        cx = (i % COLS) * CELL
        cy = (i // COLS) * (CELL + 18)
        out.alpha_composite(img, (cx, cy))
        d.text((cx + 5, cy + CELL + 3), "%d" % i, fill=(255, 220, 90, 255))
    path = os.path.join(OUTDIR, "anim_%s.png" % name)
    out.save(path)
    print("saved", path, "frames=%d" % num)


def main():
    sheet, layers, anims = load()
    want = sys.argv[1:] or list(anims.keys())
    os.makedirs(OUTDIR, exist_ok=True)
    for name in want:
        if name in anims:
            build(sheet, layers, name, anims[name])
        else:
            print("no such anim:", name)


if __name__ == "__main__":
    main()
