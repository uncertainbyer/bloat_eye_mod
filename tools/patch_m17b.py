# -*- coding: utf-8 -*-
"""m1.7 补丁：①小眼无敌+远离 boss 生成；②TAKE_DMG 双拦截；③幻影矢 variant 0 + Scale 1.5。
自校验：写盘前检查脚本自身行长（防传输截断），写盘后检查产物行长。"""
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

# 自校验 1：本脚本文件的最长行（字节）——阈值 240（main.lua 存量最长 226B；
# 旧值 90B 连脚本自己的中文 docstring 都拦，属定错，从未跑通过）
self_lines = open(__file__, "rb").read().decode("utf-8").splitlines()
maxlen = max(len(l.encode("utf-8")) for l in self_lines)
print(f"self max line bytes = {maxlen}")
if maxlen > 240:
    print("FAIL: 脚本自身存在被截断/超长行，中止")
    sys.exit(1)

p = "mods/bloat_apocalypse/main.lua"
lines = open(p, "rb").read().decode("utf-8").splitlines(keepends=True)

def find_prefix(startswith, frm=0):
    for j in range(frm, len(lines)):
        if lines[j].rstrip("\r\n").startswith(startswith):
            return j
    print(f"FAIL: 未找到 {startswith[:70]}")
    sys.exit(1)

def replace_line(anchor, new_lines):
    if isinstance(new_lines, str):
        new_lines = [new_lines]
    i = find_prefix(anchor)
    lines[i : i + 1] = [l + "\n" for l in new_lines]

# 1) CFG：弹体回 variant 0；骚扰眼变体 0
replace_line("    volleyBoltVariant    = 2,",
 "    volleyBoltVariant    = 0,      -- m1.7：2 疑有内建行为致秒死，回 0 标准")
replace_line("    harassmentEyeVariant     = 1,", "    harassmentEyeVariant     = 0,")

# 2) 骚扰眼生成：远离 boss + 无敌
replace_line("        local off = Vector((k == 1) and -42 or 42, -30)",
 "        local off = Vector((k == 1) and -120 or 120, -40)")
i = find_prefix("        ed.apoHarassBorn = frame()")
lines[i:i] = [
 "        eye:AddEntityFlags(EntityFlag.FLAG_INVULNERABLE)  -- 免疫 boss 硫磺火/玩家 tear\n",
]

# 3) TAKE_DMG 重写：双拦截（①玩家+预警线 ②boss+骚扰眼弹幕）
a = find_prefix("            if not okType or etype ~= EntityType.ENTITY_PLAYER then return nil end")
b = find_prefix("            return false   -- 取消这次伤害")
block = [
 "            if not okType then return nil end",
 "            -- ① 玩家 + 预警线 → 拦",
 "            if etype == EntityType.ENTITY_PLAYER and isAimLaserSource(source) then",
 "                local d = entity:GetData()",
 "                local t = frame()",
 "                if not d.aimBlockLogAt or t - d.aimBlockLogAt >= 30 then",
 "                    d.aimBlockLogAt = t",
 '                    log("blocked aim-laser damage f=%d amount=%.1f", t, amount or -1)',
 "                end",
 "                return false",
 "            end",
 "            -- ② boss + 骚扰眼弹幕 → 拦（阵营隔离）",
 "            if etype == BOSS_TYPE then",
 "                local okH, harassHit = pcall(function()",
 "                    local s = source",
 "                    for hop = 1, 2 do",
 "                        if not s then return false end",
 "                        local sd = s:GetData()",
 "                        if sd and sd.apoHarassBorn then return true end",
 "                        s = s.SpawnerEntity or s.Parent",
 "                    end",
 "                    return false",
 "                end)",
 "                if okH and harassHit then",
 "                    local d2 = entity:GetData()",
 "                    local t = frame()",
 "                    if not d2.harassBlockLogAt or t - d2.harassBlockLogAt >= 30 then",
 "                        d2.harassBlockLogAt = t",
 '                        log("blocked harass-eye dmg to boss f=%d amount=%.1f", t, amount or -1)',
 "                    end",
 "                    return false",
 "                end",
 "            end",
 "            return nil",
]
for k in range(b - a):
    if lines[a + k].rstrip("\r\n") != [
        "            if not okType or etype ~= EntityType.ENTITY_PLAYER then return nil end",
        "            if not isAimLaserSource(source) then return nil end",
        "            local d = entity:GetData()",
        "            local t = frame()",
        "            if not d.aimBlockLogAt or t - d.aimBlockLogAt >= 30 then",
        "                d.aimBlockLogAt = t",
        '                log("blocked aim-laser damage f=%d amount=%.1f flags=%s", t, amount or -1, tostring(flags))',
        "            end",
        "            return false   -- 取消这次伤害",
    ][k]:
        print(f"FAIL: 旧序列第 {k} 行不匹配")
        sys.exit(1)
lines[a:b] = [l + "\n" for l in block]

# 4) 幻影矢：Scale 1.5 + 注释更新
replace_line("    params.Scale = 1.2", "    params.Scale = 1.5")

# 5) loaded 串升 m1.7
i = find_prefix('log("loaded (v0.1.0-m1.6:')
lines[i] = lines[i].replace("v0.1.0-m1.6:", "v0.1.0-m1.7:")

out = "".join(lines)
# 自校验 2：产物行长（阈值同上；存量最长 226B，新引入行最长 ~118B，超 240 才算异常）
maxout = max(len(l.encode("utf-8")) for l in out.splitlines())
print(f"output max line bytes = {maxout}")
if maxout > 240:
    print("FAIL: 产物存在超长行，中止")
    sys.exit(1)
open(p, "wb").write(out.encode("utf-8"))
print("m1.7 全部改动落盘")
