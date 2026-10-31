# -*- coding: utf-8 -*-
"""m1.5 补丁：幻影矢轮射 + 68.11 小眼骚扰 + 血量 66%/33% 分档。逐锚点替换，全成功才写盘。"""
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

def insert_before(anchor, new_lines):
    i = find_one(anchor)
    lines[i:i] = [l + "\n" for l in new_lines]

def replace_line(anchor, new_lines):
    if isinstance(new_lines, str):
        new_lines = [new_lines]  # 防呆：字符串会被逐字符展开
    i = find_one(anchor)
    lines[i : i + 1] = [l + "\n" for l in new_lines]

def replace_seq(seq, new):
    idx = find_one(seq[0])
    for k in range(len(seq)):
        if lines[idx + k].rstrip("\r\n") != seq[k]:
            print(f"FAIL: 序列第 {k} 行不匹配: {seq[k][:50]}")
            sys.exit(1)
    lines[idx : idx + len(seq)] = [l + "\n" for l in new]

# E1: CFG 三组新键
insert_before("    -- State 黑名单（数值全部来自 2026-10-27 实测日志）：", [
 "    -- ---- 幻影矢轮射（v0.1.0-m1.5 第三攻击：穿墙弹幕 + 0.33 秒预判）----",
 "    volleyEnabled        = true,   -- false = 轮换里跳过",
 "    volleyWindowFrames   = 30,     -- 站桩窗口（30帧=1秒）",
 "    volleyFireAt         = 10,     -- 窗口第几帧放第一轮（第二轮在 +volleySpacingFrames 后）",
 "    volleySpacingFrames  = 12,     -- 两轮间隔（帧）",
 "    volleyBoltsPerVolley = 2,      -- 每轮弹数（月领主同款 2 发）",
 "    volleySpreadDeg      = 8,      -- 双弹夹角",
 "    volleySpeed          = 9,      -- 弹速（px/帧；玩家 ≈6，弹更快但预判可躲）",
 "    volleyLeadFrames     = 10,     -- 预判提前量（10帧≈0.33秒，月领主同款）",
 "    volleyDamage         = 2,      -- 碰撞伤害（2 = 一整颗红心）",
 "    -- ---- 68.11 小眼骚扰 ----",
 "    harassmentEnabled        = true,",
 "    harassmentIntervalFrames = 600,  -- 每 20 秒骚扰一波",
 "    harassmentCount          = 2,    -- 每波 2 只",
 "    harassmentEyeLifeFrames  = 450,  -- 小眼存活 15 秒后回收",
 "    harassmentEyeVariant     = 11,   -- 68.11；若直出秒死改 0 并把 Type 改 76（原版飞行眼）",
 "    -- ---- 血量分档（66%/33%）：换色 + 换档立刻安排一轮环爆 ----",
 "    tierTintDark = { 1.0, 0.20, 0.20, 0.40, 0, 0 },             -- 66%：暗红",
 "    tierTintHot  = { 1.5, 1.15, 1.15, 1.00, 0.45, 0.20, 0.15 }, -- 33%：白热",
 ""])

# E2: NPC_UPDATE 头部（小眼回收 + 分档 + 骚扰计时）
replace_seq([
 "mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, function(_, npc)",
 "    if npc.Type ~= BOSS_TYPE or npc.Variant ~= BODY_VARIANT then return end",
 "    local d = npc:GetData()",
 "",
 "    if d.sweepState then",
], [
 "mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, function(_, npc)",
 "    -- 小眼骚扰的限时回收（只看 apoHarassBorn 标记，不区分变体）",
 "    local hd = npc:GetData()",
 "    if hd.apoHarassBorn and frame() - hd.apoHarassBorn > CFG.harassmentEyeLifeFrames then",
 "        npc:Remove()",
 "        return",
 "    end",
 "    if npc.Type ~= BOSS_TYPE or npc.Variant ~= BODY_VARIANT then return end",
 "    local d = npc:GetData()",
 "",
 "    -- 血量分档：66%/33% 换档 → 换色（POST_UPDATE 直写 / POST_RENDER overlay）+ 立刻安排一轮环爆",
 "    local frac = npc.HitPoints / npc.MaxHitPoints",
 "    local tier = (frac <= 0.33) and 2 or ((frac <= 0.66) and 1 or 0)",
 "    if tier > (d.hpTier or 0) then",
 '        log("tier up f=%d tier=%d (hp %.0f/%.0f)", frame(), tier, npc.HitPoints, npc.MaxHitPoints)',
 "        d.hpTier = tier",
 '        d.nextAttack = "burst"',
 "        if d.sweepState == nil then d.idleT = math.min(d.idleT or 1, 1) end",
 "    end",
 "",
 "    -- 小眼骚扰：独立计时（骚扰眼 SpawnerEntity=nil，不会被窗口压制误杀）",
 "    if CFG.harassmentEnabled then",
 "        if not d.harassT then d.harassT = CFG.harassmentIntervalFrames end",
 "        d.harassT = d.harassT - 1",
 "        if d.harassT <= 0 and nearestPlayer(npc) then",
 "            d.harassT = CFG.harassmentIntervalFrames",
 "            spawnHarassEyes(npc)",
 "        end",
 "    end",
 "",
 "    if d.sweepState then",
])

