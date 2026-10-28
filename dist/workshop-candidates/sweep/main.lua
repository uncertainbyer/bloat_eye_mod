-- Bloat Brimstone Sweep — 充血怪(68.1)本体的扫掠硫磺火（独立 mod）
--
-- 与 bloat_eye_maw_ring（眼睛发 Maw 黑圈）**完全解耦**：两个 mod 各管各的实体、各管各的 CFG，
-- 可单独启用/停用。本 mod 只碰 68.1（Bloat 本体），不碰 68.11（眼睛）。
--
-- v1.3.3（2026-10-28 晚，v1.3.2 实测失败后的第二轮）—— **已实测通过（同日 17:03 日志）**
--   【身份纠正】68.1.1 **不是 champion**，是 **boss color 变体**：
--     实测 `IsChampion()=false`、`GetChampionColorIdx()=-1`、`GetBossColorIdx()=0`、`SubType=1`；
--     对应 `resources/bosscolors.xml` 的 `<boss id="68" variant="1"><color suffix="_green"/></boss>`
--     → 贴图换成 `gfx/bosses/classic/boss_060_bloat_green.png`（绿色是**另一张 PNG**，不是 shader 染色）。
--     但引擎会接管这只变体的实体颜色状态：SetColor 任意 priority、直写 sprite.Color（值写得进、
--     GetSprite().Color 读得回）**全部看不到效果**（v1.3.2 实测两次）。
--   【本轮改法】
--     1. 蓄力全身变红 → 放弃改 boss 的颜色，改**在 POST_RENDER 用 Sprite:RenderLayer(0, ...)
--        把身体层再画一遍**（红色 tint + 红光叠加脉动）。Sprite:RenderLayer 是 Lua 主动发起的
--        绘制，不经过实体渲染管线 → 颜色完全受控。注意重画的是**绿色贴图**，红色来自
--        `贴图 × (1,0.10,0.10) + 红光 offset`（offset 最高 1.0，压得住底色的绿）。影子层(1) 不重画。
--        自动判定：IsChampion() / GetBossColorIdx()>=0 / SubType~=0 任一成立就走 overlay 模式
--        （68.1.0 普通版仍走原来的直写，行为不变）。CFG.pulseMode 可强制 "direct"/"overlay"。
--     2. 预警线被染绿 → **脱钩**：aim 激光不再以 boss 作为 Spawner（ShootAngle 的 Source
--        传 nil、Parent 不设），引擎无处继承 boss color → 按 THIN_RED 原色渲染（实测 detached=true 后变红）。
--        归属/清扫全走 GetData().isAim，不依赖 Parent；charge 期 boss 被钉死，位置恒定不受影响。
--        CFG.aimChampionDetach=false 可退回旧行为（挂在 boss 名下）。
--
-- v1.3.2（2026-10-28 实测反馈：绿色变体 68.1.1 两个观感 bug）—— **实测失败，已被 v1.3.3 取代**
--   ⚠ 本版假设"68.1.1 是 champion"是**错的**（v1.3.3 实测 IsChampion()=false，实为 boss color 变体），
--     而且"SetColor 白 tint"是无效实验（白色就是默认值）。下面保留原记录仅作踩坑留档。
--   1. 蓄力不全身变红：68.1.1 是 champion，引擎给本体持续染色，压得住 SetColor 队列
--      （priority=3 无效）。改为直写 spr.Color（本回调在 MC_POST_UPDATE = 渲染前最后一道）；
--      startCharge 先存档原色到 d.savedColor，fireSweep/window end 恢复，不洗掉 champion 外观。
--   2. 预警线颜色与普通版不同：champion 染色会传染 boss 名下的激光 → THIN_RED 发绿。
--      aim spawn 后 SetColor 白 tint（-1 永久）让贴图本来的红色显出来。
--      扫掠本体光束（THICK_RED）保留 champion 染色（绿 boss 喷绿火，与原版绿 champion 一致）。
--
-- v1.3.0（2026-10-27 傍晚实测反馈 + 参数校准）：
--   1. **门槛补 State 黑名单**：v1.2.0 只挡跳跃，实测 4 次 `gate pass` 全部发生在攻击状态
--      （state 8/10/13），说明 boss 的原版攻击照样被打断。现按实测表挡 {6,7,8,10,13}，
--      只放行 4（Walk/待机）与未知状态 → 真正"不打断 boss 正在做的事"。
--   2. **预警线改回原版光束**：之前 "vanilla" 其实还叠了两道自绘 RenderLine（硬边直线），
--      把 THIN_RED 激光本身的原版质感盖掉了 —— 这就是"不像原版"的原因。现在 vanilla = 只留引擎激光。
--   3. **新增 logForeignLasers**：每条非本 mod 的激光只记一次真实参数
--      （variant/subtype/radius/maxdist/len/timeout/dmg/parent），
--      下次实测让原版 Bloat 打一发硫磺火，日志里就是预警光束的"标准答案"。
--
-- v1.2.0（修"定时触发打断 boss 动作"）：
--   现象：boss 要起跳时被触发扫掠，扫掠结束 boss 继续未完成的起跳 → "从天上掉下来"。
--   根因不是"AI 没暂停"，而是**冻结了错误的高度**：startCharge 把 frozenPos 取成触发当帧的
--   Position，若此刻 boss 在空中，整段 3.5 秒都被钉在半空；窗口结束 AI 续跳的下落段照走。
--   修法：加触发门槛 sweepGate()——只有"动画不是跳跃 + 速度≈0 + 场上没有 boss 激光"才开窗口，
--   不满足就顺延一帧重试（sweepIdle 置 1，不重置 240 帧）。顺带避免"原版硫磺火喷到一半被打断"。
--   同时 gate defer / gate pass / window end 都打 anim+State，供下次实测收集真实枚举值。
--
-- v1.1.0（实测反馈修复）：
--   - **68.1.0 与 68.1.1（绿色变体）都认**：绿色变体只是 SubType 不同、Variant 仍是 1，
--     判定统一走 isBloatBody()（只比 Type+Variant），日志会把 Type.Variant.SubType 全打出来
--   - **窗口内激光不再"闪一下"**：原来只 Remove，实测 fired f=688 → f=692 才清掉，
--     玩家看到 1~2 帧的短命硫磺火。现在 killBossLaser() = 伤害清零 + alpha 归零 + Remove，
--     并在 MC_POST_UPDATE（渲染前最后一道）再做一次全量清扫 purgeBossLasers()
--   - 蓄力"全身变红"：tint 压到 (1,0.10,0.10)、红通道叠加 0.55~1.00 脉动、fadeout=false
--   - 预警线默认改 "vanilla" 样式：只留一条细红线（仿原版硫磺火预警），不再是三层辉光
--
-- v1.0.0（从合并版 v11.1 拆出）：
--   - 触发：boss 空闲 8 秒 → 蓄力 1.5 秒（强红脉冲 + 预警线）→ 粗硫磺火 2 秒扫 150°
--   - 窗口 3.5 秒内：钉死 Position + 强制动画 AttackAlt01 + 压制原版其他攻击
--   - 动画 AttackAlt01 为 anm2 逐帧渲染实证 + 原版硫磺火实测一致（原版发射时 bossAnim=AttackAlt01@12）
--
-- 压制策略（v1.0.0 修正）：
--   原版硫磺火在窗口内仍会喷出来（原版 AI 只要"看到"玩家就开火，与是否被定身无关）。
--   v11.1 曾把"窗口开始前已在飞的光束"放生 → 玩家在 boss 下方/左右时仍会看到短命硫磺火。
--   现在改为：**窗口内 boss 的任何激光（无论窗口前后生成）一律清除**，且来源判定同时看
--   SpawnerEntity 与 Parent（只认一个曾漏判）。
--
-- 诊断日志标签：[bloatsweep]
-- 日志文件：C:\Users\yang\Documents\My Games\Binding of Isaac Repentance+\log.txt
--   （每次启动游戏会被重写 → 测完先别重启，或跑 python tools/save_log.py 快照）

