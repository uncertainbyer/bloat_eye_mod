-- Bloat Eye Maw Ring — 充血怪(68.1)掉出的眼睛(68.11)发射 Maw of the Void 式黑色血激光环
--
-- v1.1.0（拆分版）：本 mod **只负责"眼睛发黑圈"**。
--   Bloat 本体的扫掠硫磺火已拆到独立 mod `bloat_brimstone_sweep`，两者互不依赖、可单独启用。
--   拆分时逻辑一行未改，行为等同合并版 v8/v11 里的眼睛部分：
--     - 玩家中心进 90px 检测圈 → 0.1 秒引信（3 帧）→ 发原版 Maw 黑圈
--     - 黑圈：半径 80、58 帧线性收缩、3°/帧旋转、伤害 2（一颗红心）
--     - 冷却 3 秒；出生宽限 1 秒；halfHpOnly=false 全程发环
--
-- 路线：Maw 黑圈 = 原版实体 ENTITY_LASER + LaserVariant.THICK_RED(1) + LaserSubType.LASER_SUBTYPE_RING(3)
-- 已实测：环出现、环心跟随眼睛、收缩曲线与真 Maw 圈一致。
--
-- 诊断日志标签：[bloateye]
-- 日志文件：C:\Users\yang\Documents\My Games\Binding of Isaac Repentance+\log.txt
--   （每次启动游戏会被重写 → 测完先别重启，或跑 python tools/save_log.py 快照）
--
-- 测试控制台：
--   spawn 68.1    生成 Bloat 本体，打到半血出眼睛（spawn 68.11 直出的眼睛会立即死亡，不能用）
--   g c399        拿 Maw of the Void 放一发真圈，日志会记下原版全套参数用于校准

local mod = RegisterMod("Bloat Eye Maw Ring", 1)

local EYE_TYPE, EYE_VARIANT = 68, 11

-- 可调参数 ------------------------------------------------------------
local CFG = {
    -- ⚠ 游戏逻辑 30 FPS：1 秒 = 30 帧
    graceFrames    = 30,   -- 眼睛出生后的安全期（30帧=1秒）
    triggerMode    = "proximity", -- "proximity"=玩家进检测圈才发环；"timer"=固定间隔（旧行为）
    detectRadius   = 90,   -- 检测圈半径（像素），v8 调至 90（黑圈起始半径 80）
    windupFrames   = 3,    -- 起引信延迟：玩家进圈后等 3帧=0.1秒 再发环
    cooldownFrames = 90,   -- 发环冷却（90帧=3秒，两种模式共用）
    intervalFrames = 150,  -- [仅 timer 模式] 发射间隔（150帧=5秒）
    damage         = 2,    -- 碰撞伤害：2 = 一整颗红心（原版敌方硫磺火同款），1 = 半颗
    timeout        = 58,   -- 激光环存活时长（原版真圈实测 58 帧 ≈ 2 秒@30fps），半径线性收缩到 0
    radius         = 80,   -- 环起始半径（像素，原版真圈实测 80）
    rotationSpd    = 3,    -- 旋转角速度（度/帧，3≈2秒转一圈）；0 = 关闭驱动还原纯原版
    halfHpOnly     = false,-- true = 只在 Bloat 半血后发环（最初设想）；false = 全程发环（实测默认）
    logEyeStates   = true, -- 打印眼睛 State 变化（供后续对齐原版攻击节奏）
    logLasers      = true, -- 打印环参数/收缩曲线（供照抄原版 Maw 参数）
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

-- 激光更新：本 mod 的环统一计龄 + 手动收缩 + 每 10 帧记一次寿命曲线
-- 只处理 d.isEyeRing 的激光，不碰任何别的激光（与 bloat_brimstone_sweep 完全解耦）
mod:AddCallback(ModCallbacks.MC_POST_LASER_UPDATE, function(_, laser)
    local d = laser:GetData()
    if not d.isEyeRing then return end

    d.age = (d.age or 0) + 1

    -- 手动收缩：radius → 0 线性（原版引擎对 NPC parent 的副本不自动收缩）
    local t = d.age / CFG.timeout
    if t < 1 then
        laser.Radius = CFG.radius * (1 - t)
    end
    if d.age == 2 then
        -- 出生第 2 帧回读一次，确认 SetActiveRotation 是否真的生效
        log("ring t=2 radius=%.1f activeRot=%s", laser.Radius, tostring(laser.IsActiveRotating))
    end
    if CFG.logLasers and d.age % 10 == 0 then
        log("ringlife age=%d radius=%.1f timeoutLeft=%s",
            d.age, laser.Radius or -1, tostring(laser.Timeout))
    end
end)

log("loaded (bloat_eye_maw_ring v1.1.0 eye-only: trigger=%s detectR=%d windup=%d cd=%d dmg=%d timeout=%d radius=%d halfHpOnly=%s)",
    CFG.triggerMode, CFG.detectRadius, CFG.windupFrames, CFG.cooldownFrames,
    CFG.damage, CFG.timeout, CFG.radius, tostring(CFG.halfHpOnly))
