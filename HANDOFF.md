# Bloat 两个独立 mod + 终极 Boss 立项（2026-11-07：**m1.31 已部署（675ab78：血雨激活修复 + 眼激光两段式预警 + 连招环 x1.5 + 换档召蝇）——待实测**；新对话从 §〇 接手；两个已发布 mod 无待办）

> 给下一次会话用。可复用引擎知识在 `johnny_mod/REUSABLE-assets.md` §4.7/§4.8，  
> 会话记忆键 `bloat-eye-maw-ring-mod.md`。本文只写"接手即用"的当前态；  
> **接手顺序：§〇（交接快照：下一轮做什么 + 自检期望值）→ §十（实测现场，最新 10.38）→ §八/§九（规划）。**
> §四 是旧 mod 的唯一顺手小事，其余历史段落只作留档。

## 〇、交接快照（2026-11-07 收尾刷新，**新对话先读这一节**）

**一句话**：`mods/bloat_apocalypse` 当前 = **m1.31（m1.30 实测反馈四修：血雨激活/眼激光两段式/连招环 x1.5/换档召蝇，待实测）**。
**待实测**（判据 §0.3）：天降血雨 + 眼激光两段式 + 连招环射程 + 换档苍蝇 + 收尾环 18/18。
多写入者事故留档见 §10.13；**bloat_apocalypse/main.lua 归新对话独家负责**。

### 0.1 部署态（本会话核实）

| mod | 游戏目录状态 | 备注 |
| --- | --- | --- |
| `mods/bloat_apocalypse` | ENABLED | **m1.31 已部署**（配平 372/372、双闸门过、md5 `9622ba77`）；**待实测**；回退链 m1.31=`74fdd020` / m1.30=`7fac3c06` |
| `mods/bloat_brimstone_sweep` | DISABLED（用户主动关） | 红线目录 |
| `mods/bloat_eye_maw_ring` | ENABLED | 红线目录，一字节未改 |

### 0.2 ⚠ 多写入者事故（2026-10-31 深夜，已处置）

本会话实现 m1.7 期间，**另一会话将 apo main.lua 回退至 m1.6**（它看到的 m1.7 中间态有语法错误，
其恢复行为合理）。结果：工作树 = m1.6 干净态；本会话的 m1.7 改动丢失（未提交），**脚本可重放**。
**教训：两个会话不能同时写同一个文件——归属必须先声明**（详见 §10.13）。

### 0.3 当前待办（按优先级）

1. **实测 m1.31（判据全列）**：①**天降血雨**（终于激活——m1.29 根因=`peepLobEnabled` 忘关，
   `if` 恒真导致雨分支不可达；`peep rain fired ... drops=5/5` + 落地 `ring boom ok=true`；
   `drops=0/5` 有 WARN = 成员缺失报我换方案）；②**科技眼激光两段式**：`eye laser warn ...`
   （0.66 秒无害预警线）→ `eye laser fire`（同角度真激光）——先躲开线再打，间隔 4 秒；
   ③**连招环射程 x1.5**：`peep combo ring bolts=8` 环弹飞 ≈240px（原 160）；④**换档苍蝇**：
   `tier up` 时 `bloat fly spawn` ×2（Attack Fly 3.43 绕体骚扰）；⑤**收尾环 18/18**
   （`ring boom ok=true` ×18 零 WARN）。
2. **M1.5 打磨候选**：换体演出细化；技能数值校准（`peepRain*`/`peepCombo*`/`eyeShooter*` 等 CFG 键）。
3. **M4 前置探路**（PLAN §四·补 ④）：自定义挑战 + 自定义房间支持验证。
4. **等拍板**：④ 月蛭砍不砍（简化版方案已给）、数值加压、metadata/发布（发布须用户明说）。
5. 顺手回归：普通 68.1.0 直写路径（m00014，用户置后）。
6. 挂起小项：幻影矢双递减怪癖（节奏快一倍，用户已认可）；绿 boss 原版泪弹被误标 isVolley（§10.27）。

### 0.4 等用户拍板（两条）

- **④ 月蛭砍不砍**（§八 建议砍；简化版"黑血凝块"方案已给：Leech 3.56 + 存活期 boss 缓回血）。
- **apo metadata 版本对齐/发布时机**（发布必须用户明确说「发布」，见 §九 红线）。

### 0.5 只读自检（期望值）

```powershell
python tools/check_lua.py            # 期望 CHECK-LUA=OK（apo 370/370 + 7 回调；sweep 126/126；ring 27/27）
git status --porcelain=v1            # 期望 0 条（工作树干净）
git rev-parse --short HEAD           # 期望 43e2ddb 或更新（HANDOFF 提交后顺延）
```

部署核对：游戏目录 apo main.lua md5 = `9622ba77`（2,208 行；⚠ 工作树文件实际为 CRLF/混合行尾，
与旧交接注的"LF"不符——autocrlf 所致，运行无碍，md5 一致即部署正确）。语法闸门：python 包
luaparser 的 `ast.parse` 无异常 = OK（本轮证据 `artifacts/ast_apo_m132.*`；不是 exe）。
日志快照：`python tools/save_log.py`。

### 0.6 红线（照 §九 原文，任何时候有效）

- **不改** `mods/bloat_eye_maw_ring/`、`mods/bloat_brimstone_sweep/` 的任何文件。
- 血量、攻击节奏全部走 CFG 常量；**校准期只调数值不改结构**。
- 发布 = 用户明确说「发布」才做；其余流程见 §五/§六。
- **多会话并存时：bloat_apocalypse/main.lua 只归一个会话写**（本次事故的根因）。

## 一、现状速览
## 一、现状速览

| 事项 | 状态 |
| --- | --- |
| 结构 | **已拆成两个互不依赖的 mod**：`bloat_eye_maw_ring`（眼睛发黑圈）/ `bloat_brimstone_sweep`（本体扫掠硫磺火） |
| 玩法代码 | 扫掠 mod：v1.1.0 / v1.2.0 / v1.3.0 实测通过；v1.3.1 已回退；**v1.3.3 实测通过**（绿变体两 bug 修好，§三·补八），当前部署=v1.3.3（md5 `1f8a387a`）；眼睛 mod 线上=30fps 修正版（v1.2.2），与 `mods\` 源码一致（§三·补二 的"不一致"已随 v1.2.0 发布消除） |
| 待解决 | **无阻塞项**。唯一未覆盖：普通 68.1.0 —— **旧扫掠 mod 与 `bloat_apocalypse` 到 m1.2 实测为止都只验到 68.1.1**（代码路径自 v1.3.0 未变，理论无回归），下次顺手 `spawn 68.1` 看一眼（不阻塞新项目） |
| 待办 | **两个已发布 mod 无待办**（工坊最新：眼睛 [3827076565](https://steamcommunity.com/sharedfiles/filedetails/?id=3827076565) = **v1.2.2**；扫掠 [3828686827](https://steamcommunity.com/sharedfiles/filedetails/?id=3828686827) = **v1.0.5**）。**新项目 `mods/bloat_apocalypse` 已建到 v0.1.0-m1.2 且实测通过**（§十，最新 10.7/10.8）；未提交、未发布 |
| 终极 Boss | 双形态（Peep 3.5k → Bloat 7.5k，总 ~1.1 万）已拍板；入口=自定义挑战、双手=裁 Bloat 贴图、结构=`bloat_apocalypse`。**M1 骨架已建成 = v0.1.0-m1.2（Bloat 狂暴单体 + 同向接力双束），两轮手感缺陷已修完并实测通过**。下一步见 §10.7 末段调参顺序 / §10.6 旧账 |
| GitHub | 私库 uncertainbyer/bloat_eye_mod，HEAD = `dc48005`（m1.3 + 快照收尾），**工作树干净**；toolkit 仓库 = 7db1409 |
| 发布工程 | toolkit 全链路实证：双变体、预览图更换（§六·补三）、单变体发布 `-Variant`（§六·补四）、CRLF 回写坑（§六·补四） |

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

### v1.3.0（2026-10-27 18:20，仅扫掠 mod；**已实测通过**，见 §三·补四）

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

## 三·补二 线上眼睛 mod ≠ 拆分源码（~~历史问题~~ **已随 v1.2.0 发布解决**）

> ⚠ 本段是 2026-10-28 上午的排查记录。当天 12:10 已把 30fps 修正版发布为线上 v1.2.0→v1.2.2，
> **现在线上 = `mods\bloat_eye_maw_ring` 源码**，下表的差异已不存在，仅留档。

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

1. ~~**git 未提交**~~ **已解决**（2026-10-28）：全部历史改动已分批提交推送，当前工作树干净、
   HEAD=`a0d8d11` 已推 origin，发布门禁可随时通过。（2026-10-29 又产生未提交的文档改动，见 §一 GitHub 行）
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

## 四、旧 mod 的顺手回归（不阻塞新项目；新项目从 §九 开始）

> v1.3.3 的完整测试清单已在 2026-10-28 17:03 **全部通过**（判据见 §三·补八），旧清单已删。

**唯一剩余：普通 68.1.0 的顺手回归。** 本轮两次扫掠窗口都是 68.1.1，普通版的直写路径
（`pulseMode="auto"` 下 `bossIdx>=0` 不成立 → 走 direct-spr.Color）没被走到。
代码自 v1.3.0 未变、理论无回归，测一眼即可收尾：

- 控制台 `spawn 68.1`（普通白那只），等 8 秒触发扫掠
- 期望：蓄力**整只变红**、预警线**红色**、`charge start ... type=68.1.0 ... tinted=? overlay=false`、
  `charge pulse ... mode=direct-spr.Color`、全流程成套、零 `unsuppressed laser`
- 日志 `C://Users//yang//Documents//My Games\Binding of Isaac Repentance+\log.txt` **每次启动重写**
  → 测完先 `python tools/save_log.py` 快照，再重启游戏
- `spawn 68.11` 直出的眼睛会立即死亡，测眼睛必须实战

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
- **屏震**：`Game():ShakeScreen(duration, intensity)`；`(5,2)` 几乎无感、`(12,10)` 才明显
  （johnny_mod 实证参数）。M1.5 过渡演出用 `(12,10)` 起步，即 Mama Mega 同款体感
- **anm2 关键帧语义**（容易看错）：`<Frame>` 每条是**关键帧**，`Delay` = 持续帧数（不是每帧一条）；
  `XPivot/YPivot` 是**源图像素**；`XScale/YScale` 是**百分比**；源图矩形是 `XCrop/YCrop` 不是 X/Y
- **github.com 间歇断连**（api.github.com 通/git 断=正常现象）：探测循环等窗口  
  `for i in $(seq 1 15); do python -c "import socket; socket.create_connection(('github.com',443),timeout=4)" 2>/dev/null && break; sleep 8; done`
- **metadata.xml 必须纯 CRLF，且上传器回写会破坏它**：发布前后都要全文转一遍
  （命令见 §六·补四；LF 会让 ModUploader 把描述折叠成单行，BBCode `[p]`+`[b]` 是双保险）
- **抓工坊页面 / 调 Steam API 用 venv python + 浏览器 UA**（`WebFetch` 会被 Steam 拦；
  PS 工具偶发 `sandbox-center cmd decisionRecord missing actual resource subject` 沙箱内部错误，
  同一请求 python `urllib` 直接成功）
- 工具链红线：每变体至多一次 Upload、超时不重试、用户明确说"发布"才加 `-Publish`

## 六、发布流程（两个条目都已上线，之后的更新全部走 toolkit）

**A. 通用流程（眼睛=zh 变体 / 扫掠=sweep 变体，均已有 publishedFileId）**
1. `cp mods/<mod>/main.lua dist/workshop-candidates/<variant>/main.lua`
2. `dist/workshop-candidates/<variant>/metadata.xml` version +1（上传器会自动再 +0.0.1 回写，**采纳回写为准**）
   ⚠ **发布前后都要把 metadata 全文转一遍 CRLF**（§五、§六·补四）
