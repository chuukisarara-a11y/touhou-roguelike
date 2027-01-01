class_name SpellsKikei
## 第五个 Extra 关「鬼形兽」（v0.88）：杖刀偶磨弓，埴安神袿姬。符卡名出自《鬼形兽》。
## 磨弓带着一整队埴轮兵；袿姬用方、圆、线把弹幕一样一样捏出来。

const IDS := ["mym1", "mym2", "mym3", "mym4", "hny1", "hny2", "hny3", "hny4", "hny5", "hny6", "hny7", "hny8", "hny9", "hny10"]
## 骑在马上的埴轮（朝右）：四条腿、身子、脖子、马头、尾巴，背上坐着一个人
const HORSE := [Vector2(-15, 14), Vector2(-9, 15), Vector2(8, 15), Vector2(14, 14), Vector2(-14, 7), Vector2(13, 7), Vector2(-13, 0), Vector2(-6, 1), Vector2(1, 1), Vector2(8, 0), Vector2(14, -4), Vector2(18, -10), Vector2(24, -12), Vector2(29, -9), Vector2(-19, 2), Vector2(-22, 8), Vector2(-3, -7), Vector2(-3, -14), Vector2(-3, -21), Vector2(4, -11)]
## 鬼形兽的脸：两只角、额头、脸颊、两只眼睛；下巴另外动
const FACE := [Vector2(-34, -34), Vector2(-33, -26), Vector2(-28, -18), Vector2(34, -34), Vector2(33, -26), Vector2(28, -18), Vector2(-20, -13), Vector2(-10, -16), Vector2(0, -17), Vector2(10, -16), Vector2(20, -13), Vector2(-32, -9), Vector2(32, -9), Vector2(-34, 0), Vector2(34, 0), Vector2(-31, 9), Vector2(31, 9), Vector2(-20, 8), Vector2(-10, 10), Vector2(0, 8), Vector2(10, 10), Vector2(20, 8)]
const JAW := [Vector2(-25, 0), Vector2(-18, 5), Vector2(-9, 8), Vector2(0, 9), Vector2(9, 8), Vector2(18, 5), Vector2(25, 0), Vector2(-14, -2), Vector2(14, -2)]

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

static func _later(e, sec: float, f: Callable) -> void:
	e.tm.get_or_add("later", []).append([sec, f])

## 正多边形的边上均匀取点（n 条边，每边 per 颗；n = 0 是圆，一共 per 颗），半径 1
static func _pts(n: int, per: int, rot: float) -> Array:
	var out := []
	if n < 3:
		for i in per:
			out.append(Vector2.from_angle(rot + TAU * i / per))
		return out
	for s in n:
		var p0 := Vector2.from_angle(rot + TAU * s / n)
		var p1 := Vector2.from_angle(rot + TAU * (s + 1) / n)
		for i in per:
			out.append(p0.lerp(p1, float(i) / per))
	return out

## 捏一个图形：从 c 出现，半径 r，整个往 vel 走，同时以 grow 的速度变大
static func _form(b, c: Vector2, n: int, per: int, r: float, rot: float, vel: Vector2, grow: float, shape: int, col: int, life := 0.0) -> Array:
	var out := []
	for p in _pts(n, per, rot):
		var bl = b.bullets.add(c + p * r, vel + p * grow, shape, col)
		if bl != null:
			if life > 0.0:
				bl.life = life
			out.append(bl)
	return out

## 一刀：从 a 到 z 划一条线，刀光亮过之后，线上的弹往两边散开
static func _slash(e, b, a: Vector2, z: Vector2, n: int, col: int, spd := 44.0) -> void:
	var d := z - a
	b.bullets.laser(a, d.angle(), d.length(), 5.0, 0.75, 0.16, 7)
	_later(e, 0.8, func():
		Au.sfx("eknife", -14.0)
		var side := d.normalized().orthogonal()
		for i in n:
			var p := a + d * (i + 0.5) / n
			for s in [-1.0, 1.0]:
				var bl = b.bullets.add(p, side * s * (spd * (0.55 + 0.45 * sin(PI * (i + 0.5) / n))), 3 if s > 0.0 else 2, col)
				if bl != null:
					bl.acc = Vector2(0, 9.0))

