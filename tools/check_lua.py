# -*- coding: utf-8 -*-
"""Lua 静态自检：块配平 + 回调头完整性。部署前必跑。

用法：
  python tools/check_lua.py                     # 检查 mods/*/main.lua（默认）
  python tools/check_lua.py <路径> [<路径>...]   # 检查指定文件

原理：剥行注释与字符串后数 function/if/do 与 end 配平（本工程无长注释/repeat）。
配平失败曾两次由 Edit 空行清理把注释与代码黏行引起——追加断言回调头未被注释吞掉。
"""
import glob
import re
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

# 每个 mod 必须出现的回调（文件里出现即算通过）
REQUIRED = {
    "bloat_eye_maw_ring": ("MC_POST_NPC_INIT", "MC_NPC_UPDATE", "MC_POST_LASER_UPDATE"),
    "bloat_brimstone_sweep": ("MC_POST_NPC_INIT", "MC_NPC_UPDATE", "MC_POST_UPDATE",
                              "MC_POST_LASER_UPDATE", "MC_POST_RENDER",
                              "MC_POST_TEAR_INIT", "MC_POST_PROJECTILE_INIT"),
    "bloat_apocalypse": ("MC_POST_NPC_INIT", "MC_NPC_UPDATE", "MC_POST_UPDATE",
                         "MC_POST_LASER_UPDATE", "MC_POST_RENDER",
                         "MC_POST_TEAR_INIT", "MC_POST_PROJECTILE_INIT"),
}


def check(path):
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
    ok = opens == ends
    print(f"  块配平: {opens} 开 / {ends} 闭", "OK" if ok else "FAIL")

    if "RegisterMod" not in src:
        print("  RegisterMod: MISSING")
        ok = False

    name = path.replace("\\", "/").rstrip("/").split("/")[-2]
    for kw in REQUIRED.get(name, ()):
        hit = [l for l in lines if kw in l and "mod:AddCallback" in l]
        print(f"  回调 {kw}:", "OK" if hit else "MISSING")
        ok &= bool(hit)
    return ok


def main():
    paths = sys.argv[1:]
    if not paths:
        paths = sorted(glob.glob("mods/*/main.lua"))
    if not paths:
        print("没有找到任何 main.lua")
        return 1
    all_ok = True
    for p in paths:
        print(f"[{p}]")
        all_ok &= check(p)
    print("CHECK-LUA=" + ("OK" if all_ok else "FAIL"))
    return 0 if all_ok else 1


if __name__ == "__main__":
    sys.exit(main())