3. `tools/change-notes.user.json` 更新说明（键名 = 变体名：`zh` / `sweep`，英文键 `en` / `sweep-en`）
4. git 提交推送（门禁要求工作树干净且 HEAD 已推 origin）
5. 只读预检（须见 `WORKSHOP_PUBLISH_PREFLIGHT=OK`）：  
   `pwsh ./game-modding-toolkit/capabilities/publishing/steam-workshop/Invoke-WorkshopRelease.ps1 -ProjectProfile D:/dsh-workspace/bloat_eye_mod/tools/workshop-release-profile.json -Variant <variant>`
6. 用户明确说"发布" → 加 `-Publish -ChangeNotesFile D:/dsh-workspace/bloat_eye_mod/tools/change-notes.user.json`  
   尾部若报"发布后项目工作树发生变化"=上传器回写版本号，**是成功尾声不是失败**
7. 核实：Steam API `GetPublishedFileDetails` 看 `time_updated` / `hcontent_file` / `file_size` 三项变化
   （`hcontent_preview` 不变 = 预览图没换，符合 `preserveRemotePreview: true`），然后 `git add -A && git commit && git push` 采纳

**B. 首发新条目（仅当将来开第三个 mod 才需要）**
- 工具链**只支持更新已有条目**：首发必须手动跑 `GAME\tools\ModUploader\ModUploader.exe`
  （Load metadata → preview → notes → Upload → 从网址拿 publishedFileId），
  回填 metadata 与 profile `variants` 后交 toolkit 管理。眼睛/扫掠的首发现场见 §六·补二/§六·补三。

**C. 换预览图**：profile 置 `preserveRemotePreview=false` → 发布 → 核实 `hcontent_preview` 变化
（不是 `preview_url`）→ **改回 true**。详见 §六·补三。

## 六·补 v1.2.0 发布中断现场（2026-10-28 00:41，~~待续~~ **已续，见 §六·补二**）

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

**~~扫掠 mod 首发也排队中~~（已完成，见 §六·补三）**：候选已全部备好（`dist/workshop-candidates/sweep/`：main.lua +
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

## 三·补五 v1.3.2 修绿色变体（68.1.1）两个观感 bug（2026-10-28 中午，~~待实测~~ **实测失败，被 v1.3.3 取代**）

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

## 三·补六 v1.3.2 实测失败 + 关键结论：染色在渲染层（2026-10-28 13:13；"champion"归因已被 §三·补八 纠正）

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

## 三·补七 v1.3.3 换思路重做绿变体两 bug（2026-10-28 傍晚，**已实测通过，见 §三·补八**）

> 本段写于实测前，其中的"身份是 champion"假设已被 §三·补八 纠正（实为 boss color 变体）；
> 修法本身全部验证有效，保留作设计记录。"若仍失败"的候选方案已作废。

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

**~~若 v1.3.3 仍失败，下一步候选~~（已不需要，全部通过）**：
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
  且 `bossIdx>=0` 若不成立会退回原来的直写，理论无回归 —— 下次顺手 `spawn 68.1` 看一眼即可（§四）。
- **overlay 的对齐没有出现偏移**，`overlayScreenOffset` 保持 `Vector(0,0)`。
- ~~下一步：把 v1.3.3 上工坊~~ → **已完成**：同日 17:10 发布为线上 **v1.0.5**，见 §六·补四。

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
| `dist\workshop-candidates\zh\` | 眼睛 mod 发布候选（线上 v1.2.2 的内容） |
| `dist\workshop-candidates\sweep\` | 扫掠 mod 发布候选（线上 v1.0.5 的内容） |
| `tools\check_lua.py` | 部署前静态自检（自动扫 `mods/*/main.lua`） |
| `tools\render_bloat_anims.py` | Bloat anm2 逐帧渲染成拼图（选动画/验观感） |
| `tools\save_log.py` | 快照 log.txt 到 `artifacts/logs/`，防重启丢日志 |
| `tools\make_preview.py` | 工坊预览图生成（眼睛）；`make_preview_sweep.py`（扫掠） |
| `tools\verify-workshop-candidates.ps1` | 发布 verify 钩子（只读校验候选完整性） |
| `tools\workshop-release-profile.json` | toolkit 发布档案（双变体：zh=3827076565、sweep=3828686827） |
| `tools\change-notes.user.json` | 更新说明（发布时用） |
| `PLAN_bloat_final_boss.md` | 终极 boss 方案全文（月领主映射 / M1~M4+M1.5 路线 / 双形态设计 §三·补 / 决策记录 §四·补，见 §八/§九） |
| `artifacts\` | 证据目录 + 动画拼图 + 日志快照（gitignore） |
| `D:\dsh-workspace\game-modding-toolkit\` | 发布工具链（PS7；ModUploader 在游戏目录 tools\ModUploader\） |

> 注：旧的合并版源码 `mod\` 已删除（内容已拆到 `mods\` 两个目录）；
> 需要时可用 `git checkout HEAD -- mod` 从 git 恢复。

## 八、终极 Boss 方案（已立项未实施，2026-10-28；2026-10-29 已拍板并加双形态）

用户想把充血怪做成终极 boss，参照泰拉瑞亚月亮领主（terraria.wiki.gg/zh/wiki/月亮领主）。
**完整方案在 `PLAN_bloat_final_boss.md`**，此处只存要点与状态：

- **可行性结论**：月领主核心机制与本 mod 已实证技术几乎一一对应——
  幻影死亡射线（蓄力 3s + 0.33s 无伤 + 扫 120°）与 v1.3.0 扫掠硫磺火参数几乎一字不差；
  弱点眼直接用 **68.11 眼睛实体**（Bloat 招牌意象天成）；眼死后的"克苏鲁真眼"=狂暴版眼睛；
  幻影眼群直接 spawn 原版追人苍蝇（AI 白嫖零代码）。**零新美术**
  （Bloat 本体放大当头、Mom's Heart 缩放当核心、双手从 Bloat 贴图裁）。
- **唯一真工程量**：多部件协同（部件生死时序 / 阶段门控 / 多实体动画与位置）——
  全是已验证模式的组合（门控/POST_UPDATE/压制/动画时间轴/钉死 Position/错相计时器）。
- **路线**：M1 单体狂暴版（Bloat 形态先验手感）→ **M1.5 双形态**（Peep 加强版序章 → 眼睛弹出 →
  Bloat 神格化，屏震用 Mama Mega 同款 `ShakeScreen(12,10)`）→ M2 三部件战 →
  M3 核心阶段 → M4 打磨。详见 PLAN §三/§三·补。
- **实施前需拍板 5 件事（PLAN §四）→ 2026-10-29 已拍板（详见 PLAN §四·补）**：
  ① 视觉主题 = **Bloat 神格化**（头=本体放大、核心=Mom's Heart、三眼=68.11、**双手=从 Bloat 贴图裁手做自定义 NPC**）；
  ② 数值 = **接近 Hush 量级**（总血 ~1.1 万 = Peep 3.5k + Bloat 形态 7.5k；7.5k 到 M2/M3 再拆双手/三眼/核心）；
  ③ 召唤方式 = **自定义挑战**；
  ④ 月蛭建议砍（待最终确认）；⑤ 工程结构 = 第三个独立 mod `bloat_apocalypse`（按建议执行）。
- **⑥ 战斗结构（10-29 新增）= 双形态换体**（非 Hush 式同实体换招）：详见 PLAN §三·补；三个坑——
  Peep 别真死（门锁/结算）、血条换体重置、阶段 1 保持机动不钉死。
- **新增两个前置技术探路（M1 期间并行做）**：A. 自定义 NPC + 自定义 anm2（裁手部贴图）；
  B. 自定义挑战 + 自定义房间/竞技场布局。
- **前置**：✅ 已满足（扫掠 v1.3.3 实测通过，M1 直接以扫掠 mod 代码为地基）。

## 九、下一步：终极 Boss M1 开工清单（2026-10-29 交接，零代码起步）

> 完整方案/拍板/设计细节在 `PLAN_bloat_final_boss.md`（§三·补 = 双形态设计、§四·补 = 决策表）。
> 现状：`mods/bloat_apocalypse/` **还不存在**；两个已发布 mod 不受影响，M1 与它们零耦合。
> ⚠ 本节的"还不存在/待建"已被 **§十** 取代（2026-10-30~31：骨架已建成、已部署、
> 首轮实测 → v0.1.0-m1.1 → v0.1.0-m1.2 手感修复**已实测通过**）。本节保留作开工清单的历史记录，
> **其中"第一里程碑：双对扫"已被 m1.2 的同向接力取代（见 §10.7），别照它施工。**
> **M1 不需要 Peep、不需要自定义 NPC/自定义挑战，因此不被任何探路阻塞，可直接开工。**

**M1 目标**：Bloat 单体狂暴版（最终形态的阶段 2），血量 ~7.5k，普通 boss 房 90~120 秒打完。
验收 = 手感像"充血怪疯了" + 帧率不炸 + 数值可校准。

### 第一步：骨架（建议一次会话内完成）
1. 建 `mods/bloat_apocalypse/{main.lua, metadata.xml}`：metadata 版本 `0.1.0`、name/description 占位；
   日志标签统一 `[bloatapo]`（`[bloat` 前缀天然被 `save_log.py` 收录）。
2. 从 `mods/bloat_brimstone_sweep/main.lua` **复制**（不是引用）这套已验证模块：
   CFG 头部、`isBloatBody()`、`sweepGate()`、overlay 红脉冲（`pulseMode` + `Sprite:RenderLayer`）、
   自管动画时间轴（Play(reset)+SetFrame）、`killBossLaser()/purgeBossLasers()`、`MC_POST_UPDATE` 清扫。
3. 校验：`python tools/check_lua.py`（确认它扫 `mods/*/main.lua` 能覆盖新目录）+ lupa SYNTAX OK。

### 第一里程碑：双对扫可玩闭环
- 控制台 `spawn 68.1` → 空闲 8 秒 → **双对扫死亡射线**（两道扫掠 180° 相位差反向转）打出；
  伤害规则（10 帧无伤后一红心）、压制原版攻击、窗口结束全部正确；
- `spawn 68.1.1` 同一套必须走 overlay 分支（`charge start ... overlay=true`）；
- 判据照 §三·补八 的日志表：零 `unsuppressed laser`、零 `Error in "..."`。

### 后续攻击逐个加（每加一个实测一次）
- 向心环爆：复用眼睛 mod 的黑圈代码，反向用（环向玩家收缩）
- 幻影矢轮射：tear + 按玩家速度预判提前量
- 68.11 小眼骚扰：定时 spawn 2 只、限时存活
- 66%/33% 两档：overlay 换色（绿→暗红→白热）+ 每档加一轮攻击

### M1 之后（暂不动）
- **M1.5**：Peep 加强版序章（3.5k）+ 换体过渡（眼睛弹出 → `ShakeScreen(12,10)` → Bloat 登场，
  门锁/血条交接，见 PLAN §三·补）
- **M2**：双手（裁 Bloat 贴图做自定义 NPC）+ 三弱点眼（68.11）
- **M4**：自定义挑战入口 + 自定义房间（两个探路不阻塞 M1，可并行）

### 红线
- 不改 `mods/bloat_eye_maw_ring/`、`mods/bloat_brimstone_sweep/` 的任何文件；新 mod 独立 CFG/回调/日志
- 部署/发布流程同 §五/§六；发布仍需用户明确说"发布"
- 血量、攻击节奏全部先做成 CFG 常量，M1 校准期只调数值不改结构

## 十、M1 骨架实测记录 + v0.1.0-m1.1 / m1.2 手感修复（2026-10-30 ~ 10-31）

> 状态：`mods/bloat_apocalypse/` **已存在并已部署**（main.lua 1,000 行 / 51,807B / LF；
> metadata.xml 1,227B / CRLF，描述已改 v0.1.0-m1.2）。
> 部署目录 `E:\steam\steamapps\common\The Binding of Isaac Rebirth\mods\bloat_apocalypse\`，
> 两文件与仓库 md5 一致（main.lua `f0fa51ce898f4d213f6a7756da9a85c0`，
> metadata.xml `f2903210d26eba1e30cd43d5eb855f5e`）。
> ⚠ 10.1~10.6 是 **v0.1.0-m1.1** 那一轮的现场记录（含当时的行号/md5），
> **m1.2 的全部改动见 10.7**；10.5 的“下一步”已被 10.7 取代。
> ✅ **v0.1.0-m1.2 已于 2026-10-31 08:46 实测通过**（五条判据全绿，见 10.7 末段）；10.8 记本轮环境侧的事。
> `bloat_brimstone_sweep` 仍在 disable.it 状态（用户主动关的）→ 场上只有一个 68.1 驱动，
> `bloat_eye_maw_ring`（68.11）照常启用。**红线未越：两个已发布 mod 一个字节都没改。**

### 10.1 骨架验收（首轮 68.1.1 实测，2026-10-29 23:49 那轮日志）
§三·补八 判据表**全绿**：`unsuppressed laser`=0、`window end`=3 次、`damage on`=8 条、
无 `[bloatapo] Error`；68.1.1 走 overlay 分支正确（`tinted=true overlay=true`）、
预警线脱钩正确（`detached=true parent=nil spawner=nil`）。
4 条 `Error in "PostUpdate"` 全是第三方（`! coming down stomps_2878352867/main.lua:3442` ZoneLink nil），与本 mod 无关。
→ **骨架的地基是好的**，问题只出在两个手感数值/一条漏写的逐帧逻辑。

### 10.2 用户反馈的两个缺陷（m00256）与根因
**①「刚开始的预警线也有伤害」**
`预警线的 CollisionDamage=0 原来只在 `startCharge` 生成那一帧写一次（main.lua 旧 L367）。
`MC_POST_LASER_UPDATE` 的 ① 分支明确用 `not d.isAim` 排除预警线、② 分支只处理 `isSweep`
→ 从第 2 帧起引擎逐帧恢复默认伤害。**父 mod `bloat_brimstone_sweep` 有完全相同的写法**
（373 行设 0，655/665 只管 isSweep），属红线，**本次不动，留给后续单独议**。

