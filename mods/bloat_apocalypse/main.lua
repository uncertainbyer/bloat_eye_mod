-- Bloat Apocalypse — 终极 Boss（第三个独立 mod，M1 骨架 v0.1.0）
--
-- 定位：与 bloat_eye_maw_ring（眼睛）/ bloat_brimstone_sweep（扫掠）**完全解耦**的第三个 mod，
-- 实现"充血怪神格化"终极 boss 的阶段 2（Bloat 单体狂暴版，~7.5k 血）。
-- 方案全文见 PLAN_bloat_final_boss.md；接手清单见 HANDOFF.md §八/§九。
--
-- ⚠ **与 bloat_brimstone_sweep 冲突**：两者都接管 68.1（Bloat 本体）的定时攻击窗口。
--   实测本 mod 时必须先在游戏内 Mods 菜单**取消勾选 Bloat Brimstone Sweep**，
--   否则两套窗口互抢 Position / 动画 / 激光清扫，日志也会混在一起。
--   眼睛 mod（68.11）与本 mod 零耦合，可同时启用。
--
-- ============ M1 骨架范围（v0.1.0） ============
--   1. 从 bloat_brimstone_sweep v1.3.3 **复制**（非引用）全部已验证的基础设施：
--      CFG 头部 / isBloatBody / bossOwner / killBossLaser / purgeBossLasers /
--      触发门槛四件套（animBlocked / bossHasLaser / stateBlocked / sweepGate）/
--      startCharge / sweepEnforce / suppressWindowAttack /
--      renderAimLine / renderChargeOverlay / POST_UPDATE 清扫 / POST_LASER_UPDATE 驱动。
--      这些模块的实测结论（颜色在渲染管线里、预警线脱钩、alpha 归零防闪帧等）见
--      HANDOFF.md §三·补八 与 sweep main.lua 头部注释，此处不再重复论证。
--   2. 第一里程碑：**死亡射线扫掠** —— N 条 THICK_RED 激光在同一段危险扇形
--      （总宽度 sweepArcDegrees，位置由 sweepAimOffset 侧偏）内**同向接力扫**，
--      相邻两条起点相差 sweepBeamGapDeg（泰拉瑞亚月亮领主"幻影死亡射线"的观感）。
--      v0.1.0 取 arc=180 + 反向对扫：两条束共用正对玩家的 180° 半平面、在玩家方向交汇，
--      再叠加 MaxDistance=0（横贯全房、绕不过束尾）与 3°/帧 → 实测「完全躲不掉」（m00256）。
--      v0.1.0-m1.1 改 arc=110° + offset=15° + 限长 480 + fire 85 帧（"躲得掉"的第一刀）。
--      v0.1.0-m1.2 改同向接力扫 + 锁定 axis + N 条预警线 + 引擎层伤害拦截（见下 CHANGELOG）。
--   3. 血量 / 节奏全部收敛成 CFG 常量。骨架期**不接管血量**
--      （CFG.applyHealthOverride=false），需要 7.5k 时把它翻成 true 即可。
--
-- ============ CHANGELOG ============
-- v0.1.0-m1.2（2026-10-31，修 m00869 反馈：预警线仍伤人 + 双束相向夹击躲不掉）
--   缺陷③「蓄力期被红线扫到掉血」—— m1.1 的 holdAimLaser 治不了
--     根因：**时序**。引擎在 Laser:Update 内部结算碰撞伤害，而 MC_POST_LASER_UPDATE 在其之后
--           才触发 → 我们每帧补写的 CollisionDamage=0 只能对下一帧生效，生成当帧必漏一次。
--           现有三处钉法（startCharge / NPC_UPDATE / POST_LASER_UPDATE ③）都逃不出这个时序。
--     修法：(A) 新增 MC_ENTITY_TAKE_DMG 拦截 —— 受击者是玩家、且伤害来源是打过 isAim 记号的
--           激光 → return false。这是唯一位于碰撞结算点**之前**的钩子；只拦预警线，
--           开火束（isSweep，sweepDamage）完全不受影响。
--   缺陷④「两条激光从红线两边收束到中间，红线一直跟着玩家，不可能躲开」
--     根因：sweepSpecs 里 #1 顺时针、#2 逆时针，交汇点固定落在 axis+offset = 正对玩家处；
--           再叠加 axis 每帧重算（预警线永远指着玩家）→ 两侧同时逼近，往哪边都是迎着一条束。
--     修法：(B) startCharge 里锁定 d.aimAxis，蓄力期不再重算、fireSweep 沿用 → 45 帧静态预判；
--           (C) sweepSpecs 改**同向接力扫**（dir 全 +1，起点间隔 sweepBeamGapDeg），
--               每条只扫 arc-gap，N 条并集宽度仍 = arc，任一侧被扫过后即安全；
--           (D) 预警线由 1 条改成 N 条，画在每条束真实的 start 角度上（不再实时瞄玩家）；
--           (E) 新增 CFG.sweepBeamGapDeg = 45。
--     几何（n=2, arc=110, gap=45, offset=15）：#1 [axis-40°, axis+25°] 扫 65°、
--           #2 [axis+5°, axis+70°] 扫 65°，并集仍是 110°；束速 65/85 ≈ 0.76°/帧，
--           240px 处切向 ≈ 3.2px/帧 < 玩家 ≈ 6px/帧。
-- v0.1.0-m1.1（2026-10-30，修 m00256 反馈的两个手感缺陷）
--   缺陷①「刚开始的预警线也有伤害」
--     根因：预警线 THIN_RED 的 CollisionDamage=0 原来只在 startCharge 生成那一帧写一次。
--           POST_LASER_UPDATE ① 分支用 `not d.isAim` 明确排除预警线、② 分支只处理 isSweep
--           → 第二帧起引擎逐帧恢复默认伤害，玩家碰红线掉血。
--     修法：新增 holdAimLaser()（逐帧钉 CollisionDamage=0 / MaxDistance / clampAngle 后的角度），
--           在三处调用/兜底：startCharge 生成后、MC_NPC_UPDATE charge 分支、
--           MC_POST_LASER_UPDATE 新增 ③ `if d.isAim then` 分支；另加 aimHoldFrames=210 防僵尸红线。
--     ⚠ 父 mod bloat_brimstone_sweep/main.lua 有同一 bug（373 行设 0、655/665 只管 isSweep），
--       属红线范围，本次**不动**。
--   缺陷②「这个激光躲不掉」
--     根因（重算后的准确版本，三条叠加）：(a) arc=180 时两条束共用的是**正对玩家的 180° 半平面**
--           （不是"铺满 360°"，之前那版注释写错了）—— 安全区只在 boss 背后，
--           而过去必须横穿一条束；(b) MaxDistance=0（实测 maxdist=0.0）束横贯全房，绕不过束尾；
--           (c) 180/60=3°/帧，在 240px 距离切向 ≈12.6px/帧 > 玩家 ≈6px/帧，穿不过束。
--     修法：arc 180→110（危险扇形只剩 110°）+ 新增 sweepAimOffset=15（扇形整体侧偏，交汇点不再正对玩家）
--           新增 sweepBeamMaxDistance=480（束尾之外是真实安全区）；sweepFireFrames 60→85
--           （角速度 ≈1.29°/帧，切向 ≈5.4px/帧 < 玩家 ≈6px/帧，玩家第一次能跑赢束）。
--
-- ============ 尚未实现（后续逐个加，每加一个实测一次，见 HANDOFF §九） ============
--   向心环爆（复用眼睛 mod 的黑圈代码反向用）/ 幻影矢轮射（tear + 按玩家速度预判提前量）/
--   68.11 小眼骚扰（定时 spawn 2 只、限时存活）/ 66%·33% 两档（overlay 换色 绿→暗红→白热 + 每档加一轮攻击）。
--
-- 诊断日志标签：[bloatapo]（带 [bloat 前缀，tools/save_log.py 会自动收录）
-- 日志：C:\Users\yang\Documents\My Games\Binding of Isaac Repentance+\log.txt
-- 引擎事实：游戏逻辑 30 FPS（1 秒 = 30 帧）

local mod = RegisterMod("Bloat Apocalypse", 1)

local BOSS_TYPE, BODY_VARIANT = 68, 1
local EYE_VARIANT = 11              -- 只用于"窗口内压制吐眼"
local PEEP_VARIANT = 0              -- M1.5 序章形态（68.0 = Peep；Bloat = 68.1，同一家族——
                                    -- entities2.xml: 068.000_Peep.anm2 / 068.001_The Bloat.anm2）
local enforceFallback = true

-- 可调参数 ------------------------------------------------------------
-- M1 校准期**只调数值不改结构**（HANDOFF §九 红线）
local CFG = {
    -- ---- 血量（骨架期默认不接管，见 applyHealthOverride）----
    bossMaxHp             = 7500,   -- M1 目标总血（PLAN §四·补 决策 ②：接近 Hush 量级）
    applyHealthOverride   = false,  -- 骨架期 false：保持原版血量，方便快速跑完测试循环

    -- ---- M1.5 双形态序章 ----
    dualFormEnabled       = true,   -- Peep(68.0) 序章 → 换体 Bloat(68.1)；false = 只出 Bloat（现状）
    peepFormHp            = 3500,   -- Peep 序章血量（PLAN §四·补 决策 ②：3.5k）
    formEyeFrames         = 45,     -- 换体演出：眼睛弹出后在场的帧数（45帧=1.5秒）

    -- ---- m1.29：Peep 技能——天降血雨（替换定时吐根酊抛射；peepLobEnabled=false 已关，可切回） ----
    peepRainEnabled       = true,   -- 天降血雨：5 发爆炸泪弹从天而降砸向玩家
    peepRainDrops         = 5,      -- 每轮滴数
    peepRainScatter       = 60,     -- 落点散布半径（px，围绕玩家）
    peepRainHeight        = 260,    -- 首滴高度（px，Z 轴）；相邻滴 +Step → 落地时差约 6 帧
    peepRainHeightStep    = 90,     -- 相邻滴的高度差
    peepRainAccel         = 0.4,    -- 下落加速度
    peepRainDamage        = 2,      -- 爆炸伤害

    -- ---- M1.5：Peep 阶段技能（m1.28） ----
    peepShockEnabled      = true,   -- Peep 跳跃落地 → 冲击环（复用环爆驱动）
    peepRingMaxRadius     = 180,    -- Peep 冲击环最大半径（Bloat 260，小一圈）
    peepLobEnabled        = false,  -- m1.31：已被天降血雨替换（血雨 elseif 依赖此值为 false）；true 可切回
    peepLobInterval       = 150,    -- 抛射间隔（150帧=5秒）
    peepLobCount          = 3,      -- 每轮弹数（±10° 小扇形）
    peepLobSpreadDeg      = 10,     -- 扇形半张角
    peepLobSpeed          = 6,      -- 水平速度（px/帧）
    peepLobUp             = -8,     -- 上抛初速（配 Accel：飞行 ≈53 帧 ≈320px）
    peepLobAccel          = 0.3,    -- 下落加速度
    peepLobDamage         = 2,      -- 触碰/爆炸伤害
    eyeShooterEnabled     = true,   -- m1.26：Peep 召唤眼（68.10.x）会朝玩家吐泪弹
    eyeShooterInterval    = 120,    -- m1.31：射击间隔（120帧=4秒；90 实测不好躲）
    eyeShooterSpeed       = 7,      -- m1.26：泪弹速度（px/帧）
    eyeShooterDamage      = 2,      -- m1.26：泪弹伤害
    eyeShooterLaser       = true,   -- m1.30（A 科技眼激光）：射击=THIN_RED 激光；false = 旧泪弹
    eyeShooterLaserFrames = 10,     -- m1.30：激光持续帧数（10帧≈0.33秒闪光，静态可横向躲）
    eyeShooterWarnFrames  = 20,     -- m1.31：预警激光帧数（20帧≈0.66秒，isAim=无害）

    peepComboEnabled      = true,   -- m1.30（B 三段连招）：血量≤线后跳跃=跳→空中吐环→落地冲击环
    peepComboHpFrac       = 0.5,    -- m1.30：连招触发血量线（0.5 = 一半以下，用户指定）
    peepComboRingCount    = 8,      -- m1.30：空中吐环弹数（均分 360°）
    peepComboRingSpeed    = 6,      -- m1.30：环弹速度（px/帧）
    peepComboRingLobUp    = -3,     -- m1.31：环弹上抛（飞行 ≈40 帧 ≈ 240px = 原 1.5 倍）
    peepComboRingLobAccel = 0.1,    -- m1.31：环弹下落加速度

    bloatFliesEnabled     = true,   -- m1.31（Bloat 换档技能）：召唤攻击苍蝇
    bloatFlyCount         = 2,      -- m1.31：每次换档召唤数
    bloatFlyType          = 3,      -- m1.31：Attack Fly（entities2: 003.043）
    bloatFlyVariant       = 43,     -- m1.31：Attack Fly variant
    -- ---- 攻击节奏 ----
    attackIdleFrames      = 240,    -- 攻击间隔（240帧=8秒，从上一次窗口结束起算）
                                    -- ⚠ M1 校准期预计压到 150（5秒），先保守取 240 便于观察
    -- ---- 接力扫窗口（双束同向） ----
    sweepLaserCount       = 2,      -- 激光条数（2 = 两条接力；预留 N>=3 的扩展）
    -- **整个危险扇形的总宽度**（不是单条束扫过的角度！N 条束的并集 = 这个值，见 sweepSpecs）。
    -- 110 的取法：危险扇形 110° ⇒ 场上恒定有 250° 从未被扫到；扇形以"开火瞬间锁定的玩家方向
    -- +sweepAimOffset"为中心，玩家离近边 40°、离远边 70°，两侧都跑得掉。
    -- 旧值 180 时危险扇形正好是**半个平面**，且总是对着玩家张开 → 唯一活路是横穿一条束跑到
    -- boss 背后（再叠加下面的 MaxDistance=0 与 3°/帧，实测"完全躲不掉"，见 m00256）。
    -- ⚠ m1.2 起 N 条束**同向接力**（不再是镜像对扫）：接力让"任一侧被扫过后即安全"，
    --   而镜像对扫会在正对玩家处交汇、两侧同时逼近（m00869 实测"不可能躲开"）。
    sweepArcDegrees       = 110,
    -- 把整个危险扇形从"正对玩家"往顺时针偏 sweepAimOffset 度。只影响位置，不影响宽度。
    sweepAimOffset        = 15,
    -- 同向接力时相邻两条束的**起点**角度间隔（度）。
    -- N=2、arc=110、gap=45：#1 起点 axis-40° 扫 65° 收于 axis+25°；
    --                     #2 起点 axis+5°  扫 65° 收于 axis+70°。并集仍是 [axis-40, axis+70]。
    -- gap 越大接力越连续但每条扫得越短；gap=0 等于 N 条束完全重合（只有视觉差异）。
    sweepBeamGapDeg       = 45,
    sweepChargeFrames     = 45,     -- 蓄力（45帧=1.5秒）：红脉冲 + 预警线
    -- 开火（85帧≈2.8秒 @30FPS）：60→85 把角速度从 180/60=3°/帧 压到 110/85≈1.29°/帧。
    -- 为什么角速度才是"躲不掉"的主因：束的碰撞半宽 Radius=80（全宽≈160px），
    -- 在玩家通常所在的 240px 距离上，3°/帧 ⇒ 切向 ≈12.6px/帧 > 玩家 ≈6px/帧，
    -- 玩家"往哪走都追不上这条束"；m1.1 的 1.29°/帧 ⇒ ≈5.4px/帧 < 6px/帧，第一次跑赢束。
    -- m1.2 同向接力后单条束只扫 arc-gap=65° ⇒ 65/85 ≈0.76°/帧（240px 切向 ≈3.2px/帧），
    -- 比玩家慢一倍 → "先让 #1 扫过去、再从 #2 的后面走出来"是可行的。
    -- （时长反而变长了：180/60=3秒 vs 110/85≈2.83秒，节奏接近，不至于拖沓。）
    sweepFireFrames       = 85,
    sweepGraceFrames      = 10,     -- 生成后前 10 帧≈0.33秒 无伤害（月领主同款规则）
    sweepDamage           = 2,      -- 碰撞伤害（2 = 一整颗红心）
    -- 光束长度上限（游戏坐标）。0 = 不限长 → 实测 maxdist=0.0，一条束横贯整间房，
    -- 没有"绕过束尾"的可能；480 ≈ 半个房间对角线，束尾之外是真实的安全区。
    -- 开火束在 fireSweep 里设一次；预警线由 holdAimLaser 逐帧钉（引擎会在 spawn 后复位成 0）。
    sweepBeamMaxDistance  = 480,
    -- 预警线逐帧钉住的时长上限（帧）。防御性冗余：正常窗口 45 帧内 aim 一定被移除，
    -- 这个值只在"窗口异常未收尾"时兜底，避免红线永久留在场上。
    -- ---- 向心环爆（v0.1.0-m1.3 新攻击，与接力扫轮换出场）----
    -- Maw 黑圈（subtype 3）以 boss 为圆心向心收缩：玩家必须跑出圈外。
    -- 边缘收缩速度 260/90 ≈ 2.9px/帧 < 玩家 ≈6px/帧（跑得赢，但贴脸就吃）。
    -- N 圈按 spacing 逐个出现：前圈的收缩期与后圈的出现期重叠 = 一波三圈。
    burstEnabled         = true,   -- false = 永远用接力扫（回归 m1.2 行为）
    burstRingCount       = 3,      -- 每次环爆的圈数
    burstRingSpacing     = 20,     -- 相邻两圈出现间隔（帧）
    burstRingLifeFrames  = 90,     -- 单圈寿命（90帧=3秒：半径 20 → 260 线性外扩）
    burstChargeFrames    = 30,     -- 张嘴预警时长（30帧=1秒）：先张嘴再放圈
    burstRingMinRadius   = 20,     -- 圈出生半径（从 boss 中心向外扩张的起点）
    burstRingMaxRadius   = 260,    -- 圈扩张终点（像素）
    burstRingGraceFrames = 10,     -- 生成后前 10 帧≈0.33秒无伤害（与扫掠同款规则）
    burstRingDamage      = 2,      -- 碰撞伤害（2 = 一整颗红心）
    burstRingTint        = { 1, 0.20, 0.20, 1.00, 0.45, 0.05, 0.05 },
                           -- m1.12：普通 68.1.0 的圈色（硫磺火红，只写给普通变体；绿变体不写=引擎绿圈）
                           -- THICK_RED+RING 原生渲染是 Maw 黑圈，靠乘红+红光叠加提亮成火红

    -- ---- 落地震波 + 旋转十字（m1.13） ----
    jumpShockEnabled     = true,   -- JumpDown 落地 → 放冲击环（复用环爆驱动；窗口外独立触发）
    jumpShockRings       = 1,      -- 每次落地放几圈（>1 时按 burstRingSpacing 错开出现）
    jumpShockMinTier     = 1,      -- 震波门槛（0=全程都有，1=血量≤66%，2=≤33%；m1.16 用户指定）

    -- ---- 真空吸附（m1.16）：吸 2 秒 → 无缝接环爆（burstCharge → burst） ----
    vacuumEnabled        = true,   -- 轮换加入真空吸附
    vacuumFrames         = 60,     -- 吸附时长（60帧=2秒，嘴渐开+红脉冲）
    vacuumPull           = 0.9,    -- 每帧向 boss 叠加的速度（px/帧；玩家 6px/帧，背向跑可挣脱）
    vacuumMaxDistance    = 600,    -- 吸附作用半径（px，600≈全房）
    jumpLandFrame        = 28,     -- JumpDown 动画落地帧（0-based；anm2 第 29 帧 = 触地压扁关键帧，
                                   -- 之后还有 ~38 帧摇晃 AI 才退 state 7 —— 按状态退出判定会偏晚）
    crossEnabled         = true,   -- 轮换加入旋转十字
    crossChargeFrames    = 24,     -- 张嘴+预警线（24帧=0.8秒，用户指定预警时长）
    crossWindowFrames    = 150,    -- 十字旋转窗口（150帧=5秒，束寿命=Timeout）
    crossBeamCount       = 4,      -- 束数（4=十字，等距 90°）
    crossRotSpeed        = 0.8,    -- 角速度（°/帧；240px 处切向≈3.3px/帧 < 玩家 6px/帧）
                                     -- 伤害/宽限复用 sweepDamage/sweepGraceFrames

    aimHoldFrames         = 210,
    -- ---- 强制动画时间轴（anm2 实测：AttackAlt01 = 双臂外张+大张嘴的喷吐循环）----
    sweepAnim             = "AttackAlt01",
    sweepAnimChargeEnd    = 7,      -- 蓄力段播到第几帧（0~7 = 抬臂张嘴，之后保持）
    sweepAnimLoopFrom     = 8,      -- 开火段循环起始帧
    sweepAnimLoopTo       = 57,     -- 开火段循环结束帧
    sweepAnimChargeFrames = 20,     -- 蓄力段"走完 0~7 帧"用多少游戏帧
    -- ---- 蓄力变红 ----
    sweepPulsePriority    = 3,      -- SetColor 优先级（1 会被原版 AI 的染色盖掉）
    sweepPulseTintG       = 0.10,   -- 绿/蓝通道压到 0.10 → 只留红色
    sweepPulseOffsetMin   = 0.55,   -- 红光叠加下限（脉动）
    sweepPulseOffsetMax   = 1.00,   -- 红光叠加上限（1.0 = 红到发亮）
    -- 蓄力变红的实现方式：
    --   "auto"    = 引擎接管颜色的变体（champion / boss color / SubType~=0）走 overlay，其余直写 spr.Color
    --   "direct"  = 一律直写 spr.Color（在 68.1.1 上无效）
    --   "overlay" = 一律用 POST_RENDER 重画身体层（保证可见）
    pulseMode             = "auto",
    overlayScreenOffset   = Vector(0, 0), -- overlay 对齐微调（屏幕像素，正值=右下）
    -- 预警线：引擎接管颜色的变体把 aim 激光从 boss 名下脱钩（Source=nil / Parent=nil），
    -- 否则引擎会把 boss color 传染给这条激光（68.1.1 的预警线因此发绿，实测脱钩后变红）
    aimChampionDetach     = true,
    -- 预警光束样式："vanilla" = 只留引擎 THIN_RED；"glow" = 引擎激光 + 自绘三层辉光；"off" = 不画
    aimLineStyle          = "vanilla",
    -- ---- 诊断 ----
    logSuppressedLasers   = true,
    logForeignLasers      = false,  -- 骨架期关掉：减少噪音，需要抓原版参数时再开
    -- ---- 触发门槛：只在"在地面且空闲"时开窗口 ----
    gateMaxSpeed          = 0.1,
    gateBlockLaser        = true,
    gateBlockAnims        = { "jump" },          -- 小写子串匹配（Bloat 是 JumpUp / JumpDown）
    -- ---- 幻影矢轮射（v0.1.0-m1.5 第三攻击：穿墙弹幕 + 0.33 秒预判）----
    volleyEnabled        = true,   -- false = 轮换里跳过
    volleyWindowFrames   = 60,     -- 站桩窗口（60帧=2秒，容纳三轮扇面+收尾全向环）
    volleyFireAt         = 10,     -- 窗口第几帧放第一轮（后续各 +volleySpacingFrames）
    volleySpacingFrames  = 12,     -- 两轮间隔（帧）
    volleyBoltsPerVolley = 4,      -- 每轮弹数（m1.9：2→4 扇形，威胁度+观感）
    volleySpreadDeg      = 18,     -- 扇形半张角（4 弹分布在 ±27° 内）
    volleySpeed          = 11,     -- 弹速（px/帧；玩家 ≈6，直瞄下靠走位躲）
    volleyRingCount      = 18,     -- m1.17：收尾全向环弹数（>0 启用；均分 360°+随机相位）
    volleyRingSpeed      = 5.5,    -- m1.18：环弹速度（fan 弹的一半；5.5 < 玩家 6px/帧，径向可跑赢）
    volleyRingColor      = { 0.5, 0.9, 0.4, 1, 0, 0, 0 },
                           -- m1.20：环弹颜色（用户指定吐根酊绿，对齐绿 boss 原版爆炸泪）
    volleyRingLobUp      = -6,     -- m1.21b：环弹上抛初速（Z 轴）——用户指出 -12 会飞出视野顶；
                                     -- -6/0.3 → 飞行约 40 帧 ≈ 220px，峰高约 60px 全程可见
    volleyRingLobAccel   = 0.3,    -- m1.21b：环弹下落加速度（飞行 ≈ 2×|LobUp|/Accel 帧）
    volleyRingBoomDamage = 2,      -- m1.22：落地爆炸伤害（2=一整颗红心，爆炸半径=原版炸弹）
    volleyLeadFrames     = 0,      -- m1.8：预判关闭，直瞄当前位置（保持移动即可躲；要预判改回 10）
    volleyDamage         = 2,      -- 碰撞伤害（2 = 一整颗红心）
    volleyBoltVariant    = 0,      -- m1.7：2 疑有内建行为致秒死，回 0 标准
    volleyBoltColor       = { 1, 0.10, 0.10, 1, 0.50, 0.05, 0.05 },    -- 普通 68.1.0：硫磺火红
    volleyBoltColorTinted = { 0.30, 1, 0.30, 1, 0.05, 0.45, 0.05 },    -- 68.1.1：跟随绿 boss（绿硫磺火）

    -- ---- 68.11 小眼骚扰 ----
    harassmentEnabled        = true,
    harassmentIntervalFrames = 600,  -- 每 20 秒骚扰一波
    harassmentCount          = 2,    -- 每波 2 只
    harassmentEyeLifeFrames  = 450,  -- 小眼存活 15 秒后回收
    harassmentEyeType       = 60,   -- Bloodshot Eye（定点眼球，玩家进入视线即吐弹）
    harassmentEyeVariant     = 0,
    -- ---- 血量分档（66%/33%）：换色 + 换档立刻安排一轮环爆 ----
    tierTintDark = { 1.0, 0.20, 0.20, 0.40, 0, 0 },             -- 66%：暗红
    tierTintHot  = { 1.5, 1.15, 1.15, 1.00, 0.45, 0.20, 0.15 }, -- 33%：白热

    -- ---- m1.5b：生成诊断与保护 ----
    volleySpawnOffset    = 45,    -- 幻影矢出生点离 boss 中心的距离（避开 boss 本体碰撞圈）
    harassmentEyeHpFloor = 40,    -- 小眼 HP 下限（低于则补到该值，防 0 血秒死）

    -- State 黑名单（数值全部来自 2026-10-27 实测日志）：
    --   4 = Walk/待机（放行）  6 = JumpUp  7 = JumpDown
    --   8 = Attack01           10 = AttackAlt02   13 = Attack02 / AttackAlt01（喷硫磺火）
    gateBlockStates       = { 6, 7, 8, 10, 13 },
}

local function log(fmt, ...)
    Isaac.DebugString("[bloatapo] " .. string.format(fmt, ...))
end

local function frame()
    return Game():GetFrameCount()
end

local function joinNums(t)
    local out = {}
    for i, v in ipairs(t) do out[i] = tostring(v) end
    return table.concat(out, ",")
end

-- ============ 瞄准 ============

local HEAD_OFFSET = Vector(0, -26)  -- 激光起点相对 boss 中心的偏移（嘴巴在 y≈30）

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

-- 扇形中轴 = 指向最近玩家的角度（角度约定：0°=右、正方向=屏幕顺时针）
local function targetAngle(boss)
    local p = nearestPlayer(boss)
    if not p then return nil end
    return (p.Position - boss.Position):GetAngleDegrees()
end

-- 同向接力扫：N 条束共用**同一段危险扇形**（并集宽度 = sweepArcDegrees，位置见 sweepAimOffset），
-- 全部同向（顺时针，dir=+1）依次出发，相邻两条的**起点**相隔 sweepBeamGapDeg。
-- N=2、arc=110、gap=45、offset=15 时（axis = 蓄力开始时锁定、指向玩家的角度）：
--   #1 起点 axis-40°，扫 65° → 收于 axis+25°
--   #2 起点 axis+5°， 扫 65° → 收于 axis+70°
--   并集恒为 [axis-40°, axis+70°] = 110°，扇形外 250° 一秒也不会被覆盖。
--   束速 = (arc-gap)/fireFrames = 65/85 ≈ 0.76°/帧 → 240px 处切向 ≈3.2px/帧 < 玩家 ≈6px/帧。
-- ⚠ 为什么不再"镜像对扫"（2026-10-30 二次重算）：旧写法 #1 顺时针、#2 逆时针，两条束在
--   axis+offset（正对玩家处）交汇 —— 玩家两侧同时逼近，往哪边跑都是迎着一条束，
--   实测就是"不可能躲开"（m00869）。改成同向后 #1 扫过的角度立刻安全，#2 只是把安全区往前推，
--   任何时刻玩家都至少有一侧可以退出扇形；再叠加 axis 已锁定（B），预警线不再跟着人转。
--   arc=180 那次的老结论依然成立，只是"夹角半平面"换成了"110° 扇形"，此处不再复述。
local function sweepSpecs(axisAngle)
    local n = math.max(1, CFG.sweepLaserCount or 2)
    local arc = CFG.sweepArcDegrees
    local offset = CFG.sweepAimOffset or 0
    local out = {}
    if n <= 1 then
        out[1] = { start = axisAngle + offset - arc / 2, dir = 1, arc = arc }
        return out
    end
    local gap = math.max(0, CFG.sweepBeamGapDeg or 0)
    -- 每条的扫掠角度：N 条起点铺开 (n-1)*gap，剩下的宽度由各条平分 → 并集恰好 = arc
    local per = math.max(1, arc - gap * (n - 1))
    local first = axisAngle + offset - arc / 2
    for i = 1, n do
        out[i] = {
            start = first + gap * (i - 1),
            dir = 1,          -- 同向：全部顺时针，接力而非夹击
            arc = per,
        }
    end
    return out
end

local function specDesc(specs)
    local parts = {}
    for i, sp in ipairs(specs) do
        parts[i] = string.format("#%d start=%.1f dir=%d", i, sp.start, sp.dir)
    end
    return table.concat(parts, " ")
end

-- ============ 状态机 ============

-- 判定某个实体是不是 Bloat 本体：**68.1.0（普通）与 68.1.1（绿色变体）都要认**
-- 绿色变体只是 SubType 不同、Variant 仍是 1，所以这里只比 Type+Variant，SubType 一律放行
local function isBloatBody(ent)
    return ent ~= nil and ent:Exists()
       and ent.Type == BOSS_TYPE and ent.Variant == BODY_VARIANT
end

-- 角度归一到 (-180, 180]。EntityLaser.ShootAngle 会自己归一，但 AngleDegrees 的 setter **不会**。
-- 预警线是逐帧重设角度的，不归一会把角度一路推到几千度以上，
-- 大角度下 SetActiveRotation / 渲染插值容易失真，所以所有"每帧重设"都先夹一次。
local function clampAngle(a)
    if not a then return nil end
    local r = a % 360
    if r > 180 then r = r - 360 end
    return r
end

-- ============ 预警线逐帧钉死 ============

-- 缺陷① 的修法：预警线的 CollisionDamage **每一帧**都要压回 0，只生成时设一次是无效的。
-- 根因（实测 + 代码复核）：THIN_RED 的碰撞伤害由引擎逐帧给出，而我们原来的写入点只有
-- startCharge 里那一行；POST_LASER_UPDATE 的 ① 分支明确用 `not d.isAim` 把预警线排除、
-- ② 分支又只处理 isSweep → 从第二帧起这条红线就一直带伤害，玩家"碰预警线掉血"。
-- 父 mod bloat_brimstone_sweep 有完全相同的写法（同样中招），属红线范围，本次不动它。
-- 顺带把 MaxDistance 也逐帧钉住：引擎会在 spawn 后把它复位成 0（=不限长、横贯全房）。
local function holdAimLaser(aim, angleDeg)
    if not (aim and aim:Exists()) then return end
    local ad = aim:GetData()
    local t = frame()
    if not ad.holdFrame then ad.holdFrame = t end
    aim.CollisionDamage = 0
    if (CFG.sweepBeamMaxDistance or 0) > 0 then
        aim.MaxDistance = CFG.sweepBeamMaxDistance
    end
    local a = clampAngle(angleDeg)
    if a then aim.AngleDegrees = a end
    -- 兜底：正常窗口 45 帧内一定会被 fireSweep 移除；这里防"存档/切房/boss 猝死"
    -- 导致一条带原色的红线永久留在场上。
    if t - ad.holdFrame > CFG.aimHoldFrames then
        aim:Remove()
    end
end

-- 激光归属判定：SpawnerEntity 与 Parent 都要看（只认一个曾漏判）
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

-- m1.10：骚扰眼名下的激光（Parent/Spawner=骚扰眼）是友军火力，"窗口内漏压制"诊断要豁免
local function laserOwnedByHarass(l)
    for _, key in ipairs({ "Parent", "SpawnerEntity" }) do
        local s = l[key]
        if s and s.Type == CFG.harassmentEyeType then return true end
    end
    return false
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
    -- 先恢复窗口前存档的原色（普通 68.1.0 恢复成存档值 = 等效旧逻辑）。
    -- ⚠ 对 68.1.1（boss color 变体）这套存档/恢复**无效也无害**——引擎自己管颜色。
    if d.savedColor then
        boss:GetSprite().Color = d.savedColor
        d.savedColor = nil
    end
    boss:SetColor(Color(1, 1, 1, 1, 0, 0, 0), 1, CFG.sweepPulsePriority, false, false)
end

-- 把一条 boss 激光"彻底弄没"：伤害清零 + alpha 归零 + 移除
-- ⚠ 只 Remove 会有一两帧残留（实测玩家能看到"闪一下的硫磺火"），所以先把 alpha 打到 0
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
            if not ld.isSweep and not ld.isAim and not ld.isEyeRing and not ld.isBurstRing
               and not ld.isCross and bossInWindow(l) then
                killBossLaser(l, reason)
                n = n + 1
            end
        end
    end
    return n
end

-- ============ 触发门槛 ============
-- 只允许在"boss 在地面且空闲"时开窗口：frozenPos 抓的是触发当帧位置，
-- 空中触发会把 boss 钉在半空，窗口结束 AI 续跳 → "从天上掉下来"（HANDOFF §三·补一）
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

-- 返回 ok, why, anim, state（后三个只用于日志）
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

-- ============ 血量接管（骨架期默认关闭） ============
local function applyHealth(boss)
    if not CFG.applyHealthOverride then return end
    local hp = CFG.bossMaxHp
    local ok, err = pcall(function()
        boss.MaxHitPoints = hp
        boss.HitPoints = hp
    end)
    if ok then
        log("health override HP=%d f=%d type=%s", hp, frame(), entDesc(boss))
    else
        log("ERROR: health override failed (%s)", tostring(err))
    end
end

-- ============ 窗口：蓄力 ============

local function startCharge(boss)
    local d = boss:GetData()
    d.sweepState = "charge"
    d.sweepT = CFG.sweepChargeFrames
    d.animT = 0
    -- 存档蓄力前的 sprite.Color（仅对普通 68.1.0 有意义；68.1.1 由引擎自己管颜色）
    local sc = boss:GetSprite().Color
    d.savedColor = Color(sc.R, sc.G, sc.B, sc.A, sc.RO or 0, sc.GO or 0, sc.BO or 0)
    -- 判断这是不是"引擎染色变体"（champion / boss color / 非 0 SubType）：
    -- 这类变体的染色在渲染管线里，直写 spr.Color 无效 → 蓄力变红改走 POST_RENDER overlay
    local isChamp, champIdx, bossIdx = false, -1, -1
    if boss.IsChampion then isChamp = boss:IsChampion() end
    if boss.GetChampionColorIdx then champIdx = boss:GetChampionColorIdx() end
    if boss.GetBossColorIdx then bossIdx = boss:GetBossColorIdx() end
    d.engineTinted = (isChamp or (bossIdx or -1) >= 0 or (boss.SubType or 0) ~= 0)
    d.useOverlay = (CFG.pulseMode == "overlay")
        or (CFG.pulseMode == "auto" and d.engineTinted)
    d.frozenPos = Vector(boss.Position.X, boss.Position.Y)  -- 钉死起点（拷贝向量）
    -- 清掉残留的上一轮扫掠/预警激光 + 窗口开始瞬间就已存在的 boss 光束
    local cleared = 0
    for _, ent in ipairs(Isaac.FindByType(EntityType.ENTITY_LASER)) do
        local l = ent:ToLaser()
        if l then
            local ld = l:GetData()
            if ld.isSweep or ld.isAim or ld.isCross then
                l:Remove()
            elseif bossOwner(l) then
                killBossLaser(l, "window-start")
                cleared = cleared + 1
            end
        end
    end
    -- 预警光束：引擎 THIN_RED 激光（原版 Bloat 硫磺火没有独立预警实体，
    -- "原版预警线"= brimstone 蓄力线的通用视觉，属另一贴图家族；v1.3.0 起不再叠自绘线）
    -- ---- 缺陷④ 修法 B：蓄力一开始就**锁定 axis**，之后整段蓄力不再重算 ----
    -- 旧写法在 MC_NPC_UPDATE 里每帧 targetAngle()，预警线永远正对玩家、开火瞬间才定轴，
    -- 玩家没有预判时间（"红线一直跟着玩家"）。锁定后玩家看到的是 45 帧前自己的方位，
    -- 走位才有意义；开火也沿用同一个 axis，警告与弹道一一对应。
    local a0 = targetAngle(boss)
    d.aimLasers = {}
    if a0 then
        d.aimAxis = a0
        d.aimSpecs = sweepSpecs(a0)
    end
    if a0 and CFG.aimLineStyle ~= "off" then
        -- 缺陷④ 修法 D：预警线改成 N 条，各自画在**对应那条束的真实起点角度**上，
        -- 不再是一条"从红线两侧收束"的假象线（那条线暗示激光从玩家方向长出，与实际几何不符）。
        -- 引擎接管颜色的变体（68.1.1）把预警激光从 boss 名下**脱钩**：
        -- Source 传 nil、不设 Parent → 引擎无处继承 boss color，THIN_RED 按贴图原色渲染。
        -- 归属/清扫全走 GetData().isAim，不依赖 Parent；charge 期 boss 被钉死，位置恒定。
        -- m1.4：无条件脱钩。普通 68.1.0 的预警线挂在 boss 名下时，引擎把它的伤害归属到 boss，
        -- MC_ENTITY_TAKE_DMG 的 isAim 判定看到的是 boss → 拦截不命中 → 预警线带伤害（实测不对称根因）。
        -- 脱钩后来源=激光本体，两种变体都被拦截。窗口内 boss 钉死、位置恒定，脱钩无副作用。
        local source = nil
        -- （原条件脱钩只覆盖绿变体——普通变体的预警线因此带伤害，已改为无条件脱钩）
        local timeout = CFG.sweepChargeFrames + 10
        for i, sp in ipairs(d.aimSpecs) do
            local angle = clampAngle(sp.start)
            local okSpawn, aim = pcall(EntityLaser.ShootAngle,
                LaserVariant.THIN_RED, boss.Position, angle, timeout, HEAD_OFFSET, source)
            if not okSpawn then
                -- 兜底：某些构建不接受 nil Source —— 退回挂在 boss 名下（颜色问题另想，但线不能丢）
                log("WARN: ShootAngle(detached) #%d failed (%s) -> fallback to boss source",
                    i, tostring(aim))
                source = boss
                aim = EntityLaser.ShootAngle(
                    LaserVariant.THIN_RED, boss.Position, angle, timeout, HEAD_OFFSET, source)
            end
            if aim then
                if source then aim.Parent = boss end
                aim.CollisionDamage = 0
                aim.Timeout = timeout
                local ad = aim:GetData()
                ad.isAim = true
                ad.aimAngleDeg = angle   -- 蓄力期恒定，holdAimLaser 每帧按这个值钉
                ad.aimIdx = i
                aim:SetColor(Color(1, 1, 1, 1, 0, 0, 0), -1, 3, false, false)
                -- 缺陷①：伤害/限长必须逐帧钉，这里先把第一帧钉住（原来的单行 CollisionDamage=0
                -- 只在 spawn 那一帧有效，之后被引擎复位 → 预警线有伤害）
                holdAimLaser(aim, angle)
                d.aimLasers[#d.aimLasers + 1] = aim
                log("aim spawn #%d start=%.1f v=%d st=%d radius=%.2f maxdist=%s timeout=%s dmg=%.1f detached=%s parent=%s spawner=%s",
                    i, angle, aim.Variant, aim.SubType, aim.Radius or -1,
                    tostring(aim.MaxDistance), tostring(aim.Timeout), aim.CollisionDamage,
                    tostring(source == nil), ownerDesc(aim, "Parent"), ownerDesc(aim, "SpawnerEntity"))
            else
                log("ERROR: aim laser #%d spawn failed f=%d", i, frame())
            end
        end
    end
    log("charge start f=%d boss_seed=%d type=%s frames=%d axis=%s anim=%s pulseMode=%s(champ=%s idx=%d bossIdx=%d sub=%d tinted=%s overlay=%s) clearedLasers=%d",
        frame(), boss.InitSeed, entDesc(boss), CFG.sweepChargeFrames,
        d.aimAxis and string.format("%.1f", d.aimAxis) or "nil", CFG.sweepAnim,
        CFG.pulseMode, tostring(isChamp), champIdx or -1, bossIdx or -1, boss.SubType or 0,
        tostring(d.engineTinted), tostring(d.useOverlay), cleared)
end

-- ============ 窗口：开火（同向接力扫） ============

local function fireSweep(boss)
    local d = boss:GetData()
    if d.aimLasers then
        for _, aim in ipairs(d.aimLasers) do
            if aim and aim:Exists() then aim:Remove() end
        end
    end
    d.aimLasers = nil
    resetBossColor(boss)  -- 脉冲结束，显式复位（否则高优先级红色会残留）
    -- 缺陷④ 修法 B（后半）：开火沿用蓄力开始时锁定的 axis，不再现算指向玩家 ——
    -- 否则"预警线指哪、激光扫哪"对不上，玩家按预警走位反而撞上。
    local axis = d.aimAxis
    if axis then
        d.aimAxis = nil
        d.aimSpecs = nil
    else
        axis = targetAngle(boss)
        if axis then
            log("WARN: aimAxis missing at fire time f=%d -> recompute axis=%.1f", frame(), axis)
        end
    end
    if not axis then
        log("ERROR: no player at fire time f=%d -> abort window", frame())
        d.sweepState = nil
        d.sweepT = 0
        return
    end
    local specs = sweepSpecs(axis)
    -- 缺陷② 之一：MaxDistance=0 = 不限长，一条束横贯整间房，玩家"绕不过束尾"。
    local md = (CFG.sweepBeamMaxDistance and CFG.sweepBeamMaxDistance > 0) and CFG.sweepBeamMaxDistance or 0
    local spawned = 0
    for i, sp in ipairs(specs) do
        local laser = EntityLaser.ShootAngle(
            LaserVariant.THICK_RED, boss.Position, sp.start,
            CFG.sweepFireFrames, HEAD_OFFSET, boss)
        if laser then
            laser.Parent = boss
            laser.CollisionDamage = 0  -- 前 sweepGraceFrames 帧无伤害（POST_LASER_UPDATE 按帧放开）
            if md > 0 then laser.MaxDistance = md end
            local ld = laser:GetData()
            ld.isSweep = true
            ld.owner = boss            -- 记归属：boss 死了就清掉这条无主光束
            ld.sweepStart = sp.start
            ld.sweepDir = sp.dir
            ld.sweepArc = sp.arc
            ld.sweepIdx = i
            spawned = spawned + 1
        else
            -- 激光槽位满等极端情况下 ShootAngle 会返回 nil；不判空会直接抛错卡死回调
            log("WARN: sweep laser #%d spawn failed f=%d", i, frame())
        end
    end
    if spawned == 0 then
        log("ERROR: all sweep lasers failed f=%d -> abort window", frame())
        d.sweepState = nil
        d.sweepT = 0
        return
    end
    SFXManager():Play(SoundEffect.SOUND_BLOOD_LASER, 1, 0, false, 1)
    log("fired f=%d axis=%.1f n=%d/%d arc=%d %s",
        frame(), axis, spawned, #specs, CFG.sweepArcDegrees, specDesc(specs))
end

-- ============ 向心环爆（v0.1.0-m1.3） ============
-- Maw 黑圈（subtype 3）以 boss 为圆心向心收缩，N 圈按 spacing 逐个出现。
-- ⚠ 与眼睛 mod 同款经验：subtype 3 绑 NPC parent 后引擎不自动收缩 → 半径/伤害逐帧自驱动。
-- 绿色变体（68.1.1）的圈会被引擎染绿——绿 boss 喷绿圈，与原版绿 champion 表现一致，故意保留。

-- ⚠ 本构建枚举缺失坑（同 SlotVariant/CARD_BLANK_RUNE）：LaserSubType 可能是 nil，
-- 裸用枚举会让 spawnBurstRing 第一帧就抛错 → while 循环每帧中断 → 一圈都出不来。
-- 眼睛 mod 的防呆写法：枚举存在用枚举，否则回退数值 3。
local RING_SUBTYPE = (LaserSubType and LaserSubType.LASER_SUBTYPE_RING) or 3
local function spawnBurstRing(boss, idx, maxRadius)
    local ring = Isaac.Spawn(
        EntityType.ENTITY_LASER, LaserVariant.THICK_RED,
        RING_SUBTYPE, boss.Position, Vector.Zero, boss):ToLaser()
    if not ring then
        log("WARN: burst ring spawn failed f=%d", frame())
        return
    end
    ring.Parent = boss
    ring.CollisionDamage = 0  -- 生成帧无伤害；POST_LASER_UPDATE 按 age 放开
    ring.Timeout = CFG.burstRingLifeFrames
    local ld = ring:GetData()
    ld.isBurstRing = true
    ld.owner = boss
    ld.burstIdx = idx
    ld.age = 0
    ld.ringMaxRadius = maxRadius   -- m1.28：可选覆盖（Peep 冲击环小一圈）；nil = 用 CFG
    log("burst ring spawn f=%d idx=%d radius=%d timeout=%d",
        frame(), idx, CFG.burstRingMinRadius, ring.Timeout)
end

-- m1.28：Peep 定时吐根酊抛射——小扇形 3 发，抛物线落地自爆（复用环弹自管引爆管线）
-- ⚠ 定义必须在 NPC_UPDATE 的调用点之前（§10.4 local function 顺序坑，m1.28 初版踩过）
local function firePeepLob(peep, p)
    local origin = peep.Position + HEAD_OFFSET
    local dir = p.Position - origin
    if dir:Length() < 1 then dir = Vector(1, 0) end
    dir = dir:Normalized()
    local params = ProjectileParams()
    params.VelocityMulti = 1
    params.Scale = 1.5
    params.GridCollision = false
    params.Variant = CFG.volleyBoltVariant
    params.Color = Color(0.5, 0.9, 0.4, 1, 0, 0, 0)  -- 吐根酊绿
    params.FallingSpeedModifier = CFG.peepLobUp
    params.FallingAccelModifier = CFG.peepLobAccel
    local mode = (ProjectileMode and ProjectileMode.PROJECTILE_MOVE) or 1
    for k = 1, CFG.peepLobCount do
        local off = ((k - 1) / (CFG.peepLobCount - 1) - 0.5) * 2 * CFG.peepLobSpreadDeg
        local a = math.rad(off)
        local vx = dir.X * math.cos(a) - dir.Y * math.sin(a)
        local vy = dir.X * math.sin(a) + dir.Y * math.cos(a)
        peep:FireProjectiles(origin, Vector(vx, vy) * CFG.peepLobSpeed, mode, params)
    end
    -- 标记 + 自管落地引爆（POST_PROJECTILE_UPDATE 轮询，与收尾环同源管线）
    for _, ent in ipairs(Isaac.FindInRadius(origin, 80, EntityPartition.PROJECTILE)) do
        local pr = ent:ToProjectile()
        if pr and pr.Variant == CFG.volleyBoltVariant and not pr:GetData().isVolley then
            local pd = pr:GetData()
            pd.isVolley = true
            pd.isRingBoom = true
            pd.ringOwner = peep
            pd.ringBoomDmg = CFG.peepLobDamage
            pr.CollisionDamage = CFG.peepLobDamage
        end
    end
    log("peep lob fired f=%d bolts=%d", frame(), CFG.peepLobCount)
end

-- m1.30：召唤眼旧泪弹射击（eyeShooterLaser=false 时的回退路径）
local function fireEyeTear(npc, p)
    local params = ProjectileParams()
    params.VelocityMulti = 1
    params.Scale = 1.5
    params.GridCollision = false
    params.Variant = CFG.volleyBoltVariant
    params.Color = Color(0.5, 0.9, 0.4, 1, 0, 0, 0)  -- 吐根酊绿（用户参考色）
    local dir = p.Position - npc.Position
    if dir:Length() < 1 then dir = Vector(1, 0) end
    dir = dir:Normalized()
    local mode = (ProjectileMode and ProjectileMode.PROJECTILE_MOVE) or 1
    npc:FireProjectiles(npc.Position, dir * CFG.eyeShooterSpeed, mode, params)
end

-- m1.30（B 三段连招第②段）：空中吐环——8 发均分 360°、轻微下坠，落地前散开接冲击环
local function firePeepRing(npc)
    local origin = npc.Position + HEAD_OFFSET
    local params = ProjectileParams()
    params.VelocityMulti = 1
    params.Scale = 1.5
    params.GridCollision = false
    params.Variant = CFG.volleyBoltVariant
    params.Color = Color(0.5, 0.9, 0.4, 1, 0, 0, 0)  -- 吐根酊绿
    params.FallingSpeedModifier = CFG.peepComboRingLobUp
    params.FallingAccelModifier = CFG.peepComboRingLobAccel
    local mode = (ProjectileMode and ProjectileMode.PROJECTILE_MOVE) or 1
    local n = CFG.peepComboRingCount
    for k = 1, n do
        local a = math.rad((k - 1) * (360 / n))
        npc:FireProjectiles(origin, Vector(math.cos(a), math.sin(a)) * CFG.peepComboRingSpeed, mode, params)
    end
    -- 触碰伤害统一 2（引擎默认 3.5 偏痛）
    for _, ent in ipairs(Isaac.FindInRadius(origin, 80, EntityPartition.PROJECTILE)) do
        local pr = ent:ToProjectile()
        if pr and pr.Variant == CFG.volleyBoltVariant and not pr:GetData().isPeepRing then
            pr.CollisionDamage = CFG.volleyDamage
            pr:GetData().isPeepRing = true
        end
    end
    log("peep combo ring f=%d bolts=%d", frame(), n)
end

-- m1.29：天降血雨——5 发爆炸泪弹从天而降砸向玩家（含随机散布）。
-- 实现：FireProjectiles 出膛（水平速度 = (落点-出生点)/飞行帧数，先验计算），
-- 随即抬高 Height/清 FallingSpeed/设 FallingAcceleration → 挂空下落 →
-- 落地走自管引爆管线（isRingBoom + POST_PROJECTILE_UPDATE 轮询，m1.26 实证 ok=true）
local function fireBloodRain(peep, p)
    local origin = peep.Position + HEAD_OFFSET
    local params = ProjectileParams()
    params.VelocityMulti = 1
    params.Scale = 1.5
    params.GridCollision = false
    params.Variant = CFG.volleyBoltVariant
    params.Color = Color(1, 0.2, 0.2, 1, 0.3, 0, 0)  -- 血红
    local mode = (ProjectileMode and ProjectileMode.PROJECTILE_MOVE) or 1
    for k = 1, CFG.peepRainDrops do
        local ang = math.random(0, 359)
        local r = math.random(0, CFG.peepRainScatter)
        local target = p.Position + Vector(math.cos(ang) * r, math.sin(ang) * r)
        local h = CFG.peepRainHeight + (k - 1) * CFG.peepRainHeightStep
        local flight = math.sqrt(2 * h / CFG.peepRainAccel)
        peep:FireProjectiles(origin, (target - origin) / flight, mode, params)
    end
    -- 出膛立即抬高挂空 + 标记（markVolleyBolt 的 INIT 打标在本阶段不动作：sweepState=nil）
    local marked = 0
    for _, ent in ipairs(Isaac.FindInRadius(origin, 80, EntityPartition.PROJECTILE)) do
        local pr = ent:ToProjectile()
        if pr and pr.Variant == CFG.volleyBoltVariant and not pr:GetData().isVolley then
            local pd = pr:GetData()
            pd.isVolley = true
            pd.isRingBoom = true
            pd.ringOwner = peep
            pd.ringBoomDmg = CFG.peepRainDamage
            pr.CollisionDamage = 0   -- 下落段无触碰伤害，伤害走爆炸
            local ok = pcall(function()
                pr.Height = CFG.peepRainHeight + marked * CFG.peepRainHeightStep
                pr.FallingSpeed = 0
                pr.FallingAcceleration = CFG.peepRainAccel
            end)
            if not ok then
                ok = pcall(function()
                    pr.Height = CFG.peepRainHeight + marked * CFG.peepRainHeightStep
                    pr.FallingSpeed = 0
                    pr.FallingAccel = CFG.peepRainAccel
                end)
            end
            if ok then
                marked = marked + 1
            end
        end
    end
    if marked < CFG.peepRainDrops then
        log("WARN: peep rain height set incomplete f=%d (%d/%d) -> 掉落机制成员缺失，报我",
            frame(), marked, CFG.peepRainDrops)
    end
    log("peep rain fired f=%d drops=%d/%d", frame(), marked, CFG.peepRainDrops)
end

local function startBurst(boss)
    local d = boss:GetData()
    d.sweepState = "burstCharge"  -- 先张嘴 1 秒预警
    d.burstTotal = CFG.burstRingLifeFrames + (CFG.burstRingCount - 1) * CFG.burstRingSpacing
    d.burstT = CFG.burstChargeFrames  -- burstCharge 走完才进入放圈阶段
    d.burstSpawned = 0
    d.frozenPos = Vector(boss.Position.X, boss.Position.Y)  -- 钉死起点（拷贝向量）
    -- 清掉残留的上一轮环/扫掠激光 + 窗口开始瞬间就已存在的 boss 光束（同 startCharge）
    local cleared = 0
    for _, ent in ipairs(Isaac.FindByType(EntityType.ENTITY_LASER)) do
        local l = ent:ToLaser()
        if l then
            local ld = l:GetData()
            if ld.isSweep or ld.isAim or ld.isBurstRing or ld.isCross then
                l:Remove()
            elseif bossOwner(l) then
                killBossLaser(l, "window-start")
                cleared = cleared + 1
            end
        end
    end
    log("burst start f=%d rings=%d life=%d spacing=%d clearedLasers=%d",
        frame(), CFG.burstRingCount, CFG.burstRingLifeFrames, CFG.burstRingSpacing, cleared)
end

-- ============ 旋转十字（m1.13） ============
-- 4 束 THICK_RED 从 boss 等距发出，恒定角速度旋转（镜像接力扫的 ShootAngle+逐帧驱动），
-- 束寿命 = Timeout（= crossWindowFrames），窗口结束自然消失；张嘴预警复用蓄力脉冲观感。

local function startCross(boss)
    local d = boss:GetData()
    d.sweepState = "crossCharge"
    d.sweepT = CFG.crossChargeFrames
    d.animT = 0
    d.frozenPos = Vector(boss.Position.X, boss.Position.Y)
    -- 清残留（同 startBurst/startCharge）
    local cleared = 0
    for _, ent in ipairs(Isaac.FindByType(EntityType.ENTITY_LASER)) do
        local l = ent:ToLaser()
        if l then
            local ld = l:GetData()
            if ld.isSweep or ld.isAim or ld.isBurstRing or ld.isCross then
                l:Remove()
            elseif bossOwner(l) then
                killBossLaser(l, "window-start")
                cleared = cleared + 1
            end
        end
    end
    log("cross start f=%d beams=%d charge=%d window=%d clearedLasers=%d",
        frame(), CFG.crossBeamCount, CFG.crossChargeFrames, CFG.crossWindowFrames, cleared)
    -- m1.18：4 条预警线（THIN_RED，角度 = 未来束的起始角），0.8 秒后开喷。
    -- 镜像扫掠预警线写法：无条件脱钩（伤害归属到激光本体，TAKE_DMG 才拦得住）+
    -- 逐帧 holdAimLaser 钉伤害/限长/角度（POST_LASER_UPDATE ③ 分支也按 isAim 兜底）。
    d.crossBase = math.random(0, 89)
    d.crossAimLasers = {}
    if CFG.aimLineStyle ~= "off" then
        local source = nil
        local timeout = CFG.crossChargeFrames + 10
        for k = 1, CFG.crossBeamCount do
            local angle = clampAngle(d.crossBase + (k - 1) * (360 / CFG.crossBeamCount))
            local okSpawn, aim = pcall(EntityLaser.ShootAngle,
                LaserVariant.THIN_RED, boss.Position, angle, timeout, HEAD_OFFSET, source)
            if not okSpawn then
                -- 兜底：某些构建不接受 nil Source —— 退回挂在 boss 名下（线不能丢）
                log("WARN: ShootAngle(cross aim) #%d failed (%s) -> fallback to boss source",
                    k, tostring(aim))
                source = boss
                aim = EntityLaser.ShootAngle(
                    LaserVariant.THIN_RED, boss.Position, angle, timeout, HEAD_OFFSET, source)
            end
            if aim then
                if source then aim.Parent = boss end
                aim.CollisionDamage = 0
                aim.Timeout = timeout
                local ad = aim:GetData()
                ad.isAim = true
                ad.aimAngleDeg = angle
                ad.aimIdx = k
                aim:SetColor(Color(1, 1, 1, 1, 0, 0, 0), -1, 3, false, false)
                holdAimLaser(aim, angle)
                d.crossAimLasers[#d.crossAimLasers + 1] = aim
            else
                log("ERROR: cross aim laser #%d spawn failed f=%d", k, frame())
            end
        end
    end
end

local function fireCross(boss)
    local d = boss:GetData()
    local md = (CFG.sweepBeamMaxDistance and CFG.sweepBeamMaxDistance > 0) and CFG.sweepBeamMaxDistance or 0
    local dir = (math.random(2) == 1) and 1 or -1
    local base = d.crossBase or math.random(0, 89)
    d.crossBase = nil
    -- 预警线退役（m1.18：crossCharge 期间展示的 4 条 THIN_RED，开喷即拆）
    if d.crossAimLasers then
        for _, aim in ipairs(d.crossAimLasers) do
            if aim and aim:Exists() then aim:Remove() end
        end
    end
    d.crossAimLasers = nil
    local spawned = 0
    for k = 1, CFG.crossBeamCount do
        local a = clampAngle(base + (k - 1) * (360 / CFG.crossBeamCount))
        local laser = EntityLaser.ShootAngle(
            LaserVariant.THICK_RED, boss.Position, a,
            CFG.crossWindowFrames, HEAD_OFFSET, boss)
        if laser then
            laser.Parent = boss
            laser.CollisionDamage = 0  -- 前 sweepGraceFrames 帧无伤害（POST_LASER_UPDATE 按帧放开）
            if md > 0 then laser.MaxDistance = md end
            local ld = laser:GetData()
            ld.isCross = true
            ld.owner = boss            -- 记归属：boss 死了就清掉这条无主光束
            ld.crossStart = a
            ld.crossDir = dir
            ld.crossIdx = k
            ld.age = 0
            spawned = spawned + 1
        else
            log("WARN: cross laser #%d spawn failed f=%d", k, frame())
        end
    end
    if spawned == 0 then
        log("ERROR: all cross lasers failed f=%d -> abort window", frame())
        d.sweepState = nil
        d.sweepT = 0
        return
    end
    SFXManager():Play(SoundEffect.SOUND_BLOOD_LASER, 1, 0, false, 1)
    log("cross fired f=%d base=%.0f dir=%+d n=%d/%d rot=%.2f",
        frame(), base, dir, spawned, CFG.crossBeamCount, CFG.crossRotSpeed)
end

-- ============ 真空吸附（m1.16） ============
-- 吸 vacuumFrames 帧（玩家每帧被往 boss 拉）→ 无缝接环爆（burstCharge → burst）。
-- 吸附本身即预警：嘴渐开 + 红脉冲 + 身位被拽，跑得赢但站定会被吸拢。

local function startVacuum(boss)
    local d = boss:GetData()
    d.sweepState = "vacuum"
    d.sweepT = CFG.vacuumFrames
    d.animT = 0
    d.frozenPos = Vector(boss.Position.X, boss.Position.Y)
    -- 清残留（同 startBurst/startCross）
    local cleared = 0
    for _, ent in ipairs(Isaac.FindByType(EntityType.ENTITY_LASER)) do
        local l = ent:ToLaser()
        if l then
            local ld = l:GetData()
            if ld.isSweep or ld.isAim or ld.isBurstRing or ld.isCross then
                l:Remove()
            elseif bossOwner(l) then
                killBossLaser(l, "window-start")
                cleared = cleared + 1
            end
        end
    end
    log("vacuum start f=%d pull=%.1f frames=%d clearedLasers=%d",
        frame(), CFG.vacuumPull, CFG.vacuumFrames, cleared)
end

-- ============ 窗口：每帧执行 ============

-- 钉死位置 + 自管时间轴播放张嘴动画 + 蓄力脉冲
-- ⚠ 必须在 AI 之后的阶段执行（本构建无 MC_POST_NPC_UPDATE，用 MC_POST_UPDATE 全局后更新）；
--   动画每帧 Play(reset)+SetFrame —— 不跟 AI 抢动画状态，AI 插手也改不了帧
-- ============ 小眼骚扰 / 幻影矢轮射（v0.1.0-m1.5） ============

-- ⚠ 本构建 EntityFlag.FLAG_INVULNERABLE 缺失（nil，m1.9 日志 3 条 AddEntityFlags 报错）：
--   按官方文档值 1<<34 兜底 + pcall 护栏；标记/HP/日志全部放在无敌**之前**——
--   上次报错抛在标记之前，小眼没标记=不回收、不跟踪、弹幕不受阵营隔离（连锁问题）
local FLAG_INVULN = (EntityFlag and EntityFlag.FLAG_INVULNERABLE) or 17179869184
local function spawnHarassEyes(boss)
    for k = 1, CFG.harassmentCount do
        local off = Vector((k == 1) and -120 or 120, -40)
        local eye = Isaac.Spawn(CFG.harassmentEyeType, CFG.harassmentEyeVariant, 0,
            boss.Position + off, Vector.Zero, nil)
        local ed = eye:GetData()
        ed.apoHarassBorn = frame()
        if eye.HitPoints < CFG.harassmentEyeHpFloor then
            eye.MaxHitPoints = CFG.harassmentEyeHpFloor
            eye.HitPoints = CFG.harassmentEyeHpFloor
        end
        local okInv, invErr = pcall(function() eye:AddEntityFlags(FLAG_INVULN) end)
        log("harass eye spawn f=%d idx=%d type=%s hp=%.0f invuln=%s", frame(), k,
            entDesc(eye), eye.HitPoints, okInv and "yes" or ("FAIL " .. tostring(invErr)))
    end
end

-- 引擎染色变体判定（champion / boss color / 非 0 SubType）：染色在渲染管线里，直写 spr.Color 无效。
-- startCharge 有自己的内联判定（champIdx/bossIdx 要进 charge start 日志），这里给 fireVolley 用
local function bossEngineTinted(boss)
    local isChamp = false
    if boss.IsChampion then isChamp = boss:IsChampion() end
    local okIdx, bIdx = pcall(function() return boss:GetBossColorIdx() end)
    return isChamp or ((okIdx and bIdx) or -1) >= 0 or ((boss.SubType or 0) ~= 0)
end

-- ⚠ 本构建枚举缺失坑（同 LaserSubType.RING 先例）：TearFlags.TEAR_EXPLOSIVE 兜底 1<<12。
-- m1.27：TEAR_EXPLOSIVE 路线已废弃——ProjectileParams 无该成员、EntityTear 打上后引擎对
-- 敌对泪弹也不执行落地爆炸（实测），爆炸改走自管引爆（POST_PROJECTILE_UPDATE 轮询）
local TEARFLAG_EXPLOSIVE = (TearFlags and TearFlags.TEAR_EXPLOSIVE) or 4096

local function fireVolley(boss, spreadDeg, ringCount)
    local p = nearestPlayer(boss)
    if not p then return end
    local predicted = p.Position + p.Velocity * CFG.volleyLeadFrames
    local origin = boss.Position + HEAD_OFFSET
    local dir = predicted - origin
    if dir:Length() < 1 then dir = Vector(1, 0) end
    dir = dir:Normalized()
    local params = ProjectileParams()
    params.VelocityMulti = 1
    params.FallingAccelModifier = 0
    params.FallingSpeedModifier = 0
    params.GridCollision = false            -- 穿墙（月领主弹幕同款）
    params.Scale = 2.2
    -- m1.10：弹幕跟随 boss 颜色——普通出硫磺火红弹，绿变体出绿弹（与绿环同思路：引擎管的变体我们直写）
    local vc = bossEngineTinted(boss) and CFG.volleyBoltColorTinted or CFG.volleyBoltColor
    params.Color = Color(vc[1], vc[2], vc[3], vc[4], vc[5], vc[6], vc[7])
    params.Variant = CFG.volleyBoltVariant
    local mode = (ProjectileMode and ProjectileMode.PROJECTILE_MOVE) or 1
    local n = ringCount or CFG.volleyBoltsPerVolley
    local speed = ringCount and CFG.volleyRingSpeed or CFG.volleySpeed
    if ringCount then
        -- m1.21：环弹=吐根酊式爆炸泪弹（TEAR_EXPLOSIVE，引擎自带落地引爆）——
        -- 绿 boss 原版同款攻击形态；抛物线射程由 LobUp/LobAccel 决定，颜色用指定的吐根酊绿
        -- ⚠ 本构建 ProjectileParams 无 TearFlags 成员（m1.20 实测 main.lua:932
        --   "no member named 'TearFlags'"）→ 不能在 params 上设，改到生成后逐弹打（见下方标记段）
        params.Color = Color(CFG.volleyRingColor[1], CFG.volleyRingColor[2], CFG.volleyRingColor[3],
                             CFG.volleyRingColor[4], CFG.volleyRingColor[5], CFG.volleyRingColor[6],
                             CFG.volleyRingColor[7])
        params.FallingSpeedModifier = CFG.volleyRingLobUp
        params.FallingAccelModifier = CFG.volleyRingLobAccel
    end
    -- m1.17：ringCount 时为全向环形弹——绝对角度均分 360°（不随弹道轴旋转），随机相位防背板
    local ringPhase = math.random(0, 359)
    for k = 1, n do
        local vx, vy
        if ringCount then
            local av = math.rad(ringPhase + (k - 1) * (360 / n))
            vx, vy = math.cos(av), math.sin(av)
        else
            local off = 0
            if n > 1 then off = ((k - 1) / (n - 1) - 0.5) * 2 * CFG.volleySpreadDeg end
            local a = math.rad((spreadDeg or 0) + off)
            vx = dir.X * math.cos(a) - dir.Y * math.sin(a)
            vy = dir.X * math.sin(a) + dir.Y * math.cos(a)
        end
        boss:FireProjectiles(origin, Vector(vx, vy) * speed, mode, params)
    end
    -- 生成后立刻补伤害/标记（ProjectileParams 无 Damage 字段）
    -- m1.23：不被 INIT 打标跳过——已标记的环弹也要补 boom 数据（m1.22 静默失败的根因）
    for _, ent in ipairs(Isaac.FindInRadius(origin, 80, EntityPartition.PROJECTILE)) do
        local pr = ent:ToProjectile()
        if pr and pr.Variant == CFG.volleyBoltVariant then
            local pd = pr:GetData()
            if not pd.isVolley then
                pd.isVolley = true
                pd.age = 0
                pr.CollisionDamage = CFG.volleyDamage
            end
            if ringCount then
                pd.isRingBoom = true
                pd.ringOwner = boss
                pd.ringBoomDmg = CFG.volleyRingBoomDamage
                -- m1.27：不再打 TearFlags——实测两处均不可用（ProjectileParams 无成员、
                -- EntityTear 打上后引擎对敌对泪弹也不执行落地爆炸），爆炸走自管引爆
            end
        end
    end
    if ringCount then
        log("volley ring fired f=%d bolts=%d phase=%d", frame(), n, ringPhase)
    else
        log("volley fired f=%d bolts=%d spread=%+.1f", frame(), n, spreadDeg or 0)
    end
end

local function startVolley(boss)
    local d = boss:GetData()
    d.sweepState = "volley"
    d.volleyTotal = CFG.volleyWindowFrames
    d.sweepT = CFG.volleyWindowFrames
    d.volleyFires = 0
    d.frozenPos = Vector(boss.Position.X, boss.Position.Y)
    log("volley start f=%d boltsPer=%d speed=%d lead=%d tinted=%s", frame(),
        CFG.volleyBoltsPerVolley, CFG.volleySpeed, CFG.volleyLeadFrames,
        tostring(bossEngineTinted(boss)))
end

-- 窗口状态总清（死亡释放用）：清状态数据 + 恢复颜色。
-- 预警线不 Remove（与各窗口结束路径一致，让它按 Timeout 自然过期）；
-- 释放后引擎会逐帧恢复预警线默认伤害，但 TAKE_DMG 拦截在结算点兜底，不会漏伤。
local function clearWindowState(npc, why)
    local d = npc:GetData()
    log("window released f=%d why=%s state=%s", frame(), why, tostring(d.sweepState))
    d.sweepState = nil
    d.sweepT = nil
    d.burstT = nil
    d.burstTotal = nil
    d.burstSpawned = nil
    d.aimAxis = nil
    d.aimSpecs = nil
    d.aimLasers = nil
    d.crossBase = nil
    d.crossAimLasers = nil
    d.frozenPos = nil
    resetBossColor(npc)
end

local function sweepEnforce(npc)
    local d = npc:GetData()
    if not d.sweepState then return end
    -- boss 在窗口内死亡 → 立即释放：下面的每帧 Play 会覆盖 Death 动画（尸体永远卡蓄力帧的根因）
    if npc:IsDead() then
        clearWindowState(npc, "boss dead")
        return
    end
    if d.frozenPos then
        npc.Position = d.frozenPos
    end
    npc.Velocity = Vector(0, 0)
    local spr = npc:GetSprite()
    spr:Play(CFG.sweepAnim, true)
    local f
    if d.sweepState == "charge" or d.sweepState == "burstCharge"
       or d.sweepState == "crossCharge" or d.sweepState == "vacuum" then
        local phaseTotal = CFG.sweepChargeFrames
        if d.sweepState == "burstCharge" then phaseTotal = CFG.burstChargeFrames end
        if d.sweepState == "crossCharge" then phaseTotal = CFG.crossChargeFrames end
        if d.sweepState == "vacuum" then phaseTotal = CFG.vacuumFrames end
        local elapsed = phaseTotal - (d.sweepT or 0)
        local p = math.min(1, elapsed / CFG.sweepAnimChargeFrames)
        f = math.floor(p * CFG.sweepAnimChargeEnd)
        -- 蓄力全身变红：
        --   普通 68.1.0 → 直写 spr.Color（本回调在 MC_POST_UPDATE = 渲染前最后一道，能压住 AI 染色）
        --   引擎染色变体 → POST_RENDER 重画身体层（见 renderChargeOverlay）
        -- ⚠ 不要用 SetColor 队列去压引擎染色：实测任意 priority 都无效，直写同样无效。
        local pulse = 0.5 + 0.5 * math.sin(npc.FrameCount * 0.5)
        local g = CFG.sweepPulseTintG
        local off = CFG.sweepPulseOffsetMin
            + (CFG.sweepPulseOffsetMax - CFG.sweepPulseOffsetMin) * pulse
        if not d.useOverlay then
            spr.Color = Color(1, g, g, 1, off, 0, 0)
        end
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
        -- m1.14：十字旋转期 boss 保持蓄力红脉冲（用户指定）——普通直写；引擎染色变体走 POST_RENDER
        if d.sweepState == "cross" then
            local pulse = 0.5 + 0.5 * math.sin(npc.FrameCount * 0.5)
            local g = CFG.sweepPulseTintG
            local off = CFG.sweepPulseOffsetMin
                + (CFG.sweepPulseOffsetMax - CFG.sweepPulseOffsetMin) * pulse
            if not d.useOverlay then
                spr.Color = Color(1, g, g, 1, off, 0, 0)
            end
        end
    end
    spr:SetFrame(f)
    -- m1.16：真空吸附——每帧把玩家往 boss 拉（叠加速度，摩擦自然限速；背向跑可挣脱）
    if d.sweepState == "vacuum" then
        for _, pEnt in ipairs(Isaac.FindInRadius(npc.Position, CFG.vacuumMaxDistance,
                                                 EntityPartition.PLAYER)) do
            local p = pEnt:ToPlayer()
            if p then
                local pull = npc.Position - p.Position
                if pull:Length() > 1 then
                    p.Velocity = p.Velocity + pull:Normalized() * CFG.vacuumPull
                end
            end
        end
    end
end

-- ============ 压制窗口内的其他原版攻击 ============

-- 分档染色：普通 68.1.0 直写 spr.Color（AI 不染色，直写有效）；
-- overlay 变体（68.1.1）由 renderChargeOverlay 的 tier 分支在 POST_RENDER 处理。
local function applyTierTint(boss)
    local d = boss:GetData()
    if not d.hpTier or d.hpTier < 1 then return end
    if d.sweepState == "charge" or d.sweepState == "burstCharge"
       or d.sweepState == "crossCharge" or d.sweepState == "cross"
       or d.sweepState == "vacuum" then return end -- 蓄力/十字/真空脉冲优先
    if d.useOverlay then return end
    local c = (d.hpTier == 2) and CFG.tierTintHot or CFG.tierTintDark
    boss:GetSprite().Color = Color(c[1], c[2], c[3], 1, c[4], c[5], c[6])
end

local function suppressWindowAttack(ent)
    -- m1.9：豁免只认 isVolley 标记。原来按 Variant 豁免，但弹矢 variant 回 0 后与原版弹同形，
    -- 按 variant 豁免会让 boss 窗口内的所有原版弹漏过压制
    if ent.Type == EntityType.ENTITY_PROJECTILE and ent:GetData().isVolley then
        return
    end
    local src = ent.SpawnerEntity
    if src and src:Exists() and src.Type == BOSS_TYPE and src.Variant == BODY_VARIANT
       and src:GetData().sweepState then
        ent.CollisionDamage = 0
        ent:Remove()
    end
end

-- 眼睛（68.11）在窗口内被吐出 → 直接清掉（"期间不进行其他攻击"）
mod:AddCallback(ModCallbacks.MC_POST_NPC_INIT, function(_, npc)
    -- m1.25：M1.5 序章——Peep(68.0) 加强版（血量接管 + 形态锚标记；AI 完全原版=阶段 1 机动）
    if CFG.dualFormEnabled and npc.Type == BOSS_TYPE and npc.Variant == PEEP_VARIANT then
        pcall(function()
            npc.MaxHitPoints = CFG.peepFormHp
            npc.HitPoints = CFG.peepFormHp
        end)
        npc:GetData().apoPeepForm = true
        log("peep form spawn f=%d hp=%.0f", frame(), npc.HitPoints or -1)
        return
    end
    if npc.Type ~= BOSS_TYPE then return end
    if npc.Variant == BODY_VARIANT then
        applyHealth(npc)
        return
    end
    -- m1.26：Peep 形态召唤的眼睛（68.10.x，降血阈值弹出）→ 武装为吐泪射手
    if npc.Variant == 10 then
        if CFG.eyeShooterEnabled then
            local src = npc.SpawnerEntity
            if src and src:Exists() and src:GetData().apoPeepForm then
                npc:GetData().apoEyeShooter = true
                log("eye shooter armed f=%d type=%s", frame(), entDesc(npc))
            end
        end
        return
    end
    if npc.Variant ~= EYE_VARIANT then return end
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
if ModCallbacks.MC_POST_PROJECTILE_UPDATE then
    mod:AddCallback(ModCallbacks.MC_POST_PROJECTILE_UPDATE, function(_, proj)
        local d = proj:GetData()
        if not d.isVolley then return end
        d.age = (d.age or 0) + 1
        -- m1.22：环弹落地自爆——下落中（FallingSpeed>0）且高度触地前一拍（Height<=6）引爆。
        -- 我们先 Remove，引擎的静默消亡（无视 TEAR_EXPLOSIVE）就不会发生，恒单次爆炸
        if d.isRingBoom then
            local okH, h = pcall(function() return proj.Height end)
            local okF, fs = pcall(function() return proj.FallingSpeed end)
            if okH and okF and type(h) == "number" and type(fs) == "number"
               and fs > 0 and h <= 6 then
                local okBoom = pcall(function()
                    Isaac.Explode(proj.Position, d.ringOwner, d.ringBoomDmg or CFG.volleyRingBoomDamage)
                end)
                log("ring boom f=%d ok=%s pos=(%.0f,%.0f)", frame(), tostring(okBoom),
                    proj.Position.X, proj.Position.Y)
                proj:Remove()
                return
            end
            -- m1.23：遥测——h/fs 的实际取值与语义没实证过，不炸时靠这个校准阈值
            if d.age % 10 == 0 then
                log("ring tear f=%d age=%d h=%s fs=%s", frame(), d.age, tostring(h), tostring(fs))
            end
        end
        if d.age % 10 == 0 then
            log("volley bolt life f=%d age=%d pos=(%.0f,%.0f) vel=(%.1f,%.1f)",
                frame(), d.age, proj.Position.X, proj.Position.Y, proj.Velocity.X, proj.Velocity.Y)
        end
    end)
    log("bolt lifetime tracking via POST_PROJECTILE_UPDATE")
else
    log("WARN: MC_POST_PROJECTILE_UPDATE missing -> no bolt lifetime tracking")
end

-- m1.9：幻影矢 variant 0 与原版弹同形，压制豁免只能认 isVolley 标记。
-- fireVolley 的 FindInRadius 补标发生在 FireProjectiles 返回之后，而 INIT 回调在其间先触发，
-- 所以这里按"volley 窗口内 + 头部弹幕原点附近"即时打标并补伤害，防止自家弹被窗口压制误杀
--（INIT 若在本构建不触发，则由 fireVolley 的 FindInRadius 补标兜底，两条路都闭环）。
local function markVolleyBolt(proj)
    local pd = proj:GetData()
    if pd.isVolley then return end
    local EPS = 40  -- 出生点容差（px）：INIT 帧弹最多走出约一个弹速的距离
    for _, e in ipairs(Isaac.FindByType(BOSS_TYPE, BODY_VARIANT, -1)) do
        local b = e:ToNPC()
        local bd = b and b:GetData()
        if b and bd and bd.sweepState == "volley"
           and (proj.Position - (b.Position + HEAD_OFFSET)):Length() <= EPS then
            pd.isVolley = true
            pd.age = 0
            proj.CollisionDamage = CFG.volleyDamage
            -- m1.23：环弹识别——volleyFires>=4 = 收尾环阶段发的。m1.22 静默失败根因：
            -- 环弹在此处已被 INIT 打标，fireVolley 标记段的 not isVolley 条目整段跳过
            -- → isRingBoom/TearFlags 从未生效 → 轮询空转、落地不炸
            if bd.volleyFires ~= nil and bd.volleyFires >= 4 and CFG.volleyRingCount > 0 then
                pd.isRingBoom = true
                pd.ringOwner = b
                pd.ringBoomDmg = CFG.volleyRingBoomDamage
            end
            return
        end
    end
end

if ModCallbacks.MC_POST_PROJECTILE_INIT then
    mod:AddCallback(ModCallbacks.MC_POST_PROJECTILE_INIT, function(_, proj)
        markVolleyBolt(proj)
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

-- ============ 每帧驱动（攻击调度） ============

mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, function(_, npc)
    -- 小眼骚扰的限时回收（只看 apoHarassBorn 标记，不区分变体）
    local hd = npc:GetData()
    if hd.apoHarassBorn then
        local age = frame() - hd.apoHarassBorn
        if age > CFG.harassmentEyeLifeFrames then
            npc:Remove()
            return
        end
        if age == 30 or age == 150 or age == 330 then
            log("harass eye alive age=%d pos=(%.0f,%.0f) hp=%.0f",
                age, npc.Position.X, npc.Position.Y, npc.HitPoints)
        end
    end
    -- m1.26：Peep 召唤眼吐泪（对最近玩家直射；弹的 Spawner=眼，不受 boss 窗口压制）
    if CFG.eyeShooterEnabled and npc.Type == BOSS_TYPE and npc.Variant == 10
       and npc:GetData().apoEyeShooter then
        local sd = npc:GetData()
        -- m1.31：两段式——预警激光（无害，isAim → TAKE_DMG 拦截）到点后同角度真激光
        if sd.eyeLaserAt and frame() - sd.eyeLaserAt >= CFG.eyeShooterWarnFrames then
            local okL, laser = pcall(EntityLaser.ShootAngle,
                LaserVariant.THIN_RED, npc.Position, sd.eyeLaserAngle,
                CFG.eyeShooterLaserFrames, Vector.Zero, npc)
            if okL and laser then
                laser.CollisionDamage = CFG.eyeShooterDamage
                log("eye laser fire f=%d angle=%.1f", frame(), sd.eyeLaserAngle)
            end
            sd.eyeLaserAt = nil
        end
        sd.eyeShootT = (sd.eyeShootT or CFG.eyeShooterInterval) - 1
        if sd.eyeShootT <= 0 then
            sd.eyeShootT = CFG.eyeShooterInterval
            local p = nearestPlayer(npc)
            if p then
                local angle = (p.Position - npc.Position):GetAngleDegrees()
                local okW, warn = pcall(EntityLaser.ShootAngle,
                    LaserVariant.THIN_RED, npc.Position, angle,
                    CFG.eyeShooterWarnFrames, Vector.Zero, npc)
                if okW and warn then
                    warn.CollisionDamage = 0
                    warn:GetData().isAim = true   -- 预警期无害（TAKE_DMG ① + ③ 分支双保险）
                    sd.eyeLaserAt = frame()
                    sd.eyeLaserAngle = angle
                    log("eye laser warn f=%d angle=%.1f", frame(), angle)
                end
            end
        end
    end
    -- m1.28：Peep 阶段技能——①跳跃落地冲击环 ②定时吐根酊抛射（AI 仍完全原版=机动）
    if npc.Type == BOSS_TYPE and npc.Variant == PEEP_VARIANT
       and npc:GetData().apoPeepForm then
        local ppd = npc:GetData()
        -- ① 落地冲击环：JumpDown 帧跨过落地帧（边沿判定，同 Bloat 跳跃震波；Peep anm2 与 Bloat 同构）
        local okAnim, animName = pcall(function() return npc:GetSprite():GetAnimation() end)
        local landedNow = false
        local landFrame = -1
        if okAnim and animName == "JumpDown" then
            local okF, fr = pcall(function() return npc:GetSprite():GetFrame() end)
            if okF then
                landFrame = fr
                if not ppd.peepJumpTrack then
                    ppd.peepJumpTrack = true
                    -- m1.30（B 三段连招第②段）：进入下落 = 空中吐环
                    --（血量≤peepComboHpFrac 后每次跳跃触发；第③段落地冲击环走原有 peep shock）
                    if CFG.peepComboEnabled
                       and (npc.HitPoints or 0) <= CFG.peepFormHp * CFG.peepComboHpFrac then
                        firePeepRing(npc)
                    end
                elseif (ppd.peepJumpPrevFrame or 0) < CFG.jumpLandFrame and fr >= CFG.jumpLandFrame then
                    landedNow = true
                end
                ppd.peepJumpPrevFrame = fr
            end
        else
            ppd.peepJumpTrack = nil
        end
        if CFG.peepShockEnabled and landedNow and nearestPlayer(npc) then
            spawnBurstRing(npc, 1, CFG.peepRingMaxRadius)
            log("peep shock f=%d frame=%d", frame(), landFrame)
        end
        -- ② 定时远程技能：天降血雨（m1.29；旧吐根酊抛射 peepLobEnabled=false 可切回）
        if CFG.peepLobEnabled then
            ppd.peepLobT = (ppd.peepLobT or CFG.peepLobInterval) - 1
            if ppd.peepLobT <= 0 then
                ppd.peepLobT = CFG.peepLobInterval
                local p = nearestPlayer(npc)
                if p then
                    firePeepLob(npc, p)
                end
            end
        elseif CFG.peepRainEnabled then
            ppd.peepRainT = (ppd.peepRainT or CFG.peepLobInterval) - 1
            if ppd.peepRainT <= 0 then
                ppd.peepRainT = CFG.peepLobInterval
                local p = nearestPlayer(npc)
                if p then
                    fireBloodRain(npc, p)
                end
            end
        end
    end
    if npc.Type ~= BOSS_TYPE or npc.Variant ~= BODY_VARIANT then return end
    local d = npc:GetData()

    -- boss 死亡/尸体：立即释放窗口并跳过全部 AI 侧逻辑
    --（不然尸体继续走状态机：窗口内死亡仍会推进开火/放弹，空闲计时还会给尸体再开窗）
    if npc:IsDead() then
        if d.sweepState then
            clearWindowState(npc, "boss dead (npc-update)")
        end
        return
    end

    -- 落地震波（m1.15 再修时机）：m1.14 的 fr >= threshold 是**电平**判定——JumpDown 收尾后帧
    -- 停在 67，起跳瞬间动画名若还没切走，条件恒真 → 实测"刚起跳就放环"。改为**边沿**判定：
    -- 只在 JumpDown 动画的帧"跨过"落地帧（jumpLandFrame）那一拍触发；动画切走即重置跟踪。
    local okAnim, animName = pcall(function() return npc:GetSprite():GetAnimation() end)
    local landedNow = false
    if okAnim and animName == "JumpDown" then
        local okF, fr = pcall(function() return npc:GetSprite():GetFrame() end)
        if okF then
            if not d.jumpDownTracking then
                d.jumpDownTracking = true
            elseif (d.jumpDownPrevFrame or 0) < CFG.jumpLandFrame
               and fr >= CFG.jumpLandFrame then
                landedNow = true
            end
            d.jumpDownPrevFrame = fr
        end
    else
        d.jumpDownTracking = nil
    end
    if CFG.jumpShockEnabled and d.sweepState == nil and landedNow and nearestPlayer(npc)
       and (d.hpTier or 0) >= CFG.jumpShockMinTier then
        d.jumpShockLeft = CFG.jumpShockRings
        d.jumpShockT = 0
        log("jump shock trigger f=%d frame=%d", frame(), d.jumpDownPrevFrame or -1)
    end
    if (d.jumpShockLeft or 0) > 0 then
        local st = d.jumpShockT or 0
        if st <= 0 then
            spawnBurstRing(npc, CFG.burstRingCount - d.jumpShockLeft + 1)
            d.jumpShockLeft = d.jumpShockLeft - 1
            if d.jumpShockLeft > 0 then
                d.jumpShockT = CFG.burstRingSpacing
            else
                d.jumpShockLeft = nil
                d.jumpShockT = nil
            end
        else
            d.jumpShockT = st - 1
        end
    end

    -- 血量分档：66%/33% 换档 → 换色（POST_UPDATE 直写 / POST_RENDER overlay）+ 立刻安排一轮环爆
    local frac = npc.HitPoints / npc.MaxHitPoints
    local tier = (frac <= 0.33) and 2 or ((frac <= 0.66) and 1 or 0)
    if tier > (d.hpTier or 0) then
        log("tier up f=%d tier=%d (hp %.0f/%.0f)", frame(), tier, npc.HitPoints, npc.MaxHitPoints)
        d.hpTier = tier
        d.nextAttack = "burst"
        if d.sweepState == nil then d.idleT = math.min(d.idleT or 1, 1) end
        -- m1.31：换档召唤攻击苍蝇（替换"召唤眼+环"的低威胁组合；Duke of Flies 观感）
        if CFG.bloatFliesEnabled then
            for k = 1, CFG.bloatFlyCount do
                local fly = Isaac.Spawn(CFG.bloatFlyType, CFG.bloatFlyVariant, 0,
                    npc.Position + Vector((k == 1) and -30 or 30, -20), Vector.Zero, npc)
                log("bloat fly spawn f=%d tier=%d idx=%d type=%s",
                    frame(), tier, k, entDesc(fly))
            end
        end
    end

    -- 小眼骚扰：独立计时（骚扰眼 SpawnerEntity=nil，不会被窗口压制误杀）
    if CFG.harassmentEnabled then
        if not d.harassT then d.harassT = CFG.harassmentIntervalFrames end
        d.harassT = d.harassT - 1
        if d.harassT <= 0 and nearestPlayer(npc) then
            d.harassT = CFG.harassmentIntervalFrames
            spawnHarassEyes(npc)
        end
    end

    if d.sweepState then
        if enforceFallback then
            -- 降级路径：POST 钩子缺失时在 AI 前执行（会被 AI 同帧部分覆盖）
            sweepEnforce(npc)
        end
        d.sweepT = d.sweepT - 1
        if d.sweepState == "charge" then
            -- 缺陷④ 修法 B：这里**不再**重算角度（axis 在 startCharge 已锁定）。
            -- 每条预警线按自己 spawn 时记下的固定角度钉住，位置在整段蓄力里恒定不变。
            if d.aimLasers then
                for _, aim in ipairs(d.aimLasers) do
                    if aim and aim:Exists() then
                        holdAimLaser(aim, aim:GetData().aimAngleDeg)
                    end
                end
            end
            if d.sweepT <= 0 then
                d.sweepState = "fire"
                d.sweepT = CFG.sweepFireFrames
                fireSweep(npc)
            end
        elseif d.sweepState == "burstCharge" then
            d.burstT = d.burstT - 1
            if d.burstT <= 0 then
                d.sweepState = "burst"
                d.burstT = CFG.burstRingLifeFrames + (CFG.burstRingCount - 1) * CFG.burstRingSpacing
                d.burstTotal = d.burstT
                d.burstSpawned = 0
                log("burst rings begin f=%d rings=%d", frame(), CFG.burstRingCount)
            end
        elseif d.sweepState == "burst" then
            d.burstT = d.burstT - 1
            local elapsed = (d.burstTotal or 0) - d.burstT
            local shouldHave = math.min(CFG.burstRingCount,
                math.floor(elapsed / CFG.burstRingSpacing) + 1)
            while (d.burstSpawned or 0) < shouldHave do
                d.burstSpawned = (d.burstSpawned or 0) + 1
                spawnBurstRing(npc, d.burstSpawned)
            end
            if d.burstT <= 0 then
                log("window end f=%d anim=%s state=%s rings=%d", frame(),
                    tostring(npc:GetSprite():GetAnimation()), tostring(npc.State),
                    tostring(d.burstSpawned or 0))
                d.sweepState = nil
                d.burstT = nil
                d.burstSpawned = nil
                resetBossColor(npc)
            end
        elseif d.sweepState == "volley" then
            d.sweepT = d.sweepT - 1
            local elapsed = (d.volleyTotal or 0) - d.sweepT
            if d.volleyFires == nil then d.volleyFires = 0 end
            if d.volleyFires < 1 and elapsed >= CFG.volleyFireAt then
                d.volleyFires = 1
                fireVolley(npc, 0)
            elseif d.volleyFires < 2 and elapsed >= CFG.volleyFireAt + CFG.volleySpacingFrames then
                d.volleyFires = 2
                fireVolley(npc, CFG.volleySpreadDeg)
            elseif d.volleyFires < 3 and elapsed >= CFG.volleyFireAt + CFG.volleySpacingFrames * 2 then
                d.volleyFires = 3
                fireVolley(npc, -CFG.volleySpreadDeg)  -- 三轮扇面 0/+18/-18 交错成弹幕带
            elseif d.volleyFires < 4 and CFG.volleyRingCount > 0
                   and elapsed >= CFG.volleyFireAt + CFG.volleySpacingFrames * 3 then
                d.volleyFires = 4
                fireVolley(npc, 0, CFG.volleyRingCount)  -- m1.17：收尾全向环形弹（Hush 圆阵）
            end
            if d.sweepT <= 0 then
                log("window end f=%d anim=%s state=%s", frame(),
                    tostring(npc:GetSprite():GetAnimation()), tostring(npc.State))
                d.sweepState = nil
                resetBossColor(npc)
            end
        elseif d.sweepState == "crossCharge" then
            -- 预警线逐帧钉住（m1.18，同 charge 分支的 aim 保持逻辑）
            if d.crossAimLasers then
                for _, aim in ipairs(d.crossAimLasers) do
                    if aim and aim:Exists() then
                        holdAimLaser(aim, aim:GetData().aimAngleDeg)
                    end
                end
            end
            if d.sweepT <= 0 then
                d.sweepState = "cross"
                d.sweepT = CFG.crossWindowFrames
                fireCross(npc)
            end
        elseif d.sweepState == "cross" then
            -- 光束在 POST_LASER_UPDATE ②″ 逐帧旋转；这里只管窗口计时（sweepT 顶部统一递减）
            if d.sweepT <= 0 then
                log("window end f=%d anim=%s state=%s", frame(),
                    tostring(npc:GetSprite():GetAnimation()), tostring(npc.State))
                d.sweepState = nil
                resetBossColor(npc)
            end
        elseif d.sweepState == "vacuum" then
            -- 拉力在 sweepEnforce（POST_UPDATE）每帧施加；这里只管计时与交接
            if d.sweepT <= 0 then
                d.sweepState = "burstCharge"
                d.burstT = CFG.burstChargeFrames
                log("vacuum end f=%d -> burst charge", frame())
            end
        elseif d.sweepT <= 0 then
            d.sweepState = nil
            d.aimAxis = nil
            d.aimSpecs = nil
            d.aimLasers = nil
            resetBossColor(npc)
            -- 打 anim/state：若窗口结束时 boss 卡在跳跃动画里，这里能直接看出来
            log("window end f=%d anim=%s state=%s", frame(),
                tostring(npc:GetSprite():GetAnimation()), tostring(npc.State))
        end
    else
        -- 首次初始化单独赋值：写成 (d.idleT or CFG.x) - 1 会让首轮少一帧
        if not d.idleT then d.idleT = CFG.attackIdleFrames end
        d.idleT = d.idleT - 1
        if d.idleT <= 0 and nearestPlayer(npc) then
            local ok, why, anim, state = sweepGate(npc)
            if ok then
                d.idleT = CFG.attackIdleFrames
                d.gateLogAt = nil
                log("gate pass f=%d anim=%s state=%s vel=%.2f",
                    frame(), tostring(anim), tostring(state), npc.Velocity:Length())
                local want = d.nextAttack or "sweep"
                if want == "burst" and CFG.burstEnabled then
                    startBurst(npc)
                    d.nextAttack = CFG.volleyEnabled and "volley" or (CFG.crossEnabled and "cross" or "sweep")
                elseif want == "volley" and CFG.volleyEnabled then
                    startVolley(npc)
                    d.nextAttack = CFG.crossEnabled and "cross" or (CFG.vacuumEnabled and "vacuum" or "sweep")
                elseif want == "cross" and CFG.crossEnabled then
                    startCross(npc)
                    d.nextAttack = CFG.vacuumEnabled and "vacuum" or "sweep"
                elseif want == "vacuum" and CFG.vacuumEnabled then
                    startVacuum(npc)
                    d.nextAttack = "sweep"
                else
                    startCharge(npc)
                    d.nextAttack = CFG.burstEnabled and "burst" or (CFG.volleyEnabled and "volley" or "sweep")
                end
            else
                -- 顺延一帧重试（不是重置整个间隔，否则会一直等不到窗口）
                d.idleT = 1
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

-- m1.24：Bloat 形态登场（换体终点；NPC_INIT 的 applyHealth 因 override 关闭为 no-op，这里显式接管）
local function spawnBloatForm(pos)
    local bloat = Isaac.Spawn(BOSS_TYPE, BODY_VARIANT, 0, pos, Vector.Zero, nil):ToNPC()
    if bloat then
        bloat.MaxHitPoints = CFG.bossMaxHp
        bloat.HitPoints = CFG.bossMaxHp
        bloat:GetData().apoBloatForm = true
    end
    log("bloat form enters f=%d hp=%d pos=(%.0f,%.0f)", frame(), CFG.bossMaxHp, pos.X, pos.Y)
    return bloat
end

-- m1.26：换体演出状态（与眼睛存亡解耦——m1.25 实测眼睛被玩家打死后换体永久卡死）
local formSwap = nil  -- { deadline=, pos= }

if ModCallbacks.MC_POST_UPDATE then
    enforceFallback = false
    mod:AddCallback(ModCallbacks.MC_POST_UPDATE, function(_)
        local anyWindow = false
        for _, ent in ipairs(Isaac.FindByType(BOSS_TYPE, BODY_VARIANT, -1)) do
            local boss = ent:ToNPC()
            if boss then
                sweepEnforce(boss)
                applyTierTint(boss)
                if boss:GetData().sweepState then anyWindow = true end
            end
        end
        -- m1.26：M1.5 换体序列——Peep 被致死拦截 → 眼睛弹出+屏震 → formEyeFrames 后 Bloat 登场
        --（计时与眼睛存亡解耦：眼睛被击杀/移除也按时换体，防软锁）
        for _, ent in ipairs(Isaac.FindByType(BOSS_TYPE, PEEP_VARIANT, -1)) do
            local peep = ent:ToNPC()
            local pd = peep and peep:GetData()
            if peep and pd and pd.apoFormDown and not pd.apoFormStarted then
                pd.apoFormStarted = true
                local pos = peep.Position
                local eye = Isaac.Spawn(BOSS_TYPE, EYE_VARIANT, 0, pos, Vector.Zero, nil)
                Game():ShakeScreen(12, 10)  -- Mama Mega 同款（§五 已证参数）
                peep:Remove()
                if eye then
                    eye:AddEntityFlags(FLAG_INVULN)
                    pcall(function()
                        -- 兜底不可杀：FLAG 数值本构建未验证，血量接管必定有效
                        eye.MaxHitPoints = 50000
                        eye.HitPoints = 50000
                    end)
                    eye:GetData().apoFormEye = true
                    log("form transition start f=%d eye spawned", frame())
                else
                    log("WARN: form eye spawn failed f=%d -> direct swap", frame())
                end
                formSwap = { deadline = frame() + CFG.formEyeFrames, pos = pos }
            end
        end
        if formSwap and frame() >= formSwap.deadline then
            local pos = formSwap.pos
            for _, ent in ipairs(Isaac.FindByType(BOSS_TYPE, EYE_VARIANT, -1)) do
                local eye = ent:ToNPC()
                if eye and eye:GetData().apoFormEye then
                    pos = eye.Position   -- 眼睛还活着则以它的当前位置登场
                    eye:Remove()
                end
            end
            -- m1.32：清理 Peep 阶段的原版召唤眼（68.10）——原版规则"眼随 Peep 死亡消亡"，
            -- 我们是移除非死亡 → 手动清；否则无敌召唤眼会带科技激光塔进入整个 Bloat 战
            for _, ent in ipairs(Isaac.FindByType(BOSS_TYPE, 10, -1)) do
                local eye10 = ent:ToNPC()
                if eye10 and eye10:GetData().apoEyeShooter then
                    eye10:Remove()
                end
            end
            spawnBloatForm(pos)
            formSwap = nil
        end
        -- m1.5c 普查：环爆圈（isVolley）与骚扰眼（harassment 类型）存活普查（每 15 帧，仅有存活时记录）
        if frame() % 15 == 0 then
            local nb, ne = 0, 0
            for _, ent in ipairs(Isaac.FindByType(EntityType.ENTITY_PROJECTILE, CFG.volleyBoltVariant, -1)) do
                local pr = ent:ToProjectile()
                if pr and pr:GetData().isVolley then
                    nb = nb + 1
                end
            end
            for _, ent2 in ipairs(Isaac.FindByType(CFG.harassmentEyeType, CFG.harassmentEyeVariant, -1)) do
                ne = ne + 1
            end
            if nb > 0 or ne > 0 then
                log("census f=%d volleyBolts=%d harassEyes=%d", frame(), nb, ne)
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

-- ============ 激光 ============

mod:AddCallback(ModCallbacks.MC_POST_LASER_UPDATE, function(_, laser)
    local d = laser:GetData()

    -- ⓪ 诊断：每条"非本 mod"的激光只记一次真实参数（抓原版参数时把 CFG.logForeignLasers 打开）
    if CFG.logForeignLasers and not d.foreignLog
       and not d.isSweep and not d.isAim and not d.isBurstRing and not d.isCross then
        d.foreignLog = true
        log("laser v=%d st=%d radius=%.2f maxdist=%s len=%.1f timeout=%s dmg=%.1f parent=%s spawner=%s",
            laser.Variant, laser.SubType, laser.Radius or -1,
            tostring(laser.MaxDistance), laser.LaserLength or -1,
            tostring(laser.Timeout), laser.CollisionDamage or -1,
            ownerDesc(laser, "Parent"), ownerDesc(laser, "SpawnerEntity"))
    end

    -- ① 窗口内压制：boss 的任何激光（含窗口前生成的）一律清掉
    --    原版 AI 只要"看到"玩家就开火，定身拦不住；漏一帧就会看到一束短命硫磺火
    if not d.isSweep and not d.isAim and not d.isBurstRing and not d.isCross then
        if bossInWindow(laser) then
            killBossLaser(laser, "laser-update")
            return
        end
        -- 兜底诊断：窗口开着却有"有伤害的激光"没被压制 → 说明归属判定还有漏洞
    if CFG.logSuppressedLasers and not d.missLog and not d.isEyeRing and not d.isBurstRing
       and not laserOwnedByHarass(laser)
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

    -- ② 接力扫：逐帧驱动角度（AngleDegrees 为权威、SetActiveRotation 兜底换算）
    --    每条激光读自己的 sweepStart / sweepDir / sweepArc，互不干扰
    if d.isSweep then
        -- boss 在窗口内被打死 → 无主光束立刻清掉（否则还会扫完剩下几十帧、继续造成伤害）
        local owner = d.owner
        if not (owner and owner:Exists() and not owner:IsDead()) then
            laser.CollisionDamage = 0
            laser:Remove()
            return
        end
        d.age = (d.age or 0) + 1
        local arc = d.sweepArc or CFG.sweepArcDegrees
        local t = math.min(d.age / CFG.sweepFireFrames, 1)
        local target = d.sweepStart + d.sweepDir * arc * t
        laser.AngleDegrees = target
        laser:SetActiveRotation(0, target,
            d.sweepDir * arc / CFG.sweepFireFrames, false)
        laser.CollisionDamage = (d.age > CFG.sweepGraceFrames) and CFG.sweepDamage or 0
        if d.age == CFG.sweepGraceFrames then
            log("damage on f=%d idx=%s (age=%d angle=%.1f)",
                frame(), tostring(d.sweepIdx), d.age, target)
        end
    end

    -- ②′ 向心环爆：半径/伤害逐帧自驱动（subtype 3 绑 NPC parent 引擎不自动收缩）
    --    boss 在窗口内被打死 → 无主圈立刻清掉（同 ② 的无主光束处理）
    if d.isBurstRing then
        local owner = d.owner
        if not (owner and owner:Exists() and not owner:IsDead()) then
            laser.CollisionDamage = 0
            laser:Remove()
            return
        end
        d.age = (d.age or 0) + 1
        local t = math.min(d.age / CFG.burstRingLifeFrames, 1)
        local maxR = d.ringMaxRadius or CFG.burstRingMaxRadius
        laser.Radius = CFG.burstRingMinRadius + (maxR - CFG.burstRingMinRadius) * t
        laser.CollisionDamage = (d.age > CFG.burstRingGraceFrames) and CFG.burstRingDamage or 0
        -- m1.11：圈色只写给普通变体（血红）。⚠ m1.9 起无条件逐帧直写，实测**会**覆盖引擎的
        -- boss 色传播（绿圈变红）——对激光的染色传播是逐帧的，本回调写入在它之后所以能赢。
        -- 绿变体（引擎染色）跳过写入 = 回退 m1.8 及以前的绿圈
        if not bossEngineTinted(owner) then
            local rt = CFG.burstRingTint
            laser:GetSprite().Color = Color(rt[1], rt[2], rt[3], rt[4], rt[5], rt[6], rt[7])
        end
        if d.age == CFG.burstRingGraceFrames + 1 then
            log("burst ring damage on f=%d idx=%s (age=%d radius=%.0f)",
                frame(), tostring(d.burstIdx), d.age, laser.Radius)
        end
    end

    -- ②″ 旋转十字：恒定角速度旋转（m1.13），束寿命 = Timeout（= crossWindowFrames）自然消失
    if d.isCross then
        local owner = d.owner
        if not (owner and owner:Exists() and not owner:IsDead()) then
            laser.CollisionDamage = 0
            laser:Remove()
            return
        end
        d.age = (d.age or 0) + 1
        local target = clampAngle(d.crossStart + d.crossDir * d.age * CFG.crossRotSpeed)
        laser.AngleDegrees = target
        laser:SetActiveRotation(0, target, d.crossDir * CFG.crossRotSpeed, false)
        laser.CollisionDamage = (d.age > CFG.sweepGraceFrames) and CFG.sweepDamage or 0
        if d.age == CFG.sweepGraceFrames + 1 then
            log("cross damage on f=%d idx=%s", frame(), tostring(d.crossIdx))
        end
    end

    -- ③ 预警线：只钉伤害/限长，**不移除**（移除在 fireSweep / holdAimLaser 兜底里）。
    --    ⚠ m1.2 起这只是"尽力而为"的第三道保险，**不是**缺陷③ 的修复点：
    --      引擎在 Laser:Update 内部结算碰撞伤害，本回调在其之后才触发，
    --      所以这里写的 0 最早下一帧生效，生成当帧的那一次伤害永远漏掉。
    --      真正的拦截在 MC_ENTITY_TAKE_DMG（见下方"引擎层伤害拦截"）。
    if d.isAim then
        laser.CollisionDamage = 0
        if (CFG.sweepBeamMaxDistance or 0) > 0 then
            laser.MaxDistance = CFG.sweepBeamMaxDistance
        end
    end
end)

-- ============ 引擎层伤害拦截（缺陷③ 的真正修复点） ============
-- 为什么只有这条路能修：Isaac 的激光碰撞伤害由 Laser:Update 在**引擎内部**结算，
-- MC_POST_LASER_UPDATE 在那之后才触发 → 我们在任何激光回调里写 CollisionDamage=0
-- 都只能影响下一帧，生成当帧、以及窗口首帧那一下必然穿过去（m00869 实测）。
-- MC_ENTITY_TAKE_DMG 是唯一在"结算伤害这件事发生时"同步触发的钩子，return false 即取消。
--
-- 只拦 **预警线**：判定条件 = 受害者是玩家 + 伤害来源是 ENTITY_LASER + 该激光打过 isAim 记号。
-- 开火束（isSweep）完全不受影响，sweepDamage → sweepGraceFrames → 伤害照旧。
-- 双重白名单（Type + 自定义标记）确保不会误伤原版激光、其他 mod 的激光或本体接触伤害。
local function isAimLaserSource(source)
    if not source then return false end
    local ok, srcType = pcall(function() return source.Type end)
    if not ok or srcType ~= EntityType.ENTITY_LASER then return false end
    local okEnt, ent = pcall(function() return source.Entity end)
    if not okEnt or not ent then return false end
    local okEx, ex = pcall(function() return ent:Exists() end)
    if not okEx or not ex then return false end
    local okLaser, laser = pcall(function() return ent:ToLaser() end)
    if not okLaser or not laser then return false end
    local ld = laser:GetData()
    return (ld ~= nil) and (ld.isAim == true)
end

if ModCallbacks.MC_ENTITY_TAKE_DMG then
    mod:AddCallback(ModCallbacks.MC_ENTITY_TAKE_DMG,
        function(_, entity, amount, flags, source, countdown)
            if not entity then return nil end
            local okType, etype = pcall(function() return entity.Type end)
            if not okType then return nil end
            -- ① 玩家 + 预警线 → 拦
            if etype == EntityType.ENTITY_PLAYER and isAimLaserSource(source) then
                local d = entity:GetData()
                local t = frame()
                if not d.aimBlockLogAt or t - d.aimBlockLogAt >= 30 then
                    d.aimBlockLogAt = t
                    log("blocked aim-laser damage f=%d amount=%.1f", t, amount or -1)
                end
                return false
            end
            -- ② boss + 骚扰眼弹幕 → 拦（阵营隔离）
            if etype == BOSS_TYPE then
                local okH, harassHit = pcall(function()
                    local s = source
                    for hop = 1, 2 do
                        if not s then return false end
                        local sd = s:GetData()
                        if sd and sd.apoHarassBorn then return true end
                        s = s.SpawnerEntity or s.Parent
                    end
                    return false
                end)
                if okH and harassHit then
                    local d2 = entity:GetData()
                    local t = frame()
                    if not d2.harassBlockLogAt or t - d2.harassBlockLogAt >= 30 then
                        d2.harassBlockLogAt = t
                        log("blocked harass-eye dmg to boss f=%d amount=%.1f", t, amount or -1)
                    end
                    return false
                end
            end
            -- ③ M1.5：Peep(68.0) 致死一击拦截（Peep 别真死——真死会触发 boss 房结算/开门）
            if CFG.dualFormEnabled and etype == BOSS_TYPE
               and (entity.Variant or 0) == PEEP_VARIANT
               and entity:GetData().apoPeepForm
               and (entity.HitPoints or 0) - (amount or 0) <= 0 then
                entity:GetData().apoFormDown = frame()
                log("peep form down f=%d hp=%.0f amount=%.1f", frame(),
                    entity.HitPoints or 0, amount or -1)
                return false
            end
            return nil
        end)
    log("aim damage block via MC_ENTITY_TAKE_DMG")
else
    log("WARN: MC_ENTITY_TAKE_DMG missing -> aim laser may still deal 1 first-frame hit")
end

-- ============ 蓄力预警线（仅 aimLineStyle="glow" 时自绘） ============
-- 默认 "vanilla" = 不画这里，只留引擎自己的 THIN_RED 激光（= 原版喷硫磺火前那条光束）。
-- 自绘的是硬边直线，叠在激光上会把原版质感盖掉。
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
            if d.sweepState == "charge" and d.aimLasers then
                -- 缺陷④ 修法 D：每条预警线按**自己那条束的真实起点角度**画，不再画一条瞄准线。
                local from = boss.Position + HEAD_OFFSET
                local pulse = 0.5 + 0.5 * math.sin(t * 0.5)
                local len = (CFG.sweepBeamMaxDistance or 0) > 0 and CFG.sweepBeamMaxDistance or 1200
                for _, aim in ipairs(d.aimLasers) do
                    if aim and aim:Exists() then
                        local ad = aim:GetData()
                        local a = ad.aimAngleDeg
                        if a then
                            local to = from + Vector.FromAngle(a) * len
                            local sa = Isaac.WorldToScreen(from)
                            local sb = Isaac.WorldToScreen(to)
                            Isaac.RenderLine(sa, sb, 1, 0.05, 0.05, 0.18 + 0.18 * pulse, 9)   -- 外辉光
                            Isaac.RenderLine(sa, sb, 1, 0.30, 0.22, 0.55 + 0.45 * pulse, 3)   -- 亮核
                            Isaac.RenderLine(sa, sb, 1, 0.85, 0.80, 0.75 + 0.25 * pulse, 1)   -- 高光芯
                        end
                    end
                end
            end
        end
    end
end

-- ============ 蓄力变红：overlay 重画（引擎接管颜色的变体专用） ============
-- 为什么必须这么干：68.1.1 是 **boss color 变体**（bosscolors.xml 的 suffix="_green" → 换绿色 PNG），
-- 引擎会接管它的实体颜色状态 —— Lua 侧 SetColor 队列（任意 priority）、直写 sprite.Color、
-- duration=-1 全部无效（实测：值写得进去、读得回来，肉眼零变化）。
-- 但 Sprite:RenderLayer() 是 Lua 主动发起的绘制，不经过实体渲染管线 → 颜色完全受我们控制。
-- 做法：把 boss 自己的 Sprite（帧已被 sweepEnforce 强制同步）在 POST_RENDER 再画一遍**身体层**，
-- 用红色 tint + 红光叠加脉动。影子层（1）不重画。详细论证见 HANDOFF §三·补八。
local overlayBroken = false

local function renderChargeOverlay()
    if overlayBroken then return end
    if type(Isaac.WorldToScreen) ~= "function" then
        overlayBroken = true
        log("ERROR: Isaac.WorldToScreen missing -> charge pulse overlay disabled")
        return
    end
    for _, ent in ipairs(Isaac.FindByType(BOSS_TYPE, BODY_VARIANT, -1)) do
        local boss = ent:ToNPC()
        if boss then
            local d = boss:GetData()
            if not boss:IsDead() and d.hpTier and d.hpTier >= 1 and d.useOverlay
               and d.sweepState ~= "charge" and d.sweepState ~= "crossCharge"
               and d.sweepState ~= "cross" and d.sweepState ~= "burstCharge"
               and d.sweepState ~= "vacuum" then
                -- 血量分档染色（overlay 变体）：66% 暗红 / 33% 白热，蓄力期让位给脉冲
                local spr = boss:GetSprite()
                local c = (d.hpTier == 2) and CFG.tierTintHot or CFG.tierTintDark
                local wp = boss.Position
                local okOff, po = pcall(function() return boss.PositionOffset end)
                if okOff and po then wp = wp + po end
                local pos = Isaac.WorldToScreen(wp) + CFG.overlayScreenOffset
                local saved = spr.Color
                spr.Color = Color(c[1], c[2], c[3], 1, c[4], c[5], c[6])
                local ok = pcall(function() spr:RenderLayer(0, pos) end)
                spr.Color = saved
                if not ok then
                    overlayBroken = true
                    log("ERROR: tier overlay RenderLayer failed -> tier tint disabled")
                end
            elseif not boss:IsDead() and d.useOverlay
               and (d.sweepState == "charge" or d.sweepState == "crossCharge" or d.sweepState == "cross"
                    or d.sweepState == "burstCharge" or d.sweepState == "vacuum") then
                local spr = boss:GetSprite()
                if not spr or type(spr.RenderLayer) ~= "function" then
                    overlayBroken = true
                    log("ERROR: Sprite:RenderLayer missing -> charge pulse overlay disabled")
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
    log("WARN: MC_POST_RENDER missing -> aim line drawn by laser entity only, charge pulse unavailable")
end

-- 诊断：本构建 EntityFlag 子集核实（FLAG_INVULNERABLE 缺失坑，兜底值见 spawnHarassEyes 上方）
if EntityFlag then
    for k, v in pairs(EntityFlag) do
        if string.find(k, "INVUL") then log("EntityFlag.%s = %s", k, tostring(v)) end
    end
else
    log("WARN: EntityFlag table missing entirely -> FLAG_INVULN fallback 1<<34 in effect")
end

log("loaded (v0.1.0-m1.32: apocalypse[sweep idle=%d lasers=%d arc=%d offset=%d gap=%d charge=%d fire=%d grace=%d dmg=%d beam=%d anim=%s pulse=%s aim=%s detach=%s hp=%d override=%s] gate[spd<=%.1f laser=%s anims=%s states=%s])",
    CFG.attackIdleFrames, CFG.sweepLaserCount, CFG.sweepArcDegrees, CFG.sweepAimOffset,
    CFG.sweepBeamGapDeg,
    CFG.sweepChargeFrames, CFG.sweepFireFrames, CFG.sweepGraceFrames, CFG.sweepDamage,
    CFG.sweepBeamMaxDistance,
    CFG.sweepAnim, CFG.pulseMode, CFG.aimLineStyle, tostring(CFG.aimChampionDetach),
    CFG.bossMaxHp, tostring(CFG.applyHealthOverride),
    CFG.gateMaxSpeed, tostring(CFG.gateBlockLaser),
    table.concat(CFG.gateBlockAnims, ","), joinNums(CFG.gateBlockStates))