local mod = RegisterMod("Bloat Brimstone Sweep", 1)

local BOSS_TYPE, BODY_VARIANT = 68, 1
local EYE_VARIANT = 11              -- 只用于"窗口内压制吐眼"
local enforceFallback = true

-- 可调参数 ------------------------------------------------------------
local CFG = {
    -- ⚠ 游戏逻辑 30 FPS：1 秒 = 30 帧
    sweepIntervalFrames = 240,  -- 扫掠间隔（240帧=8秒，从上次扫掠结束起算）
    sweepChargeFrames   = 45,   -- 蓄力时长（45帧=1.5秒）：红脉冲 + 预警线
    sweepFireFrames     = 60,   -- 扫掠时长（60帧=2秒）
    sweepArcDegrees     = 150,  -- 扇形总角度（目标方向=扇形中轴，±75°）
    sweepGraceFrames    = 10,   -- 硫磺火生成后前 10帧≈0.33秒 无伤害
    sweepDamage         = 2,    -- 碰撞伤害（2=一整颗红心）
    sweepAnim           = "AttackAlt01", -- 强制动画（双臂外张+大张嘴的喷吐循环）
    sweepAnimChargeEnd  = 7,    -- 蓄力段播到第几帧（0~7 = 抬臂张嘴，之后保持）
    sweepAnimLoopFrom   = 8,    -- 开火段循环起始帧
    sweepAnimLoopTo     = 57,   -- 开火段循环结束帧
    sweepAnimChargeFrames = 20, -- 蓄力段"走完 0~7 帧"用多少游戏帧
    sweepPulsePriority  = 3,    -- SetColor 优先级（1 会被原版 AI 的染色盖掉）
    -- 蓄力"全身变红"：最终颜色 = 贴图色 × tint + offset（offset 走红通道 = 加红光）
    sweepPulseTintG     = 0.10, -- 绿/蓝通道压到 0.10 → 只留红色
    sweepPulseOffsetMin = 0.55, -- 红光叠加下限（脉动）
    sweepPulseOffsetMax = 1.00, -- 红光叠加上限（1.0 = 红到发亮）
    -- 蓄力变红的实现方式（v1.3.3）：
    --   "auto"    = 引擎接管颜色的变体（champion / boss color / SubType~=0）走 overlay，其余直写 spr.Color
    --   "direct"  = 一律直写 spr.Color（v1.3.2 行为，在 68.1.1 上无效）
    --   "overlay" = 一律用 POST_RENDER 重画身体层（保证可见，普通版会多画一层）
    pulseMode           = "auto",
    overlayScreenOffset = Vector(0, 0), -- overlay 对齐微调（屏幕像素，正值=右下）
    -- 预警线：引擎接管颜色的变体把 aim 激光从 boss 名下脱钩（Source=nil / Parent=nil），
    -- 否则引擎会把 boss color 传染给这条激光（68.1.1 的预警线因此发绿，实测脱钩后变红）
    aimChampionDetach   = true,
    -- 预警光束样式：
    --   "vanilla" = 只留引擎自己的 THIN_RED 激光，不再叠自绘线
    --   "glow"    = 引擎激光 + 自绘三层辉光（更醒目，但不像原版）
    --   "off"     = 不画预警线
    aimLineStyle        = "vanilla",
    -- 预警线调形（v1.3.1 限长+暗红）经用户对比后回退（2026-10-28），保持纯 THIN_RED 原样。
    -- 诊断结论留档：原版 Bloat 硫磺火没有独立预警实体（foreignLog 6 条全是 dmg=11 攻击本体），
    -- "原版预警线"=brimstone 蓄力线通用视觉（另一贴图家族）。
    logSuppressedLasers = true, -- 打印被压制的原版激光（诊断用）
    logForeignLasers    = true, -- 每条"非本 mod"的激光只记一次真实参数（抓原版预警光束用）
    -- 触发门槛（v1.2.0 起）：只在"在地面且空闲"时开窗口，避免打断起跳/正在进行的攻击
    gateMaxSpeed        = 0.1,  -- 速度超过这个值视为"在动"（跳跃/冲刺）→ 顺延
    gateBlockLaser      = true, -- 场上已有 boss 激光（正在喷原版硫磺火）→ 顺延
    gateBlockAnims      = { "jump" },   -- 小写子串匹配（实测 Bloat 就是 JumpUp / JumpDown）
    -- State 黑名单：以下数值全部来自 2026-10-27 实测日志（gate defer / gate pass 行）
    --   4 = Walk/待机（放行）   6 = JumpUp   7 = JumpDown
    --   8 = Attack01            10 = AttackAlt02   13 = Attack02 / AttackAlt01（喷硫磺火）
    -- 只放行 4 与未知状态 → 不再打断 boss 正在进行的任何攻击
    gateBlockStates     = { 6, 7, 8, 10, 13 },
}

