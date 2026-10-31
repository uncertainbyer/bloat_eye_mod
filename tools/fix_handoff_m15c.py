# -*- coding: utf-8 -*-
"""HANDOFF 收尾：m1.5c 状态 + §10.11 诊断留档。"""
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
p = "HANDOFF.md"
t = open(p, "rb").read().decode("utf-8")

pairs = [
 ("**m1.5 三攻击+骚扰+分档已部署（m1.5b 诊断版）待实测**；两个已发布 mod 无待办）",
  "**m1.5c 已部署待实测**（幻影矢追踪+小眼切飞行眼 76）；两个已发布 mod 无待办）"),
 ("**m1.5 三攻击轮换（接力扫/环爆/幻影矢）+ 小眼骚扰 + 血量分档已部署（m1.5b 诊断版）待实测**。",
  "**m1.5c 已部署待实测**（幻影矢追踪+小眼切飞行眼 76）。"),
 ("   复测若生成后立即消失 → CFG 改原版飞行眼（harassmentEyeType=76 / harassmentEyeVariant=0）。",
  "   复测若生成后立即消失 → CFG 改原版飞行眼（harassmentEyeType=76 / harassmentEyeVariant=0）。\n"
  "   **⚠ m1.5a 复测已发生**：小眼 10 只生成后**仍秒死**（HP 下限 40 无效=引擎层移除/自毁）、幻影矢 4 发\n"
  "   生成但不可见（亮红也看不见=**生成即死或极短命**）→ **m1.5c = 小眼切原版飞行眼 76 + 诊断普查**（§10.11）。"),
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
 "### 10.11 m1.5c：幻影矢追踪 + 小眼切飞行眼 76（2026-10-31，待实测）",
 "",
 "**m1.5b 诊断零输出 = 实锤两个实体都活不过首次采样**（弹矢活不过 10 帧、小眼活不过 30 帧——HP 450/40 也死",
 "= 引擎层移除/自毁，非血量问题）。**m1.5c 改动**：",
 "- **小眼切原版飞行眼 76.0**（CFG harassmentEyeType=76/Variant=0）：vanilla AI 现成、保证存活、会朝玩家吐弹；",
 "  Bloat 眼 68.11 的直出自毁问题留档（若将来要换回，需先解父链/自毁机制）；",
 "- **幻影矢出生点外移 45px**（boss.Position + HEAD_OFFSET + dir×45，避开 boss 本体碰撞圈）；",
 "- **census 普查**（MC_POST_UPDATE 每 15 帧）：统计存活环爆圈/骚扰眼数量，**只有存活才记录**——",
 "  下轮日志的 census 行会直接给出它们的存活窗口（出现→消失的时间段）；",
 "- 注意：`POST_PROJECTILE_UPDATE` 钩子已注册但**从未对弹矢触发**（life 行 = 0）——本构建可能",
 "  不触发该回调（同 MC_POST_NPC_UPDATE 缺失先例），故追踪改走 census 轮询。",
 "",
]
lines[i:i] = [l + "\n" for l in section]
open(p, "wb").write("".join(lines).encode("utf-8"))
print("HANDOFF 更新完成")
