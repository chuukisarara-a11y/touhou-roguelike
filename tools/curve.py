#!/usr/bin/env python3
"""难度曲线：真人版机器人直通终章，按章统计倒下的比例、每场被弹和时长、倒在谁手里。每局的原始日志留在 /tmp/runs/。
用法: python3 tools/curve.py [每个角色几局=10] [起始种子=13000] [--asc=3 --way=moon --chars=youmu …]"""
import os,re,subprocess,sys,statistics as st
from concurrent.futures import ThreadPoolExecutor
pos=[a for a in sys.argv[1:] if not a.startswith('--')]; extra=[a for a in sys.argv[1:] if a.startswith('--')]
n=int(pos[0]) if pos else 10; seed0=int(pos[1]) if len(pos)>1 else 13000
root=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')
G=os.environ.get('GODOT','/home/claude/tools/godot'); C=["reimu","marisa","remilia","mokou","renko","youmu","sakuya","sanae"]
for a in extra[:]:   # --chars=youmu,renko：只跑这几个
    if a.startswith('--chars='): C=a[8:].split(','); extra.remove(a)
def run(j):
    c,s=j
    p=subprocess.run([G,"--headless","--fixed-fps","30","--path",root,"--","--autotest","--fast","--runs=1","--seed=%d"%s,"--char="+c,"--ch4","--human","--mortal"]+extra,capture_output=True,text=True,timeout=500)
    t=p.stdout+p.stderr; os.makedirs('/tmp/runs',exist_ok=True); open('/tmp/runs/%s_%d.log'%j,'w').write(t); m=re.search(r"AUTOTEST (.*)",t); return (c,m[1] if m else '', 'SCRIPT ERROR' in t)
R=list(ThreadPoolExecutor(4).map(run,[(c,s) for s in range(seed0,seed0+n) for c in C]))
d={}; reach=[0]*6; die=[0]*6; err=0; win=0; hearts=[]
for c,l,e in R:
    err+=e; w='win=true' in l; win+=w; ch=1
    ent=re.findall(r"(battle|elite|boss)(?::(\w+))? hits=(\d+) kills=\d+ t=(\d+)s",l)
    per={}
    for k,i,h,t in ent:
        d.setdefault((ch,k),[]).append((int(h),int(t))); per[ch]=per.get(ch,0)+int(h)
        if k=='boss': ch+=1
    f=re.search(r'fell@(\d)',l)
    if f: ch=int(f[1])
    for x in range(1,min(ch,4)+1): reach[x]+=1
    if not w: die[min(ch,4)]+=1
print('win',win,'/',len(R),'err',err)
for x in range(1,5): print('ch',x,'到达',reach[x],'倒下',die[x], {k:(len(v),'被弹%.2f'%st.mean(a for a,_ in v),'时长%d'%st.median(b for _,b in v)) for (cc,k),v in sorted(d.items()) if cc==x})

from collections import Counter
print(Counter(m for _,l,_ in R for m in re.findall(r"fell@(\d\.\d+ \w+ hits=\d+)",l)))
