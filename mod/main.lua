-- Bloat Eye Maw Ring — 充血怪(68.1)掉落的眼睛(68.11)发射 Maw of the Void 式黑色血激光环
--
-- v10b 变更（v10a 实测修复）：
--   - 本构建没有 MC_POST_NPC_UPDATE（WARN 日志实锤）→ 改用必然存在的 MC_POST_UPDATE
--     （全局后更新，在所有 AI 之后、渲染之前）遍历窗口内 boss 执行
--   - 动画改自管时间轴：每帧 Play(reset) + SetFrame(animT)，AI 插手也改不了帧；
--     Attack01 共 76 帧，播完停在末帧（anm2 游程实证末段 27 帧=张嘴保持）
--   - 定身升级为直接钉死 Position（蓄力起点），比清 Velocity 更硬
--
-- v10a 变更（v10 实测修复）：
--   - 根因：MC_NPC_UPDATE 在 vanilla AI 之前跑，窗口内定身/强制动画被 AI 同帧覆盖
--     → 窗口执行（定身+强制动画+脉冲）移到 AI 之后的 MC_POST_NPC_UPDATE 阶段
--   - 蓄力 3 秒 → 1.5 秒（45 帧）；扇形 120° → 150°（2 秒扫完）
--   - 压制回调加 INIT/UPDATE 回退与注册日志（防本构建枚举缺失静默失效）
--
-- v10 变更（用户需求）：
--   - 原版硫磺火完全保留（不再拦截，检测/动画/伤害原封不动），扫掠改为独立新增攻击
--   - 扫掠触发=空闲计时（默认 8 秒，CFG.sweepIntervalFrames）
--   - 扫掠转速 ×1.5：120° 由 90 帧缩到 60 帧（2 秒）
--   - 扫掠窗口（蓄力+开火共 5 秒）：boss 定身 + 强制播放原版向下喷硫磺火的张嘴动画
--     （anm2 实证=Attack01：body 层三段长静止保持；Attack02/Alt01/02 为喷弹幕速动），
--     并压制 boss 的其他原版攻击（窗口内的 tears/projectiles/eye/brimstone 一律移除）；
--     窗口外原版行为零干预
--
-- v9 变更（用户需求：改造 Bloat 本体硫磺火）：
--   - 拦截 Bloat 本体（68.1）的原版硫磺火，替换为自定义扫掠攻击：
--     头部蓄力 3 秒（身体红色脉冲 + 无害细红预警光束实时指向扫掠起始角）
--     → 发射粗硫磺火，3 秒扫过 120° 扇形
--   - 起始角与方向按目标位置：目标在 boss 左侧=从指向目标方向逆时针 60° 起始、顺时针扫；
--     右侧=顺时针 60° 起始、逆时针扫（目标方向始终在扇形中轴）
--   - 硫磺火生成后前 0.33 秒（10 帧）无伤害
--   - ⚠ 帧率修正：游戏逻辑 30 FPS（原版 Maw 圈 timeout=58≈2 秒实证），此前按 60fps 标注
--     （如 cooldown 180 帧实为 6 秒），本次全部参数改为真实秒数
--
-- v8 变更（用户需求）：
--   - proximity 触发改为"起引信"：玩家进圈后延迟 0.1 秒（windupFrames=6帧）才发环，不再立即
--   - detectRadius 80 → 90
--
-- v7 变更（用户需求）：
--   - 新增 proximity 触发模式：玩家中心进入以眼睛为圆心、半径 80 的检测圈内就发环，冷却 3 秒
--   - CFG.triggerMode 可切回 "timer"（旧的固定间隔模式）
--
-- v6 变更：
--   - 眼睛发环时播放原版 Maw of the Void 音效（SoundEffect.SOUND_MAW_OF_VOID = 426，IsaacDocs 枚举查证）
--
-- v5 变更（回退请求）：
--   - 行为回退到 v3 = 原版校准版：radius 80、寿命 58 帧、线性收缩 80→0、旋转驱动 3°/帧
--   - 新增 ringlife 曲线日志：真 Maw 圈与本 mod 的环每 10 帧记一次半径（src=vanilla/mod），
--     实测对比两者收缩曲线是否一致；此日志不影响任何游戏行为
--
-- v4 变更（用户需求）：
--   - 环改为两段式：0.5 秒从 0 增大到 radius，再 1 秒从 radius 收缩到 0（总寿命 = grow+shrink = 88 帧）
--
-- v3 变更（照抄原版真 Maw 圈参数；日志实测 v=1 st=3 radius=80 timeout=58 shrink=false rotSpd=0 actRot=false）：
--   - radius 110→80、timeout 120→58（原版圈存活约 1 秒）
--   - 原版引擎旋转参数全 0（转的观感来自贴图动画）；spawn 的副本贴图动画不明显，
--     故保留 SetActiveRotation 驱动，CFG.rotationSpd = 0 可还原纯原版无旋转
--
-- v2.1 变更（实测：收缩✓ 旋转✓ 掉血✓，核心功能闭环）：
--   - 新增 CFG.halfHpOnly：true = 只在 Bloat 半血后发环（最初设想）；false = 眼睛全程发环（当前实测行为）
--     （实测修正：眼睛从战斗一开始就会被 Bloat 放出来，不是半血专属）
--
-- v2 变更：
--   - 收缩改为本 mod 手动驱动：每帧 Radius = r0 * (1 - age/timeout)，并关掉引擎 Shrink 防叠加
--   - 旋转用引擎 SetActiveRotation
--   - 激光诊断日志扩充 Rotation* 字段，供下次用 g c399 放真 Maw 圈照抄全套参数
--
-- 路线：Maw 黑圈 = 原版实体 ENTITY_LASER + LaserVariant.THICK_RED(1) + LaserSubType.LASER_SUBTYPE_RING(3)
-- 已实测：环出现、环心跟随眼睛。
--
-- 诊断日志标签：[bloateye]
-- 日志文件：C:\Users\yang\Documents\My Games\Binding of Isaac Repentance+\log.txt
-- ⚠ 每次启动游戏 log.txt 会被重写 —— 测完先把要留的行拷出来再重启。
--
-- 测试控制台：
--   spawn 68.1    生成 Bloat 本体，打到半血出眼睛（spawn 68.11 直出的眼睛会立即死亡，不能用）
--   g c399        拿 Maw of the Void 放一发真圈，日志会记下原版全套参数用于校准

