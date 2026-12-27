#!/usr/bin/env python3
"""用波形合成全部音效，输出到 assets/sfx/*.wav。用法: python3 tools/gen_sfx.py"""
import os
import numpy as np
from scipy.io import wavfile
SR = 44100
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sfx")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(5)

def t(d): return np.arange(int(SR * d)) / SR
def env(n, a=0.003, r=0.05):
    e = np.ones(n); na = max(1, int(SR * a)); nr = max(1, min(n - na, int(SR * r)))
    e[:na] = np.linspace(0, 1, na); e[-nr:] = np.linspace(1, 0, nr) ** 2
    return e
def sweep(f0, f1, d, wave="sine"):
    x = t(d); f = f0 * (f1 / f0) ** (x / d); ph = 2 * np.pi * np.cumsum(f) / SR
    s = np.sin(ph)
    return np.sign(s) * 0.6 if wave == "square" else s
def noise(d, lp=None):
    n = rng.uniform(-1, 1, int(SR * d))
    if lp:
        k = max(1, int(SR / lp)); n = np.convolve(n, np.ones(k) / k, mode="same")
    return n
def tone(f, d, wave="sine"): return sweep(f, f, d, wave)
def decay(x, k): return x * np.exp(-np.arange(len(x)) / SR * k)
def cat(*xs): return np.concatenate(xs)
def mix(*xs):
    n = max(len(x) for x in xs); o = np.zeros(n)
    for x in xs: o[:len(x)] += x
    return o
def save(name, x, vol=0.8):
    x = x * env(len(x)); x = x / max(1e-9, np.abs(x).max()) * vol
    wavfile.write(os.path.join(OUT, name + ".wav"), SR, (x * 32767).astype(np.int16))

save("shoot", decay(sweep(1500, 900, 0.035, "square"), 60), 0.35)
save("hit", decay(noise(0.03, 6000), 90), 0.4)
save("kill", mix(decay(noise(0.14, 3000), 22), decay(sweep(700, 180, 0.14), 18) * 0.7), 0.7)
save("bosskill", mix(decay(noise(1.1, 1400), 3.2), decay(sweep(220, 40, 1.1), 3) * 0.9, decay(noise(0.3, 9000), 12) * 0.5), 0.95)
save("graze", decay(tone(2600, 0.04), 70), 0.3)
save("phit", mix(decay(sweep(900, 70, 0.5, "square"), 5), decay(noise(0.5, 2500), 7) * 0.8), 0.9)
save("bomb", mix(sweep(200, 1800, 0.7) * np.linspace(0.3, 1, int(SR * 0.7)), decay(noise(0.9, 5000), 3) * 0.6, cat(np.zeros(int(SR * 0.55)), decay(tone(1760, 0.35), 8))), 0.85)
save("coin", cat(decay(tone(1320, 0.05), 25), decay(tone(1976, 0.09), 22)), 0.4)
save("heal", cat(*[decay(tone(f, 0.09), 14) for f in (660, 880, 1320)]), 0.6)
save("click", decay(tone(880, 0.03, "square"), 70), 0.35)
save("select", cat(decay(tone(660, 0.05, "square"), 25), decay(tone(990, 0.09, "square"), 18)), 0.4)
save("phase", mix(decay(noise(0.35, 12000), 9), cat(np.zeros(int(SR * 0.03)), decay(tone(2093, 0.4), 7) * 0.7), decay(tone(3136, 0.3), 9) * 0.4), 0.8)
save("win", cat(*[decay(mix(tone(f, 0.16), tone(f * 2, 0.16) * 0.3), 9) for f in (523, 659, 784, 1047)]), 0.6)
save("warn", cat(*[cat(decay(tone(740, 0.12, "square"), 6), np.zeros(int(SR * 0.06))) for _ in range(3)]), 0.5)

# ---- v0.72：敌弹、镭射、符卡和各种机制的声音（rng 重新起头，不影响上面那些）
rng = np.random.default_rng(72)
def fm(f, ratio, idx, d, k):   # 金属声：调频，亮度跟着一起衰减
    x = t(d); e = np.exp(-x * k)
    return np.sin(2 * np.pi * f * x + idx * e * np.sin(2 * np.pi * f * ratio * x)) * e
