class_name Waves
## 生成一场战斗的波次。每波是 [{t, kind, move}...]；精英/Boss 战是 [{t, boss}]。
## 每场从 TPL_N（26）种编队模板里随机抽 3 种，再混入本章的机制小怪，保证每场都不一样。

static var _mobs := ["fairy", "fairy_red", "bigfairy", "kedama"]

const TPL_N := 26

static func build(chapter: int, floor_i: int, kind: String) -> Array:
	var ch: Dictionary = G.chap(chapter)
	if kind == "boss":
		return [[{"t": 0.0, "boss": ch.boss}]]
	if kind == "elite":
		# 同一章里不重复：先打没打过的精英，都打过了再随机
		var seen: Array = G.run.get("elites_seen", [])
		var left: Array = ch.elites.filter(func(x): return not seen.has(x))
		if left.is_empty():
			left = ch.elites.duplicate()
		var pick: String = left[G.rng.randi_range(0, left.size() - 1)]
		seen.append(pick)
		G.run["elites_seen"] = seen
		return [[{"t": 0.0, "boss": pick}]]
	var f := floor_i
	var sets: Array = ["mobs", "mobs2", "mobs3"].filter(func(k): return ch.has(k))   # 每场战斗随机用一组小怪
	_mobs = ch[sets[mini(int(G.rng.randf() * sets.size()), sets.size() - 1)]]
	var sp: Array = ch.get("specials", [])
	var tpl := range(TPL_N)
	for i in range(tpl.size() - 1, 0, -1):
		var j := G.rng.randi_range(0, i)
		var tmp: int = tpl[i]; tpl[i] = tpl[j]; tpl[j] = tmp
	if G.rookie(1):   # 第一次玩的第一场：只有妖精和毛玉，编队也挑简单的，先学会移动
		_mobs = ch["mobs"]
		tpl = [0, 4, 6]
	var waves := []
	var used := []
	# 小怪密度：第 2 章 ×2.4、第 3 章 ×4、第 4 章 ×4.5。多出来的部分用其他编队模板，按批次错开出场
	var dens: float = [1.0, 1.0, 2.4, 4.0, 4.5][clampi(chapter, 1, 4)]
	for i in 3:
		var w := _template(tpl[i], f)
		var extra := dens - 1.0
		var c := 0
		while extra > 0.0:
			if extra < 1.0 and G.rng.randf() >= extra:
				break
			c += 1
			for s0 in _template(tpl[(i + c * 2) % tpl.size()], f):
				s0.t += c * 2.4
				w.append(s0)
			extra -= 1.0
		if f >= 4:
			w += _reds(2, 8.0)
		# 机制小怪：第 1 层没有；之后每波一组，高层两组
		var n_sp := 0 if f <= 1 else (1 if f <= 4 else 2)
		if chapter == 1 and f == 2 and i == 0:
			n_sp = 0
		for k in n_sp:
			var pool := sp.filter(func(x): return not used.has(x))
			if pool.is_empty():
				used.clear()
				pool = sp
			var id: String = pool[G.rng.randi_range(0, pool.size() - 1)]
			used.append(id)
			w += _special(id, G.rng.randf_range(1.0, 4.0) + k * 3.0)
		w.sort_custom(func(a, b): return a.t < b.t)
		waves.append(w)
	return waves

