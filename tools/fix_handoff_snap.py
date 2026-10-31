# -*- coding: utf-8 -*-
"""HANDOFF 收尾 2：§〇 快照整段重写为当前真相（多写入者事故 + m1.7 重放方案 + 归属声明）。"""
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
p = "HANDOFF.md"
lines = open(p, "rb").read().decode("utf-8").splitlines(keepends=True)

i = next(j for j, l in enumerate(lines) if l.startswith("## 〇、交接快照"))
j = next(k for k, l in enumerate(lines) if k > i and l.startswith("## 一、"))

section = [l + "\n" for l in [
 "## 〇、交接快照（2026-10-31 深夜重写，**新对话先读这一节**）",
 "",
 "**一句话**：`mods/bloat_apocalypse` 当前 = **m1.6 干净态（可玩，已实测）**；m1.7（双拦截 TAKE_DMG +",
 "无敌小眼 + variant 0）已设计、脚本就绪但因多写入者冲突未落盘——**新对话重放即可**。",
 "**bloat_apocalypse/main.lua 归新对话独家负责**（多写入者事故见 §10.13）。",
 "",
 "### 0.1 部署态（本会话核实）",
 "",
 "| mod | 游戏目录状态 | 备注 |",
 "| --- | --- | --- |",
 "| `mods/bloat_apocalypse` | ENABLED | **m1.6 干净态**（配平 228/228、luaparser 过、可玩）；m1.7 未落盘 |",
 "| `mods/bloat_brimstone_sweep` | DISABLED（用户主动关） | 红线目录 |",
 "| `mods/bloat_eye_maw_ring` | ENABLED | 红线目录，一字节未改 |",
 "",
 "### 0.2 ⚠ 多写入者事故（2026-10-31 深夜，已处置）",
 "",
 "本会话实现 m1.7 期间，**另一会话将 apo main.lua 回退至 m1.6**（它看到的 m1.7 中间态有语法错误，",
 "其恢复行为合理）。结果：工作树 = m1.6 干净态；本会话的 m1.7 改动丢失（未提交），**脚本可重放**。",
 "**教训：两个会话不能同时写同一个文件——归属必须先声明**（详见 §10.13）。",
 "",
 "### 0.3 新对话该做的事（按优先级）",
 "",
 "1. **重放 m1.7**：`git checkout HEAD -- mods/bloat_apocalypse/main.lua`（恢复干净基线）→",
 "   `python tools/patch_m17b.py`（含自校验）→ **补孤儿清除**（TAKE_DMG 重写块后删除旧回调残留 7 行，",
 "   见 §10.13 的失败教训）→ `check_lua` + `luaparser` 双闸门 → 部署（关沙箱 + md5 核对）→ 提交推送。",
 "2. **实测 m1.7**：68.1/68.1.1 各一轮——预警线贴线不掉血（TAKE_DMG 拦截）、骚扰眼无敌且存活吐弹、",
 "   三攻击轮换（幻影矢 = variant 0 + Scale 1.5 + 出生点外移 45px）。",
 "3. **数值加压**（可选）：见 §0.3 旧文与 §10.7。",
 "",
 "### 0.4 等用户拍板（两条）",
 "",
 "- **④ 月蛭砍不砍**（§八 建议砍）。",
 "- **apo metadata 版本对齐/发布时机**（发布必须用户明确说「发布」，见 §九 红线）。",
 "",
 "### 0.5 只读自检（期望值）",
 "",
 "```powershell",
 "python tools/check_lua.py            # 期望 CHECK-LUA=OK（apo 228/228 + 7 回调；sweep 126/126；ring 27/27）",
 "git status --porcelain=v1            # 期望 0 条（工作树干净）",
 "git rev-parse --short HEAD           # 期望 cd5c23b（重放提交后会变）",
 "```",
 "",
 "部署核对：游戏目录 apo main.lua md5 应与仓库一致。语法闸门：luaparser.exe（stderr 空 = OK）。",
 "日志快照：`python tools/save_log.py`。",
 "",
 "### 0.6 红线（照 §九 原文，任何时候有效）",
 "",
 "- **不改** `mods/bloat_eye_maw_ring/`、`mods/bloat_brimstone_sweep/` 的任何文件。",
 "- 血量、攻击节奏全部走 CFG 常量；**校准期只调数值不改结构**。",
 "- 发布 = 用户明确说「发布」才做；其余流程见 §五/§六。",
 "- **多会话并存时：bloat_apocalypse/main.lua 只归一个会话写**（本次事故的根因）。",
 "",
 "## 一、现状速览",
]]
lines[i:j] = section
open(p, "wb").write("".join(lines).encode("utf-8"))
print("§〇 快照重写完成")