local function log(fmt, ...)
    Isaac.DebugString("[bloatsweep] " .. string.format(fmt, ...))
end

local function joinNums(t)
    local out = {}
    for i, v in ipairs(t) do out[i] = tostring(v) end
    return table.concat(out, ",")
end

local function frame()
    return Game():GetFrameCount()
end

-- ============ 瞄准 ============

local HEAD_OFFSET = Vector(0, -26)  -- 激光起点相对 boss 中心的偏移（anm2 pivot=(32,56)，嘴巴在 y≈30）

local function nearestPlayer(ent)
    local best, bestDist
    for i = 0, Game():GetNumPlayers() - 1 do
        local p = Isaac.GetPlayer(i)
        if p then
            local dist = (p.Position - ent.Position):Length()
            if not bestDist or dist < bestDist then
                best, bestDist = p, dist
            end
        end
    end
    return best
end

-- 返回 起始角, 方向（+1=屏幕顺时针 / -1=逆时针）；目标方向恒为扇形中轴
-- 目标在 boss 左侧：从指向目标方向逆时针 75° 起始、顺时针扫；右侧镜像
-- 角度约定：Isaac 角度 0°=右、正方向=屏幕顺时针
local function sweepAim(boss)
    local p = nearestPlayer(boss)
    if not p then return nil end
    local a = (p.Position - boss.Position):GetAngleDegrees()
    if p.Position.X < boss.Position.X then
        return a - CFG.sweepArcDegrees / 2, 1
    end
    return a + CFG.sweepArcDegrees / 2, -1
end

-- ============ 状态机 ============

-- 判定某个实体是不是 Bloat 本体：**68.1.0（普通）与 68.1.1（绿色变体）都要认**
-- 绿色变体是 SubType 不同、Variant 仍是 1，所以这里只比 Type+Variant，SubType 一律放行
local function isBloatBody(ent)
    return ent ~= nil and ent:Exists()
       and ent.Type == BOSS_TYPE and ent.Variant == BODY_VARIANT
end

-- 激光归属判定：SpawnerEntity 与 Parent 都要看（只认一个曾漏判）
-- 只认 68.1.x（Bloat 本体），不会误伤眼睛(68.11)的 Maw 环
local function bossOwner(laser)
    local a = laser.SpawnerEntity
    if isBloatBody(a) then return a end
    local b = laser.Parent
    if isBloatBody(b) then return b end
    return nil
end

local function bossInWindow(laser)
    local owner = bossOwner(laser)
    return owner ~= nil and owner:GetData().sweepState ~= nil
end

-- 日志用：把实体描述成 "68.1.0" / "nil"
local function entDesc(ent)
    if ent and ent:Exists() then
        return string.format("%d.%d.%d", ent.Type, ent.Variant or 0, ent.SubType or 0)
    end
    return "nil"
end

local function ownerDesc(laser, field)
    local e = (field == "SpawnerEntity") and laser.SpawnerEntity or laser.Parent
    return entDesc(e)
end

local function resetBossColor(boss)
    local d = boss:GetData()
    -- v1.3.2：先恢复窗口前存档的原色。普通 68.1.0 恢复成存档值 = 纯白，等效旧逻辑。
    -- ⚠ 对 68.1.1（boss color 变体）这套存档/恢复**无效也无害**——引擎自己管颜色，写什么都看不见。
    if d.savedColor then
        boss:GetSprite().Color = d.savedColor
        d.savedColor = nil
    end
    boss:SetColor(Color(1, 1, 1, 1, 0, 0, 0), 1, CFG.sweepPulsePriority, false, false)
end

-- 把一条 boss 激光"彻底弄没"：伤害清零 + alpha 归零 + 移除
-- ⚠ 只 Remove 会有一两帧残留（实测 fired f=688 → 直到 f=692 才清掉，玩家看到"闪一下的硫磺火"），
--   所以先把 alpha 打到 0，即使移除被延后一帧也看不见
local function killBossLaser(l, reason)
    local ld = l:GetData()
    local dmgBefore = l.CollisionDamage
    l.CollisionDamage = 0
    l:SetColor(Color(1, 1, 1, 0, 0, 0, 0), 0, 3, false, false)
    l:Remove()
    if CFG.logSuppressedLasers and not ld.supLog then
        ld.supLog = true
        log("suppress boss laser (%s) f=%d v=%d st=%d dmg=%.1f parent=%s spawner=%s",
            reason, frame(), l.Variant, l.SubType, dmgBefore,
            ownerDesc(l, "Parent"), ownerDesc(l, "SpawnerEntity"))
    end