**②「这个激光躲不掉」**（三条叠加，缺一都还能躲）
- (a) 旧 `sweepSpecs` 在 arc=180 时，两条束共用的是**正对玩家的 180° 半平面**
  （`[axis-90, axis+90]`），不是"铺满 360°、零安全角"——**这个说法我之前写错过，已在代码注释里更正**。
  危险区恰好是半个平面，唯一活路在 boss 背后，必须横穿一条束才过不去。
- (b) `MaxDistance=0`（日志实测 `maxdist=0.0`）→ 束横贯整间房，绕不过束尾。
- (c) 180°/60 帧 = **3°/帧**；束碰撞半宽 Radius=80（全宽≈160px），在 240px 距离上切向
  ≈12.6px/帧 > 玩家 ≈6px/帧 → 玩家跑不赢束。
（boss 定身是生效的：`frozenPos` + `Velocity=0`，所以漂移不是原因。）

### 10.3 v0.1.0-m1.1 改了什么（只动数值 + 一条逐帧逻辑，结构未动，守 §九 红线）
| 项 | 旧 | 新 | 作用 |
|---|---|---|---|
| `sweepArcDegrees` | 180 | **110** | 危险扇形只剩 110°，全程恒定 250° 不被扫 |
| `sweepAimOffset` | — | **15（新键）** | 扇形整体侧偏，交汇点落在 axis+15°，不再正对玩家 |
| `sweepFireFrames` | 60 | **85** | 角速度 3°/帧 → 1.29°/帧（切向 5.4px/帧 < 玩家 6px/帧，能跑赢） |
| `sweepBeamMaxDistance` | — | **480（新键）** | 束尾之内才是危险区，可绕后 |
| `aimHoldFrames` | — | **210（新键）** | 防"僵尸红线"的兜底上限 |
| `holdAimLaser()` | — | **新函数** | 逐帧钉 `CollisionDamage=0` + `MaxDistance` + `clampAngle` 后的角度 |
| `clampAngle()` | — | **新函数** | `AngleDegrees` setter **不会**自己归一（`ShootAngle` 会），逐帧重设必须先夹到 (-180,180] |
| POST_LASER_UPDATE ③ | — | **新分支** | `if d.isAim then` 第二道保险，不依赖 NPC_UPDATE 与激光更新的先后顺序 |

CFG 现 **31 键**（28→31，L63-L129）；`check_lua.py` 全部 OK、luaparser AST 无 stderr（语法过）。
`tools/check_lua.py:23` 的 REQUIRED 列表含 bloat_apocalypse 那条**仍在**（本次唯一新增文件）。

### 10.4 ⚠ 本轮踩到的 Lua 坑（值得记住）
把 `holdAimLaser` 写在 `startCharge` **之后** → `local function` 在其定义前不可见，
调用点会解析成 **nil 全局**，运行时直接报错，而 `luaparser` **只查语法、查不出这个**
（AST 里它就是一次普通函数调用）。已把整段移到 `clampAngle` 之后、`startCharge` 之前
（现 main.lua **L246** 定义 / **L467** 与 **L660** 两处调用；③ 分支在 **L786**）。
→ 以后新增被上文调用的 `local function`，必须**先用 grep 核对定义行号 < 调用行号**，
不能只靠 luaparser 绿灯。

### 10.5 下一步（**待用户实测**）
1. 游戏需**重新启动**才会加载新代码（当前无 Isaac 进程，log.txt 停留在 2026-10-29 15:49Z，
   基线已存 `artifacts/logs/log_20261030-135036.txt`）。
2. 控制台 `spawn 68.1` 与 `spawn 68.1.1` 各跑一轮，验收判据：
   - `loaded (v0.1.0-m1.1: ... arc=110 offset=15 ... beam=480` —— 确认新代码进了；
   - `aim spawn ... dmg=0.0 maxdist=480.0` 之后**逐帧不再有预警线伤害**（用户体感：碰红线不掉血）；
   - `fired ... arc=110 #1 start=... dir=1 #2 start=... dir=-1`；
   - 体感「能躲」：站扇形内应能在 ~1 秒内走出去，而不是往哪都是墙。
3. 若还嫌难躲，按顺序只调数值：`sweepArcDegrees` 110→90 → `sweepFireFrames` 85→100 →
   `sweepBeamMaxDistance` 480→380。**别动结构**。
4. 若预警线仍掉血，说明 ③ 分支也晚于引擎判定 → 改为在 `MC_PRE_LASER_UPDATE` 或在
   `holdAimLaser` 里同时 `laser.Velocity = Vector(0,0)` 前先取角度，需要实测日志才能定。
5. ⚠ **本轮唯一有不确定性的改动 = 给预警线钉 `MaxDistance=480`**。
   `MaxDistance` 在激光族里"究竟是射头的行进上限、还是光束可见长度"这一条，本仓库没有定论
   （§四 L198 只记过"没设 MaxDistance → 细红线横贯全房"这个现象）。
   实测如果出现"预警线变成一小截 Stub / 蓄力期看不到对准指示" →
   **不要改结构**，把预警线和开火束的长度拆成两个键（例如 `aimMaxDistance`，预警线用 0=不限长），
   `sweepBeamMaxDistance=480` 只留给 `fireSweep`。这是纯粹的一行 CFG 拆分。
6. `metadata.xml` 的 `<version>` 仍写 `0.1.0`（Steam 只显示这个数）；代码内版本串是
   `v0.1.0-m1.1`，以 `loaded (v0.1.0-m1.1: ...)` 日志为准。真要发版再一起对齐。

### 10.6 仍未做的旧账（m1.2 实测后逐条复核）
- **普通 68.1.0 回归**（m00014，用户置后）：v1.3.3 两轮窗口都只验到 68.1.1；§四 L289-302。
  M1 到 **m1.2 实测之后仍然只覆盖 68.1.1**（那轮 3 个窗口全 `sub=1 tinted=true overlay=true`），
  68.1.0 分支（`resetBossColor` 的存档/恢复路径）两轮都没验到 → 下一轮 `spawn 68.1` 顺手一起补。
- **④ 月蛭砍不砍**：等用户拍板（§八 建议砍）。
- git 工作树仍脏：`M HANDOFF.md`、`M PLAN_bloat_final_boss.md`、`M tools/check_lua.py`、
  `?? mods/bloat_apocalypse/`（HEAD=bfd2da0，未提交）。

### 10.7 v0.1.0-m1.2：预警线伤害彻底修掉 + 双束改同向接力（2026-10-31 00:41 落盘）

用户反馈（m00869）：蓄力期被红线扫到掉血；开火期绕不到束尾，「两条激光从红线两边收束到中间，
而红线一直跟着玩家，不可能躲开」。用户批准 A–E 五项（m00924「按这个」）。

**根因①（预警线有伤害）= 时序，不是漏写**
引擎在 `Laser:Update` 内部结算碰撞伤害，`MC_POST_LASER_UPDATE` 在其**之后**触发 →
每帧写的 0 只能等下一帧生效，**生成当帧必漏**。旧的三处钉法（spawn 时写一次、`holdAimLaser` 每帧、
`MC_POST_LASER_UPDATE` 的 ③ 分支）都逃不出这个时序。唯一在结算点同步拦截的钩子是 `MC_ENTITY_TAKE_DMG`。

**根因②（开火躲不掉）= 几何**
旧 `sweepSpecs` 里 #1 顺时针、#2 逆时针，两条束**相向**，必在 axis+offset（正对玩家处）交汇 →
往哪边跑都是迎着一条束；再叠加 axis 每帧 `targetAngle()` 重算，红线永远正对玩家、**零预判**。

**改法 A–E（全部落在 `mods/bloat_apocalypse/main.lua`；结构层改动，仅此一次破例）**
| 项 | 内容 | 位置 |
|---|---|---|
| A | 新增 `MC_ENTITY_TAKE_DMG`：`isAimLaserSource()` 三重判定（`Type==ENTITY_LASER` + `ToLaser()` + `ld.isAim==true`，全程 pcall），命中玩家则 `return false` 取消伤害。开火束 `isSweep` 不受影响；回调缺失时 log WARN | L879-897 |
| B | `startCharge` 锁定 axis：`d.aimAxis=a0`、`d.aimSpecs=sweepSpecs(a0)`；`MC_NPC_UPDATE` charge 分支不再重算，只按 `ad.aimAngleDeg` 钉；`fireSweep` 沿用 `d.aimAxis`（缺失才回退 + log WARN） | L470-475 / L708-717 / L539 |
| C | `sweepSpecs` 改**同向接力**：`gap=sweepBeamGapDeg`、`per=max(1, arc-gap*(n-1))`、`first=axis+offset-arc/2`、第 i 条 `start=first+gap*(i-1)`、`dir` 恒 `+1` | L213-234 |
| D | 预警线改 N 条，各画在**自己那条束的真实起点角度**（`ad.aimAngleDeg`/`ad.aimIdx`），长度取 `sweepBeamMaxDistance` | L471-524 / L902-934 |
| E | CFG 新增 `sweepBeamGapDeg = 45`；CFG 31 → **32 键** | L66 起 |

**几何复算（n=2, arc=110, gap=45, offset=15）**：#1 起点 axis-40 扫 65° 收于 axis+25；
#2 起点 axis+5 扫 65° 收于 axis+70；并集恒为 `[axis-40, axis+70]` = 110°，扇形外 **250° 全程安全**；
束速 65/85 ≈ **0.76°/帧**，240px 处切向 ≈3.2px/帧 < 玩家 ≈6px/帧（跑得赢）。

