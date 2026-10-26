-- Bloat Eye Maw Ring — 充血怪(68.1)掉落的眼睛(68.11)发射 Maw of the Void 式黑色血激光环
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

-- 可调参数 ------------------------------------------------------------
local CFG = {
    graceFrames    = 60,   -- 眼睛出生后的安全期（60帧=1秒）
    triggerMode    = "proximity", -- "proximity"=玩家进检测圈才发环；"timer"=固定间隔（旧行为）
    detectRadius   = 90,   -- 检测圈半径（像素），v8 调至 90（黑圈起始半径 80）
    windupFrames   = 6,    -- 起引信延迟：玩家进圈后等 6帧=0.1秒 再发环
    cooldownFrames = 180,  -- 发环冷却（180帧=3秒，两种模式共用）
    intervalFrames = 300,  -- [仅 timer 模式] 发射间隔（300帧=5秒）
    damage         = 2,    -- 碰撞伤害：2 = 一整颗红心（原版敌方硫磺火同款），1 = 半颗
    timeout        = 58,   -- 激光环存活时长（原版真圈实测 58 帧 ≈ 1 秒），半径线性收缩到 0
    radius         = 80,   -- 环起始半径（像素，原版真圈实测 80）
    rotationSpd    = 3,    -- 旋转角速度（度/帧，3≈2秒转一圈）；0 = 关闭驱动还原纯原版（原版引擎旋转参数为 0）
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

-- 眼睛：出生登记（普通 68.11.0 与绿色 68.11.1 都会进来，SubType 不做硬匹配）
mod:AddCallback(ModCallbacks.MC_POST_NPC_INIT, function(_, npc)
    if npc.Type ~= EYE_TYPE or npc.Variant ~= EYE_VARIANT then return end
    local d = npc:GetData()
    d.ringCd = CFG.graceFrames
    d.lastState = npc.State
    log("eye init subtype=%d champion=%d pos=(%.0f,%.0f)",
        npc.SubType, npc:GetChampionColorIdx(), npc.Position.X, npc.Position.Y)
end)

mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, function(_, npc)
    if npc.Type ~= EYE_TYPE or npc.Variant ~= EYE_VARIANT then return end
    local d = npc:GetData()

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
end)

-- 激光更新：① 粗红环（真 Maw 圈 + 我们的环）统一计龄，我们的环手动收缩、
--            两者的寿命曲线每 10 帧记一次日志 ② 通用参数记录（每条只记一次，
--            包含玩家 g c399 放出的真 Maw 圈 —— 那行日志就是校准用的"标准答案"）
mod:AddCallback(ModCallbacks.MC_POST_LASER_UPDATE, function(_, laser)
    local d = laser:GetData()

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

log("loaded (v8: mode=%s, detectR=%d, windup=%d, cooldown=%d, damage=%d, timeout=%d, radius=%d, rotSpd=%.1f, halfHpOnly=%s)",
    CFG.triggerMode, CFG.detectRadius, CFG.windupFrames, CFG.cooldownFrames, CFG.damage,
    CFG.timeout, CFG.radius, CFG.rotationSpd, tostring(CFG.halfHpOnly))
