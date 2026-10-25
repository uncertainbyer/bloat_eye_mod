# Bloat Eye Maw Ring

充血怪（The Bloat）掉落的眼睛（68.11）会发射虚空之喉（Maw of the Void）式黑色血激光环。娱乐向 mod，未做平衡。

## 机制

- 眼睛出生缓 1 秒后每 5 秒发一圈黑环：半径 80、约 1 秒线性收缩到 0（参数对齐原版真 Maw 圈实测值）
- 环心跟随眼睛，碰撞伤害 2（一整颗红心），发射时播原版 `SOUND_MAW_OF_VOID` 音效
- 实现基于原版环激光实体 `ENTITY_LASER + LaserVariant.THICK_RED(1) + LaserSubType.LASER_SUBTYPE_RING(3)`，无自定义美术资源
- `CFG.halfHpOnly`（默认 false）：true 时只在 Bloat 半血后发环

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