end

-- 全量清扫：POST_UPDATE 阶段再兜一遍（比 POST_LASER_UPDATE 更靠近渲染，
-- 能抓住"本帧晚于激光更新才生成"的那些）
local function purgeBossLasers(reason)
    local n = 0
    for _, ent in ipairs(Isaac.FindByType(EntityType.ENTITY_LASER)) do
        local l = ent:ToLaser()
        if l then
            local ld = l:GetData()
            if not ld.isSweep and not ld.isAim and not ld.isEyeRing and bossInWindow(l) then
                killBossLaser(l, reason)
                n = n + 1
            end
        end
    end
    return n
end

-- ============ 触发门槛（v1.2.0） ============
-- 只允许在"boss 在地面且空闲"时开窗口。根因见文件头：frozenPos 抓的是触发当帧位置，
-- 空中触发会把 boss 钉在半空，窗口结束续跳 → 从天上掉下来。
local function animBlocked(anim)
    if not anim or anim == "" then return false end
    local a = string.lower(anim)
    for _, pat in ipairs(CFG.gateBlockAnims) do
        if string.find(a, pat, 1, true) then return true end
    end
    return false
end

-- 场上是否有 boss 的活跃激光（不含本 mod 自己的扫掠/预警线）
local function bossHasLaser()
    for _, ent in ipairs(Isaac.FindByType(EntityType.ENTITY_LASER)) do
        local l = ent:ToLaser()
        if l then
            local ld = l:GetData()
            if not ld.isSweep and not ld.isAim and not ld.isEyeRing and bossOwner(l) then
                return true
            end
        end
    end
    return false
end

local function stateBlocked(state)
    if not state then return false end
    for _, s in ipairs(CFG.gateBlockStates) do
        if state == s then return true end
    end
    return false
end

-- 返回 ok, why, anim, state（后三个只用于日志，下次实测就能拿到真实动画名/State 枚举）
local function sweepGate(boss)
    local spr = boss:GetSprite()
    local anim = spr and spr:GetAnimation() or nil
    local state = boss.State
    if animBlocked(anim) then
        return false, "anim", anim, state
    end
    if stateBlocked(state) then
        return false, "state", anim, state
    end
    local v = boss.Velocity:Length()
    if v > CFG.gateMaxSpeed then
        return false, string.format("speed:%.2f", v), anim, state
    end
    if CFG.gateBlockLaser and bossHasLaser() then
        return false, "boss-laser", anim, state
    end
    return true, "ok", anim, state
end

