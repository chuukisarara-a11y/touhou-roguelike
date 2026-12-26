#!/usr/bin/env python3
"""生成全部美术（2 倍像素密度）：角色、立绘、敌人、子弹、图标、背景、事件插画、应用图标。
游戏逻辑坐标 1 单位 = 这里的 2 像素；游戏加载贴图时按一半尺寸显示。
用法: python3 tools/gen_art.py   （输出到 assets/sprites/ 与 assets/icon.png）"""
import os, random, math
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.join(os.path.dirname(__file__), "..")
OUT = os.path.join(ROOT, "assets", "sprites")
os.makedirs(OUT, exist_ok=True)
S = 2                           # 像素密度
K = (38, 26, 52, 255)           # 描边色
SKIN = (255, 228, 205, 255)
SKIN_D = (236, 184, 164, 255)
RED = (222, 60, 70); WHITE = (252, 250, 244); BLUE = (84, 132, 232); YEL = (252, 212, 84)

def rgba(c):
    return (c[0], c[1], c[2], c[3] if len(c) > 3 else 255)
def dark(c, k=0.7):
    return (int(c[0] * k), int(c[1] * k * 0.96), int(min(255, c[2] * k * 1.06)), 255)
def light(c, k=0.35):
    return (int(c[0] + (255 - c[0]) * k), int(c[1] + (255 - c[1]) * k), int(c[2] + (255 - c[2]) * k), 255)

class Dr:
    """按比例 k 作画的画布：坐标用设计单位，实际像素 = 单位 × k。"""
    def __init__(s, w, h, k, oy=0):
        s.k = k; s.oy = oy; s.w = w; s.h = h
        s.im = Image.new("RGBA", (int(round(w * k)), int(round(h * k))), (0, 0, 0, 0))
        s.d = ImageDraw.Draw(s.im)
    def _p(s, x, y):
        return (x * s.k, (y + s.oy) * s.k)
    def ell(s, cx, cy, rx, ry, c):
        x0, y0 = s._p(cx - rx, cy - ry); x1, y1 = s._p(cx + rx, cy + ry)
        s.d.ellipse([x0, y0, max(x0, x1 - 1), max(y0, y1 - 1)], fill=rgba(c))
    def poly(s, pts, c):
        s.d.polygon([s._p(x, y) for x, y in pts], fill=rgba(c))
    def rect(s, x0, y0, x1, y1, c):
        a = s._p(x0, y0); b = s._p(x1, y1)
        s.d.rectangle([a[0], a[1], max(a[0], b[0] - 1), max(a[1], b[1] - 1)], fill=rgba(c))
    def line(s, pts, c, w=1.0):
        s.d.line([s._p(x, y) for x, y in pts], fill=rgba(c), width=max(1, int(round(w * s.k))), joint="curve")
    def px(s, x, y, c):
        s.rect(x, y, x + 1, y + 1, c)
    def paste(s, im, x, y):
        s.im.alpha_composite(im, (int(round(x * s.k)), int(round((y + s.oy) * s.k))))
        s.d = ImageDraw.Draw(s.im)
    def save(s, name):
        s.im.save(os.path.join(OUT, name + ".png"))
        return s.im

def outlined(im, t=1, color=K):
    a = im.split()[3].point(lambda v: 255 if v > 150 else 0)
    big = a.filter(ImageFilter.MaxFilter(2 * t + 1))
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    edge = Image.new("RGBA", im.size, color)
    out.paste(edge, (0, 0), big)
    out.alpha_composite(im)
    return out

def mir(pts, m):
    return pts if m == 1 else [(48 - x, y) for x, y in pts]
def mx(x, m):
    return x if m == 1 else 48 - x

# ------------------------------------------------------------------ Q版角色（参数化，可任意放大成立绘）
BANGS = {
    1: [(11, 18, (13, 24.5)), (17, 25, (20.5, 23.5)), (24, 31, (27.5, 23)), (30, 37, (35, 24.5))],
    2: [(11, 20, (14, 24)), (20, 28, (24, 22.5)), (28, 37, (34, 24))],
    3: [(11, 17, (12.5, 25)), (16, 24, (21, 22.5)), (23, 32, (26, 23.5)), (31, 37, (35.5, 25))],
}

def draw_char(sp, k, frame=0):
    d = Dr(48, 76, k, oy=13)
    H = sp["hair"]; Hd = dark(H, 0.74); Hl = light(H, 0.4)
    dress = sp["dress"]; top = sp.get("top", dress); slv = sp.get("sleeve", top)
    trim = sp.get("trim", WHITE); eye = sp["eye"]; shoe = sp.get("shoe", (120, 56, 60))
    for fn in sp.get("back", []):
        fn(d, frame)
    style = sp.get("style", "short")
    if style == "long":
        d.poly([(9, 20), (39, 20), (42.5, 45), (36, 49), (12, 49), (5.5, 45)], Hd)
    elif style == "verylong":
        d.poly([(9, 20), (39, 20), (44, 54), (37, 59), (11, 59), (4, 54)], Hd)
    elif style == "bob":
        d.ell(24, 25, 17, 13.5, Hd)
    if not sp.get("robe"):
        d.rect(19, 54, 22.6, 60, SKIN); d.rect(25.4, 54, 29, 60, SKIN)
        d.rect(21.6, 54, 22.6, 60, SKIN_D); d.rect(28, 54, 29, 60, SKIN_D)
    d.ell(20.3, 61, 3.7, 2.4, shoe); d.ell(27.7, 61, 3.7, 2.4, shoe)
    if sp.get("robe"):
        d.poly([(16, 43), (32, 43), (35.5, 60), (12.5, 60)], dress)
        d.poly([(28, 43), (32, 43), (35.5, 60), (30.5, 60)], dark(dress, 0.8))
        d.line([(24, 44), (24, 60)], dark(dress, 0.7), 0.7)
    else:
        d.poly([(16, 43), (32, 43), (39.5, 56), (8.5, 56)], dress)
        d.poly([(28, 43), (32, 43), (39.5, 56), (32.5, 56)], dark(dress, 0.82))
        for x in (15.5, 21.5, 27):
            d.line([(x + (x - 24) * 0.1, 46.5), (x + (x - 24) * 0.42, 53.2)], dark(dress, 0.8), 0.55)
        d.poly([(9.4, 53.8), (38.6, 53.8), (39.5, 56), (8.5, 56)], trim)
    d.poly([(17, 35), (31, 35), (32.6, 44.5), (15.4, 44.5)], top)
    d.poly([(28, 35), (31, 35), (32.6, 44.5), (29.6, 44.5)], dark(top, 0.82))
    for m in (1, -1):
        if sp.get("arms_out"):
            d.poly(mir([(17.5, 35.5), (3.5, 34.8), (3.5, 41), (17.5, 43)], m), slv)
            d.ell(mx(2.6, m), 38, 2.5, 2.7, SKIN)
        else:
            d.poly(mir([(17.2, 35.6), (12, 37.6), (8.4, 46.8), (13.6, 48.6), (17.6, 43)], m), slv)
            d.poly(mir([(10.2, 45), (8.4, 46.8), (13.6, 48.6), (14.6, 46.4)], m), dark(slv, 0.86))
            d.ell(mx(10.7, m), 49.6, 2.5, 2.5, SKIN)
    d.rect(22, 32, 26, 36, SKIN_D)
    for fn in sp.get("mid", []):
        fn(d, frame)
    d.ell(24, 20, 15.6, 14.2, H)
    d.poly([(9, 22), (12, 30), (15, 33), (9.5, 31)], Hd); d.poly([(39, 22), (36, 30), (33, 33), (38.5, 31)], Hd)
    d.ell(24, 24, 12, 10.4, SKIN)
    d.ell(24, 32.6, 6, 1.6, SKIN)
    d.ell(24, 13.2, 13.6, 6.6, H)
    for x0, x1, tip in BANGS[sp.get("bangs", 1)]:
        d.poly([(x0, 13.5), (x1, 13.5), tip], H)
    for m in (1, -1):
        d.poly(mir([(8.6, 17), (13.2, 16.5), (12.4, 31.5), (9.6, 30.5)], m), H)
    d.line([(13, 12.5), (17.5, 9.3), (25, 7.8)], Hl, 1.1)
    if k >= 3:   # 立绘细节：发丝
        for pts in ([(15, 9), (13.5, 16)], [(21, 7), (19.5, 15)], [(30, 7.5), (32, 15)], [(35, 11), (36.5, 18)]):
            d.line(pts, Hd, 0.4)
    for cx in (18, 30):
        d.ell(cx, 25.2, 3.0, 4.0, dark(eye, 0.42))
        d.ell(cx, 25.9, 2.3, 3.1, eye)
        d.ell(cx, 27.3, 1.7, 1.4, light(eye, 0.5))
        d.ell(cx - 1.0, 23.7, 1.05, 1.15, WHITE)
        if k >= 3:
            d.ell(cx + 1.1, 27.6, 0.5, 0.5, WHITE)
        d.line([(cx - 3.3, 21.8), (cx + 3.3, 21.6)], K, 0.8)
    for m in (1, -1):
        d.ell(mx(13.6, m), 29.2, 2.3, 1.15, (255, 176, 176, 255))
    d.line([(22.8, 30.8), (24, 31.5), (25.2, 30.8)], (196, 104, 104), 0.6)
    for fn in sp.get("front", []):
        fn(d, frame)
    return outlined(d.im, max(1, int(round(k * 0.55))))

def f_apron(d, fr):
    d.poly([(19.5, 42), (28.5, 42), (31, 54), (17, 54)], WHITE)
    d.line([(17.6, 52.6), (30.4, 52.6)], (214, 214, 230), 0.5)
def f_band(d, fr):
    d.poly([(12.5, 9.5), (35.5, 9.5), (33.5, 5.6), (14.5, 5.6)], WHITE)
    for x in (16, 20, 24, 28, 32):
        d.ell(x, 5.6, 2, 1.6, WHITE)
def f_ears(tall=1.0, c=WHITE):
    def f(d, fr):
        for m in (1, -1):
            d.ell(mx(17.5, m), 2 - 5 * tall, 2.9, 8.5 * tall, c)
            d.ell(mx(17.5, m), 2 - 5 * tall, 1.2, 6.2 * tall, (255, 186, 196))
    return f
def f_beret(c):
    def f(d, fr):
        d.ell(24, 6.4, 14, 5.6, c); d.ell(27, 7.4, 9, 3.4, dark(c, 0.84))
        d.ell(24, 6, 2.3, 2.3, YEL)
    return f
def f_mobcap(c):
    def f(d, fr):
        d.ell(24, 5.2, 14.5, 7.2, c); d.poly([(9.8, 8.6), (38.2, 8.6), (38.2, 11.2), (9.8, 11.2)], dark(c, 0.86))
        d.ell(24, 4.4, 2.4, 2.4, YEL); d.ell(25, 3.8, 1.9, 1.9, c)
    return f
def f_braids(H, ribbon):
    def f(d, fr):
        for m in (1, -1):
            d.poly(mir([(9, 24), (12.6, 24), (12.2, 37), (9.6, 37)], m), H)
            d.ell(mx(10.9, m), 30.5, 2, 1.6, ribbon)
    return f
def f_hime(H):
    def f(d, fr):
        d.poly([(11.6, 13), (36.4, 13), (36.4, 21.4), (11.6, 21.4)], H)
        for m in (1, -1):
            d.poly(mir([(8.6, 17), (13.6, 17), (13.6, 33), (9.2, 33)], m), H)
    return f
def f_witch_hat(d, fr):
    c = (40, 36, 54)
    d.ell(24, 9.5, 19, 4.6, c)
    d.poly([(13, 9), (35, 9), (31, -1), (27.5, -9), (22, -11.5), (18, -3)], c)
    d.poly([(27, 9), (35, 9), (31, -1), (27.5, -9), (26, -6)], dark(c, 0.75))
    d.poly([(13.6, 7.4), (34.4, 7.4), (33.6, 4.4), (14.6, 4.4)], WHITE)
    d.poly([(30, 4.2), (36.5, 1.5), (36, 8.5)], WHITE)
def f_headband(c):
    def f(d, fr):
        d.poly([(11.5, 10.6), (36.5, 10.6), (35.8, 7.4), (12.2, 7.4)], c)
        d.poly([(33, 7), (38, 3.5), (38.5, 9.5)], c)
    return f
def f_capelet(c):
    def f(d, fr):
        d.poly([(15, 34.6), (33, 34.6), (36.5, 41), (11.5, 41)], c)
        d.poly([(22.5, 36), (25.5, 36), (24, 41.5)], (220, 60, 80))
    return f
def f_bow(c, y=0):
    def f(d, fr):
        for m in (1, -1):
            d.poly(mir([(23, 5 + y), (8.5, -3 + y), (5.5, 9.5 + y), (21, 10 + y)], m), c)
            d.poly(mir([(20.5, 6 + y), (10.5, 1.2 + y), (9.5, 8.2 + y)], m), dark(c, 0.76))
        d.ell(24, 7 + y, 3.4, 3.6, c); d.ell(24.6, 7.6 + y, 1.6, 1.8, dark(c, 0.8))
    return f
def f_tubes(d, fr):
    for m in (1, -1):
        d.poly(mir([(7.4, 21), (12.2, 21), (12.2, 36), (7.4, 36)], m), RED)
        d.poly(mir([(7.4, 24.5), (12.2, 24.5), (12.2, 26.6), (7.4, 26.6)], m), WHITE)
        d.poly(mir([(7.4, 30.5), (12.2, 30.5), (12.2, 32.6), (7.4, 32.6)], m), WHITE)
def f_collar(c):
    def f(d, fr):
        d.poly([(18.4, 35), (29.6, 35), (24, 39.2)], WHITE)
        d.poly([(22.2, 36.6), (25.8, 36.6), (24, 42.4)], c)
    return f
def f_cuffs(c):
    def f(d, fr):
        for m in (1, -1):
            d.line(mir([(9.0, 46.2), (13.8, 47.9)], m), c, 1.0)
    return f
def f_wings(c, big=False):
    def f(d, fr):
        for m in (1, -1):
            d.ell(mx(5.5 if big else 7.5, m), 34 + fr * 1.6, 10 if big else 8.2, 7 - fr * 1.6, c + (225,))
            d.ell(mx(8.5, m), 44.5 - fr, 6.4, 4.2, tuple(dark(c, 0.9)[:3]) + (225,))
            d.line([(mx(13, m), 37), (mx(3 if big else 5, m), 32 + fr * 1.6)], WHITE, 0.4)
    return f
def f_ice(d, fr):
    for m in (1, -1):
        for i, (x, y) in enumerate(((5.4, 27), (1.9, 37.5), (6.2, 47.5))):
            yy = y + (fr * 1.2 if i == 1 else -fr * 0.6)
            x = mx(x, m)
            d.poly([(x, yy - 6.4), (x + 3.3, yy), (x, yy + 6.4), (x - 3.3, yy)], (150, 226, 255))
            d.poly([(x, yy - 3.8), (x + 1.5, yy), (x, yy + 3.8), (x - 1.5, yy)], (238, 252, 255))
def f_ribbon(c):
    def f(d, fr):
        d.poly([(33, 3.5), (41.5, 0.5), (42.5, 9.5), (35, 10.5)], c); d.ell(35.2, 7, 2, 2, dark(c, 0.78))
    return f
def f_ponytail_b(H):
    def f(d, fr):
        d.ell(4.8, 17, 5.2, 8.4, dark(H, 0.8))
    return f
def f_dot(x, y, r, c):
    def f(d, fr):
        d.ell(x, y, r, r, c)
    return f
def f_cap(c):
    def f(d, fr):
        d.poly([(10.5, 9.5), (37.5, 9.5), (34.5, -0.5), (13.5, -0.5)], c)
        d.poly([(30, -0.5), (34.5, -0.5), (37.5, 9.5), (33, 9.5)], dark(c, 0.82))
        d.poly([(7.5, 9), (40.5, 9), (40.5, 12.4), (7.5, 12.4)], dark(c, 0.72))
    return f
def f_twin(H):
    def f(d, fr):
        for m in (1, -1):
            d.ell(mx(5.6, m), 28, 4.8, 7.8, dark(H, 0.82))
    return f
def f_glasses(d, fr):
    g = (84, 84, 112)
    for cx in (18, 30):
        d.line([(cx - 3.8, 21.4), (cx + 3.8, 21.4), (cx + 3.8, 29.4), (cx - 3.8, 29.4), (cx - 3.8, 21.4)], g, 0.6)
    d.line([(21.8, 24.4), (26.2, 24.4)], g, 0.6)
def f_flower(d, fr):
    for i in range(8):
        a = i / 8 * math.tau
        d.ell(24 + math.cos(a) * 5, 3 + math.sin(a) * 3.2, 2.6, 2.0, YEL)
    d.ell(24, 3, 3.2, 2.4, (158, 96, 48))

def f_batwings(c, big=True):
    """蝙蝠翅膀：骨架 + 三片翼膜"""
    def f(d, fr):
        up = -fr * 1.6
        for m in (1, -1):
            d.poly(mir([(18, 38), (8, 27 + up), (-0.5, 21 + up), (0.4, 32 + up), (-0.2, 42 + up), (4.6, 38.5 + up), (6.4, 46), (10.6, 41), (15, 46)], m), c)
            d.poly(mir([(18, 38), (8, 27 + up), (4.6, 38.5 + up), (6.4, 46), (10.6, 41), (15, 46)], m), dark(c, 0.8))
            d.line(mir([(18, 38), (8, 27 + up), (-0.3, 21.4 + up)], m), light(c, 0.3), 0.9)
            d.line(mir([(8.4, 27.6 + up), (5, 38 + up)], m), light(c, 0.2), 0.5)
            d.line(mir([(9, 28.6 + up), (10.6, 40.6)], m), light(c, 0.2), 0.5)
    return f
def f_flanwings(d, fr):
    """芙兰朵露的翅膀：枯枝上挂着七色水晶"""
    cols = [(120, 220, 255), (90, 130, 250), (180, 100, 240), (250, 110, 170), (250, 160, 70), (250, 230, 100), (130, 230, 120)]
    for m in (1, -1):
        d.line(mir([(18, 38), (9, 29), (-0.5, 24)], m), (70, 50, 60), 1.3)
        for i in range(5):
            t = i / 4.0
            x = 13.5 - 14 * t; y = 33.5 - 9.5 * t + 5.2
            c = cols[(i + (0 if m == 1 else 2)) % 7]
            d.line(mir([(x, y - 5), (x, y - 2)], m), (70, 50, 60), 0.6)
            d.poly(mir([(x, y - 3.2), (x + 2.1, y + 1), (x, y + 5.6), (x - 2.1, y + 1)], m), c)
            d.poly(mir([(x - 0.2, y - 1.6), (x + 0.8, y + 1), (x - 0.2, y + 2.6)], m), light(c, 0.65))
def f_sidetail(H):
    def f(d, fr):
        d.poly([(37, 9), (44.5, 14), (45.5, 27), (41, 31), (38.5, 20)], H)
        d.poly([(41, 13), (44.5, 14), (45.5, 27), (43, 29)], dark(H, 0.8))
        d.ell(38, 10, 2.2, 2.2, RED)
    return f
def f_headwings(c):
    def f(d, fr):
        for m in (1, -1):
            d.poly(mir([(12, 11), (4.5, 3), (1.5, 8), (3.5, 9.5), (3, 13), (6, 13), (7.5, 16)], m), c)
            d.line(mir([(12, 11), (4.5, 3.4)], m), light(c, 0.3), 0.6)
    return f
def f_capribbon(c):
    """帽子上的一圈缎带和蝴蝶结"""
    def f(d, fr):
        d.poly([(9.8, 8.8), (38.2, 8.8), (38.2, 10.8), (9.8, 10.8)], c)
        d.poly([(33, 9.6), (40.5, 3.6), (41.5, 9.2)], c); d.poly([(33, 9.8), (41.5, 10.6), (38.5, 15.4)], dark(c, 0.8))
        d.ell(34, 9.8, 1.8, 1.8, dark(c, 0.85))
    return f
def f_brooch(d, fr):
    d.ell(24, 38.2, 2.1, 2.1, (250, 232, 170)); d.ell(24, 38.2, 1.4, 1.4, RED)
def f_sash(c):
    def f(d, fr):
        d.poly([(15.6, 42.4), (32.4, 42.4), (32.8, 45), (15.2, 45)], c)
        d.poly([(30, 43), (37, 40.5), (37.5, 46.5)], c); d.poly([(30.5, 44.5), (36, 51), (32.5, 52)], dark(c, 0.85))
    return f

def f_ofuda_bows(d, fr):
    """妹红：白底红字的大蝴蝶结和发梢小结"""
    for m in (1, -1):
        d.poly(mir([(24, 7), (11.5, -4), (9, 5), (13, 9.5)], m), WHITE)
        d.poly(mir([(20, 4.6), (12.6, -1.6), (11.4, 3.6)], m), (222, 214, 220))
        d.line(mir([(13.6, 1.2), (16.8, 3.8)], m), RED, 0.9)
        d.line(mir([(12.4, 5.2), (15.6, 6.4)], m), RED, 0.7)
        d.poly(mir([(6.4, 46), (3.4, 49), (6.4, 50), (9.4, 53), (9.6, 48)], m), WHITE)
        d.line(mir([(5.6, 48.2), (8.2, 50.2)], m), RED, 0.6)
    d.ell(24, 6.4, 2.8, 2.6, WHITE); d.ell(24, 6.6, 1.3, 1.2, RED)
def f_overalls(c):
    """背带裤"""
    def f(d, fr):
        d.poly([(16.6, 43.2), (31.4, 43.2), (34.4, 58), (25.2, 58), (24, 50), (22.8, 58), (13.6, 58)], c)
        d.poly([(28.6, 43.2), (31.4, 43.2), (34.4, 58), (30.8, 58)], dark(c, 0.82))
        for m in (1, -1):
            d.line(mir([(18, 43.4), (18.6, 35.4)], m), dark(c, 0.9), 1.2)
        for x, y in ((17.4, 49), (30.4, 52)):
            d.rect(x - 1.3, y - 1.7, x + 1.3, y + 1.7, WHITE); d.line([(x, y - 1), (x, y + 1)], RED, 0.5)
    return f
def f_keine_hat(d, fr):
    c = (70, 84, 150)
    d.poly([(13.5, 9), (34.5, 9), (33, 5), (15, 5)], c); d.poly([(16.5, 5.4), (31.5, 5.4), (30.4, 1.6), (17.6, 1.6)], light(c, 0.12))
    d.poly([(19.6, 1.8), (28.4, 1.8), (27.6, -5), (24, -7.4), (20.4, -5)], c); d.poly([(25.6, 1.8), (28.4, 1.8), (27.6, -5), (25.6, -6.2)], dark(c, 0.8))
    d.poly([(22, 0.6), (26, 0.6), (24, -4)], RED); d.line([(14, 8.6), (34, 8.6)], WHITE, 0.6)
def f_horns(c):
    def f(d, fr):
        for m in (1, -1):
            d.poly(mir([(14.5, 8), (9.5, 4), (7.8, -4), (11, -1), (15, 3), (18, 6.4)], m), c)
            d.poly(mir([(9.5, 4), (7.8, -4), (9.6, -1.6), (11, 3)], m), dark(c, 0.84))
        d.ell(9.2, -1.4, 1.7, 1.4, RED)
    return f
def f_suika_horns(d, fr):
    """萃香：头两侧又长又弯的角，左边系着紫色蝴蝶结，头顶一个小红结"""
    c = (206, 164, 124)
    for m in (1, -1):
        d.poly(mir([(15, 9), (8, 8), (3, 3), (1.6, -7), (5.4, -1), (10, 3), (17, 5)], m), c); d.poly(mir([(8, 8), (3, 3), (1.6, -7), (3.6, 0), (9, 5.6)], m), dark(c, 0.82))
        for (x0, y0, x1, y1) in ((10.6, 8, 12, 4), (6.4, 6.4, 8.6, 2), (3.6, 2.6, 6, -0.4)): d.line(mir([(x0, y0), (x1, y1)], m), dark(c, 0.7), 0.7)
    d.poly([(7, 4.6), (2, 1.4), (1.4, 7.4)], (150, 90, 200)); d.poly([(7, 4.6), (12, 1.4), (12.4, 7.4)], (150, 90, 200)); d.ell(7, 4.6, 1.4, 1.4, (200, 150, 240))
    d.poly([(24, 3.4), (17.4, -0.6), (17, 6.4)], RED); d.poly([(24, 3.4), (30.6, -0.6), (31, 6.4)], RED); d.ell(24, 3.4, 1.7, 1.7, dark(RED, 0.75))
def f_gourd(d, fr):
    """腰间的伊吹瓢和锁链"""
    c = (150, 84, 170)
    for i in range(5): d.ell(33 + i * 1.7, 44 + i * 0.7, 1.1, 0.9, (190, 196, 210))
    d.ell(42, 52, 5.2, 5.4, c); d.ell(42, 44.4, 3.4, 3.4, c); d.ell(40.4, 50, 1.6, 2, light(c, 0.4)); d.rect(41, 39.6, 43, 41.8, (224, 190, 120)); d.line([(38.8, 47.4), (45.2, 47.4)], RED, 1.3)
def f_feather_ears(c):
    def f(d, fr):
        for m in (1, -1):
            d.poly(mir([(12.5, 17), (4.5, 9), (2, 13), (4.6, 14.4), (2.4, 17.6), (6, 18), (5.4, 21.6), (11.5, 21)], m), c)
            d.line(mir([(12, 17.6), (4.6, 12)], m), light(c, 0.5), 0.7)
    return f
def f_cat_ears(c):
    def f(d, fr):
        for m in (1, -1):
            d.poly(mir([(11, 12), (9.4, 0), (20, 6)], m), c); d.poly(mir([(12.2, 9.4), (11.4, 3), (17, 6.2)], m), (250, 180, 180))
    return f
def f_two_tails(c):
    def f(d, fr):
        for x, y in ((40, 40), (44.4, 47)):
            d.line([(30, 50), (36, 52), (x, y + 6), (x + 0.6, y)], c, 2.4); d.ell(x + 0.6, y, 1.6, 1.8, WHITE)
    return f
def f_ghosthat(d, fr):
    """幽幽子的帽子：带漩涡纹的三角幡"""
    c = (150, 190, 236)
    d.ell(24, 5.6, 14.6, 7, c); d.poly([(9.8, 8.8), (38.2, 8.8), (38.2, 11), (9.8, 11)], WHITE)
    d.poly([(19, 9.4), (29, 9.4), (24, -2.4)], WHITE); d.ell(24, 5.8, 2.2, 2.2, RED); d.ell(24, 5.8, 1.1, 1.1, WHITE)
def f_halfghost(d, fr):
    d.ell(42, 14, 5.2, 5.2, (238, 246, 255, 235)); d.poly([(37.4, 16), (46.4, 17), (44, 24), (47.4, 30), (40.4, 24.4)], (238, 246, 255, 225))
