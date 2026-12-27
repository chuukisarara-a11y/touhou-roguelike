#!/usr/bin/env python3
"""把 curve.py 留下的每局日志合起来看：哪张攻符、秘符、哪位对手偏强或偏弱。不跑新的局，几秒钟出结果。
用法: python3 tools/runstat.py [日志目录=/tmp/runs] [最少几局=12]
攻符和秘符只算到了终章的局（不然拿得多的局本来就赢得多），再和同一个角色的平均比，免得专属攻符把结果带偏。
样本少的时候差十几个百分点很正常：n 小于 30 的只当线索，动数值前看看「被弹」和「时长」是不是也朝同一边偏。"""
import collections, glob, os, re, statistics as st, sys
d = sys.argv[1] if len(sys.argv) > 1 else "/tmp/runs"
least = int(sys.argv[2]) if len(sys.argv) > 2 else 12
runs, foes = [], {"elite": collections.defaultdict(list), "boss": collections.defaultdict(list)}
fell = collections.Counter()
for f in glob.glob(d + "/*.log"):
    t = open(f).read()
    a, b = re.search(r"AUTOTEST (.*)", t), re.search(r"BUILD (.*)", t)
    if not a or not b:
        continue
    line, win = a[1], "win=true" in a[1]
    fights = re.findall(r"(battle|elite|boss)(?::(\w+))? hits=(\d+) kills=\d+ t=(\d+)s", line)
    for kind, who, hits, sec in fights:
        if kind in foes and who:
            foes[kind][who].append((int(hits), int(sec)))
    if not win and fights and fights[-1][1]:
        fell[fights[-1][1]] += 1
    bosses = [x for x in fights if x[0] == "boss"]
    if len(bosses) < 3:
        continue
    build = b[1].split()
    runs.append((build[0], win, sum(int(x[2]) for x in fights), st.mean(int(x[3]) for x in bosses[2:]),
                 [x.split(":")[0] for x in build[1:] if ":" in x], [x for x in build[1:] if ":" not in x]))
print("到终章 %d 局" % len(runs))
base = {}
for c in sorted(set(r[0] for r in runs)):
    v = [r for r in runs if r[0] == c]
    base[c] = (st.mean(r[1] for r in v), max(0.1, st.mean(r[2] for r in v)), st.median(r[3] for r in v))
    print("  %-8s n=%d 赢%.0f%% 整局被弹%.1f 第三章以后的 Boss %d 秒" % (c, len(v), base[c][0] * 100, base[c][1], base[c][2]))
for title, k in (("攻符", 4), ("秘符和宝具", 5)):
    by = collections.defaultdict(list)
    for r in runs:
        for x in set(r[k]):
            by[x].append(r)
    rows = sorted((st.mean(r[1] - base[r[0]][0] for r in v), x, len(v), st.mean(r[2] / base[r[0]][1] for r in v), st.median(r[3] / base[r[0]][2] for r in v))
                  for x, v in by.items() if len(v) >= least)
    print("== %s（和同角色平均比；胜率从低到高）" % title)
    for w, x, n, h, s in (rows if len(rows) < 60 else rows[:20] + rows[-20:]):
        print("  %-15s n=%-3d 胜率%+.0f%% 被弹x%.2f 时长x%.2f" % (x, n, w * 100, h, s))
for kind in foes:
    print("== %s（被弹从多到少）" % {"elite": "精英", "boss": "Boss"}[kind])
    for x, v in sorted(foes[kind].items(), key=lambda q: -st.mean(z[0] for z in q[1])):
        if len(v) >= least:
            print("  %-12s n=%-3d 被弹%.1f %d秒 倒下%.0f%%" % (x, len(v), st.mean(z[0] for z in v), st.median(z[1] for z in v), 100.0 * fell[x] / len(v)))