**静态闸门**：`luaparser` AST 无 stderr（`artifacts/ast_apo_m12.json`）；`python tools/check_lua.py` →
**CHECK-LUA=OK**（apo 176 开/176 闭、7 回调全 OK；sweep 126/126、ring 27/27 **未动**）；
CFG 键审计（先剥注释）defined 32 / used 32，双向零缺口。

**部署**：main.lua md5 `f0fa51ce898f4d213f6a7756da9a85c0`（51,807B）、metadata.xml md5
`f2903210d26eba1e30cd43d5eb855f5e`（1,227B），src==dst，目录无 `disable.it`；
metadata 描述同步改 m1.2（镜面对扫→同向接力、逐帧跟人→锁定轴）。回滚锚点 = m1.1 的
`0155687561b7db7d9c18fe334527c952`（43,900B）。

顺手清掉三处过时注释（**只改注释不动逻辑**）：L92「双对扫窗口」→「接力扫窗口（双束同向）」、
L93 `sweepLaserCount` 注释、L819 ② 分支注释。

**实测判据 → 已实测通过**（2026-10-31 08:46 那轮，快照 `artifacts/logs/log_20261031-085937.txt` 60,216B / `.bloat.txt` 10,052B）
1. ✅ `loaded (v0.1.0-m1.2: ... gap=45 ...)` —— 进的是新代码；`aim damage block via MC_ENTITY_TAKE_DMG` 注册行在位。
2. ✅ 3 个窗口 × 2 条 `aim spawn` = 6 条，全部 `maxdist=480.0 timeout=55 dmg=0.0 detached=true parent=nil spawner=nil`（改法 D 生效）。
3. ✅ `fired` 3 条全部 `dir=1`，零 `-1`（改法 C 生效）；`charge start` 的 axis 与 `fired` 的 axis 三条全一致（163.4 / -160.8 / -43.3）→ 改法 B 锁定生效。
4. ✅ 改法 A 有硬证据：`blocked aim-laser damage f=374 amount=1.0 flags=8`（该日志 30 帧节流，只 1 条≠只挡一次）。用户口述同确认。
5. ✅ 用户体感（m01073）：「现在差不多能跑开了，且蓄力期站红线里好像不掉血」。
   其余计数器：WARN 0、ERROR 0、unsuppressed 0、foreign 0；`damage on` 6 条（每窗口 idx=1/2，age=10 符合 grace）；
   窗口时序正常（gate pass f=336 → charge → fired f=381（45 帧）→ window end f=466（85 帧））。

**10.5 第 5 条的疑虑已被实测消解**：给预警线钉 `MaxDistance=480` 没有让红线变成一小截 Stub，预警线仍完整可见；
暂不需要拆 `aimMaxDistance`。若日后出现"看不到对准指示"，再按 10.5 那行拆键。

日志里 15 条 `Error in "PostUpdate"` 全部来自第三方（`! coming down stomps` 的 ZoneLink nil、`implikeprobe` 的 scanReport nil），
与本 mod 无关 —— 别误判成自己的问题。

若仍嫌难躲，**只调数值别动结构**，按顺序：`sweepBeamGapDeg` 45→30 → `sweepArcDegrees` 110→90 →
`sweepBeamMaxDistance` 480→380。

### 10.9 向心环爆实现（v0.1.0-m1.3，2026-10-31，待实测）+ 一次并发写入事故

**9 处改动**：CFG +7 键（burst*）；新增 `spawnBurstRing`/`startBurst`（环=Isaac.Spawn THICK_RED + subtype 3，Parent=boss，半径/伤害逐帧自驱动——眼睛 mod 同款经验）；NPC_UPDATE 轮换分发
（sweep↔burst 交替，gate pass 行新增 `attack=` 字段）；burst 状态分支（按 spacing 逐个放圈、窗口结束复位）；POST_LASER_UPDATE ②′ 驱动分支（半径 260→0 线性、grace 10 帧后伤害 2、无主圈清理）；
三处豁免（purgeBossLasers/① 压制/WARN 检查排除 isBurstRing，否则圈会被窗口压制误杀）。
68.1.1 的圈被染绿=绿 boss 绿圈，故意保留（同 v1.3.2 的 champion 染色结论）。

**⚠ 并发写入事故（已恢复，教训留档）**：本轮实现时另一会话仍在活动，我的写入与它的保存互相覆盖，
工作树副本一度变成 1,440 行杂交体且语法损坏（185/188）。恢复链：git HEAD（7d66721，m1.2 已入库）
→ checkout 干净基线 → 重放 9 处改动。**教训：①多会话并存时改同一个文件必须先确认归属；
②python 脚本 replace_line 的参数传字符串会被逐字符展开成 N 行（必须传列表）——这类事故
check_lua 的配平检查能立刻抓出来**。

**版本**：代码串 v0.1.0-m1.3；metadata 仍 0.1.0；部署 md5 `e5382e22…`（1,105 行 LF，src==dst）；
git `60f8ddc→dc48005`（amend loaded 串后 force-with-lease 补推）。


### 10.10 m1.4：预警线不对称修复 + 环爆改外扩（2026-10-31，**已实测通过**）

**① 预警线伤害不对称（绿无伤/普通有伤）根因实锤**：apo 的 aim 生成是条件脱钩——
`if d.engineTinted and CFG.aimChampionDetach then source = nil`。普通 68.1.0 不脱钩 → 激光挂 boss 名下 →
引擎把激光伤害的来源归属到 **boss**（不是激光）→ TAKE_DMG 钩子的 `isAimLaserSource` 看到的是 boss NPC →
`ld.isAim` 判定失败 → 拦截不命中。绿变体脱钩 → 来源=激光 → 拦截命中。**修法：无条件脱钩**
（`local source = nil`），普通变体脱钩无副作用（窗口内 boss 钉死、holdAimLaser 逐帧钉角度、位置恒定）。
TAKE_DMG 钩子本体不动（m1.2 起对"来源=激光"的拦截已实证有效）。

**② 环爆重设计（用户需求：先张嘴 1 秒 → 黑圈向外扩张）**：
- 状态拆两段：`burstCharge`（30 帧=1 秒：定身+张嘴 0~7 帧+红脉冲，复用 charge 视觉、phaseTotal 按状态取）
  → `burst`（放圈阶段：N 圈按 spacing 逐个出现）；
- 圈的驱动从向心收缩改为**向外扩张**：`Radius = Min + (Max-Min) × age/life`（20 → 260，90 帧，
  边缘外扩 ≈2.7px/帧 < 玩家 6px/帧，可跑赢或从圈缝穿过）；CFG 键改为
  `burstChargeFrames/burstRingMinRadius/burstRingMaxRadius`（原 StartRadius 删除）；
- loaded 串=v0.1.0-m1.4。**实测判据**：`loaded ... m1.4` → `gate pass` → `burst start`（张嘴 1 秒+脉冲）→
  `burst rings begin` → 3×`burst ring spawn`（逐个）→ 圈向外扩张、`burst ring damage on`（age=11）→
  `window end ... rings=3`；**两种变体贴预警线都不掉血**（`blocked aim-laser damage` 在两种变体的窗口都应出现）；
  若普通变体仍掉血 → 把当时 `blocked`/`window end` 行发我（说明归属还有第三种形态）。

**部署**：md5 `85b5a3d6…`（1,124 行 LF，src==dst）；git 提交已推。**Lua 需重启游戏生效。**

### 10.11 m1.5c：幻影矢追踪 + 小眼切飞行眼 76（2026-10-31，待实测）

**m1.5b 诊断零输出 = 实锤两个实体都活不过首次采样**（弹矢活不过 10 帧、小眼活不过 30 帧——HP 450/40 也死
= 引擎层移除/自毁，非血量问题）。**m1.5c 改动**：
- **小眼切原版飞行眼 76.0**（CFG harassmentEyeType=76/Variant=0）：vanilla AI 现成、保证存活、会朝玩家吐弹；
  Bloat 眼 68.11 的直出自毁问题留档（若将来要换回，需先解父链/自毁机制）；
- **幻影矢出生点外移 45px**（boss.Position + HEAD_OFFSET + dir×45，避开 boss 本体碰撞圈）；
- **census 普查**（MC_POST_UPDATE 每 15 帧）：统计存活环爆圈/骚扰眼数量，**只有存活才记录**——
  下轮日志的 census 行会直接给出它们的存活窗口（出现→消失的时间段）；
- 注意：`POST_PROJECTILE_UPDATE` 钩子已注册但**从未对弹矢触发**（life 行 = 0）——本构建可能
  不触发该回调（同 MC_POST_NPC_UPDATE 缺失先例），故追踪改走 census 轮询。

### 10.12 m1.6：幻影矢改 FireProjectiles + 小眼切 Bloodshot Eye（2026-10-31，待实测）

**m1.5c 复测（用户）**：幻影矢仍不可见、骚扰眼招成 Blastocyst Small（76.0.0——EntityType 76 =
Blastocyst 家族，此前误记为飞行眼）；census 实锤：环爆圈 8 发全部活不过 15 帧（弹矢秒死）、
Blastocyst 存活 225+ 帧（harasser 机制本身没问题，实体选错而已）。
**m1.6 改法（用户指定候选）**：①骚扰眼切 **Bloodshot Eye 60.1.0**（定点眼球，玩家进视线即吐弹；
候选还有 Kamikaze Leech 55.1.0）；②幻影矢改 **boss:FireProjectiles** 原版弹幕 API
（渲染/物理/碰撞排除保证正常——Isaac.Spawn 裸生成弹矢秒死疑与此相关）；弹矢 Variant=2
（suppress 豁免 + census 识别），伤害/标记生成后 FindInRadius 补设（ProjectileParams 无 Damage 字段）。
**部署**：md5 src==dst（1,332 行）；git 5ba4206。**Lua 需重启游戏生效。**

### 10.13 ⚠ 多写入者事故 + m1.7 重放（2026-10-31 深夜，已处置并重放完成）

> 本节正文曾在 §〇 快照重写（818d9a8）时丢失、只留引用；现按事故留档脚本
> `tools/fix_handoff_final.py` 里的原始文本恢复并补上重放结果。

**事故**：某会话实现 m1.7（双拦截 TAKE_DMG + 无敌小眼 + variant 0）期间，另一会话将 apo main.lua
回退至 m1.6 干净态——它看到的 m1.7 中间态确实坏了（TAKE_DMG 重写块 `return nil` 后残留旧回调体；
Lua 的 `return` 必须是块内最后一条语句，实测 luaparser 对照验证：无孤儿 OK / 有孤儿 FAIL），
其恢复行为合理。双方无恶意，但两个写入者没有协调机制。m1.7 改动丢失（未提交），脚本可重放。
**教训：多会话并存时同一文件只归一个会话写，归属必须先声明。**

**m1.7 设计（照原方案重放）**：①TAKE_DMG 双拦截——①玩家 + `isAimLaserSource` → return false
（预警线首帧伤害的真正修复点）；②boss + 来源链 2 跳内带 `apoHarassBorn` → return false（阵营隔离，
骚扰眼弹幕不伤 boss）。②小眼 spawn 后 `AddEntityFlags(FLAG_INVULNERABLE)` + 出生点外移 ±120px
（boss 硫磺火与玩家 tear 都伤不到；限时回收 450 帧照旧，Remove 对无敌实体有效）。
③幻影矢 variant 2→0（2 疑有内建行为致秒死）+ Scale 1.2→1.5 + 出生点外移 45px（保留）。
④小眼生成仅限空闲（窗口内生成会被 NPC_INIT 压制秒杀——SpawnerEntity=boss+窗口=误判原版攻击）。

