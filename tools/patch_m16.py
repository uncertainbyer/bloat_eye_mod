# -*- coding: utf-8 -*-
"""m1.6 补丁：①幻影矢改用 FireProjectiles（原版弹幕 API）+ 伤害/标记生成后补设；
②骚扰眼切 Bloodshot Eye 60.1.0。逐锚点替换，全成功才写盘。"""
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
p = "mods/bloat_apocalypse/main.lua"
lines = open(p, "rb").read().decode("utf-8").splitlines(keepends=True)

def find_prefix(startswith, frm=0):
    for j in range(frm, len(lines)):
        if lines[j].rstrip("\r\n").startswith(startswith):
            return j
    print(f"FAIL: 未找到 {startswith[:70]}")
    sys.exit(1)

def replace_prefix_line(anchor, new_line):
    i = find_prefix(anchor)
    lines[i : i + 1] = [new_line + "\n"]

def insert_before(anchor, new_lines):
    i = find_prefix(anchor)
    lines[i : i] = [l + "\n" for l in new_lines]

# 1) 骚扰眼 → Bloodshot Eye 60.1.0（用户指定；定点朝玩家吐弹的原版眼球）
replace_prefix_line("    harassmentEyeType       = 76,",
 "    harassmentEyeType       = 60,   -- Bloodshot Eye（定点眼球，玩家进入视线即吐弹）")
replace_prefix_line("    harassmentEyeVariant     = 0,",
 "    harassmentEyeVariant     = 1,")

# 2) CFG 加幻影矢变体键
insert_before("    -- ---- 68.11 小眼骚扰 ----", [
 "    volleyBoltVariant    = 2,      -- 弹体变体（2=大弹，兼顾可见性与 suppress 豁免标记）",
 ""])

# 3) suppressWindowAttack 豁免幻影矢（弹矢 SpawnerEntity=boss，与原版 boss 弹同源）
i = find_prefix("local function suppressWindowAttack(ent)")
lines[i+1:i+1] = [
 "    if ent.Type == EntityType.ENTITY_PROJECTILE and ent.Variant == CFG.volleyBoltVariant then",
 "        return  -- 本 mod 的幻影矢（伤害/标记由 fireVolley 设置）",
 "    end",
]

# 4) spawnBolt+旧 fireVolley 整段替换为 FireProjectiles 版 fireVolley
a = find_prefix("local function spawnBolt(boss, angleOffDeg)")
b = find_prefix("local function startVolley(boss)")
new_fire = [
 "local function fireVolley(boss, spreadDeg)",
 "    local p = nearestPlayer(boss)",
 "    if not p then return end",
 "    local predicted = p.Position + p.Velocity * CFG.volleyLeadFrames",
 "    local origin = boss.Position + HEAD_OFFSET",
 "    local dir = predicted - origin",
 "    if dir:Length() < 1 then dir = Vector(1, 0) end",
 "    dir = dir:Normalized()",
 "    local params = ProjectileParams()",
 "    params.VelocityMulti = 1",
 "    params.FallingAccelModifier = 0",
 "    params.FallingSpeedModifier = 0",
 "    params.GridCollision = false            -- 穿墙（月领主弹幕同款）",
 "    params.Scale = 1.2",
 "    params.Color = Color(1, 0.15, 0.15, 1, 0.25, 0, 0)",
 "    params.Variant = CFG.volleyBoltVariant",
 "    local mode = (ProjectileMode and ProjectileMode.PROJECTILE_MOVE) or 1",
 "    local n = CFG.volleyBoltsPerVolley",
 "    for k = 1, n do",
 "        local off = 0",
 "        if n > 1 then off = ((k - 1) / (n - 1) - 0.5) * 2 * CFG.volleySpreadDeg end",
 "        local a = math.rad((spreadDeg or 0) + off)",
 "        local d = Vector(dir.X * math.cos(a) - dir.Y * math.sin(a),",
 "                         dir.X * math.sin(a) + dir.Y * math.cos(a))",
 "        boss:FireProjectiles(origin, d * CFG.volleySpeed, mode, params)",
 "    end",
 "    -- 生成后立刻补伤害/标记（ProjectileParams 无 Damage 字段）",
 "    for _, ent in ipairs(Isaac.FindInRadius(origin, 80, EntityPartition.PROJECTILE)) do",
 "        local pr = ent:ToProjectile()",
 "        if pr and pr.Variant == CFG.volleyBoltVariant and not pr:GetData().isVolley then",
 "            pr.CollisionDamage = CFG.volleyDamage",
 "            pr:GetData().isVolley = true",
 "        end",
 "    end",
 '    log("volley fired f=%d bolts=%d spread=%+.1f", frame(), n, spreadDeg or 0)',
 "end",
 "",
]
lines[a:b] = [l + "\n" for l in new_fire]

# 5) census 的弹体变体跟随 CFG
replace_prefix_line("            for _, ent in ipairs(Isaac.FindByType(EntityType.ENTITY_PROJECTILE, 0, -1)) do",
 "            for _, ent in ipairs(Isaac.FindByType(EntityType.ENTITY_PROJECTILE, CFG.volleyBoltVariant, -1)) do")

# 6) loaded 串升 m1.6
replace_prefix_line('log("loaded (v0.1.0-m1.5c:',
 'log("loaded (v0.1.0-m1.6: apocalypse[sweep idle=%d lasers=%d arc=%d offset=%d gap=%d charge=%d fire=%d grace=%d dmg=%d beam=%d anim=%s pulse=%s aim=%s detach=%s hp=%d override=%s] gate[spd<=%.1f laser=%s anims=%s states=%s])",')

open(p, "wb").write("".join(lines).encode("utf-8"))
print("m1.6 全部改动落盘")
