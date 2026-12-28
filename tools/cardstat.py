#!/usr/bin/env python3
"""卡牌强弱统计：跑很多局随机选卡的机器人，看带着某张卡的局比平均水平快多少、少挨多少弹。
用法: python3 tools/cardstat.py [局数=40] [角色,角色=全部] [--seed0=2000] [--out=/tmp/cs.txt] [--read=文件,文件]
真人版机器人、直通终章。每局 5 个对手（精英和 Boss）的时长、整局被弹，都先除以这个角色的中位数再比较。--read 只重新算以前的结果。"""
import collections, os, re, statistics as st, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
GODOT = os.environ.get("GODOT", "/home/claude/tools/godot")
pos = [a for a in sys.argv[1:] if not a.startswith("--")]
opt = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
n = int(pos[0]) if pos else 40
chars = pos[1].split(",") if len(pos) > 1 else ["reimu", "marisa", "remilia", "mokou", "renko", "youmu", "sakuya","sanae"]
seed0 = int(opt.get("seed0", 2000))
out = opt.get("out", "/tmp/cs.txt")

def run(job):
    ch, seed, kit = job
    p = subprocess.run([GODOT, "--headless", "--fixed-fps", "30", "--path", ROOT, "--", "--autotest", "--fast", "--runs=1", "--seed=%d" % seed, "--char=" + ch, "--ch4", "--human"] + (["--kit"] if kit else []),
                       capture_output=True, text=True, timeout=400)
    t = p.stdout + p.stderr
    a = re.search(r"AUTOTEST (.*)", t); b = re.search(r"BUILD (.*)", t)
    return "%s\t%s\t%s\t%s" % (ch + ("乙" if kit else ""), a[1] if a else "", b[1] if b else "", "ERR" if "SCRIPT ERROR" in t else "")

if "read" in opt:
    rows = [l.rstrip("\n") for f in opt["read"].split(",") for l in open(f)]
else:
    rows = []
    with open(out, "w") as f:   # 跑一局存一局，中途停了也能用 --read 接着看
        for r in ThreadPoolExecutor(4).map(run, [(c, s, s % 2) for s in range(seed0, seed0 + n) for c in chars]):   # 甲乙两套装备各一半
            rows.append(r)
            f.write(r + "\n")
            f.flush()
data = []
for r in rows:
    ch, a, b, err = (r.split("\t") + [""] * 4)[:4]
    if "win=true" not in a:
        continue
    foes = [int(x) for x in re.findall(r"(?:elite|boss):\w+ hits=\d+ kills=\d+ t=(\d+)s", a)]
    boss = [int(x) for x in re.findall(r"boss:\w+ hits=\d+ kills=\d+ t=(\d+)s", a)]
    mob = [int(x) for x in re.findall(r"battle hits=\d+ kills=\d+ t=(\d+)s", a)]
    hits = sum(int(x) for x in re.findall(r"hits=(\d+)", a)) / max(1, len(foes) + len(mob))
    data.append((ch, st.mean(boss), st.mean(mob), hits, b.split()[1:]))
med = {c: [st.median(d[i] for d in data if d[0] == c) for i in (1, 2, 3)] for c in {d[0] for d in data}}
src = open(os.path.join(ROOT, "scripts/core/data.gd"), encoding="utf-8").read()
cn = dict(re.findall(r'\n\t"(\w+)": \{[^\n]*?"name": "([^"]+)"', src))
for k, v in re.findall(r'\n\t"(\w+)": \["([^"]+)"', src):
    cn.setdefault(k, v)
g = collections.defaultdict(list)
for c, bt, mt, h, build in data:
    r = (bt / med[c][0], mt / med[c][1], h / max(med[c][2], 0.1))
    for x in build:
        p = x.split(":")
        g[p[0]].append(r)
        if len(p) == 3 and p[1] == "3":
            g[p[0] + ":" + "甲乙"[max(0, int(p[2]))]].append(r)
print("共 %d 局有效，%d 局没打通，%d 局有脚本错误" % (len(data), len(rows) - len(data), sum(r.endswith("ERR") for r in rows)))
print("各角色中位（Boss 秒, 小怪秒, 每场被弹）:", {c: ["%.1f" % x for x in v] for c, v in sorted(med.items())})
print("卡：局数，Boss 时长、小怪时长、被弹 相对平均（小于 1 = 强）")
res = sorted((st.mean(x[0] for x in v) * 0.6 + st.mean(x[1] for x in v) * 0.2 + st.mean(x[2] for x in v) * 0.2, k, v) for k, v in g.items() if len(v) >= int(opt.get("min", 8)))
for s, k, v in res:
    print("%.2f %-16s %s  %d局  %.2f %.2f %.2f" % (s, k, cn.get(k.split(":")[0], "?") + (" Lv3" + k.split(":")[1] if ":" in k else ""), len(v), *[st.mean(x[i] for x in v) for i in range(3)]))