**重放记录（c01691d）**：基线 md5 `c62f3e17`（与事故前记录一致）→ `patch_m17b.py` 跑通——
⚠ 该脚本是回滚会话补写的、从未试跑：自校验阈值 90B 连脚本自身 docstring（118B）与存量
main.lua（255 行超 90B、最长 226B）都拦死，已修为 240B（新引入行不得超过存量最长）→
孤儿清除：重写块 `return nil` 后残留旧体 `return false` 1 行已删（"残留 7 行"是事故当时口径，
重放版补丁的替换区间已吸收其中 6 行）→ CHECK-LUA=OK（apo 235/235 + 7 回调；sweep 126/126、
ring 27/27 未动）+ luaparser SYNTAX OK（`artifacts/ast_apo_m17b.*`）→ 部署 md5 `3dadcd34`
（1,358 行 LF）src==dst、目录无 disable.it。

**待实测**：见 §0.3 第 2 条。

### 10.14 m1.8：窗口死亡释放（修尸体卡蓄力动画）+ 幻影矢直瞄（2026-10-31 深夜，待实测）

**用户报 bug**：boss 蓄力期间被杀死后一直显示蓄力动画。
**根因**：`sweepEnforce`（POST_UPDATE 每帧）无条件 `spr:Play(sweepAnim, true)` + 钉位置——boss 死亡时
Death 动画每帧被覆盖；且状态机没有死亡出口，`sweepState` 永远不清。扫掠激光（②）与环爆圈（②′）
早有 `owner:IsDead()` 兜底清理，唯独 boss 本体漏了。开火期/站桩期死亡同理。
**修法**：新增 `clearWindowState(npc, why)` 总清（状态数据 + 预警线引用 + 冻结点 + 恢复颜色；
预警线**不** Remove，按 Timeout 自然过期——释放后引擎恢复其默认伤害，由 m1.7 的 TAKE_DMG
拦截在结算点兜底）；`sweepEnforce` 顶部与 NPC_UPDATE boss 分支顶部 `IsDead()` 即释放
（后者同时防"尸体继续推进开火/放弹"和"空闲计时给尸体再开窗"）；POST_RENDER overlay
两个分支加 `not boss:IsDead()`（尸体不再被 tier 色/蓄力红重画身体层）。
**幻影矢**：`volleyLeadFrames 10→0` 直瞄当前位置（用户问"能不能再改改攻击方式"但未选方向，
按最佳判断取最小改法；扇形加密/左右封位/迟滞追踪三方向待拍板，见 §0.3 第 3 条）。
**判据**：窗口内杀死 boss → 日志 `window released f=.. why=boss dead` 且尸体正常播 Death 动画；
`volley start ... lead=0`；其余照 §0.3 第 2 条。
**部署**：md5 `882afe0e`（1,390 行 LF）src==dst；git d6041d3。**Lua 需重启游戏生效。**

### 10.15 m1.9：环爆黑圈改硫磺火红 + 幻影矢弹幕化 + 压制豁免改认标记（2026-10-31 深夜，待实测）

**用户反馈两条**：①正常充血怪蓄力放的环是"黑环"，绿变体是自己的"绿硫磺火环"，要普通变体也发
正常硫磺火环；②幻影矢威胁度不够、观感不好。

**① 黑环根因**：不是染色——`spawnBurstRing` 没设任何颜色，THICK_RED + RING subtype 原生渲染
就是 Maw 黑圈那套贴图（眼睛 mod 发的原版黑圈是同一个东西）；绿变体是引擎 colorize 染绿才成了
"绿硫磺火环"。**修法**：`CFG.burstRingTint = {1, 0.20, 0.20, 1, 0.45, 0.05, 0.05}`（乘红 + 红光
叠加——黑贴图靠加法偏移提亮成火红），在 POST_LASER_UPDATE ②′ 驱动分支**逐帧直写**
`GetSprite().Color`（普通 68.1.0 直写有效是已证结论）。绿变体引擎染色优先级更高、写不进去
= **保持绿圈**（绿 boss 绿圈，用户接受，保留）。

**② 幻影矢**（保留直瞄 lead=0，威胁走密度/速度/体积）：
- 每轮 2→**4** 发扇形（`volleySpreadDeg` 8→18，弹分布 ±27°）；三轮 **0/+18/-18°** 交错成弹幕带
  （窗口 30→**46** 帧容纳第三轮）；弹速 9→**11**；`Scale` 1.5→**2.2**；颜色加红光叠加
  `Color(1,0.10,0.10,1,0.50,0.05,0.05)`（大号红火弹）。
- **连带修正（m1.7 引入的隐患）**：压制豁免原按 `Variant == volleyBoltVariant` 放行，variant 回 0 后
  与原版弹同形 → 窗口内所有原版弹都会漏过压制。改认 **isVolley 标记** + 新增 `markVolleyBolt()`：
  PROJECTILE_INIT 时按"volley 窗口内 + 头部弹幕原点 40px 内"即时打标并补伤害（INIT 若不触发，
  fireVolley 的 FindInRadius 补标兜底；两条路都闭环，伤害设置互斥靠 isVolley 先判）。
- 顺手修 `burstRingLifeFrames` 过时注释（"收缩"→"外扩"）；CFG 64 键（+burstRingTint）。

**判据**：68.1.0 环爆 = 红圈、68.1.1 = 绿圈；`volley fired ... bolts=4` ×3/窗口；
零 `unsuppressed laser`（若有原版弹泄漏此行会响）。其余照 §0.3 第 2 条。
**部署**：md5 `2a8081c6`（1,423 行 LF）src==dst；git 9d1a7d8。**Lua 需重启游戏生效。**

### 10.16 m1.10：m1.9 日志分析 + 修小眼无敌报错 + 血红圈 + 弹幕随 boss 色（2026-11-01，待实测）

**日志快照**：`artifacts/logs/log_20261101-085436.txt`（310 行 bloat sidecar）。
**m1.9 判据全绿**：volley 2 窗口 × 3 轮 × bolts=4（spread +0/+18/-18）、环爆 damage on（age=11）、
`window released f=2397 why=boss dead state=fire`（死亡释放生效）。
**两个问题**：

1. **3 条 `main.lua:705 bad argument #1 to 'AddEntityFlags' (number expected, got nil)`**：
   本构建 **EntityFlag.FLAG_INVULNERABLE 缺失**（又一个缺失枚举坑，同 LaserSubType.RING 先例）。
   连锁后果比报错本身重——报错抛在 `ed.apoHarassBorn` **之前** → 小眼没标记：不回收（孤儿眼永存）、
   不跟踪（无 alive 日志）、弹幕不受 TAKE_DMG ② 阵营隔离；且报错中断 spawn 循环，
   **每波只出 1 只**（census 全程最多 1 只、无 "harass eye spawn" 行，均与此吻合）。
   **修法**：官方文档值 `1<<34`（17179869184）兜底 + pcall 护栏 + **标记/HP/日志前置** +
   spawn 行回读 `invuln=yes/FAIL...` + 加载时 dump EntityFlag 里含 INVUL 的键（下轮日志核实）。
2. **1 条 `WARN: unsuppressed laser ... parent=60.0.0`**：骚扰眼（60.0.0）自己的激光在窗口内开火，
   属友军火力，是"漏压制"诊断的误报 → 诊断加 `laserOwnedByHarass()` 豁免（Parent/Spawner=骚扰眼类型）。
   ① 压制本体不受影响（bossInWindow 只认 boss 家族归属，骚扰眼激光本来就不会被杀）。

**外观两处（用户指定）**：①环爆圈 `burstRingTint` 火红→**血红**（红光叠加 0.45→0.25、乘色 (1,0.20,0.20)
→(1,0.10,0.10)）；②弹幕**跟随 boss 颜色**——新增 `bossEngineTinted()`（champion/boss color/非 0 SubType，
与 startCharge 内联判定同语义；startCharge 不动因其 champIdx/bossIdx 进日志），fireVolley 据此选
`volleyBoltColor`（普通=硫磺火红）/`volleyBoltColorTinted`（绿变体=绿硫磺火弹），`volley start` 行加 `tinted=`。

**判据**：`harass eye spawn ... invuln=yes` ×2/波、census 可见 2 只、小眼 450 帧回收、
零 AddEntityFlags 报错、零 unsuppressed；其余照 §0.3 第 2 条。
**部署**：md5 `7a8fcce5`（1,461 行 LF）src==dst；git 1415da1。**Lua 需重启游戏生效。**

### 10.17 m1.11：绿变体圈色回退引擎绿圈（2026-11-01，待实测）

**用户实测纠正**：正常 68.1.0 的圈保持血红，但绿变体的圈要回退到之前的绿圈。
**根因（推翻 m1.9 的一条错误假设）**：m1.9 注释里写"绿变体引擎染色优先级更高、写不进去"——实测
**写得进去**：对激光的 boss 色染色传播是**逐帧**的，POST_LASER_UPDATE 的直写在传播之后所以能赢，
m1.9/m1.10 的无条件直写把绿圈也写红了。附带推论：§10.9 当时看到的"绿圈"是没直写时的传播结果，
两个结论并不矛盾。
**修法**：②′ 分支的圈色直写包进 `if not bossEngineTinted(owner) then ... end`——普通 68.1.0 写
`burstRingTint`（血红不变）；绿变体跳过写入，引擎传播自然恢复绿圈（= m1.8 及以前行为）。
**判据**：68.1.0 环爆 = 血红圈、68.1.1 = 绿圈；其余照 §0.3 第 2 条。
**部署**：md5 `c2db75a3`（1,464 行 LF）src==dst；git 4dd8155。**Lua 需重启游戏生效。**

### 10.18 m1.12：圈色定稿硫磺火红（2026-11-01，待实测）

**用户指定**：普通 68.1.0 的圈从血红（m1.10 调暗版）改回**硫磺火红**。
**改动**：纯 CFG——`burstRingTint` `{1,0.10,0.10,1,0.25,0,0}` → `{1,0.20,0.20,1,0.45,0.05,0.05}`
（= m1.9 观感；分叉逻辑不动：只写普通变体，绿变体仍走引擎绿圈，见 §10.17）。
**部署**：md5 `d6597d88`（1,464 行 LF）src==dst；git bec5b46。**Lua 需重启游戏生效。**

### 10.19 m1.13：新攻击——落地震波 + 旋转十字激光（2026-11-01，待实测）

用户从 §10.15 的攻击菜单里点了 A-2（落地震波）与 B-5（旋转十字）两项开工。

**① 落地震波**：JumpDown（state 7，§一·补一 枚举）结束 = 落地 → 复用环爆驱动（`spawnBurstRing`）
放冲击环。触发在 MC_NPC_UPDATE boss 分支（死亡检查之后——尸体不触发）：`d.apoPrevState` 逐帧
跟踪，`prev==7 且 cur∉{7,6}` 即落地；窗口内不触发（`d.sweepState == nil` 才判——窗口期 boss
被钉死不会真跳）。`jumpShockRings > 1` 时按 `burstRingSpacing` 错开（内联错开时间线）。
圈几何/伤害/宽限/配色完全复用环爆 CFG（= 跳跃自带的突进 telegraph + 白嫖原版 AI）。

**② 旋转十字**：新窗口类型——`crossCharge`（张嘴 30 帧预警，sweepEnforce 蓄力脉冲分支已并入）
→ `cross`（`fireCross`：`crossBeamCount` 束 THICK_RED 经 `ShootAngle` 等距 90° 发出，
随机起始角 base∈[0,89] + 随机转向 dir=±1；②″ 驱动器恒角速 `crossRotSpeed=0.8°/帧` 旋转，
`clampAngle` 归一；束寿命 = `Timeout=crossWindowFrames` 自然消失）。伤害/宽限/束长复用
sweep 系 CFG（`sweepDamage`/`sweepGraceFrames`/`sweepBeamMaxDistance`）。绿 boss 的束被引擎
染绿 = 绿 boss 绿十字，不干预（同扫掠束政策）。

