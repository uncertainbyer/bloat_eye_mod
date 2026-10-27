# -*- coding: utf-8 -*-
"""把当前 log.txt 快照到 artifacts/logs/，并把 [bloat*] 行（两个 mod 的日志）单独抽出来。

背景：Isaac 每次启动都会**重写** log.txt，上一次会话的内容会直接消失。
      （HANDOFF 里"测完先别重启"就是为此）

用法:
  python tools/save_log.py          # 快照当前 log.txt
输出:
  artifacts/logs/log_<YYYYmmdd-HHMMSS>.txt        完整快照
  artifacts/logs/log_<YYYYmmdd-HHMMSS>.bloat.txt  只含 [bloateye]/[bloatsweep] 行
"""
import os
import shutil
import sys
from datetime import datetime

LOG = os.path.expandvars(
    r"%USERPROFILE%\Documents\My Games\Binding of Isaac Repentance+\log.txt")
OUTDIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                      "artifacts", "logs")


def main():
    src = sys.argv[1] if len(sys.argv) > 1 else LOG
    if not os.path.exists(src):
        print("log not found:", src)
        return 1
    os.makedirs(OUTDIR, exist_ok=True)
    stamp = datetime.now().strftime("%Y%m%d-%H%M%S")
    full = os.path.join(OUTDIR, "log_%s.txt" % stamp)
    shutil.copy2(src, full)

    mine = os.path.join(OUTDIR, "log_%s.bloat.txt" % stamp)
    n = 0
    with open(src, encoding="utf-8", errors="replace") as f, \
            open(mine, "w", encoding="utf-8") as o:
        for line in f:
            if "[bloat" in line:
                o.write(line)
                n += 1
    print("snapshot:", full)
    print("bloat lines: %d -> %s" % (n, mine))
    return 0


if __name__ == "__main__":
    sys.exit(main())