static func _template(id: int, f: int) -> Array:
	match id:
		0: return _line(3 + int(f >= 3), 0.0) + _stream(4, 3.0) + _line(3, 6.5)
		1: return _stream(5, 0.0) + _reds(2 + int(f >= 4), 1.5) + _line(4, 6.0)
		2: return _big(0.0) + _line(3, 4.0) + _stream(4, 7.0)
		3: return _stream(4, 0.0, 1) + _stream(4, 0.2, -1) + _reds(3, 2.5) + _line(3, 6.0)
		4: return _line(5, 0.0) + _reds(2, 3.0) + _stream(5, 5.5)
		5: return _reds(3, 0.0) + _big(3.0) + _stream(4, 7.0)
		6: return _cross(4, 0.0) + _reds(2, 2.0) + _cross(4, 4.5) + _line(3, 7.0)
		7: return _wheel(6, 0.0, G.FIELD_W / 2.0, 34.0, 9.0) + _stream(4, 3.5) + _reds(2, 6.5)
		8: return _snake(10, 0.0) + _reds(2, 3.0) + _snake(6, 5.5) + _line(3, 7.0)
		9: return _vee(5 + int(f >= 4) * 2, 0.0) + _arcs(4, 3.0) + _reds(2, 6.0)
		10: return [_hover(_mobs[2], 0.0, G.FIELD_W / 2, 74.0, 11.0)] + _wheel(4, 0.6, G.FIELD_W / 2.0, 36.0, 9.0, false) + _arcs(4, 6.0)
		12: return _stairs(5, 0.0) + _loop(5, 3.0) + _reds(2, 6.0)
		13: return _grid(0.0) + _fountain(4, 4.0) + _reds(2, 6.5)
		14: return _convoy(0.0) + _line(3, 3.5) + _convoy(6.0)
		15: return _fountain(4, 0.0) + _reds(3, 2.0) + _loop(6, 5.5)
		16: return _columns(4, 0.0) + _big(2.5) + _columns(3, 7.0)
		17: return _stairs(4, 0.0, 1) + _stairs(4, 3.5, -1) + _stream(4, 6.5)
		18: return _shape(HEART, 0.0) + _stream(4, 4.5) + _reds(2, 7.0)
		19: return _carousel(0.0) + _arcs(4, 6.0)
		20: return _braid(7, 0.0) + _reds(3, 3.5) + _line(3, 7.0)
		21: return _burst_out(6, 0.0) + _reds(2, 2.5) + _burst_out(6, 5.0)
		22: return _rising(4, 0.0) + _line(4, 2.0) + _rising(3, 6.5)
		23: return _shape(STAR, 0.0) + _cross(4, 5.0)
		24: return _sweep(6, 0.0) + _reds(2, 3.0) + _sweep(6, 5.0)
		25: return _escort(0.0) + _fountain(3, 5.0) + _line(3, 7.5)
	return _wheel(4, 0.0, 52.0, 24.0, 8.0, false) + _wheel(4, 0.5, G.FIELD_W - 52.0, 24.0, 8.0, false) + _cross(4, 4.0) + _reds(2, 6.5)

const HEART := [[0, 40], [-26, 14], [26, 14], [-48, 0], [48, 0], [-62, 24], [62, 24], [-40, 50], [40, 50], [-20, 70], [20, 70], [0, 88]]
const STAR := [[0, -4], [-14, 26], [14, 26], [-52, 28], [52, 28], [-24, 48], [24, 48], [-34, 80], [34, 80], [0, 62]]

## 摆图案：按 [横, 纵] 一个个飞到位，排成心形、星形
static func _shape(pts: Array, t0: float) -> Array:
	var out := []
	for i in pts.size():
		out.append(_hover(_mobs[3], t0 + i * 0.16, G.FIELD_W / 2.0 + pts[i][0], 40.0 + pts[i][1], 7.0))
	return out

## 走马灯：里外两圈，反着转
static func _carousel(t0: float) -> Array:
	var c := G.FIELD_W / 2.0
	var sp := 1.0 if G.rng.randf() < 0.5 else -1.0
	var out := []
	for i in 7:
		out.append({"t": t0, "kind": _mobs[3], "move": {"type": "wheel", "cx": c, "cy": 84.0, "r": 54.0, "ang": i * TAU / 7.0, "spin": sp * 0.8, "stay": 9.0}})
	for i in 3:
		out.append({"t": t0, "kind": _mobs[0], "move": {"type": "wheel", "cx": c, "cy": 84.0, "r": 22.0, "ang": i * TAU / 3.0, "spin": -sp * 1.4, "stay": 9.0}})
	return out

## 麻花：两股绞在一起落下来
static func _braid(n: int, t0: float) -> Array:
	var out := []
	var c := G.FIELD_W / 2.0 + G.rng.randf_range(-24, 24)
	for i in n:
		for s in [1.0, -1.0]:
			out.append({"t": t0 + i * 0.4, "kind": _mobs[3], "move": {"type": "swoop", "x0": c, "dir": s * 1.25, "speed": 54.0}})
	return out

## 散开：聚在正中间，一起往四面飞走
static func _burst_out(n: int, t0: float) -> Array:
	var out := []
	var c := Vector2(G.FIELD_W / 2.0, 74.0)
	var a0 := G.rng.randf() * TAU
	for i in n:
		var v := Vector2.from_angle(a0 + i * TAU / n)
		out.append(_curve(_mobs[3], t0, [Vector2(c.x + (i - (n - 1) / 2.0) * 12.0, -12), c + v * 10.0, c - v * 34.0, c + v * 150.0], 5.0))
	return out