def f_swords(d, fr):
    d.line([(7, 30), (36, 52)], (60, 50, 60), 2.0); d.line([(5, 28.6), (9.6, 32)], (214, 180, 90), 2.2); d.line([(3, 27), (6, 29.2)], (120, 40, 50), 1.8)
    d.line([(35, 51.2), (40.6, 55.4)], (60, 50, 60), 1.5)
def f_ballcap(c):
    def f(d, fr):
        d.ell(24, 5.4, 9.6, 4.6, c); d.poly([(14.6, 5.6), (33.4, 5.6), (32.4, 8.4), (15.6, 8.4)], dark(c, 0.85)); d.ell(24, 1.6, 1.5, 1.3, dark(c, 0.8))
    return f
def f_fedora(d, fr):
    """莲子：黑色软呢帽 + 白缎带"""
    c = (50, 46, 60)
    d.poly([(5.5, 11), (42.5, 11), (38, 7), (10, 7)], c); d.poly([(5.5, 11), (42.5, 11), (40, 12.4), (8, 12.4)], dark(c, 0.7))
    d.poly([(13, 8), (35, 8), (33, -3), (27, -4.6), (24, -3), (20, -4.6), (15, -3)], c); d.poly([(28, 8), (35, 8), (33, -3), (28, -4)], dark(c, 0.8))
    d.poly([(13.2, 8), (34.8, 8), (34.2, 4.6), (13.8, 4.6)], WHITE); d.line([(17, -1.6), (20, -2.8)], light(c, 0.3), 0.9)
def f_tie(c):
    def f(d, fr):
        d.poly([(22.8, 35), (25.2, 35), (25.6, 41), (24, 43), (22.4, 41)], c); d.ell(24, 35, 1.5, 1.2, dark(c, 0.85))
    return f
def f_cape(d, fr):
    """堇子：黑色斗篷，里面是符文一样的花纹"""
    c = (56, 46, 74)
    for m in (1, -1):
        d.poly(mir([(18, 33), (8, 37), (3.5, 56), (15, 55)], m), c); d.poly(mir([(17, 36), (10, 40), (8, 54), (14, 53)], m), (168, 70, 150))
        d.line(mir([(11, 43), (14, 45)], m), YEL, 0.6); d.line(mir([(10, 48), (13, 50)], m), YEL, 0.6)
def f_widehat(c, band):
    def f(d, fr):
        d.poly([(6, 11), (42, 11), (37, 7), (11, 7)], c); d.poly([(13, 8), (35, 8), (32, -3), (16, -3)], c); d.poly([(28, 8), (35, 8), (32, -3), (28, -3)], dark(c, 0.8))
        d.poly([(13.4, 8), (34.6, 8), (34, 5), (14, 5)], band)
    return f
def f_frogsnake(d, fr):
    """早苗：青蛙发饰和缠着头发的白蛇"""
    d.ell(35, 9.4, 3.6, 3, (120, 200, 110)); d.ell(33, 6.8, 1.4, 1.4, WHITE); d.ell(37, 6.8, 1.4, 1.4, WHITE); d.ell(33.1, 6.8, 0.6, 0.6, (30, 30, 40)); d.ell(36.9, 6.8, 0.6, 0.6, (30, 30, 40))
    for y in (32, 36, 40):
        d.line([(7.4, y), (12.4, y - 2)], WHITE, 1.5)
    d.ell(9.4, 29.4, 1.9, 1.5, WHITE); d.ell(9, 29.2, 0.5, 0.5, RED)
def f_froghat(d, fr):
    """诹访子：顶上长着两只眼睛的大斗笠"""
    c = (222, 198, 132)
    d.poly([(3, 11.6), (45, 11.6), (37, 6.4), (11, 6.4)], c); d.poly([(3, 11.6), (45, 11.6), (42, 13), (6, 13)], dark(c, 0.75))
    d.ell(24, 4, 12, 7, c); d.ell(28, 5, 7, 5, dark(c, 0.92)); d.poly([(12, 7.6), (36, 7.6), (36.6, 9.4), (11.4, 9.4)], (110, 74, 140))
    for x in (17.4, 30.6):
        d.ell(x, -2.6, 3.8, 3.6, c); d.ell(x, -2.8, 2.9, 2.8, WHITE); d.ell(x + 0.3, -2.4, 1.2, 1.5, (40, 32, 40))
def f_judgehat(d, fr):
    """映姬：高高的阎魔帽，正中一块金色徽章，两边垂着红白缎带"""
    c = (48, 62, 128)
    for m in (1, -1):
        d.poly(mir([(8.6, 10), (12, 9.4), (12.6, 25), (8, 24)], m), WHITE); d.poly(mir([(8.6, 12), (12, 11.6), (12.1, 14), (8.5, 14.4)], m), RED); d.poly(mir([(8.4, 18), (12.2, 17.8), (12.3, 20.2), (8.3, 20.4)], m), RED)
    d.poly([(10, 9.8), (38, 9.8), (40, -1), (24, -7.4), (8, -1)], c); d.poly([(26, 9.8), (38, 9.8), (40, -1), (30, -5)], dark(c, 0.8)); d.poly([(9.6, 10.8), (38.4, 10.8), (38, 7.4), (10, 7.4)], (240, 206, 110))
    d.poly([(24, -4.6), (28.4, 0.6), (24, 5.8), (19.6, 0.6)], (240, 206, 110)); d.poly([(24, -2.4), (26.4, 0.6), (24, 3.6), (21.6, 0.6)], RED); d.line([(9, -1), (24, -7)], light(c, 0.35), 0.8)
def f_judgerod(d, fr):
    """悔悟棒"""
    d.poly([(37.4, 26), (42.6, 25), (43.6, 47), (39.4, 47.6)], (232, 214, 170)); d.poly([(40.6, 25.4), (42.6, 25), (43.6, 47), (41.6, 47.3)], (196, 172, 124))
    for y in (29, 32.4, 35.8, 39.2): d.line([(39.4, y), (41.6, y - 0.3)], (60, 40, 50), 0.9)
    d.ell(41.4, 44.6, 2.2, 2, SKIN)
def f_thirdeye(d, fr):
    """觉：胸前的第三只眼，管子连到发箍和袖口"""
    c = (214, 60, 90)
    d.line([(24, 45), (14, 42), (9, 32), (12, 22), (11, 13)], (240, 206, 90), 1); d.line([(24, 45), (34, 42), (39, 32), (36, 22), (37, 13)], (240, 206, 90), 1); d.line([(24, 47), (17, 51), (14, 57)], c, 0.9); d.line([(24, 47), (31, 51), (34, 57)], c, 0.9)
    d.ell(24, 45.4, 5.2, 4.8, dark(c, 0.8)); d.ell(24, 45.2, 4.5, 4.1, c); d.ell(24, 45.4, 3.2, 2.4, WHITE); d.ell(24, 45.4, 1.5, 1.9, (150, 30, 70)); d.ell(23.5, 44.7, 0.5, 0.5, WHITE)
    for m in (1, -1): d.poly(mir([(11, 11), (8.8, 13.4), (11, 16.4), (13.4, 13.4)], m), c)
    d.line([(12, 9.4), (17, 6.2), (24, 5), (31, 6.2), (36, 9.4)], (52, 44, 60), 1.4)
def f_mouse(d, fr):
    """娜兹玲：圆圆的老鼠耳朵，手里两根寻龙尺"""
    c = (120, 124, 140)
    for m in (1, -1):
        d.ell(mx(10.6, m), 4.6, 6.2, 6.2, c); d.ell(mx(10.6, m), 4.8, 4, 4, (246, 196, 200)); d.line(mir([(7, 48), (2, 43), (2, 30)], m), (150, 160, 180), 1.4); d.line(mir([(2, 31), (7, 31)], m), (150, 160, 180), 1.2)
def f_seija(d, fr):
    """正邪：小角，黑发里挑染着白和红"""
    for m in (1, -1): d.poly(mir([(15, 4.4), (12.4, -3.4), (18.6, 2)], m), (236, 214, 180))
    d.poly([(20, 2.6), (24, 1.8), (22.6, 14), (20.4, 12)], WHITE); d.poly([(25.4, 2), (28.4, 3), (28, 13), (26, 14)], (222, 50, 60))
def f_finears(d, fr):
    """若鹭姬：鱼鳍一样的耳朵"""
    for m in (1, -1):
        d.poly(mir([(10, 19), (1.6, 13), (3.4, 19), (0.8, 23), (4, 26), (10, 27)], m), (150, 214, 236)); d.line(mir([(9, 21), (2.6, 15)], m), (96, 160, 206), 0.6); d.line(mir([(9, 23), (2.4, 23)], m), (96, 160, 206), 0.6)
def f_drills(H):
    def f(d, fr):   # 两侧的卷发
        for m in (1, -1):
            for i in range(5): d.ell(mx(8.4 - (i % 2) * 1.2, m), 31 + i * 3.4, 3.6 - i * 0.4, 2.3, H if i % 2 else dark(H, 0.84))
    return f
def f_fishtail(d, fr):
    """若鹭姬：裙子下面是鱼尾"""
    c = (110, 170, 226)
    d.poly([(17, 52), (31, 52), (28, 59), (20, 59)], c); d.poly([(20, 58), (28, 58), (36, 63), (26, 61), (24, 62.6), (22, 61), (12, 63)], light(c, 0.3))
    for x, y in ((20, 54), (24, 54), (28, 54), (22, 56.6), (26, 56.6)): d.ell(x, y, 1.6, 1, light(c, 0.25))
def f_kasa(d, fr):
    """成美：地藏的斗笠"""
    c = (206, 174, 110)
    d.poly([(1, 11.4), (47, 11.4), (24, -6)], c); d.poly([(24, 11.4), (47, 11.4), (24, -6)], dark(c, 0.86)); d.poly([(1, 11.4), (47, 11.4), (42, 13.4), (6, 13.4)], dark(c, 0.66))
    for x in (10, 17, 31, 38): d.line([(24, -5), (x, 11)], dark(c, 0.76), 0.5)
def f_bow2(c):
    def f(d, fr):   # 头顶偏一边的蝴蝶结
        for m in (-1, 1): d.poly([(31, 9.4), (31 + 7.6 * m, 4.4), (31 + 7.6 * m, 13.4)], c)
        d.ell(31, 9.2, 2, 2, dark(c, 0.75))
    return f
def f_scarf(c):
    def f(d, fr):
        d.poly([(14, 33.6), (34, 33.6), (35, 38.4), (13, 38.4)], c); d.poly([(28, 37), (33, 37), (34, 50), (29.6, 50)], dark(c, 0.86)); d.line([(15, 36), (33, 36)], light(c, 0.3), 0.6)
    return f
def f_parasol(d, fr):
    """幽香：粉色阳伞，像一朵不会谢的花"""
    c = (246, 170, 190)
    d.line([(41, 52), (37, 0)], (150, 110, 80), 1.4); d.poly([(12, 0), (20, -9), (34, -12.6), (45, -7), (48, 3), (43, 0.6), (38, 3.6), (32, 0), (26, 3), (19, -1)], c); d.poly([(34, -12.6), (45, -7), (48, 3), (43, 0.6), (38, 3.6)], dark(c, 0.86)); d.line([(34, -12), (32, 0)], WHITE, 0.6); d.line([(34, -12), (22, -1)], WHITE, 0.6)
def f_plaid(d, fr):
    """幽香：红色格子背心"""
    c = (200, 56, 66)
    d.poly([(17, 35.4), (31, 35.4), (32.4, 44.6), (15.6, 44.6)], c)
    for x in (19.6, 23, 26.4, 29.8): d.line([(x, 35.6), (x, 44.4)], light(c, 0.35), 0.4)
    for y in (38, 41): d.line([(16.4, y), (31.8, y)], light(c, 0.35), 0.4)
    d.poly([(22, 35), (26, 35), (24, 39)], WHITE); d.ell(24, 39.4, 1.8, 1.4, (250, 214, 90))
def f_highcape(d, fr):
    """赤蛮奇：高领红斗篷，遮住下巴"""
    c = (206, 44, 56)
    d.poly([(14, 29.6), (20, 33.6), (28, 33.6), (34, 29.6), (37, 40), (34, 47), (14, 47), (11, 40)], c); d.poly([(24, 33.6), (28, 33.6), (34, 29.6), (37, 40), (34, 47), (24, 47)], dark(c, 0.84)); d.line([(24, 34), (24, 47)], dark(c, 0.6), 0.6)
def f_starhat(d, fr):
    """芳香：带星星的帽子，额头上贴着符"""
    c = (70, 82, 140)
    d.ell(24, 5.6, 13.6, 5.8, c); d.poly([(9.6, 7), (38.4, 7), (37.4, 10.4), (10.6, 10.4)], dark(c, 0.8))
    d.poly([(24 + math.cos(-math.pi / 2 + i * math.pi / 5) * (4 if i % 2 == 0 else 1.7), 3.6 + math.sin(-math.pi / 2 + i * math.pi / 5) * (4 if i % 2 == 0 else 1.7)) for i in range(10)], (240, 200, 90))
    d.poly([(20.6, 9.6), (27.4, 9.6), (27, 26.6), (21, 26.6)], (250, 238, 190)); d.line([(24, 11.6), (24, 24.6)], (200, 50, 60), 0.9); d.line([(22, 14), (26, 14)], (200, 50, 60), 0.8); d.line([(22, 18.6), (26, 18.6)], (200, 50, 60), 0.8); d.line([(22.4, 22), (25.6, 22)], (200, 50, 60), 0.8)
def f_antennae(d, fr):
    """莉格露：两根虫子触角"""
    for m in (1, -1): d.line(mir([(19, 7), (16, -1), (11, -5), (8.6, -3.6)], m), (60, 70, 60), 1.2); d.ell(mx(8.6, m), -3.4, 1.5, 1.3, (60, 70, 60))
def f_curse(d, fr):
    """键山雏：头顶的荷叶边大蝴蝶结，胸前也系一条"""
    c = (206, 44, 56)
    for m in (1, -1):
        d.poly(mir([(24, 5), (9, -5), (5.4, 1), (8.6, 9.6)], m), WHITE); d.poly(mir([(24, 5), (10, -3.4), (7.4, 1), (10, 8)], m), c); d.line(mir([(22, 5), (12, 1)], m), dark(c, 0.7), 0.7)
        d.poly(mir([(24, 35.6), (17.4, 33), (18, 39)], m), c)
    d.ell(24, 5, 2.6, 2.4, dark(c, 0.8)); d.poly([(22.4, 36), (25.6, 36), (27.6, 50), (20.4, 50)], c); d.poly([(20.4, 48.6), (27.6, 48.6), (27.8, 50.2), (20.2, 50.2)], WHITE); d.ell(24, 36, 1.7, 1.6, dark(c, 0.7))
def f_minidoll(d, fr):
    """梅蒂欣：身边跟着一个小小的人偶"""
    x, y = 42, 34
    d.poly([(x - 1.6, y + 3), (x + 1.6, y + 3), (x + 4, y + 10), (x - 4, y + 10)], (120, 90, 180)); d.ell(x, y, 4, 3.8, (250, 224, 140)); d.ell(x, y + 1, 2.8, 2.5, SKIN); d.ell(x - 1.1, y + 1, 0.6, 0.8, K); d.ell(x + 1.1, y + 1, 0.6, 0.8, K)
    d.poly([(x, y - 3.4), (x - 3.4, y - 6), (x - 3, y - 2)], (214, 56, 66)); d.poly([(x, y - 3.4), (x + 3.4, y - 6), (x + 3, y - 2)], (214, 56, 66))
def f_wolfears(c):
    def f(d, fr):   # 影狼：又大又尖的狼耳朵
        for m in (1, -1):
            d.poly(mir([(8.6, 14), (7, -4), (19.6, 6)], m), c); d.poly(mir([(10.4, 10), (9.4, 0.4), (16.4, 6)], m), (240, 214, 200)); d.line(mir([(7.4, -2), (9, 12)], m), dark(c, 0.7), 0.7)
    return f
def f_wolftail(c):
    def f(d, fr):
        d.poly([(30, 52), (40, 50), (47, 40), (45.6, 52), (38, 59), (30, 58)], c); d.poly([(47, 40), (45.8, 47), (43.4, 45)], light(c, 0.5))
    return f
def f_closedeye(d, fr):
    """恋：胸前闭着的第三只眼"""
    c = (90, 120, 200)
    d.line([(24, 45), (13, 42), (7, 33), (9, 22)], c, 1); d.line([(24, 45), (35, 42), (41, 33), (39, 22)], c, 1); d.line([(24, 47), (17, 52), (12, 58)], c, 0.9)
    d.ell(24, 45.2, 5, 4.6, dark(c, 0.7)); d.ell(24, 45, 4.3, 3.9, c); d.line([(20.6, 45), (22.4, 46.6), (25.6, 46.6), (27.4, 45)], (30, 34, 70), 0.9)
    for x in (21.8, 24, 26.2): d.line([(x, 46.6), (x, 48)], (30, 34, 70), 0.6)
def f_umbrella(d, fr):
    """小伞：紫色的茄子伞，有一只眼睛和长舌头"""
    c = (120, 76, 170)
    d.line([(40, 50), (40, 8)], (150, 110, 80), 1.3)
    d.poly([(24, 6), (30, -5), (40, -9.4), (47.6, -5), (47.6, 7), (42, 4), (36, 8), (30, 4)], c); d.poly([(40, -9.4), (47.6, -5), (47.6, 7), (42, 4)], dark(c, 0.8))
    d.ell(35.6, -1, 3.4, 2.7, WHITE); d.ell(35.8, -0.8, 1.6, 1.8, RED); d.ell(35.8, -0.8, 0.7, 0.8, (30, 20, 40)); d.poly([(33, 6), (38, 6), (37.4, 15), (34.4, 14)], (240, 100, 120))
def f_scythe(d, fr):
    d.line([(7, 54), (4, 2)], (130, 90, 70), 1.6); d.poly([(3.4, 3), (14, -5), (27, -7), (17, 0), (5, 7)], (190, 200, 216)); d.poly([(3.4, 3), (14, -5), (27, -7), (14, -2.4)], WHITE)
def f_tokin(d, fr):
    """文：红色头襟和白绒球"""
    d.poly([(20, 6), (28, 6), (26.6, 0), (24, -2), (21.4, 0)], RED); d.poly([(25, 6), (28, 6), (26.6, 0), (25, -1.4)], dark(RED, 0.8))
    for m in (1, -1):
        d.line(mir([(20, 5), (10, 14)], m), RED, 0.6)
        d.ell(9.6 if m == 1 else 38.4, 15.4, 1.9, 1.9, WHITE)

def f_eirin(d, fr):
    """永琳：红蓝拼色的衣服（上身左红右蓝，裙子相反）、星座花纹"""
    im = d.im; k = d.k; px = im.load()
    for y in range(im.size[1]):
        for x in range(im.size[0]):
            r, g, b, a = px[x, y]
            if a > 0 and r > g + 50 and r > b + 50 and g < 120 and y / k > 32:
                up = y / k < 43.5
                if (x / k > 24) == up:   # 换成蓝色
                    px[x, y] = (max(0, g - 6), min(255, g + 22), r, a)
    for x, y in ((17, 49), (20.5, 52), (28, 48.5), (31, 52.5), (26.5, 53.5)):
        d.ell(x, y, 0.7, 0.7, (255, 236, 160))
    d.line([(17, 49), (20.5, 52)], (255, 236, 160), 0.35); d.line([(28, 48.5), (31, 52.5), (26.5, 53.5)], (255, 236, 160), 0.35)
def f_nursecap(d, fr):
    c = (70, 90, 176)
    d.poly([(12, 9.4), (36, 9.4), (38, 1.6), (31, -2.6), (17, -2.6), (10, 1.6)], c); d.poly([(12, 9.4), (36, 9.4), (36.5, 7), (11.5, 7)], dark(c, 0.78)); d.poly([(17, -2.6), (31, -2.6), (29, -1), (19, -1)], light(c, 0.3))
    d.rect(22.6, -0.6, 25.4, 6.4, RED); d.rect(20.5, 1.5, 27.5, 4.3, RED)
def f_longbraid(H):
    def f(d, fr):   # 一根粗辫子从肩后垂到身前
        for i in range(7):
            x = 36.5 + math.sin(i * 0.5) * 1.4; y = 27 + i * 4.2
            d.ell(x, y, 3.3 - i * 0.13, 2.9, dark(H, 0.86)); d.ell(x - 0.7, y - 0.6, 2.2, 1.7, H)
        d.ell(37, 55.6, 2, 1.3, RED); d.poly([(35.4, 56), (38.6, 56), (37.8, 60), (36.2, 60)], H)
    return f

def f_seasonaura(d, fr):
    """隐岐奈：背后四道火焰一样的气（粉、绿、蓝、橙）"""
    for x, y, c, a in ((5, 30, (250, 150, 196), -0.5), (12, 19, (120, 206, 120), -0.2), (36, 19, (120, 176, 250), 0.2), (43, 30, (250, 166, 84), 0.5)):
        tip = (x + a * 16, y - 21)
        d.poly([(x - 4.6, y), (x - 4.2 + a * 5, y - 9), tip, (x + 4.6 + a * 5, y - 8), (x + 4.4, y), (x, y + 5)], c)
        d.poly([(x - 2.2, y), (x - 1.6 + a * 5, y - 7), (x + a * 12, y - 14), (x + 2.2 + a * 5, y - 6), (x + 2, y)], light(c, 0.5))
def f_tabard(d, fr):
    """隐岐奈：橙黄色的狩衣前襟，画着北斗七星；手里一面小鼓"""
    c = (240, 172, 70)
    d.poly([(17.4, 35.4), (30.6, 35.4), (33, 57), (15, 57)], c); d.poly([(27.6, 35.4), (30.6, 35.4), (33, 57), (29.4, 57)], dark(c, 0.86))
    d.poly([(15.2, 55), (32.8, 55), (33, 57), (15, 57)], (120, 70, 50)); d.rect(16.4, 43.2, 31.8, 45, (120, 70, 50))
    pts = [(19, 38), (21.6, 39.6), (23.6, 41.4), (25.8, 47.4), (24.6, 51), (28.6, 52.4), (30, 48.6)]
    d.line(pts, (255, 246, 210), 0.35)
    for x, y in pts: d.ell(x, y, 0.8, 0.8, WHITE)
def f_drum(d, fr):
    d.ell(38.6, 47, 3.4, 4.4, (196, 60, 66)); d.ell(37.4, 47, 2.6, 3.8, (250, 238, 214)); d.ell(37.4, 47, 1.1, 1.6, (236, 176, 84)); d.ell(39.8, 51, 2.2, 2, SKIN)
def f_futou(d, fr):
    """幞头：黑色的唐风帽子，后面翘起两只软脚"""
    c = (58, 48, 62)
    for m in (1, -1):
        d.poly(mir([(12, 6), (3.4, 1.6), (2, 5), (10.4, 9.4)], m), c)
    d.poly([(10.4, 10.6), (37.6, 10.6), (36.4, 2.4), (11.6, 2.4)], c); d.ell(24, 0, 9.6, 7, c); d.ell(27, 0.4, 5.6, 5, dark(c, 0.8))
    d.poly([(10.2, 10.8), (37.8, 10.8), (37.6, 8), (10.4, 8)], (240, 186, 80)); d.ell(24, 4.4, 2.1, 2.1, (250, 214, 110)); d.line([(15, 3), (18, -2), (22, -4.6)], light(c, 0.35), 0.8)

def f_eboshi(d, fr):
    """二童子：黑色的折乌帽子，用白绳系着"""
    c = (56, 48, 60)
    d.poly([(12.4, 8.6), (35.6, 8.6), (34.6, 0), (29, -6.6), (20, -7.4), (13.4, -1)], c); d.poly([(28, 8.6), (35.6, 8.6), (34.6, 0), (29, -6.6), (26.4, -5)], dark(c, 0.76))
    d.line([(14, 0), (20, -5.6), (28, -5)], light(c, 0.35), 0.8); d.poly([(12, 9), (36, 9), (36, 6.8), (12, 6.8)], (244, 240, 232))
def f_leaf(c, kind):
    """舞拿竹叶，里乃拿茗荷叶"""
    def f(d, fr):
        d.line([(39, 50), (41, 24)], (150, 176, 96) if kind == "bamboo" else (190, 140, 120), 1.1)
        for y, m in ((26, 1), (31, -1), (36, 1)):
            if kind == "bamboo":
                d.poly([(40.6, y), (40.6 + m * 6, y - 5), (40.6 + m * 2.6, y + 0.8)], c)
            else:
                d.ell(40.6 + m * 2.8, y - 1.6, 3.2, 2, c)
        d.poly([(41, 26), (43, 17), (39, 20)], c); d.ell(39.4, 48.6, 2.3, 2.1, SKIN)
    return f

