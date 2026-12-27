class_name SpellsSenkai
## 第四个 Extra 关「神灵庙」（v0.83）：物部布都＆苏我屠自古，丰聪耳神子。符卡名出自《神灵庙》。
## 布都在左边扔平瓮、放火，屠自古在右边打雷；神子用光。

const IDS := ["ftj1", "ftj2", "ftj3", "ftj4", "mik1", "mik2", "mik3", "mik4", "mik5", "mik6", "mik7", "mik8", "mik9", "mik10"]
const RAINBOW := [0, 7, 2, 5, 1, 4, 3]
## 磐舟：船底、船舷、翘起来的两头
const BOAT := [Vector2(-34, -10), Vector2(-28, -3), Vector2(-21, 2), Vector2(-13, 5), Vector2(-4, 6), Vector2(4, 6), Vector2(13, 5), Vector2(21, 2), Vector2(28, -3), Vector2(34, -10), Vector2(-20, -5), Vector2(-10, -4), Vector2(0, -4), Vector2(10, -4), Vector2(20, -5)]

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

static func _later(e, sec: float, f: Callable) -> void:
	e.tm.get_or_add("later", []).append([sec, f])

## 一道会拐弯的闪电：同一个地方连着放一串弹，每颗都在同样的时候左拐右拐
static func _bolt(e, b, from: Vector2, ang: float, spd: float, n: int, col: int, side := 1.0) -> void:
	for i in n:
		_later(e, 0.01 + i * 0.055, func():
			var bl = Spells.shot(b, from, ang - side * 0.5, spd, 2, col if i > 1 else 6)
			if bl != null:
				e.tm.get_or_add("zig", []).append([bl, 0, side]))

static func _zigs(e) -> void:
	var l: Array = e.tm.get("zig", [])
	if l.is_empty():
		return
	for x in l:
		var seg := int(x[0].age / 0.34)
		if seg != x[1]:
			x[1] = seg
			x[0].vel = x[0].vel.rotated(x[2] * (1.0 if seg % 2 else -1.0))
	e.tm["zig"] = l.filter(func(x): return not x[0].dead)