## 从两边中段升上来，绕到上方再出手
static func _rising(n: int, t0: float) -> Array:
	var out := []
	var W := G.FIELD_W
	for i in n:
		for s in [1.0, -1.0]:
			var x: float = -12.0 if s > 0 else W + 12.0
			out.append(_curve(_mobs[3], t0 + i * 0.5, [Vector2(x, 170), Vector2(x + s * 60.0, 150), Vector2(W / 2.0 - s * 20.0, 90), Vector2(W / 2.0 + s * 30.0, -14)], 4.6))
	return out

## 扫帚：一排斜着从左到右（或反过来）刷过去
static func _sweep(n: int, t0: float) -> Array:
	var out := []
	var W := G.FIELD_W
	var s := 1.0 if G.rng.randf() < 0.5 else -1.0
	for i in n:
		var y := 34.0 + i * 15.0
		out.append(_curve(_mobs[3], t0 + i * 0.12, [Vector2(W / 2.0 - s * (W / 2.0 + 12.0), y), Vector2(W / 2.0 - s * 40.0, y), Vector2(W / 2.0 + s * 40.0, y + 10.0), Vector2(W / 2.0 + s * (W / 2.0 + 14.0), y + 10.0)], 5.5))
	return out

## 护送：大的走中间，小的在四周转
static func _escort(t0: float) -> Array:
	return [_hover(_mobs[2], t0 + 0.6, G.FIELD_W / 2.0, 78.0, 9.5)] + _wheel(6, t0, G.FIELD_W / 2.0, 44.0, 9.0, false)

static func _curve(kind: String, t: float, p: Array, dur: float) -> Dictionary:
	return {"t": t, "kind": kind, "move": {"type": "curve", "p": p, "dur": dur}}

## 两侧交叉：左右两队同时横穿，一高一低，在中间错开
static func _cross(n: int, t0: float) -> Array:
	var out := []
	var W := G.FIELD_W
	var y := G.rng.randf_range(38, 60)
	var up := 1.0 if G.rng.randf() < 0.5 else -1.0
	for i in n:
		for s in [1.0, -1.0]:
			var a: float = -12.0 if s > 0 else W + 12.0
			var b: float = W - a
			var y0: float = y + 14.0 + 22.0 * s * up
			out.append(_curve(_mobs[3], t0 + i * 0.45, [Vector2(a, y0), Vector2(lerpf(a, b, 0.35), y0 + 34.0), Vector2(lerpf(a, b, 0.65), y0 + 34.0), Vector2(b, y0)], 4.4))
	return out

## 弧线：从上方落下来，在中间拐弯，从侧边飞走；左右各半
static func _arcs(n: int, t0: float) -> Array:
	var out := []
	var W := G.FIELD_W
	var d := G.rng.randf_range(96, 124)
	for i in n:
		for s in [1.0, -1.0]:
			var c := W / 2.0
			out.append(_curve(_mobs[3], t0 + i * 0.4, [Vector2(c + s * 22.0, -12), Vector2(c + s * 14.0, d), Vector2(c + s * 50.0, d + 26.0), Vector2(c + s * (c + 14.0), d - 34.0)], 4.2))
	return out

## 长蛇：一长串左右摆着游下来，最后从侧边离开
static func _snake(n: int, t0: float) -> Array:
	var out := []
	var W := G.FIELD_W
	var s := 1.0 if G.rng.randf() < 0.5 else -1.0
	var c := W / 2.0
	var y := G.rng.randf_range(0, 24)
	for i in n:
		out.append(_curve(_mobs[3], t0 + i * 0.3, [Vector2(c - s * 74.0, -12), Vector2(c + s * 190.0, 44.0 + y), Vector2(c - s * 190.0, 96.0 + y), Vector2(c + s * (c + 14.0), 150.0 + y)], 6.0))
	return out

## 转轮：n 只围成一圈转着落下来
static func _wheel(n: int, t0: float, cx: float, r: float, stay: float, sway := true) -> Array:
	var out := []
	var sp := 1.0 if G.rng.randf() < 0.5 else -1.0
	for i in n:
		out.append({"t": t0, "kind": _mobs[0], "move": {"type": "wheel", "cx": cx, "cy": 78.0, "r": r, "ang": i * TAU / n, "spin": sp * 1.1, "stay": stay, "sway": 26.0 if sway else 0.0}})
	return out