SPECS = {
    "reimu": dict(hair=(84, 54, 52), dress=RED, sleeve=WHITE, style="long", eye=(150, 70, 60), mid=[f_collar(YEL)], front=[f_bow(RED), f_tubes, f_cuffs(RED)]),
    "fairy": dict(hair=(252, 220, 104), dress=BLUE, eye=(70, 110, 190), back=[f_wings((196, 238, 255))], mid=[f_collar(YEL)], style="bob"),
    "fairy_red": dict(hair=(252, 160, 84), dress=RED, eye=(170, 60, 60), back=[f_wings((255, 226, 208))], mid=[f_collar(WHITE)], style="bob", bangs=3),
    "bigfairy": dict(hair=(120, 206, 120), dress=(250, 206, 76), eye=(60, 130, 70), back=[f_wings((255, 246, 196), True)], mid=[f_collar(RED)], front=[f_flower], style="long", bangs=2),
    "rumia": dict(hair=(252, 220, 104), dress=(62, 54, 80), sleeve=WHITE, arms_out=True, eye=(226, 60, 70), mid=[f_collar(RED)], front=[f_ribbon(RED)], shoe=(160, 50, 60), style="bob"),
    "daiyousei": dict(hair=(100, 206, 132), dress=BLUE, eye=(60, 130, 90), back=[f_wings((228, 250, 238), True), f_ponytail_b((100, 206, 132))], mid=[f_collar(YEL)], front=[f_dot(9.6, 11, 2.3, YEL)], bangs=3),
    "cirno": dict(hair=(132, 200, 252), dress=BLUE, sleeve=WHITE, eye=(70, 120, 226), back=[f_ice, f_bow((60, 110, 206), 1)], mid=[f_collar(RED)], shoe=(70, 90, 170), style="bob", bangs=2),
    "nitori": dict(hair=(100, 168, 234), dress=(100, 178, 226), eye=(70, 120, 206), back=[f_twin((100, 168, 234))], mid=[f_collar(WHITE), f_dot(24, 41, 1.7, YEL)], front=[f_cap((100, 178, 120))], shoe=(70, 100, 130)),
    "rinnosuke": dict(hair=(220, 220, 230), dress=(70, 90, 160), top=(50, 60, 84), robe=True, eye=(200, 170, 80), front=[f_glasses], shoe=(60, 50, 50), bangs=2),
    "maid": dict(hair=(156, 116, 86), dress=(66, 78, 140), eye=(120, 90, 70), back=[f_wings((214, 228, 255))], mid=[f_collar(RED), f_apron], front=[f_band], style="bob"),
    "bamboo": dict(hair=(70, 160, 100), dress=(130, 196, 120), eye=(50, 120, 70), back=[f_wings((224, 250, 214))], mid=[f_collar(WHITE)], style="bob", bangs=3),
    "rabbit": dict(hair=(206, 186, 226), dress=(246, 170, 190), eye=(220, 60, 70), back=[f_ears(0.9)], mid=[f_collar(WHITE)], style="bob", bangs=2),
    "tewi": dict(hair=(70, 60, 72), dress=(250, 186, 200), eye=(210, 70, 80), back=[f_ears(0.8)], mid=[f_dot(24, 40, 2, (250, 150, 60))], style="bob", bangs=3),
    "reisen": dict(hair=(196, 160, 226), dress=(244, 160, 180), top=(58, 58, 80), eye=(226, 56, 66), back=[f_ears(1.25)], mid=[f_collar(RED)], style="long"),
    "meiling": dict(hair=(232, 88, 78), dress=(100, 176, 120), eye=(90, 150, 206), mid=[f_collar(WHITE)], front=[f_beret((100, 176, 120)), f_braids((232, 88, 78), (40, 40, 50))], style="long", bangs=2, shoe=(50, 50, 60)),
    "patchouli": dict(hair=(166, 108, 196), dress=(236, 200, 236), robe=True, eye=(130, 80, 170), mid=[f_collar((170, 90, 200))], front=[f_mobcap((244, 226, 244))], style="long", bangs=2, shoe=(150, 100, 170)),
    "sakuya": dict(hair=(218, 224, 238), dress=(66, 86, 166), eye=(100, 120, 206), mid=[f_collar((60, 150, 90)), f_apron], front=[f_band, f_braids((218, 224, 238), (60, 160, 96))], style="bob", bangs=3, shoe=(50, 50, 70)),
    "kaguya": dict(hair=(46, 40, 56), dress=(156, 46, 66), top=(248, 176, 196), robe=True, eye=(130, 76, 66), mid=[f_collar(WHITE)], front=[f_hime((46, 40, 56))], style="verylong", shoe=(120, 40, 50)),
    "eirin": dict(hair=(222, 226, 240), dress=(200, 44, 60), top=(200, 44, 60), sleeve=(200, 44, 60), trim=WHITE, robe=True, eye=(110, 120, 170), mid=[f_eirin, f_collar(WHITE)], front=[f_nursecap, f_longbraid((222, 226, 240))], style="long", bangs=3, shoe=(50, 60, 100)),
    "ran": dict(hair=(250, 214, 110), dress=(250, 250, 255), top=(70, 100, 190), robe=True, eye=(210, 160, 60), back=[lambda d, fr: [d.ell(24 + math.cos(a) * 15, 40 + math.sin(a) * 13, 6.5, 4, (250, 206, 96)) for a in [math.pi + i * math.pi / 8 for i in range(9)]]], mid=[f_collar((70, 100, 190))], front=[f_mobcap((250, 250, 255)), lambda d, fr: [d.poly([(mx(13, m), 1), (mx(10, m), -7), (mx(18, m), -1)], (250, 250, 255)) for m in (1, -1)]], style="bob", bangs=2, shoe=(60, 60, 80)),
    "yukari": dict(hair=(252, 226, 130), dress=(140, 80, 190), eye=(170, 90, 200), mid=[f_collar(WHITE)], front=[f_mobcap((250, 250, 255)), f_dot(24, 9.6, 2, RED)], style="verylong", bangs=3, shoe=(90, 50, 120)),
    "okina": dict(hair=(252, 214, 104), dress=(86, 146, 104), top=(250, 246, 236), sleeve=(250, 246, 236), trim=(240, 186, 80), eye=(206, 150, 40), back=[f_seasonaura], mid=[f_tabard], front=[f_futou, f_drum], style="verylong", bangs=2, shoe=(50, 42, 54)),
    "mai": dict(hair=(96, 178, 120), dress=(110, 190, 134), top=WHITE, sleeve=WHITE, trim=WHITE, eye=(90, 150, 90), mid=[f_collar((110, 190, 134)), f_sash((110, 190, 134))], front=[f_eboshi, f_leaf((120, 200, 100), "bamboo")], style="bob", bangs=1, shoe=(60, 50, 60)),
    "satono": dict(hair=(150, 96, 74), dress=(244, 150, 178), top=WHITE, sleeve=WHITE, trim=WHITE, eye=(170, 90, 110), mid=[f_collar((244, 150, 178)), f_sash((244, 150, 178))], front=[f_eboshi, f_leaf((250, 160, 176), "myoga")], style="long", bangs=2, shoe=(60, 50, 60)),
    "marisa": dict(hair=(252, 222, 110), dress=(52, 46, 66), top=(52, 46, 66), sleeve=WHITE, eye=(214, 170, 60), mid=[f_collar(WHITE), f_apron], front=[f_witch_hat, f_braids((252, 222, 110), (120, 190, 110))], style="long", bangs=3, shoe=(60, 50, 60)),
    "alice": dict(hair=(250, 226, 130), dress=(80, 120, 214), sleeve=WHITE, eye=(80, 130, 220), mid=[f_capelet(WHITE)], front=[f_headband(RED)], style="bob", bangs=2, shoe=(110, 70, 60)),
    "remilia": dict(hair=(178, 196, 236), dress=(250, 214, 224), top=(252, 224, 230), trim=(222, 80, 100), eye=(222, 46, 62), back=[f_batwings((86, 48, 76))], mid=[f_collar(RED), f_brooch, f_sash(RED)], front=[f_mobcap((252, 224, 230)), f_capribbon(RED)], style="bob", bangs=3, shoe=(200, 60, 74)),
    "flandre": dict(hair=(252, 224, 116), dress=(214, 48, 58), top=(214, 48, 58), sleeve=WHITE, trim=WHITE, eye=(226, 44, 52), back=[f_flanwings], mid=[f_collar(YEL)], front=[f_sidetail((252, 224, 116)), f_mobcap((252, 250, 244)), f_capribbon(RED)], style="bob", bangs=2, shoe=(196, 50, 60)),
    "koakuma": dict(hair=(214, 66, 72), dress=(58, 50, 66), top=(58, 50, 66), sleeve=WHITE, trim=(58, 50, 66), eye=(200, 60, 70), back=[f_batwings((66, 44, 74))], mid=[f_collar(RED)], front=[f_headwings((66, 44, 74))], style="long", bangs=1, shoe=(60, 50, 60)),
    "mokou": dict(hair=(240, 236, 242), dress=(198, 46, 58), top=(248, 246, 244), sleeve=(248, 246, 244), robe=True, eye=(206, 44, 50), mid=[f_overalls((206, 50, 62))], front=[f_ofuda_bows], style="verylong", bangs=1, shoe=(120, 60, 50)),
    "keine": dict(hair=(214, 238, 222), dress=(84, 146, 112), top=(84, 146, 112), trim=WHITE, eye=(150, 70, 60), mid=[f_collar(RED)], front=[f_horns((232, 220, 196)), f_dot(40, 13, 0.1, RED)], style="verylong", bangs=2, shoe=(70, 60, 90)),
    "mystia": dict(hair=(244, 170, 190), dress=(150, 96, 70), top=(150, 96, 70), sleeve=WHITE, eye=(130, 80, 90), back=[f_batwings((196, 130, 150))], mid=[f_collar((90, 60, 60))], front=[f_ballcap((150, 96, 70)), f_feather_ears((250, 236, 240))], style="bob", bangs=3, shoe=(110, 66, 60)),
    "chen": dict(hair=(132, 84, 60), dress=(214, 60, 66), top=(214, 60, 66), sleeve=(214, 60, 66), eye=(150, 90, 50), back=[f_two_tails((70, 50, 50))], mid=[f_collar(WHITE), f_dot(24, 40.6, 1.5, YEL)], front=[f_cat_ears((90, 60, 54)), f_ballcap((96, 170, 110))], style="bob", bangs=2, shoe=(110, 60, 60)),
    "youmu": dict(hair=(226, 230, 240), dress=(84, 140, 110), top=(84, 140, 110), sleeve=WHITE, eye=(80, 120, 150), back=[f_swords, f_halfghost], mid=[f_collar((50, 50, 60))], front=[f_headband((46, 44, 58))], style="bob", bangs=1, shoe=(50, 60, 60)),
    "yuyuko": dict(hair=(250, 176, 200), dress=(142, 184, 236), top=(142, 184, 236), sleeve=(160, 198, 242), trim=WHITE, robe=True, eye=(190, 80, 130), mid=[f_collar(WHITE), f_sash((250, 236, 240))], front=[f_ghosthat], style="bob", bangs=3, shoe=(90, 110, 170)),
    "renko": dict(hair=(92, 62, 56), dress=(56, 52, 66), top=WHITE, sleeve=WHITE, trim=(56, 52, 66), eye=(150, 90, 60), mid=[f_collar(WHITE), f_tie((206, 56, 66))], front=[f_fedora], style="bob", bangs=2, shoe=(70, 50, 50)),
    "merry": dict(hair=(252, 224, 130), dress=(150, 96, 190), top=(150, 96, 190), eye=(150, 100, 200), mid=[f_collar(WHITE), f_sash((236, 220, 246))], front=[f_mobcap((250, 250, 255))], style="bob", bangs=3, shoe=(90, 60, 110)),
    "sumireko": dict(hair=(150, 106, 90), dress=(140, 100, 176), top=(140, 100, 176), sleeve=WHITE, eye=(160, 90, 120), back=[f_cape], mid=[f_collar(WHITE), f_brooch], front=[f_glasses, f_widehat((62, 50, 72), WHITE)], style="bob", bangs=1, shoe=(80, 50, 70)),
    "sanae": dict(hair=(116, 200, 124), dress=(70, 110, 200), top=WHITE, trim=WHITE, sleeve=WHITE, eye=(70, 140, 110), mid=[f_collar((70, 110, 200))], front=[f_frogsnake], style="verylong", bangs=1, shoe=(70, 90, 150)),
    "suwako": dict(hair=(252, 224, 130), dress=(112, 92, 170), top=(112, 92, 170), sleeve=WHITE, trim=WHITE, eye=(110, 130, 80), mid=[f_collar(WHITE), f_dot(24, 47, 2.2, (150, 210, 120)), f_dot(18, 50, 1.4, WHITE), f_dot(30, 50, 1.4, WHITE)], front=[f_braids((252, 224, 130), RED), f_froghat], style="bob", bangs=2, shoe=(80, 60, 60)),
    "eiki": dict(hair=(94, 176, 122), dress=(54, 66, 128), top=(62, 78, 150), sleeve=WHITE, trim=(240, 206, 110), eye=(70, 110, 170), back=[f_judgerod], mid=[f_collar(WHITE), f_sash((240, 206, 110)), f_dot(18, 40, 1.2, (240, 206, 110)), f_dot(30, 40, 1.2, (240, 206, 110))], front=[f_judgehat], style="long", bangs=1, shoe=(60, 50, 60)),
    "satori": dict(hair=(222, 150, 196), dress=(246, 178, 200), top=(150, 200, 236), sleeve=(150, 200, 236), trim=(246, 178, 200), eye=(200, 70, 120), mid=[f_collar((246, 178, 200))], front=[f_thirdeye], style="bob", bangs=3, shoe=(240, 236, 246)),
    "letty": dict(hair=(206, 190, 230), dress=(98, 134, 210), top=(98, 134, 210), sleeve=(112, 148, 222), trim=WHITE, eye=(110, 110, 190), mid=[f_collar(WHITE), f_scarf((244, 246, 252)), f_dot(24, 37.4, 1.6, (240, 206, 90))], front=[f_mobcap(WHITE)], style="bob", bangs=2, shoe=(70, 80, 130)),
    "wriggle": dict(hair=(74, 158, 108), dress=(56, 62, 100), top=WHITE, sleeve=WHITE, trim=(56, 62, 100), eye=(60, 140, 110), back=[f_cape], mid=[f_collar((56, 62, 100))], front=[f_antennae], style="bob", bangs=3, shoe=(50, 46, 60)),
    "hina": dict(hair=(104, 184, 128), dress=(188, 42, 54), top=(150, 34, 48), sleeve=(188, 42, 54), trim=WHITE, eye=(70, 160, 120), mid=[f_collar(WHITE)], front=[f_curse], style="verylong", bangs=1, shoe=(90, 36, 46)),
    "medicine": dict(hair=(250, 224, 140), dress=(206, 52, 62), top=(54, 48, 62), sleeve=(54, 48, 62), trim=WHITE, eye=(80, 130, 210), back=[f_minidoll], mid=[f_collar(WHITE), f_dot(24, 37.4, 1.7, (214, 56, 66))], front=[f_bow((214, 56, 66))], style="bob", bangs=2, shoe=(60, 50, 60)),
    "kagerou": dict(hair=(112, 70, 68), dress=(246, 240, 236), top=(206, 60, 70), sleeve=(246, 240, 236), trim=(60, 50, 60), eye=(206, 50, 56), back=[f_wolftail((112, 70, 68))], mid=[f_collar(WHITE), f_sash((60, 50, 60)), f_dot(24, 38, 1.8, (230, 190, 90))], front=[f_wolfears((112, 70, 68))], style="verylong", bangs=3, shoe=(60, 50, 60)),
    "koishi": dict(hair=(196, 218, 200), dress=(86, 158, 116), top=(246, 214, 110), sleeve=(246, 214, 110), trim=(60, 54, 70), eye=(80, 170, 130), mid=[f_collar((86, 158, 116)), f_closedeye], front=[f_widehat((56, 50, 66), (246, 214, 110))], style="bob", bangs=2, shoe=(50, 46, 60)),
    "wakasagi": dict(hair=(96, 150, 226), dress=(110, 178, 132), top=(110, 178, 132), sleeve=(130, 196, 150), trim=(240, 250, 244), eye=(70, 110, 200), back=[f_finears], mid=[f_collar(WHITE), f_sash((250, 236, 240)), f_fishtail], front=[f_drills((96, 150, 226)), f_dot(11, 14, 1.8, (246, 200, 110))], style="bob", bangs=2, shoe=(110, 170, 226)),
    "narumi": dict(hair=(62, 54, 66), dress=(126, 124, 138), top=(140, 138, 150), sleeve=WHITE, trim=(200, 60, 66), eye=(170, 80, 70), mid=[f_scarf((206, 52, 60))], front=[f_braids((62, 54, 66), (206, 52, 60)), f_kasa], style="long", bangs=1, shoe=(80, 72, 84)),
    "yuuka": dict(hair=(110, 190, 104), dress=(200, 56, 66), top=WHITE, sleeve=WHITE, trim=WHITE, eye=(206, 50, 56), back=[f_parasol], mid=[f_plaid], style="bob", bangs=3, shoe=(110, 60, 56)),
    "sekibanki": dict(hair=(214, 58, 62), dress=(178, 44, 54), top=(50, 44, 58), sleeve=(50, 44, 58), eye=(214, 50, 56), front=[f_highcape, f_bow2((70, 104, 190))], style="bob", bangs=3, shoe=(60, 50, 60)),
    "yoshika": dict(hair=(116, 106, 170), dress=(56, 60, 92), top=(196, 52, 60), sleeve=(196, 52, 60), trim=(200, 60, 66), arms_out=True, eye=(120, 130, 170), mid=[f_collar(WHITE), f_dot(24, 41, 1.2, YEL)], front=[f_starhat], style="bob", bangs=1, shoe=(60, 54, 70)),
    "nazrin": dict(hair=(136, 140, 156), dress=(96, 100, 120), sleeve=WHITE, eye=(200, 60, 70), mid=[f_collar(WHITE), f_dot(24, 40, 1.8, (90, 150, 240))], front=[f_mouse], style="bob", bangs=2, shoe=(80, 60, 60)),
    "seija": dict(hair=(50, 44, 58), dress=(244, 240, 236), top=(244, 240, 236), sleeve=(244, 240, 236), trim=RED, eye=(214, 50, 60), mid=[f_collar(RED), f_sash((90, 140, 220))], front=[f_seija], style="bob", bangs=1, shoe=(190, 60, 60)),
    "kogasa": dict(hair=(126, 202, 226), dress=(126, 196, 226), top=(236, 246, 252), sleeve=(236, 246, 252), eye=(210, 70, 84), back=[f_umbrella], mid=[f_collar((126, 196, 226))], style="bob", bangs=2, shoe=(150, 100, 80)),
    "komachi": dict(hair=(226, 92, 82), dress=(80, 116, 176), top=(80, 116, 176), sleeve=WHITE, eye=(206, 60, 70), back=[f_scythe, f_twin((226, 92, 82))], mid=[f_collar(WHITE), f_sash((226, 200, 130))], bangs=1, shoe=(130, 90, 70)),
    "aya": dict(hair=(58, 52, 66), dress=(54, 50, 64), top=WHITE, sleeve=WHITE, eye=(200, 60, 60), back=[f_batwings((60, 54, 72))], mid=[f_collar(WHITE), f_tie((54, 50, 64))], front=[f_tokin], style="bob", bangs=2, shoe=(190, 60, 60)),
    "suika": dict(hair=(240, 156, 78), dress=(116, 74, 164), top=(250, 248, 244), sleeve=SKIN, trim=(222, 80, 96), eye=(196, 70, 60), mid=[f_collar(RED), f_sash((222, 60, 70)), f_gourd], front=[f_suika_horns], style="verylong", bangs=2, shoe=(110, 66, 56)),
    "sunny": dict(hair=(252, 198, 104), dress=RED, eye=(70, 130, 206), back=[f_wings((255, 242, 206)), f_twin((252, 198, 104))], mid=[f_collar(WHITE)]),
    "luna": dict(hair=(252, 238, 160), dress=WHITE, trim=(200, 200, 220), eye=(200, 70, 70), back=[f_wings((232, 232, 255))], mid=[f_collar((60, 54, 70))], front=[f_bow((60, 54, 70))], style="long", bangs=2),
    "starf": dict(hair=(70, 60, 92), dress=BLUE, eye=(130, 96, 70), back=[f_wings((214, 228, 255))], mid=[f_collar(WHITE)], front=[f_bow(BLUE)], style="long", bangs=3),
}
ANIM = {"fairy", "fairy_red", "bigfairy", "daiyousei", "cirno", "maid", "bamboo"}
PORTRAITS = ["letty", "wriggle", "hina", "medicine", "kagerou", "koishi", "wakasagi", "narumi", "yuuka", "sekibanki", "yoshika", "eiki", "satori", "suwako", "reimu", "rumia", "daiyousei", "cirno", "nitori", "rinnosuke", "meiling", "patchouli", "tewi", "reisen", "sakuya", "kaguya", "eirin", "ran", "yukari", "okina", "mai", "satono", "marisa", "alice", "remilia", "flandre", "koakuma", "mokou", "keine", "mystia", "chen", "youmu", "yuyuko", "renko", "merry", "sumireko", "sanae", "kogasa", "komachi", "aya", "suika"]

def char_img(name, k, frame=0):
    return draw_char(SPECS[name], k, frame)

for name in SPECS:
    if name in ("sunny", "luna", "starf"):
        continue
    if name in ANIM:
        for f in range(2):
            char_img(name, S, f).save(os.path.join(OUT, "c_%s_%d.png" % (name, f)))
    else:
        char_img(name, S).save(os.path.join(OUT, "c_" + name + ".png"))
char_img("sekibanki", S).crop((0, 0, 48 * S, 47 * S)).save(os.path.join(OUT, "c_sekihead.png"))   # 赤蛮奇飞出去的头
for name in PORTRAITS:   # 立绘：4 倍放大的半身像
    im = char_img(name, 4)
    im.crop((0, 0, 192, 240)).save(os.path.join(OUT, "p_%s.png" % name))

# 毛玉（两帧）
def kedama(k, f):
    d = Dr(16, 16, k)
    for i in range(16):
        a = i / 16 * math.tau + f * 0.2
        r1 = 7.4 if i % 2 == 0 else 6.2
        d.poly([(8 + math.cos(a - 0.2) * 4.5, 8 + math.sin(a - 0.2) * 4.5), (8 + math.cos(a) * r1, 8 + math.sin(a) * r1), (8 + math.cos(a + 0.2) * 4.5, 8 + math.sin(a + 0.2) * 4.5)], WHITE)
    d.ell(8, 8, 5.6, 5.6, WHITE); d.ell(8.8, 9.6, 4, 3.4, (222, 226, 240))
    d.ell(5.8, 7.4, 0.8, 1.6, K); d.ell(10.2, 7.4, 0.8, 1.6, K)
    d.line([(6.6, 10.6), (8, 11.3), (9.4, 10.6)], (226, 90, 100), 0.6)
    return outlined(d.im, 1)
for f in range(2):
    kedama(S, f).save(os.path.join(OUT, "kedama_%d.png" % f))

# 蝙蝠 / 魔导书 / 幽灵
def bat(k, f):
    d = Dr(22, 14, k)
    c = (96, 60, 126)
    for m in (1, -1):
        pts = [(9.6, 5.6), (1, 1.5 + f * 4), (2.4, 8), (5.2, 6.6), (6.6, 10.4), (9.8, 9)]
        d.poly(pts if m == 1 else [(22 - x, y) for x, y in pts], c)
    d.ell(11, 7.2, 3, 3.8, dark(c, 0.8)); d.poly([(8.6, 4.4), (9.6, 1.6), (10.6, 4.4)], dark(c, 0.8)); d.poly([(11.4, 4.4), (12.4, 1.6), (13.4, 4.4)], dark(c, 0.8))
    d.ell(9.8, 6.6, 0.7, 0.7, RED); d.ell(12.2, 6.6, 0.7, 0.7, RED)
    return outlined(d.im, 1)
for f in range(2):
    bat(S, f).save(os.path.join(OUT, "bat_%d.png" % f))
d = Dr(15, 18, S)
d.rect(1, 1, 14, 17, (176, 56, 70)); d.rect(1, 1, 3.4, 17, (120, 36, 56)); d.rect(12.6, 2, 14, 16, WHITE)
d.line([(4.6, 2.6), (11.6, 2.6), (11.6, 15.4), (4.6, 15.4), (4.6, 2.6)], YEL, 0.5)
d.ell(8.1, 9, 2.6, 2.6, YEL); d.ell(8.1, 9, 1.4, 1.4, (176, 56, 70))
outlined(d.im, 1).save(os.path.join(OUT, "book.png"))
def ghost(k):
    d = Dr(18, 22, k)
    c = (226, 240, 255, 240)
    d.ell(9, 8, 7.4, 7.4, c); d.poly([(2.4, 10), (15.6, 10), (13, 16.5), (10.6, 21), (8.4, 16), (5.4, 19)], c)
    d.ell(11, 10, 4.5, 4, (196, 216, 246, 240))
    d.ell(6.4, 7.4, 1, 1.9, K); d.ell(11.6, 7.4, 1, 1.9, K); d.ell(9, 11, 1.2, 0.9, (150, 170, 210))
    return outlined(d.im, 1)
ghost(S).save(os.path.join(OUT, "ghost.png")); ghost(S * 1.6).save(os.path.join(OUT, "ghost_big.png"))

# 隙间之眼 / 式神纸人
def eye(k):
    d = Dr(22, 12, k)
    d.poly([(0, 6), (5, 1.5), (11, 0), (17, 1.5), (22, 6), (17, 10.5), (11, 12), (5, 10.5)], (70, 30, 100))
    d.poly([(2.4, 6), (6, 3), (11, 2), (16, 3), (19.6, 6), (16, 9), (11, 10), (6, 9)], (24, 14, 36))
    d.ell(11, 6, 3.4, 3.6, (226, 50, 70)); d.ell(11, 6, 1.2, 2.6, (30, 10, 20)); d.ell(9.8, 4.6, 0.8, 0.8, WHITE)
    return outlined(d.im, 1)
eye(S).save(os.path.join(OUT, "eye.png")); eye(S * 1.7).save(os.path.join(OUT, "eye_big.png"))
d = Dr(14, 16, S)
d.ell(7, 3.6, 3, 3, WHITE); d.poly([(1, 6), (13, 6), (12, 9), (9.6, 8.6), (10.6, 15), (3.4, 15), (4.4, 8.6), (2, 9)], WHITE)
d.line([(7, 7.6), (7, 12.6)], RED, 0.6); d.line([(5, 9.6), (9, 9.6)], RED, 0.6)
outlined(d.im, 1).save(os.path.join(OUT, "shiki.png"))
d = Dr(200, 256, S)
d.rect(0, 0, 200, 256, (30, 14, 48))
r3 = random.Random(77)
for i in range(60):
    x = r3.uniform(0, 200); y = r3.uniform(0, 256); l = r3.uniform(8, 30)
    d.rect(x, y, x + 0.6, y + l, r3.choice([(52, 26, 80), (44, 20, 70), (70, 36, 104)]))
for i in range(14):
    x = r3.uniform(10, 180); y = r3.uniform(6, 244); w = r3.uniform(8, 16)
    d.poly([(x, y), (x + w / 2, y - w * 0.28), (x + w, y), (x + w / 2, y + w * 0.28)], (16, 8, 26))
    d.ell(x + w / 2, y, w * 0.14, w * 0.18, (150, 40, 70))
d.save("bg_gap")

# ------------------------------------------------------------------ 字符画小图（自机弹、图标），按密度放大
P = {"R": RED, "r": (150, 30, 48), "W": WHITE, "w": (200, 204, 220), "Y": YEL, "B": BLUE, "b": (40, 80, 170),
     "c": (170, 230, 250), "O": (250, 150, 50), "K": K, "S": SKIN, "V": (170, 100, 240), "v": (110, 60, 180), "G": (90, 200, 110),
     "o": (200, 140, 30), "D": (120, 80, 20)}
def spr(name, rows, outline=False):
    h, w = len(rows), max(len(r) for r in rows)
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch != ".":
                im.putpixel((x, y), rgba(P[ch]))
    im = im.resize((w * S, h * S), Image.NEAREST)
    if outline:
        pad = Image.new("RGBA", (im.width + 2, im.height + 2), (0, 0, 0, 0))
        pad.alpha_composite(im, (1, 1))
        im = outlined(pad, 1)
    im.save(os.path.join(OUT, name + ".png"))