## 一支箭：四颗小刀排成一线
static func _arrow(e, b, from: Vector2, ang: float, spd: float, col: int, n := 4) -> void:
	for i in n:
		_later(e, 0.01 + i * 0.045, func(): Spells.shot(b, from, ang, spd, 3 if i == 0 else 2, 7 if i == 0 else col))

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	SpellsMid._tick_later(e, dt)
	SpellsHeian._turns(e, dt)
	match id:
		# ---------------------------------------------------------------- 杖刀偶磨弓
		"mym1":  # 埴轮「弓兵埴轮」：两排弓兵站在天上，这一排往下射，下一排瞄准你射
			for m in 2:
				var pts := []
				for i in 5:
					pts.append(Vector2((i - 2) * W * 0.2 + (W * 0.05 if m else -W * 0.05), 0))
				var c := Vector2(W / 2.0 + sin(t * 0.8 + m * PI) * 7.0, H * (0.07 + 0.075 * m))
				if not SpellsTemple._carry(e, b, "row%d" % m, pts, c, 0.0, 1, [7, 0][m], dt, 1.4):
					continue
				if t > 0.6 and Spells.every(e, "a%d" % m, 1.5 if m else 1.15, dt):
					var k := _n(e, "k%d" % m)
					for i in 5:
						var from: Vector2 = c + pts[i] + Vector2(0, 5)
						if m == 0:
							_arrow(e, b, from, PI / 2.0 + sin(k * 1.3 + i * 0.7) * 0.34, 92.0, 0, 5)
						else:
							_arrow(e, b, from, Spells.aim(b, from) + (i - 2) * 0.05, 74.0, 7, 3)
			if Spells.every(e, "c", 1.9, dt):
				Spells.ring(b, P, 22, 42.0, randf() * TAU, 0, 5)
		"mym2":  # 埴轮「剑士埴轮」：刀光先亮一条线，线上的弹再往两边散开。每次三刀，方向轮着换
			if Spells.every(e, "_a", 1.9, dt):
				var k := _n(e, "k")
				for i in 3:
					var y := H * (0.14 + 0.15 * i)
					var tilt := H * 0.11 * (1.0 if (k + i) % 2 else -1.0)
					_later(e, 0.01 + i * 0.26, func(): _slash(e, b, Vector2(0, y - tilt), Vector2(W, y + tilt), 15, [0, 7, 5][i]))
			if Spells.every(e, "b", 0.85, dt):
				var k2 := _n(e, "k2")
				Spells.fan(b, P, Spells.aim(b, P) + (0.2 if k2 % 2 else -0.2), 5, 1.0, 68.0, 3, 6)
		"mym3":  # 埴轮「骑马兵埴轮」：骑兵一列一列斜着冲过去，马蹄后面扬起沙子
			if Spells.every(e, "hani", 3.0, dt):   # 圆眼睛圆嘴的埴轮
				Spells.stamp(b, Vector2(randf_range(38.0, W - 38.0), P.y + 4.0), ["..7..", ".777.", "7.7.7", "77777", "77.77", ".777.", ".777.", "77777"], Vector2(randf_range(-9.0, 9.0), 42.0), 6.0, 0.4)
			if Spells.every(e, "_a", 1.35, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				for i in 3:
					var from := Vector2(W / 2.0 - s * (W / 2.0 + 4.0), H * (0.1 + 0.13 * i + 0.05 * (k % 3)))
					var v := Vector2(s * 88.0, 34.0)
					_later(e, 0.01 + i * 0.2, func():
						for q in [Vector2(8, 0), Vector2(0, -5), Vector2(0, 5), Vector2(-8, -8), Vector2(-8, 8), Vector2(-7, 0)]:
							b.bullets.raw(from + q.rotated(v.angle()), v, 1 if q.x > 4.0 else 0, [7, 0, 5][i])
						for m in 7:   # 沙子
							_later(e, 0.25 + m * 0.22, func():
								var at := from + v * (0.25 + m * 0.22)
								for u in 2:
									b.bullets.add(at, Vector2(-s * randf_range(4.0, 16.0), randf_range(26.0, 48.0)), 0, 7 if u else 6)))
				Au.sfx("drum", -16.0)
			if Spells.every(e, "b", 1.6, dt):
				_arrow(e, b, P, Spells.aim(b, P), 96.0, 0, 6)
		"mym4":  # 埴轮「不败的无尽兵团」：兵团一排一排往下走，每排都有一个缺口，缺口慢慢往旁边挪
			if Spells.every(e, "a", 0.8, dt):
				var k := _n(e, "k")
				var gap := 5.5 + 4.2 * sin(k * 0.52)
				for i in 13:
					if absf(i - gap) < 1.55:
						continue
					var bl = b.bullets.add(Vector2(W * (i + 0.5) / 13.0, -5.0 - (3.0 if i % 2 else 0.0)), Vector2(0, 43.0), 1 if (i + k) % 4 == 0 else 6, [7, 0, 7, 5][k % 4])
					if bl != null:
						bl.r *= 0.95
			if Spells.every(e, "_b", 1.7, dt):
				var k2 := _n(e, "k2")
				for s in [-1.0, 1.0]:
					var from := Vector2(W / 2.0 + s * W * 0.44, H * 0.16)
					for i in 3:
						_arrow(e, b, from, PI / 2.0 + s * (0.42 + (i - 1) * 0.26 + 0.1 * sin(k2 * 1.0)), 80.0, [0, 5][k2 % 2], 4)
			if Spells.every(e, "c", 2.6, dt):
				Spells.ring(b, P, 18, 46.0, randf() * TAU, 0, 6)
		# ---------------------------------------------------------------- 埴安神袿姬
		"hny1":  # 方形「方形造形术」：一边转一边变大的正方形，中间套着小的
			if Spells.every(e, "a", 0.86, dt):
				var k := _n(e, "k")
				for m in 2:
					_form(b, P, 4, 9 - m * 3, 6.0, k * 0.26 * (1.0 if m else -1.0), Vector2.ZERO, 58.0 - m * 16.0, 6 if m else 2, [1, 5, 2, 7][(k + m * 2) % 4])
			if Spells.every(e, "_b", 1.7, dt):   # 整块扔出去的方块
				var k2 := _n(e, "k2")
				for s in [-1.0, 1.0]:
					_form(b, P + Vector2(s * 34.0, 0), 4, 4, 13.0, PI / 4.0, Vector2.from_angle(PI / 2.0 - s * (0.12 + 0.3 * (k2 % 3))) * 60.0, 1.5, 0, 7)
		"hny2":  # 圆形「正圆造形术」：大圆一个叠一个落下来，圆和圆交叠的地方拼出花纹
			if Spells.every(e, "a", 0.74, dt):
				var k := _n(e, "k")
				var at := Vector2(W * [0.5, 0.2, 0.8, 0.35, 0.65][k % 5], H * [0.16, 0.1, 0.1, 0.13, 0.13][k % 5])
				b.fx.spark(at, Color(0.7, 0.9, 1.0))
				_form(b, at, 0, 26, 5.0, k * 0.17, Vector2(0, 32.0), 17.0, 0, [5, 3, 7, 2, 4][k % 5])
				_form(b, at, 0, 9, 3.0, k * 0.17, Vector2(0, 32.0), 7.0, 1, [5, 3, 7, 2, 4][k % 5])
			if Spells.every(e, "b", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 78.0, 1, 6)
		"hny3":  # 线形「线形造形术」：六条边各飞各的，边和边之间留着口子；细线先画好，再亮起来
			if Spells.every(e, "a", 1.05, dt):
				var k := _n(e, "k")
				for i in 6:
					var ang := k * 0.31 + TAU * i / 6.0
					var v := Vector2.from_angle(ang)
					for m in 9:
						b.bullets.add(P + v * 8.0 + v.orthogonal() * (m - 4) * 5.4, v * 54.0 + v.orthogonal() * (m - 4) * 3.0, 2, [2, 5, 3][k % 3])
			if Spells.every(e, "_b", 2.5, dt):
				var k2 := _n(e, "k2")
				for i in 5:
					var x := W * (0.1 + 0.2 * i + (0.1 if k2 % 2 else 0.0))
					b.bullets.laser(Vector2(x, 0), PI / 2.0 + (0.16 if (i + k2) % 2 else -0.16), 700.0, 4.0, 1.15, 0.5, [5, 6][i % 2])
			if Spells.every(e, "c", 1.3, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.7, 72.0, 0, 7)
		"hny4":  # 方形「Square Creature」：大方块走到半路，裂成四个小方块；小方块再裂一次
			if Spells.every(e, "_a", 1.15, dt):
				var k := _n(e, "k")
				var rot := k * 0.4
				var v := Vector2.from_angle(PI / 2.0 + [0.0, 0.62, -0.62, 0.3, -0.3][k % 5]) * 64.0
				_form(b, P, 4, 6, 10.0, rot, v, 9.0, 1, [4, 1, 3][k % 3], 1.0)
				_later(e, 1.0, func():
					var c := P + v
					Au.sfx("shield_break", -20.0)
					for i in 4:
						var a := rot + TAU * i / 4.0
						var v2 := Vector2.from_angle(a) * 42.0
						_form(b, c + Vector2.from_angle(a) * 14.0, 4, 4, 5.0, rot + PI / 4.0, v2, 6.0, 0, [5, 7, 2, 3][i], 1.1)
						_later(e, 1.1, func():
							var c2 := c + Vector2.from_angle(a) * 14.0 + v2 * 1.1
							for j in 4:
								var a2 := rot + PI / 4.0 + TAU * j / 4.0
								for u in 3:
									Spells.shot(b, c2, a2, 34.0 + u * 9.0, 2, [5, 7, 2, 3][i]))
				)
			if Spells.every(e, "b", 0.3, dt):
				var k2 := _n(e, "k2")
				for m in 4:
					Spells.shot(b, P, k2 * 0.17 + TAU * m / 4.0, 52.0, 6, 6)
			if Spells.every(e, "c", 1.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.8, 74.0, 2, 0)
		"hny5":  # 圆形「Circle Creature」：圆的边上再长出圆。六个圆心轮流吐圈，一圈往左拐、一圈往右拐
			if Spells.every(e, "a", 0.24, dt):
				var k := _n(e, "k")
				var at := P + Vector2.from_angle(TAU * (k % 6) / 6.0 + t * 0.22) * Vector2(46.0, 30.0)
				b.fx.spark(at, Color(0.8, 0.9, 1.0))
				for bl in Spells.ring(b, at, 12, 47.0, k * 0.21, [0, 5][k % 2], [5, 3, 7, 2, 4, 0][k % 6]):
					if bl != null:
						bl.w = 0.34 if k % 2 else -0.34
			if Spells.every(e, "b", 2.1, dt):
				for m in 2:
					_form(b, P, 0, 24, 8.0, m * 0.13, Vector2.ZERO, 66.0 - m * 9.0, 1 if m == 0 else 0, 6)
		"hny6":  # 线形「Linear Creature」：线自己往前长，长几步就拐个弯。长完以后，整条线散开落下来
			if Spells.every(e, "_a", 2.0, dt):
				var k := _n(e, "k")
				for i in 5:
					var p := Vector2(W * (0.1 + 0.2 * i), H * 0.05)
					var ang := PI / 2.0 + (0.5 if (i + k) % 2 else -0.5)
					var s := 1.0 if (i + k) % 2 else -1.0
					for m in 24:
						if m > 0 and m % [5, 4, 6][(i + k) % 3] == 0:
							ang -= s * PI / 3.0
							s = -s
						p += Vector2.from_angle(ang) * 8.2
						if p.x < 4.0 or p.x > W - 4.0:
							ang = PI - ang
							p.x = clampf(p.x, 5.0, W - 5.0)
						var at := p
						var dir := ang + PI / 2.0 * (1.0 if m % 2 else -1.0)
						_later(e, 0.01 + m * 0.035, func():
							if at.distance_to(b.player.position) < 30.0:   # 不会直接长到身上
								return
							var bl = b.bullets.add(at, Vector2.from_angle(dir) * 14.0 + Vector2(0, 30.0), 2 if m % 3 else 0, [2, 5, 1, 7, 3][i])
							if bl != null:
								Spells.hold(bl, 1.15 - m * 0.03))
			if Spells.every(e, "b", 1.25, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 70.0, 3, 6)
		"hny7":  # 埴轮「偶像人马造形术」：捏出来的骑兵从天上跑过去，一边跑一边往下射箭
			if Spells.every(e, "_a", 2.5, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var y: float = H * [0.15, 0.24, 0.19][k % 3]
				var col: int = [7, 0, 5, 3][k % 4]
				var from := Vector2(W / 2.0 - s * (W / 2.0 - 16.0), y)   # 整匹马都在屏幕里才不会缺一块
				for i in HORSE.size():
					var q: Vector2 = HORSE[i] * Vector2(s, 1.0)
					var bl = b.bullets.raw(from + q, Vector2(s * 66.0, 0), 0 if i < 16 else 1, col if i < 16 else 6)
					if bl != null:
						bl.life = 4.6
				for m in 11:
					_later(e, 0.35 + m * 0.24, func():
						var at := from + Vector2(s * 66.0 * (0.35 + m * 0.24), -10.0)
						if at.x < 2.0 or at.x > W - 2.0:
							return
						for u in 5:
							Spells.shot(b, at, PI / 2.0 + (u - 2) * 0.42 + 0.12 * sin(m * 1.7), 66.0, 3, [col, 6][u % 2]))
			if Spells.every(e, "b", 1.5, dt):
				Spells.ring(b, P, 20, 44.0, randf() * TAU, 0, 2)
		"hny8":  # 「鬼形造形术」：捏了一张鬼脸。张嘴的时候喷火，合嘴的时候角上冒星星
			var c := Vector2(W / 2.0 + sin(t * 0.6) * W * 0.16, H * 0.2 + sin(t * 1.1) * 4.0)
			var ph := fposmod(t, 3.2)
			var open := clampf((ph - 1.0) * 3.0, 0.0, 1.0) * clampf((3.0 - ph) * 4.0, 0.0, 1.0)
			var ok1: bool = SpellsTemple._carry(e, b, "face", FACE, c, 0.0, 0, 0, dt, 1.6)
			var ok2: bool = SpellsTemple._carry(e, b, "jaw", JAW, c + Vector2(0, 17.0 + open * 18.0), 0.0, 0, 7, dt, 1.6)
			for s in [-1.0, 1.0]:
				SpellsTemple._carry(e, b, "eye%d" % int(s), [Vector2.ZERO], c + Vector2(s * 15.0, -3.0), 0.0, 1, 7, dt, 1.6)
			if ok2 and open > 0.6 and Spells.every(e, "a", 0.13, dt):
				var k := _n(e, "k")
				var from := c + Vector2(0, 20.0)
				for i in 4:
					var bl = Spells.shot(b, from, PI / 2.0 + (i - 1.5) * 0.5 + sin(k * 0.55) * 0.5, 84.0 - 6.0 * (k % 3), 1 if (i + k) % 4 == 0 else 2, [0, 7][(i + k) % 2])
					if bl != null:
						bl.w = 0.25 * sin(k * 0.4)
			if ok1 and open < 0.2 and Spells.every(e, "b", 0.34, dt):
				var k2 := _n(e, "k2")
				for s in [-1.0, 1.0]:
					Spells.ring(b, c + Vector2(s * 34.0, -34.0), 9, 46.0, s * k2 * 0.3, 4, 4 if s > 0.0 else 3)
			if ok1 and Spells.every(e, "_c", 3.2, dt):
				for s in [-1.0, 1.0]:   # 眼睛里的光，往两边扫开
					b.bullets.laser(c + Vector2(s * 15.0, -3.0), PI / 2.0 - s * 0.1, 620.0, 6.0, 1.0, 1.4, 7, -s * 0.45)
		"hny9":  # 「Geometric Creature」：三角、四角、五角、六角、圆，一个套一个地往外长
			if Spells.every(e, "a", 0.46, dt):
				var k := _n(e, "k")
				var n: int = [3, 4, 5, 6, 0][k % 5]
				_form(b, P, n, [11, 8, 7, 6, 32][k % 5], 6.0, k * 0.23, Vector2.ZERO, 62.0, [2, 6, 4, 5, 0][k % 5], [0, 7, 2, 5, 4][k % 5])
			if Spells.every(e, "b", 1.35, dt):   # 小图形，瞄准你扔过来
				var k2 := _n(e, "k2")
				_form(b, P, 3 + k2 % 4, 3, 9.0, k2 * 0.5, Vector2.from_angle(Spells.aim(b, P)) * 74.0, 3.0, 0, 6)
		"hny10":  # 「Idola Diabolus」：没有名字的偶像。身边转着雕刻刀，体力越少，捏出来的东西越多
			var lv := 0 if e.hp > e.max_hp * 0.66 else 1 if e.hp > e.max_hp * 0.33 else 2
			var c := Vector2(W / 2.0, H * 0.23)
			var pts := []
			for i in 8:   # 八把雕刻刀
				pts.append(Vector2.from_angle(TAU * i / 8.0 + t * 0.7) * Vector2(W * 0.36, H * 0.12))
			var knives: bool = SpellsTemple._carry(e, b, "kn", pts, c, 0.0, 1, 7, dt, 1.3)
			if t > 0.9 and knives and Spells.every(e, "a", [0.3, 0.26, 0.23][lv], dt):
				var k := _n(e, "k")
				var i := (k * 3) % 8
				var at: Vector2 = c + pts[i]
				var col: int = [0, 7, 2, 5, 1, 4, 3, 6][i]
				b.fx.spark(at, b.bullets.COLORS[col])
				match k % 3:
					0:
						_form(b, at, 3, 4, 4.0, k * 0.4, Vector2.ZERO, 50.0, 2, col)
					1:
						_form(b, at, 4, 3, 4.0, k * 0.4, Vector2.ZERO, 46.0, 6, col)
					2:
						_form(b, at, 0, 11, 4.0, k * 0.4, Vector2.ZERO, 44.0, 0, col)
			if t > 0.9 and Spells.every(e, "b", 1.7, dt):
				var k2 := _n(e, "k2")
				_form(b, P, 5, 7, 6.0, k2 * 0.33, Vector2.ZERO, 58.0, 5, [3, 5][k2 % 2])
			if lv >= 1 and Spells.every(e, "_c", 2.7, dt):   # 一个大三角，三条边先画线再亮
				var k3 := _n(e, "k3")
				var rot := PI / 2.0 + (PI / 3.0 if k3 % 2 else 0.0)
				for i in 3:
					var p0 := Vector2(W / 2.0, H * 0.45) + Vector2.from_angle(rot + TAU * i / 3.0) * H * 0.34
					var p1 := Vector2(W / 2.0, H * 0.45) + Vector2.from_angle(rot + TAU * (i + 1) / 3.0) * H * 0.34
					b.bullets.laser(p0, (p1 - p0).angle(), p0.distance_to(p1), 6.0, 1.1, 0.45, [0, 7, 5][i])
			if lv >= 2 and Spells.every(e, "d", 0.19, dt):
				var k4 := _n(e, "k4")
				for m in 2:
					Spells.shot(b, P, -k4 * 0.31 + PI * m, 60.0, 3, 6)