## 雁阵：排成 V 字压下来
static func _vee(n: int, t0: float) -> Array:
	var out := []
	var m := n / 2
	for i in n:
		var k := i - m
		out.append(_hover(_mobs[0], t0 + absi(k) * 0.25, G.FIELD_W / 2.0 + k * 25.0, 96.0 - absi(k) * 17.0, 8.0))
	return out

## 翻筋斗：从一侧飞进来，在中间绕一个圈，再从另一侧飞走
static func _loop(n: int, t0: float) -> Array:
	var out := []
	var W := G.FIELD_W
	var s := 1.0 if G.rng.randf() < 0.5 else -1.0
	var y := G.rng.randf_range(34, 54)
	for i in n:
		out.append(_curve(_mobs[3], t0 + i * 0.32, [Vector2(W / 2.0 - s * (W / 2.0 + 12.0), y), Vector2(W / 2.0 + s * 190.0, y + 130.0), Vector2(W / 2.0 - s * 190.0, y + 130.0), Vector2(W / 2.0 + s * (W / 2.0 + 12.0), y)], 5.6))
	return out

## 喷泉：从正上方落下来，一对一对往两边洒开，一对比一对远
static func _fountain(n: int, t0: float) -> Array:
	var out := []
	var c := G.FIELD_W / 2.0
	for i in n:
		for s in [1.0, -1.0]:
			var x: float = 26.0 + i * 20.0
			out.append(_curve(_mobs[3], t0 + i * 0.5, [Vector2(c, -12), Vector2(c + s * x * 0.3, 60.0), Vector2(c + s * x, 40.0), Vector2(c + s * (x + 34.0), G.field_h() + 14.0)], 5.4))
	return out

## 左右两列直直地落下来，到一半互相换边
static func _columns(n: int, t0: float) -> Array:
	var out := []
	var W := G.FIELD_W
	for i in n:
		for s in [1.0, -1.0]:
			var a: float = W / 2.0 - s * 72.0
			out.append(_curve(_mobs[3], t0 + i * 0.5, [Vector2(a, -12), Vector2(a, 130.0), Vector2(W - a, 90.0), Vector2(W - a, G.field_h() + 14.0)], 6.0))
	return out

## 车队：一只火力点领头横穿过去，后面跟着三只小的
static func _convoy(t0: float) -> Array:
	var out := []
	var W := G.FIELD_W
	var s := 1.0 if G.rng.randf() < 0.5 else -1.0
	var y := G.rng.randf_range(44, 84)
	for i in 4:
		out.append(_curve(_mobs[3] if i else _mobs[1], t0 + i * 0.5, [Vector2(W / 2.0 - s * (W / 2.0 + 14.0), y), Vector2(W / 2.0 - s * 30.0, y + 26.0), Vector2(W / 2.0 + s * 30.0, y - 26.0), Vector2(W / 2.0 + s * (W / 2.0 + 14.0), y)], 7.0))
	return out

## 楼梯：从高到低斜着排开
static func _stairs(n: int, t0: float, side := 0) -> Array:
	var out := []
	var W := G.FIELD_W
	var s := float(side) if side != 0 else (1.0 if G.rng.randf() < 0.5 else -1.0)
	for i in n:
		var k := i / (n - 1.0)
		out.append(_hover(_mobs[0], t0 + i * 0.35, W / 2.0 + s * lerpf(-74.0, 74.0, k), 44.0 + k * 62.0, 7.0))
	return out

## 方阵：上三下二，中间夹一只火力点
static func _grid(t0: float) -> Array:
	var out := []
	var c := G.FIELD_W / 2.0
	for i in 3:
		out.append(_hover(_mobs[0], t0 + i * 0.2, c + (i - 1) * 46.0, 48.0, 8.0))
	for s in [1.0, -1.0]:
		out.append(_hover(_mobs[0], t0 + 0.7, c + s * 46.0, 98.0, 8.0))
	out.append(_hover(_mobs[1], t0 + 1.0, c, 76.0, 8.0))
	return out