**轮换分发**扩成 sweep→burst→volley→cross 循环（各 CFG 开关 false 可跳过；
tier-up 强制下一发 burst 的逻辑不变）。`isCross` 已接入全部豁免点：
purgeBossLasers / ⓪ foreignLog / ① 压制 / startCharge 与 startBurst 的清理块。

**顺手发现（留档不修）**：volley 分支在共享 sweepT 递减（L1020）之外**又递减一次**（分支内），
弹幕实际节奏比 CFG 快一倍（m1.9 日志：fires 间隔 6 真实帧 vs spacing=12）。用户已认可观感，暂不修。
另：工作树 main.lua 现为 CRLF/混合行尾（autocrlf 所致，与旧"LF"注不符），运行无碍、md5 一致即正确。

**判据**：见 §0.3 第 2 条。**部署**：md5 `4d1db4d1`（1,604 行）src==dst；git e6a4b58。**Lua 需重启游戏生效。**

### 10.20 m1.14：震波改落地帧触发（修延迟）+ 十字期红脉冲（2026-11-01，待实测）

**用户实测两条反馈**：①震波应在落地瞬间，实测晚了一小会；②十字发射时 boss 要变红。

**① 震波延迟根因（anm2 解码）**：m1.13 按"state 7 退出"判定，但 JumpDown 动画 67 帧里
触地只是中间点——**落地帧（0-based 28）= body 层 Y 回正 + XScale160/YScale40 压扁关键帧**
（anm2 第 29 帧，1-based），之后还有 ~38 帧的摇晃收尾（Y ±2 振荡、Delay 12/11 的长帧）
AI 才退出 state 7。JumpDown 里唯一的 Trigger 是 frame 28 的 Shoot（半空吐弹），没有落地事件。
**修法**：触发条件改为 `State==7 且 GetFrame() >= CFG.jumpLandFrame(28)`（CFG 可调，±1 校准）；
per-jump 锁存 `d.jumpShockFired`（落地帧之后每帧条件都为真，靠它只发一次，anim 离开 JumpDown
重新武装）；state 7 结束作**兜底补发**（整跳没等到落地帧时，比漏发好）。

**② 十字红脉冲**：`cross` 旋转期在 sweepEnforce else 分支直写蓄力同款红脉冲（普通 68.1.0）；
`applyTierTint` 与 renderChargeOverlay 的 tier 分支给 crossCharge/cross **让位**（tier 色不盖脉冲）；
renderChargeOverlay 的脉冲分支把 crossCharge/cross 纳入（绿变体 overlay 脉冲——顺带补上了
绿变体 crossCharge 预警期的脉冲缺口）。窗口结束 resetBossColor 复位照旧（死亡释放同）。

**部署**：md5 `c2ea7cec`（1,634 行）src==dst；git c66aed0。**Lua 需重启游戏生效。**

### 10.21 m1.15：震波触发改边沿判定（修"刚起跳就放环"）（2026-11-01，待实测）

**用户实测**：m1.14 的震波变成"boss 刚起跳就放环"。
**根因**：m1.14 的 `GetFrame() >= jumpLandFrame` 是**电平**判定——JumpDown 是非循环动画，
收尾后帧停在 67，动画名要等 AI 下次播放才切走；起跳那一帧若动画名仍残留 "JumpDown"
（67 ≥ 28）条件恒真 → 立即误触发。
**修法**：改**边沿**判定——逐帧记录 JumpDown 的前一帧，仅当 `prev < jumpLandFrame 且 cur >= jumpLandFrame`
（帧跨过落地帧那一拍）触发；动画名切走即重置跟踪（跟踪期内 prev 持续更新，动画重放/帧回绕都自然适配）。
删掉 m1.14 的 `jumpShockFired` 锁存与 `apoPrevState` 兜底（边沿本身即单发）。
**教训（通用）**：对"动画/状态到达某点"的触发一律用边沿检测，电平判定遇上"动画名残留/帧停驻"必炸。

**部署**：md5 `35c3443d`（1,634 行）src==dst；git c071e99。**Lua 需重启游戏生效。**

### 10.22 m1.16：震波血量门槛 + 真空吸附→环爆（2026-11-01，待实测）

**用户指定两条**：①震波只在血量 66% 以下触发；②做真空吸附，吸过来配合环爆。

**① 震波门槛**：`CFG.jumpShockMinTier = 1`，触发条件加 `(d.hpTier or 0) >= jumpShockMinTier`
（tier 系统复用：0=满血档、1=≤66%、2=≤33%；设 0 恢复全程、设 2 仅白热档）。

**② 真空吸附**：新窗口类型 `vacuum`——
- `startVacuum`：钉位 + 清残留（同 startBurst/startCross 模式），`sweepT = vacuumFrames(60)`；
- **拉力**：sweepEnforce（POST_UPDATE）在 vacuum 状态每帧给作用半径内所有玩家叠加
  `Velocity += (boss-玩家).Normalized() * vacuumPull(0.9)`——摩擦自然限速，玩家 6px/帧背向跑
  可挣脱、站定被吸拢；嘴渐开（charge 分支 phaseTotal=vacuumFrames）+ 红脉冲即预警；
- **交接环爆**：vacuum 走完 → `sweepState="burstCharge"`（复用整条环爆管线：张嘴 1 秒 → 外扩圈），
  "吸过来再炸"；环爆结束的 resetBossColor/清理路径照旧；
- **轮换**扩成五攻击循环 sweep→burst→volley→cross→vacuum→sweep（CFG 开关可各自跳过）；
- overlay 脉冲分支补齐 burstCharge/vacuum（**顺带闭合绿变体 burstCharge 预警期无脉冲的旧缺口**），
  applyTierTint 与 overlay tier 分支让位同步扩展。

**部署**：md5 `37babb1a`（1,698 行）src==dst；git 16253f4。**Lua 需重启游戏生效。**

### 10.23 m1.17：幻影矢收尾全向环形弹（2026-11-01，待实测）

**用户指定**：做全向环形弹（§10.15 菜单 B-4，Hush 圆阵）。
**实现**：不做新轮换槽，做成**幻影矢窗口的第 4 轮收尾**——三轮扇面（0/+18/-18°，各 4 发）后，
`volleyRingCount=18` 发全向环：`fireVolley(boss, 0, ringCount)` 新模式——
**绝对角度**均分 360°（不随弹道轴旋转）+ `math.random(0,359)` 随机相位防背板；
窗口 46→60 帧容纳。弹色/伤害/`markVolleyBolt` 即时打标/压制豁免全复用幻影矢管线
（环弹同样出生在头部原点 EPS 内，INIT 打标天然覆盖）。`volleyRingCount=0` 可关。
**部署**：md5 `01605ee7`（1,715 行）src==dst；git f8dcce3。**Lua 需重启游戏生效。**

### 10.24 m1.18：十字预警线（0.8 秒）+ 收尾环弹速减半（2026-11-01，待实测）

**用户指定两条**：①四向硫磺火喷射前加 0.8 秒预警线；②收尾全向环弹速慢一半（不好躲）。

**① 十字预警线**：`crossChargeFrames 30→24`（0.8 秒）；`startCross` 先掷 `d.crossBase`
（0~89 随机），按 `base + k*90°` 放 4 条 THIN_RED 预警线——**完整镜像扫掠预警线写法**：
无条件脱钩（Source=nil + pcall 回退挂 boss，伤害归属到激光本体 TAKE_DMG 才拦得住）、
逐帧 `holdAimLaser` 钉伤害/限长/角度（crossCharge 分支新增保持循环，POST_LASER_UPDATE
③ 分支按 isAim 兜底）、`Timeout = crossChargeFrames + 10`。`fireCross` 开喷即拆预警线、
束沿用同一 `crossBase`（预警线指哪束就从哪喷）+ 随机转向。`clearWindowState` 补清
crossBase/crossAimLasers（死亡释放时预警线按 Timeout ≤0.9s 自然过期，伤害被拦）。

**② 环弹减速**：新增 `CFG.volleyRingSpeed = 5.5`（fan 弹 11 的一半；5.5 < 玩家 6px/帧，
径向跑得赢）；fireVolley ring 模式改用该键，fan 弹仍用 volleySpeed。

**部署**：md5 `638186bf`（1,771 行）src==dst；git 7050ffc。**Lua 需重启游戏生效。**

### 10.25 m1.19：收尾环改榴弹 + 引信射程翻倍（2026-11-01，待实测；过即开工 M1.5）

**用户两条**：①收尾环射程增加一倍；②环弹从泪弹改"榴弹"（会爆炸的那个）。
**实现**（两条合并为榴弹引信方案）：
- `params.Variant = CFG.volleyRingVariant(1)`——**榴弹实体**（泪弹=0）；
- **触碰伤害归零**（伤害只走爆炸），双路打引信标记（fireVolley 的 FindInRadius 补标 +
  markVolleyBolt 的 INIT 补标，都记 `isRingGrenade/fuseAge/ringFuse/ringBoomDmg/ringOwner`）；
- **引爆**：POST_UPDATE 轮询（PROJECTILE_UPDATE 不触发先例）到 `volleyRingFuseFrames(60)` 帧 →
  `Isaac.Explode(pos, ringOwner, volleyRingBoomDamage(2))` 原地爆炸 + Remove；引擎若自带引爆
  行为（variant 1 内建风险，同 m1.7 variant 2 秒死先例），弹体先没则本轮跳过——恒单次爆炸；
- **射程** = `volleyRingSpeed(5.5) × 引信(60)` ≈ 330px（慢速不变依旧跑得赢，引信加帧=更远）。
**部署**：md5 `d8599343`（1,818 行）src==dst；git 37479d5。**Lua 需重启游戏生效。**

### 10.26 m1.20：收尾环改吐根酊式爆炸泪弹（纠正 m1.19）（2026-11-01，待实测；过即开工 M1.5）

**用户纠错**：m1.19 的"榴弹"做错了——不是炸弹实体（variant 1），应该是
**TEARFLAG(12) TEAR_EXPLOSIVE 爆炸泪弹**（吐根酊机制，引擎自带落地引爆），
颜色 `Color(0.5,0.9,0.4,1)`（吐根酊绿）；并提示**绿 boss 原版自己就有同款吐根酊攻击**可参考
（用户附了泪弹参数参考表 `泪弹参数.txt`——EntityTear 字段清单）。
**实现**：环弹回归 variant 0 泪弹 + `params.TearFlags = TEARFLAG_EXPLOSIVE`
（枚举缺失兜底 1<<12，同 RING_SUBTYPE 防呆）+ 指定吐根酊绿 +
抛物线（`FallingSpeedModifier=-12` 上抛 / `FallingAccelModifier=0.4` 下落 → 飞行 60 帧 ≈ 330px，
射程/弧度 = CFG 两键可调）。**爆炸完全由引擎接管**：m1.19 的自制引信（POST_UPDATE 轮询、
Isaac.Explode、isRingGrenade/ringFuse/ringOwner 标记、volleyRingVariant/FuseFrames/BoomDamage 键）
全部撤销；触碰伤害恢复 volleyDamage。
**部署**：md5 `0571e9bd`（1,789 行）src==dst；git 417fc1d。**Lua 需重启游戏生效。**

### 10.27 m1.21/m1.21b：修收尾环静默失败（TearFlags 缺成员）+ 弧线压低（2026-11-01，待实测）

**用户报"收尾环 18 发没有正常触发"**。日志分析（`log_20261101-201400.*`）：
三轮扇面正常（20329/20335/20341）、第四轮无日志无报错（**sidecar 里**）、窗口 20354 正常结束。
**关键教训：`Error in` 计数当时查的是 .bloat.txt sidecar——它只收 [bloat*] 前缀行，
回调报错不带前缀会漏！** 完整日志里抓到：
`Error in "PostNPCUpdate" call: main.lua:932: no member named 'TearFlags'`——
**本构建 ProjectileParams 没有 TearFlags 成员**（缺失 API 家族，同缺失枚举）。
时序：第四轮 `volleyFires=4` 先置位 → fireVolley 在该行炸掉 → 无日志无重试 → 环静默失败。