local mod = RegisterMod("Bloat Eye Maw Ring", 1)

local EYE_TYPE, EYE_VARIANT = 68, 11
local BODY_VARIANT = 1   -- Bloat 本体（68.1.0 普通 / 68.1.1 绿变异）
local enforceFallback = true  -- MC_POST_NPC_UPDATE 缺失时，窗口执行降级到 NPC_UPDATE（会被 AI 部分覆盖）

-- 可调参数 ------------------------------------------------------------
local CFG = {
    -- ⚠ 游戏逻辑 30 FPS：1 秒 = 30 帧（v9 修正）
    graceFrames    = 30,   -- 眼睛出生后的安全期（30帧=1秒）
    triggerMode    = "proximity", -- "proximity"=玩家进检测圈才发环；"timer"=固定间隔（旧行为）
    detectRadius   = 90,   -- 检测圈半径（像素），v8 调至 90（黑圈起始半径 80）
    windupFrames   = 3,    -- 起引信延迟：玩家进圈后等 3帧=0.1秒 再发环
    cooldownFrames = 90,   -- 发环冷却（90帧=3秒，两种模式共用）
    intervalFrames = 150,  -- [仅 timer 模式] 发射间隔（150帧=5秒）
    damage         = 2,    -- 碰撞伤害：2 = 一整颗红心（原版敌方硫磺火同款），1 = 半颗
    timeout        = 58,   -- 激光环存活时长（原版真圈实测 58 帧 ≈ 2 秒@30fps），半径线性收缩到 0
    radius         = 80,   -- 环起始半径（像素，原版真圈实测 80）
    rotationSpd    = 3,    -- 旋转角速度（度/帧，3≈2秒转一圈）；0 = 关闭驱动还原纯原版（原版引擎旋转参数为 0）
    -- Bloat 本体扫掠攻击（v10：独立新增攻击，原版硫磺火不再被拦截）
    sweepChargeFrames = 45,   -- 蓄力时长（45帧=1.5秒）：红脉冲 + 预警光束
    sweepFireFrames   = 60,   -- 扫掠时长（60帧=2秒）扫完 120°（v10：转速×1.5）
    sweepArcDegrees   = 150,  -- 扇形总角度（目标方向=扇形中轴，±75°；2 秒扫完）
    sweepGraceFrames  = 10,   -- 硫磺火生成后前 10帧≈0.33秒 无伤害
    sweepDamage       = 2,    -- 扫掠碰撞伤害（2=一整颗红心）
    sweepIntervalFrames = 240,-- 扫掠间隔（240帧=8秒，从上次扫掠结束起算）
    sweepAnim         = "Attack01", -- 扫掠窗口强制播放的动画（anm2 实证=向下喷硫磺火的张嘴动画）
    sweepAnimFrames   = 76,   -- Attack01 总帧数（anm2 实测），播完停末帧=保持张嘴
    halfHpOnly     = false,-- true = 只在 Bloat 半血后发环（最初设想）；false = 全程发环（实测默认）
    logEyeStates   = true, -- 打印眼睛 State 变化（供后续对齐原版攻击节奏）
    logLasers      = true, -- 打印场上激光参数（供照抄原版 Maw 参数）
}