spr("gapshot", [".VV.", "VWWV", "VWWV", "VWWV", "VWWV", ".VV."])
spr("gap", ["....vvvvvv....", "..vvKKKKKKvv..", "vvKKKRWWRKKKvv", "..vvKKKKKKvv..", "....vvvvvv...."])
spr("heart_empty", [".ww.ww.", "w..w..w", "w.....w", "w.....w", ".w...w.", "..w.w..", "...w..."])
spr("star", ["...Y...", "...Y...", "YYYYYYY", ".YYWYY.", "..YYY..", ".YY.YY.", ".Y...Y."])
spr("knife", [".W.", "WWW", "WWW", "WwW", "WwW", "WWW", "KKK", ".b.", ".b."])
spr("bat", ["R.......R", "RR.R.R.RR", "RRRRRRRRR", ".RRrRrRR.", "..RR.RR.."])
spr("fire", ["..O..", ".OYO.", ".OYO.", "OYYYO", "OOYOO", ".ROR.", "..R.."])
spr("ice", ["..W..", ".WcW.", ".ccc.", "ccccc", ".ccB.", ".cB..", "..B.."])
spr("moon", ["..YYY..", ".YYY...", "YYY....", "YYY....", "YYY....", ".YYY...", "..YYY.."])
spr("doll", ["..YYYY..", ".YYYYYY.", ".YSSSSY.", ".YSKKSY.", "..SSSS..", ".BBWWBB.", ".BBBBBB.", "BBBBBBBB", ".WWWWWW.", "..S..S.."], True)
spr("ic_laser", ["...cc...", "...WW...", "...WW...", "...WW...", "...WW...", "...WW...", "..BWWB..", ".BBBBBB."])
spr("ic_pillar", ["OOOOOOOO", ".oYYYYo.", ".oYYYYo.", ".oYYYYo.", ".oYYYYo.", ".oYYYYo.", ".oYYYYo.", "OOOOOOOO"])
spr("ic_katana", [".......WW", "......WWc", ".....WWc.", "....WWc..", "...WWc...", ".Y.Wc....", "..YY.....", ".BbY.....", "Bb......."], True)
spr("swave", [".....cWWWWWc.....", "...cWWWWWWWWWc...", "..cWWWWWWWWWWWc..", ".cWWWcc...ccWWWc.", ".WWc.........cWW.", "cWc...........cWc", "c...............c"])
spr("halfghost", ["...www..", "..wWWWw.", ".wWWWWWw", ".wWWWWWw", ".wWWWWw.", "wWWWww..", "wWww....", ".ww....."])
spr("ic_starmap", ["Y......c", "..c.....", "....Y...", ".Y......", "......c.", "...c....", "Y.....Y.", "....c..."])
spr("n_battle", ["......WW.", ".....WWW.", "....WWW..", "...WWW...", "o.WWW....", ".oWW.....", "DDo......", "DD.o....."])
spr("n_elite", [".R.....R.", ".RR...RR.", ".RRRRRRR.", "RRWRRRWRR", "RRKRRRKRR", "RRRRRRRRR", ".RWRWRWR.", "..RRRRR.."])
spr("n_event", ["..GGGG...", ".GG..GG..", ".....GG..", "....GG...", "...GG....", "...GG....", ".........", "...GG...."])
spr("n_shop", ["..oooo...", "...oo....", "..YYYY...", ".YYYYYY..", "YYYDDYYY.", "YYYDDYYY.", ".YYYYYY..", "..YYYY..."])
spr("n_quest", ["ooooooo..", "oWWWWWoo.", ".oWWWWWo.", ".oWDDDWo.", ".oWWWWWo.", ".oWDDDWo.", ".oWWWRWoo", ".oooooooo"])
spr("n_chest", ["..ooooo..", ".ooooooo.", "ooooooooo", "DDDDYDDDD", "oooYYYooo", "oooYDYooo", "ooooYoooo", "ooooooooo"])
spr("n_trial", ["..ccccc..", ".c.....c.", "c..ccc..c", "c.c...c.c", "c.c.R.c.c", "c.c...c.c", "c..ccc..c", ".c.....c.", "..ccccc.."])
spr("n_rest", ["RRRRRRRRR", ".RRRRRRR.", "..R...R..", ".RRRRRRR.", "..R...R..", "..R...R..", "..R...R..", "..R...R.."])
spr("n_boss", ["Y...Y...Y", "YY.YYY.YY", "YYYYYYYYY", "YYRYYYRYY", "YYYYYYYYY", ".YYYYYYY.", ".ooooooo.", "........."])

# 高密度重画的小物件
def small(name, w, h, build, ol=True):
    d = Dr(w, h, S)
    build(d)
    im = outlined(d.im, 1) if ol else d.im
    im.save(os.path.join(OUT, name + ".png"))
def b_amulet(d):
    d.rect(0.5, 0.5, 4.5, 7.5, WHITE); d.rect(0.5, 0.5, 4.5, 1.5, RED); d.rect(0.5, 6.5, 4.5, 7.5, RED); d.rect(2, 2.5, 3, 5.5, RED)
small("amulet", 5, 8, b_amulet)
def b_needle(d):
    d.poly([(1.5, 0), (3, 8), (1.5, 10), (0, 8)], (190, 236, 255)); d.line([(1.5, 1), (1.5, 8)], WHITE, 0.5)
small("needle", 3, 10, b_needle, False)
def b_gungnir(d):   # 神枪「冈格尼尔」：红色长枪
    d.poly([(4.5, 0), (8.4, 9), (5.8, 12.5), (4.5, 10.5), (3.2, 12.5), (0.6, 9)], (232, 44, 66)); d.poly([(4.5, 1.5), (5.8, 8.5), (4.5, 10), (3.2, 8.5)], (255, 210, 214))
    d.rect(3.9, 11, 5.1, 25, (214, 40, 60)); d.rect(4.2, 11, 4.7, 24, (255, 170, 180))
    d.poly([(4.5, 21), (7, 26), (4.5, 24.6), (2, 26)], (170, 26, 48))
small("gungnir", 9, 26, b_gungnir)
def b_phoenix(d):   # 符卡的火鸟
    for m in (1, -1):
        w = [(20, 10), (13, 5), (3, 1), (6, 7), (0.5, 9), (6.5, 12), (3.5, 16.5), (11, 16), (16.5, 19)]
        w = w if m == 1 else [(40 - x, y) for x, y in w]
        d.poly(w, (240, 90, 40)); w2 = [(20 + (x - 20) * 0.62, 11 + (y - 11) * 0.62) for x, y in w]; d.poly(w2, (255, 190, 70))
    d.poly([(20, 1), (23.4, 8), (22.6, 19), (26, 28), (20, 24), (14, 28), (17.4, 19), (16.6, 8)], (255, 214, 96)); d.poly([(20, 3.6), (21.6, 9), (21, 18), (20, 22), (19, 18), (18.4, 9)], (255, 250, 220))
small("phoenix", 40, 29, b_phoenix)
# ---- 各地点的专属小怪
def face(d, x, y, k=1.0, c=(40, 30, 46)):
    for m in (-1, 1):
        d.ell(x + 2.4 * m * k, y, 0.9 * k, 1.3 * k, c); d.ell(x + 2.4 * m * k - 0.3, y - 0.5 * k, 0.35 * k, 0.4 * k, WHITE); d.ell(x + 4 * m * k, y + 1.7 * k, 0.9 * k, 0.5 * k, (250, 150, 160))
def m_shroom(cap, k):
    def f(d):
        d.poly([(6 * k, 9 * k), (12 * k, 9 * k), (13 * k, 17 * k), (5 * k, 17 * k)], (246, 232, 208)); d.ell(9 * k, 8 * k, 8.4 * k, 6.4 * k, cap)
        d.poly([(1 * k, 9 * k), (17 * k, 9 * k), (13 * k, 11.4 * k), (5 * k, 11.4 * k)], dark(cap, 0.72))
        for x, y, r in ((5, 5.4, 1.7), (11, 4, 2), (14, 7.4, 1.3), (8.4, 7.6, 1.1)): d.ell(x * k, y * k, r * k, r * 0.85 * k, (255, 244, 226))
        face(d, 9 * k, 13.6 * k, 0.8 * k)
    return f
small("mob_shroom", 18, 18, m_shroom((206, 70, 80), 1)); small("mob_bigshroom", 30, 30, m_shroom((130, 90, 200), 1.66))
def m_rose(d):
    for a in range(5): d.ell(10 + math.cos(a * 1.257 - 1.57) * 5, 8 + math.sin(a * 1.257 - 1.57) * 5, 4.4, 4, (206, 44, 68))
    d.ell(10, 8, 5, 4.6, (232, 74, 96)); d.line([(7, 6), (10, 4.6), (13, 7), (11, 10), (8, 9.4)], (140, 22, 48), 0.8)
    d.line([(10, 13), (10, 20)], (70, 130, 80), 1.4); d.poly([(10, 17), (15, 14), (15.6, 17)], (90, 160, 96)); d.poly([(10, 18.6), (5, 15.6), (4.4, 18.6)], (90, 160, 96))
small("mob_rose", 20, 21, m_rose)
def m_plush(c, k):
    def f(d):
        for m in (-1, 1):
            d.ell((9 + 5.4 * m) * k, 3 * k, 2.4 * k, 2.4 * k, c); d.ell((9 + 5.4 * m) * k, 3 * k, 1.2 * k, 1.2 * k, light(c, 0.4)); d.ell((9 + 5.6 * m) * k, 13 * k, 2 * k, 1.7 * k, c); d.ell((9 + 3.4 * m) * k, 17 * k, 2.2 * k, 1.6 * k, dark(c, 0.85))
        d.ell(9 * k, 14 * k, 5 * k, 4.4 * k, c); d.ell(9 * k, 14.4 * k, 3 * k, 2.8 * k, light(c, 0.4)); d.ell(9 * k, 7 * k, 6.6 * k, 5.4 * k, c)
        d.ell(6.6 * k, 6.6 * k, 1.1 * k, 1.1 * k, (40, 30, 46)); d.line([(10.4 * k, 5.6 * k), (12.8 * k, 7.8 * k)], (40, 30, 46), 0.8 * k); d.line([(12.8 * k, 5.6 * k), (10.4 * k, 7.8 * k)], (40, 30, 46), 0.8 * k)
        d.ell(9 * k, 9 * k, 1.6 * k, 1.1 * k, light(c, 0.55)); d.line([(4 * k, 11.4 * k), (6 * k, 13.6 * k)], WHITE, 0.6 * k); d.line([(5.8 * k, 11.6 * k), (4.4 * k, 13.4 * k)], WHITE, 0.6 * k)
    return f
small("mob_plush", 18, 19, m_plush((196, 140, 96), 1)); small("mob_bigplush", 29, 31, m_plush((150, 110, 190), 1.6))
def m_lantern(k, c=(236, 96, 70)):
    def f(d):
        d.rect(5.4 * k, 0.6 * k, 12.6 * k, 2.8 * k, (56, 40, 46)); d.ell(9 * k, 9.6 * k, 7 * k, 7.6 * k, c); d.ell(8 * k, 8.6 * k, 5 * k, 5.6 * k, light(c, 0.25))
        for y in (5.4, 8.4, 13.6): d.line([(2.8 * k, y * k), (15.2 * k, y * k)], dark(c, 0.75), 0.5 * k)
        d.rect(5.4 * k, 16.2 * k, 12.6 * k, 18 * k, (56, 40, 46)); d.ell(9 * k, 7 * k, 2.4 * k, 2.4 * k, WHITE); d.ell(9 * k, 7 * k, 1.1 * k, 1.4 * k, (40, 30, 46))
        d.poly([(4.6 * k, 11 * k), (13.4 * k, 11 * k), (11 * k, 13.4 * k), (7 * k, 13.4 * k)], (80, 20, 34)); d.poly([(8 * k, 12.4 * k), (11 * k, 12.4 * k), (11.4 * k, 18.6 * k), (8.6 * k, 18 * k)], (250, 130, 140))
    return f
small("mob_lantern", 18, 19, m_lantern(1)); small("mob_biglantern", 30, 32, m_lantern(1.66, (240, 150, 60)))
def m_flutter(d):
    for m in (-1, 1):
        d.poly([(10, 9), (10 + 8 * m, 1.4), (10 + 9.4 * m, 7), (10 + 5 * m, 10.4)], (240, 150, 210)); d.poly([(10, 10), (10 + 6.6 * m, 11), (10 + 6 * m, 16.4), (10 + 2 * m, 14)], (190, 130, 240)); d.ell(10 + 6.4 * m, 5.6, 1.3, 1.3, (255, 236, 250))
        d.line([(10, 5), (10 + 2.4 * m, 1)], (120, 80, 150), 0.5)
    d.ell(10, 9.6, 1.3, 5, (120, 80, 150))
small("mob_flutter", 20, 18, m_flutter)
def m_wisp(d):
    d.poly([(9, 0.6), (11.4, 5), (15.4, 4), (15.6, 11), (9, 17.4), (2.4, 11), (3.4, 6), (6, 7)], (70, 130, 240)); d.ell(9, 11, 5.4, 5.2, (130, 190, 255)); d.ell(9, 11.6, 3.8, 3.8, (226, 244, 255)); face(d, 9, 11.4, 0.75)
small("mob_wisp", 18, 18, m_wisp)
def m_skull(d):
    c = (236, 232, 220)
    d.ell(9, 7.6, 7.2, 6.6, c); d.rect(5, 12, 13, 16.4, c); d.ell(6.2, 8, 2.1, 2.3, (50, 36, 60)); d.ell(11.8, 8, 2.1, 2.3, (50, 36, 60)); d.ell(6.2, 8.2, 0.9, 0.9, (255, 90, 100)); d.ell(11.8, 8.2, 0.9, 0.9, (255, 90, 100))
    d.poly([(9, 10), (10, 12), (8, 12)], (50, 36, 60))
    for x in (7, 9, 11): d.line([(x, 13.4), (x, 16.4)], (110, 96, 110), 0.5)
small("mob_skull", 18, 17, m_skull)
def m_jizo(d):
    c = (150, 156, 170)
    d.rect(6, 28, 24, 32, dark(c, 0.7)); d.poly([(8, 28), (22, 28), (20, 14), (10, 14)], c); d.poly([(17, 28), (22, 28), (20, 14), (17, 14)], dark(c, 0.84)); d.ell(15, 9, 7, 7.4, c); d.ell(13.4, 7, 4.4, 4, light(c, 0.2))
    d.line([(11, 9.4), (13.4, 9.4)], (60, 60, 76), 0.8); d.line([(16.6, 9.4), (19, 9.4)], (60, 60, 76), 0.8); d.line([(13.8, 12.6), (16.2, 12.6)], (60, 60, 76), 0.6)
    d.poly([(8.6, 14.6), (21.4, 14.6), (19.4, 21), (15, 22.4), (10.6, 21)], (210, 60, 70)); d.ell(15, 24.6, 2.2, 1.6, light(c, 0.3))
small("mob_jizo", 30, 33, m_jizo)
def m_frog(c, k):
    def f(d):
        for m in (-1, 1):
            d.ell((10 + 7 * m) * k, 13 * k, 2.8 * k, 3 * k, dark(c, 0.8)); d.ell((10 + 4.4 * m) * k, 3.4 * k, 2.8 * k, 2.8 * k, c); d.ell((10 + 4.4 * m) * k, 3.2 * k, 1.8 * k, 1.8 * k, WHITE); d.ell((10 + 4 * m) * k, 3.4 * k, 0.9 * k, 1.1 * k, (40, 30, 46))
        d.ell(10 * k, 9.6 * k, 7.8 * k, 6 * k, c); d.ell(10 * k, 12 * k, 5 * k, 3.4 * k, light(c, 0.5)); d.line([(5 * k, 8.4 * k), (10 * k, 10 * k), (15 * k, 8.4 * k)], (40, 70, 50), 0.7 * k)
    return f
small("mob_frog", 20, 17, m_frog((110, 196, 100), 1)); small("mob_bigfrog", 33, 28, m_frog((90, 160, 200), 1.65))
def m_crow(d):
    c = (62, 56, 78)
    for m in (-1, 1): d.poly([(11, 7), (11 + 10 * m, 1.6), (11 + 9 * m, 7), (11 + 6.6 * m, 7.6), (11 + 6 * m, 11), (11 + 2 * m, 11)], c); d.line([(11 + 2 * m, 7), (11 + 8.6 * m, 3)], light(c, 0.3), 0.6)
    d.ell(11, 9.4, 3.8, 4.6, c); d.poly([(9, 13), (13, 13), (14, 17), (8, 17)], dark(c, 0.8)); d.poly([(9.8, 10), (12.2, 10), (11, 13)], (240, 180, 70)); d.ell(9.6, 7.8, 0.9, 0.9, (255, 80, 80)); d.ell(12.4, 7.8, 0.9, 0.9, (255, 80, 80))
small("mob_crow", 22, 18, m_crow)
def m_shoot(d):
    c = (196, 160, 104)
    d.poly([(9, 0.6), (14, 9), (15.4, 18), (2.6, 18), (4, 9)], c); d.poly([(9, 0.6), (14, 9), (9, 7)], light(c, 0.3))
    for y, w in ((7, 4), (11, 5.4), (15, 6.2)): d.poly([(9 - w, y + 2.4), (9, y - 2), (9 + w, y + 2.4), (9, y + 0.6)], dark(c, 0.72))
    d.poly([(7.6, 2.6), (9, 0), (10.4, 2.6)], (130, 190, 90)); face(d, 9, 12.4, 0.85)
small("mob_shoot", 18, 19, m_shoot)
def m_mochi(k):
    def f(d):
        d.poly([(3 * k, 11 * k), (17 * k, 11 * k), (15 * k, 19 * k), (5 * k, 19 * k)], (168, 118, 78)); d.rect(3 * k, 13 * k, 17 * k, 14 * k, (120, 80, 58)); d.ell(10 * k, 11 * k, 7.2 * k, 2.2 * k, (120, 80, 58))
        d.ell(10 * k, 8.4 * k, 6.4 * k, 5 * k, (250, 248, 240)); d.ell(8 * k, 6.4 * k, 2.4 * k, 1.4 * k, WHITE); face(d, 10 * k, 8.6 * k, 0.95 * k)
        for m in (-1, 1): d.ell((10 + 2.8 * m) * k, 2.6 * k, 1.2 * k, 2.6 * k, (250, 248, 240)); d.ell((10 + 2.8 * m) * k, 2.8 * k, 0.5 * k, 1.7 * k, (250, 170, 180))
    return f
small("mob_mochi", 20, 20, m_mochi(1)); small("mob_bigmochi", 33, 32, m_mochi(1.62))
def m_firefly(d):
    for m in (-1, 1): d.ell(9 + 4 * m, 6, 3.4, 2.2, (200, 220, 240)); d.line([(9, 3), (9 + 2.4 * m, 0.8)], (50, 44, 60), 0.5)
    d.ell(9, 13, 4.6, 4.6, (90, 150, 60)); d.ell(9, 13, 3.2, 3.6, (220, 255, 120)); d.ell(9, 13, 1.6, 2, (255, 255, 220)); d.ell(9, 7, 2.4, 3.6, (60, 50, 70)); d.ell(9, 4, 2, 1.7, (210, 80, 70))
small("mob_firefly", 18, 18, m_firefly)
def m_sign(d):
    d.rect(8.2, 10, 9.8, 21, (150, 156, 170)); d.poly([(9, 0.4), (17.4, 14), (0.6, 14)], (220, 50, 60)); d.poly([(9, 3.4), (14.6, 12.6), (3.4, 12.6)], (250, 246, 236))
    d.ell(9, 9.4, 2.8, 2, (240, 236, 220)); d.ell(9, 9.4, 2.4, 1.7, (200, 40, 70)); d.ell(9, 9.4, 0.8, 1.6, (30, 10, 20))
small("mob_sign", 18, 21, m_sign)
def m_lamp(d):
    d.rect(8, 9, 10, 22, (70, 72, 92)); d.rect(5.4, 20.4, 12.6, 22, (70, 72, 92)); d.poly([(4, 2.4), (14, 2.4), (12.4, 0.4), (5.6, 0.4)], (70, 72, 92)); d.poly([(4.4, 2.4), (13.6, 2.4), (11.8, 10), (6.2, 10)], (255, 226, 130)); d.poly([(6, 3), (9, 3), (8.4, 9), (6.8, 9)], (255, 250, 214)); face(d, 9, 6, 0.7)
small("mob_lamp", 18, 23, m_lamp)
def m_clock(d):
    d.rect(5, 22, 27, 32, (110, 70, 56)); d.poly([(3, 9), (16, 0.4), (29, 9), (29, 23), (3, 23)], (142, 92, 68)); d.ell(16, 13, 9.4, 9.4, (222, 184, 96)); d.ell(16, 13, 8, 8, (250, 244, 226))
    for a in range(12): d.ell(16 + math.cos(a * math.tau / 12) * 6.6, 13 + math.sin(a * math.tau / 12) * 6.6, 0.55, 0.55, (90, 70, 80))
    d.line([(16, 13), (16, 7.6)], (60, 40, 60), 1); d.line([(16, 13), (19.6, 15)], (60, 40, 60), 1.2); d.rect(10, 24.6, 22, 31, (60, 36, 40)); d.line([(16, 24), (18, 28)], (222, 184, 96), 0.8); d.ell(18.2, 28.6, 1.7, 1.7, (240, 206, 120))
small("mob_clock", 32, 33, m_clock)
def m_gapfly(d):
    for m in (-1, 1):
        d.poly([(10, 9), (10 + 8 * m, 1), (10 + 9.4 * m, 8), (10 + 6 * m, 11), (10 + 6 * m, 16), (10 + m, 12)], (84, 40, 130)); d.ell(10 + 5.6 * m, 6, 2.2, 1.7, (240, 236, 220)); d.ell(10 + 5.6 * m, 6, 1, 1.4, (210, 40, 80))
    d.ell(10, 9, 1.3, 5, (30, 16, 44)); d.poly([(8, 3), (10, 5), (12, 3), (12, 6), (10, 5), (8, 6)], (220, 60, 80))
small("mob_gapfly", 20, 18, m_gapfly)
# ---- 第一、二章的第二组小怪
def m_drop(d):
    d.poly([(9, 0.6), (12.4, 6), (5.6, 6)], (110, 180, 250)); d.ell(9, 11, 7.2, 7, (90, 160, 246)); d.ell(9, 12, 5.4, 5.2, (140, 204, 255)); d.ell(6, 8, 1.6, 2.2, WHITE); face(d, 9, 12, 0.95)
small("mob_drop", 18, 19, m_drop)
def m_icicle(d):
    d.poly([(3, 2), (15, 2), (12, 11), (9, 20.4), (6, 11)], (150, 214, 250)); d.poly([(3, 2), (8, 2), (8.4, 17), (6, 11)], (214, 242, 255)); d.poly([(1.6, 0.6), (16.4, 0.6), (15, 4), (12, 2.8), (9, 4.6), (6, 2.8), (3, 4)], WHITE); face(d, 9.4, 7.6, 0.85, (30, 60, 110))
small("mob_icicle", 18, 21, m_icicle)
def m_snowman(d):
    d.ell(16, 23, 11, 9, (226, 238, 250)); d.ell(16, 22, 9.6, 7.8, WHITE); d.ell(16, 10.6, 7.6, 7, (226, 238, 250)); d.ell(16, 10, 6.8, 6.2, WHITE)
    d.poly([(9, 5.6), (23, 5.6), (20.4, 0.8), (11.6, 0.8)], (70, 110, 200)); d.rect(8, 5, 24, 6.6, (50, 80, 160)); d.poly([(10, 15), (22, 15), (22.6, 18), (9.4, 18)], (70, 190, 230)); d.poly([(20, 17), (23.6, 17), (24, 24), (20.6, 24)], (60, 170, 214))
    for m in (-1, 1): d.ell(16 + 2.8 * m, 9.6, 1, 1.3, (40, 30, 46)); d.line([(16 + 10 * m, 21), (16 + 14.6 * m, 15)], (120, 84, 60), 1.1); d.line([(16 + 13 * m, 17.4), (16 + 15 * m, 18.4)], (120, 84, 60), 0.8)
    d.poly([(16, 10.6), (16, 12.6), (11.4, 12.4)], (250, 150, 60))
    for y in (21, 25): d.ell(16, y, 1, 1, (70, 110, 200))
small("mob_snowman", 32, 33, m_snowman)
def m_dragonfly(d):
    for m in (-1, 1): d.poly([(10, 6), (10 + 9.4 * m, 2.4), (10 + 9 * m, 6)], (190, 226, 250)); d.poly([(10, 7.4), (10 + 8.4 * m, 8), (10 + 7 * m, 11)], (160, 206, 244)); d.ell(10 + 2 * m, 3.4, 1.9, 2, (50, 150, 120))
    d.line([(10, 5), (10, 18)], (60, 130, 200), 2.2)
    for y in (9.6, 12.4, 15.2): d.line([(9, y), (11, y)], (30, 70, 130), 0.7)
    d.ell(10, 5.6, 2.2, 2.6, (70, 150, 220))
small("mob_dragonfly", 20, 19, m_dragonfly)
def m_teacup(d):
    d.ell(15.8, 11, 3.2, 3.4, (240, 236, 244)); d.ell(15.8, 11, 1.7, 1.9, (90, 60, 90)); d.poly([(2, 7), (16, 7), (14, 15), (11.4, 17.4), (6.6, 17.4), (4, 15)], (250, 246, 250)); d.ell(9, 7, 7, 2.4, (232, 220, 232)); d.ell(9, 7.2, 5.8, 1.7, (180, 60, 50))
    d.ell(9, 18, 7, 1.5, (240, 230, 240)); d.line([(3, 9.4), (15, 9.4)], (210, 60, 90), 0.7); face(d, 8.8, 12, 0.85); d.line([(6.4, 4.4), (7.4, 2.6), (6.4, 0.8)], (255, 240, 240), 0.8); d.line([(11, 4.4), (12, 2.6), (11, 0.8)], (255, 240, 240), 0.8)
small("mob_teacup", 20, 20, m_teacup)
def m_candle(d):
    g = (222, 184, 96)
    d.line([(3.4, 12), (3.4, 15), (9, 17), (14.6, 15), (14.6, 12)], g, 1.3); d.rect(8.2, 11, 9.8, 21, g); d.poly([(4.6, 22), (13.4, 22), (11, 19.6), (7, 19.6)], g)
    for x, y in ((3.4, 7), (9, 5.4), (14.6, 7)): d.rect(x - 1.5, y, x + 1.5, y + 5.4, (250, 244, 230)); d.poly([(x, y - 5), (x + 1.9, y - 1.4), (x, y + 0.4), (x - 1.9, y - 1.4)], (250, 130, 50)); d.poly([(x, y - 3), (x + 1, y - 1), (x, y), (x - 1, y - 1)], (255, 236, 130))
    face(d, 9, 13.6, 0.55)