local function startCharge(boss)
    local d = boss:GetData()
    d.sweepState = "charge"
    d.sweepT = CFG.sweepChargeFrames
    d.animT = 0
    -- v1.3.2：存档蓄力前的 sprite.Color（仅对普通 68.1.0 有意义；68.1.1 引擎自己管颜色）
    -- 窗口结束恢复，避免直写的红色残留在普通版身上
    local sc = boss:GetSprite().Color
    d.savedColor = Color(sc.R, sc.G, sc.B, sc.A, sc.RO or 0, sc.GO or 0, sc.BO or 0)
    -- v1.3.3：判断这是不是"引擎染色变体"（champion / boss color / 非 0 SubType）。
    -- 这类变体的染色在渲染管线里，直写 spr.Color 无效 → 蓄力变红改走 POST_RENDER overlay。
    local isChamp, champIdx, bossIdx = false, -1, -1
    if boss.IsChampion then isChamp = boss:IsChampion() end
    if boss.GetChampionColorIdx then champIdx = boss:GetChampionColorIdx() end
    if boss.GetBossColorIdx then bossIdx = boss:GetBossColorIdx() end
    -- engineTinted = 引擎在渲染管线里给这只变体上色的（champion / boss color / 非 0 SubType）
    d.engineTinted = (isChamp or (bossIdx or -1) >= 0 or (boss.SubType or 0) ~= 0)
    d.useOverlay = (CFG.pulseMode == "overlay")
        or (CFG.pulseMode == "auto" and d.engineTinted)
    d.frozenPos = Vector(boss.Position.X, boss.Position.Y)  -- 钉死起点（拷贝向量）
    -- 清掉残留的上一轮扫掠/预警激光 + 窗口开始瞬间就已存在的 boss 光束（窗口内不留任何原版攻击）
    local cleared = 0
    for _, ent in ipairs(Isaac.FindByType(EntityType.ENTITY_LASER)) do
        local l = ent:ToLaser()
        if l then
            local ld = l:GetData()
            if ld.isSweep or ld.isAim then
                l:Remove()
            elseif bossOwner(l) then
                killBossLaser(l, "window-start")
                cleared = cleared + 1
            end
        end
    end
    -- 预警光束：引擎 THIN_RED 激光（v1.3.1 的限长+暗红调形经用户对比后回退，2026-10-28）。
    -- 诊断留档：原版 Bloat 硫磺火无独立预警实体（foreignLog 只捕到 dmg=11 攻击本体，wiki 同记
    -- not telegraphed）；"原版预警线"是 brimstone 蓄力线的通用视觉，属另一贴图家族。
    -- ⚠ v1.3.0 起默认不叠自绘 RenderLine（叠上去才显得"不像原版"）。
    local a0 = sweepAim(boss)
    if a0 and CFG.aimLineStyle ~= "off" then
        -- v1.3.3：引擎接管颜色的变体（68.1.1）把这条预警激光从 boss 名下**脱钩**——
        -- Source 传 nil、不设 Parent。颜色是"继承 spawner 的 boss color"，脱钩后引擎无处可继承，
        -- THIN_RED 就按贴图本来的红色渲染。归属/清扫全走 GetData().isAim，不依赖 Parent；
        -- charge 期 boss 被钉死在 frozenPos，位置恒定，没有 Parent 也不影响跟随。
        local source = boss
        if d.engineTinted and CFG.aimChampionDetach then source = nil end
        local okSpawn, aim = pcall(EntityLaser.ShootAngle,
            LaserVariant.THIN_RED, boss.Position, a0,
            CFG.sweepChargeFrames + 10, HEAD_OFFSET, source)
        if not okSpawn then
            -- 兜底：某些构建不接受 nil Source —— 退回挂在 boss 名下（颜色问题另想，但线不能丢）
            log("WARN: ShootAngle(detached) failed (%s) -> fallback to boss source", tostring(aim))
            source = boss
            aim = EntityLaser.ShootAngle(
                LaserVariant.THIN_RED, boss.Position, a0,
                CFG.sweepChargeFrames + 10, HEAD_OFFSET, source)
        end
        if aim then
            if source then aim.Parent = boss end
            aim.CollisionDamage = 0
            aim.Timeout = CFG.sweepChargeFrames + 10
            aim:GetData().isAim = true
            -- v1.3.2 保留：白 tint（-1 永久）。普通变体上等于默认值，无副作用。
            aim:SetColor(Color(1, 1, 1, 1, 0, 0, 0), -1, 3, false, false)
            d.aimLaser = aim
            d.aimAngle = a0
            -- 回读：确认这条预警激光的真实参数（下次拿它跟原版光束对照）
            log("aim spawn v=%d st=%d radius=%.2f maxdist=%s timeout=%s dmg=%.1f detached=%s parent=%s spawner=%s",
                aim.Variant, aim.SubType, aim.Radius or -1,
                tostring(aim.MaxDistance), tostring(aim.Timeout), aim.CollisionDamage,
                tostring(source == nil), ownerDesc(aim, "Parent"), ownerDesc(aim, "SpawnerEntity"))
        else
            log("ERROR: aim laser spawn failed f=%d", frame())
        end
    end
    log("charge start f=%d boss_seed=%d type=%s frames=%d anim=%s pulseMode=%s(champ=%s idx=%d bossIdx=%d sub=%d tinted=%s overlay=%s) clearedLasers=%d",
        frame(), boss.InitSeed, entDesc(boss), CFG.sweepChargeFrames, CFG.sweepAnim,
        CFG.pulseMode, tostring(isChamp), champIdx or -1, bossIdx or -1, boss.SubType or 0,
        tostring(d.engineTinted), tostring(d.useOverlay), cleared)
end

local function fireSweep(boss)
    local d = boss:GetData()
    if d.aimLaser then
        if d.aimLaser:Exists() then d.aimLaser:Remove() end
        d.aimLaser = nil
    end
    d.aimAngle = nil
    resetBossColor(boss)  -- 脉冲结束，显式复位（否则高优先级红色会残留）
    local a0, dir = sweepAim(boss)
    if not a0 then
        d.sweepState = nil
        return
    end
    local laser = EntityLaser.ShootAngle(
        LaserVariant.THICK_RED, boss.Position, a0,
        CFG.sweepFireFrames, HEAD_OFFSET, boss)
    if not laser then
        -- 激光槽位满等极端情况下 ShootAngle 会返回 nil；不判空会直接抛错卡死回调
        log("ERROR: sweep laser spawn failed f=%d -> abort window", frame())
        d.sweepState = nil
        d.sweepT = 0
        return
    end
    laser.Parent = boss
    laser.CollisionDamage = 0  -- 前 sweepGraceFrames 帧无伤害（POST_LASER_UPDATE 按帧放开）
    local ld = laser:GetData()
    ld.isSweep = true
    ld.owner = boss            -- 记归属：boss 死了就清掉这条无主光束
    ld.startAngle = a0
    ld.dir = dir
    SFXManager():Play(SoundEffect.SOUND_BLOOD_LASER, 1, 0, false, 1)
    log("fired f=%d a0=%.1f dir=%d arc=%d", frame(), a0, dir, CFG.sweepArcDegrees)
end