local RING_VARIANT = (LaserVariant and LaserVariant.THICK_RED) or 1
local RING_SUBTYPE = (LaserSubType and LaserSubType.LASER_SUBTYPE_RING) or 3

local function log(fmt, ...)
    Isaac.DebugString("[bloateye] " .. string.format(fmt, ...))
end

local function shootRing(eye)
    local laser = Isaac.Spawn(
        EntityType.ENTITY_LASER,
        RING_VARIANT,
        RING_SUBTYPE,
        eye.Position, Vector.Zero, eye
    ):ToLaser()
    if not laser then
        log("ERROR: laser spawn failed")
        return
    end
    laser.Parent = eye
    laser.CollisionDamage = CFG.damage
    laser.Timeout = CFG.timeout
    laser:SetTimeout(CFG.timeout)
    laser.Radius = CFG.radius
    laser.Shrink = false            -- 收缩由本 mod 手动驱动，防止与引擎逻辑叠加
    laser:GetData().isEyeRing = true
    -- 原版引擎旋转参数全 0（转的观感来自贴图动画）；副本贴图动画不明显，这里主动驱动，
    -- rotationSpd = 0 时跳过 = 纯原版行为
    if CFG.rotationSpd > 0 then
        laser:SetActiveRotation(0, 0, CFG.rotationSpd, false)
    end
    -- 原版 Maw of the Void 专用发射音效（volume=1, frameDelay=0, loop=false, pitch=1）
    SFXManager():Play(SoundEffect.SOUND_MAW_OF_VOID, 1, 0, false, 1)
    log("ring spawned eye_seed=%d pos=(%.0f,%.0f) radius=%.0f spd=%.1f",
        eye.InitSeed, eye.Position.X, eye.Position.Y, CFG.radius, CFG.rotationSpd)
end

-- halfHpOnly 用：房里是否有活着的 Bloat（Type 68 里排除眼睛的 NPC）且血量 ≤50%
local function bloatInPhase2()
    for _, ent in ipairs(Isaac.GetRoomEntities()) do
        if ent.Type == EYE_TYPE and ent.Variant ~= EYE_VARIANT then
            local npc = ent:ToNPC()
            if npc and npc:IsActiveEnemy() and npc.HitPoints > 0 then
                return npc.HitPoints <= npc.MaxHitPoints * 0.5
            end
        end
    end
    return false
end

-- proximity 模式：任意玩家中心进入以眼睛为圆心的检测圈 → true
local function playerInDetectRange(eye)
    for i = 0, Game():GetNumPlayers() - 1 do
        local p = Isaac.GetPlayer(i)
        if p and (p.Position - eye.Position):Length() <= CFG.detectRadius then
            return true
        end
    end
    return false
end

-- ============ Bloat 本体硫磺火扫掠（v9） ============

local HEAD_OFFSET = Vector(0, -14)  -- 激光起点相对 boss 中心的偏移（头部位置）

