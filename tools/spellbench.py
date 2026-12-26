#!/usr/bin/env python3
"""逐张量符卡难度：Boss 打不死，每张打两分钟，输出每 30 秒被弹几次，按章节从难到易排。
用法: python3 tools/spellbench.py [--char=reimu] [--only=boss,boss] [--asc=N] [--sharp]
默认用「真人版」机器人（反应慢、手不稳）；--sharp 换成躲得很准的那种。全部符卡 4 个并行约一两分钟。"""
import collections, os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
GODOT = os.environ.get("GODOT", "/home/claude/tools/godot")
extra = [x for x in sys.argv[1:] if x != "--sharp"] + ([] if "--sharp" in sys.argv else ["--human"])
def run(i):
    p = subprocess.run([GODOT, "--headless", "--fixed-fps", "30", "--path", ROOT, "--", "--spellbench", "--part=%d/4" % i] + extra, capture_output=True, text=True, timeout=900,
                       env=dict(os.environ, XDG_DATA_HOME="/tmp/xdg_sb%d" % i))
    return p.stdout + p.stderr
for i in range(4):
    os.makedirs("/tmp/xdg_sb%d" % i, exist_ok=True)
out = "\n".join(ThreadPoolExecutor(4).map(run, range(4)))
open("/tmp/sb_raw.txt", "w").write("\n".join(x for x in out.split("\n") if x.startswith("SB ")))   # 原始数据，方便再处理
by = collections.defaultdict(list)
for c, boss, pat, v, who, name in re.findall(r"SB (\d) (\w+) (\w+) ([\d.]+) (\S+) (\S+)", out):
    by[int(c)].append((float(v), pat, who, name, boss))
for c in sorted(by):
    v = sorted(by[c], reverse=True)
    print("第%d章：%d 张，平均 %.1f" % (c, len(v), sum(x[0] for x in v) / len(v)))
    print("  " + "  ".join("%s %s%s %.1f" % (x[1], x[2], x[3], x[0]) for x in v))
print("脚本错误:", collections.Counter(re.findall(r"SCRIPT ERROR: (.*)", out)) or "无")