static func _hover(kind: String, t: float, x: float, y: float, stay: float) -> Dictionary:
	return {"t": t, "kind": kind, "move": {"type": "hover", "tx": x, "ty": y, "stay": stay}}

static func _special(id: String, t0: float) -> Array:
	var r: RandomNumberGenerator = G.rng
	var W := G.FIELD_W
	match id:
		"m_heal", "m_drum":
			return [_hover(id, t0, r.randf_range(56, W - 56), r.randf_range(44, 60), 12.0)]
		"m_bell":
			return [_hover(id, t0, r.randf_range(40, W - 40), r.randf_range(60, 90), 9.0)]
		"m_twin":
			var y := r.randf_range(56, 84)
			return [_hover(id, t0, r.randf_range(34, 66), y, 14.0), _hover(id, t0 + 0.2, W - r.randf_range(34, 66), y + r.randf_range(-12, 12), 14.0)]
		"m_curtain":
			return [_hover(id, t0, r.randf_range(60, W - 60), 44.0, 10.0)]
		"m_magnet":
			return [_hover(id, t0, r.randf_range(50, W - 50), 88.0, 12.0)]
		"m_fade":
			return [_hover(id, t0, r.randf_range(36, 80), 58.0, 10.0), _hover(id, t0 + 1.7, W - r.randf_range(36, 80), 72.0, 10.0)]
		"m_shell":
			return [_hover(id, t0, r.randf_range(40, W - 40), r.randf_range(46, 64), 10.0)]
		"m_shield":
			return [_hover(id, t0, r.randf_range(60, W - 60), 66.0, 13.0)]
		"m_split":
			return [_hover(id, t0, r.randf_range(50, W - 50), 62.0, 10.0)]
		"m_bomber":
			var out := []
			for i in 3:
				out.append({"t": t0 + i * 0.7, "kind": id, "move": {"type": "chase", "x0": r.randf_range(20, W - 20)}})
			return out
		"m_mine":
			return [_hover(id, t0, r.randf_range(40, W - 40), r.randf_range(80, 120), 9.0)]
		"m_sniper":
			return [_hover(id, t0, 26.0, r.randf_range(40, 60), 9.0), _hover(id, t0 + 0.6, W - 26.0, r.randf_range(40, 60), 9.0)]
		"m_guard":
			return [_hover(id, t0, W / 2.0 + r.randf_range(-20, 20), 72.0, 11.0)]
		"m_runner":
			return [{"t": t0, "kind": id, "move": {"type": "run", "dir": 1.0 if r.randf() < 0.5 else -1.0, "y": r.randf_range(50, 110)}}]
		"m_gap":
			return [{"t": t0, "kind": id, "move": {"type": "gapdive", "tx": r.randf_range(40, W - 40), "ty": r.randf_range(44, 70)}}]
		"m_mirror":
			return [{"t": t0, "kind": id, "move": {"type": "mirror", "tx": r.randf_range(40, W - 40), "ty": 56.0, "stay": 9.0}}]
	return []

static func _line(n: int, t0: float) -> Array:
	var out := []
	var y := G.rng.randf_range(42, 70)
	for i in n:
		var x := G.FIELD_W * (i + 1.0) / (n + 1.0)
		out.append(_hover(_mobs[0], t0 + i * 0.3, x, y + (i % 2) * 14.0, 7.0))
	return out

static func _reds(n: int, t0: float) -> Array:
	var out := []
	for i in n:
		var x := G.FIELD_W * (i + 1.0) / (n + 1.0) + G.rng.randf_range(-10, 10)
		out.append(_hover(_mobs[1], t0 + i * 0.5, x, G.rng.randf_range(50, 95), 8.0))
	return out

static func _stream(n: int, t0: float, side := 0) -> Array:
	var out := []
	var left := (G.rng.randf() < 0.5) if side == 0 else side > 0
	for i in n:
		out.append({"t": t0 + i * 0.35, "kind": _mobs[3], "move": {"type": "swoop", "x0": 55.0 if left else G.FIELD_W - 55.0, "dir": 1.0 if left else -1.0, "speed": 62.0}})
	return out

static func _big(t0: float) -> Array:
	return [_hover(_mobs[2], t0, G.FIELD_W / 2, 58.0, 11.0), _hover(_mobs[1], t0 + 1.0, 38.0, 86.0, 8.0), _hover(_mobs[1], t0 + 1.4, G.FIELD_W - 38.0, 86.0, 8.0)]