local function nearestPlayer(ent)    local best, bestDist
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

-- 扫掠瞄准：返回 起始角, 方向（+1=屏幕顺时针 / -1=逆时针）-- 目标在 boss 左侧：从指向目标方向逆时针 60° 起始、顺时针扫 120°（目标方向=扇形中轴）
-- 目标在 boss 右侧：从指向目标方向顺时针 60° 起始、逆时针扫 120°
-- 角度约定：Isaac 角度 0°=右、正方向=屏幕顺时针，故"逆时针 60°"=角度减 60
local function sweepAim(boss)
    local p = nearestPlayer(boss)
    if not p then return nil end
    local a = (p.Position - boss.Position):GetAngleDegrees()
    if p.Position.X < boss.Position.X then
        return a - CFG.sweepArcDegrees / 2, 1
    end
    return a + CFG.sweepArcDegrees / 2, -1
end

local function startCharge(boss)
    local d = boss:GetData()
    d.sweepState = "charge"
    d.sweepT = CFG.sweepChargeFrames
    d.animT = 0
    d.frozenPos = Vector(boss.Position.X, boss.Position.Y)  -- 钉死起点（拷贝向量）
    -- 预警光束：无害细红线，蓄力期间实时指向扫掠起始角
    local a0 = sweepAim(boss)
    if a0 then
        local aim = EntityLaser.ShootAngle(
            LaserVariant.THIN_RED, boss.Position, a0,
            CFG.sweepChargeFrames + 10, HEAD_OFFSET, boss)
        aim.Parent = boss
        aim.CollisionDamage = 0
        aim:GetData().isAim = true
        d.aimLaser = aim
    end
    log("sweep charge start boss_seed=%d frames=%d", boss.InitSeed, CFG.sweepChargeFrames)
end

local function fireSweep(boss)
    local d = boss:GetData()
    if d.aimLaser then
        d.aimLaser:Remove()
        d.aimLaser = nil
    end
    local a0, dir = sweepAim(boss)
    if not a0 then
        d.sweepState = nil
        return
    end
    local laser = EntityLaser.ShootAngle(
        RING_VARIANT, boss.Position, a0,
        CFG.sweepFireFrames, HEAD_OFFSET, boss)
    laser.Parent = boss
    laser.CollisionDamage = 0  -- 前 sweepGraceFrames 帧无伤害（POST_LASER_UPDATE 按帧放开）
    local ld = laser:GetData()
    ld.isSweep = true
    ld.startAngle = a0
    ld.dir = dir
    SFXManager():Play(SoundEffect.SOUND_BLOOD_LASER, 1, 0, false, 1)
    log("sweep fired a0=%.1f dir=%d arc=%d", a0, dir, CFG.sweepArcDegrees)
end

-- 扫掠窗口执行：钉死位置 + 自管时间轴播放张嘴动画 + 蓄力脉冲
-- ⚠ 必须在 AI 之后的阶段执行（本构建无 MC_POST_NPC_UPDATE，用 MC_POST_UPDATE 全局后更新）；
--   动画每帧 Play(reset)+SetFrame(animT)——不跟 AI 抢动画状态，AI 插手也改不了帧
local function sweepEnforce(npc)
    local d = npc:GetData()
    if not d.sweepState then return end
    if d.frozenPos then
        npc.Position = d.frozenPos
    end
    npc.Velocity = Vector(0, 0)
    local spr = npc:GetSprite()
    spr:Play(CFG.sweepAnim, true)
    d.animT = math.min((d.animT or 0) + 1, CFG.sweepAnimFrames - 1)
    spr:SetFrame(math.floor(d.animT))
    if d.sweepState == "charge" then
        local pulse = 0.5 + 0.5 * math.sin(npc.FrameCount * 0.4)
        npc:SetColor(Color(1, 0.35, 0.35, 1, 0.45 + 0.35 * pulse, 0, 0), 2, 1, true, false)
    end
end