small("mob_candle", 18, 22, m_candle)
def m_armor(d):
    c = (150, 158, 182); k = dark(c, 0.68)
    d.poly([(9, 14), (21, 14), (24, 20), (21, 30), (9, 30), (6, 20)], c); d.poly([(15, 14), (21, 14), (24, 20), (21, 30), (15, 30)], k)
    for m in (-1, 1): d.ell(15 + 8.6 * m, 16.4, 4, 3.6, light(c, 0.2)); d.ell(15 + 10 * m, 22.6, 2.4, 2.8, k)
    d.poly([(9, 12), (9, 6), (15, 2.4), (21, 6), (21, 12), (15, 15)], light(c, 0.18)); d.poly([(15, 2.4), (21, 6), (21, 12), (15, 15)], c); d.rect(10, 7.6, 20, 10, (40, 26, 44)); d.ell(12.6, 8.8, 1, 1, (255, 80, 90)); d.ell(17.4, 8.8, 1, 1, (255, 80, 90))
    d.poly([(15, 3), (13, 0.6), (18, 0.4), (22, 4), (18, 3)], (210, 40, 60)); d.poly([(13.6, 18), (16.4, 18), (16.4, 26), (15, 28), (13.6, 26)], (200, 50, 70))
    d.rect(26.6, 5, 28, 22, (226, 234, 246)); d.rect(24.8, 21.6, 29.8, 23, (222, 184, 96)); d.rect(26.6, 23, 28, 26.4, (120, 80, 60))
small("mob_armor", 31, 32, m_armor)
def m_tcard(d):
    d.poly([(4, 1), (14, 3), (12, 18), (2, 16)], (250, 240, 220)); d.poly([(5, 2.6), (12.6, 4.2), (11, 16.4), (3.4, 14.8)], (96, 60, 160)); d.poly([(8.2, 5), (9.4, 8), (12, 9), (9, 10.4), (7.8, 13.8), (6.8, 10.4), (4.4, 9), (7.2, 8)], (250, 214, 110)); d.ell(8.1, 9.4, 1, 1.3, (60, 20, 60))
small("mob_tcard", 16, 19, m_tcard)
def m_potion(d):
    d.rect(7, 0.8, 11, 3.4, (150, 100, 64)); d.rect(7.4, 3, 10.6, 8, (214, 236, 240)); d.ell(9, 13, 7, 6.4, (214, 236, 240)); d.poly([(2.4, 12), (15.6, 12), (14, 17), (9, 19), (4, 17)], (110, 210, 110)); d.ell(9, 12, 6.4, 1.4, (170, 240, 150))
    d.ell(5.4, 10, 1.2, 1.8, WHITE); face(d, 9, 14.4, 0.85); d.ell(12.4, 9.4, 1, 1, (170, 240, 150)); d.ell(10.8, 6.6, 0.7, 0.7, (170, 240, 150))
small("mob_potion", 18, 20, m_potion)
def m_beetle(d):
    c = (110, 60, 46)
    for m in (-1, 1):
        for y in (9, 12.4, 15.6): d.line([(10, y), (10 + 8 * m, y + 1.6 - (12 - y) * 0.4)], dark(c, 0.6), 1)
    d.ell(10, 13.4, 6.2, 6.6, c); d.line([(10, 8), (10, 19.6)], dark(c, 0.55), 0.7); d.ell(7.6, 11.4, 1.7, 2.6, light(c, 0.35)); d.ell(10, 7.4, 4.4, 2.8, dark(c, 0.75))
    d.line([(10, 6), (10, 2.4)], dark(c, 0.75), 1.6); d.line([(10, 2.6), (7.4, 0.8)], dark(c, 0.75), 1.2); d.line([(10, 2.6), (12.6, 0.8)], dark(c, 0.75), 1.2); d.ell(7.6, 7, 0.8, 0.9, YEL); d.ell(12.4, 7, 0.8, 0.9, YEL)
small("mob_beetle", 20, 21, m_beetle)
def m_owl(d):
    c = (142, 104, 78)
    for m in (-1, 1): d.poly([(16 + 6 * m, 6), (16 + 9 * m, 0.6), (16 + 2 * m, 4)], c); d.poly([(16 + 8 * m, 12), (16 + 14 * m, 18), (16 + 9 * m, 28)], dark(c, 0.7)); d.poly([(16 + 2 * m, 30), (16 + 6 * m, 30), (16 + 4 * m, 32.4)], (240, 180, 70))
    d.ell(16, 18, 10.4, 12.6, c); d.ell(16, 22, 7, 8, light(c, 0.5))
    for y in (19, 22.4, 25.8):
        for x in (12.6, 16, 19.4): d.poly([(x - 1.2, y), (x + 1.2, y), (x, y + 1.8)], c)
    for m in (-1, 1): d.ell(16 + 4.2 * m, 11, 4.6, 4.6, light(c, 0.7)); d.ell(16 + 4 * m, 11, 3.2, 3.2, (250, 210, 80)); d.ell(16 + 3.8 * m, 11, 1.6, 1.9, (40, 30, 46)); d.ell(16 + 3.4 * m, 10.2, 0.6, 0.7, WHITE)
    d.poly([(14.6, 13.4), (17.4, 13.4), (16, 16.4)], (240, 180, 70))
small("mob_owl", 32, 33, m_owl)
def m_moth(d):
    for m in (-1, 1):
        d.poly([(10, 7), (10 + 8 * m, 2), (10 + 9.4 * m, 8), (10 + 6 * m, 11)], (214, 196, 150)); d.poly([(10, 9), (10 + 6 * m, 11), (10 + 5.4 * m, 16), (10 + 1.6 * m, 13)], (178, 156, 120)); d.ell(10 + 6 * m, 6.6, 1.8, 1.7, (120, 70, 110)); d.ell(10 + 6 * m, 6.6, 0.8, 0.8, (250, 230, 150)); d.line([(10, 5), (10 + 3.4 * m, 1)], (120, 96, 80), 0.7)
    d.ell(10, 9.6, 1.9, 5, (240, 230, 204))
small("mob_moth", 20, 18, m_moth)
def m_wcan(d):
    c = (100, 180, 150)
    d.line([(4, 6), (10, 1.8), (15, 6)], dark(c, 0.7), 1.3); d.poly([(4, 6), (15, 6), (16, 17.4), (3, 17.4)], c); d.poly([(11, 6), (15, 6), (16, 17.4), (12, 17.4)], dark(c, 0.8)); d.ell(9.5, 6, 5.6, 1.6, dark(c, 0.55))
    d.line([(15, 13.4), (19.6, 7)], dark(c, 0.8), 1.8); d.poly([(17.6, 6.8), (20.4, 4.4), (22, 7.4), (20, 8.8)], light(c, 0.3)); face(d, 8.6, 11.4, 0.9)
small("mob_wcan", 22, 18, m_wcan)
def m_tulip(d):
    d.line([(9, 11), (9, 21)], (80, 150, 84), 1.5); d.poly([(9, 19), (15.6, 12.4), (14, 19.6)], (96, 176, 96)); d.poly([(9, 20), (2.4, 14), (4, 20.4)], (96, 176, 96))
    d.poly([(3, 2), (6.4, 5), (9, 0.8), (11.6, 5), (15, 2), (15, 9), (12, 13), (6, 13), (3, 9)], (236, 90, 130)); d.poly([(6.4, 5), (9, 0.8), (11.6, 5), (11, 12.6), (7, 12.6)], (250, 150, 176)); face(d, 9, 8, 0.85)
small("mob_tulip", 18, 22, m_tulip)
def m_hedge(d):
    c = (74, 140, 76)
    d.poly([(9, 28), (23, 28), (21, 33), (11, 33)], (190, 110, 80)); d.rect(8, 26.6, 24, 29, (210, 130, 94))
    for m in (-1, 1): d.ell(16 + 4 * m, 5.6, 2.6, 5.6, c); d.ell(16 + 4 * m, 6, 1.2, 3.8, light(c, 0.35)); d.ell(16 + 9 * m, 20, 3, 4, dark(c, 0.8))
    d.ell(16, 20.6, 9.4, 7.6, c); d.ell(16, 13, 8, 6.4, light(c, 0.12))
    for x, y in ((11, 18), (20, 23), (14, 24), (21, 17), (12, 10), (19, 9.4)): d.ell(x, y, 1.6, 1.2, light(c, 0.3))
    for x, y in ((9.6, 21), (22.6, 20.4), (17, 20)): d.ell(x, y, 1.7, 1.6, (220, 50, 76)); d.ell(x, y, 0.7, 0.7, (255, 170, 184))
    face(d, 16, 13, 1.5, (30, 50, 36))
small("mob_hedge", 32, 34, m_hedge)
def m_bee(d):
    for m in (-1, 1): d.ell(9 + 5 * m, 4.8, 3.8, 2.8, (214, 234, 250))
    d.ell(9, 9.6, 5.2, 6, (250, 204, 70)); d.poly([(4.4, 9), (13.6, 9), (13.8, 11), (4.2, 11)], (60, 44, 50)); d.poly([(5, 13), (13, 13), (11.8, 14.6), (6.2, 14.6)], (60, 44, 50)); d.poly([(8, 15), (10, 15), (9, 18.4)], (60, 44, 50)); face(d, 9, 6.4, 0.7)
small("mob_bee", 18, 19, m_bee)
def m_block(d):
    d.rect(1, 9, 9, 17, (90, 150, 230)); d.rect(10, 9, 18, 17, (240, 90, 90)); d.rect(5.4, 0.8, 13.6, 9, (250, 206, 90))
    d.rect(1, 9, 9, 10.2, (150, 196, 250)); d.rect(10, 9, 18, 10.2, (250, 160, 160)); d.rect(5.4, 0.8, 13.6, 2, (255, 236, 160)); face(d, 9.5, 5.2, 0.9)
    d.poly([(5, 11.4), (7.4, 15.6), (2.6, 15.6)], WHITE); d.ell(14, 13.6, 2.3, 2.3, WHITE); d.ell(14, 13.6, 1.1, 1.1, (240, 90, 90))
small("mob_block", 19, 18, m_block)
def m_key(d):
    g = (222, 184, 96)
    d.ell(9, 5.6, 5.6, 5.2, g); d.ell(9, 5.6, 3.6, 3.2, (110, 50, 70)); d.ell(9, 5.6, 2, 2.2, WHITE); d.ell(9, 5.8, 1.1, 1.3, (210, 40, 70)); d.rect(8, 10.4, 10, 21, g); d.rect(9.6, 14, 13.6, 15.8, g); d.rect(9.6, 18, 14.6, 20, g); d.rect(8, 10.4, 8.8, 21, light(g, 0.4))
    for m in (-1, 1): d.poly([(9 + 4.6 * m, 5), (9 + 8.6 * m, 1.6), (9 + 8 * m, 6.6)], (150, 60, 100))
small("mob_key", 18, 22, m_key)
def m_jackbox(d):
    d.rect(5, 19, 27, 33, (120, 60, 170)); d.rect(5, 19, 27, 21, (160, 100, 210)); d.poly([(16, 22), (20.6, 27), (16, 32), (11.4, 27)], (250, 206, 90)); d.poly([(5, 19), (27, 19), (30, 14.6), (26, 14.6)], (90, 44, 134))
    d.line([(12, 19), (20, 17.6), (12, 16), (20, 14.6)], (200, 206, 220), 1.2); d.ell(16, 9.4, 6.6, 6, (250, 236, 220)); d.poly([(9.4, 8), (6, 2.6), (12, 4.4), (16, 0.6), (20, 4.4), (26, 2.6), (22.6, 8), (16, 5.4)], (230, 60, 90))
    for x, y in ((6, 2.6), (16, 0.9), (26, 2.6)): d.ell(x, y + 0.5, 1.3, 1.3, (250, 206, 90))
    for m in (-1, 1): d.poly([(16 + 2.8 * m, 7), (16 + 4.2 * m, 9), (16 + 2.8 * m, 11), (16 + 1.4 * m, 9)], (40, 30, 46))
    d.ell(16, 11, 1.2, 1.1, (230, 60, 70)); d.line([(12.6, 12.4), (16, 14), (19.4, 12.4)], (40, 30, 46), 0.8)
small("mob_jackbox", 32, 34, m_jackbox)
def m_daruma(d):
    d.ell(9.5, 9.6, 8.4, 8.4, (214, 44, 50)); d.ell(9.5, 8.4, 5.8, 4.8, (250, 232, 210))
    for m in (-1, 1): d.ell(9.5 + 2.6 * m, 8, 1.9, 1.9, WHITE); d.ell(9.5 + 2.6 * m, 8, 0.9, 0.9, (30, 20, 30)); d.line([(9.5 + 0.8 * m, 5.6), (9.5 + 5 * m, 4.8)], (30, 20, 30), 1.1)
    d.line([(7, 11), (9.5, 10.4), (12, 11)], (30, 20, 30), 0.8); d.line([(5, 14.4), (9.5, 16), (14, 14.4)], (250, 206, 90), 0.9)
small("mob_daruma", 19, 19, m_daruma)
def m_dango(d):
    d.line([(9, 1), (9, 22)], (190, 150, 100), 1.2)
    for y, c in ((4.4, (250, 160, 186)), (10, (252, 248, 236)), (15.6, (140, 200, 120))): d.ell(9, y, 4.8, 3.5, c); d.ell(7.4, y - 1.2, 1.4, 0.8, light(c, 0.6))
    face(d, 9, 10, 0.8)
small("mob_dango", 18, 23, m_dango)
def m_tanuki(d):
    c = (150, 104, 72)
    d.ell(16, 23, 10.4, 9.4, c); d.ell(16, 25, 7.6, 7, (240, 222, 190)); d.ell(16, 11.6, 8, 6.8, c)
    for m in (-1, 1): d.ell(16 + 6 * m, 6.4, 2.4, 2.6, c); d.ell(16 + 3.8 * m, 11.6, 3, 2.4, (80, 54, 48)); d.ell(16 + 3.4 * m, 11.4, 1.3, 1.4, WHITE); d.ell(16 + 3.2 * m, 11.6, 0.7, 0.9, (30, 20, 30)); d.ell(16 + 6 * m, 31.6, 3, 1.7, dark(c, 0.7))
    d.poly([(5, 7), (27, 7), (16, 0.6)], (222, 190, 120)); d.line([(5, 7), (27, 7)], (170, 134, 80), 0.9); d.ell(16, 14, 3, 2.2, (240, 222, 190)); d.ell(16, 13.2, 1.1, 0.8, (30, 20, 30))
    d.ell(26.4, 23, 3, 3.6, (236, 236, 226)); d.rect(25.4, 17.6, 27.4, 20, (236, 236, 226)); d.line([(24.6, 23.4), (28.2, 23.4)], (70, 100, 170), 1); d.ell(16, 25.6, 0.8, 0.8, (180, 130, 100))
small("mob_tanuki", 32, 34, m_tanuki)
def m_sparrow(d):
    c = (166, 108, 70)
    for m in (-1, 1): d.poly([(10 + 3 * m, 7), (10 + 9.4 * m, 2.4), (10 + 7 * m, 10)], dark(c, 0.75))
    d.poly([(8, 14), (12, 14), (13, 18), (7, 18)], dark(c, 0.6)); d.ell(10, 9.4, 5, 6, c); d.ell(10, 11.6, 3.6, 3.8, (246, 232, 212)); d.poly([(8.6, 7.6), (11.4, 7.6), (10, 10)], (90, 70, 60))
    for m in (-1, 1): d.ell(10 + 2.4 * m, 6.6, 0.8, 1, (30, 20, 30)); d.ell(10 + 3.6 * m, 8.8, 1, 0.8, (90, 60, 50))
small("mob_sparrow", 20, 19, m_sparrow)
def m_sensu(d):
    n = 7
    for i in range(n):
        a, z = math.pi + i * math.pi / n, math.pi + (i + 1) * math.pi / n
        d.poly([(11, 14), (11 + math.cos(a) * 10, 14 + math.sin(a) * 12), (11 + math.cos(z) * 10, 14 + math.sin(z) * 12)], (250, 190, 214) if i % 2 else (240, 150, 190))
    for x, y in ((6, 7.6), (15.6, 6.4), (11, 4.6)): d.ell(x, y, 1.3, 1.2, WHITE)
    d.ell(11, 14, 3.4, 3, (90, 60, 130)); d.poly([(10, 16), (12, 16), (13.4, 20), (8.6, 20)], (140, 100, 190)); face(d, 11, 9.8, 0.8)
small("mob_sensu", 22, 21, m_sensu)
def m_ghostsword(d):
    d.ell(9, 8, 5.6, 5.4, (226, 240, 250)); d.poly([(4, 9), (14, 9), (13, 15), (9, 20), (8, 15)], (206, 226, 244)); face(d, 9, 8, 0.9)
    d.poly([(15, 1), (16.6, 3), (16.4, 15), (14.8, 15)], (220, 232, 250)); d.rect(13.4, 15, 17.8, 16.2, (222, 184, 96)); d.rect(14.8, 16.2, 16.4, 21, (70, 120, 90)); d.poly([(5, 3.6), (9, 5), (13, 3.6), (12, 6), (9, 5), (6, 6)], (40, 50, 60))
small("mob_ghostsword", 19, 21, m_ghostsword)
def m_toro(d):
    c = (168, 172, 184)
    d.poly([(9, 34), (23, 34), (20.6, 30), (11.4, 30)], dark(c, 0.7)); d.rect(13, 21, 19, 31, c); d.rect(16.4, 21, 19, 31, dark(c, 0.8)); d.poly([(8, 21), (24, 21), (21, 23.6), (11, 23.6)], dark(c, 0.86)); d.rect(9.6, 12, 22.4, 21, c)
    d.rect(11.4, 13.4, 20.6, 20, (255, 206, 120)); d.ell(16, 16.6, 3.4, 3, (255, 244, 200)); face(d, 16, 16.4, 1.1); d.poly([(3.4, 12), (28.6, 12), (22, 5.6), (10, 5.6)], c); d.poly([(16, 5.6), (22, 5.6), (28.6, 12), (16, 12)], dark(c, 0.82)); d.ell(16, 3.8, 2.4, 3, light(c, 0.2))
    for x, y in ((8, 10), (21, 8), (25, 11)): d.ell(x, y, 1.4, 1, (250, 180, 206))
small("mob_toro", 32, 35, m_toro)
def m_sakura(d):
    for a in range(5): x, y = 9 + math.cos(a * 1.2566 - 1.5708) * 4.8, 9 + math.sin(a * 1.2566 - 1.5708) * 4.8; d.ell(x, y, 3.6, 3.6, (250, 176, 206)); d.ell(x, y, 2, 2, (255, 214, 230))
    d.ell(9, 9, 3.4, 3.4, (255, 232, 240)); face(d, 9, 9, 0.75)
small("mob_sakura", 18, 18, m_sakura)
def m_sotoba(d):
    d.poly([(5, 22), (5, 5), (6.4, 4), (5, 2.6), (8, 0.6), (11, 2.6), (9.6, 4), (11, 5), (11, 22)], (214, 184, 134)); d.poly([(8.6, 1), (11, 2.6), (9.6, 4), (11, 5), (11, 22), (9, 22)], (178, 146, 100))
    for y in (13.4, 16, 18.6): d.line([(6.4, y), (9.6, y)], (60, 44, 50), 0.9); d.line([(8, y - 0.8), (8, y + 1)], (60, 44, 50), 0.6)
    face(d, 8, 8.6, 0.75)
    for m in (-1, 1): d.ell(8 + 6 * m, 12, 1.8, 2.4, (130, 190, 255))
small("mob_sotoba", 16, 22, m_sotoba)
def m_higan(d):
    d.line([(10, 9), (10, 21)], (90, 150, 90), 1.4); r = (226, 40, 56)
    for m in (-1, 1):
        for a, l in ((0.1, 8.6), (0.55, 8.8), (1.0, 8.2)): x, y = 10 + math.cos(-a) * l * m, 9 + math.sin(-a) * l; d.line([(10, 9.4), (10 + (x - 10) * 0.7, y + 1.6), (x, y - 0.6)], r, 1.5)
        d.line([(10, 10), (10 + 5 * m, 13), (10 + 8 * m, 11.6)], dark(r, 0.8), 1.2)
    d.ell(10, 9, 3.4, 3.2, (250, 96, 100)); face(d, 10, 8.8, 0.75)
small("mob_higan", 20, 22, m_higan)
def m_tomb(d):
    c = (136, 142, 160)
    d.rect(4, 28, 28, 33, dark(c, 0.65)); d.rect(7, 24, 25, 29, dark(c, 0.82)); d.poly([(9, 25), (9, 5), (12, 1.6), (20, 1.6), (23, 5), (23, 25)], c); d.poly([(18, 1.6), (20, 1.6), (23, 5), (23, 25), (18.6, 25)], dark(c, 0.8)); d.line([(10.4, 24), (10.4, 5.6)], light(c, 0.35), 0.8)
    for m in (-1, 1): d.ell(15.6 + 3 * m, 9, 2, 2.4, (40, 40, 60)); d.ell(15.6 + 3 * m, 9.2, 0.9, 1.1, (130, 200, 255)); d.poly([(16 + 12 * m, 20), (16 + 14 * m, 24.6), (16 + 12 * m, 28), (16 + 10 * m, 24.6)], (110, 180, 255)); d.ell(16 + 12 * m, 25, 1, 1.5, (226, 244, 255))
    for y in (15, 18, 21): d.line([(13, y), (18, y)], (70, 74, 96), 1)
    d.ell(11, 23.4, 2.4, 1.3, (100, 140, 90)); d.ell(21, 3.6, 2, 1.1, (100, 140, 90))
small("mob_tomb", 32, 34, m_tomb)
def m_wsnake(d):
    c = (246, 246, 250)
    d.line([(3, 18), (8, 19.4), (15, 18.4), (16, 15), (11, 13.4), (5, 13), (4, 9.6), (8, 7.4)], (200, 206, 224), 4.2); d.line([(3, 17.6), (8, 18.8), (15, 17.8), (15.6, 15), (11, 13), (5.4, 12.6), (4.6, 9.6), (8, 7)], c, 2.8); d.ell(11, 5.8, 5.4, 4.2, c)
    d.ell(9.6, 5.2, 1, 1.3, (214, 40, 60)); d.ell(13.6, 5.2, 1, 1.3, (214, 40, 60)); d.line([(12, 8.8), (12, 11.4)], (230, 60, 80), 0.7); d.poly([(8, 2.6), (11, 0.6), (14, 2.6)], (110, 190, 130))
small("mob_wsnake", 19, 21, m_wsnake)
def m_gohei(d):
    d.rect(9.2, 1, 10.8, 22, (178, 130, 84)); d.ell(10, 5, 4.4, 3.8, (252, 250, 246)); face(d, 10, 5, 0.85)
    for m in (-1, 1): d.poly([(10 + 1 * m, 7), (10 + 6 * m, 8), (10 + 4.4 * m, 11), (10 + 8.4 * m, 12), (10 + 6.4 * m, 15), (10 + 9.4 * m, 16.4), (10 + 6 * m, 20), (10 + 3.4 * m, 15.6), (10 + 4.6 * m, 13), (10 + 1.4 * m, 11.4)], (252, 250, 246)); d.line([(10 + 4.4 * m, 11), (10 + 1.6 * m, 11.4)], (190, 194, 214), 0.6)
    d.line([(6.6, 2.2), (13.4, 2.2)], (214, 40, 60), 1.2)
small("mob_gohei", 20, 22, m_gohei)
def m_cog(d):
    c = (110, 150, 170)
    for a in range(10): x, y = 16 + math.cos(a * math.tau / 10) * 12, 16 + math.sin(a * math.tau / 10) * 12; d.ell(x, y, 3, 3, dark(c, 0.75))
    d.ell(16, 16, 12, 12, c); d.ell(15, 15, 9.6, 9.6, light(c, 0.2)); d.ell(16, 16, 7.6, 7.6, (50, 70, 90)); d.ell(16, 16, 6, 6, (120, 230, 190)); d.ell(14, 13.6, 1.8, 1.4, WHITE); face(d, 16, 16.6, 1.3)
    for a in range(5): d.ell(16 + math.cos(a * 1.2566 + 0.3) * 9.8, 16 + math.sin(a * 1.2566 + 0.3) * 9.8, 1, 1, (222, 184, 96))
small("mob_cog", 32, 32, m_cog)
def m_momiji(d):
    pts = []
    for i in range(14): a = math.pi / 2 + i * math.tau / 14; r = 8.6 if i % 2 else 4.2; pts.append((9 + math.cos(a) * r, 8.8 + math.sin(a) * r))
    d.poly(pts, (232, 96, 46)); d.ell(9, 8.8, 4.4, 4.4, (246, 134, 66)); d.line([(9, 12), (9, 18.4)], (150, 60, 40), 1.1); face(d, 9, 8.6, 0.75)
small("mob_momiji", 18, 19, m_momiji)
def b_train(d):   # 广重号：车头（朝上）
    d.poly([(3, 44), (3, 14), (7, 4), (13, 0.6), (19, 4), (23, 14), (23, 44)], (236, 240, 248)); d.poly([(17, 44), (17, 3), (19, 4), (23, 14), (23, 44)], (196, 202, 222))
    d.poly([(7, 15), (9, 7), (13, 4.6), (17, 7), (19, 15)], (60, 80, 130)); d.poly([(8.4, 14), (10, 8), (12.4, 6), (12.4, 14)], (140, 180, 230))
    d.rect(3, 22, 6, 44, (90, 60, 170)); d.rect(20, 22, 23, 44, (90, 60, 170)); d.rect(9, 20, 17, 42, (214, 220, 234)); d.ell(6.2, 13.4, 1.4, 1.8, YEL); d.ell(19.8, 13.4, 1.4, 1.8, YEL)
small("train", 26, 45, b_train)
def b_car(d):   # 广重号：车厢（全景车窗）
    d.rect(3, 0.6, 23, 40, (236, 240, 248)); d.rect(17, 0.6, 23, 40, (196, 202, 222)); d.rect(3, 0.6, 6, 40, (90, 60, 170)); d.rect(20, 0.6, 23, 40, (90, 60, 170))
    for i in range(3): d.rect(8, 4 + i * 12, 18, 13 + i * 12, (60, 80, 130)); d.poly([(8, 13 + i * 12), (8, 8 + i * 12), (12, 4 + i * 12), (15, 4 + i * 12)], (150, 190, 236))
small("train_car", 26, 41, b_car)
def b_orb(d):
    d.ell(5, 5, 4.6, 4.6, RED); d.ell(5, 5, 3.4, 3.4, (255, 190, 196)); d.ell(5, 5, 2.2, 2.2, WHITE)
small("orb", 10, 10, b_orb, False)
def b_hit(d):
    d.ell(3, 3, 2.9, 2.9, RED); d.ell(3, 3, 1.9, 1.9, WHITE)
small("hitbox", 6, 6, b_hit, False)
def b_heart(d):
    d.ell(2.6, 2.6, 2.4, 2.4, RED); d.ell(6.4, 2.6, 2.4, 2.4, RED); d.poly([(0.4, 3.4), (8.6, 3.4), (4.5, 8.2)], RED)
    d.ell(2.2, 2.1, 0.9, 0.9, (255, 190, 196))
