# -*- coding: utf-8 -*-
"""m1.5b 补丁：①幻影矢出生点外移（避开 boss 本体碰撞）+ 生命周期追踪日志；
②小眼 HP 下限 + 存活时长追踪日志。逐锚点替换，全成功才写盘。"""
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
p = "mods/bloat_apocalypse/main.lua"
lines = open(p, "rb").read().decode("utf-8").splitlines(keepends=True)

def find_one(anchor):
    hits = [i for i, l in enumerate(lines) if l.rstrip("\r\n") == anchor]
    if len(hits) != 1:
        print(f"FAIL: 锚点命中 {len(hits)} 次: {anchor[:60]}")
        sys.exit(1)
    return hits[0]

def find_prefix(startswith):
    hits = [i for i, l in enumerate(lines) if l.rstrip("\r\n").startswith(startswith)]
    if len(hits) != 1:
        print(f"FAIL: 前缀锚点命中 {len(hits)} 次: {startswith[:60]}")
        sys.exit(1)
    return hits[0]

def insert_before(anchor, new_lines):
    i = find_one(anchor)
    lines[i:i] = [l + "\n" for l in new_lines]

def replace_line(anchor, new_lines):
    if isinstance(new_lines, str):
        new_lines = [new_lines]
    i = find_one(anchor)
    lines[i : i + 1] = [l + "\n" for l in new_lines]

# 1) CFG 诊断键
insert_before("    -- State 黑名单（数值全部来自 2026-10-27 实测日志）：", [
 "    -- ---- m1.5b：生成诊断与保护 ----",
 "    volleySpawnOffset    = 45,    -- 幻影矢出生点离 boss 中心的距离（避开 boss 本体碰撞圈）",
 "    harassmentEyeHpFloor = 40,    -- 小眼 HP 下限（低于则补到该值，防 0 血秒死）",
 ""])

# 2a) 出生点行替换（两行 → 两行，第二行带外移偏移）
i = find_one("        boss.Position + HEAD_OFFSET, dir * CFG.volleySpeed, nil):ToProjectile()")
lines[i:i+1] = ["        boss.Position + HEAD_OFFSET + dir * CFG.volleySpawnOffset,\n",
                "        dir * CFG.volleySpeed, nil):ToProjectile()\n"]

# 3) 骚扰眼 HP 下限 + 出生日志带 HP
i = find_prefix("        ed.apoHarassBorn = frame()")
lines[i+1:i+1] = [l + "\n" for l in [
 "        if eye.HitPoints < CFG.harassmentEyeHpFloor then",
 "            eye.MaxHitPoints = CFG.harassmentEyeHpFloor",
 "            eye.HitPoints = CFG.harassmentEyeHpFloor",
 "        end",
]]
i = find_prefix('        log("harass eye spawn f=%d idx=%d type=%s"')
lines[i] = lines[i].replace("type=%s\"", "type=%s hp=%.0f\"").replace(
    "frame(), k, entDesc(eye))", "frame(), k, entDesc(eye), eye.HitPoints)")

# 4) 幻影矢生命周期追踪（POST_PROJECTILE_UPDATE）
i = find_prefix("if ModCallbacks.MC_POST_PROJECTILE_INIT then")
lines[i:i] = [l + "\n" for l in [
 "if ModCallbacks.MC_POST_PROJECTILE_UPDATE then",
 "    mod:AddCallback(ModCallbacks.MC_POST_PROJECTILE_UPDATE, function(_, proj)",
 "        local d = proj:GetData()",
 "        if not d.isVolley then return end",
 "        d.age = (d.age or 0) + 1",
 "        if d.age % 10 == 0 then",
 '            log("volley bolt life f=%d age=%d pos=(%.0f,%.0f) vel=(%.1f,%.1f)",',
 "                frame(), d.age, proj.Position.X, proj.Position.Y, proj.Velocity.X, proj.Velocity.Y)",
 "        end",
 "    end)",
 '    log("bolt lifetime tracking via POST_PROJECTILE_UPDATE")',
 "else",
 '    log("WARN: MC_POST_PROJECTILE_UPDATE missing -> no bolt lifetime tracking")',
 "end",
 ""]]

# 5) 小眼存活时长追踪（NPC_UPDATE 回收分支里加节流日志）
old_seq = [
 "    local hd = npc:GetData()",
 "    if hd.apoHarassBorn and frame() - hd.apoHarassBorn > CFG.harassmentEyeLifeFrames then",
 "        npc:Remove()",
 "        return",
 "    end",
]
new_seq = [
 "    local hd = npc:GetData()",
 "    if hd.apoHarassBorn then",
 "        local age = frame() - hd.apoHarassBorn",
 "        if age > CFG.harassmentEyeLifeFrames then",
 "            npc:Remove()",
 "            return",
 "        end",
 "        if age == 30 or age == 150 or age == 330 then",
 '            log("harass eye alive age=%d pos=(%.0f,%.0f) hp=%.0f",',
 "                age, npc.Position.X, npc.Position.Y, npc.HitPoints)",
 "        end",
 "    end",
]
i = find_one(old_seq[0])
for k in range(len(old_seq)):
    if lines[i+k].rstrip("\r\n") != old_seq[k]:
        print(f"FAIL: 序列第 {k} 行不匹配: {old_seq[k][:50]}")
        sys.exit(1)
lines[i:i+len(old_seq)] = [l + "\n" for l in new_seq]

# 6) loaded 串升 m1.5b
i = find_prefix('log("loaded (v0.1.0-m1.5a:')
lines[i] = lines[i].replace("v0.1.0-m1.5a:", "v0.1.0-m1.5b:")

open(p, "wb").write("".join(lines).encode("utf-8"))
print("m1.5b 全部改动落盘")