if ModCallbacks.MC_POST_UPDATE then
    enforceFallback = false
    mod:AddCallback(ModCallbacks.MC_POST_UPDATE, function(_)
        for _, ent in ipairs(Isaac.FindByType(EYE_TYPE, BODY_VARIANT, -1)) do
            local boss = ent:ToNPC()
            if boss then
                sweepEnforce(boss)
            end
        end
    end)
    log("window enforce via MC_POST_UPDATE (after-AI)")
else
    log("WARN: MC_POST_UPDATE missing -> enforce falls back into NPC_UPDATE (pre-AI)")
end
-- 眼睛：出生登记（普通 68.11.0 与绿色 68.11.1 都会进来，SubType 不做硬匹配）
mod:AddCallback(ModCallbacks.MC_POST_NPC_INIT, function(_, npc)
    if npc.Type ~= EYE_TYPE or npc.Variant ~= EYE_VARIANT then return end
    -- 扫掠窗口内 boss 吐眼 → 压制（"期间不进行其他攻击"）
    local src = npc.SpawnerEntity
    if src and src.Type == EYE_TYPE and src.Variant == BODY_VARIANT
       and src:GetData().sweepState then
        npc:Remove()
        return
    end
    local d = npc:GetData()
    d.ringCd = CFG.graceFrames
    d.lastState = npc.State
    log("eye init subtype=%d champion=%d pos=(%.0f,%.0f)",
        npc.SubType, npc:GetChampionColorIdx(), npc.Position.X, npc.Position.Y)
end)

mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, function(_, npc)
    if npc.Type ~= EYE_TYPE then return end
    local d = npc:GetData()

    -- Bloat 本体：独立扫掠攻击（原版硫磺火零干预，扫掠是新增动作）
    if npc.Variant == BODY_VARIANT then
        if d.sweepState then
            if enforceFallback then
                -- 降级路径：POST 钩子缺失时在 AI 前执行（会被 AI 同帧部分覆盖）
                sweepEnforce(npc)
            end
            d.sweepT = d.sweepT - 1
            if d.sweepState == "charge" then
                local a0 = sweepAim(npc)
                if a0 and d.aimLaser then
                    d.aimLaser.AngleDegrees = a0
                end
                if d.sweepT <= 0 then
                    d.sweepState = "fire"
                    d.sweepT = CFG.sweepFireFrames
                    fireSweep(npc)
                end
            elseif d.sweepT <= 0 then
                d.sweepState = nil
            end
        else
            d.sweepIdle = (d.sweepIdle or CFG.sweepIntervalFrames) - 1
            if d.sweepIdle <= 0 and nearestPlayer(npc) then
                d.sweepIdle = CFG.sweepIntervalFrames
                startCharge(npc)
            end
        end
        return
    end

    if npc.Variant ~= EYE_VARIANT then return end

    if CFG.logEyeStates and npc.State ~= d.lastState then
        log("eye state %s -> %d (frame %d)", tostring(d.lastState), npc.State, npc.FrameCount)
        d.lastState = npc.State
    end

    if CFG.triggerMode == "timer" then
        d.ringCd = (d.ringCd or CFG.graceFrames) + 1
        if d.ringCd >= CFG.intervalFrames then
            -- 半血门未开时不重置计时：一旦 Bloat 掉到半血，下一帧立即补发
            if (not CFG.halfHpOnly) or bloatInPhase2() then
                d.ringCd = 0
                shootRing(npc)
            end
        end
    else
        -- proximity 模式：玩家进圈 → 起引信 windupFrames 后发环（引信期间不再检测）
        if d.fuse and d.fuse > 0 then
            d.fuse = d.fuse - 1
            if d.fuse == 0 then
                d.ringCd = CFG.cooldownFrames
                shootRing(npc)
            end
        else
            d.ringCd = (d.ringCd or CFG.graceFrames) - 1
            if d.ringCd <= 0 and ((not CFG.halfHpOnly) or bloatInPhase2())
               and playerInDetectRange(npc) then
                d.fuse = CFG.windupFrames
            end
        end
    end
end)-- 扫掠窗口内压制 Bloat 本体的其他原版攻击（喷弹幕等）
local function suppressWindowAttack(ent)
    local src = ent.SpawnerEntity
    if src and src.Type == EYE_TYPE and src.Variant == BODY_VARIANT
       and src:GetData().sweepState then
        ent.CollisionDamage = 0
        ent:Remove()
    end
