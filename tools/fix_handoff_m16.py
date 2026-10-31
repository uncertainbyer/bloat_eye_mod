# -*- coding: utf-8 -*-
"""HANDOFF 收尾：m1.6 状态 + §10.12 留档。"""
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
p = "HANDOFF.md"
t = open(p, "rb").read().decode("utf-8")

pairs = [
 ("apo m1.4 实测通过；**m1.5c 已部署待实测**（幻影矢追踪+小眼切飞行眼 76）；两个已发布 mod 无待办）",
  "apo m1.4 实测通过；**m1.6 已部署待实测**（幻影矢改 FireProjectiles + 小眼切 Bloodshot Eye 60.1.0）；两个已发布 mod 无待办）"),
 ("   复测若生成后立即消失 → CFG 改原版飞行眼（harassmentEyeType=76 / harassmentEyeVariant=0）。",
  "   复测若生成后立即消失 → CFG 改原版飞行眼（harassmentEyeType=76 / harassmentEyeVariant=0）。\n"
  "   **⚠ m1.5a 复测已发生**：小眼 10 只生成后**仍秒死**（HP 下限 40 无效=引擎层移除/自毁）、幻影矢 4 发\n"
  "   生成但不可见（亮红也看不见=**生成即死或极短命**）→ **m1.6 = 小眼切 Bloodshot Eye 60.1.0 +\n"
  "   幻影矢改 boss:FireProjectiles 原版 API**（§10.12）。"),
 ("### 10.8 本轮环境侧的事",
  "### 10.12 m1.6：幻影矢改 FireProjectiles + 小眼切 Bloodshot Eye（2026-10-31，待实测）\n"
  "\n"
  "**m1.5c 复测（用户）**：幻影矢仍不可见、骚扰眼招成 Blastocyst Small（76.0.0——EntityType 76 =\n"
  "Blastocyst 家族，此前误记为飞行眼）；census 实锤：环爆圈 8 发全部活不过 15 帧（弹矢秒死）、\n"
  "Blastocyst 存活 225+ 帧（harasser 机制本身没问题，实体选错而已）。\n"
  "**m1.6 改法（用户指定候选）**：①骚扰眼切 **Bloodshot Eye 60.1.0**（定点眼球，玩家进视线即吐弹；\n"
  "候选还有 Kamikaze Leech 55.1.0）；②幻影矢改 **boss:FireProjectiles** 原版弹幕 API\n"
  "（渲染/物理/碰撞排除保证正常——Isaac.Spawn 裸生成弹矢秒死疑与此相关）；弹矢 Variant=2\n"
  "（suppress 豁免 + census 识别），伤害/标记生成后 FindInRadius 补设（ProjectileParams 无 Damage 字段）。\n"
  "**部署**：md5 src==dst（1,332 行）；git 5ba4206。**Lua 需重启游戏生效。**\n"),
]
for old, new in pairs:
    n = t.count(old)
    if n != 1:
        print(f"FAIL 命中 {n} 次: {old[:40]}")
        sys.exit(1)
    t = t.replace(old, new)
open(p, "wb").write(t.encode("utf-8"))
print("HANDOFF 更新完成")