small("heart", 9, 9, b_heart)
def b_yy(d):
    d.ell(5, 5, 4.6, 4.6, WHITE); d.d.pieslice([0.4 * S, 0.4 * S, 9.6 * S - 1, 9.6 * S - 1], -90, 90, fill=rgba(RED))
    d.ell(5, 2.7, 2.3, 2.3, RED); d.ell(5, 7.3, 2.3, 2.3, WHITE); d.ell(5, 2.7, 0.8, 0.8, WHITE); d.ell(5, 7.3, 0.8, 0.8, RED)
small("yinyang", 10, 10, b_yy)
def b_coin(d):   # 方孔铜钱：与白芯圆形敌弹明显不同
    d.ell(4, 4, 3.6, 3.6, (206, 146, 36)); d.ell(4, 4, 2.9, 2.9, YEL); d.rect(3, 3, 5, 5, (120, 80, 24))
small("coin", 8, 8, b_coin)

# ------------------------------------------------------------------ 敌弹图集（每格 16 单位）
# 行 = 形状：0小圆 1大圆 2米粒 3小刀 4星弹 5蝴蝶 6札弹；列 = 颜色：0红 1蓝 2绿 3粉 4紫 5青 6白
COLS = [(240, 60, 70), (70, 120, 250), (70, 210, 100), (255, 130, 200), (175, 90, 245), (90, 220, 240), (225, 228, 240)]
atlas = Dr(16 * len(COLS), 16 * 8, S)
for i, c in enumerate(COLS):
    ox = i * 16 + 8
    dk = dark(c, 0.5)
    atlas.ell(ox, 8, 4.3, 4.3, dk); atlas.ell(ox, 8, 3.5, 3.5, c); atlas.ell(ox, 8, 2.0, 2.0, WHITE)
    atlas.ell(ox, 24, 7.3, 7.3, dk); atlas.ell(ox, 24, 6.4, 6.4, c); atlas.ell(ox, 24, 4.2, 4.2, WHITE)
    atlas.ell(ox, 40, 2.6, 5.4, dk); atlas.ell(ox, 40, 1.9, 4.6, c); atlas.ell(ox, 40, 0.9, 3.0, WHITE)
    # 小刀（刀尖朝上）
    atlas.poly([(ox, 49.2), (ox + 2.2, 54), (ox + 1.6, 59), (ox - 1.6, 59), (ox - 2.2, 54)], dk)
    atlas.poly([(ox, 50.2), (ox + 1.4, 54), (ox + 0.9, 58.4), (ox - 0.9, 58.4), (ox - 1.4, 54)], WHITE)
    atlas.line([(ox, 51), (ox, 58)], c, 0.5)
    atlas.rect(ox - 2.4, 59, ox + 2.4, 60.4, c); atlas.rect(ox - 0.8, 60.4, ox + 0.8, 63, dk)
    # 星弹
    pts = []
    for k in range(10):
        a2 = -math.pi / 2 + k * math.pi / 5
        rr = 5.2 if k % 2 == 0 else 2.4
        pts.append((ox + math.cos(a2) * rr, 72 + math.sin(a2) * rr))
    atlas.poly(pts, dk)
    pts2 = [(ox + (x - ox) * 0.78, 72 + (y - 72) * 0.78) for x, y in pts]
    atlas.poly(pts2, c); atlas.ell(ox, 72, 1.5, 1.5, WHITE)
    # 蝴蝶
    for m in (1, -1):
        atlas.poly([(ox, 87), (ox + m * 6.6, 82.4), (ox + m * 7.2, 86.6), (ox + m * 3, 89.4)], dk)
        atlas.poly([(ox, 88.6), (ox + m * 5.4, 89.6), (ox + m * 4.4, 93.6), (ox + m * 1.4, 92)], dk)
        atlas.poly([(ox + m * 0.6, 87.2), (ox + m * 5.8, 83.6), (ox + m * 6.2, 86.4), (ox + m * 2.8, 88.6)], c)
        atlas.poly([(ox + m * 0.6, 88.8), (ox + m * 4.6, 89.8), (ox + m * 3.8, 92.6), (ox + m * 1.4, 91.2)], c)
    atlas.ell(ox, 88.5, 0.9, 3.4, WHITE)
    # 札弹
    atlas.rect(ox - 2.6, 98.6, ox + 2.6, 109.4, dk); atlas.rect(ox - 2.0, 99.2, ox + 2.0, 108.8, WHITE)
    atlas.rect(ox - 2.0, 99.2, ox + 2.0, 100.6, c); atlas.rect(ox - 2.0, 107.4, ox + 2.0, 108.8, c); atlas.rect(ox - 0.6, 101.8, ox + 0.6, 106.2, c)
for i, c in enumerate(COLS):   # 第 7 行：人偶弹
    ox = i * 16 + 8
    dk = dark(c, 0.5)
    atlas.poly([(ox, 117.5), (ox + 5.4, 126.4), (ox - 5.4, 126.4)], dk)
    atlas.poly([(ox, 118.6), (ox + 4.2, 125.6), (ox - 4.2, 125.6)], c)
    atlas.ell(ox, 116.6, 3.9, 3.9, dk); atlas.ell(ox, 116.6, 3.1, 3.1, (255, 236, 214)); atlas.ell(ox, 115.2, 3.1, 1.9, c)
    atlas.ell(ox - 1.2, 117.2, 0.5, 0.7, K); atlas.ell(ox + 1.2, 117.2, 0.5, 0.7, K)
atlas.save("bullets")
# 使魔（护盾型敌人的护卫）
def b_fam(d):
    d.ell(5, 5, 4.6, 4.6, (120, 70, 190)); d.ell(5, 5, 3.4, 3.4, (190, 140, 255)); d.ell(5, 5, 1.6, 2.2, WHITE); d.ell(5, 5, 0.8, 1.6, (40, 20, 70))
small("familiar", 10, 10, b_fam)
spr("n_gap", ["..vvvvv..", ".vKKKKKv.", "vKKRWRKKv", "vKKWWWKKv", "vKKRWRKKv", ".vKKKKKv.", "..vvvvv..", "........."])
# 柔光（加法混合用）
g = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
for y in range(64):
    for x in range(64):
        d = math.hypot(x - 31.5, y - 31.5) / 32.0
        if d < 1:
            g.putpixel((x, y), (255, 255, 255, int(255 * (1 - d) ** 2.2)))
g.save(os.path.join(OUT, "glow.png"))
# 灵点
def b_point(d):
    d.poly([(3, 0), (6, 3.5), (3, 7), (0, 3.5)], (120, 230, 255)); d.poly([(3, 1.6), (4.4, 3.5), (3, 5.4), (1.6, 3.5)], WHITE)
small("point", 6, 7, b_point)
# P 点：红色方块 + 白色 P（和圆形敌弹、铜钱、灵点区分开）
def b_power(d):
    d.rect(0, 0, 8, 8, (150, 20, 30)); d.rect(0.6, 0.6, 7.4, 7.4, (235, 50, 60))
    d.rect(2.4, 1.6, 3.6, 6.6, WHITE); d.rect(3.6, 1.6, 5.4, 2.6, WHITE); d.rect(5.0, 2.2, 5.9, 4.0, WHITE); d.rect(3.6, 3.8, 5.4, 4.8, WHITE)
small("power", 8, 8, b_power)

# 图标底板
for name, c in (("tile_0", (70, 76, 110)), ("tile_1", (60, 110, 190)), ("tile_2", (200, 140, 40)), ("tile_w", (120, 60, 110))):
    d = Dr(16, 16, S)
    d.d.rounded_rectangle([0, 0, 16 * S - 1, 16 * S - 1], radius=3 * S, fill=rgba(dark(c, 0.55)))
    d.d.rounded_rectangle([S, S, 15 * S - 1, 15 * S - 1], radius=2 * S, fill=rgba(c))
    d.d.rounded_rectangle([2 * S, 2 * S, 14 * S - 1, 14 * S - 1], radius=2 * S, fill=rgba(dark(c, 0.45)))
    d.save(name)

# ------------------------------------------------------------------ 背景与插画（设计单位作画，自动 2 倍密度）
def grad(d, top, bottom, y0=0, y1=None, bands=10):
    y1 = d.h if y1 is None else y1
    for i in range(bands):
        k = i / (bands - 1)
        c = tuple(int(top[j] + (bottom[j] - top[j]) * k) for j in range(3))
        d.rect(0, y0 + (y1 - y0) * i / bands, d.w, y0 + (y1 - y0) * (i + 1) / bands + 1, c)
def stars(d, n, y1, seed):
    r = random.Random(seed)
    for i in range(n):
        x = r.uniform(0, d.w); y = r.uniform(0, y1); c = r.choice([(255, 255, 230), (160, 170, 220), (110, 110, 170)])
        d.rect(x, y, x + 0.5, y + 0.5, c)
def moon(d, cx, cy, r):
    d.ell(cx, cy, r + 3, r + 3, (58, 56, 108)); d.ell(cx, cy, r + 1.4, r + 1.4, (92, 88, 140)); d.ell(cx, cy, r, r, (252, 246, 204))
    d.ell(cx - r * 0.3, cy - r * 0.2, r * 0.26, r * 0.2, (232, 224, 174)); d.ell(cx + r * 0.35, cy + r * 0.3, r * 0.16, r * 0.13, (232, 224, 174))
def hills(d, y, amp, color, seed):
    r = random.Random(seed); ph = [r.uniform(0, 6.28) for _ in range(2)]
    pts = [(0, d.h)]
    for i in range(0, int(d.w * 2) + 1):
        x = i / 2
        pts.append((x, y + math.sin(x * 0.045 + ph[0]) * amp + math.sin(x * 0.11 + ph[1]) * amp * 0.4))
    pts.append((d.w, d.h))
    d.poly(pts, color)
def trees(d, y, n, color, seed):
    r = random.Random(seed)
    for i in range(n):
        x = r.uniform(0, d.w); hh = r.uniform(10, 22)
        d.poly([(x, y - hh), (x + hh * 0.3, y), (x - hh * 0.3, y)], color)
        d.poly([(x, y - hh * 0.6), (x + hh * 0.36, y + 1), (x - hh * 0.36, y + 1)], color)
        d.rect(x - 0.5, y, x + 0.5, y + 3, dark(color))
def torii(d, cx, base, s=1.0, color=(204, 56, 62)):
    w = 22 * s; h = 30 * s; t = max(2, 3 * s); dk = dark(color)
    d.rect(cx - w, base - h, cx - w + t, base, color); d.rect(cx + w - t, base - h, cx + w, base, color)
    d.rect(cx - w + t * 0.6, base - h, cx - w + t, base, dk); d.rect(cx + w - t * 0.4, base - h, cx + w, base, dk)
    d.poly([(cx - w - 7, base - h - t - 2.5), (cx + w + 7, base - h - t - 2.5), (cx + w + 5, base - h - t), (cx - w - 5, base - h - t)], (60, 44, 60))
    d.rect(cx - w - 5, base - h - t, cx + w + 5, base - h, color)
    d.rect(cx - w, base - h + t * 2, cx + w, base - h + t * 3, color)
    d.rect(cx - 1.2 * s, base - h, cx + 1.2 * s, base - h + t * 2, color)
def framed(d):
    c = (150, 135, 205)
    d.rect(0, 0, d.w, 0.5, c); d.rect(0, d.h - 0.5, d.w, d.h, c); d.rect(0, 0, 0.5, d.h, c); d.rect(d.w - 0.5, 0, d.w, d.h, c)
def put_char(d, name, x, y, k=1.8):
    d.paste(char_img(name, k), x, y)

SW, SH = 184, 64
def scene(name, build):
    d = Dr(SW, SH, S)
    build(d); framed(d); d.save(name)

def sc_shrine(d):
    grad(d, (14, 12, 40), (54, 36, 90)); stars(d, 60, 36, 1); moon(d, 150, 14, 7)
    hills(d, 44, 4, (24, 34, 50), 2); trees(d, 51, 16, (18, 46, 42), 3)
    d.rect(0, 52, SW, SH, (40, 46, 56)); d.poly([(76, 52), (108, 52), (116, SH), (68, SH)], (92, 92, 104))
    d.rect(83, 44, 101, 53, (126, 86, 56)); d.poly([(80, 44.5), (104, 44.5), (99, 39), (85, 39)], (74, 54, 66)); d.rect(88, 49, 96, 53, (64, 44, 34))
    torii(d, 92, 58, 0.95)
def sc_kappa(d):
    grad(d, (24, 50, 70), (70, 124, 120)); hills(d, 40, 5, (34, 78, 76), 5)
    d.rect(0, 50, SW, SH, (76, 108, 76))
    for i in range(8):
        d.rect(30 + i * 10, 14, 40 + i * 10, 21, (96, 176, 116) if i % 2 == 0 else WHITE)
    d.rect(31.5, 21, 33.5, 52, (116, 86, 56)); d.rect(106.5, 21, 108.5, 52, (116, 86, 56))
    d.rect(28, 40, 112, 53, (146, 106, 66)); d.rect(28, 40, 112, 42.5, (176, 131, 86))
    r = random.Random(9)
    for i in range(7):
        x = 34 + i * 11; c = r.choice([(156, 156, 170), (116, 126, 146), (186, 166, 96)])
        d.rect(x, 32, x + 7, 40, c); d.ell(x + 2.4, 35, 1, 1, r.choice([(250, 80, 80), (90, 250, 120), YEL])); d.rect(x + 4, 36.5, x + 6, 38.5, (46, 46, 56))
    put_char(d, "nitori", 120, -11)
def sc_fairies(d):
    grad(d, (24, 56, 66), (96, 156, 116)); trees(d, 53, 28, (28, 74, 60), 11); trees(d, 59, 14, (22, 54, 48), 12)
    d.rect(0, 57, SW, SH, (44, 86, 60))
    for i, n in enumerate(("sunny", "luna", "starf")):
        put_char(d, n, 14 + i * 50, -12 + (i % 2) * 5, 1.75)
    d.paste(Image.open(os.path.join(OUT, "coin.png")).resize((36, 36), Image.NEAREST), 158, 14)
def sc_tea(d):
    grad(d, (30, 30, 72), (124, 114, 156), 0, 36); moon(d, 40, 12, 6)
    grad(d, (54, 74, 116), (24, 36, 72), 36, SH)
    r = random.Random(4)
    for i in range(46):
        x = r.uniform(0, SW); y = r.uniform(38, SH - 2); d.rect(x, y, x + r.uniform(3, 10), y + 0.5, (112, 132, 172))
    d.rect(0, 55, SW, SH, (54, 74, 64))
    d.ell(95, 45, 16, 2.2, WHITE); d.rect(94, 46, 96, 57, (156, 156, 166)); d.ell(95, 57.5, 7, 1.2, (156, 156, 166))
    d.ell(91, 39, 5.5, 4.5, (236, 236, 244)); d.poly([(96, 37), (101, 35.5), (100, 38.5), (96, 40)], (236, 236, 244)); d.ell(91, 34.4, 2.4, 1, (206, 66, 76))
    d.rect(102, 40.4, 107, 43.5, (236, 236, 244))
    for i, (x, y) in enumerate(((104.5, 37), (105.5, 34), (103.6, 31))):
        d.ell(x, y, 0.8, 0.8, (226, 226, 236))
def sc_kedama(d):
    grad(d, (26, 24, 62), (84, 74, 124)); hills(d, 46, 4, (42, 46, 72), 8)
    d.rect(0, 55, SW, SH, (52, 56, 72))
    r = random.Random(6)
    for i in range(36):
        d.paste(kedama(r.choice([1.6, 2, 2, 2.6]), i % 2), r.uniform(-4, SW - 12), r.uniform(0, 44))
def sc_kourin(d):
    grad(d, (64, 46, 42), (100, 74, 58))
    r = random.Random(13)
    for sy in (15, 32):
        d.rect(8, sy, 116, sy + 1.6, (136, 96, 64))
        for i in range(12):
            x = 12 + i * 8.6; h = r.uniform(5, 11)
            d.rect(x, sy - h, x + 5.5, sy, r.choice([(96, 146, 196), (196, 96, 96), (206, 186, 106), (126, 176, 126), (166, 126, 196)]))
            d.rect(x + 4.4, sy - h, x + 5.5, sy, (60, 50, 60))
    d.rect(0, 47, SW, SH, (116, 80, 56)); d.rect(0, 47, SW, 49.4, (156, 110, 74))
    d.ell(58, 39, 10.5, 10.5, (94, 64, 150)); d.ell(58, 39, 7.4, 7.4, (132, 82, 212)); d.ell(55.6, 36.4, 2.8, 2.8, (212, 184, 255))
    put_char(d, "rinnosuke", 122, -12)
def sc_rest(d):
    grad(d, (16, 14, 46), (74, 46, 100)); stars(d, 70, 40, 21); moon(d, 30, 14, 8)
    hills(d, 46, 3, (28, 32, 58), 22); trees(d, 53, 12, (22, 42, 46), 23)
    d.rect(0, 55, SW, SH, (46, 50, 62)); d.poly([(78, 55), (106, 55), (112, SH), (72, SH)], (100, 100, 110))
    torii(d, 92, 59, 1.35)
    for x in (48, 132):
        d.rect(x, 45, x + 4.6, 57, (126, 126, 136)); d.poly([(x - 2, 45), (x + 6.6, 45), (x + 5, 40.6), (x - 0.4, 40.6)], (136, 136, 146)); d.rect(x + 1, 41.6, x + 3.6, 44, (255, 224, 126))
    put_char(d, "reimu", 70, -5, 1.6)
def sc_gap(d):
    grad(d, (30, 14, 48), (60, 26, 86))
    r = random.Random(91)
    for i in range(16):
        x = r.uniform(4, SW - 20); y = r.uniform(4, SH - 10); w = r.uniform(10, 22)
        d.poly([(x, y), (x + w / 2, y - w * 0.28), (x + w, y), (x + w / 2, y + w * 0.28)], (14, 6, 24))
        d.ell(x + w / 2, y, w * 0.13, w * 0.17, (170, 40, 80))
    for k in range(2):
        d.line([(60 + k * 4, 0), (66 + k * 4, SH)], (230, 120, 200), 0.6)
    put_char(d, "ran", 112, -12, 1.75)
def sc_clue(d):
    grad(d, (14, 36, 32), (40, 86, 70))
    r = random.Random(52)
    for i in range(16):
        x = r.uniform(0, SW - 6); w = r.uniform(2.5, 5)
        d.rect(x, 0, x + w, SH, r.choice([(34, 78, 54), (28, 64, 48), (44, 96, 62)]))
    d.rect(0, 54, SW, SH, (30, 60, 46))
    shi = Image.open(os.path.join(OUT, "shiki.png"))
    d.paste(shi.resize((shi.width * 2, shi.height * 2), Image.NEAREST), 84, 12)
def sc_forest(d):
    grad(d, (14, 30, 40), (40, 80, 70)); moon(d, 150, 13, 6)
    trees(d, 50, 30, (22, 60, 50), 131); trees(d, 58, 16, (16, 44, 40), 132)
    d.rect(0, 56, SW, SH, (30, 60, 46))
    d.poly([(20, 56), (20, 34), (36, 22), (52, 34), (52, 56)], (120, 96, 80)); d.poly([(16, 35), (36, 19), (56, 35)], (70, 50, 70)); d.rect(32, 44, 40, 56, (60, 44, 40)); d.rect(26, 38, 31, 43, (255, 224, 126))
    put_char(d, "marisa", 100, -12)
def sc_chest(d):   # 隙间里漏出来的三个箱子
    grad(d, (22, 10, 44), (70, 36, 110)); stars(d, 40, 40, 31)
    d.poly([(8, 9), (60, 4), (128, 6), (176, 11), (126, 17), (56, 16)], (30, 6, 50)); d.line([(8, 9), (56, 16), (126, 17), (176, 11)], (210, 150, 255), 1); d.line([(8, 9), (60, 4), (128, 6), (176, 11)], (210, 150, 255), 1)
    for x, y in ((46, 10), (82, 11), (118, 10.5), (150, 11)):
        d.ell(x, y, 4, 2.4, (255, 236, 240)); d.ell(x, y, 1.7, 1.9, (200, 30, 70))
    d.rect(0, 50, SW, SH, (50, 40, 74)); d.rect(0, 50, SW, 51, (104, 84, 142))
    def chest(x, w, top, body, dark, metal):
        d.ell(x + w / 2, 60, w * 0.62, 2.6, (34, 24, 54))
        d.poly([(x, 42), (x + 3, 34), (x + w - 3, 34), (x + w, 42)], top); d.rect(x, 42, x + w, 59, body); d.rect(x, 42, x + w, 43.6, dark)
        for k in range(1, 4): d.rect(x, 43.6 + k * 4, x + w, 44.1 + k * 4, dark)
        for a in (x, x + w - 3): d.rect(a, 40, a + 3, 59, metal)
    chest(18, 36, (186, 128, 78), (156, 100, 60), (104, 64, 42), (134, 92, 62)); d.rect(34, 41, 38, 46, (214, 184, 120))
    chest(73, 38, (120, 132, 170), (90, 100, 140), (56, 62, 96), (232, 196, 96)); d.rect(88, 40, 96, 48, (246, 214, 110)); d.ell(92, 43, 1.3, 1.3, (60, 44, 40)); d.rect(91.5, 43.5, 92.5, 46.5, (60, 44, 40))
    chest(130, 36, (150, 40, 70), (112, 24, 56), (70, 12, 40), (210, 160, 80))
    for q in ([(136, 36), (141, 35), (160, 57), (155, 58)], [(155, 35), (160, 36), (141, 58), (136, 57)]):
        d.poly(q, (252, 246, 226))
    d.rect(145, 43, 151, 50, (222, 50, 60)); d.rect(147, 44.5, 149, 48.5, (252, 246, 226))
scene("ev_chest", sc_chest)
scene("ev_forest", sc_forest)
scene("ev_gap", sc_gap); scene("ev_clue", sc_clue)
def sc_gap(d):
    grad(d, (20, 8, 36), (60, 24, 84))
    r = random.Random(71)
    d.poly([(30, 32), (92, 10), (154, 32), (92, 54)], (10, 4, 18))
    d.poly([(30, 32), (92, 14), (154, 32), (92, 50)], (36, 10, 50))
    for i in range(9):
        x = r.uniform(48, 136); y = r.uniform(22, 42); w = r.uniform(7, 13)
        d.poly([(x - w, y), (x, y - w * 0.4), (x + w, y), (x, y + w * 0.4)], (240, 236, 220))
        d.ell(x, y, w * 0.3, w * 0.36, (200, 40, 60)); d.ell(x, y, w * 0.1, w * 0.3, (30, 10, 20))
    for sx in (30, 154):
        d.poly([(sx - 5, 26), (sx + 5, 26), (sx + 3, 32), (sx + 5, 38), (sx - 5, 38), (sx - 3, 32)], (220, 60, 80))
def sc_clue(d):
    grad(d, (12, 34, 30), (40, 84, 60))
    r = random.Random(72)
    for i in range(16):
        x = r.uniform(0, SW); w = r.uniform(3, 6); c = r.choice([(34, 78, 54), (28, 64, 48), (44, 96, 62)])
        d.rect(x, 0, x + w, SH, c)
        for yy in range(int(r.uniform(0, 16)), SH, 16):
            d.rect(x - 0.5, yy, x + w + 0.5, yy + 1, dark(c, 0.6))
    d.ell(92, 32, 22, 22, (70, 120, 90))
    d.ell(92, 20, 5, 5, WHITE); d.poly([(80, 26), (104, 26), (102, 32), (97, 31), (99, 48), (85, 48), (87, 31), (82, 32)], WHITE)
    d.line([(92, 29), (92, 42)], RED, 1); d.line([(87, 35), (97, 35)], RED, 1)
def sc_road(d):
    grad(d, (16, 14, 44), (60, 44, 90)); stars(d, 60, 36, 81); moon(d, 26, 13, 6)
    hills(d, 44, 4, (26, 30, 54), 82); trees(d, 51, 12, (20, 40, 44), 83)
    d.rect(0, 52, SW, SH, (50, 46, 52)); d.poly([(60, 52), (124, 52), (150, SH), (34, SH)], (96, 86, 80))
    d.rect(120, 22, 170, 25, (120, 50, 50)); d.rect(123, 25, 125, 54, (90, 66, 50)); d.rect(165, 25, 167, 54, (90, 66, 50))
    d.rect(122, 40, 168, 54, (130, 96, 66)); d.rect(122, 40, 168, 42, (160, 120, 84))
    for x in (130, 145, 160):
        d.ell(x, 30, 3.4, 4.4, (250, 120, 70)); d.ell(x, 30, 1.6, 2.4, (255, 220, 140))
def sc_library(d):
    grad(d, (40, 26, 44), (70, 46, 60))
    r = random.Random(91)
    for sy in (14, 30, 46):
        d.rect(0, sy, SW, sy + 1.6, (110, 76, 56))
        x = 2
        while x < SW - 4:
            w = r.uniform(3, 6); h = r.uniform(8, 13)
            d.rect(x, sy - h, x + w, sy, r.choice([(120, 60, 70), (70, 90, 140), (150, 130, 80), (80, 120, 90), (120, 90, 150)]))
            x += w + 0.6
    d.rect(0, 50, SW, SH, (70, 44, 40))
    d.rect(70, 44, 108, 52, (150, 110, 70)); d.poly([(78, 44), (100, 44), (97, 38), (81, 38)], (240, 230, 210)); d.line([(89, 38), (89, 44)], (150, 140, 120), 0.6)
    d.ell(89, 30, 9, 9, (190, 120, 255, 70))
    put_char(d, "patchouli", 126, -12)
def sc_bamboo(d):
    sc_clue.__wrapped__(d) if hasattr(sc_clue, "__wrapped__") else None
    grad(d, (12, 34, 30), (40, 84, 60))
    r = random.Random(73)
    for i in range(16):
        x = r.uniform(0, SW); w = r.uniform(3, 6); c = r.choice([(34, 78, 54), (28, 64, 48), (44, 96, 62)])
        d.rect(x, 0, x + w, SH, c)
        for yy in range(int(r.uniform(0, 16)), SH, 16):
            d.rect(x - 0.5, yy, x + w + 0.5, yy + 1, dark(c, 0.6))
    d.rect(0, 54, SW, SH, (30, 60, 44))
    put_char(d, "rabbit", 30, -11); put_char(d, "tewi", 110, -11)
scene("ev_gap", sc_gap); scene("ev_clue", sc_clue); scene("ev_road", sc_road); scene("ev_library", sc_library); scene("ev_bamboo", sc_bamboo)
def b_fam(d):
    d.ell(5, 5, 4.6, 4.6, (120, 70, 190)); d.ell(5, 5, 3.2, 3.2, (190, 140, 255)); d.ell(5, 5, 1.4, 2.4, (40, 16, 60)); d.ell(3.8, 3.6, 0.8, 0.8, WHITE)
