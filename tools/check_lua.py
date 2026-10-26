# -*- coding: utf-8 -*-
"""Lua 静态自检：块配平 + 回调头完整性。部署前必跑。

用法：python tools/check_lua.py [main.lua路径]（默认 mod/main.lua）
原理：剥行注释与字符串后数 function/if/do 与 end 配平（本工程无长注释/repeat）。
配平失败曾两次由 Edit 空行清理把注释与代码黏行引起——追加断言三个回调头未被注释吞掉。
"""
import re
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

REQUIRED_CALLBACKS = ("MC_POST_NPC_INIT", "MC_NPC_UPDATE", "MC_POST_LASER_UPDATE")

path = sys.argv[1] if len(sys.argv) > 1 else "mod/main.lua"
src = open(path, encoding="utf-8").read()

lines = []
for ln in src.splitlines():
    i = ln.find("--")
    if i >= 0:
        ln = ln[:i]
    lines.append(ln)
code = "\n".join(lines)
code = re.sub(r'"[^"]*"', '""', code)
code = re.sub(r"'[^']*'", "''", code)

opens = len(re.findall(r"\bfunction\b|\bif\b|\bdo\b", code))
ends = len(re.findall(r"\bend\b", code))
ok = True
print(f"块配平: {opens} 开 / {ends} 闭", "OK" if opens == ends else "FAIL")
ok &= opens == ends

for kw in REQUIRED_CALLBACKS:
    hit = [l for l in lines if kw in l and "mod:AddCallback" in l]
    print(f"回调 {kw}:", "OK" if hit else "MISSING")
    ok &= bool(hit)

print("CHECK-LUA=" + ("OK" if ok else "FAIL"))
sys.exit(0 if ok else 1)