# E3: volley 状态分支（插在 fire-end 分支之前）
insert_before("        elseif d.sweepT <= 0 then", [
 "        elseif d.sweepState == \"volley\" then",
 "            d.sweepT = d.sweepT - 1",
 "            local elapsed = (d.volleyTotal or 0) - d.sweepT",
 "            if d.volleyFires == nil then d.volleyFires = 0 end",
 "            if d.volleyFires < 1 and elapsed >= CFG.volleyFireAt then",
 "                d.volleyFires = 1",
 "                fireVolley(npc, 0)",
 "            elseif d.volleyFires < 2 and elapsed >= CFG.volleyFireAt + CFG.volleySpacingFrames then",
 "                d.volleyFires = 2",
 "                fireVolley(npc, CFG.volleySpreadDeg)",
 "            end",
 "            if d.sweepT <= 0 then",
 '                log("window end f=%d anim=%s state=%s", frame(),',
 "                    tostring(npc:GetSprite():GetAnimation()), tostring(npc.State))",
 "                d.sweepState = nil",
 "                resetBossColor(npc)",
 "            end",
])

# E4: dispatch 三路轮换
replace_seq([
 "                if (d.nextAttack or \"sweep\") == \"burst\" and CFG.burstEnabled then",
 "                    startBurst(npc)",
 '                    d.nextAttack = "sweep"',
 "                else",
 "                    startCharge(npc)",
 '                    d.nextAttack = CFG.burstEnabled and "burst" or "sweep"',
 "                end",
], [
 '                local want = d.nextAttack or "sweep"',
 '                if want == "burst" and CFG.burstEnabled then',
 "                    startBurst(npc)",
 '                    d.nextAttack = CFG.volleyEnabled and "volley" or "sweep"',
 '                elseif want == "volley" and CFG.volleyEnabled then',
 "                    startVolley(npc)",
 '                    d.nextAttack = "sweep"',
 "                else",
 "                    startCharge(npc)",
 '                    d.nextAttack = CFG.burstEnabled and "burst" or (CFG.volleyEnabled and "volley" or "sweep")',
 "                end",
])

