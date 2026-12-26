#!/usr/bin/env python3
"""批量机器人测试：并行跑很多局，汇总每场时长、被弹、攻符伤害占比。
用法: python3 tools/bench.py [局数=8] [角色,角色=reimu,marisa] [其他参数，如 --human（像真人一样反应慢、手不稳） --asc=5 --mortal --pats --ch4 --alt --rules=d_money,d_fast --give=id,id]
一局约 10 秒（--fixed-fps 全速模拟），4 个并行。"""
import collections, os, re, statistics as st, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
GODOT = os.environ.get("GODOT", "/home/claude/tools/godot")
n = int(sys.argv[1]) if len(sys.argv) > 1 else 8
chars = sys.argv[2].split(",") if len(sys.argv) > 2 else ["reimu", "marisa"]
extra = [x for x in sys.argv[3:] if not x.startswith("--seed0=")]
seed0 = next((int(x[8:]) for x in sys.argv if x.startswith("--seed0=")), 1)   # 从第几个种子开始

CHARS = re.findall(r'\n\t"(\w+)": \{', re.search(r"const CHARS.*?\n\}", open(os.path.join(ROOT, "scripts/core/data.gd"), encoding="utf-8").read(), re.S)[0])
if [c for c in chars if c not in CHARS]:   # 角色名写错会空转很久，先拦住
    sys.exit("没有这个角色：%s（可用：%s）" % (chars, " ".join(CHARS)))

def run(job):
    ch, seed = job
    p = subprocess.run([GODOT, "--headless", "--fixed-fps", "30", "--path", ROOT, "--", "--autotest", "--fast", "--runs=1", "--seed=%d" % seed, "--char=" + ch] + extra,
                       capture_output=True, text=True, timeout=400)
    return ch, seed, p.stdout + p.stderr

jobs = [(c, s) for c in chars for s in range(seed0, seed0 + n)]
dur = collections.defaultdict(list); hit = collections.defaultdict(list); ph = collections.defaultdict(list)
pats = collections.defaultdict(lambda: [0.0, 0]); share = collections.defaultdict(list); lv3 = collections.Counter(); money = []; tot_hits = collections.defaultdict(list); errs = collections.Counter(); bad = []; quest = collections.defaultdict(lambda: [0, 0])
with ThreadPoolExecutor(4) as ex:
    for ch, seed, out in ex.map(run, jobs):
        for m in re.findall(r"SCRIPT ERROR: (.*)\n\s*at: (.*)", out):
            errs[m] += 1
        a = re.search(r"AUTOTEST (.*)", out)
        want = [x[6:] for x in extra if x.startswith("--asc=")]   # 参数没生效就报错，免得测了半天是普通难度
        if a and a[1].startswith("TIMEOUT"):   # 跑太久被中止的一局：单独列出来，不算进统计
            bad.append((ch, seed, a[1][:200]))
            continue
        if a and want and "asc=%s " % want[0] not in a[1]:
            sys.exit("异变等级没有生效：" + a[1][:60])
        if not a or "win=true" not in a[1]:
            bad.append((ch, seed, a[1] if a else out[-300:]))
        if not a:
            continue
        for q, done in re.findall(r"委托(\w+)(:ok)?", a[1]):   # 委托：接了几次、完成几次
            quest[q][1 if done else 0] += 1
        chap = 1; h = 0
        for part in a[1].split(";"):
            m = re.search(r"(battle|elite|boss)(?::(\w+))? hits=(\d+) kills=\d+ t=(\d+)s ?([\d/]*)", part)
            if m:
                k = (m[2] or "道中%d" % chap)
                dur[ch, k].append(int(m[4])); hit[ch, k].append(int(m[3])); h += int(m[3])
                if m[5]:
                    ph[ch, k].append(m[5])
                if m[1] == "boss":
                    chap += 1
        tot_hits[ch].append(h)
        money.append(int(re.search(r"money=(\d+)", a[1])[1]))
        for kv in re.search(r"PATS (.*)", out)[1].split():
            k, v = kv.split("=")
            x, y = v.split("/")
            pats[k][0] += float(x); pats[k][1] += int(y)
        d = re.search(r"DMG (.*)", out)
        if d:
            for kv in d[1].split():
                k, v = kv.split("=")
                share[k].append(int(v[:-1]))
for k in sorted(dur, key=lambda x: (x[0], not x[1].startswith("道中"), x[1])):
    v = dur[k]
    print("%-7s %-12s 场数%3d  时长 中位%4.0f  最短%3d 最长%3d  被弹均%.1f  %s" % (k[0], k[1], len(v), st.median(v), min(v), max(v), st.mean(hit[k]), " ".join(ph[k][:3])))
print("每局总被弹:", {k: "%.1f" % st.mean(v) for k, v in tot_hits.items()}, " 剩钱中位:", st.median(money) if money else "-")
print("伤害占比（出现局数, 平均占比）:", "  ".join("%s(%d,%.0f%%)" % (k, len(v), st.mean(v)) for k, v in sorted(share.items(), key=lambda x: -st.mean(x[1]))))
print("委托完成/接下:", "  ".join("%s %d/%d" % (k, v[1], v[0]) for k, v in sorted(quest.items())))
if "--pats" in extra:   # 每张符卡每 30 秒被弹几次（机器人），从难到易
    print("符卡难度:", "  ".join("%s %.1f(%.0fs)" % (k, 30 * v[1] / max(v[0], 1), v[0]) for k, v in sorted(pats.items(), key=lambda x: -x[1][1] / max(x[1][0], 1))))
if "--mortal" in extra:
    died = collections.Counter()
    for b in bad:
        fights = re.findall(r"(battle|elite|boss)(?::(\w+))? hits=", b[2])
        died[(fights[-1][1] or "道中") + " 之后" if fights else "?"] += 1
    print("通关率: %d/%d  死在:" % (len(jobs) - len(bad), len(jobs)), dict(died))
    print("各角色通关:", {c: "%d/%d" % (n - sum(1 for b in bad if b[0] == c), n) for c in chars}); bad = []
print("脚本错误:", dict(errs) or "无"); print("没打通:", [(b[0], b[1], b[2][:200]) for b in bad] or "无")