**修法**：不在 params 上设标签；生成后的标记段（FindInRadius）逐弹
`pr.TearFlags = (pr.TearFlags or 0) | TEARFLAG_EXPLOSIVE`（**EntityTear 有该成员**——
用户提供的 `泪弹参数.txt` 字段表佐证；pcall 护栏 + 失败 WARN；仅 ringCount 时打）。

**用户追加指出**：吐根上抛太高会飞出视野顶（-12 弧线看不见）。**m1.21b**：抛物线压低
`LobUp -12→-6 / LobAccel 0.4→0.3`（飞行 ≈40 帧 ≈ 220px，峰高 ≈60px 全程可见）；
两个键就是射程/弧度的校准旋钮。

**顺带发现（未修，留档）**：census/弹幕追踪计数翻倍（一轮 volley 16 发 vs 应有 12）——
**绿 boss 的原版吐根泪在窗口内被 markVolleyBolt 打上 isVolley**（variant 0 同形 + 出生点在
EPS 容差内）→ 逃过窗口压制、被当作我方弹计数/追踪。m1.9 INIT 打标设计的固有歧义，
要修的话：INIT 打标加"当帧由 fireVolley 发出"的判据（如 fireVolley 记帧戳）。

**部署**：md5 `4a329e08` src==dst；git 42c34e0。**Lua 需重启游戏生效。**
**经验**：①排错先看完整日志再看 sidecar；②ProjectileParams 缺 TearFlags → 用 EntityTear.TearFlags 补。

### 10.28 m1.22：环弹落地自爆自管（2026-11-01，待实测；过即开工 M1.5）

**用户实测**：m1.21b 的 18 发绿泪弹抛物线正常飞出（全程可见），但**落地没有爆炸**。
**判定**：TearFlags 已成功打上（无 WARN）、环正常发射——**引擎对敌对泪弹不触发
TEAR_EXPLOSIVE 落地爆炸**（原版绿 boss 同款攻击的爆炸走 C++ 内部参数，Lua 侧打的标签
引擎不认；泪弹到 Height≤0 被引擎静默移除）。
**修法**：自管落地引爆——POST_PROJECTILE_UPDATE（m1.20 轮日志证明其对 FireProjectiles 弹
**有**触发，推翻 §10.11 的"从不触发"记录——那是 Isaac.Spawn 裸弹时代）轮询标记环弹
（`isRingBoom`，markVolleyBolt/fireVolley 双路打标带 ringOwner/ringBoomDmg）：
`FallingSpeed > 0 且 Height <= 6`（触地前一拍）→ `Isaac.Explode(pos, owner, 2)` + Remove
——抢先于引擎静默消亡，恒单次爆炸。Isaac.Explode/Height/FallingSpeed 全 pcall 护栏。
重新加回 `CFG.volleyRingBoomDamage = 2`。**顺带补上 m1.21 漏升的版本串 → m1.22。**

**部署**：md5 `92277701`（1,823 行）src==dst；git fab2a76。**Lua 需重启游戏生效。**

### 10.29 m1.23：修环弹落地自爆第二次静默失败（2026-11-01，待实测；过即开工 M1.5）

**用户实测**：m1.22 依然不炸。
**根因（这次是纯代码 bug）**：环弹在 PROJECTILE_INIT 就被 `markVolleyBolt` 打上 `isVolley`
（INIT 活着、出生点在 EPS 内），而 fireVolley 标记段的条件 `not isVolley` 把**已标记弹整体
跳过** → `isRingBoom/ringOwner/ringBoomDmg/TearFlags` 从未打上（m1.21 的 TearFlags 设置同理
从未执行过——所以从来没有 WARN）→ POST_PROJECTILE_UPDATE 轮询对 `isRingBoom` 判空直接跳过。
**修法**：①`markVolleyBolt` 加环弹识别——`b:GetData().volleyFires >= 4`（= 收尾环阶段发的）
即打全套 boom 数据 + TearFlags；②fireVolley 标记段改为**已标记也补 boom 数据**（幂等）；
③新增环弹遥测（age%10 打 `ring tear f=.. h=.. fs=..`）——Height/FallingSpeed 的实际取值与
语义（加法/乘法）没实证过，再不炸靠这个校准 `h<=6` 阈值。
**部署**：md5 `442905a7`（1,839 行）src==dst；git f5484d9。**Lua 需重启游戏生效。**

### 10.30 m1.24：M1.5 双形态序章骨架（2026-11-01，待实测）

用户指示：收尾环挂起（遥测在位），开工 M1.5。
**实现（PLAN §三·补 的骨架落地，三个坑全部处理）**：
- **Peep 加强版**：`spawn 5.0` → NPC_INIT 血量接管 3500（`peepFormHp`）+ `apoPeepForm` 锚；
  AI 完全原版（坑 ③：阶段 1 机动不钉死）；
- **坑 ①（Peep 别真死）**：TAKE_DMG 新增 ③ 分支——Peep 致死一击 `HitPoints-amount<=0` 时
  return false 拦截 + 打 `apoFormDown`（真死会触发 boss 房结算/开门，门锁就废了）；
- **坑 ②（血条换体重置）**：换体是"移除旧实体 + spawn 新实体"，血条天然重置；
- **换体序列**（POST_UPDATE）：Peep 移除 → 生成**无敌 68.11 眼睛**（弹出视觉）+
  `ShakeScreen(12,10)`（Mama Mega 同款）→ `formEyeFrames(45)` 后眼睛退场 →
  `spawnBloatForm()`：spawn 68.1 + 显式接管 `bossMaxHp(7.5k)` + `apoBloatForm` 标记
  ——M1 全套攻击/压制/轮换对它自动生效（boss 分支按 Type+Variant 认领）；
- **软锁防护**：眼睛生成失败 → 立即直换 Bloat（否则 boss 没了门不开）；
- **已知副作用（留档）**：过渡眼睛是 68.11 → 红线眼睛 mod 会对贴近的玩家发环（1.5 秒内，
  可接受演出）；Peep 死亡拦截后若换体流程异常，Peep 残血留在场上（可继续打，会再触发拦截）。
**部署**：md5 `61757ca5`（1,907 行）src==dst；git 1fb152d。**Lua 需重启游戏生效。**

### 10.31 m1.25：M1.5 形态 ID 修正——Peep = 68.0（2026-11-01，待实测）

**用户实测**：`spawn 5.0` 出红心——**实体 5 是 PICKUP 家族**（005.011/012/013=红心/半红心/魂心），
m1.24 把 Peep 记成了实体 5，全错。
**entities2.xml 实锤**：`068.000_Peep.anm2 id=68 boss=1 bossID=14` / `068.001_The Bloat.anm2`——
**Peep(68.0) 与 Bloat(68.1) 是同一家族的 variant 0/1**（本家设定就是 Peep 二阶段变 Bloat），
换体 = **同类型换 variant**，比原设计更干净。
**修正**：`PEEP_TYPE(5)` → `PEEP_VARIANT = 0`；NPC_INIT 血量接管、TAKE_DMG 致死拦截
（加 `(entity.Variant or 0) == PEEP_VARIANT`）、POST_UPDATE 换体扫描全部改 68.0；
测试指令 `spawn 5.0` → **`spawn 68.0`**。换体序列/软锁防护逻辑不变（见 §10.30）。
**部署**：md5 `752fee10`（1,909 行）src==dst；git 7f38a37。**Lua 需重启游戏生效。**

### 10.32 m1.26：换体防软锁 + Peep 召唤眼吐泪射手（2026-11-01，待实测）

**用户实测两条**：①m1.25 Peep 打空血后换体序列启动（`peep form down` → `form transition start
eye spawned`，日志齐）但 **Bloat 永不登场**；②原版 Peep 降血阈值会召唤眼睛（68.10.x，正常/黄/青），
要求让它们发射泪弹。

**① 软锁根因**：换体第二段绑在眼睛存亡上（眼睛 GetData 的 `apoFormEye` 帧戳 + 到期扫描）——
过渡眼睛是 68.11（基础 450 血），**FLAG_INVULN 数值（兜底 1<<34）在本构建从未验证**，
玩家把它打死 → 扫描永远找不到 → Bloat 永不登场。
**修法**：换体计时改为**模块级 `formSwap = {deadline, pos}`**（与眼睛存亡解耦）——到期必换体：
眼睛活着用其当前位置，死了用拦截时记录的位置；眼睛加 **5 万血兜底**（FLAG + 血量双保险）。

**② 召唤眼射手（用户需求）**：NPC_INIT 加 68.10 分支——Spawner 是 Peep 形态（apoPeepForm）
→ 打 `apoEyeShooter`；NPC_UPDATE 每眼独立计时（`eyeShooterInterval=90`）朝最近玩家直射
吐根酊绿泪弹（速度 7 / 伤害 2 / 穿墙 / Scale 1.5）。弹的 Spawner=眼 → 不受 boss 窗口压制；
换体后眼睛存活继续射击（Spawner 失效不影响自身计时）。`eyeShooterEnabled` 可关。

**部署**：md5 `e132f991`（1,958 行）src==dst；git b5ab9b4。**Lua 需重启游戏生效。**

### 10.33 m1.27：M1.5 双形态全链路实测通过 + bd 修复（2026-11-01 深夜收尾，明天复核收尾环）

**m1.26 实测（用户确认"好像是正常的"，日志 `log_20261101-234246.*` 548 行 bloat 行）——
双形态全链路验证全绿**：
- `peep form spawn f=21 hp=3500` → 原版机动 AI；
- 阈值召唤眼：`eye shooter armed f=650 / f=1461`（两次降血阈值各一只 68.10.0），
  `eye shooter fire` 严格每 90 帧（双眼光错 1 帧，独立计时正确）；
- `peep form down f=1998 hp=8 amount=29.5`（致死拦截 ✓）→ `form transition start` +
  无敌眼睛 → **45 帧整**（= formEyeFrames）→ `bloat form enters f=2043 hp=7500`；
- Bloat 阶段：gate pass / window end / tier up 1&2 / jump shock ×4（落地帧触发 ✓）
  全部照常；用户打至 2458/7500。

**实测暴露的 bug（m1.27 修复，1f4b505）**：
1. **完整日志 120 条 `main.lua:1243: attempt to index a nil value (global 'bd')`**——
   m1.23 的环弹识别分支用了 `bd` 却**没声明** `local bd = b and b:GetData()`（引用全局 nil）→
   volley 窗口内每发弹幕 INIT 都炸 → INIT 环弹标记形同虚设，只有 fireVolley 兜底段工作
   → **收尾环只标到 8/18、只炸 7 发**（`ring boom ok=true` ×7，f=4010）。
   修：`local bd = b and b:GetData()` + `if b and bd and bd.sweepState...`。
   **教训：新变量引用前先声明——§10.4 "local function 先于调用"坑的变量版**。
2. **TearFlags 双路线实证无效，正式退役**：ProjectileParams 无该成员（m1.21）；
   EntityTear 打上后引擎对敌对泪弹**也不执行**落地爆炸（m1.22 实测 + 本轮 `TearFlags set
   failed` WARN ×8——pcall 失败疑为 EntityTear 缺成员或浮点位运算）。爆炸全走自管引爆
   （POST_PROJECTILE_UPDATE 轮询 Height/FallingSpeed，`ring boom ok=true` 实证）。
   两处 pcall 移除，`TEARFLAG_EXPLOSIVE` 常量留档注释。

**部署**：md5 `02c93863`（1,953 行）src==dst；git 1f4b505。**Lua 需重启游戏生效。**

### 10.34 m1.28：Peep 阶段双技能（2026-11-01 深夜，待实测）

