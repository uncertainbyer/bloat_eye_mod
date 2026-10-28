# Bloat 拆分为两个独立 mod（2026-10-28：两 mod 均已上线；绿变体观感 bug **v1.3.3 已实测修好**，§三·补八）

> 给下一次会话/明天实测用。可复用引擎知识在 `johnny_mod/REUSABLE-assets.md` §4.7/§4.8，  
> 会话记忆键 `bloat-eye-maw-ring-mod.md`。本文只写"接手即用"的当前态。

## 一、现状速览

| 事项 | 状态 |
| --- | --- |
| 结构 | **已拆成两个互不依赖的 mod**：`bloat_eye_maw_ring`（眼睛发黑圈）/ `bloat_brimstone_sweep`（本体扫掠硫磺火） |
| 玩法代码 | 扫掠 mod v1.1.0 实测通过；v1.2.0 门槛实测有效；**v1.3.0 实测全通过**（门槛黑名单/扫掠全流程/压制零泄漏）；v1.3.1 预警线调形已回退；**v1.3.3 实测通过**（绿变体两 bug 修好，§三·补八），当前部署=v1.3.3（md5 `1f8a387a`） |
| 待解决 | **无阻塞项**。唯一未覆盖：普通 68.1.0 本轮没重测（代码路径自 v1.3.0 未变，理论无回归） |
| 待办 | **无**。扫掠已发 **v1.0.5**（含绿变体修复），眼睛线上 v1.2.2 |
| 创意工坊 | 两个条目均已上线：眼睛 [3827076565](https://steamcommunity.com/sharedfiles/filedetails/?id=3827076565) = **v1.2.2**；扫掠 [3828686827](https://steamcommunity.com/sharedfiles/filedetails/?id=3828686827) = **v1.0.5**（绿变体修复，§六·补四） |
| GitHub | 私库 uncertainbyer/bloat_eye_mod，远端 HEAD 见 git log；toolkit 仓库 = 7db1409 |
| 发布工程 | toolkit 全链路实证（含双变体、含预览图更换）；**预览图更换触发 toolkit 修复**（§六·补三） |

## 一·补一 v1.2.0 实测结论（2026-10-27 18:12 读到的日志）

> ⚠ **原始日志已被 18:13 的游戏重启覆盖**（log.txt 每次启动重写）。快照目录里的
> `log_20261027-181533.*` 是**重启后**的空会话（只有 5 行 loaded），不是本次测试数据。
> 下面这些行是覆盖前抓下来的，已足够定论。

**好消息：门槛对跳跃确实生效。** 18 次 `gate defer`、0 次跳跃中开窗口：
```
gate defer (anim) f=965  anim=JumpUp   state=6 vel=0.00
gate defer (anim) f=995  anim=JumpDown state=7 vel=4.62
gate defer (speed:1.63) f=2128 anim=Walk state=4 vel=1.63
```

**坏消息：4 次 `gate pass` 全部发生在 boss 正在攻击时**（说明"不打断动作"只解决了一半）：
```
gate pass f=1070 anim=Attack02    state=13 vel=0.10   → window end f=1175 state=13
gate pass f=1419 anim=Attack02    state=13 vel=0.06   → window end f=1524 state=13
gate pass f=2138 anim=AttackAlt02 state=10 vel=0.09   → window end f=2243 state=10
gate pass f=2510 anim=Attack01    state=8  vel=0.08   → window end f=2615 state=8
```

**顺手拿到的真实枚举值（以后不用再猜了）**：

| State | 动画 | 含义 |
| --- | --- | --- |
| 4 | Walk | 待机 / 走（唯一安全的开窗口时机） |
| 6 | JumpUp | 起跳 |
| 7 | JumpDown | 下落/落地 |
| 8 | Attack01 | 攻击 1（76 帧） |
| 10 | AttackAlt02 | 攻击 2（68 帧） |
| 13 | Attack02 / AttackAlt01 | 喷硫磺火（57 / 68 帧） |

**激光压制正常**：窗口内 `suppress boss laser (post-update) ... v=1 st=0 dmg=11.0 parent=68.1.0` 共 4 条，
`WARN: unsuppressed laser` 0 条；`Error in "..." call` 0 条（日志里 3 条报错都来自 lucky_block / 原版 / Stats+）。
**眼睛 mod** 正常：`ring spawned` / `ringlife` 成对，无异常。

## 一·补二 Bloat 的 anm2 已找到（推翻旧结论）

旧文档说"本地没解出 bloat 的 anm2，动画名靠猜"。**错**：官方解包目录里就有（REUSABLE-assets §1.1 的 `EXTRACTED`）：

```
E:\steam\steamapps\common\The Binding of Isaac Rebirth\extracted_resources\resources\gfx\068.001_the bloat.anm2
```

只有 **2 层**（`body` / `shadow`）+ 2 个 Null（`BloodGuide` / `OverlayEffect`），**9 个动画**：

| 动画 | 帧数 | Loop | 备注 |
| --- | --- | --- | --- |
| Walk | 30 | true | 待机/走 |
| Appear | 20 | false | 出场 |
| Attack01 | 76 | false | 攻击 1 |
| Attack02 | 57 | false | 喷硫磺火（state 13） |
| JumpUp | 34 | false | 起跳 |
| JumpDown | 67 | false | 下落 |
| AttackAlt01 | 68 | false | 喷硫磺火变体（本 mod 强制播放的那个） |
| AttackAlt02 | 68 | false | 喷硫磺火变体 |
| Death | 74 | false | 死亡 |

→ `CFG.gateBlockAnims = {"jump"}` 的猜测**恰好命中** `JumpUp`/`JumpDown`，不用改。
→ 关键结论：**预警光束不在 anm2 里**（只有 body/shadow 两层）→ 它一定是实体激光，见 §三 v1.3.0。

## 一·补三 v1.1.0 实测结论（2026-10-27 15:45）

用户原话：「好像没有任何硫磺火闪一下了，蓄力时 boss 是整只红了。」

日志（5 轮窗口，快照 `artifacts/logs/log_20261027-154453.txt`）：
- `charge start` / `anim enforce` / `charge pulse` / `fired` 各 5 次，`window end` 4 次（最后一轮没打完）—— 配对正常
- `suppress boss laser` 10 次、`unsuppressed laser` **0 次** → 原版硫磺火零泄漏
- `loaded (v1.1.0: ... pulsePrio=3 pulseOff=0.55-1.00 aim=vanilla)` 参数正确

## 二、两个 mod 的设计值

### A. `bloat_eye_maw_ring` — 眼睛（68.11，普通+绿变异）发 Maw 黑圈

- 玩家中心进眼睛 **90px 检测圈** → 0.1 秒引信（3 帧）→ 发原版 Maw 黑圈
- 黑圈：半径 80、58 帧（≈2 秒）线性收缩、3°/帧旋转、伤害 2（一颗红心）
- 冷却 3 秒（90 帧）；出生宽限 1 秒；`halfHpOnly=false` 全程发环
- 只碰 `d.isEyeRing` 的激光，不碰任何别的激光 → 与扫掠 mod 零耦合
- 日志标签 `[bloateye]`

### B. `bloat_brimstone_sweep` — Bloat 本体（68.1.x）扫掠硫磺火

- **认 68.1.0（普通）与 68.1.1（绿色变体）**：绿色只是 SubType 不同、Variant 仍是 1，
  判定统一走 `isBloatBody()`（只比 Type+Variant，SubType 放行）
- 触发：空闲计时 8 秒（240 帧）；**v1.2.0 加门槛**——必须"动画不含 jump + 速度≤0.1 + 场上无 boss 激光"
  才开窗口，否则顺延一帧重试（`sweepGate()`，参数在 `CFG.gate*`）
- 蓄力 1.5 秒（45 帧）：**全身变红**（tint 压到 (1,0.10,0.10) + 红通道叠加 0.55~1.00 脉动，fadeout=false）
  + 预警线（THIN_RED 实体激光 + POST_RENDER 自绘细红线，`aimLineStyle="vanilla"`）
- 开火：粗硫磺火 **2 秒（60 帧）扫 150°**；起始角=目标在 boss 左侧则指向角−75° 起始顺时针扫、右侧镜像（目标方向恒为扇形中轴）
- 伤害：生成后 0.33 秒（10 帧）无伤害，之后一整颗红心
- 扫掠窗口（蓄力+开火共 3.5 秒）内：
  - **钉死 Position**（蓄力起点）+ 速度清零
  - 自管时间轴强制播放 **AttackAlt01**（每帧 Play(reset)+SetFrame，AI 插手改不了帧；蓄力 0~7 帧、开火循环 8~57 帧）
  - 压制 boss 其他原版攻击：tear/projectile（POST_TEAR_INIT/POST_PROJECTILE_INIT）、吐眼（NPC_INIT）、
    **任何 boss 激光**（`killBossLaser` = 伤害清零 + alpha 归零 + Remove，且 `MC_POST_UPDATE` 再全量清扫一次）
- **窗口外原版行为零干预**
- 只认 68.1.x，不碰 68.11 → 不会误伤眼睛的 Maw 环
- 日志标签 `[bloatsweep]`

## 三、拆分 + 本次修的 bug

### v1.3.0（2026-10-27 18:20，仅扫掠 mod；待实测）

| 项 | 改动 | 依据 |
| --- | --- | --- |
| **门槛补 State 黑名单** | `CFG.gateBlockStates = {6,7,8,10,13}`，只放行 4(Walk) 与未知状态；`gate defer` 多一种原因 `(state)` | v1.2.0 实测 4/4 次 gate pass 都在攻击状态 |
| **预警线改回原版光束** | `aimLineStyle="vanilla"` 现在 = **只留引擎 THIN_RED 激光，不自绘**（原来还叠了两道 `Isaac.RenderLine` 硬边直线，把激光质感盖掉了）；想看辉光改 `"glow"`；`"off"` 完全不画 | 用户反馈"细红线不像原版" |
| **预警线参数回读** | 开窗口时打 `aim spawn v=.. st=.. radius=.. maxdist=.. timeout=.. dmg=..` | 确认这条激光真实参数 |
| **原版激光参数捕获** | 新增 `CFG.logForeignLasers`：每条非本 mod 激光**只记一次** `laser v=.. st=.. radius=.. maxdist=.. len=.. timeout=.. dmg=.. parent=.. spawner=..` | REUSABLE §4.7「参数校准标准答案法」：让原版 Bloat 打一发，日志就是标准答案 |

**关于"原版喷硫磺火前的光束"的判断链**（下次若观感仍不对，按这个继续查）：
1. anm2 只有 body/shadow 两层 → 预警线**不是** boss 自己画的，只能是实体；
2. 本 mod 一直用的 `LaserVariant.THIN_RED` 就是引擎画"细红光束"的那支；
3. 所以"不像原版"的最可能原因是**自绘 RenderLine 盖在上面** → v1.3.0 已去掉；
4. 若去掉后仍不像 → 看下次日志里的 `laser v=..` 行（原版打硫磺火时会自动记），
   把它和 `aim spawn v=..` 对比，variant/subtype/radius/maxdist 差在哪就改哪。

`metadata.xml` 版本 1.2.0 → **1.3.0**。校验：`CHECK-LUA=OK` + lupa `SYNTAX OK`；
已部署（md5 `2519c220…`）。**Lua 要重启游戏才生效 —— 18:13 那次重启加载的是 v1.2.0。**

### v1.2.0（2026-10-27 17:15，仅扫掠 mod；已实测）

| 项 | 改动 | 文件位置 |
| --- | --- | --- |
| **P0 触发打断动作** | 新增 `sweepGate()` 三道门槛 + `gate pass/defer` 日志（详见 §三·补） | `main.lua` NPC_UPDATE 的 else 分支 |
| P3 崩溃隐患 | `fireSweep` 里 `EntityLaser.ShootAngle` 返回 nil 时判空并 abort 窗口（原代码直接 `laser.Parent` 会抛错） | `fireSweep` |
| P3 无主光束 | 激光 `GetData().owner` 记归属；boss 死亡/消失后该光束立刻清伤害 + Remove | `fireSweep` + POST_LASER_UPDATE |
| P3 首轮少一帧 | `sweepIdle` 首次初始化单独赋值（原写法 `(d.sweepIdle or 240) - 1` 实为 239 帧） | NPC_UPDATE |

`metadata.xml` 版本 1.0.0 → **1.2.0**（该 mod 还没有工坊条目，不影响线上）。
校验：`tools/check_lua.py` → `CHECK-LUA=OK`（块配平 97/97）；lupa 真编译 → `SYNTAX OK`。
已部署到游戏目录，md5 与源码一致（`2e02da63…`）。**Lua 需重启游戏才生效。**

### v1.1.0 扫掠 mod 修复（2026-10-27 傍晚实测反馈）

用户反馈三条：
1. 「68.1 也要认 68.1.1，那是充血怪的绿色变体」
2. 「还是有几帧会喷左右硫磺火」
3. 「蓄力时能让 boss 全身变红吗」「预警光束改成原版喷硫磺火前那种」

对应改法：

| 反馈 | 根因 / 现状 | v1.1.0 改法 |
| --- | --- | --- |
| 68.1.1 | 绿色变体只是 **SubType=1**、Variant 仍是 1，原判定 `Variant==1` 其实已覆盖；但日志只打 `Type.Variant`，看不出区别 | 抽出 `isBloatBody()` 显式放行任意 SubType；日志改成 `Type.Variant.SubType`（如 `68.1.1`）可核对 |
| 几帧短硫磺火 | 日志实锤：`fired f=688` 后第 4 帧 `suppress boss laser f=692` —— 激光在**被清掉之前已经渲染了 1~2 帧**。原版 AI 定身也照样"看到就开火"，且激光可能在本帧晚于激光更新才生成 | `killBossLaser()` = 伤害清零 + **alpha 归零** + Remove；并在 `MC_POST_UPDATE`（渲染前最后一道）再做一次 `purgeBossLasers()` 全量清扫 |
| 全身变红 | 原来 tint (1,0.35,0.35) + offset 0.45~0.8 + `fadeout=true`（被引擎淡掉，发灰） | tint 压到 **(1,0.10,0.10)**、红通道叠加 **0.55~1.00** 脉动、**fadeout=false**（每帧满强度） |
| 预警光束 | 原来自绘三层辉光（9px 外发光），比原版预警粗 | 默认 `aimLineStyle="vanilla"`：只留一条 1~2px 细红线，仿原版硫磺火预警；想看回辉光改 `"glow"` |

### v1.0.0 拆分（同一天早些时候）

用户要求「扫射光束做成单独的 mod，与眼睛发射黑圈解耦」。两个 mod 各自 `RegisterMod`、各自 CFG、各自回调，
可单独启用/停用；工坊也是两个独立条目。

### v1.0.0 修掉的 bug：窗口内仍会喷出"短命硫磺火"
1. **v11.1 的 `preWindow` 放生逻辑是改错的**：原版硫磺火常在蓄力前 1~2 帧刚喷出来，
   放生后它在窗口内活 38 帧 → 玩家看到"短命硫磺火"。日志 `preLasers=2` 出现过 2 次，正好对应"有时候"
2. **归属判定只认 `SpawnerEntity or Parent` 中的一个**，两者不一致会漏判

改法：窗口开始一律清除 boss 已有激光（`clearedLasers=N`）+ 归属判定同时查 `SpawnerEntity` 与 `Parent`
+ 兜底诊断 `WARN: unsuppressed laser in window ... parent=.. spawner=..`

### v11 那轮的成果（保留）
- 动画 **AttackAlt01**：anm2 逐帧渲染实证 + 原版硫磺火实测一致（原版发射瞬间 `bossAnim=AttackAlt01@12` / `AttackAlt02@12`）
- Attack01 后半段是"双手捂嘴"，观感不是喷火，已否决
- 脉冲 priority=3（1 会被原版 AI 的染色盖掉）
- 预警线自绘（THIN_RED 实体激光会被粗硫磺火挡住）
- `HEAD_OFFSET` (0,-26) 对齐嘴巴

动画对比图：`artifacts/anim_compare_v11.png`；逐帧全表 `artifacts/anim_*.png`  
重新生成：`python tools/render_bloat_anims.py`

## 三·补四 v1.3.0 实测全通过 + v1.3.1 预警线调形（2026-10-27/28）

**v1.3.0 实测结论（日志判据全绿）**：
- **门槛黑名单生效**：4 次 `gate pass` state 全为 4（Walk）；defer 正确拦下 state 8×5、13×2
- **扫掠全流程成套**：charge start（clearedLasers=0）→ aim spawn → fired（150° 两种方向都转过）→ damage on（age=10）→ window end
- **压制零泄漏**、零报错；眼睛 mod 13 圈正常

**Q2 诊断实锤（预警线不像原版的根因）**：foreignLog 捕获的 6 条原版激光**全部是
v=1 st=0 radius=80 timeout=38 dmg=11 的攻击本体（2 条/次 × 3 次）——原版 Bloat 硫磺火
没有独立预警实体**（wiki 同记 not telegraphed）。用户记忆中的"原版预警激光"=
**brimstone 蓄力线通用视觉**（玩家 Brimstone / Monstro II / Krampus 的蓄力态），
不是 THIN_RED（v=2 是另一贴图家族）。另：我们的预警线没设 MaxDistance → 细红线横贯全房，
与"嘴里一小截"观感全然不同。anm2 佐证：`007.001_thick red laser.anm2` 只有
`LargeRedLaser` 一个 4 帧循环动画，蓄力动画不在激光 anm2 里。

**v1.3.1 改法**（metadata 1.3.0→1.3.1，md5 `27e5f9cb…` 已部署）：
- `aimMaxDistance=180`：限长，从嘴里伸出一小截
- `aim:SetColor(暗红 (0.45,0.05,0.05), -1, prio=3, false, false)`：brimstone 质感

**标准答案捕获法**（要精确复刻就照这个来）：让参照物打一发，foreignLog 自动记参数——
`g c118`（玩家 Brimstone 蓄力放一发）/ `spawn 64`（Monstro II）/ `spawn 66`（Krampus）。
日志 `laser v=.. st=.. radius=.. maxdist=.. dmg=..` 即那条光束真实参数，照抄进 aim spawn。

**v1.3.1 已回退（2026-10-28，用户对比后拍板）**：限长 180 + 暗红 tint 全部撤掉，
预警线回到 v1.3.0 原样（纯 THIN_RED、不限长）；metadata 1.3.1→**1.3.0**，已部署（md5 `b7ac52a7…`）。
诊断结论（原版无独立预警实体、蓄力线属另一贴图家族）留档在 §三·补四 与代码注释里，
将来若重启调形按"标准答案捕获法"走。

## 三·补一 定时触发打断 boss 动作 → v1.2.0 门槛实测有效，v1.3.0 补 State 黑名单（已实测通过）

**用户描述（2026-10-27 15:45）**：
「现在这个扫掠光束动作是定时触发的吗，这打断了 boss 做其他动作。比如说 boss 要起跳时发射了扫掠，
扫掠结束时 boss 会继续刚刚未完成的起跳动作而从天上掉下来。」

**确认：是定时触发。** `CFG.sweepIntervalFrames = 240`（8 秒），从上一次窗口结束起算；
到点且场上有玩家就无条件 `startCharge()`，不看 boss 当前在干什么。

**根因（比原来记的更准）**：不是"AI 没暂停"这么笼统，而是**冻结了错误的高度**。
`startCharge` 里 `d.frozenPos = Vector(boss.Position.X, boss.Position.Y)` 抓的是**触发当帧**的位置；
若此刻 boss 正在上升段，整段 3.5 秒窗口都把它钉在半空，窗口结束 AI 续跳的下落段照走 → "从天上掉下来"。
AI 状态机确实也在继续走（这解释了"续跳"），但**光钉位置不改高度**才是可见症状的直接来源。

**v1.2.0 改法（原方案 A）**：新增 `sweepGate()`，三个条件全过才开窗口，任一不过就
`d.sweepIdle = 1` 顺延一帧重试（**不重置 240 帧**，否则可能一直等不到）：

| 条件 | 判定 | 目的 |
| --- | --- | --- |
| 动画不是跳跃 | `GetAnimation()` 小写后不含 `"jump"`（`CFG.gateBlockAnims` 可加） | 挡住起跳/下落 |
| **State 不在黑名单**（v1.3.0 加） | `State` 不在 `CFG.gateBlockStates = {6,7,8,10,13}` | 挡住正在进行的攻击 |
| 速度≈0 | `Velocity:Length() <= CFG.gateMaxSpeed`（0.1） | 挡住冲刺/移动中 |
| 没有 boss 激光 | 场上无 `bossOwner()` 归属的活跃激光（排除自己的 `isSweep`/`isAim`） | 避免"原版硫磺火喷到一半被打断" |

诊断日志：
- `gate pass f=.. anim=.. state=.. vel=..` —— 开窗口时的真实动画名/State
- `gate defer (anim|state|speed:x|boss-laser) f=.. anim=.. state=.. vel=..` —— 被挡下时的状态（30 帧节流）
- `window end f=.. anim=.. state=..` —— 窗口结束时 boss 停在什么动画

**v1.3.0 更新**：State 黑名单就是按 v1.2.0 实测的枚举表（§一·补一）加的；
`"jump"` 动画名已用 anm2（§一·补二）证实就是 `JumpUp`/`JumpDown`，不用改。原方案 B/C 暂不做。

## 三·补二 线上眼睛 mod ≠ 拆分源码（重要，之前文档记错了）

旧文档写"眼睛 mod 眼环逻辑未动""线上 = 拆分后的眼睛 mod"。**diff 后发现都不是**：

| 参数 | `dist/workshop-candidates/zh`（线上，metadata 1.1.1） | `mods/bloat_eye_maw_ring`（30fps 修正版） |
| --- | --- | --- |
| graceFrames | 60（**2 秒**） | 30（1 秒） |
| windupFrames | 6（**0.2 秒**） | 3（0.1 秒） |
| cooldownFrames | 180（**实际 6 秒**，注释按 60fps 写的"3秒"） | 90（3 秒） |
| intervalFrames | 300（10 秒） | 150（5 秒） |
| 环驱动 | 按 Variant+SubType 收**场上所有**环激光 | 只驱动自己的环（`if not d.isEyeRing then return end`） |
| loaded 日志 | `v8:` 格式 | `bloat_eye_maw_ring v1.1.0 eye-only:` |

**结论**：线上玩家实际体验是"引信 0.2 秒、冷却 6 秒、安全期 2 秒"，与设计值（0.1/3/1 秒）差一倍；
且线上版会把场上任何 RING 激光都拿来自动收缩驱动。

**要同步就得发 v1.2.0**：§六A 流程不变（版本号按"采纳回写为准"来）。
发布前先定夺一件事：**以 30fps 修正版为准**（推荐，注释自洽）还是把源码改回线上值。

## 三·补三 工程债（对照 REUSABLE-assets 核出来的）

1. **git 未提交**：`mods/` 未跟踪、`mod/` 已删、`HANDOFF.md`/`tools/check_lua.py` 已改、
   `render_bloat_anims.py`/`save_log.py` 未跟踪 → **发布门禁（工作树干净 + HEAD 已推）过不了**。
   建议 3 个 commit：① 拆分（mods/ + 删 mod/ + check_lua 改造）② 新工具 ③ v1.2.0/v1.3.0。
   另：HANDOFF 旧文写"远端 HEAD=7aa3d1d"，但本地 `origin/main` 已指 `34dd6e7`（v10b 两笔）——
   27 日 github 连不上没法 `ls-remote` 核实，下次网络通时对一下。
2. **扫掠 mod 首发不能走 toolkit**（与 §六B 旧描述冲突）：REUSABLE §4.8 明确
   "工具链**只支持更新已有条目**，**首发必须手动**跑 ModUploader.exe（Load metadata → preview →
   notes → Upload → 从网址拿 ID，上传器回写真 ID 后再交给 toolkit 管理）"。
   §六B 里"`publishedFileId` 留空由上传器分配"指的就是这条手动路线，不是 `-Publish` 一键直达。
3. **REUSABLE-assets 已大更新，别再用旧路径**：原版资源首选
   `E:\steam\steamapps\common\The Binding of Isaac Rebirth\extracted_resources\`
   （含 `resources/` 12,510 + `resources-dlc3/` 4,159）——本文 §一·补二 的 bloat anm2 就是这么找到的。
   查文件用 `johnny_mod/tools/find_asset.py <关键字>`，DLC3 也在里面。
4. **save_log.py 过滤标签已修**：旧版打印文案是 "bloateye lines"（其实过滤的是 `[bloat`，
   两个 mod 都收），已改成 "bloat lines"。另注意：**快照必须在重启游戏之前做**——
   本次 v1.2.0 测试的 185 行日志就是被 18:13 的重启覆盖掉的，好在覆盖前已把关键行抄进 §一·补一。

## 四、下次测试清单

> ⚠ **先重启游戏**：当前部署的是 **v1.3.3**（md5 `cde520d1`），进程里跑的还是上一版。
> ⚠ **测完第一时间 `python tools/save_log.py`**（v1.2.0 那次的 185 行日志就是这么被覆盖丢的）。

日志：`C:\Users\yang\Documents\My Games\Binding of Isaac Repentance+\log.txt`  
**测完先别重启游戏**（log 每次启动重写），或先跑 `python tools/save_log.py` 快照。  
测试入口：控制台 `spawn 68.1`（`spawn 68.11` 直出的眼睛会立即死亡，测眼睛必须实战）。

1. **两个 mod 都加载**：应同时看到
   - `[bloateye] loaded (bloat_eye_maw_ring v1.1.0 eye-only: ...)`
   - `[bloatsweep] loaded (v1.3.3: sweep[... pulse=auto ... aim=vanilla detach=true] gate[... states=6,7,8,10,13] foreignLog=true)`
   若版本号不对 → 游戏没重启
2. **钩子注册**：`window enforce via MC_POST_UPDATE (after-AI)`；若见 `WARN: MC_POST_UPDATE missing` → 立即停下告诉我
3. **压制钩子**：`suppress tears via POST_TEAR_INIT` + `suppress projectiles via POST_PROJECTILE_INIT`
4. **动画回读**：每次蓄力第一帧 `anim enforce AttackAlt01@0 (want AttackAlt01)`
5. **脉冲回读（v1.3.3 重点）**：蓄力第 20 帧
   - 普通 68.1.0 → `charge pulse color=(1.00,0.10,0.10,1.00) off=(0.5x~1.00,0.00,0.00) mode=direct-spr.Color`
   - 绿变体 68.1.1 → `charge pulse mode=overlay (POST_RENDER re-render body layer) off=..`
   两条都没有 = overlay 没触发，看 `charge start` 行里的 `tinted=/overlay=` 判断
6. **扫掠触发**：`gate pass f=.. anim=.. state=.. vel=..` → `charge start f=... clearedLasers=N`
   → `aim spawn v=.. st=.. radius=.. maxdist=.. timeout=..` → `fired f=... a0=.. dir=..`
   → `damage on f=...` → `window end f=.. anim=.. state=..`
   这一套应成套出现（蓄力 45、开火 60、间隔 240）
6.5. **门槛回归（v1.3.0 重点）**：
   - `gate pass` 的 **state 应该全部是 4**（Walk）或没见过的值；再出现 8/10/13 就是黑名单没生效
   - boss 起跳/攻击时应看到 `gate defer (anim)` / `gate defer (state)` / `gate defer (speed:..)`
7. **核心回归点**：扫掠全程**不应再出现任何原版硫磺火**。若还有，日志里会出现
   `suppress boss laser (post-update) ...`（我们清掉了）或
   `WARN: unsuppressed laser in window ...`（漏判，请把这行发我）
8. **预警光束观感（本次的主要诉求）**：默认 `aimLineStyle="vanilla"` = **只有引擎自己的 THIN_RED 激光**，
   不再有那两道自绘直线。对比"原版充血怪喷硫磺火前"那条光束：
   - 一致 → 收工
   - 还是不像 → **让 boss 用原版硫磺火打一发**，日志里 `laser v=.. st=.. radius=.. maxdist=.. len=.. timeout=.. dmg=..`
     就是原版光束的标准答案，把它和 `aim spawn v=..` 那行一起发我，照抄参数即可
   - 完全看不见 → 先把 `aimLineStyle` 改 `"glow"` 应急（自绘辉光回来了），再发我日志
8.5. **绿变体专项（v1.3.3 唯一重点）**：`spawn 68.1` 反复刷到绿的那只（SubType=1），或直接在绿变体房实战：
   - 蓄力时**整只变红**？→ 期望是；若红层与 boss 有偏移，把截图发我（调 `overlayScreenOffset`）
   - 预警线是**红色**（和普通版一样）？→ 期望是；仍是绿色就把 `aim spawn ... detached=` 那行发我
   - `charge start ... type=68.1.1 (champ=? idx=? bossIdx=? sub=1 tinted=true overlay=true)` —— 这行原样发我，
     它会一次性定死 68.1.1 的真实身份（champion 还是 boss color）
9. **原版激光捕获**（v1.3.0 新增，`foreignLog=true`）：日志里会出现 `laser v=.. st=.. ...` 行，
   一条激光一行。把 boss 打出的硫磺火/眼睛黑圈相关的都留给我 —— 用于校准参数
10. **解耦验证**：只启用扫掠 mod（关掉眼睛 mod）→ 扫掠正常、没有黑圈；反之亦然
11. **眼睛**：靠近 90px 触发、0.1 秒后黑圈、3 秒冷却体感
12. **无主光束回归**：把 boss 打到剩一丝血，在扫掠窗口内击杀 → 光束应**立刻消失**（v1.2.0 的 `d.owner` 清理）

### 待确认点
- **红脉冲是否每次都可见**（priority=3 是否真抢得过原版 AI）
- **预警激光（THIN_RED 实体）单独存在时是否可见** —— v1.3.0 去掉了自绘盖层，这是首次单独上阵
- **State 4 的出现频率**：黑名单挡掉 8/10/13 后，若 boss 长时间不回待机，扫掠会憋很久；
  真这样就把 `gateBlockStates` 放宽（比如保留 13 只挡喷硫磺火）

### 已知风险
- 脉冲 priority=3 若引擎"粘住不复位"，boss 受击白闪可能被压掉（小瑕疵）
- 窗口开始瞬间清除已有光束 → 会有 1 帧"光束凭空消失"（权衡后选了它，避免窗口内出现原版攻击）
- 150° 扇面体感是否过宽；开火段 50 帧/圈，2 秒 ≈ 1.2 圈

## 五、排障手册（踩过的坑都在这）

- **读日志**：`grep -n 'Error in "' log.txt` —— 本构建回调报错格式是 `Error in "PostNPCUpdate" call:`（grep "Lua error" 抓不到）；每帧刷屏的 Error = 该功能卡死的元凶
- **日志会被重写**：Isaac 每次启动都覆盖 `log.txt`。测完先别重启，或 `python tools/save_log.py`
  快照到 `artifacts/logs/`（含只抽 `[bloat*]` 行的 sidecar）
- **改完代码必须重启游戏才生效**（Lua 启动时加载；`luamod` 能热载但会重复注册回调，不建议）
- **部署前**：`python tools/check_lua.py`（自动扫 `mods/*/main.lua`：块配平 + 每个 mod 的回调头断言）
  另可用 lupa 做真编译检查（本机无 lua.exe）：
  `python -c "from lupa import LuaRuntime;L=LuaRuntime();print(L.eval('function(s) local f,e=load(s) return e end')(open('mods/bloat_brimstone_sweep/main.lua',encoding='utf-8').read()))"` → 空=语法 OK
- **部署**（两个都要拷，**必须关沙箱跑 + md5 外部核对**）：
  ```bash
  G="/e/steam/steamapps/common/The Binding of Isaac Rebirth/mods"
  cp mods/bloat_eye_maw_ring/main.lua  "$G/bloat_eye_maw_ring/"
  cp mods/bloat_brimstone_sweep/main.lua "$G/bloat_brimstone_sweep/"
  ```
  然后完整重启游戏
- **引擎事实**（都实测过）：游戏逻辑 **30 FPS**（1 秒=30 帧）；`MC_POST_NPC_UPDATE` 不存在（用 `MC_POST_UPDATE`）；
  `MC_NPC_UPDATE` 在 AI 之前跑（改 NPC 表现必须 POST 阶段）；`SetColor` 必须完整 5 参
  `(color,duration,priority,fadeout,share)`，**priority 给 1 会被原版 AI 的染色盖掉**；
  多返回值函数必须 `local a,b = f()` 直收；NPC 表现要"钉死 Position"而非只清 Velocity
- **原版 boss 定身拦不住开火**：AI 只要"看到"玩家就会喷硫磺火，与是否被冻结无关 → 必须逐帧清激光
- **anm2 关键帧语义**（容易看错）：`<Frame>` 每条是**关键帧**，`Delay` = 持续帧数（不是每帧一条）；
  `XPivot/YPivot` 是**源图像素**；`XScale/YScale` 是**百分比**；源图矩形是 `XCrop/YCrop` 不是 X/Y
- **github.com 间歇断连**（api.github.com 通/git 断=正常现象）：探测循环等窗口  
  `for i in $(seq 1 15); do python -c "import socket; socket.create_connection(('github.com',443),timeout=4)" 2>/dev/null && break; sleep 8; done`
- 工具链红线：每变体至多一次 Upload、超时不重试、用户明确说"发布"才加 `-Publish`

## 六、发布流程（实测通过后照抄）

**A. 眼睛 mod（沿用现条目 3827076565）**
1. `cp mods/bloat_eye_maw_ring/main.lua dist/workshop-candidates/zh/main.lua`
2. `dist/workshop-candidates/zh/metadata.xml` version → 1.2.0（上传器会自动 +0.0.1 回写，**采纳回写为准**）
3. `tools/change-notes.user.json` 更新说明（键名必须是 `zh`）
4. git 提交推送（门禁要求工作树干净且 HEAD 已推 origin）
5. 只读预检（须见 `WORKSHOP_PUBLISH_PREFLIGHT=OK`）：  
   `pwsh ./game-modding-toolkit/capabilities/publishing/steam-workshop/Invoke-WorkshopRelease.ps1 -ProjectProfile D:/dsh-workspace/bloat_eye_mod/tools/workshop-release-profile.json`
6. 用户明确说"发布" → 加 `-Publish -ChangeNotesFile D:/dsh-workspace/bloat_eye_mod/tools/change-notes.user.json`  
   尾部若报"发布后项目工作树发生变化"=上传器回写版本号，**是成功尾声不是失败**

**B. 扫掠 mod（新条目，需要新的 publishedFileId）**
- ⚠ **首发必须手动跑 ModUploader.exe**（REUSABLE §4.8：工具链**只支持更新已有条目**）：
  `GAME\tools\ModUploader\ModUploader.exe` → Load metadata（选 `dist\workshop-candidates\sweep\metadata.xml`）
  → Load preview → 填 notes → Upload → 从上传完成显示的网址拿 publishedFileId。
- 拿到 ID 后：回填 `dist\workshop-candidates\sweep\metadata.xml`，再把
  `tools\workshop-release-profile.json` 的 `variants` 追加一项（`candidateDirectory` 指向该目录、
  `publishedFileId` = 拿到的 ID、`expectedTitle` = "Bloat Brimstone Sweep"）→ 之后的更新走 toolkit，流程同 A
- 候选目录还没建：`dist/workshop-candidates/sweep/`（main.lua + metadata.xml + preview.png ≥512x288）

## 六·补 v1.2.0 发布中断现场（2026-10-28 00:41，新会话从这里续）

**状态**：眼睛 mod v1.2.0 万事俱备——候选同步（30fps 修正版）、版本号、更新说明、
git 门禁全过，**只读预检 PREFLIGHT=OK**（id=3827076565、预览图哈希一致）。
`-Publish` 尝试 3 次全部中止在**上传器窗口焦点抢占失败**（在点击 Upload 之前，无重复发布风险）。

**用户假设（很可能就是根因）**：Steam 客户端没开。ModUploader 依赖 Steam，客户端不在时
窗口起不来/起错，焦点自然拿不到。**续做第一步：先启动 Steam 并登录。**

**续做步骤**（新会话照抄）：
1. 确认 Steam 已启动且在线；
2. 清残留：`powershell "Get-Process ModUploader -EA SilentlyContinue | Stop-Process -Force"`；
3. 若 github 断连，先跑 §五 的探测循环等窗口；
4. 触发发布（用户在场且双手离开键鼠约 2 分钟）：
   ```
   pwsh -NoProfile -File D:/dsh-workspace/game-modding-toolkit/capabilities/publishing/steam-workshop/Invoke-WorkshopRelease.ps1 -ProjectProfile D:/dsh-workspace/bloat_eye_mod/tools/workshop-release-profile.json -Publish -ChangeNotesFile D:/dsh-workspace/bloat_eye_mod/tools/change-notes.user.json
   ```
5. 尾部若报"无法取得窗口焦点"再重试（先清残留进程）；报"发布后项目工作树发生变化"=
   上传器回写版本号，是**成功尾声**——用证据目录 + Steam API `time_updated` 核实后
   `git add -A && git commit && git push` 采纳收尾。

**扫掠 mod 首发也排队中**：候选已全部备好（`dist/workshop-candidates/sweep/`：main.lua +
metadata 1.0.0 + 预览图，§六B），同样需要 Steam 在线 + 手动 ModUploader 流程。

## 六·补二 v1.2.0 发布成功现场（2026-10-28 12:10，本次会话）

**结论：上传成功。** 上次中断的根因确认是 **Steam 客户端未启动**（用户假设正确）。
本次开工前 `Get-Process steam` 已在跑、账号 `uncertain`（76561199086079642）在线，
`-Publish` **一次通过**，全程未再出现焦点抢占失败。

**成功判据（三条互相印证）**：
1. 上传器回写版本号 `1.2.0 → 1.2.1`（+0.0.1，这是成功尾声不是失败）
2. Steam API `GetPublishedFileDetails`：
   - `time_updated` `1793008203`（10-26 17:50）→ **`1793160644`（10-28 12:10:44）**
   - `hcontent_file` `6084061517925344961` → **`853944275906692553`**
   - `file_size` `606520` → **`604024`**
3. 证据目录 `artifacts/workshop-release/20261028-121022/` 有 `zh-metadata-loaded.png` /
   `zh-preview-loaded.png` / `zh-before-upload.png` 三张过程截图

**两个踩到的坑（下次直接照做）**：

1. **`-Publish` 尾部报 `Exception: 发布后项目工作树发生变化。` 是正常成功信号**——
   上传器回写完版本号后门禁重跑，必然检测到脏工作树。**不要当失败重试**，
   直接按上面三条判据核实，然后 `git add -A && git commit && git push` 采纳。
2. **`git push` 在 Bash 工具里必失败，必须在 PowerShell 工具里跑**：
   沙箱会拦 TLS，报 `schannel: CRYPT_E_NO_REVOCATION_CHECK (0x80092012)`（看着像网络/证书问题，其实是沙箱）。
   非沙箱下同一条命令直接成功。另注：SSH 22 端口被拒、`ssh.github.com:443` 可达但本机公钥未登记到 GitHub，
   所以目前只能走 HTTPS + PowerShell。

**遗留问题：线上描述被覆盖成旧文案 → 已修（同日 12:15 二次上传，线上版本 1.2.2）**

第一次上传后线上描述变成「每只眼睛每 5 秒发射一圈…」——那是**已废弃的 `timer` 模式**说法；
代码实际是 `triggerMode = "proximity"`（玩家进 90px → 0.1 秒引信 → 冷却 3 秒），
`intervalFrames = 150` 只在 timer 模式下才用。而且**换行全部丢失**，整段挤成一坨。

- **根因（已证实）**：`dist/workshop-candidates/zh/metadata.xml` 是 **LF 换行**，
  ModUploader 读取时把多行文本折叠成单行。转成 **CRLF** 后换行立刻恢复。
- **修法（已执行，版本 1.2.1 → 回写 1.2.2）**：
  1. `<description>` 改为正确文案（接近触发 / 90px 检测圈 / 0.1 秒引信 / 冷却 3 秒 / 环约 2 秒消散）
  2. 文件转 CRLF：`$c -replace "`r`n","`n"` 再 `-replace "`n","`r`n"`，
     `[System.IO.File]::WriteAllText($p,$c,[System.Text.UTF8Encoding]::new($false))`（UTF-8 无 BOM）
  3. 描述内用 BBCode `[p]` 分段 + `[b]` 小标题，双保险
- **验证线上渲染（关键技巧，以后不用靠猜）**：Steam API 只返回原始文本，看不出标签是否生效；
  工坊页面用 `WebFetch` 会被拦（"item is hidden or you do not have permission"），
  改用 PowerShell `Invoke-WebRequest` + 浏览器 UA 抓 HTML，正则会命中
  `class="workshopItemDescription"`，看返回的是 `<p class="bb_paragraph">`（渲染成功）
  还是字面 `[p]`（失败）。本次结果：`[p]→<p class=bb_paragraph>`、`[b]→<b>`、换行→`<br>`，全部正常。

## 六·补三 扫掠 mod 首发成功 + 预览图更换（2026-10-28 12:24~12:42，本次会话）

**首发（手动 ModUploader，12:24 上线）**：按 §六B 手动流程一次成功，上传器自动回写
`id=3828686827`、`version 1.0.0 → 1.0.1`。发布档案 `variants` 已追加 sweep 变体
（descriptionMarker=扫掠硫磺火），**之后的更新全部走 toolkit**。

**首发后补两次 toolkit 更新**：
- **v1.0.2（12:37）**：描述排版修复（BBCode `[p]` + `[b]`、CRLF——首发用的 metadata 是 LF，换行又被折叠）、
  补 `<tag id="Bosses"/>`（首发漏了标签）。
- **v1.0.3（12:42）**：预览图更换为实机截图 2560×1440（原图 `artifacts/screenshots/`，
  旧图 `artifacts/preview_sweep_v1_old.png`）。

**预览图更换踩的坑 + toolkit 修复（重要）**：
1. `preserveRemotePreview: true` 的完整语义是"**预览图永不更换**"——预检要求 local=remote，
   且 adapter 上传时**故意回传远端旧图副本**（`$Item.Facts.RemotePreviewPath`）。
   只把策略改成 false 只放过了校验，加载源还是旧图 → v1.0.2 上传后 `hcontent_preview` 纹丝不动
   （但 `file_size` 变了：上传器把候选目录整个打包，新 preview.png 进了 mod 包却不进展示位）。
2. **修复**（toolkit 仓库 `7db1409`，Run-Tests 通过）：
   - `WorkshopRelease.psm1`：items 增加 `UpdatePreview=(-not $preservePreview)` 传给 adapter；
   - `IsaacModUploaderAdapter.psm1`：Choose Preview 步骤按标记加载 `$Item.Facts.PreviewPath`（候选新图）。
3. **操作顺序**：换图时 profile 置 `preserveRemotePreview=false` → 发布 → 核实
   `hcontent_preview` 变化 + 下载线上图比对字节数（本次 588888 字节与本地完全一致）→ **改回 true**（已改回）。

**核实预览图是否真的换了**：Steam API 的 `preview_url` 可能不变（CDN 缓存），要对比
`hcontent_preview`（UGC ID，变了才是真换了）或直接下载 URL 比字节数。

**v1.0.3 版本号语义**：线上 1.0.3 但代码仍为 v1.3.0 行为（metadata 版本与代码版本从此分开演化，
工坊版本号只表示"发布批次"）。

## 三·补五 v1.3.2 修绿色变体（68.1.1）两个观感 bug（2026-10-28 中午，待实测）

用户反馈：68.1.1 蓄力**不全身变红**、预警线**与普通充血怪不同**。

**根因（同一个）**：68.1.1 是 champion（SubType=1），引擎给 champion 本体持续染色，
且染色会**传染 boss 名下的激光**。我们的红脉冲 `SetColor(priority=3)` 压得住普通变体的
AI 染色，压不住 champion 的引擎染色；预警线 THIN_RED 挂在 boss 名下 → 被染绿。

| 项 | v1.3.2 改法 |
| --- | --- |
| 红脉冲 | 改**直写 `spr.Color`**（回调在 MC_POST_UPDATE = 渲染前最后一道，必赢）。`startCharge` 先把原色存 `d.savedColor`（7 字段全拷贝），`fireSweep`/window end 经 `resetBossColor` 恢复——**不洗掉 champion 外观**（直写白会把绿色变体永久变白） |
| 预警线 | aim spawn 后 `SetColor(白, -1, 3)`，让 THIN_RED 贴图本来的红色显出来（-1 永久，随实体 Remove 消亡） |
| 扫掠光束 | **保留 champion 染色**（THICK_RED 被染绿 = 绿 boss 喷绿火，与原版绿 champion 一致）。用户若想统一红色，给 sweep laser 也加同款 SetColor 即可 |

校验：CHECK-LUA=OK + lupa SYNTAX OK；已部署（md5 `7e5695d3`），**需重启游戏生效**。
实测时日志新增判据：`charge pulse ... mode=direct-spr.Color`（直写模式的回读行）；
loaded 行显示 `v1.3.2 ... pulse=direct-spr.Color`。

**注意**：工坊线上 sweep = v1.0.3，**本次修复未上工坊**——等实测通过再走 toolkit 发布
（版本会回写 1.0.4，更新说明见 `change-notes.user.json` 需新增 sweep 键文案）。

## 三·补六 v1.3.2 实测失败 + 关键结论：champion 染色在渲染层（2026-10-28 13:13，换会话续）

用户实测（日志 `artifacts/logs/log_20261028-131414.bloat.txt`，98 行 bloat 行）：
**68.1.1 蓄力仍不全身变红、预警线仍与普通版不同。v1.3.2 修复无效。**

**日志实锤的最重要结论（推翻 v1.3.2 的假设）**：
- `charge pulse color=(1.00,0.10,0.10,1.00) off=(0.88,0,0) mode=direct-spr.Color`
  —— **直写 spr.Color 成功写入了红色值，但肉眼看不到**。
- aim spawn 参数与普通版完全一致（`v=2 st=0 radius=80 timeout=55`），SetColor(白,-1,3) 也执行了。
- → **champion（68.1.1）的染色不在 sprite.Color 字段，而是引擎渲染管线的独立机制**；
  Lua 侧一切 Color/SetColor 手段（任意 priority、直写、duration=-1）**全部无效**。
  修正：MEMORY.md 旧结论"直写 sprite.Color 必赢"是错的——那是普通变体 AI 染色的规律
  （染色走 SetColor 队列、prio=3 能压住），champion 是另一套。

**附带观察**：
- `window end f=1198 anim=AttackAlt01 state=8`、`f=1802 state=10`——绿变体窗口结束瞬间
  AI 已切到攻击状态（普通版多为 4），下次调门槛可参考。
- `gate pass f=1093 anim=Attack02 state=4`——动画还是攻击动画但 state 已回 4，门槛只挡
  state+jump 动画名，存在"动画没回位就开窗"的缝隙（普通版也有，因 startCharge 强制
  Play(reset) 覆盖动画，实际无碍，仅记录）。

**下次会话候选方案（按试验成本排序）**：
1. **预警线脱钩 champion**（成本最低，优先试）：染色传染的判定基础是激光挂在 champion
   名下（Parent/Spawner）。aim 激光改 `Parent = nil`（或挂一个非 champion 占位实体）——
   我们的归属/清扫逻辑全走 `GetData().isAim`，不依赖 Parent；charge 期 boss 被钉死、
   位置恒定，Parent=nil 也不影响跟随。试验只需改 startCharge 两行。
2. **蓄力指示放弃染色**：改用不依赖染色的视觉——POST_RENDER 在 boss 位置画半透明红圈/
   红色警示框（跟随 frozenPos），或 spawn 视觉特效实体。
3. **调研**：引擎 champion 渲染染色的实现（独立 skin？render flag？），找社区 mod
   给 champion 变色的先例；若存在 API 途径（如 ReplaceSpritesheet 预红化贴图）再评估。

**当前代码状态**：v1.3.2 的直写+存档恢复机制对普通 68.1.0 无害（等效原行为），
对 68.1.1 无效也无害，**保留在代码里**；预警线 SetColor(白) 同理保留（若方案 1 生效
则需评估两者相互作用）。已部署游戏目录（md5 `7e5695d3`），**未上工坊**（线上仍 v1.0.3）。

## 三·补七 v1.3.3 换思路重做绿变体两 bug（2026-10-28 傍晚，待实测）

**结论先放这**：champion 染色**不是颜色字段问题，是渲染管线问题**，Lua 侧一切"改颜色"的路都堵死了。
v1.3.3 不再试图改 boss 的颜色，改成**绕开引擎、自己画一层**；预警线则**把激光从 champion 名下脱钩**。

**渲染层证据（这次查到了 shader 源码，不用再猜）**：
`extracted_resources\resources\shaders\coloroffset_champion.fs` 里，实体颜色 `Color0`（= sprite.Color / SetColor 队列结果）
只参与 `Color = Color0 * SourceColor`，紧接着整只精灵被
`Colorized = mix(Color.rgb, dot(Color.rgb,_lum) * Colorize.rgb, Colorize.a)`
按 `Colorize`（champion 色）整体重映射 —— **无论我们把 Color0 染成什么，输出都是"亮度 × champion 色"**。
这解释了 v1.3.2 的实测：红色值写得进 `spr.Color`、`GetSprite().Color` 读得回，肉眼零变化。

| 项 | v1.3.2（失败） | v1.3.3（本次） |
| --- | --- | --- |
| 蓄力变红 | 直写 `spr.Color`，指望"渲染前最后一道必赢" | **`MC_POST_RENDER` 里用 `Sprite:RenderLayer(0, screenPos)` 把身体层再画一遍**（红色 tint + 红光叠加脉动）。这是 Lua 主动发起的绘制，**不走实体渲染管线**，champion 压不住。影子层(1) 不重画，避免双重阴影 |
| 预警线发绿 | `aim:SetColor(白, -1, 3)` —— **白色本来就是默认值，等于什么都没做** | **脱钩**：`EntityLaser.ShootAngle(..., Source=nil)` + 不设 `Parent`，引擎没有 champion 可继承 → 按 THIN_RED 贴图原色渲染。归属/清扫全走 `GetData().isAim`，不依赖 Parent；charge 期 boss 被钉死，位置恒定 |
| 判定 | 无（一律直写） | `d.engineTinted = IsChampion() or GetBossColorIdx()>=0 or SubType~=0`（68.1.0 → 直写，68.1.1 → overlay） |

**CFG 新增（都在 `main.lua` 顶部）**：
- `pulseMode = "auto"` —— `"auto"` / `"direct"`（v1.3.2 行为）/ `"overlay"`（强制重画）
- `overlayScreenOffset = Vector(0,0)` —— overlay 对不齐时的屏幕像素微调（**唯一可能需要现场调的参数**）
- `aimChampionDetach = true` —— 预警线脱钩开关（false = 退回挂在 boss 名下）

**实测判据（新增行）**：
- `loaded (v1.3.3: ... pulse=auto ... detach=true ...)` —— 确认版本
- `charge start f=.. type=68.1.1 ... (champ=true idx=? bossIdx=? sub=1 tinted=true overlay=true)` ——
  这行会**一次性告诉我们 68.1.1 到底是什么**：`IsChampion()` 真假、champion 色索引、boss 色索引、SubType
- `aim spawn ... detached=true parent=nil spawner=nil` —— 预警线确实脱钩了
- `charge pulse mode=overlay (POST_RENDER re-render body layer) off=..` —— overlay 生效
- 若出现 `ERROR: Sprite:RenderLayer ...` / `WARN: ShootAngle(detached) failed` → 把整行发我

**观感判据**：68.1.1 蓄力时**整只变红**（与 68.1.0 同一套红脉冲观感）、预警线是**红色**（不是绿色）。
若红层与 boss 错位（上下偏移）→ 调 `overlayScreenOffset`（Y 为正=往下）。

**校验/部署**：`CHECK-LUA=OK`（块配平 126/126）+ lupa `SYNTAX OK`；已部署（md5 `cde520d1`）。
`mods/bloat_brimstone_sweep/metadata.xml` 版本 1.3.0 → **1.3.3**。**Lua 需重启游戏生效。未上工坊**（线上仍 v1.0.3）。

**若 v1.3.3 仍失败，下一步候选**（按成本）：
1. overlay 错位 → 只调 `overlayScreenOffset`（不用改逻辑）
2. `Sprite:RenderLayer` 不可用 → 换成 spawn 一个 `ENTITY_EFFECT` 载入同一 anm2 当红色替身实体
3. 预警线仍绿 → 脱钩没生效的话改用 `POST_RENDER` 自绘 1~2px 硬边红线（v1.3.1 的 9px 辉光才是"不像原版"的原因，细线不会）

## 三·补八 v1.3.3 实测通过 + **68.1.1 真身纠正：不是 champion，是 boss color 变体**（2026-10-28 17:03）

**结论：绿变体两个观感 bug 都修好了**（用户原话"现在好像好了"）。日志 `artifacts/logs/log_20261028-170420.bloat.txt`（78 行）。

### ⚠ 身份纠正（此前所有文档都写错了）

```
charge start f=324 boss_seed=2558031993 type=68.1.1 ... (champ=false idx=-1 bossIdx=0 sub=1 tinted=true overlay=true)
```

| 判定 | 值 | 含义 |
| --- | --- | --- |
| `IsChampion()` | **false** | **不是 champion** |
| `GetChampionColorIdx()` | **-1** | 同上 |
| `GetBossColorIdx()` | **0** | 是 **boss color 变体**（0 = `bosscolors.xml` 里的第 1 个颜色，文档说该值 = 实际索引 −1） |
| `SubType` | 1 | 绿色变体标识 |

实锤来源 `resources/bosscolors.xml`：

```xml
<!-- The Bloat -->
<boss id="68" variant="1">
    <color suffix="_green" />
</boss>
```

`suffix="_green"` → 贴图换成 `resources/gfx/bosses/classic/boss_060_bloat_green.png`（**真有一张绿色 PNG**，17,773 字节）。
所以**绿色是换贴图换出来的**，不是 champion 那种 shader 染色 —— 但引擎同时接管了这只变体的实体颜色状态，
Lua 侧 SetColor / 直写 sprite.Color 依然全部无效（v1.3.2 实测两次）。

→ 之前 §三·补五/补六/补七 里"68.1.1 是 champion"的说法全部作废，只有"Lua 改颜色无效"这条结论成立。
→ `coloroffset*.fs` 里那条 `Colorized = mix(Color.rgb, lum*Colorize.rgb, Colorize.a)` 依然是对的解释：
   champion 与 boss color 都走 `Colorize` 通道，作用在 `Color0` 之后、整只精灵上。

### 实测判据（全绿）

| 行 | 结果 |
| --- | --- |
| `loaded (v1.3.3: ... pulse=auto ... detach=true)` | ✅ v1.3.3 已加载 |
| `charge start ... tinted=true overlay=true` | ✅ 自动判定走 overlay（靠 `bossIdx>=0` 命中） |
| `aim spawn ... detached=true parent=nil spawner=nil` | ✅ 预警线脱钩成功，无回退 WARN |
| `charge pulse mode=overlay (POST_RENDER re-render body layer) off=0.78 / 0.80` | ✅ 两次窗口都走 overlay |
| 扫掠全流程 | ✅ 2 轮成套：gate defer → gate pass → charge → fired(a0=65 dir=-1 / a0=42.3 dir=1) → damage on → window end |
| 压制 | ✅ 零 `WARN: unsuppressed laser`、零 `Error in "..."` |
| 眼睛 mod | ✅ 13 圈正常 |

观感：68.1.1 蓄力**整只变红**、预警线**红色**（与普通版一致）。

### 遗留 / 下一步

- **普通 68.1.0 本轮没重测**（两次窗口都是 68.1.1）。它的代码路径自 v1.3.0 未变，
  且 `bossIdx>=0` 若不成立会退回原来的直写，理论无回归 —— 下次顺手 `spawn 68.1` 看一眼即可。
- **overlay 的对齐没有出现偏移**，`overlayScreenOffset` 保持 `Vector(0,0)`。
- **下一步：把 v1.3.3 上工坊**（线上仍 v1.0.3 → 会回写成 v1.0.4）。流程见 §六A，
  `dist/workshop-candidates/sweep/metadata.xml` 的 description/version 需要按批次改，`change-notes.user.json` 加 sweep 键文案。
  **必须用户明确说"发布"才加 `-Publish`。**

## 六·补四 扫掠 v1.0.4→v1.0.5 发布成功（2026-10-28 17:10，绿变体修复上线）

**流程**：`-Variant sweep` 单变体发布（zh 没动），一次通过，全程无焦点抢占失败。

**成功判据（三条全绿）**：

| 判据 | 结果 |
| --- | --- |
| 上传器回写版本号 | `1.0.4` → **`1.0.5`**（+0.0.1，成功尾声） |
| Steam API `time_updated` | **`1793178605`（2026-10-28 17:10:05）** |
| `hcontent_file` | `5724311181034256454` → **`7503552811010584615`** |
| `file_size` | `620086` → **`630778`** |
| `hcontent_preview` | `11320648326422287878` **未变**（`preserveRemotePreview=true`，符合预期） |

**线上描述验证（用 Python 抓页面，比 PowerShell 更稳）**：
`bb_paragraph` ×3、`<br>` ×17、字面 `[p]`/`[b]` **0 次**，新增的「普通充血怪与绿色变体都适用」条目已生效。
脚本（可复用）：

```python
# 用 venv python，带浏览器 UA 抓 workshop 页面
seg = re.search(r'class="workshopItemDescription"(.*?)</div>', html, re.S).group(1)
```

**新坑（重要）：上传器回写会破坏 CRLF。**
发布前我把 metadata 全文转成纯 CRLF（29/0），上传器回写版本号后又变成 **19 CRLF + 10 裸 LF**
（描述文本节点内的换行被写成 LF）。虽然这次线上渲染正常（因为上传用的是转好的文件），
但**下次发布前必须再转一遍 CRLF**，否则描述可能被折叠成一行。命令：

```bash
python -c "
p='dist/workshop-candidates/sweep/metadata.xml'
raw=open(p,'rb').read().decode('utf-8')
open(p,'wb').write(raw.replace('\r\n','\n').replace('\n','\r\n').encode('utf-8'))"
```

**本次发布内容**：`main.lua` = v1.3.3（md5 `1f8a387a`）；描述新增绿变体条目；
更新说明（`change-notes.user.json` 的 `sweep`/`sweep-en`）写的是"修复绿色变体两处观感问题，玩法数值无改动"。

**证据目录**：`artifacts/workshop-release/20261028-170921/`（`release-manifest.json` 含 Before 快照 +
`sweep-preview-before.png`）。注：本次**没有** before-upload 过程截图（zh 那次有 3 张），
toolkit 只在特定路径下截图，不影响判定。

**git**：`b1c536e`（候选）→ `2bcc5d9`（采纳回写）。

## 七、文件地图

| 路径 | 内容 |
| --- | --- |
| `mods\bloat_eye_maw_ring\` | 眼睛环 mod 源码（main.lua + metadata.xml） |
| `mods\bloat_brimstone_sweep\` | 扫掠 mod 源码（main.lua + metadata.xml） |
| `游戏目录\mods\bloat_eye_maw_ring\` | 部署副本（E:\steam\steamapps\common\The Binding of Isaac Rebirth\mods\） |
| `游戏目录\mods\bloat_brimstone_sweep\` | 部署副本 |
| `dist\workshop-candidates\zh\` | 眼睛 mod 发布候选（**线上内容，注意与 mods\ 源码不一致**，见 §三·补二） |
| `tools\check_lua.py` | 部署前静态自检（自动扫 `mods/*/main.lua`） |
| `tools\render_bloat_anims.py` | Bloat anm2 逐帧渲染成拼图（选动画/验观感） |
| `tools\save_log.py` | 快照 log.txt 到 `artifacts/logs/`，防重启丢日志 |
| `tools\make_preview.py` | 工坊预览图生成 |
| `tools\workshop-release-profile.json` | toolkit 发布档案（当前单变体 zh，ID=3827076565） |
| `tools\change-notes.user.json` | 更新说明（发布时用） |
| `PLAN_bloat_final_boss.md` | 终极 boss 方案全文（月领主映射 / M1~M4 路线 / 决策点，见 §八） |
| `artifacts\` | 证据目录 + 动画拼图 + 日志快照（gitignore） |
| `D:\dsh-workspace\game-modding-toolkit\` | 发布工具链（PS7；ModUploader 在游戏目录 tools\ModUploader\） |

> 注：旧的合并版源码 `mod\` 已删除（内容已拆到 `mods\` 两个目录）；
> 需要时可用 `git checkout HEAD -- mod` 从 git 恢复。

## 八、终极 Boss 方案（已立项未实施，2026-10-28）

用户想把充血怪做成终极 boss，参照泰拉瑞亚月亮领主（terraria.wiki.gg/zh/wiki/月亮领主）。
**完整方案在 `PLAN_bloat_final_boss.md`**，此处只存要点与状态：

- **可行性结论**：月领主核心机制与本 mod 已实证技术几乎一一对应——
  幻影死亡射线（蓄力 3s + 0.33s 无伤 + 扫 120°）与 v1.3.0 扫掠硫磺火参数几乎一字不差；
  弱点眼直接用 **68.11 眼睛实体**（Bloat 招牌意象天成）；眼死后的"克苏鲁真眼"=狂暴版眼睛；
  幻影眼群直接 spawn 原版追人苍蝇（AI 白嫖零代码）。**零新美术**
  （Bloat 本体放大当头、现成小 boss 放大当双手、Mom's Heart 缩放当核心）。
- **唯一真工程量**：多部件协同（部件生死时序 / 阶段门控 / 多实体动画与位置）——
  全是已验证模式的组合（门控/POST_UPDATE/压制/动画时间轴/钉死 Position/错相计时器）。
- **路线**：M1 单体狂暴版（先验手感）→ M2 三部件战（双手无敌载体+弱点眼开合周期+狂暴真眼错相）
  → M3 核心阶段（三眼灭 → Mom's Heart 解锁 → 终极模式）→ M4 打磨（演出/平衡/召唤）。
- **实施前需拍板 5 件事**（PLAN §四）：
  ① 视觉主题：Bloat 神格化（全 Bloat 系，倾向此）vs 缝合现成 boss；
  ② 数值基准：按 3~5 分钟战斗时长反推，用"总血量=X 颗红心"表达；
  ③ 月蛭砍不砍（建议砍，以撒禁疗实现脏）；
  ④ 召唤方式（新道具/挑战/替换层 boss）；
  ⑤ 工程结构：建议第三个独立 mod `bloat_apocalypse`，**复制**扫掠代码起步（零耦合惯例）。
- **前置**：v1.3.1 实测通过（M1 直接以扫掠 mod 代码为地基）。