end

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

-- 激光更新：① 粗红环（真 Maw 圈 + 我们的环）统一计龄，我们的环手动收缩、
--            两者的寿命曲线每 10 帧记一次日志 ② 通用参数记录（每条只记一次，
--            包含玩家 g c399 放出的真 Maw 圈 —— 那行日志就是校准用的"标准答案"）
mod:AddCallback(ModCallbacks.MC_POST_LASER_UPDATE, function(_, laser)
    local d = laser:GetData()

    -- 扫掠窗口内：压制 boss 的原版硫磺火（窗口外原版零干预）
    if not d.isSweep and not d.isAim then
        local src = laser.SpawnerEntity or laser.Parent
        if src and src.Type == EYE_TYPE and src.Variant == BODY_VARIANT
           and src:GetData().sweepState then
            laser.CollisionDamage = 0
            laser:Remove()
            return
        end
    end

    -- 扫掠硫磺火：逐帧驱动角度（SetAngleDegrees 为权威，SetActiveRotation 兜底换算）
    -- 前 sweepGraceFrames 帧无伤害，之后放开到 sweepDamage
    if d.isSweep then
        d.age = (d.age or 0) + 1
        local t = math.min(d.age / CFG.sweepFireFrames, 1)
        local target = d.startAngle + d.dir * CFG.sweepArcDegrees * t
        laser.AngleDegrees = target
        laser:SetActiveRotation(0, target,
            d.dir * CFG.sweepArcDegrees / CFG.sweepFireFrames, false)
        laser.CollisionDamage = (d.age > CFG.sweepGraceFrames) and CFG.sweepDamage or 0
        if d.age == CFG.sweepGraceFrames then
            log("sweep damage on (age=%d angle=%.1f)", d.age, target)
        end
    end

    if laser.Variant == RING_VARIANT and laser.SubType == RING_SUBTYPE then
        d.age = (d.age or 0) + 1

        if d.isEyeRing then
            -- 手动收缩：radius → 0 线性（原版引擎对 NPC parent 的副本不自动收缩）
            local t = d.age / CFG.timeout
            if t < 1 then
                laser.Radius = CFG.radius * (1 - t)
            end
            if d.age == 2 then
                -- 出生第 2 帧回读一次，确认 SetActiveRotation 是否真的生效
                log("ring t=2 radius=%.1f activeRot=%s", laser.Radius, tostring(laser.IsActiveRotating))
            end
        end

        if CFG.logLasers and d.age % 10 == 0 then
            log("ringlife src=%s age=%d radius=%.1f timeoutLeft=%s",
                d.isEyeRing and "mod" or "vanilla", d.age, laser.Radius or -1, tostring(laser.Timeout))
        end
    end

    if CFG.logLasers and not d.logged then
        d.logged = true
        local parentDesc = "nil"
        if laser.Parent then
            parentDesc = string.format("%d.%d", laser.Parent.Type, laser.Parent.Variant or 0)
        end
        log("laser v=%d st=%d radius=%.1f timeout=%s shrink=%s dmg=%.1f parent=%s rotSpd=%s rotDeg=%s actRot=%s",
            laser.Variant, laser.SubType, laser.Radius or -1,
            tostring(laser.Timeout), tostring(laser.Shrink),
            laser.CollisionDamage, parentDesc,
            tostring(laser.RotationSpd), tostring(laser.RotationDegrees), tostring(laser.IsActiveRotating))
    end
end)

log("loaded (v10a: eye[%s detectR=%d windup=%d cd=%d] | sweep[idle=%d charge=%d fire=%d arc=%d grace=%d dmg=%d anim=%s] | ring[dmg=%d t=%d r=%d] halfHpOnly=%s)",
    CFG.triggerMode, CFG.detectRadius, CFG.windupFrames, CFG.cooldownFrames,
    CFG.sweepIntervalFrames, CFG.sweepChargeFrames, CFG.sweepFireFrames, CFG.sweepArcDegrees,
    CFG.sweepGraceFrames, CFG.sweepDamage, CFG.sweepAnim,
    CFG.damage, CFG.timeout, CFG.radius, tostring(CFG.halfHpOnly))