**用户需求**："能不能给 Peep 多点技能？"——Peep（68.0 序章形态）原先只有原版 AI + 召唤眼射手。
**新增两个技能（AI 仍完全原版=机动，全部 CFG 键可调）**：
1. **跳跃落地冲击环**：JumpDown 帧跨过落地帧（边沿判定，同 Bloat 跳跃震波；**Peep anm2 与
   Bloat 同构**——JumpDown 同为 67 帧、落地帧同 28，实测前已核）→ 复用环爆驱动放 1 圈红环，
   半径 180（Bloat 260 小一圈，`spawnBurstRing` 加可选 `maxRadius` 参数 + ②′ 驱动按
   `ld.ringMaxRadius` 覆盖）。
2. **定时吐根酊抛射**：每 5 秒朝最近玩家抛 **3 发绿色抛物线泪弹**（±10° 小扇形、速度 6、
   上抛 -8/加速 0.3 → 飞行约 53 帧 ≈ 320px）落地自爆——**复用环弹自管引爆管线**
   （isRingBoom + POST_PROJECTILE_UPDATE 轮询，m1.26 实测 ok=true）。
   原版 Peep 自己的泪弹若被标记段误标也会带爆炸（无额外风险，留档）。
**初版踩坑自查**：firePeepLob 定义放在了调用点之后（§10.4 local function 顺序坑的函数版），
自查行号发现后已移至 spawnBurstRing 之后（定义 732 < 调用 1390）。
**部署**：md5 `1e38d0a0`（2,043 行）src==dst；git c249b37。**Lua 需重启游戏生效。**

### 10.35 m1.29：天降血雨（替换定时吐根酊抛射）（2026-11-02，待实测）

**用户需求**：定时吐根酊抛射换成天降血雨先看效果；新技能要结合道具/敌怪/Boss 技能
（观感好 + 威胁度）——候选菜单见本节末，等用户挑选。
**实现**：`fireBloodRain`——5 发爆炸泪弹从天而降砸向玩家（±60px 随机散布）：
- FireProjectiles 出膛（水平速度 = (落点−出生点)/飞行帧数，按每滴高度先验计算），
- 出膛后立即 `Height = 260+90k / FallingSpeed = 0 / FallingAcceleration = 0.4` 挂空下落
  （成员名双写 fallback：FallingAcceleration → FallingAccel；失败 WARN + 计数），
- 落地走**自管引爆管线**（isRingBoom + POST_PROJECTIVE_UPDATE 轮询，m1.26 实证 ok=true）；
- 下落段触碰伤害 0（伤害走爆炸）；`peepLobEnabled=false`（旧抛射保留可切回）。
**部署**：md5 `1e60ee5b`（2,117 行）src==dst；git fdc5f27。**Lua 需重启游戏生效。**

**下一批 Peep 技能候选菜单（结合道具/敌怪/Boss 技能，等用户挑选，可组合）**：
| # | 技能 | 结合来源 | 说明 | 成本 |
|---|---|---|---|---|
| A | 科技眼激光 | 道具 Technology | 召唤眼射击从泪弹升级为**细红激光**（预警线+伤害走现成 TAKE_DMG/isAim 管线），观感直接上一档 | 中 |
| B | 跳→空中吐环→砸地三段连招 | Boss Monstro 系 | 跳到最高点向下吐 8 发环形泪弹，落地接冲击环——跳本身就是前摇 | 中（全已验证技术） |
| C | 苍蝇召来 | Boss Duke of Flies | 降血阈值除眼睛外再召 2 只攻击苍蝇绕体（vanilla AI 零代码） | 低 |
| D | 血雨·追踪版 | 道具 Ipecac 强化 | 天降血雨落点改为**实时跟随玩家**（每发都落在玩家当前位置，压迫走位） | 低 |
| E | 爆裂吐根大弹 | 道具 Ipecac + Cricket's Body | 定时抛 1 发**大号**吐根弹（Scale 3）落地大爆炸，单发高威胁替换多发小弹 | 低 |

### 10.36 m1.30：A 科技眼激光 + B 血量过半三段连招（2026-11-03，**实测：激光不好躲、连招环射程不足、血雨没出现 → 全部进 m1.31**）

**用户挑选**：菜单 A（科技眼激光）+ B（三段连招，血量降到一半以下释放）。
**实测反馈（log_20261107-000358）**：①科技眼激光不好躲（瞬发无预警）；②天降血雨没出现；
③连招环射程不足；④Bloat 换档召唤的两只眼睛没用。诊断：血雨没出现 = **游戏已重启但
`peepLobEnabled` 还是 true**（m1.29 加雨键时忘改）——`if peepLobEnabled` 恒真，雨分支不可达，
旧抛射打了 24 轮（`peep lob fired` ×24）。激光/连招/震波均正常工作。
**全部修复进 m1.31（见下节）**。

**A 科技眼激光**：召唤眼射击从泪弹升级为 THIN_RED 激光（Technology 观感）——
`ShootAngle(THIN_RED, eye.Position, angle, 10帧, Vector.Zero, eye)` 朝玩家闪一记，
静态束横向走位可躲；Spawn 失败 pcall 回退旧泪弹（`fireEyeTear` 抽出复用）；
`eyeShooterLaser=false` 可切回泪弹。

**B 三段连招**：血量 ≤ `peepFormHp × peepComboHpFrac(0.5)` 后**每次跳跃**升级为
跳 → 空中吐环（`firePeepRing`：8 发均分 360°、轻微下坠、触碰 2，进入 JumpDown 第一帧触发）
→ 落地冲击环（原有 peep shock）。血量回升不会关（阈值单向，实测无此场景）。

**部署**：md5 `7fac3c06`（2,178 行）src==dst；git 208c428。**Lua 需重启游戏生效。**

（2026-11-03，与 mod 代码无关但会影响下一轮排障）

### 10.37 m1.31：实测反馈四修（2026-11-07，待实测）

**① 血雨激活**：`peepLobEnabled true→false`（根因见 §10.36 诊断）；`peepLobEnabled=true` 可切回旧抛射。
**② 眼激光两段式预警**（好躲化）：射击改两段——先**无害预警激光**（THIN_RED，`CollisionDamage=0`
+ `isAim` 标记 → TAKE_DMG ① + POST_LASER_UPDATE ③ 双重钉零）20 帧（≈0.66 秒），到点后**同角度**
真激光（10 帧，伤害 2）；间隔 90→120 帧。状态机：`eyeLaserAt/eyeLaserAngle` 存于眼数据。
**③ 连招环射程 x1.5**：firePeepRing 下落参数改 CFG——`peepComboRingLobUp=-3` /
`peepComboRingLobAccel=0.1`（飞行 ≈40 帧 ≈ 240px = 原 160px 的 1.5 倍；速度 6 不变仍可躲）。
**④ Bloat 换档召蝇**（替换"召唤眼+环"的低威胁组合）：tier up（66%/33%）时各召 2 只
**攻击苍蝇**（`Isaac.Spawn(3, 43, 0)`——entities2 实证 Attack Fly = 003.043），vanilla AI
零代码持续骚扰；`bloatFliesEnabled/bloatFlyCount/bloatFlyType/bloatFlyVariant` 全 CFG。
**部署**：md5 `74fdd020`（2,200 行）src==dst；git 675ab78。**Lua 需重启游戏生效。**

### 10.38 m1.32：原版 wiki 审视 + 换体清眼修复（2026-11-07，随 m1.31 待实测）

**用户指示**：查原版 wiki 资料审视项目。**ima 知识库 MCP 本环境不可用 → 改用 WebSearch**
（bindingofisaacrebirth.fandom.com）。

**核对结论（与原版对齐或是拍板的刻意偏离，无需改）**：
- 眼睛阈值 66%/33% = 原版 Peep 弹眼时机 ✓；原版 Peep Eye **无敌**、撞墙弹跳、挡泪弹、
  随 Peep 死亡消亡（我们靠引擎原版行为 ✓）；
- 原版 Bloat 450 基础血、**接触整颗心**、少预警眼激光+弹幕的"阴间"风格——我们的 3500/7500
  是 PLAN 拍板的 Hush 量级放大（16.7×/16.7×），刻意偏离 ✓；
- **Bloat 无护甲**（entities2 068.001 无 armor 字段）→ 7500 全额有效，REUSABLE §4.49 的
  伤害削减规则不干扰——数值加压时**直接加 HP 即可**；
- 原版边缘案例（一击从 >66% 打穿到 <33% 只弹一只眼）：我们的 tier 跳变逻辑同样只触发一次 ✓。

**发现并修复 1 处**：原版规则"眼随 Peep 死亡消亡"在我们这里失效——换体时 Peep 是
**移除**不是死亡 → 两只武装了科技激光的**无敌召唤眼（68.10）会永久活到整个 Bloat 战**
（m1.30 激光化后=两座不可杀激光塔，威胁失控）。**修**：换体完成时移除所有
`apoEyeShooter` 标记的 68.10（Peep 阶段内照常保留——激光塔是序章技能的一部分）。
**部署**：md5 `9622ba77`（2,208 行）src==dst；git 43e2ddb。**Lua 需重启游戏生效。**

（2026-11-07，与 mod 代码无关但会影响下一轮排障）

- **⚠ 回滚锚点已失效**：m1.1 的 main.lua（`0155687561b7db7d9c18fe334527c952`，43,900B）在游戏目录被 m1.2 覆盖，
  而 `mods/bloat_apocalypse/` **至今 untracked** → 仓库里没有它。**现在唯一的 m1.2 存世副本 = 工作树那份**，
  提交前任何误删都不可恢复。这是 §0.2 把"提交 git"排在第一位的原因。

- **日志快照**：`log_20261031-085937.txt`（60,216B）= 实测通过那轮；`log_20261031-092918.txt`（51,373B / `.bloat.txt` 只有 6 行）
  是之后一次**空跑**（mod 加载了，没 spawn boss 就退出）。别把后者当成"没生效"的证据。
- **CC Safety Net 对 `run_code` 目前是无效的**（已尽力，留此备案免重复劳动）：
  已执行 `npx -y cc-safety-net rule tool add run_code`（`rule tool list` = ops_bash + run_code，`rule verify` 全绿），
  但**声明后 run_code 依然不进审计日志** —— `~/.cc-safety-net/logs/D--dsh-workspace-bloat-eye-mod/2026-10/*.jsonl`
  里 `toolName` 全是 `ops_bash`，零条 `run_code`。根因：DSH 适配器
  `~/.dsh/profiles/desktop/node_modules/cc-safety-net/dist/chunks/index-q82n8yca.js` 的 extract 只认
  `bash`→posix / `pwsh`→powershell 两个名字（`ze=new Map([["bash","posix"],["pwsh","powershell"]])`），
  其余工具的 command 一律传 `null`；hook.js 全文没有 `commandField` / `"code"` / `--command-arg` 字样，
  无法把 run_code 的 `code` 参数映射成命令。`run_code` 也不是插件提供的工具，而是 DSH 内建 PTC
  （实现 `E:\dsh\resources\app.asar\dsh\node_modules\@deepseek-ai\dsh-ptc-runtime-node\lib\process.js`，`runProgram`@1031）。
  **实际覆盖面**：run_code 内部 `await tools.ops_bash(...)` 的嵌套调用**会**被审计（走 ops_bash 自己的 hook），
  只有 run_code 顶层 `code` 里内联的 `child_process` 命令分析不到。→ 要真正覆盖需向 cc-safety-net 上游提需求。
- **run_code 里调 npx 的姿势**（PATH 里没有 nodejs，直调会 ENOENT / 直调 .cmd 会 EINVAL）：
  `execFileSync("cmd.exe", ["/c", "E:\\nodejs\\npx.cmd", ...args], {encoding:"utf8"})`。
- `tools/check_lua.py` 的 mtime 是 10-31 00:41 —— 那是 **bloat_apocalypse 条目**那次改动，
  与 v1.3.3 时写的 §三·补七 第 4 条描述（"mtime 应不变"）已经过时，别再按那句话校验。