# E5: 骚扰眼 + 幻影矢 + startVolley 函数（插在 sweepEnforce 之前）
insert_before("local function sweepEnforce(npc)", [
 "-- ============ 小眼骚扰 / 幻影矢轮射（v0.1.0-m1.5） ============",
 "",
 "local function spawnHarassEyes(boss)",
 "    for k = 1, CFG.harassmentCount do",
 "        local off = Vector((k == 1) and -42 or 42, -30)",
 "        local eye = Isaac.Spawn(CFG.harassmentEyeType, CFG.harassmentEyeVariant, 0,",
 "            boss.Position + off, Vector.Zero, nil)",
 "        local ed = eye:GetData()",
 "        ed.apoHarassBorn = frame()",
 '        log("harass eye spawn f=%d idx=%d type=%s", frame(), k, entDesc(eye))',
 "    end",
 "end",
 "",
 "local function spawnBolt(boss, angleOffDeg)",
 "    local p = nearestPlayer(boss)",
 "    if not p then return end",
 "    local predicted = p.Position + p.Velocity * CFG.volleyLeadFrames",
 "    local dir = predicted - boss.Position",
 "    if dir:Length() < 1 then dir = Vector(1, 0) end",
 "    dir = dir:Normalized()",
 "    local a = math.rad(angleOffDeg or 0)",
 "    local ca, sa = math.cos(a), math.sin(a)",
 "    dir = Vector(dir.X * ca - dir.Y * sa, dir.X * sa + dir.Y * ca)",
 "    local bolt = Isaac.Spawn(EntityType.ENTITY_PROJECTILE, 0, 0,",
 "        boss.Position + HEAD_OFFSET, dir * CFG.volleySpeed, nil):ToProjectile()",
 "    if not bolt then",
 '        log("WARN: volley bolt spawn failed f=%d", frame())',
 "        return",
 "    end",
 "    bolt.CollisionDamage = CFG.volleyDamage",
 "    bolt.FallingSpeed = 0",
 "    bolt.FallingAccel = 0",
 "    bolt.Height = 0",
 "    bolt:SetColor(Color(0.45, 0.05, 0.05, 1, 0.1, 0, 0), -1, 3, false, false)",
 '    log("volley bolt f=%d spread=%+.1f speed=%d", frame(), angleOffDeg or 0, CFG.volleySpeed)',
 "end",
 "",
 "local function fireVolley(boss, spreadDeg)",
 "    local n = CFG.volleyBoltsPerVolley",
 "    for k = 1, n do",
 "        local off = 0",
 "        if n > 1 then off = ((k - 1) / (n - 1) - 0.5) * 2 * CFG.volleySpreadDeg end",
 "        spawnBolt(boss, (spreadDeg or 0) + off)",
 "    end",
 "end",
 "",
 "local function startVolley(boss)",
 "    local d = boss:GetData()",
 '    d.sweepState = "volley"',
 "    d.volleyTotal = CFG.volleyWindowFrames",
 "    d.sweepT = CFG.volleyWindowFrames",
 "    d.volleyFires = 0",
 "    d.frozenPos = Vector(boss.Position.X, boss.Position.Y)",
 '    log("volley start f=%d boltsPer=%d speed=%d lead=%d", frame(),',
 "        CFG.volleyBoltsPerVolley, CFG.volleySpeed, CFG.volleyLeadFrames)",
 "end",
 "",
])

# E6: applyTierTint（直写变体的分档染色）
insert_before("local function suppressWindowAttack(ent)", [
 "-- 分档染色：普通 68.1.0 直写 spr.Color（AI 不染色，直写有效）；",
 "-- overlay 变体（68.1.1）由 renderChargeOverlay 的 tier 分支在 POST_RENDER 处理。",
 "local function applyTierTint(boss)",
 "    local d = boss:GetData()",
 "    if not d.hpTier or d.hpTier < 1 then return end",
 '    if d.sweepState == "charge" or d.sweepState == "burstCharge" then return end -- 蓄力脉冲优先',
 "    if d.useOverlay then return end",
 "    local c = (d.hpTier == 2) and CFG.tierTintHot or CFG.tierTintDark",
 "    boss:GetSprite().Color = Color(c[1], c[2], c[3], 1, c[4], c[5], c[6])",
 "end",
 "",
])

# E7: MC_POST_UPDATE 循环加 applyTierTint
replace_line("                sweepEnforce(boss)", [
 "                sweepEnforce(boss)",
 "                applyTierTint(boss)",
])

# E8: renderChargeOverlay 加 tier 分支（charge 优先，tier 次之）
replace_line('            if d.sweepState == "charge" and d.useOverlay then', [
 "            if d.hpTier and d.hpTier >= 1 and d.useOverlay and d.sweepState ~= \"charge\" then",
 "                -- 血量分档染色（overlay 变体）：66% 暗红 / 33% 白热，蓄力期让位给脉冲",
 "                local spr = boss:GetSprite()",
 "                local c = (d.hpTier == 2) and CFG.tierTintHot or CFG.tierTintDark",
 "                local wp = boss.Position",
 "                local okOff, po = pcall(function() return boss.PositionOffset end)",
 "                if okOff and po then wp = wp + po end",
 "                local pos = Isaac.WorldToScreen(wp) + CFG.overlayScreenOffset",
 "                local saved = spr.Color",
 "                spr.Color = Color(c[1], c[2], c[3], 1, c[4], c[5], c[6])",
 "                local ok = pcall(function() spr:RenderLayer(0, pos) end)",
 "                spr.Color = saved",
 "                if not ok then",
 "                    overlayBroken = true",
 '                    log("ERROR: tier overlay RenderLayer failed -> tier tint disabled")',
 "                end",
 '            elseif d.sweepState == "charge" and d.useOverlay then',
])

# E9: loaded 串升 m1.5（前缀定位 + 行内替换）
i = next(j for j, l in enumerate(lines) if l.startswith('log("loaded (v0.1.0-m1.4:'))
lines[i] = lines[i].replace("v0.1.0-m1.4:", "v0.1.0-m1.5:")

open(p, "wb").write("".join(lines).encode("utf-8"))
print("m1.5 全部改动落盘")