small("familiar", 10, 10, b_fam)
# 角色专属事件的插图
def sc_village(d):
    grad(d, (18, 20, 52), (86, 62, 96)); stars(d, 50, 30, 41); moon(d, 24, 13, 7); hills(d, 44, 3, (34, 38, 62), 42)
    for x, w, c in ((4, 40, (62, 72, 104)), (48, 34, (96, 66, 70)), (86, 38, (58, 84, 88))):
        d.rect(x + 3, 38, x + w - 3, 56, (120, 98, 84)); d.poly([(x - 2, 39), (x + w + 2, 39), (x + w - 6, 28), (x + 6, 28)], c); d.rect(x + 4, 28, x + w - 4, 29, light(c, 0.2))
        d.rect(x + 8, 43, x + 17, 50, (255, 214, 130)); d.rect(x + 12.2, 43, x + 12.8, 50, (110, 76, 60)); d.rect(x + w - 14, 43, x + w - 7, 56, (74, 56, 54))
    d.rect(0, 56, SW, SH, (70, 60, 62)); put_char(d, "keine", 128, -8, 1.7)
def sc_moriya(d):
    grad(d, (26, 34, 72), (150, 100, 110)); hills(d, 38, 8, (54, 58, 92), 51); hills(d, 47, 4, (120, 66, 60), 52)
    d.rect(0, 54, SW, SH, (74, 80, 94))
    for x in (12, 34, 112):
        d.rect(x, 6, x + 7, 56, (140, 104, 78)); d.rect(x + 5, 6, x + 7, 56, (104, 76, 62)); d.ell(x + 3.5, 6, 3.5, 1.4, (190, 150, 110)); d.rect(x - 1, 22, x + 8, 25, (222, 210, 170)); d.poly([(x + 1, 25), (x + 3, 25), (x + 2, 31), (x, 30)], WHITE); d.poly([(x + 5, 25), (x + 7, 25), (x + 6, 31), (x + 4, 30)], WHITE)
    d.rect(56, 40, 96, 55, (120, 86, 66)); d.poly([(50, 41), (102, 41), (92, 29), (60, 29)], (70, 84, 96)); d.rect(70, 45, 82, 55, (60, 44, 44)); put_char(d, "sanae", 128, -8, 1.7)
def sc_haku(d):
    grad(d, (22, 18, 50), (86, 58, 108)); stars(d, 40, 30, 61)
    r = random.Random(62)
    d.rect(0, 54, SW, SH, (176, 168, 186))
    for i in range(4): d.rect(0, 56 + i * 2.2, SW, 56.6 + i * 2.2, (150, 142, 166))
    d.poly([(34, 56), (44, 56), (42, 36), (50, 22), (46, 22), (39, 32), (30, 20), (27, 22), (35, 38)], (84, 62, 72))
    for i in range(60):
        a = r.uniform(0, math.tau); q = r.uniform(0, 1) ** 0.5; d.ell(38 + math.cos(a) * 34 * q, 18 + math.sin(a) * 15 * q, 3.4, 2.6, r.choice([(244, 176, 204), (232, 150, 186), (255, 206, 224)]))
    for i in range(30): d.ell(r.uniform(0, SW), r.uniform(10, 62), 0.9, 0.6, (255, 206, 224))
    put_char(d, "yuyuko", 118, -8, 1.7)
def sc_grave(d):
    grad(d, (14, 16, 40), (52, 48, 88)); stars(d, 80, 40, 71); moon(d, 96, 13, 7); trees(d, 50, 18, (24, 34, 48), 72); d.rect(0, 52, SW, SH, (38, 46, 54))
    for x in (12, 32, 54):
        d.rect(x, 34, x + 11, 54, (112, 118, 138)); d.rect(x + 8, 34, x + 11, 54, (84, 88, 108)); d.rect(x - 2, 53, x + 13, 57, (78, 82, 100)); d.rect(x + 3, 38, x + 5, 48, (70, 74, 92))
    put_char(d, "renko", 82, -6, 1.6); put_char(d, "merry", 126, -6, 1.6)
def sc_cellar(d):
    grad(d, (40, 24, 36), (66, 36, 50))
    for row in range(8):
        for i in range(-1, 10): d.rect(i * 20 + (10 if row % 2 else 0) + 0.4, row * 7 + 0.4, i * 20 + (10 if row % 2 else 0) + 19.6, row * 7 + 6.6, (70, 42, 54) if (row + i) % 3 else (62, 36, 48))
    d.rect(0, 54, SW, SH, (52, 30, 40))
    for x, c in ((20, (206, 160, 110)), (44, (150, 130, 190)), (68, (220, 120, 130))):   # 玩偶
        d.ell(x, 50, 6, 6.4, c); d.ell(x, 41, 5, 4.6, c); d.ell(x - 4, 37.6, 1.8, 1.8, c); d.ell(x + 4, 37.6, 1.8, 1.8, c); d.ell(x - 1.8, 41, 0.7, 0.7, K); d.ell(x + 1.8, 41, 0.7, 0.7, K)
    put_char(d, "flandre", 118, -8, 1.7)
def sc_garden(d):
    grad(d, (30, 14, 44), (110, 40, 70)); moon(d, 22, 14, 9)
    d.rect(48, 16, 108, 54, (120, 44, 54)); d.poly([(44, 17), (112, 17), (104, 8), (52, 8)], (70, 36, 56)); d.rect(72, 2, 84, 16, (130, 50, 58)); d.ell(78, 9, 4, 4, (240, 226, 190)); d.line([(78, 9), (78, 6.4)], K, 0.6)
    for x in (54, 68, 82, 96): d.rect(x, 24, x + 6, 34, (255, 210, 120)); d.rect(x, 39, x + 6, 48, (90, 34, 48))
    d.rect(0, 54, SW, SH, (36, 54, 46))
    r = random.Random(82)
    for i in range(40): x = r.uniform(0, 124); y = r.uniform(52, 63); d.ell(x, y, 2, 1.7, (210, 50, 70)); d.ell(x, y, 0.8, 0.7, (130, 24, 46))
    put_char(d, "sakuya", 128, -8, 1.7)
def sc_tengu(d):
    grad(d, (18, 18, 50), (96, 70, 110)); stars(d, 60, 36, 101); moon(d, 26, 14, 8); hills(d, 46, 5, (32, 34, 60), 102); trees(d, 54, 12, (24, 40, 46), 103)
    d.rect(0, 56, SW, SH, (54, 52, 62))
    r = random.Random(104)
    for i in range(7):   # 满天飞的报纸
        x = r.uniform(44, 112); y = r.uniform(6, 46); a = r.uniform(-3, 3)
        d.poly([(x, y), (x + 13, y + a), (x + 13, y + 9 + a), (x, y + 9)], (236, 230, 214)); d.poly([(x + 1.4, y + 1.6), (x + 6, y + 1.6 + a * 0.4), (x + 6, y + 5 + a * 0.4), (x + 1.4, y + 5)], (140, 134, 130))
        for k in range(3): d.line([(x + 7, y + 2 + k * 2 + a * 0.6), (x + 12, y + 2 + k * 2 + a * 0.9)], (120, 116, 116), 0.5)
    put_char(d, "aya", 126, -9, 1.75)
def sc_prism(d):
    grad(d, (24, 18, 56), (100, 70, 130)); stars(d, 60, 36, 111); moon(d, 92, 18, 12); d.rect(0, 52, SW, SH, (52, 60, 66))
    for x, c in ((34, (250, 120, 130)), (92, (120, 170, 255)), (150, (150, 240, 170))):
        for q in (15, 12): d.ell(x, 32, q, q, (*c, 50))
    d.poly([(24, 31), (38, 29), (45, 23), (45, 40), (38, 35), (24, 33)], (244, 200, 90)); d.rect(28, 26, 30, 31, (210, 160, 70)); d.rect(32, 25.6, 34, 31, (210, 160, 70)); d.rect(26, 33, 36, 35.4, (210, 160, 70))
    d.ell(92, 36, 6.4, 6.6, (170, 90, 50)); d.ell(92, 27, 5, 5, (170, 90, 50)); d.rect(91, 12, 93, 26, (90, 50, 40)); d.line([(92, 14), (92, 40)], (240, 230, 210), 0.5); d.line([(102, 12), (82, 42)], (230, 210, 180), 0.9); d.ell(88.6, 33, 0.9, 1.6, K); d.ell(95.4, 33, 0.9, 1.6, K)
    d.poly([(134, 28), (166, 28), (170, 38), (130, 38)], (60, 54, 74))
    for i in range(10): d.rect(132.5 + i * 3.5, 31, 135.4 + i * 3.5, 37, WHITE); d.rect(134.8 + i * 3.5, 31, 136.2 + i * 3.5, 34, K)
    for x, y, c in ((56, 18, (255, 170, 180)), (66, 38, (255, 170, 180)), (112, 16, (170, 200, 255)), (122, 44, (180, 255, 200)), (14, 16, (255, 220, 150)), (174, 18, (180, 255, 200))):
        d.ell(x, y, 2, 1.6, c); d.rect(x + 1.2, y - 7, x + 2, y, c); d.line([(x + 1.6, y - 7), (x + 4.6, y - 5)], c, 0.9)
def sc_umbrella(d):
    grad(d, (24, 26, 60), (76, 80, 120)); trees(d, 50, 18, (24, 46, 54), 121); d.rect(0, 54, SW, SH, (52, 58, 66)); torii(d, 92, 60, 1.7)
    r = random.Random(122)
    for i in range(70): x = r.uniform(0, SW); y = r.uniform(0, SH); d.line([(x, y), (x - 1.4, y + 5)], (150, 170, 220, 150), 0.4)
    d.ell(44, 57, 24, 3, (76, 88, 110))
    c = (136, 96, 200)
    d.poly([(22, 38), (28, 22), (44, 14), (60, 22), (66, 38), (59, 35), (52, 38.6), (44, 35), (36, 38.6), (29, 35)], c); d.poly([(44, 14), (60, 22), (66, 38), (59, 35), (52, 38.6)], dark(c, 0.82))
    d.rect(43, 10, 45, 15, (230, 220, 200)); d.ell(40, 27, 5, 4, WHITE); d.ell(40, 27.4, 2.2, 2.8, (190, 40, 60)); d.poly([(46, 35.4), (52, 35.4), (51, 48), (48, 50), (46.4, 46)], (236, 90, 110))
    d.rect(43, 36, 44.6, 54, (110, 80, 60)); d.rect(41, 54, 47, 56, (150, 110, 70)); d.rect(41.6, 56, 43, 58, (150, 110, 70)); d.rect(45, 56, 46.4, 58, (150, 110, 70))
def sc_script(d):
    grad(d, (20, 24, 50), (60, 70, 100)); moon(d, 150, 15, 9); trees(d, 44, 16, (24, 44, 52), 131); d.rect(0, 46, SW, SH, (50, 64, 60))
    d.poly([(30, 34), (150, 34), (166, 48), (14, 48)], (132, 138, 150)); d.rect(14, 48, 166, 53, (96, 100, 116)); d.rect(34, 53, 48, 62, (84, 88, 102)); d.rect(132, 53, 146, 62, (84, 88, 102))
    d.poly([(66, 35), (112, 35), (118, 47), (58, 47)], (248, 242, 224)); d.poly([(68, 36), (110, 36), (115.4, 46), (61, 46)], (255, 250, 236))
    d.line([(74, 38), (84, 38), (78, 41), (88, 41)], RED, 1.1); d.line([(80, 37), (79, 44)], RED, 1); d.ell(96, 41, 4.4, 2.2, RED); d.ell(96, 41, 3, 1.3, (255, 250, 236)); d.line([(100, 44), (107, 44)], (230, 150, 150), 0.7)
    d.line([(112, 45), (128, 22)], (90, 60, 50), 1.6); d.line([(112, 45), (114.4, 41.4)], K, 2.2); d.poly([(130, 38), (144, 38), (147, 43), (128, 43)], (50, 46, 60)); d.ell(138, 40.6, 5, 1.4, (16, 14, 24))
    d.ell(42, 38, 3.4, 5.4, (255, 220, 140)); d.rect(38, 36, 46, 44, (220, 90, 60)); d.rect(39.4, 37.4, 44.6, 43, (255, 226, 150))
def sc_clinic(d):
    grad(d, (56, 44, 60), (96, 76, 80)); r = random.Random(141)
    d.rect(6, 6, 82, 54, (120, 84, 60))
    for j in range(5):
        for i in range(8): x = 8 + i * 9.2; y = 8 + j * 9.2; d.rect(x, y, x + 8.2, y + 8.2, (152, 110, 76)); d.rect(x + 1.6, y + 1.4, x + 6.6, y + 3.8, (240, 232, 210)); d.ell(x + 4.1, y + 6, 0.8, 0.8, (80, 56, 46))
    d.ell(112, 20, 13, 13, (250, 240, 200)); d.ell(112, 20, 12, 12, (30, 36, 70)); d.ell(115, 18, 6.6, 6.6, (255, 246, 200))
    for x in (105, 119): d.rect(x, 8, x + 1, 32, (110, 80, 62))
    d.rect(111.5, 7, 112.5, 33, (110, 80, 62)); d.rect(0, 54, SW, SH, (150, 140, 96)); d.rect(88, 42, 136, 46, (150, 104, 72)); d.rect(91, 46, 94, 56, (116, 80, 60)); d.rect(130, 46, 133, 56, (116, 80, 60))
    for x, c in ((95, (120, 220, 170)), (104, (240, 130, 150)), (113, (140, 170, 250))): d.poly([(x - 1, 34), (x + 1, 34), (x + 3.6, 42), (x - 3.6, 42)], (230, 236, 246)); d.poly([(x - 1.8, 38), (x + 1.8, 38), (x + 3.4, 42), (x - 3.4, 42)], c)
    d.ell(125, 40, 5, 3, (96, 100, 116)); d.line([(125, 39), (130, 31)], (170, 150, 120), 1.4); put_char(d, "reisen", 134, -9, 1.7)
def sc_moonrabbit(d):
    grad(d, (10, 26, 36), (40, 84, 80)); d.ell(120, 26, 24, 24, (250, 240, 190, 60)); d.ell(120, 26, 18, 18, (255, 246, 206)); d.ell(114, 22, 3.4, 2.6, (232, 218, 170)); d.ell(126, 32, 4.4, 3, (232, 218, 170))
    r = random.Random(151)
    for i in range(13):
        x = r.choice([r.uniform(0, 26), r.uniform(60, 92), r.uniform(150, 182)]); w = r.uniform(3, 5.4); c = r.choice([(34, 78, 54), (28, 64, 48), (44, 96, 62)]); d.rect(x, 0, x + w, SH, c)
        for yy in range(int(r.uniform(0, 16)), SH, 16): d.rect(x - 0.5, yy, x + w + 0.5, yy + 1, dark(c, 0.6))
    d.rect(0, 54, SW, SH, (26, 54, 42)); d.ell(48, 56, 16, 4, (70, 100, 60)); put_char(d, "rabbit", 24, -8, 1.75)
def sc_lost(d):
    grad(d, (24, 8, 40), (70, 28, 96)); r = random.Random(161)
    for i in range(9): x = r.uniform(4, SW - 4); y = r.uniform(6, 58); w = r.uniform(5, 9); d.poly([(x - w, y), (x, y - w * 0.4), (x + w, y), (x, y + w * 0.4)], (120, 50, 140)); d.ell(x, y, w * 0.26, w * 0.32, (220, 90, 130))
    d.rect(29, 12, 31, 54, (150, 156, 170)); d.poly([(12, 14), (44, 11), (44, 21), (12, 24)], (70, 130, 210)); d.poly([(44, 11), (49, 15.4), (44, 21)], (70, 130, 210)); d.line([(16, 19), (38, 17)], WHITE, 1.1)
    for x, y in ((76, 0), (92, 0)): d.rect(x, y, x + 1.4, 18 + (x - 76) * 0.4, (210, 210, 200)); d.ell(x + 0.7, 23 + (x - 76) * 0.4, 5, 5, (240, 240, 236)); d.ell(x + 0.7, 23 + (x - 76) * 0.4, 3.2, 3.2, (50, 20, 70))
    d.poly([(66, 48), (72, 40), (78, 42), (90, 48), (90, 52), (66, 52)], (200, 70, 80)); d.rect(66, 52, 90, 54, WHITE); d.line([(76, 43), (79, 46)], WHITE, 0.9); d.line([(79, 44), (82, 47)], WHITE, 0.9)
    d.rect(116, 26, 134, 56, (190, 50, 56)); d.rect(118, 29, 132, 42, (220, 236, 246)); d.rect(118, 45, 132, 47, (60, 20, 30))
    for i in range(3): d.rect(119.4 + i * 4.4, 32, 122 + i * 4.4, 41, [(90, 190, 120), (240, 170, 70), (90, 140, 230)][i])
    d.ell(158, 34, 10, 10, (236, 226, 200)); d.ell(158, 34, 8.4, 8.4, WHITE); d.line([(158, 34), (158, 28)], K, 0.9); d.line([(158, 34), (162.6, 36.4)], K, 0.9)
def sc_nap(d):
    sc_gap(d); d.ell(92, 58, 60, 9, (60, 30, 80)); put_char(d, "chen", 66, -2, 1.6)
    for x in (80.4, 89.8):   # 闭着的眼睛
        d.rect(x - 3, 25.4, x + 3, 30, (255, 226, 206)); d.line([(x - 2.2, 28), (x, 29.4), (x + 2.2, 28)], (70, 40, 40), 0.8)
    for i, (x, y) in enumerate(((114, 18), (122, 11), (132, 5))): k = 1 + i * 0.35; d.line([(x, y), (x + 4 * k, y), (x, y + 4 * k), (x + 4 * k, y + 4 * k)], (220, 210, 255), 0.9)
    d.ell(134, 52, 9, 7, (80, 140, 90)); d.poly([(130, 46), (138, 46), (142, 40), (134, 44), (126, 40)], (100, 170, 110)); d.ell(131, 52, 1, 1, WHITE); d.ell(137, 54, 1, 1, WHITE); d.ell(135, 49, 1, 1, WHITE)
def sc_smith(d):   # 小伞的打铁铺
    grad(d, (34, 22, 40), (96, 54, 50)); d.rect(0, 0, SW, 6, (70, 48, 44)); d.rect(8, 0, 12, 56, (84, 58, 48)); d.rect(172, 0, 176, 56, (84, 58, 48)); d.rect(0, 54, SW, SH, (74, 60, 62))
    d.poly([(22, 54), (22, 28), (30, 20), (56, 20), (64, 28), (64, 54)], (110, 84, 84)); d.poly([(30, 54), (30, 38), (36, 32), (50, 32), (56, 38), (56, 54)], (60, 24, 24)); d.ell(43, 48, 11, 8, (240, 100, 40)); d.ell(43, 50, 7, 5, (255, 210, 100)); d.rect(38, 6, 48, 20, (96, 72, 72))
    d.poly([(84, 42), (116, 42), (112, 46), (106, 47), (106, 52), (112, 56), (88, 56), (94, 52), (94, 47), (90, 46)], (90, 96, 116)); d.rect(84, 41, 116, 43, (150, 158, 180)); d.poly([(86, 40), (112, 38.6), (114, 40.4), (88, 42)], (255, 150, 70))
    r = random.Random(171)
    for i in range(16): a = r.uniform(-2.9, -0.3); q = r.uniform(6, 20); x, y = 100 + math.cos(a) * q, 40 + math.sin(a) * q; d.line([(x, y), (x + math.cos(a) * 2, y + math.sin(a) * 2)], (255, 226, 130), 0.7)
    put_char(d, "kogasa", 122, -6, 1.6)
def sc_dowser(d):   # 寻宝的老鼠
    grad(d, (18, 22, 48), (84, 76, 96)); stars(d, 50, 34, 181); moon(d, 30, 15, 8); hills(d, 46, 5, (34, 40, 58), 182); d.rect(0, 54, SW, SH, (92, 78, 66)); put_char(d, "nazrin", 100, -6, 1.65)
    d.ell(56, 57, 15, 4, (56, 44, 40)); d.poly([(48, 56), (52, 47), (62, 47), (66, 56)], (150, 100, 60)); d.rect(47.6, 50, 66, 52, (232, 196, 90)); d.poly([(49, 48), (53, 41), (65, 43), (62, 48)], (170, 116, 70)); d.ell(57, 47, 4, 1.6, (255, 236, 150))
    for x, y in ((78, 57), (88, 58), (160, 57)): d.ell(x, y, 3.4, 2.4, (150, 152, 166)); d.ell(x - 2.6, y - 1.8, 1.3, 1.3, (150, 152, 166)); d.line([(x + 3, y), (x + 6, y - 2)], (220, 170, 170), 0.6); d.ell(x - 2.6, y, 0.4, 0.4, K)
def sc_seija(d):   # 天邪鬼：景色是倒过来的
    d.rect(0, 0, SW, SH, (60, 44, 90)); grad(d, (110, 70, 110), (22, 18, 50)); stars(d, 40, 60, 191); d.ell(40, 52, 8, 8, (255, 240, 190)); d.poly([(0, 0), (SW, 0), (SW, 8), (150, 14), (110, 9), (70, 15), (30, 10), (0, 14)], (44, 60, 62))
    for x in (18, 60, 100, 164): d.rect(x - 1, 8, x + 1, 18, (90, 64, 50)); d.poly([(x - 8, 14), (x + 8, 14), (x, 30)], (30, 66, 56))
    d.poly([(84, 60), (100, 60), (100, 44), (84, 44)], (236, 222, 180)); d.line([(88, 48), (96, 48)], RED, 0.9); d.line([(88, 52), (96, 52)], RED, 0.9); d.line([(88, 56), (94, 56)], RED, 0.9); put_char(d, "seija", 108, -6, 1.65)
def sc_jizo(d):   # 路边的地藏
    grad(d, (30, 40, 74), (110, 120, 150)); hills(d, 44, 5, (70, 84, 110), 201); trees(d, 52, 16, (70, 96, 104), 202); d.rect(0, 54, SW, SH, (226, 234, 246))
    for i, x in enumerate((46, 78, 110, 142)):
        c = (150, 156, 170); d.poly([(x - 9, 58), (x + 9, 58), (x + 7, 40), (x - 7, 40)], c); d.poly([(x + 2, 58), (x + 9, 58), (x + 7, 40), (x + 2, 40)], dark(c, 0.84)); d.ell(x, 33, 7.6, 8, c); d.line([(x - 4, 33), (x - 1.4, 33)], (60, 60, 76), 0.8); d.line([(x + 1.4, 33), (x + 4, 33)], (60, 60, 76), 0.8); d.line([(x - 1.4, 37), (x + 1.4, 37)], (60, 60, 76), 0.6); d.poly([(x - 7, 40.6), (x + 7, 40.6), (x, 50)], (210, 60, 70))
        if i < 3: d.poly([(x - 13, 29), (x + 13, 29), (x, 19)], (222, 190, 120)); d.line([(x - 13, 29), (x + 13, 29)], (170, 134, 80), 0.9); d.ell(x, 20.4, 5, 1.8, WHITE)
        else: d.ell(x, 25.4, 5.6, 1.8, WHITE)
    r = random.Random(203)
    for i in range(70): d.ell(r.uniform(0, SW), r.uniform(0, SH), 0.8, 0.8, WHITE)
for n, f in (("smith", sc_smith), ("dowser", sc_dowser), ("seija", sc_seija), ("jizo", sc_jizo)): scene("ev_" + n, f)
for n, f in (("tengu", sc_tengu), ("prism", sc_prism), ("umbrella", sc_umbrella), ("script", sc_script), ("clinic", sc_clinic), ("moonrabbit", sc_moonrabbit), ("lost", sc_lost), ("nap", sc_nap)):
    scene("ev_" + n, f)
for n, f in (("village", sc_village), ("moriya", sc_moriya), ("haku", sc_haku), ("grave", sc_grave), ("cellar", sc_cellar), ("garden", sc_garden)):
    scene("ev_" + n, f)
scene("ev_shrine", sc_shrine); scene("ev_kappa", sc_kappa); scene("ev_fairies", sc_fairies)
scene("ev_tea", sc_tea); scene("ev_kedama", sc_kedama); scene("ev_kourin", sc_kourin); scene("ev_rest", sc_rest)

# 结局插图（v0.29）：真结局一人一张，天都亮了；普通结局月亮还停在天上；失败是散落一地的符札
def dawn(d, seed, sx=140, sy=40, y1=SH):
    grad(d, (70, 74, 140), (255, 196, 150), 0, y1); stars(d, 14, 14, seed)
    for rr, c in ((17, (255, 206, 150)), (13, (255, 222, 160)), (9, (255, 244, 206))): d.ell(sx, sy, rr, rr, c)
def shut_eyes(d, xs, y):
    for x in xs:
        d.rect(x - 3, y, x + 3, y + 4.6, (255, 226, 206)); d.line([(x - 2.2, y + 2.6), (x, y + 4), (x + 2.2, y + 2.6)], (70, 40, 40), 0.8)
def end_reimu(d):
    dawn(d, 301, 44, 42); hills(d, 44, 4, (96, 84, 130), 302); trees(d, 52, 12, (62, 74, 96), 303)
    d.rect(0, 54, SW, SH, (124, 112, 112)); torii(d, 44, 58, 1.0)
    d.rect(140, 34, SW, 56, (126, 86, 60)); d.poly([(130, 34), (SW, 34), (SW, 20), (142, 20)], (84, 62, 78)); d.rect(136, 54, SW, 58, (150, 108, 74))
    put_char(d, "reimu", 84, -8, 1.7); d.line([(122, 20), (118, 56)], (150, 108, 66), 1.3); d.poly([(114, 52), (122, 52), (125, 61), (112, 61)], (214, 178, 96))
    r = random.Random(304)
    for i in range(14): x = r.uniform(60, 134); d.ell(x, r.uniform(57, 62), 1.6, 0.9, r.choice([(240, 150, 170), (230, 120, 100), (250, 190, 180)]))
def end_marisa(d):
    dawn(d, 311, 150, 34); hills(d, 48, 4, (90, 86, 130), 312); trees(d, 58, 26, (48, 70, 84), 313); trees(d, 64, 16, (34, 52, 66), 314)
    d.line([(44, 53), (124, 47)], (150, 104, 62), 2.0); d.poly([(26, 49), (46, 50), (46, 56), (28, 62)], (224, 184, 92))
    put_char(d, "marisa", 72, -4, 1.55)
    for i, c in enumerate(((176, 60, 70), (70, 100, 180), (90, 150, 96), (150, 90, 170))): d.rect(50 + (i % 2) * 1.5, 46 - i * 5, 68 + (i % 2) * 1.5, 50.4 - i * 5, c); d.rect(50 + (i % 2) * 1.5, 47.4 - i * 5, 52 + (i % 2) * 1.5, 49 - i * 5, (250, 240, 210))