-- 扫掠窗口执行：钉死位置 + 自管时间轴播放张嘴动画 + 蓄力脉冲
-- ⚠ 必须在 AI 之后的阶段执行（本构建无 MC_POST_NPC_UPDATE，用 MC_POST_UPDATE 全局后更新）；
--   动画每帧 Play(reset)+SetFrame(frame)——不跟 AI 抢动画状态，AI 插手也改不了帧
local function sweepEnforce(npc)
    local d = npc:GetData()
    if not d.sweepState then return end
    if d.frozenPos then
        npc.Position = d.frozenPos
    end
    npc.Velocity = Vector(0, 0)
    local spr = npc:GetSprite()
    spr:Play(CFG.sweepAnim, true)
    local f
    if d.sweepState == "charge" then
        local elapsed = CFG.sweepChargeFrames - (d.sweepT or 0)
        local p = math.min(1, elapsed / CFG.sweepAnimChargeFrames)
        f = math.floor(p * CFG.sweepAnimChargeEnd)
        -- 蓄力全身变红：tint 只留红通道 + 红通道叠加脉动（0.55~1.0），整体红到发亮
        -- 两条实现路径（v1.3.3）：
        --   普通 68.1.0 → 直写 spr.Color（本回调在 MC_POST_UPDATE = 渲染前最后一道，能压住 AI 染色）
        --   引擎染色变体 → POST_RENDER 重画身体层（见 renderChargeOverlay）
        -- ⚠ 不要再用 SetColor 队列做 champion：实测 prio=3 也无效，直写同样无效。
        local pulse = 0.5 + 0.5 * math.sin(npc.FrameCount * 0.5)
        local g = CFG.sweepPulseTintG
        local off = CFG.sweepPulseOffsetMin
            + (CFG.sweepPulseOffsetMax - CFG.sweepPulseOffsetMin) * pulse
        if not d.useOverlay then
            -- 普通 68.1.0：直写 spr.Color（本回调在 MC_POST_UPDATE = 渲染前最后一道，必赢）
            spr.Color = Color(1, g, g, 1, off, 0, 0)
        end
        -- overlay 模式（68.1.1）不写 spr.Color：引擎会覆盖，写了也没用；
        -- 红色由 POST_RENDER 的 renderChargeOverlay() 重画身体层实现。
        if elapsed == 1 then
            -- 回读：确认强制动画真的切过去了（动画名不存在时 Play 会静默失败）
            log("anim enforce %s@%d (want %s) overlay=%s",
                tostring(spr:GetAnimation()), spr:GetFrame(), CFG.sweepAnim, tostring(d.useOverlay))
        elseif elapsed == 20 then
            if d.useOverlay then
                log("charge pulse mode=overlay (POST_RENDER re-render body layer) off=%.2f", off)
            else
                local c = spr.Color
                log("charge pulse color=(%.2f,%.2f,%.2f,%.2f) off=(%.2f,%.2f,%.2f) mode=direct-spr.Color",
                    c.R or -1, c.G or -1, c.B or -1, c.A or -1,
                    c.RO or -1, c.GO or -1, c.BO or -1)
            end
        end
    else
        d.animT = (d.animT or 0) + 1
        local span = CFG.sweepAnimLoopTo - CFG.sweepAnimLoopFrom + 1
        f = CFG.sweepAnimLoopFrom + ((d.animT - 1) % span)
    end
    spr:SetFrame(f)
end

-- ============ 压制窗口内的其他原版攻击 ============

local function suppressWindowAttack(ent)
    local src = ent.SpawnerEntity
    if src and src:Exists() and src.Type == BOSS_TYPE and src.Variant == BODY_VARIANT
       and src:GetData().sweepState then
        ent.CollisionDamage = 0
        ent:Remove()
    end
end

-- 眼睛（68.11）在窗口内被吐出 → 直接清掉（"期间不进行其他攻击"）
mod:AddCallback(ModCallbacks.MC_POST_NPC_INIT, function(_, npc)
    if npc.Type ~= BOSS_TYPE or npc.Variant ~= EYE_VARIANT then return end
    local src = npc.SpawnerEntity
    if src and src:Exists() and src.Type == BOSS_TYPE and src.Variant == BODY_VARIANT
       and src:GetData().sweepState then
        npc:Remove()
    end
end)

if ModCallbacks.MC_POST_TEAR_INIT then
    mod:AddCallback(ModCallbacks.MC_POST_TEAR_INIT, function(_, tear)
        suppressWindowAttack(tear)
    end)
    log("suppress tears via POST_TEAR_INIT")
elseif ModCallbacks.MC_POST_TEAR_UPDATE then
    mod:AddCallback(ModCallbacks.MC_POST_TEAR_UPDATE, function(_, tear)
        suppressWindowAttack(tear)
    end)
    log("suppress tears via POST_TEAR_UPDATE (INIT missing)")
else
    log("WARN: no tear callback, window suppression partial")
end
if ModCallbacks.MC_POST_PROJECTILE_INIT then
    mod:AddCallback(ModCallbacks.MC_POST_PROJECTILE_INIT, function(_, proj)
        suppressWindowAttack(proj)
    end)
    log("suppress projectiles via POST_PROJECTILE_INIT")
elseif ModCallbacks.MC_POST_PROJECTILE_UPDATE then
    mod:AddCallback(ModCallbacks.MC_POST_PROJECTILE_UPDATE, function(_, proj)
        suppressWindowAttack(proj)
    end)
    log("suppress projectiles via POST_PROJECTILE_UPDATE (INIT missing)")
else
    log("WARN: no projectile callback, window suppression partial")
end

-- ============ 每帧驱动 ============

mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, function(_, npc)
    if npc.Type ~= BOSS_TYPE or npc.Variant ~= BODY_VARIANT then return end
    local d = npc:GetData()

    if d.sweepState then
        if enforceFallback then
            -- 降级路径：POST 钩子缺失时在 AI 前执行（会被 AI 同帧部分覆盖）
            sweepEnforce(npc)
        end
        d.sweepT = d.sweepT - 1
        if d.sweepState == "charge" then
            local a0 = sweepAim(npc)
            if a0 then
                d.aimAngle = a0
                if d.aimLaser and d.aimLaser:Exists() then
                    d.aimLaser.AngleDegrees = a0
                end
            end
            if d.sweepT <= 0 then
                d.sweepState = "fire"
                d.sweepT = CFG.sweepFireFrames
                fireSweep(npc)
            end
        elseif d.sweepT <= 0 then
            d.sweepState = nil
            d.aimAngle = nil
            resetBossColor(npc)
            -- 打 anim/state：若窗口结束时 boss 卡在跳跃动画里，这里能直接看出来（供下一轮调门槛）
            log("window end f=%d anim=%s state=%s", frame(),
                tostring(npc:GetSprite():GetAnimation()), tostring(npc.State))
        end
    else
        -- 首次初始化单独赋值：写成 (d.sweepIdle or CFG.x) - 1 会让首轮只有 239 帧
        if not d.sweepIdle then d.sweepIdle = CFG.sweepIntervalFrames end
        d.sweepIdle = d.sweepIdle - 1
        if d.sweepIdle <= 0 and nearestPlayer(npc) then
            local ok, why, anim, state = sweepGate(npc)
            if ok then
                d.sweepIdle = CFG.sweepIntervalFrames
                d.gateLogAt = nil
                log("gate pass f=%d anim=%s state=%s vel=%.2f",
                    frame(), tostring(anim), tostring(state), npc.Velocity:Length())
                startCharge(npc)
            else
                -- 顺延一帧重试（不是重置 240 帧，否则会一直等不到窗口）
                d.sweepIdle = 1
                local t = frame()
                if not d.gateLogAt or t - d.gateLogAt >= 30 then
                    d.gateLogAt = t
                    log("gate defer (%s) f=%d anim=%s state=%s vel=%.2f",
                        why, t, tostring(anim), tostring(state), npc.Velocity:Length())
                end
            end
        end
    end
