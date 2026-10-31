# -*- coding: utf-8 -*-
"""m1.5c 补丁：①census 普查（环爆圈/骚扰眼存活，每 15 帧）；②骚扰眼切原版飞行眼 76。"""
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
p = "mods/bloat_apocalypse/main.lua"
lines = open(p, "rb").read().decode("utf-8").splitlines(keepends=True)

def find_prefix(startswith, frm=0):
    for j in range(frm, len(lines)):
        if lines[j].rstrip("\r\n").startswith(startswith):
            return j
    print(f"FAIL: 未找到 {startswith[:60]}")
    sys.exit(1)

def replace_line(anchor, new_lines):
    if isinstance(new_lines, str):
        new_lines = [new_lines]
    i = find_prefix(anchor)
    lines[i : i + 1] = [l + "\n" for l in new_lines]

# 1) 骚扰眼切原版飞行眼（68.11 直出秒死实锤两次；76=原版飞行眼 AI 现成）
replace_line("    harassmentEyeType       = 68,", "    harassmentEyeType       = 76,   -- 原版飞行眼（68.11 直出秒死已实锤两次；换回 Bloat 眼改 68——需先解自毁问题）")
replace_line("    harassmentEyeVariant     = 11,", "    harassmentEyeVariant     = 0,")

# 2) census：POST_UPDATE 内每 15 帧统计存活环爆圈/骚扰眼
i = find_prefix("        -- 渲染前最后一道清扫")
census = [
 "        -- m1.5c 普查：环爆圈（isVolley）与骚扰眼（harassment 类型）存活普查（每 15 帧，仅有存活时记录）",
 "        if frame() % 15 == 0 then",
 "            local nb, ne = 0, 0",
 "            for _, ent in ipairs(Isaac.FindByType(EntityType.ENTITY_PROJECTILE, 0, -1)) do",
 "                local pr = ent:ToProjectile()",
 "                if pr and pr:GetData().isVolley then",
 "                    nb = nb + 1",
 "                end",
 "            end",
 "            for _, ent2 in ipairs(Isaac.FindByType(CFG.harassmentEyeType, CFG.harassmentEyeVariant, -1)) do",
 "                ne = ne + 1",
 "            end",
 "            if nb > 0 or ne > 0 then",
 '                log("census f=%d volleyBolts=%d harassEyes=%d", frame(), nb, ne)',
 "            end",
 "        end",
]
lines[i:i] = [l + "\n" for l in census]

# 3) loaded 串升 m1.5c
i = find_prefix('log("loaded (v0.1.0-m1.5b:')
lines[i] = lines[i].replace("v0.1.0-m1.5b:", "v0.1.0-m1.5c:")

open(p, "wb").write("".join(lines).encode("utf-8"))
print("m1.5c 全部改动落盘")