def end_remilia(d):
    dawn(d, 321, 24, 44); hills(d, 46, 3, (104, 88, 134), 322)
    d.rect(112, 26, SW, 56, (150, 44, 56)); d.poly([(136, 26), (150, 26), (143, 6)], (100, 34, 52)); d.rect(138, 26, 148, 40, (130, 38, 50)); d.ell(143, 32, 3.4, 3.4, (250, 240, 210)); d.line([(143, 32), (143, 29.6)], K, 0.7); d.line([(143, 32), (145, 33)], K, 0.7)
    for i in range(4): d.rect(116 + i * 18, 44, 122 + i * 18, 52, (250, 210, 130))
    d.rect(0, 55, SW, SH, (92, 108, 92))
    put_char(d, "sakuya", 82, -5, 1.55); put_char(d, "remilia", 46, 0, 1.45)
    d.line([(78, 12), (77, 42)], (90, 60, 70), 1.0); d.poly([(46, 14), (57, 3), (78, -2), (99, 3), (110, 14)], (246, 176, 200)); d.poly([(66, 14), (72, 0), (78, -2), (84, 0), (90, 14)], (255, 206, 222)); d.line([(46, 14), (110, 14)], WHITE, 1.0)
def end_mokou(d):
    dawn(d, 331, 96, 36); hills(d, 46, 3, (104, 90, 130), 332)
    for i in range(16):
        x = i * 12 + (i % 3) * 2; d.rect(x, 0, x + 2.4, 56, (84, 116, 104) if i % 2 else (68, 98, 96))
    d.rect(0, 54, SW, SH, (108, 92, 84))
    put_char(d, "mokou", 18, -6, 1.65)
    human = dict(SPECS["keine"], hair=(206, 216, 240), dress=(70, 88, 160), top=(70, 88, 160), mid=[f_collar(RED)], front=[f_keine_hat])   # 变回人类的慧音，正在打瞌睡
    d.paste(draw_char(human, 1.65), 122, -1); shut_eyes(d, (136.9, 146.7), 27.3)
    for x, y, k in ((164, 16, 0.8), (170, 9, 1.1)): d.line([(x, y), (x + 4 * k, y), (x, y + 4 * k), (x + 4 * k, y + 4 * k)], (240, 236, 255), 0.8)
    d.rect(76, 42, 108, 58, (94, 84, 92)); d.rect(74, 40, 110, 43, (126, 116, 122)); d.rect(86, 47, 98, 55, (50, 34, 40))
    for x, h in ((88, 5), (92, 8), (96, 5)): d.poly([(x - 2.4, 55), (x, 55 - h), (x + 2.4, 55)], (255, 170, 70))
    for x in (82, 92, 101): d.ell(x, 38.6, 4, 2.3, (156, 74, 92)); d.ell(x - 1, 38, 1.6, 0.7, (196, 110, 120))
    for i, (x, y) in enumerate(((84, 30), (93, 26), (101, 31))): d.ell(x, y, 1.2, 1.2, (250, 230, 224)); d.ell(x + 1.6, y - 4, 0.9, 0.9, (250, 230, 224))
def end_renko(d):
    d.rect(0, 0, SW, SH, (96, 70, 76)); grad(d, (120, 180, 236), (246, 226, 200), 4, 44)
    r = random.Random(341)
    for i in range(15): x = i * 13; hh = r.uniform(10, 28); d.rect(x, 44 - hh, x + 11, 44, r.choice([(150, 170, 206), (134, 156, 198), (170, 182, 210)]))
    for x in (0, 60, 122, 181): d.rect(x, 4, x + 3, 44, (70, 50, 60))
    d.rect(0, 0, SW, 4, (70, 50, 60)); d.rect(0, 44, SW, 47, (70, 50, 60))
    put_char(d, "renko", 22, -4, 1.65); put_char(d, "merry", 118, -4, 1.65)
    d.rect(62, 48, 124, 52, (190, 140, 96)); d.rect(90, 52, 96, SH, (130, 92, 66))
    for x in (74, 110): d.rect(x - 4, 42, x + 4, 48, WHITE); d.rect(x + 4, 43.4, x + 6, 46, WHITE); d.rect(x - 3, 42.6, x + 3, 43.8, (110, 70, 50)); d.ell(x, 38, 0.9, 0.9, WHITE); d.ell(x + 1.6, 35, 0.8, 0.8, WHITE)
    d.ell(92, 46.6, 3.4, 1.8, (196, 150, 60)); d.rect(91.2, 46, 92.8, 47.2, (110, 76, 30))
def end_normal(d):
    grad(d, (10, 10, 34), (56, 44, 96)); stars(d, 70, 44, 351); moon(d, 92, 30, 24); hills(d, 56, 3, (26, 30, 54), 352)
    for i in range(12):
        x = i * 17 + (i % 3) * 3
        if 56 < x < 128: continue
        d.rect(x, 0, x + 2.6, SH, (30, 58, 54))
        for y in (12, 30, 48): d.line([(x, y), (x + 2.6, y)], (18, 38, 40), 0.8)
        d.poly([(x + 2, 20 + i % 4 * 6), (x + 12, 16 + i % 4 * 6), (x + 3, 23 + i % 4 * 6)], (42, 78, 66))
    d.line([(118, 8), (112, 18), (119, 24), (113, 36)], (190, 90, 200), 1.0)
def end_lose(d):
    grad(d, (22, 16, 38), (60, 34, 60)); hills(d, 44, 4, (36, 26, 50), 361); d.rect(0, 52, SW, SH, (46, 34, 50))
    r = random.Random(362)
    for i in range(9):
        x = 20 + i * 17 + r.uniform(-4, 4); y = r.uniform(50, 60); a = r.uniform(-0.6, 0.6); ca, sa = math.cos(a), math.sin(a)
        pts = [(x + px * ca - py * sa, y + (px * sa + py * ca) * 0.6) for px, py in ((-7, -4), (7, -4), (7, 4), (-7, 4))]
        d.poly(pts, (226, 214, 206)); d.line([(x - 4 * ca, y - 4 * sa * 0.6), (x + 4 * ca, y + 4 * sa * 0.6)], (190, 50, 60), 1.4)
    moon(d, 150, 14, 7)
    for i in range(10): x = r.uniform(10, 174); y = r.uniform(8, 44); d.rect(x, y, x + 2.4, y + 1.4, (200, 70, 80))
for n, f in (("reimu", end_reimu), ("marisa", end_marisa), ("remilia", end_remilia), ("mokou", end_mokou), ("renko", end_renko), ("normal", end_normal), ("lose", end_lose)):
    scene("end_" + n, f)

# 标题画面背景（立绘由游戏叠加）
d = Dr(200, 150, S)
grad(d, (10, 8, 32), (76, 44, 106), bands=14); stars(d, 130, 112, 31); moon(d, 152, 36, 21)
hills(d, 116, 6, (32, 30, 64), 32); hills(d, 130, 4, (22, 20, 46), 33)
torii(d, 100, 150, 1.7, (156, 44, 64))
d.save("title_art")

# 第一章战斗背景：雾之湖（纵向可循环）
d = Dr(200, 256, S)
d.rect(0, 0, 200, 256, (24, 36, 70))
r = random.Random(41)
for i in range(300):
    x = r.uniform(0, 200); y = r.uniform(0, 256); l = r.uniform(4, 18)
    c = r.choice([(34, 52, 94), (30, 46, 86), (44, 66, 112)])
    d.rect(x, y, x + l, y + 0.5, c)
    if x + l > 200:
        d.rect(0, y, x + l - 200, y + 0.5, c)
for i in range(40):
    x = r.uniform(0, 198); y = r.uniform(0, 255)
    d.rect(x, y, x + 0.5, y + 0.5, (156, 186, 226)); d.rect(x + 0.5, y, x + 1.5, y + 0.5, (94, 124, 174))
d.save("bg_lake")
# 第二章：红魔馆的走廊（红地毯）
d = Dr(200, 256, S)
d.rect(0, 0, 200, 256, (44, 26, 30)); d.rect(12, 0, 188, 256, (112, 30, 46))
for x in (16, 181.5):
    d.rect(x, 0, x + 2.5, 256, (206, 160, 70))
for yy in range(0, 256, 64):
    for xx in (60, 100, 140):
        d.poly([(xx, yy + 12), (xx + 14, yy + 32), (xx, yy + 52), (xx - 14, yy + 32)], (96, 24, 40))
        d.poly([(xx, yy + 22), (xx + 7, yy + 32), (xx, yy + 42), (xx - 7, yy + 32)], (128, 40, 56))
    d.rect(22, yy, 178, yy + 1, (96, 24, 40))
d.save("bg_mansion")
# 第三章：迷途竹林
d = Dr(200, 256, S)
d.rect(0, 0, 200, 256, (14, 34, 30))
r2 = random.Random(52)
for i in range(22):
    x = r2.uniform(0, 196); w = r2.uniform(2.5, 6); c = r2.choice([(34, 78, 54), (28, 64, 48), (44, 96, 62)])
    d.rect(x, 0, x + w, 256, c); d.rect(x + w * 0.7, 0, x + w, 256, dark(c, 0.8))
    for yy in range(int(r2.uniform(0, 32)), 256, 32):
        d.rect(x - 0.5, yy, x + w + 0.5, yy + 1, dark(c, 0.6))
for i in range(60):
    x = r2.uniform(0, 200); y = r2.uniform(0, 250); l = r2.uniform(4, 9); a = r2.uniform(-0.6, 0.6)
    d.poly([(x, y), (x + l * math.cos(a), y + l * math.sin(a) + 1.2), (x + l * 0.5, y - 1)], (60, 124, 74))
d.save("bg_bamboo")
# 魔理沙线第一章：魔法森林
d = Dr(200, 256, S)
d.rect(0, 0, 200, 256, (16, 30, 34))
r4 = random.Random(64)
for i in range(46):
    x = r4.uniform(0, 200); y = r4.uniform(0, 256); rr = r4.uniform(10, 22)
    c = r4.choice([(22, 52, 44), (26, 62, 48), (18, 44, 42), (30, 70, 56)])
    for dy in (0, 256, -256):
        d.ell(x, y + dy, rr, rr * 0.8, c)
        d.ell(x - rr * 0.25, y + dy - rr * 0.2, rr * 0.5, rr * 0.4, light(c, 0.12))
for i in range(30):
    x = r4.uniform(0, 198); y = r4.uniform(0, 254)
    c = r4.choice([(250, 120, 140), (160, 220, 255), (250, 230, 140)])
    d.ell(x, y, 1.6, 1.2, c); d.rect(x - 0.4, y + 1, x + 0.4, y + 2.6, (230, 230, 220))
d.save("bg_forest")
# 蕾米莉亚线第一章：红魔馆的前庭（石板路、玫瑰丛、远处的灯）
d = Dr(200, 256, S)
d.rect(0, 0, 200, 256, (26, 30, 48))
r5 = random.Random(88)
for yy in range(0, 256, 32):
    for xx in range(-1, 5):
        x0 = 52 + xx * 24 + (12 if (yy // 32) % 2 else 0)
        c = r5.choice([(58, 54, 78), (52, 50, 72), (64, 58, 82)])
        d.rect(max(50, x0), yy, min(150, x0 + 23), yy + 15, c)
        x1 = x0 + 12
        d.rect(max(50, x1), yy + 16, min(150, x1 + 23), yy + 31, dark(c, 0.92))
for side in (0, 1):
    for i in range(46):
        x = r5.uniform(0, 46); x = x if side == 0 else 200 - x
        y = r5.uniform(0, 256); rr = r5.uniform(7, 13)
        c = r5.choice([(28, 58, 48), (24, 50, 46), (34, 66, 52)])
        for dy in (0, 256, -256):
            d.ell(x, y + dy, rr, rr * 0.8, c)
    for i in range(30):
        x = r5.uniform(2, 46); x = x if side == 0 else 200 - x
        y = r5.uniform(4, 252); c = r5.choice([(206, 44, 66), (236, 84, 104), (176, 34, 60)])
        d.ell(x, y, 2.5, 2.2, c); d.ell(x + 0.3, y - 0.2, 1.2, 1.0, dark(c, 0.75)); d.ell(x - 0.9, y - 0.8, 0.6, 0.5, light(c, 0.4))
for x in (47, 150):
    d.rect(x, 0, x + 3, 256, (88, 78, 104))
for yy in (30, 158):
    for x in (48.5, 151.5):
        d.ell(x, yy, 6, 6, (70, 56, 80)); d.ell(x, yy, 3.6, 3.6, (250, 206, 120)); d.ell(x, yy, 1.8, 1.8, WHITE)
d.save("bg_garden")
# 蕾米莉亚线第二章：红魔馆的地下室（石砖、裂痕、散落的玩偶棉絮和七色碎光）
d = Dr(200, 256, S)
d.rect(0, 0, 200, 256, (30, 20, 30))
r6 = random.Random(495)
for row in range(16):
    for xx in range(-1, 6):
        x0 = xx * 40 + (20 if row % 2 else 0); c = r6.choice([(50, 32, 44), (44, 28, 40), (56, 36, 46), (48, 30, 48)])
        d.rect(x0 + 0.5, row * 16 + 0.5, x0 + 39.5, row * 16 + 15.5, c)
        d.rect(x0 + 0.5, row * 16 + 0.5, x0 + 39.5, row * 16 + 1.5, light(c, 0.08))
for i in range(9):
    x = r6.uniform(14, 186); y = r6.uniform(10, 240)
    pts = [(x, y)]
    for k in range(5):
        x += r6.uniform(-9, 9); y += r6.uniform(4, 11); pts.append((x, y))
    d.line(pts, (20, 12, 22), 1.0)
for i in range(26):
    x = r6.uniform(4, 196); y = r6.uniform(4, 250); c = r6.choice([(120, 200, 240), (170, 100, 230), (240, 110, 160), (240, 170, 80), (230, 220, 110), (120, 210, 120)])
    w = r6.uniform(1.2, 2.4)
    d.poly([(x, y - w * 1.6), (x + w, y), (x, y + w * 1.6), (x - w, y)], dark(c, 0.62)); d.px(x - 0.5, y - 0.8, light(c, 0.3))
d.save("bg_cellar")
# 妹红线第一章：人间之里（瓦房屋顶、土路、灯笼）
d = Dr(200, 256, S)
d.rect(0, 0, 200, 256, (58, 50, 52))
r7 = random.Random(311)
for i in range(90):
    x = r7.uniform(56, 144); y = r7.uniform(0, 254); d.ell(x, y, r7.uniform(1, 2.6), r7.uniform(0.7, 1.6), r7.choice([(70, 60, 60), (50, 42, 46), (78, 68, 64)]))
for side in (0, 1):
    for yy, col in ((4, (52, 60, 86)), (92, (74, 56, 62)), (176, (48, 66, 72))):
        x0, x1 = (-6, 50) if side == 0 else (150, 206)
        yy2 = yy + (24 if side else 0)
        for off in (0, -256):
            y0 = yy2 + off
            d.rect(x0, y0, x1, y0 + 66, dark(col, 0.72)); d.rect(x0, y0 + 2, x1, y0 + 62, col)
            for k in range(8):
                d.rect(x0, y0 + 4 + k * 7.5, x1, y0 + 5 + k * 7.5, dark(col, 0.76))
                for j in range(8):
                    xx = x0 + j * 7.4 + (3.7 if k % 2 else 0); d.rect(xx, y0 + 5 + k * 7.5, xx + 0.8, y0 + 11.5 + k * 7.5, dark(col, 0.82))
            xr = x1 - 5 if side == 0 else x0
            d.rect(xr, y0, xr + 5, y0 + 66, light(col, 0.14))
for x, y in ((56, 40), (144, 70), (56, 168), (144, 206)):
    d.ell(x, y, 8, 9, (92, 62, 54)); d.ell(x, y, 4.4, 5.4, (236, 110, 70)); d.ell(x, y, 2.4, 3.6, (255, 222, 140)); d.rect(x - 2, y - 6.4, x + 2, y - 5, (40, 30, 34)); d.rect(x - 2, y + 5, x + 2, y + 6.2, (40, 30, 34))
d.save("bg_village")
# 妹红线第二章：白玉楼（长石阶、枯山水、飘落的樱花）
d = Dr(200, 256, S)
d.rect(0, 0, 200, 256, (36, 34, 58))
r8 = random.Random(808)
for i in range(16):
    c = (74, 72, 100) if i % 2 == 0 else (66, 64, 92)
    d.rect(44, i * 16, 156, i * 16 + 15, c); d.rect(44, i * 16, 156, i * 16 + 1.6, (108, 106, 138)); d.rect(44, i * 16 + 14, 156, i * 16 + 16, (44, 42, 68))
for x in (38, 156):
    d.rect(x, 0, x + 6, 256, (54, 52, 80)); d.rect(x, 0, x + 1, 256, (90, 88, 120))
for side in (0, 1):
    for i in range(24):
        x = r8.uniform(-4, 34); x = x if side == 0 else 200 - x
        y = r8.uniform(0, 256); rr = r8.uniform(8, 15); c = r8.choice([(196, 130, 166), (178, 112, 152), (214, 150, 182)])
        for dy in (0, 256, -256):
            d.ell(x, y + dy, rr, rr * 0.78, dark(c, 0.62)); d.ell(x - 1, y + dy - 1.4, rr * 0.72, rr * 0.5, dark(c, 0.8))
for i in range(80):
    x = r8.uniform(2, 198); y = r8.uniform(2, 252); d.ell(x, y, 1.3, 0.8, r8.choice([(250, 196, 216), (236, 168, 198), (255, 224, 234)]))
for x, y in ((41, 60), (159, 188)):
    d.rect(x - 4, y, x + 4, y + 12, (112, 110, 134)); d.rect(x - 6, y - 3, x + 6, y, (140, 138, 160)); d.rect(x - 2, y + 2, x + 2, y + 8, (190, 226, 255))
d.save("bg_hakugyoku")
# 莲子线第一章：莲台野（墓石、卒塔婆、彼岸花、小路）
d = Dr(200, 256, S)
d.rect(0, 0, 200, 256, (26, 32, 44))
r9 = random.Random(230)
for i in range(70):
    x = r9.uniform(0, 200); y = r9.uniform(0, 256); w = r9.uniform(6, 16)
    for dy in (0, 256, -256): d.ell(x, y + dy, w, w * 0.6, r9.choice([(30, 38, 50), (24, 30, 40), (32, 42, 48)]))
for i in range(9):
    x = 100 + math.sin(i / 8 * math.tau) * 10; y = i * 32
    d.ell(x, y, 22, 11, (50, 52, 64)); d.ell(x - 2, y - 1.5, 17, 7, (58, 60, 74))
def grave(x, y, k):
    c = (98, 104, 124)
    d.rect(x - 9 * k, y + 8 * k, x + 9 * k, y + 13 * k, dark(c, 0.62)); d.rect(x - 6 * k, y - 10 * k, x + 6 * k, y + 8 * k, dark(c, 0.8)); d.rect(x - 6 * k, y - 10 * k, x + 3 * k, y + 8 * k, c); d.rect(x - 6 * k, y - 10 * k, x + 6 * k, y - 8.6 * k, light(c, 0.25))
    for j in range(3): d.rect(x - 2 * k, y - 6 * k + j * 4 * k, x + 0.4 * k, y - 4 * k + j * 4 * k, dark(c, 0.6))
for side in (0, 1):
    for i in range(6):
        y = 20 + i * 43 + side * 20; x = r9.uniform(14, 48); x = x if side == 0 else 200 - x
        grave(x, y, r9.uniform(0.8, 1.15))
        d.rect(x + 11, y - 13, x + 12.6, y + 11, (116, 96, 84)) if i % 2 else None
for i in range(44):
    x = r9.uniform(2, 66); x = x if i % 2 else 200 - x; y = r9.uniform(6, 250)
    d.line([(x, y), (x, y + 5)], (54, 84, 66), 0.6)
    for a in range(5): d.line([(x, y), (x + math.cos(a * 0.785 + math.pi) * 3, y + math.sin(a * 0.785 + math.pi) * 3)], (196, 62, 76), 0.7)
d.save("bg_rendaino")
# 莲子线第二章：守矢神社（山道石板、御柱、注连绳、红叶）
d = Dr(200, 256, S)
d.rect(0, 0, 200, 256, (34, 44, 58))
r10 = random.Random(1007)
for i in range(60):
    x = r10.uniform(0, 200); y = r10.uniform(0, 256); w = r10.uniform(8, 18)
    for dy in (0, 256, -256): d.ell(x, y + dy, w, w * 0.6, r10.choice([(38, 52, 62), (32, 42, 58), (42, 54, 60)]))
for row in range(16):
    for col in range(4):
        x0 = 58 + col * 21 + (4 if row % 2 else 0); c = r10.choice([(76, 82, 98), (68, 74, 92), (82, 88, 102)])
        d.rect(x0 + 0.5, row * 16 + 0.5, x0 + 20.5, row * 16 + 15.5, c); d.rect(x0 + 0.5, row * 16 + 0.5, x0 + 20.5, row * 16 + 1.6, light(c, 0.1))
for i in range(36):
    side = i % 2; x = r10.uniform(-2, 30); x = x if side else 200 - x; y = r10.uniform(0, 256); w = r10.uniform(7, 13); c = r10.choice([(150, 74, 58), (166, 96, 60), (134, 62, 58)])
    for dy in (0, 256, -256): d.ell(x, y + dy, w, w * 0.75, dark(c, 0.62)); d.ell(x - 1, y + dy - 1.4, w * 0.7, w * 0.5, dark(c, 0.8))
for x, y in ((40, 40), (160, 100), (40, 168), (160, 226)):
    c = (150, 112, 82)
    d.rect(x - 6, y - 34, x + 6, y + 22, dark(c, 0.62)); d.rect(x - 6, y - 34, x + 2, y + 22, dark(c, 0.82)); d.ell(x, y - 34, 6, 3, light(c, 0.1)); d.ell(x, y - 34, 3.4, 1.6, dark(c, 0.8))
    d.rect(x - 7, y - 16, x + 7, y - 11, (214, 200, 160)); d.poly([(x - 4, y - 11), (x - 1, y - 11), (x - 2, y - 4), (x - 5, y - 5)], WHITE); d.poly([(x + 2, y - 11), (x + 5, y - 11), (x + 4, y - 4), (x + 1, y - 5)], WHITE)
d.save("bg_moriya")
# 雾：先画白块再模糊，边缘柔和
m = Image.new("L", (192 * S, 48 * S), 0)
md = ImageDraw.Draw(m)
for i in range(9):
    cx = r.uniform(40, 152) * S; cy = r.uniform(16, 32) * S; rx = r.uniform(18, 40) * S; ry = r.uniform(5, 10) * S
    md.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=70)
m = m.filter(ImageFilter.GaussianBlur(7 * S))
mist = Image.new("RGBA", m.size, (206, 220, 244, 255)); mist.putalpha(m)
mist.save(os.path.join(OUT, "mist.png"))

# 物品卡面背景（行囊与详情页用）：按流派配色，带一个淡淡的纹样
def card_bg(key, c, motif):
    d = Dr(24, 32, S)
    for i in range(16):
        k = i / 15
        d.rect(0, i * 2, 24, i * 2 + 2, tuple(int(c[j] * (0.55 + 0.45 * (1 - k))) for j in range(3)))
    m = light(c, 0.25)
    motif(d, tuple(m[:3]))
    d.rect(0, 0, 24, 1, light(c, 0.5)); d.rect(0, 31, 24, 32, dark(c, 0.5)); d.rect(0, 0, 1, 32, light(c, 0.3)); d.rect(23, 0, 24, 32, dark(c, 0.6))
    d.save("card_" + key)
def m_atk(d, c):
    d.rect(7, 5, 17, 27, c); d.rect(8.5, 6.5, 15.5, 25.5, dark(c, 0.8))
def m_graze(d, c):
    for i in range(5):
        d.line([(2 + i * 5, 30), (10 + i * 5, 2)], c, 0.6)
def m_bomb(d, c):
    d.ell(12, 16, 9, 9, c); d.ell(12, 16, 7.6, 7.6, dark(c, 0.8)); d.ell(12, 12, 2, 2, c); d.ell(12, 20, 2, 2, c)
def m_burst(d, c):
    for i in range(8):
        a = i * math.pi / 4
        d.poly([(12, 16), (12 + math.cos(a - 0.12) * 13, 16 + math.sin(a - 0.12) * 13), (12 + math.cos(a + 0.12) * 13, 16 + math.sin(a + 0.12) * 13)], c)
def m_fam(d, c):
    d.ell(12, 10, 4.5, 4.5, c); d.poly([(12, 13), (19, 27), (5, 27)], c)
def m_slow(d, c):
    d.poly([(2, 16), (12, 9), (22, 16), (12, 23)], c); d.ell(12, 16, 4, 4, dark(c, 0.75))
def m_misc(d, c):
    d.ell(12, 16, 8, 8, c); d.rect(9.5, 13.5, 14.5, 18.5, dark(c, 0.75))
for key, col, mo in (("atk", (120, 70, 150), m_atk), ("graze", (50, 130, 160), m_graze), ("bomb", (160, 60, 80), m_bomb), ("burst", (180, 110, 50), m_burst),
                     ("fam", (170, 90, 150), m_fam), ("slow", (60, 130, 90), m_slow), ("misc", (86, 92, 130), m_misc)):
    card_bg(key, col, mo)

# 宝具图标（字符像素画，单独放在 gen_relics.py）
import gen_relics
gen_relics.main()

# 应用图标
ic = Dr(192, 192, 1)
grad(ic, (46, 28, 96), (136, 56, 116), bands=24)
ic.ell(96, 96, 80, 80, (252, 242, 218)); ic.ell(96, 96, 72, 72, (66, 40, 106))
ic.paste(char_img("reimu", 3.2).crop((0, 24, 154, 194)), 19, 14)
ic.im.save(os.path.join(ROOT, "assets", "icon.png"))

# 预览图（开发用）
names = ["c_marisa", "c_alice"]
sheet = Image.new("RGBA", (len(names) * 104, 560), (50, 46, 80, 255))
for i, n in enumerate(names):
    im = Image.open(os.path.join(OUT, n + ".png"))
    sheet.alpha_composite(im.resize((im.width * 2, im.height * 2), Image.NEAREST), (i * 104 + 4, 6))
for i, n in enumerate(PORTRAITS[14:]):
    sheet.alpha_composite(Image.open(os.path.join(OUT, "p_%s.png" % n)), (i * 172 + 4, 160))
sheet.alpha_composite(Image.open(os.path.join(OUT, "bullets.png")), (4, 366 + 44))
sheet.save("/tmp/art_chars.png")
sc = Image.new("RGBA", (SW * S * 2 + 6, (SH * S + 4) * 4), (20, 20, 30, 255))
for i, n in enumerate(["ev_shrine", "ev_kappa", "ev_fairies", "ev_tea", "ev_kedama", "ev_kourin", "ev_rest"]):
    sc.alpha_composite(Image.open(os.path.join(OUT, n + ".png")), ((i % 2) * (SW * S + 6), (i // 2) * (SH * S + 4)))
sc.alpha_composite(Image.open(os.path.join(ROOT, "assets", "icon.png")).resize((128, 128)), (SW * S + 100, 3 * (SH * S + 4)))
sc.save("/tmp/art_scenes.png")
print("ok")