## 平瓮：一只盘子（中间一颗、外面一圈），飞到地方摔碎
static func _plate(e, b, from: Vector2, to: Vector2, sec: float, col: int, n := 9) -> void:
	var v: Vector2 = (to - from) / sec
	var pts := [Vector2.ZERO]
	for i in 6:
		pts.append(Vector2.from_angle(TAU * i / 6.0) * 7.0)
	for i in 7:
		var bl = b.bullets.raw(from + pts[i], v, 1 if i == 0 else 0, col)
		if bl != null:
			bl.life = sec
	_later(e, sec, func():
		Au.sfx("shield_break", -18.0)
		b.fx.burst(to, Color(1.0, 0.85, 0.6), 8, 14.0)
		var off := randf() * TAU
		for i in n:
			Spells.shot(b, to, off + TAU * i / n, [62.0, 46.0][i % 2], [3, 2][i % 2], [7, col][i % 2]))

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	var futo := P + Vector2(-18.0, 2.0)
	var toji := P + Vector2(18.0, 2.0)
	SpellsMid._tick_later(e, dt)
	SpellsHeian._turns(e, dt)
	_zigs(e)
	match id:
		# ---------------------------------------------------------------- 物部布都＆苏我屠自古
		"ftj1":  # 投皿「物部氏的八十平瓮」：盘子一只接一只地扔出来，落到哪里就在哪里摔碎
			if Spells.every(e, "_a", 0.62, dt):
				var k := _n(e, "k")
				var to := Vector2(W * [0.2, 0.62, 0.85, 0.38, 0.72, 0.1][k % 6], H * [0.36, 0.28, 0.42, 0.46, 0.38, 0.3][k % 6])
				_plate(e, b, futo, to, 0.85, [7, 0, 5][k % 3], 11)
			if Spells.every(e, "b", 1.7, dt):
				_bolt(e, b, toji, Spells.aim(b, toji), 96.0, 9, 5, 1.0 if _n(e, "s") % 2 else -1.0)
			if Spells.every(e, "c", 2.3, dt):
				Spells.ring(b, P, 20, 44.0, randf() * TAU, 0, 6)
		"ftj2":  # 雷矢「Gagouji Cyclone」：闪电朝四面八方拐着弯窜出去，整片一起慢慢转
			if Spells.every(e, "_a", 1.25, dt):
				var k := _n(e, "k")
				for i in 7:
					_bolt(e, b, toji, k * 0.37 + TAU * i / 7.0, 82.0, 8, [5, 7, 2][k % 3], 1.0 if k % 2 else -1.0)
				Au.sfx("thunder", -14.0)
			if Spells.every(e, "b", 0.2, dt):
				var k2 := _n(e, "k2")
				for m in 2:
					Spells.shot(b, futo, k2 * 0.29 + PI * m, 46.0, 0, 7)
		"ftj3":  # 炎符「火烧樱井寺」：先亮出三条线，火柱从线上烧起来，火星往两边落
			if Spells.every(e, "_a", 2.1, dt):
				var k := _n(e, "k")
				var base: float = W * [0.18, 0.3, 0.06][k % 3]
				for i in 3:
					var x: float = base + i * W * 0.32 + randf_range(-6.0, 6.0)
					b.bullets.laser(Vector2(x, 0), PI / 2.0, 620.0, 15.0, 1.0, 0.7, 0)
					for m in 12:
						var y := H * (0.08 + 0.075 * m)
						_later(e, 1.05 + m * 0.02, func():
							for s in [-1.0, 1.0]:
								var bl = b.bullets.add(Vector2(x + s * 6.0, y), Vector2(s * (15.0 + 8.0 * (m % 3)), 20.0 + 7.0 * (m % 2)), 2 if m % 2 else 0, [0, 7][m % 2])
								if bl != null:
									bl.acc = Vector2(0, 12.0))
			if Spells.every(e, "b", 1.4, dt):
				Spells.fan(b, toji, Spells.aim(b, toji), 5, 0.8, 78.0, 2, 5)
		"ftj4":  # 天符「雨之磐舟」：石头做的船在天上来回走，船底下大雨，船过去的地方打一道雷
			var c := Vector2(W / 2.0 + sin(t * 0.55) * W * 0.36, H * 0.17 + sin(t * 1.4) * 5.0)
			if not SpellsTemple._carry(e, b, "boat", BOAT, c, sin(t * 1.1) * 0.08, 1, 6, dt, 2.0):
				return
			if t > 0.7 and Spells.every(e, "a", 0.1, dt):
				var k := _n(e, "k")
				for m in 2:
					var bl = b.bullets.add(c + Vector2(randf_range(-30.0, 30.0), 10.0), Vector2(randf_range(-26.0, 26.0), 40.0), 2, [1, 5, 1, 6][(k + m) % 4])
					if bl != null:
						bl.acc = Vector2(0, 20.0)
						bl.maxs = 78.0
			if Spells.every(e, "b", 1.9, dt):
				b.bullets.laser(Vector2(clampf(c.x + (W / 2.0 - c.x) * 1.4, 8.0, W - 8.0), 0), PI / 2.0, 620.0, 10.0, 0.9, 0.35, 7)
				_bolt(e, b, c + Vector2(0, 10), Spells.aim(b, c), 90.0, 8, 7)
			if Spells.every(e, "c", 1.6, dt):
				Spells.ring(b, c, 18, 48.0, randf() * TAU, 0, 5)
		# ---------------------------------------------------------------- 丰聪耳神子
		"mik1":  # 名誉「十二阶之色彩」：十二道颜色，一半顺着转，一半倒着转
			if Spells.every(e, "a", 0.17, dt):
				var k := _n(e, "k")
				for i in 12:
					var s := 1.0 if i % 2 else -1.0
					var bl = Spells.shot(b, P, s * k * 0.085 + TAU * i / 12.0, 58.0 if i % 2 else 50.0, 2 if i % 2 else 0, [4, 1, 0, 7, 6, 2][i / 2])
					if bl != null:
						bl.w = s * 0.12
			if Spells.every(e, "b", 1.8, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 74.0, 1, 7)
		"mik2":  # 仙符「日出之处的道士」：太阳升到哪里，光就从哪里射出来；光慢慢转，光与光之间铺满火星
			var k: int = e.tm.get("k", 0)
			if Spells.every(e, "_a", 2.9, dt):
				k = _n(e, "k") + 1
				var c := Vector2(W * [0.5, 0.18, 0.82][k % 3], H * [0.2, 0.26, 0.26][k % 3])
				e.tm["sun"] = c
				SpellsUnder._sun(b, c, 15.0, Vector2(0, 26.0), [7, 0], 1.3)
				for i in 9:
					b.bullets.laser(c, TAU * i / 9.0 + k * 0.3, 620.0, 7.0, 1.0, 1.1, 7, 0.16 if k % 2 else -0.16)
			if e.tm.has("sun") and Spells.every(e, "b", 0.42, dt):
				var k2 := _n(e, "k2")
				Spells.ring(b, e.tm.sun, 13, 50.0, k2 * 0.31, 2 if k2 % 2 else 0, 0 if k2 % 2 else 7)
		"mik3":  # 召唤「豪族乱舞」：左边扔盘子，右边打雷，中间撒札
			var l := Vector2(W * 0.12, H * 0.16 + sin(t * 1.3) * 8.0)
			var r := Vector2(W * 0.88, H * 0.16 - sin(t * 1.3) * 8.0)
			if Spells.every(e, "_a", 1.0, dt):
				var k := _n(e, "k")
				_plate(e, b, l, Vector2(W * [0.3, 0.6, 0.15, 0.48][k % 4], H * [0.42, 0.34, 0.5, 0.3][k % 4]), 0.9, 7, 12)
			if Spells.every(e, "_b", 1.35, dt):
				var k2 := _n(e, "k2")
				for i in 3:
					_bolt(e, b, r, PI * 0.72 + (i - 1) * 0.5 + sin(k2 * 1.1) * 0.25, 88.0, 8, 5, 1.0 if k2 % 2 else -1.0)
			if Spells.every(e, "c", 0.95, dt):
				var k3 := _n(e, "k3")
				Spells.fan(b, P, PI / 2.0 + sin(k3 * 0.9) * 0.4, 9, 2.4, 56.0, 6, [4, 3][k3 % 2])
		"mik4":  # 秘宝「斑鸠寺的天球仪」：三道圆环套在一起，各转各的，一边转一边洒星星
			var c := Vector2(W / 2.0, H * 0.27)
			for m in 3:
				var pts := []
				var tilt: float = t * [0.7, -0.55, 0.9][m] + m * 1.1
				for i in 22:
					var a := TAU * i / 22.0 + t * 0.5
					pts.append(Vector2(cos(a) * 46.0, sin(a) * 46.0 * cos(tilt)).rotated(m * PI / 3.0 + t * 0.12))
				if not SpellsTemple._carry(e, b, "o%d" % m, pts, c, 0.0, 0, [7, 5, 3][m], dt, 1.5):
					continue
				if t > 0.8 and Spells.every(e, "a%d" % m, 0.55 + m * 0.07, dt):
					var k := _n(e, "k")
					for i in 5:
						var q: Vector2 = pts[(k * 5 + i * 5) % 22]
						Spells.shot(b, c + q, q.angle(), 52.0, 4, [7, 5, 3][m])
			if t > 0.8 and Spells.every(e, "b", 0.24, dt):
				var k2 := _n(e, "k2")
				for m in 3:
					Spells.shot(b, c, k2 * 0.23 + TAU * m / 3.0, 60.0, 2, 6)
		"mik5":  # 光符「救世观音的佛光」：背后的佛光一圈一圈亮起来。光柱错开着亮，躲到刚暗下去的地方
			if Spells.every(e, "_a", 1.75, dt):
				var k := _n(e, "k")
				var base := PI / 2.0 + (0.0 if k % 2 else TAU / 28.0)
				for i in 14:
					b.bullets.laser(P, base + TAU * i / 14.0, 620.0, 11.0, 0.95, 0.5, [7, 3][k % 2])
				for m in 4:
					_later(e, 0.95 + m * 0.12, func():
						Spells.ring(b, e.pos, 28, 60.0, base + TAU / 56.0 * m, 0, [7, 6, 3, 6][m]))
			if Spells.every(e, "b", 0.33, dt):
				var k2 := _n(e, "k2")
				for m in 3:
					Spells.shot(b, P, -k2 * 0.27 + TAU * m / 3.0, 46.0, 5, 3)
		"mik6":  # 眼光「十七条的光芒」：十七道光，一道接一道地划下来；划完一轮，每道光的地方再落下一条
			if Spells.every(e, "_a", 3.1, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				for i in 17:
					_later(e, 0.01 + i * 0.09, func():
						var x := W * (0.5 + s * (i - 8) / 16.0)
						var top := Vector2(x, -6.0)
						var a := PI / 2.0 + s * 0.32 * sin(i * 0.8 + k)
						b.bullets.laser(top, a, 700.0, 5.0, 0.85, 0.22, [7, 4, 3][i % 3])
						if i % 2 == 0:
							_later(e, 0.9, func():
								for m in 4:
									Spells.shot(b, top + Vector2.from_angle(a) * (10.0 + m * 9.0), a, 72.0, 2, [7, 4, 3][i % 3])))
			if Spells.every(e, "b", 1.3, dt):
				Spells.ring(b, P, 19, 46.0, randf() * TAU, 0, 4)
			if Spells.every(e, "c", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.8, 66.0, 1, 7)
		"mik7":  # 神光「无忤为宗」：左边来的白弹和右边来的黑弹，碰到一起就不吵了，合成一朵花慢慢落下去
			if Spells.every(e, "a", 0.36, dt):
				var k := _n(e, "k")
				var y: float = H * (0.12 + 0.36 * fposmod(k * 0.382, 1.0))
				var x := W * (0.5 + 0.34 * sin(k * 1.9))
				for m in 4:
					for s in [-1.0, 1.0]:
						var from := Vector2(W / 2.0 + s * (W / 2.0 + 6.0), y)
						var bl = b.bullets.raw(from + Vector2(s * m * 7.0, 0), Vector2((x - from.x) / 1.5, 0), 2, 6 if s < 0.0 else 4)
						if bl != null:
							bl.life = 1.5
				_later(e, 1.5, func():
					var off := randf() * TAU
					for i in 10:
						var bl2 = b.bullets.add(Vector2(x, y) + Vector2.from_angle(off + TAU * i / 10.0) * 8.0, Vector2.from_angle(off + TAU * i / 10.0) * 20.0 + Vector2(0, 26.0), 5 if i % 2 else 0, [3, 6][i % 2])
						if bl2 != null:
							bl2.acc = Vector2(0, 7.0))
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 76.0, 6, 7)
		"mik8":  # 「神灵大宇宙」：神灵从中心一圈圈散开，一边走一边打转，散成银河的样子
			if Spells.every(e, "a", 0.36, dt):
				var k := _n(e, "k")
				for i in 21:
					var bl = Spells.shot(b, P, k * 0.21 + TAU * i / 21.0, 72.0, [0, 2, 5][k % 3], [5, 2, 3, 7][k % 4])
					if bl != null:
						bl.w = 0.62 if k % 2 else -0.62
						bl.drag = 0.12
			if Spells.every(e, "b", 1.9, dt):
				var off := randf() * TAU
				for i in 8:
					Spells.shot(b, P, off + TAU * i / 8.0, 40.0, 1, 6)
		"mik9":  # 「星辰降落的神灵庙」：满天的星星斜着落下来，一阵往左，一阵往右；换方向之前会停一下
			var ph := fposmod(t, 5.2)
			var s := 1.0 if int(t / 5.2) % 2 else -1.0
			if ph < 4.1 and Spells.every(e, "a", 0.085, dt):
				var k := _n(e, "k")
				var x := W * fposmod(k * 0.618, 1.0) * 1.5 - (W * 0.5 if s > 0.0 else 0.0)
				b.bullets.add(Vector2(x, -5.0), Vector2(s * 26.0, 62.0), 4, [7, 5, 6, 3][k % 4])
				if k % 3 == 0:
					b.bullets.add(Vector2(W * fposmod(k * 0.377, 1.0), -5.0), Vector2(0, 40.0), 0, 1)
			if Spells.every(e, "b", 1.25, dt):   # 屋檐一样的弧
				var k2 := _n(e, "k2")
				for i in 19:
					var bl = Spells.shot(b, P, PI / 2.0 + (i - 9) * 0.17, 44.0 + absf(i - 9) * 2.8, 6, 4 if k2 % 2 else 0)
					if bl != null and k2 % 2:
						bl.w = (i - 9) * 0.01
			if Spells.every(e, "c", 2.2, dt):
				b.bullets.laser(P, Spells.aim(b, P), 620.0, 8.0, 0.9, 0.4, 7)
		"mik10":  # 「新生的神灵」：十个愿望同时在说话。十团神灵围成一圈，轮流出声；体力越少，说得越急
			var lv := 0 if e.hp > e.max_hp * 0.66 else 1 if e.hp > e.max_hp * 0.33 else 2
			var c := Vector2(W / 2.0, H * 0.27)
			var pts := []
			for i in 10:
				var a := TAU * i / 10.0 + t * 0.35
				pts.append(Vector2(cos(a) * W * 0.4, sin(a) * H * 0.13))
			if not SpellsTemple._carry(e, b, "gods", pts, c, 0.0, 1, 5, dt, 1.2):
				return
			if t > 0.9 and Spells.every(e, "a", [0.34, 0.29, 0.25][lv], dt):
				var k := _n(e, "k")
				var i := (k * 3) % 10
				var at: Vector2 = c + pts[i]
				var col: int = [5, 2, 3, 7, 0, 4, 1, 6, 5, 3][i]
				b.fx.spark(at, b.bullets.COLORS[col])
				match k % 3:
					0:
						Spells.ring(b, at, 15, 48.0, k * 0.4, 0, col)
					1:
						Spells.fan(b, at, Spells.aim(b, at), 5, 0.7, 72.0, 2, col)
					2:
						for bl in Spells.ring(b, at, 12, 54.0, k * 0.3, 5, col):
							if bl != null:
								bl.w = 0.3 if k % 2 else -0.3
			if lv >= 1 and Spells.every(e, "b", 2.4, dt):
				var k2 := _n(e, "k2")
				for i in 7:
					b.bullets.laser(P, PI / 2.0 + (i - 3) * 0.4 + (0.2 if k2 % 2 else 0.0), 620.0, 6.0, 1.0, 0.45, 7)
			if lv >= 2 and Spells.every(e, "c", 0.2, dt):
				var k3 := _n(e, "k3")
				for m in 2:
					Spells.shot(b, P, k3 * 0.33 + PI * m, 58.0, 2, 6)