end)

if ModCallbacks.MC_POST_UPDATE then
    enforceFallback = false
    mod:AddCallback(ModCallbacks.MC_POST_UPDATE, function(_)
        local anyWindow = false
        for _, ent in ipairs(Isaac.FindByType(BOSS_TYPE, BODY_VARIANT, -1)) do
            local boss = ent:ToNPC()
            if boss then
                sweepEnforce(boss)
                if boss:GetData().sweepState then anyWindow = true end
            end
        end
        -- 渲染前最后一道清扫：把本帧晚生成的 boss 激光也清掉（否则会闪 1~2 帧）
        if anyWindow then
            purgeBossLasers("post-update")
        end
    end)
    log("window enforce via MC_POST_UPDATE (after-AI)")
else
    log("WARN: MC_POST_UPDATE missing -> enforce falls back into NPC_UPDATE (pre-AI)")
end

-- 激光：① 窗口内清除 boss 的所有原版激光 ② 驱动扫掠光束角度/伤害
mod:AddCallback(ModCallbacks.MC_POST_LASER_UPDATE, function(_, laser)
    local d = laser:GetData()

    -- ⓪ 诊断：每条"非本 mod"的激光只记一次真实参数 —— 用来抓原版硫磺火预警光束长什么样
    --    （REUSABLE §4.7「参数校准标准答案法」：让原版打一发，日志就是引擎真实参数）
    if CFG.logForeignLasers and not d.foreignLog
       and not d.isSweep and not d.isAim and not d.isEyeRing then
        d.foreignLog = true
        log("laser v=%d st=%d radius=%.2f maxdist=%s len=%.1f timeout=%s dmg=%.1f parent=%s spawner=%s",
            laser.Variant, laser.SubType, laser.Radius or -1,
            tostring(laser.MaxDistance), laser.LaserLength or -1,
            tostring(laser.Timeout), laser.CollisionDamage or -1,
            ownerDesc(laser, "Parent"), ownerDesc(laser, "SpawnerEntity"))
    end

    -- ① 窗口内压制：boss 的任何激光（含窗口前生成的）一律清掉
    --    原版 AI 只要"看到"玩家就开火，定身拦不住；漏一帧就会看到一束短命硫磺火
    if not d.isSweep and not d.isAim then
        if bossInWindow(laser) then
            killBossLaser(laser, "laser-update")
            return
        end
        -- 兜底诊断：窗口开着却有"有伤害的激光"没被压制 → 说明归属判定还有漏洞
        if CFG.logSuppressedLasers and not d.missLog and not d.isEyeRing
           and (laser.CollisionDamage or 0) > 0 then
            for _, e in ipairs(Isaac.FindByType(BOSS_TYPE, BODY_VARIANT, -1)) do
                local b = e:ToNPC()
                if b and b:GetData().sweepState then
                    d.missLog = true
                    log("WARN: unsuppressed laser in window f=%d v=%d st=%d dmg=%.1f parent=%s spawner=%s",
                        frame(), laser.Variant, laser.SubType, laser.CollisionDamage,
                        ownerDesc(laser, "Parent"), ownerDesc(laser, "SpawnerEntity"))
                    break
                end
            end
        end
    end

    -- ② 扫掠硫磺火：逐帧驱动角度（SetAngleDegrees 为权威、SetActiveRotation 兜底换算）
    if d.isSweep then
        -- boss 在窗口内被打死 → 无主光束立刻清掉（否则还会扫完剩下几十帧、继续造成伤害）
        local owner = d.owner
        if not (owner and owner:Exists() and not owner:IsDead()) then
            laser.CollisionDamage = 0
            laser:Remove()
            return
        end
        d.age = (d.age or 0) + 1
        local t = math.min(d.age / CFG.sweepFireFrames, 1)
        local target = d.startAngle + d.dir * CFG.sweepArcDegrees * t
        laser.AngleDegrees = target
        laser:SetActiveRotation(0, target,
            d.dir * CFG.sweepArcDegrees / CFG.sweepFireFrames, false)
        laser.CollisionDamage = (d.age > CFG.sweepGraceFrames) and CFG.sweepDamage or 0
        if d.age == CFG.sweepGraceFrames then
            log("damage on f=%d (age=%d angle=%.1f)", frame(), d.age, target)
        end
    end
end)

