# -*- coding: utf-8 -*-
"""HANDOFF 收尾：多写入者事故留档 + m1.7 重放方案 + 归属声明。"""
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
p = "HANDOFF.md"
t = open(p, "rb").read().decode("utf-8")

pairs = [
 # 标题
 ("# Bloat 两个独立 mod + 终极 Boss 立项（2026-10-31：apo m1.4 实测通过；**m1.5c 已部署待实测**（幻影矢追踪+小眼切飞行眼 76）；两个已发布 mod 无待办）",
  "# Bloat 两个独立 mod + 终极 Boss 立项（2026-10-31 深夜：**多写入者事故已处置**——apo 回退至 m1.6 干净态；m1.7 双拦截方案已设计待重放；**bloat_apocalypse 归新对话独家负责**）"),
 # 一句话
 ("**m1.5c 已部署待实测**（幻影矢追踪+小眼切飞行眼 76）。",
  "**m1.7（双拦截 TAKE_DMG + 无敌小眼 + variant 0）已设计、脚本就绪（tools/patch_m17b.py），"
  "但因多写入者冲突已回退——新对话重放即可。当前 apo = m1.6 干净态（可玩）。"),
]
for old, new in pairs:
    n = t.count(old)
    if n != 1:
        print(f"FAIL 命中 {n} 次: {old[:40]}")
        sys.exit(1)
    t = t.replace(old, new)

lines = t.splitlines(keepends=True)
i = next(j for j, l in enumerate(lines) if l.startswith("### 10.8 本轮环境侧的事"))
section = [
 "### 10.13 ⚠ 多写入者事故 + m1.7 重放方案（2026-10-31 深夜，下一对话从这里接手）",
 "",
 "**事故**：本会话实现 m1.7（双拦截 TAKE_DMG + 无敌小眼 + variant 0）期间，另一会话"
 "（用户以为在做别的 mod）将 apo main.lua 回退至 m1.6 干净态——它看到的 m1.7 中间态"
 "确实有语法错误（return 后跟孤儿代码），其恢复行为合理。**双方无恶意，但两个写入者"
 "没有协调机制**。m1.7 改动丢失（未提交），可重放。",
 "",
 "**归属声明（用户已确认换新对话做）**：**bloat_apocalypse/main.lua 从现在起由新对话独家负责**；",
 "在此之前另一会话不得读写该文件。两个已发布 mod（eye/sweep）仍是红线目录。",
 "",
 "**m1.7 设计（已验证的设计决策，重放时照做）**：",
 "1. **TAKE_DMG 双拦截**：①玩家 + isAimLaserSource → return false（预警线首帧伤害的真正修复点）；",
 "   ②boss + 来源链带 apoHarassBorn → return false（阵营隔离：骚扰眼弹幕不伤 boss）。",
 "   ⚠ 拦截块**必须整体替换**旧回调的 ① 检查行及其后全部旧体（return nil 后不能有孤儿语句）",
 "   —— 本次事故的语法错误就是重写后残留了旧回调体。",
 "2. **小眼无敌**：spawn 后 `eye:AddEntityFlags(EntityFlag.FLAG_INVULNERABLE)`——boss 硫磺火与",
 "   玩家 tear 都伤不到；限时回收（apoHarassBorn 450 帧）照旧（Remove 对无敌实体有效）。",
 "3. **幻影矢 variant 0**：variant 2 疑有内建行为致秒死，回 0；出生点外移 45px 保留。",
 "4. 小眼生成仅限空闲（窗口内生成会被 NPC_INIT 压制秒杀——SpawnerEntity=boss+窗口=误判原版攻击）。",
 "",
 "**重放步骤（新对话）**：",
 "1. `git checkout HEAD -- mods/bloat_apocalypse/main.lua`（恢复 m1.6 干净基线，md5 c62f3e17/48967b09）；",
 "2. 执行 `tools/patch_m17b.py`（含自校验；它已含除孤儿清除外的大部分改动）+ 补孤儿清除：",
 "   TAKE_DMG 重写块后删除旧回调残留（return nil 之后到 return false 之间的旧体 7 行）；",
 "3. `check_lua` + `luaparser` 双闸门 → 部署（关沙箱 + md5 核对）→ 提交推送；",
 "4. 实测：68.1/68.1.1 各一轮（预警线不掉血 + 骚扰眼存活吐弹 + 三攻击轮换）。",
 "",
 "## 七、文件地图",
]
lines[i:i] = [l + "\n" for l in section]
body[:] = [l.rstrip("\r\n") for l in lines]

# §七 文件地图补 patch_m17b 行
i = next(j for j, l in enumerate(body) if l.startswith("| `tools\\make_preview.py` |"))
body[i:i] = ["| `tools\\patch_m17b.py` | m1.7 重放脚本（自校验：脚本/产物行长 + 锚点全成功才写盘） |\n"]
open(p, "wb").write("\n".join(body).encode("utf-8"))
print("HANDOFF 更新完成")
