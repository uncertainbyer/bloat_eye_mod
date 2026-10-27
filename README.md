# Bloat Eye Maw Ring

充血怪（The Bloat）掉落的眼睛（68.11）会发射虚空之喉（Maw of the Void）式黑色血激光环。娱乐向 mod，未做平衡。

## 机制（v10b）

### 眼睛（68.11）
- 玩家中心进入眼睛 90px 检测圈 → 0.1 秒引信 → 发射原版 Maw 黑环（半径 80、约 2 秒线性收缩、3°/帧旋转、一整颗红心伤害、原版 Maw 音效），冷却 3 秒
- 实现基于原版环激光实体 `ENTITY_LASER + LaserVariant.THICK_RED(1) + LaserSubType.LASER_SUBTYPE_RING(3)`，无自定义美术资源

### Bloat 本体（68.1）扫掠 = 独立新增攻击，原版硫磺火零干预
- 空闲 8 秒触发：1.5 秒蓄力（红脉冲 + 细红预警光束）→ 粗硫磺火 2 秒扫过 150° 扇形（目标方向恒为中轴，左右起始镜像），0.33 秒后开始伤害
- 窗口内 boss 钉死原地 + 强制张嘴动画（Attack01 自管时间轴）+ 压制其他原版攻击

### 通用
- 游戏逻辑 30 FPS（1 秒 = 30 帧），全部时长参数按真实秒数标注
- `CFG.halfHpOnly`（默认 false）：true 时眼睛只在 Bloat 半血后发环
- `CFG.triggerMode`："proximity"（默认，按检测圈触发）/ "timer"（固定间隔）

## 目录

```
mod/                        mod 源码（main.lua + metadata.xml），同步到游戏 mods 目录的 bloat_eye_maw_ring/
dist/workshop-candidates/zh/   工坊发布候选（main.lua + 发布版 metadata.xml + preview.png）
tools/make_preview.py       生成 preview.png
tools/verify-workshop-candidates.ps1   发布 verify 钩子（只读检查候选）
tools/workshop-release-profile.json    game-modding-toolkit 发布档案
artifacts/                  发布证据（gitignore）
```

## 开发

改 `mod/main.lua` 后拷到 `E:\steam\steamapps\common\The Binding of Isaac Rebirth\mods\bloat_eye_maw_ring\`，完整重启游戏生效。诊断日志标签 `[bloateye]`。

## 发布（game-modding-toolkit）

依赖 D:\dsh-workspace\game-modding-toolkit（PowerShell 7）。更新流程：

```powershell
# 1. 更新 mod/ 后重建候选（拷 main.lua、改候选 metadata.xml 的 version）
# 2. 只读预检
pwsh ./game-modding-toolkit/capabilities/publishing/steam-workshop/Invoke-WorkshopRelease.ps1 `
  -ProjectProfile ./bloat_eye_mod/tools/workshop-release-profile.json
# 3. 明确授权后发布
pwsh ... Invoke-WorkshopRelease.ps1 -ProjectProfile ... -Publish -ChangeNotesFile <notes.json>
```

首发条目由 ModUploader.exe 手动创建，真实 Workshop ID 回填候选 metadata.xml 与 profile 后再走上述流程。