-- 蓄力预警线（**仅** aimLineStyle="glow" 时才自绘）
-- v1.3.0 起默认 "vanilla" = 不画这里，只留引擎自己的 THIN_RED 激光（= 原版喷硫磺火前那条光束）。
-- 自绘的是硬边直线，叠在激光上会把原版质感盖掉 —— 这就是之前"不像原版"的原因。
local function renderAimLine()
    if CFG.aimLineStyle ~= "glow" then return end
    if type(Isaac.RenderLine) ~= "function" or type(Isaac.WorldToScreen) ~= "function" then
        return
    end
    local t = Game():GetFrameCount()
    for _, ent in ipairs(Isaac.FindByType(BOSS_TYPE, BODY_VARIANT, -1)) do
        local boss = ent:ToNPC()
        if boss then
            local d = boss:GetData()
            if d.sweepState == "charge" and d.aimAngle then
                local from = boss.Position + HEAD_OFFSET
                local to = from + Vector.FromAngle(d.aimAngle) * 1200
                local sa = Isaac.WorldToScreen(from)
                local sb = Isaac.WorldToScreen(to)
                local pulse = 0.5 + 0.5 * math.sin(t * 0.5)
                Isaac.RenderLine(sa, sb, 1, 0.05, 0.05, 0.18 + 0.18 * pulse, 9)   -- 外辉光
                Isaac.RenderLine(sa, sb, 1, 0.30, 0.22, 0.55 + 0.45 * pulse, 3)   -- 亮核
                Isaac.RenderLine(sa, sb, 1, 0.85, 0.80, 0.75 + 0.25 * pulse, 1)   -- 高光芯
            end
        end
    end
end
-- ============ 蓄力变红：overlay 重画（v1.3.3，引擎接管颜色的变体专用） ============
-- 为什么必须这么干：68.1.1 是 **boss color 变体**（bosscolors.xml 的 suffix="_green" → 换绿色 PNG），
-- 引擎会接管它的实体颜色状态 —— Lua 侧 SetColor 队列（任意 priority）、直写 sprite.Color、
-- duration=-1 全部无效（v1.3.2 实测两次：值写得进去、读得回来，肉眼零变化）。
-- （champion 也是同类问题：coloroffset*.fs 里 Colorize 通道作用在 Color0 之后、整只精灵上。）
-- 但 Sprite:RenderLayer() 是 Lua 主动发起的绘制，不经过实体渲染管线 → 颜色完全受我们控制。
-- 做法：把 boss 自己的 Sprite（帧已被 sweepEnforce 强制同步）在 POST_RENDER 再画一遍**身体层**，
-- 用与普通变体相同的红色 tint + 红光叠加脉动。重画的是绿色贴图，红色靠
-- `贴图 × (1,0.10,0.10) + 红光 offset` 得到（offset 0.55~1.00，压得住底色绿）。影子层（1）不重画。
local overlayBroken = false

local function renderChargeOverlay()
    if overlayBroken then return end
    if type(Isaac.WorldToScreen) ~= "function" then
        overlayBroken = true
        log("ERROR: Isaac.WorldToScreen missing -> champion pulse overlay disabled")
        return
    end
    for _, ent in ipairs(Isaac.FindByType(BOSS_TYPE, BODY_VARIANT, -1)) do
        local boss = ent:ToNPC()
        if boss then
            local d = boss:GetData()
            if d.sweepState == "charge" and d.useOverlay then
                local spr = boss:GetSprite()
                if not spr or type(spr.RenderLayer) ~= "function" then
                    overlayBroken = true
                    log("ERROR: Sprite:RenderLayer missing -> champion pulse overlay disabled")
                    return
                end
                local pulse = 0.5 + 0.5 * math.sin(boss.FrameCount * 0.5)
                local off = CFG.sweepPulseOffsetMin
                    + (CFG.sweepPulseOffsetMax - CFG.sweepPulseOffsetMin) * pulse
                local wp = boss.Position
                local okOff, po = pcall(function() return boss.PositionOffset end)
                if okOff and po then wp = wp + po end
                local pos = Isaac.WorldToScreen(wp) + CFG.overlayScreenOffset
                local saved = spr.Color
                spr.Color = Color(1, CFG.sweepPulseTintG, CFG.sweepPulseTintG, 1, off, 0, 0)
                local ok, err = pcall(function() spr:RenderLayer(0, pos) end)
                spr.Color = saved
                if not ok then
                    overlayBroken = true
                    log("ERROR: Sprite:RenderLayer failed (%s) -> overlay disabled", tostring(err))
                end
            end
        end
    end
end

if ModCallbacks.MC_POST_RENDER then
    mod:AddCallback(ModCallbacks.MC_POST_RENDER, function()
        renderAimLine()
        renderChargeOverlay()
    end)
else
    log("WARN: MC_POST_RENDER missing -> aim line drawn by laser entity only, champion pulse unavailable")
end

log("loaded (v1.3.3: sweep[idle=%d charge=%d fire=%d arc=%d grace=%d dmg=%d anim=%s charge0-%d loop%d-%d pulse=%s pulseOff=%.2f-%.2f aim=%s detach=%s] gate[spd<=%.1f laser=%s anims=%s states=%s] foreignLog=%s)",
    CFG.sweepIntervalFrames, CFG.sweepChargeFrames, CFG.sweepFireFrames, CFG.sweepArcDegrees,
    CFG.sweepGraceFrames, CFG.sweepDamage, CFG.sweepAnim,
    CFG.sweepAnimChargeEnd, CFG.sweepAnimLoopFrom, CFG.sweepAnimLoopTo,
    CFG.pulseMode, CFG.sweepPulseOffsetMin, CFG.sweepPulseOffsetMax, CFG.aimLineStyle,
    tostring(CFG.aimChampionDetach),
    CFG.gateMaxSpeed, tostring(CFG.gateBlockLaser), table.concat(CFG.gateBlockAnims, ","),
    joinNums(CFG.gateBlockStates), tostring(CFG.logForeignLasers))
