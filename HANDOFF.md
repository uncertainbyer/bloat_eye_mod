# Bloat Eye Maw Ring 交接文档（2026-10-26 晚，v10b 待实测）

> 给下一次会话/明天实测用。可复用引擎知识在 `johnny_mod/REUSABLE-assets.md` §4.7/§4.8，
> 会话记忆键 `bloat-eye-maw-ring-mod.md`。本文只写"接手即用"的当前态。

## 一、现状速览

| 事项 | 状态 |
|---|---|
| 玩法代码 | **v10b 已部署游戏目录，待实测**（源码未提交 git，见 §六） |
| 创意工坊 | 条目 [3827076565](https://steamcommunity.com/sharedfiles/filedetails/?id=3827076565) 线上版本 = v1.1.0（v8 玩法：眼睛环，无扫掠） |
| GitHub | 私库 uncertainbyer/bloat_eye_mod，远端 HEAD=7aa3d1d（v1.1.0 发布收尾） |
| 发布工程 | toolkit 全链路已实证（DOCTOR/PREFLIGHT/PUBLISH 都跑通过一次）；v1.2.0 发布**等实测通过后再启动**（用户明确：不急） |

## 二、v10b 玩法设计值

### 眼睛（68.11，普通+绿变异）
- 玩家中心进眼睛 **90px 检测圈** → 0.1 秒引信（3 帧）→ 发原版 Maw 黑圈
- 黑圈：半径 80、58 帧（≈2 秒）线性收缩、3°/帧旋转、伤害 2（一颗红心）
- 冷却 3 秒（90 帧）；出生宽限 1 秒；`halfHpOnly=false` 全程发环

### Bloat 本体（68.1）扫掠 = 独立新增攻击，**原版硫磺火零干预**
- 触发：空闲计时 8 秒（240 帧）
- 蓄力 1.5 秒（45 帧）：强红脉冲（colorize 0.45~0.8）+ THIN_RED 细红预警光束实时指向扫掠起始角
- 开火：粗硫磺火 **2 秒（60 帧）扫 150°**；起始角=目标在 boss 左侧则指向角−75° 起始顺时针扫、右侧镜像（目标方向恒为扇形中轴）
- 伤害：生成后 0.33 秒（10 帧）无伤害，之后一整颗红心
- 扫掠窗口（蓄力+开火共 3.5 秒）内：
  - **钉死 Position**（蓄力起点）+ 速度清零
  - 自管时间轴强制播放 **Attack01**（每帧 Play(reset)+SetFrame(animT)，AI 插手改不了帧；76 帧播完停末帧=张嘴保持）
  - 压制 boss 其他原版攻击：tear/projectile（POST_TEAR_INIT/POST_PROJECTILE_INIT 判 SpawnerEntity）、吐眼（NPC_INIT）、原版硫磺火（LASER_UPDATE 先清伤害再移除）——**生成瞬间即清**
- **窗口外原版行为零干预**

## 三、明日测试清单（每项附日志判据）

日志：`C:\Users\yang\Documents\My Games\Binding of Isaac Repentance+\log.txt`
**测完先别重启游戏**（log 每次启动重写），让我读或自己拷 `[bloateye]` 行。
测试入口：控制台 `spawn 68.1`（注意 `spawn 68.11` 直出的眼睛会立即死亡，测眼睛必须实战）。

1. **加载**：`loaded (v10a: ...)` 参数应含 `charge=45 fire=60 arc=150`（版本串是 v10a 字样，v10b 未升号，看参数即可）
2. **钩子注册**：必须看到 `window enforce via MC_POST_UPDATE (after-AI)`；若见 `WARN: MC_POST_UPDATE missing` → 立即停下告诉我
3. **压制钩子**：`suppress tears via POST_TEAR_INIT` + `suppress projectiles via POST_PROJECTILE_INIT`
4. **扫掠触发**：boss 空闲 8 秒 → 定身张嘴+红脉冲 1.5 秒 + 细红预警线 → 日志 `sweep charge start`
5. **扫掠执行**：粗硫磺火 2 秒扫 150° → `sweep fired a0=... dir=...`；0.33 秒后开始掉血 → `sweep damage on (age=10 ...)`
6. **窗口表现（v10b 核心验证点）**：全程站桩+张嘴不破功；窗口结束后原版硫磺火/弹幕/吐眼一切如常
7. **眼睛**：靠近 90px 触发、0.1 秒后黑圈、3 秒冷却体感

### 已知待验证风险（实测后可能一行参数微调）
- Attack01 是否观感="向下喷硫磺火的张嘴动画"（anm2 图层游程推断，非看图确认）→ 不对就改 `CFG.sweepAnim`（备选 Attack02 / AttackAlt01 / AttackAlt02）
- 150° 扇面体感是否过宽
- 脉冲可见度（0.45~0.8 colorize）
- Attack01 停末帧 2 秒是否显僵 → 可改循环播放（sweepEnforce 里 animT 取模）

## 四、排障手册（踩过的坑都在这）

- **读日志**：`grep -n 'Error in "' log.txt` —— 本构建回调报错格式是 `Error in "PostNPCUpdate" call:`（grep "Lua error" 抓不到）；每帧刷屏的 Error = 该功能卡死的元凶
- **部署前**：`python tools/check_lua.py`（块配平+回调头完整性；Edit 空行清理曾两次把注释和代码黏行吞掉回调头）+ 黏行扫描 `grep -nE '^\s*--.*(mod:AddCallback|local function|local d =|end\)\s*$)' mod/main.lua`
- **部署**：`cp mod/main.lua "/e/steam/steamapps/common/The Binding of Isaac Rebirth/mods/bloat_eye_maw_ring/"`（ZCode 沙箱会虚拟化写入，**必须关沙箱跑 + md5 外部核对**）+ 完整重启游戏
- **引擎事实**（都实测过）：游戏逻辑 **30 FPS**（1 秒=30 帧）；`MC_POST_NPC_UPDATE` 不存在（用 `MC_POST_UPDATE`）；`MC_NPC_UPDATE` 在 AI 之前跑（改 NPC 表现必须 POST 阶段）；`SetColor` 必须完整 5 参 `(color,duration,priority,fadeout,share)`；多返回值函数必须 `local a,b = f()` 直收；NPC 表现要"钉死 Position"而非只清 Velocity
- **github.com 间歇断连**（api.github.com 通/git 断=正常现象）：探测循环等窗口
  `for i in $(seq 1 15); do python -c "import socket; socket.create_connection(('github.com',443),timeout=4)" 2>/dev/null && break; sleep 8; done`
- 工具链红线：每变体至多一次 Upload、超时不重试、用户明确说"发布"才加 `-Publish`

## 五、v1.2.0 发布流程（实测通过后照抄）

1. `cp mod/main.lua dist/workshop-candidates/zh/main.lua`
2. 候选 `dist/workshop-candidates/zh/metadata.xml`：version → 1.2.0（发布后上传器会自动 +0.0.1 回写，**采纳回写为准**）
3. `tools/change-notes.user.json` 更新说明（键名必须是 `zh`）
4. git 提交推送（门禁要求工作树干净且 HEAD 已推 origin）
5. 只读预检（须见 `WORKSHOP_PUBLISH_PREFLIGHT=OK`）：
   `pwsh ./game-modding-toolkit/capabilities/publishing/steam-workshop/Invoke-WorkshopRelease.ps1 -ProjectProfile D:/dsh-workspace/bloat_eye_mod/tools/workshop-release-profile.json`
6. 用户明确说"发布" → 加 `-Publish -ChangeNotesFile D:/dsh-workspace/bloat_eye_mod/tools/change-notes.user.json`
   尾部若报"发布后项目工作树发生变化"=上传器回写版本号，**是成功尾声不是失败**：用证据目录 + Steam API `time_updated` 核实后提交收尾，绝不重触发上传

## 六、文件地图

| 路径 | 内容 |
|---|---|
| `D:\dsh-workspace\bloat_eye_mod\mod\` | 开发源码（main.lua + metadata.xml，本地 Private） |
| `游戏目录\mods\bloat_eye_maw_ring\` | 部署副本（E:\steam\steamapps\common\The Binding of Isaac Rebirth\mods\） |
| `dist\workshop-candidates\zh\` | 发布候选（main.lua + 发布版 metadata + preview.png=首发实机截图） |
| `tools\check_lua.py` | 部署前静态自检（配平+回调断言） |
| `tools\make_preview.py` | 工坊预览图生成（当前线上预览是用户实机截图） |
| `tools\workshop-release-profile.json` | toolkit 发布档案（单变体 zh，ID=3827076565） |
| `tools\change-notes.user.json` | 更新说明（发布时用） |
| `artifacts\` | 每次发布/预检的证据目录（gitignore） |
| `D:\dsh-workspace\game-modding-toolkit\` | 发布工具链（PS7；ModUploader 在游戏目录 tools\ModUploader\） |