def rise(x, p=1.0): return x * np.linspace(0, 1, len(x)) ** p
def gap(d): return np.zeros(int(SR * d))
def wob(f, dep, rate, d): x = t(d); return np.sin(2 * np.pi * f * x + dep * np.sin(2 * np.pi * rate * x))
def hp(x): return np.convolve(np.diff(x, prepend=x[0]), np.ones(5) / 2.5, mode="same")   # 沙沙声：去掉低的，也削掉最刺耳的
# 敌弹
save("eshot", decay(sweep(2300, 1250, 0.045), 55), 0.3)
save("ebig", mix(decay(sweep(420, 170, 0.12), 24), decay(noise(0.05, 2200), 60) * 0.4), 0.4)
save("eknife", mix(fm(3100, 1.41, 2.2, 0.08, 40), hp(decay(noise(0.03), 90)) * 0.4), 0.3)
save("estar", cat(decay(tone(2350, 0.035), 40), decay(tone(3140, 0.06), 34)), 0.28)
# 镭射：先亮起来，再轰出去
save("charge", mix(rise(sweep(240, 760, 0.42), 1.5), rise(hp(noise(0.42)), 2) * 0.25), 0.4)
save("laser", mix(decay(sweep(1100, 260, 0.34, "square"), 8) * 0.5, decay(wob(180, 3.0, 55, 0.34), 6), decay(hp(noise(0.2)), 14) * 0.5), 0.55)
# 符卡
save("spell", mix(rise(hp(noise(0.3)), 2) * 0.5, cat(gap(0.26), mix(decay(tone(110, 0.5), 7), fm(1568, 1.5, 1.4, 0.5, 6) * 0.5, fm(2349, 1.5, 1.0, 0.5, 7) * 0.35))), 0.75)
save("capture", mix(*[cat(gap(i * 0.055), fm(f, 2.0, 0.7, 0.42, 7)) for i, f in enumerate((1047, 1319, 1568, 2093, 2637))]), 0.6)
save("tick", fm(1760, 2.0, 0.6, 0.06, 45), 0.35)
# 机制
save("thunder", mix(decay(hp(noise(0.07)), 40) * 1.3, decay(noise(0.6, 900), 6), decay(sweep(140, 45, 0.6), 6) * 0.7), 0.75)
save("ice", mix(*[cat(gap(g), fm(f, 1.37, 1.6, 0.16, 24)) for g, f in ((0, 3600), (0.03, 4400), (0.05, 2900), (0.085, 5100), (0.12, 3900))], decay(hp(noise(0.12)), 30) * 0.5), 0.45)
fl = noise(0.55, 1500) * (0.65 + 0.35 * np.sin(2 * np.pi * 17 * t(0.55)))
save("fire", mix(decay(fl, 5), decay(sweep(120, 300, 0.3), 9) * 0.4), 0.6)
save("stop", mix(*[cat(gap(i * 0.13), fm(1250 - i * 230, 1.0, 1.2, 0.1, 34)) for i in range(4)], cat(gap(0.42), decay(sweep(300, 60, 0.4), 8))), 0.6)
save("resume", rise(sweep(140, 900, 0.22), 1.2), 0.4)
save("door", mix(decay(wob(92, 5.0, 11, 0.5), 5) * 0.5, decay(noise(0.4, 700), 7), cat(gap(0.3), decay(tone(98, 0.25), 14))), 0.6)
save("bell", mix(*[fm(f, r, 1.0, 1.6, k) * v for f, r, k, v in ((174, 1.0, 2.0, 1.0), (351, 1.41, 2.8, 0.6), (523, 1.19, 3.8, 0.35), (917, 1.3, 7.0, 0.2))]), 0.75)
save("drum", mix(decay(sweep(190, 62, 0.32), 11), decay(noise(0.05, 3000), 60) * 0.5), 0.75)
save("water", mix(*[cat(gap(g), decay(sweep(f, f * 2.1, 0.09), 22)) for g, f in ((0, 330), (0.06, 520), (0.13, 410))], decay(noise(0.4, 1200), 8) * 0.6), 0.55)
save("smoke", mix(decay(noise(0.22, 1700), 15), decay(sweep(500, 240, 0.12), 20) * 0.4), 0.55)
save("wind", noise(0.6, 1300) * np.sin(np.pi * t(0.6) / 0.6) ** 1.5, 0.5)
save("camera", cat(decay(hp(noise(0.03)), 70), gap(0.05), decay(hp(noise(0.05)), 50)), 0.5)
save("ufo", decay(wob(880, 6.0, 9, 0.6), 3.5), 0.35)
save("train", mix(decay(mix(tone(311, 0.5), tone(370, 0.5), tone(466, 0.5)), 4), decay(noise(0.6, 500), 4)), 0.6)
save("shield", mix(fm(784, 2.0, 0.8, 0.4, 8), cat(gap(0.05), fm(1175, 2.0, 0.6, 0.35, 9))), 0.5)
save("shield_break", mix(*[cat(gap(g), fm(f, 1.6, 2.4, 0.2, 18)) for g, f in ((0, 1900), (0.02, 1400), (0.05, 2500), (0.08, 1100))], decay(noise(0.2, 5000), 18) * 0.6), 0.6)
save("beat", cat(decay(sweep(80, 48, 0.13), 22), gap(0.09), decay(sweep(72, 44, 0.15), 22) * 0.7), 0.7)
# 菜单
save("card", mix(decay(hp(noise(0.07)), 45) * 0.6, cat(gap(0.03), fm(990, 2.0, 0.5, 0.18, 18))), 0.45)
save("deny", cat(decay(tone(233, 0.07, "square"), 18), gap(0.02), decay(tone(196, 0.1, "square"), 16)), 0.35)
save("buy", cat(decay(tone(1568, 0.045), 28), decay(tone(1976, 0.05), 26), decay(tone(2637, 0.14), 16)), 0.45)
save("power", decay(sweep(620, 1240, 0.09), 14), 0.3)
save("full", mix(fm(1319, 1.0, 0.6, 0.35, 8), cat(gap(0.07), fm(1976, 1.0, 0.6, 0.35, 8))), 0.5)
# ---- v0.104：火焰弹、冰晶弹、音符弹、灵弹出手的声音（都很短很轻，满屏时会一直响）
rng = np.random.default_rng(104)
save("efire", mix(decay(noise(0.11, 1900), 30), decay(sweep(520, 210, 0.08), 38) * 0.45), 0.34)
save("eice", mix(fm(3900, 1.37, 1.3, 0.07, 48), cat(gap(0.022), fm(4900, 1.37, 1.0, 0.05, 60) * 0.6)), 0.24)
save("enote", mix(decay(tone(1175, 0.13), 30), decay(tone(2350, 0.13), 42) * 0.35, decay(noise(0.012, 4000), 200) * 0.3), 0.3)
save("esoul", decay(wob(560, 1.6, 21, 0.12), 24) * np.linspace(0.5, 1, int(SR * 0.12)), 0.3)
print("sfx ok")
