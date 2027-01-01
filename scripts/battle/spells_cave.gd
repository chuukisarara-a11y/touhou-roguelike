class_name SpellsCave
## 第二章的第三条路「虹龙洞」（v0.91）：山城高岭、驹草山如、玉造魅须丸、菅牧典、姬虫百百世、饭纲丸龙（正式的一战；乱入时的两张在 spells_mid2.gd）。
## 符卡名出自《虹龙洞》和《弹幕狂们的黑市》。

const IDS := ["tkn0", "tkn1", "tkn2", "tkn3", "sny0", "sny1", "sny2", "sny3", "msm0", "msm1", "msm2", "msm3", "tks0", "tks1", "tks2", "tks3", "mmy1", "mmy2", "mmy3", "mmy4", "mmy5", "lwmmy", "mgb1", "mgb2", "mgb3", "mgb4", "mgb5", "lwmgb"]
const RAIN := [0, 7, 2, 5, 1, 4, 3]   # 虹色的顺序

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

static func _later(e, sec: float, f: Callable) -> void:
	e.tm.get_or_add("later", []).append([sec, f])

## 一朵花：n 瓣，每瓣 per 颗，先开在那里，停 hold 秒，再慢慢张开
static func _bloom(b, c: Vector2, n: int, per: int, r: float, rot: float, vel: Vector2, grow: float, hold: float, col: int, core := 7) -> void:
	for i in n:
		for j in per:
			var f := (j + 0.5) / per
			var u := Vector2.from_angle(rot + TAU * (i + f) / n) * (0.42 + 0.58 * sin(f * PI))
			var bl = b.bullets.add(c + u * r, vel + u * grow, 2 if j % 2 else 0, col)
			if bl != null:
				Spells.hold(bl, hold)
	for i in 5:
		var bl = b.bullets.add(c + Vector2.from_angle(rot + TAU * i / 5.0) * 3.5, vel, 0, core)
		if bl != null:
			Spells.hold(bl, hold)

## 一条蜈蚣：n 节身子沿着弯弯的路爬过去，每一节两边都伸着脚；爬过的地方，脚慢慢散开
static func _crawl(e, b, from: Vector2, ang: float, n: int, bend: float, freq: float, col: int, legs: int, step := 8.0) -> void:
	var p := from
	for i in n:
		var a := ang + sin(i * freq) * bend
		p += Vector2.from_angle(a) * step
		var at := p
		_later(e, 0.01 + i * 0.05, func():
			if at.distance_to(b.player.position) < 26.0:
				return
			var hd = b.bullets.add(at, Vector2.from_angle(a) * 12.0, 1, col)
			if hd != null:
				hd.life = 0.9
			for s in [-1.0, 1.0]:
				var bl = b.bullets.add(at + Vector2.from_angle(a + PI / 2.0 * s) * 7.0, Vector2.from_angle(a + PI / 2.0 * s) * (22.0 + 7.0 * (i % 3)) + Vector2(0, 18.0), 2, legs)
				if bl != null:
					Spells.hold(bl, 0.8))

## 一匹光做的马：从一边跑到另一边，蹄印停一会儿才落下来
static func _horse(e, b, y: float, dir: float, seed_i: int) -> void:
	var W: float = G.FIELD_W
	for i in 25:
		var f := i / 24.0
		var p := Vector2(lerpf(-6.0, W + 6.0, f if dir > 0.0 else 1.0 - f), y - absf(sin(f * PI * 4.0)) * 32.0)
		_later(e, 0.01 + i * 0.06, func():
			b.fx.spark(p, Color.from_hsv(fmod(f + seed_i * 0.3, 1.0), 0.5, 1.0))
			if p.distance_to(b.player.position) < 26.0:
				return
			var bl = b.bullets.add(p, Vector2(0, 46.0 + (i % 4) * 5.0), 4 if i % 4 == 0 else 2, RAIN[(i / 5 + seed_i) % 7])
			if bl != null:
				Spells.hold(bl, 0.9))

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	SpellsMid._tick_later(e, dt)
	match id:
		# ---------------------------------------------------------------- 山城高岭
		"tkn0":
			if Spells.every(e, "a", 0.8, dt):
				var k := _n(e, "k")
				for i in 14:
					var bl = b.bullets.add(P, Vector2.from_angle(TAU * i / 14.0 + k * 0.23) * 52.0, 2, 2)
					if bl != null:
						bl.w = 0.45 if k % 2 else -0.45
			if Spells.every(e, "b", 1.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 70.0, 6, 7)
			if Spells.every(e, "lf", 2.9, dt):   # 四瓣的叶子
				Spells.flower(b, P, 4, 32, 46.0, t * 0.5, 8, 2, 0.6)
		"tkn1":  # 森符「木隐的技术」：树冠一团一团地落下来，她的牌藏在叶子后面跟着出来
			if Spells.every(e, "_a", 1.15, dt):
				var k := _n(e, "k")
				var c := Vector2(W * [0.2, 0.72, 0.45, 0.88, 0.3][k % 5], H * 0.07)
				for i in 19:
					var a := i * 2.4
					var r := 5.2 * sqrt(float(i))
					b.bullets.add(c + Vector2.from_angle(a) * r, Vector2(0, 42.0) + Vector2.from_angle(a) * r * 0.42, 2 if i % 3 else 0, [2, 2, 5][i % 3])
				_later(e, 0.95, func():
					var q := c + Vector2(0, 40.0)
					if q.distance_to(b.player.position) > 50.0:
						for i in 5:
							b.bullets.add(q, Vector2.from_angle((b.player.position - q).angle() + (i - 2) * 0.24) * 82.0, 6, 7))
			if Spells.every(e, "b", 1.9, dt):
				Spells.ring(b, P, 13, 46.0, randf() * TAU, 0, 2)
		"tkn2":  # 森符「最深的森域」：一排一排的树往前走，树和树之间的小路每一排都换地方
			if Spells.every(e, "a", 1.05, dt):
				var k := _n(e, "k")
				var gap := W * (0.5 + 0.33 * sin(k * 0.85))
				for i in 8:
					var x := W * (i + 0.5) / 8.0
					if absf(x - gap) < 30.0:
						continue
					for m in 4:   # 树干和三角的树冠
						b.bullets.add(Vector2(x, -4.0 - m * 6.0), Vector2(0, 45.0), 0, 6 if m == 0 else 2)
					for s in [-1.0, 1.0]:
						b.bullets.add(Vector2(x + s * 6.0, -10.0), Vector2(s * 1.5, 45.0), 2, 2)
			if Spells.every(e, "b", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.34, 72.0, 6, 7)
		"tkn3":  # 叶技「Green Spiral」：两股叶子朝相反的方向卷出来，卷着卷着慢慢变宽
			if Spells.every(e, "a", 0.1, dt):
				var k := _n(e, "k")
				for s in [-1.0, 1.0]:
					for m in 3:
						var bl = b.bullets.add(P, Vector2.from_angle(s * k * 0.19 + TAU * m / 3.0) * 60.0, 2, 2 if s > 0.0 else 5)
						if bl != null:
							bl.w = s * 0.55
							bl.acc = Vector2(0, 6.0)
			if Spells.every(e, "b", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 1.0, 66.0, 6, 7)
		# ---------------------------------------------------------------- 驹草山如
		"sny0":
			if Spells.every(e, "a", 0.95, dt):
				var k := _n(e, "k")
				for i in 12:
					var bl = b.bullets.add(P, Vector2.from_angle(TAU * i / 12.0 + k * 0.27) * 64.0, 1 if i % 3 == 0 else 0, 4)
					if bl != null:
						bl.drag = 0.45
						bl.acc = Vector2(0, 14.0)
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.7, 68.0, 2, 0)
		"sny1":  # 山符「惊天的云间草」：烟管一敲，烟圈往上飘，在天上开成一朵一朵的花，再落下来
			if Spells.every(e, "_a", 0.95, dt):
				var k := _n(e, "k")
				var c := Vector2(W * (0.12 + 0.76 * fposmod(k * 0.382, 1.0)), H * [0.12, 0.2, 0.08][k % 3])
				for i in 8:
					var bl = b.bullets.add(P, (c - P) / 0.55 + Vector2.from_angle(TAU * i / 8.0) * 8.0, 0, 6)
					if bl != null:
						bl.life = 0.55
				_later(e, 0.55, func(): _bloom(b, c, 5, 4, 15.0, randf() * TAU, Vector2(0, 40.0), 16.0, 0.25, [4, 3, 5][k % 3]))
			if Spells.every(e, "b", 1.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.6, 72.0, 1, 4)
		"sny2":  # 山符「妖光闪闪的薄雪草」：雪白的小花先开满天，一闪一闪，然后一起往下飘
			if Spells.every(e, "_a", 3.0, dt):
				var k := _n(e, "k")
				for i in 6:
					var c := Vector2(W * (0.1 + 0.16 * i), H * (0.1 + 0.22 * fposmod(i * 0.618 + k * 0.29, 1.0)))
					_later(e, i * 0.1, func(): _bloom(b, c, 5, 2, 11.0, randf(), Vector2(randf_range(-7.0, 7.0), 46.0), 9.0, 1.0 - i * 0.1, 6, 7))
			if Spells.every(e, "b", 0.34, dt):
				var k2 := _n(e, "k2")
				for m in 2:
					Spells.shot(b, P, k2 * 0.29 + PI * m, 50.0, 4, [5, 3][k2 % 2])
		"sny3":  # 山花「杀戮的驹草」：低着头的粉花，花瓣合着的时候一动不动，忽然朝你弹开
			if Spells.every(e, "_a", 1.5, dt):
				var k := _n(e, "k")
				for s in [-1.0, 1.0]:
					var c := Vector2(W * (0.5 + s * [0.34, 0.2, 0.42][k % 3]), H * [0.16, 0.28, 0.34][k % 3])
					if c.distance_to(pp) < 60.0:
						continue
					for i in 15:   # 合着的花苞
						var a := TAU * i / 15.0
						var bl = b.bullets.add(c + Vector2(cos(a) * 9.0, sin(a) * 13.0), Vector2.ZERO, 0, 3)
						if bl != null:
							bl.life = 0.95
					_later(e, 0.95, func():
						var ta: float = (b.player.position - c).angle()
						for i in 4:
							for m in 5:
								b.bullets.add(c, Vector2.from_angle(ta + (i - 1.5) * 0.42) * (52.0 + m * 9.0), 2, 3 if m % 2 else 0)
						for i in 10:
							b.bullets.add(c, Vector2.from_angle(ta + TAU * i / 10.0) * 38.0, 0, 6))
			if Spells.every(e, "b", 1.1, dt):
				Spells.ring(b, P, 14, 46.0, _n(e, "k3") * 0.31, 0, 4)
		# ---------------------------------------------------------------- 玉造魅须丸
		"msm0":
			if Spells.every(e, "a", 0.9, dt):
				var k := _n(e, "k")
				for i in 14:
					b.bullets.add(P, Vector2.from_angle(TAU * i / 14.0 + k * 0.2) * 52.0, 0, RAIN[i % 7])
					b.bullets.add(P, Vector2.from_angle(TAU * (i + 0.5) / 14.0 + k * 0.2) * 42.0, 2, RAIN[i % 7])
			if Spells.every(e, "b", 1.4, dt):
				for s in [-1.0, 1.0]:
					var bl = b.bullets.add(P, Vector2.from_angle(Spells.aim(b, P) + s * 0.5) * 66.0, 1, 0 if s > 0.0 else 6)
					if bl != null:
						bl.w = -s * 0.4
		"msm1":  # 玉符「虹龙阴阳玉」：七颗玉排成一串甩出去，碰到两边的墙弹回来，一路撒下虹色的碎玉
			if Spells.every(e, "_a", 1.6, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				for i in 7:
					_later(e, i * 0.09, func():
						var a := PI / 2.0 + s * (1.05 - i * 0.03)
						var bl = b.bullets.add(P, Vector2.from_angle(a) * 92.0, 1, RAIN[i])
						if bl != null:
							bl.bounce = 2
							bl.acc = Vector2(0, 8.0))
			if Spells.every(e, "b", 0.8, dt):
				var k2 := _n(e, "k2")
				for i in 21:
					b.bullets.add(P, Vector2.from_angle(TAU * i / 21.0 + k2 * 0.16) * (44.0 + 6.0 * (i % 3)), 2, RAIN[(i / 3 + k2) % 7])
			if Spells.every(e, "c", 0.24, dt):   # 虹色的珠串，绕着她慢慢放开
				var k3 := _n(e, "k3")
				for i in 2:
					Spells.shot(b, P, k3 * 0.21 + PI * i, 40.0, 0, RAIN[k3 % 7])
		"msm2":  # 玉将「Queen of Yin Yang Sphere」：一红一白两颗大玉绕着她转，玉的背后各开一把扇子
			if Spells.every(e, "a", 0.13, dt):
				var k := _n(e, "k")
				for s in [-1.0, 1.0]:
					var o := P + Vector2.from_angle(t * 1.5 + (0.0 if s > 0.0 else PI)) * Vector2(44.0, 24.0)
					b.fx.spark(o, Color(1, 0.4, 0.4) if s > 0.0 else Color(1, 1, 1))
					if o.distance_to(pp) < 34.0:
						continue
					b.bullets.add(o, Vector2.from_angle(k * 0.26 * s) * 56.0, 0, 0 if s > 0.0 else 6)
					if k % 3 == 0:
						b.bullets.add(o, Vector2.from_angle(PI / 2.0 + sin(k * 0.21) * 0.9 * s) * 74.0, 1, 0 if s > 0.0 else 6)
			if Spells.every(e, "_b", 2.6, dt):
				SpellsKikei._form(b, P, 9, 3, 10.0, t, Vector2.ZERO, 56.0, 2, 7)
			if Spells.every(e, "z1", 1.3, dt):   # 勾玉的碎光
				Spells.ring(b, P, 20, 42.0, t * 0.6, 10, 5 if fmod(t, 2.6) < 1.3 else 3)
		"msm3":  # 「阴阳窒息」：黑白两圈从外面往里收，圈上的缺口一边一个，收到半路又松开
			if Spells.every(e, "_a", 1.7, dt):
				var k := _n(e, "k")
				var c := Vector2(clampf(pp.x, W * 0.25, W * 0.75), clampf(pp.y, H * 0.45, H * 0.85))
				var off := randf() * TAU
				for i in 34:
					if i % 17 < 4:   # 两个对着的缺口
						continue
					var a := off + TAU * i / 34.0
					var at := c + Vector2.from_angle(a) * 104.0
					if at.x < -9.0 or at.x > W + 9.0 or at.y > H + 9.0 or at.y < 0.0:
						continue
					var bl = b.bullets.add(at, Vector2.from_angle(a + PI + (0.35 if k % 2 else -0.35)) * 50.0, 1 if i % 4 == 0 else 0, 6 if i < 17 else 4)
					if bl != null:
						bl.life = 3.4
			if Spells.every(e, "b", 0.9, dt):
				Spells.ring(b, P, 22, 47.0, _n(e, "k2") * 0.2, 2, RAIN[_n(e, "k3") % 7])
		# ---------------------------------------------------------------- 菅牧典
		"tks0":
			if Spells.every(e, "a", 0.22, dt):
				var k := _n(e, "k")
				for s in [-1.0, 1.0]:
					Spells.shot(b, P, PI / 2.0 + s * (0.25 + 0.55 * absf(sin(k * 0.16))), 66.0, 2, 7 if s > 0.0 else 6)
			if Spells.every(e, "b", 1.5, dt):
				Spells.ring(b, P, 15, 46.0, randf() * TAU, 0, 2)
		"tks1":  # 狐符「Fox Winder」：两串弹拧成一股绳朝你缠过来，绳子中间有空
			if Spells.every(e, "a", 0.075, dt):
				var k := _n(e, "k")
				if k % 34 < 26:
					if k % 34 == 0:
						e.tm["aim"] = Spells.aim(b, P)
					var a: float = e.tm.get("aim", PI / 2.0)
					for s in [-1.0, 1.0]:
						var u := Vector2.from_angle(a)
						b.bullets.add(P + u.orthogonal() * sin(k * 0.42) * 26.0 * s, u * 84.0, 0 if k % 5 else 1, 7 if s > 0.0 else 6)
			if Spells.every(e, "b", 1.0, dt):
				var k2 := _n(e, "k2")
				for i in 18:
					var bl = b.bullets.add(P, Vector2.from_angle(TAU * i / 18.0 + k2 * 0.2) * (48.0 if i % 2 else 40.0), 2 if i % 2 else 12, 2 if i % 2 else 7)
					if bl != null:
						bl.w = 0.3 if k2 % 2 else -0.3
		"tks2":  # 管狐「Cylinder Fox」：两道墙围成一根管子，管子慢慢地晃；狐狸从管子里一只一只钻出来
			var cx := W * 0.5 + sin(t * 0.7) * W * 0.24
			if Spells.every(e, "a", 0.12, dt):
				for s in [-1.0, 1.0]:
					b.bullets.add(Vector2(cx + s * 34.0, -4.0), Vector2(0, 70.0), 0, 2)
				var k := _n(e, "k")
				if k % 2 == 0:   # 管子外面也不清静
					for s in [-1.0, 1.0]:
						var x: float = cx + s * (50.0 + 26.0 * fposmod(k * 0.21, 3.0))
						if x > 2.0 and x < W - 2.0:
							b.bullets.add(Vector2(x, -4.0), Vector2(0, 58.0), 2, 7)
			if Spells.every(e, "_b", 1.25, dt):
				var k2 := _n(e, "k2")
				var x := cx + (14.0 if k2 % 2 else -14.0)
				for m in 6:
					var bl = b.bullets.add(Vector2(x, -4.0 - m * 6.0), Vector2(0, 92.0), 1 if m == 0 else 0, 7 if m < 4 else 6)
					if bl != null:
						bl.w = 0.12 if k2 % 2 else -0.12
		"tks3":  # 星狐「天狐龙星之舞」：九条尾巴一样的弧线扫过来，尾巴尖上落下星星
			if Spells.every(e, "_a", 1.5, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				for i in 9:
					for m in 5:
						var bl = b.bullets.add(P, Vector2.from_angle(PI / 2.0 + (i - 4) * 0.3) * (48.0 + m * 8.0), 4 if m == 4 else 2, 7 if m < 4 else 6)
						if bl != null:
							bl.w = s * (0.5 - m * 0.06)
			if Spells.every(e, "b", 0.42, dt):
				b.bullets.add(Vector2(W * fposmod(_n(e, "k2") * 0.618, 1.0), -4.0), Vector2(randf_range(-6.0, 6.0), 72.0), 4, [6, 7, 5][randi() % 3])
			if Spells.every(e, "c", 1.5, dt):
				Spells.ring(b, P, 18, 38.0, t * 0.8, 4, 5)
		# ---------------------------------------------------------------- 姬虫百百世
		"mmy1":  # 蛊毒「Cannibalistic Insect」：小虫子排着队爬出来，大虫子在后面追；大的走到哪里，就裂成一窝新的
			if Spells.every(e, "a", 0.5, dt):
				var k := _n(e, "k")
				for i in 13:
					var bl = b.bullets.add(P, Vector2.from_angle(TAU * i / 13.0 + k * 0.29) * 50.0, 0, [4, 1][k % 2])
					if bl != null:
						bl.w = 0.4 * (1.0 if k % 2 else -1.0)
			if Spells.every(e, "_b", 1.5, dt):
				for i in 3:
					var bl = b.bullets.add(P, Vector2.from_angle(Spells.aim(b, P) + (i - 1) * 0.75) * 62.0, 1, 7)
					if bl != null:
						bl.split = 1.25
						bl.split_n = 10
						bl.split_spread = TAU * 9.0 / 10.0
		"mmy2":  # 采掘「Mine Blast」：炸药先插在地上，引线烧完，炸成十字，碎石往下掉
			if Spells.every(e, "_a", 1.35, dt):
				var k := _n(e, "k")
				for i in 4:
					var c := Vector2(W * (0.14 + 0.24 * i) + randf_range(-9.0, 9.0), H * (0.18 + 0.42 * fposmod(i * 0.62 + k * 0.37, 1.0)))
					if c.distance_to(pp) < 54.0:
						c.y = maxf(20.0, pp.y - 80.0)
					for m in 3:
						var fu = b.bullets.add(c + Vector2(0, -m * 5.0), Vector2.ZERO, 0 if m else 1, 0)
						if fu != null:
							fu.life = 0.95 + i * 0.1
					_later(e, 0.95 + i * 0.1, func():
						b.fx.burst(c, Color(1.0, 0.7, 0.3), 14, 34.0)
						for q in 4:
							for m in 4:
								b.bullets.add(c, Vector2.from_angle(TAU * q / 4.0 + k * 0.4) * (34.0 + m * 12.0), 2, 7 if m % 2 else 0)
						for m in 5:
							var ro = b.bullets.add(c, Vector2((m - 2) * 17.0, -30.0), 0, 6)
							if ro != null:
								ro.acc = Vector2(0, 58.0)
								ro.maxs = 84.0)
			if Spells.every(e, "b", 1.1, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.8, 66.0, 2, 4)
		"mmy3":  # 大蜈蚣「Dragon Eater」：两条大蜈蚣从上面爬到下面，一节一节都是脚
			if Spells.every(e, "_a", 2.2, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				_crawl(e, b, Vector2(W * (0.5 - s * 0.36), H * 0.04), PI / 2.0 - s * 0.32, 40, 0.8, 0.3, 4, 7)
				_crawl(e, b, Vector2(W * (0.5 + s * 0.3), H * 0.1), PI / 2.0 + s * 0.1, 34, 0.9, 0.36, 1, 0)
			if Spells.every(e, "b", 1.2, dt):
				Spells.ring(b, P, 16, 46.0, randf() * TAU, 0, 5)
		"mmy4":  # 蛊毒「Sky Pendra」：飞起来的蜈蚣，从两边横着穿过天空，脚像雨一样落下来
			if Spells.every(e, "_a", 1.55, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				_crawl(e, b, Vector2(W * (0.5 - s * 0.54), H * [0.12, 0.26, 0.19][k % 3]), 0.0 if s > 0.0 else PI, 28, 0.55, 0.45, 7, [4, 5, 0][k % 3])
			if Spells.every(e, "b", 0.95, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 74.0, 5, 4)
		"mmy5":  # 采掘「不断累积的矿山废石」：废石一车一车倒下来，在半空堆成一层，堆满了就整层塌掉
			if Spells.every(e, "_a", 2.7, dt):
				var k := _n(e, "k")
				var y0 := H * 0.42
				var gap := randi() % 8
				for i in 27:
					var col_i := i % 9
					var bl_x := W * (col_i + 0.5) / 9.0
					var row := i / 9
					var hole := col_i == gap or col_i == gap + 1
					_later(e, i * 0.035, func():
						var tar := Vector2(bl_x + randf_range(-3.0, 3.0), y0 - row * 9.0)
						var fl = b.bullets.add(Vector2(bl_x, -4.0), Vector2(0, (tar.y + 4.0) / 0.6), 1 if row == 0 else 0, [6, 7, 4][row])
						if fl != null:
							fl.life = 0.6
						_later(e, 0.6, func():
							var st = b.bullets.add(tar, Vector2(randf_range(-12.0, 12.0), 58.0 + row * 9.0) if not hole else Vector2(randf_range(-30.0, 30.0), 34.0), 1 if row == 0 else 0, [6, 7, 4][row])
							if st != null:
								Spells.hold(st, 0.5 + (26 - i) * 0.035)))
			if Spells.every(e, "b", 0.8, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 78.0, 2, 0)
				Spells.ring(b, P, 16, 42.0, t * 0.6, 12, 4 if _n(e, "kd") % 2 else 6)
			if Spells.every(e, "c", 0.16, dt):   # 镐头溅起的火星：贴着两边洒下来，中间留给人躲废石
				var s := 1.0 if _n(e, "kc") % 2 else -1.0
				var sp = b.bullets.add(P + Vector2(s * 10.0, 0), Vector2(s * randf_range(34.0, 62.0), randf_range(-30.0, 6.0)), 0, 7)
				if sp != null:
					sp.acc = Vector2(0, 44.0)
					sp.maxs = 66.0
		"lwmmy":  # 「虫姬殿下的闪耀忙乱的日常」：粉紫色的虫群一层压一层，密得发亮，可是全都走得很慢，缝一直都在
			var lv := 0 if e.hp > e.max_hp * 0.5 else 1
			if Spells.every(e, "a", 0.34, dt):
				var k := _n(e, "k")
				var n := 20 + lv * 3
				for i in n:
					var bl = b.bullets.add(P, Vector2.from_angle(TAU * i / n + k * 0.105) * 44.0, 0, [4, 3][k % 2])
					if bl != null:
						bl.w = 0.12 if k % 2 else -0.12
			if Spells.every(e, "b", 1.5 - lv * 0.25, dt):
				var a := Spells.aim(b, P)
				for i in 5:
					for m in 3:
						b.bullets.add(P, Vector2.from_angle(a + (i - 2) * 0.36) * (70.0 + m * 9.0), 1 if m == 1 else 2, 5)
			if Spells.every(e, "_c", 4.2, dt):
				_crawl(e, b, Vector2(-6.0 if _n(e, "k4") % 2 else W + 6.0, H * 0.2), 0.12 if _n(e, "k5") % 2 else PI - 0.12, 28, 0.5, 0.4, 1, 7)
		# ---------------------------------------------------------------- 饭纲丸龙
		"mgb1":  # 星风「虹彩陆离之舞」：七色的风一股一股吹出来，拐着弯，颜色和颜色之间有空
			if Spells.every(e, "a", 0.115, dt):
				var k := _n(e, "k")
				for i in 7:
					if (k / 7 + i) % 4 == 0:
						continue
					var bl = b.bullets.add(P, Vector2.from_angle(TAU * i / 7.0 + sin(k * 0.07) * 1.6) * 62.0, 2, RAIN[i])
					if bl != null:
						bl.w = 0.5 * (1.0 if (k / 14) % 2 else -1.0)
			if Spells.every(e, "b", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 72.0, 4, 6)
		"mgb2":  # 祸星「星火燎原乱舞」：火星一落地就烧成一圈，圈上的火再点着旁边的草
			if Spells.every(e, "_a", 0.8, dt):
				var k := _n(e, "k")
				var c := Vector2(W * [0.22, 0.78, 0.5, 0.1, 0.9, 0.36, 0.64][k % 7] + randf_range(-8.0, 8.0), H * [0.16, 0.26, 0.38, 0.32, 0.12, 0.44, 0.2][k % 7])
				if c.distance_to(pp) < 64.0:
					c.y = maxf(20.0, pp.y - 92.0)
				var star = b.bullets.add(P, (c - P) / 0.45, 4, 7)
				if star != null:
					star.life = 0.45
				_later(e, 0.45, func():
					b.fx.burst(c, Color(1.0, 0.55, 0.3), 12, 30.0)
					var a := randf() * TAU
					for i in 12:
						b.bullets.add(c, Vector2.from_angle(a + TAU * i / 12.0) * 52.0, 2, 0)
					for g in 2:
						_later(e, 0.5 + g * 0.45, func():
							for i in 5:
								var q := c + Vector2.from_angle(a + TAU * (i + g * 0.5) / 5.0) * (26.0 + g * 20.0)
								if q.distance_to(b.player.position) < 32.0:
									continue
								for j in 5:
									b.bullets.add(q, Vector2.from_angle(a + TAU * (i + j) / 5.0) * 36.0, 0, 7 if g == 0 else 6)))
		"mgb3":  # 光马「天马行空乱舞」：两匹光马对着跑，蹄印交叉着落下来
			if Spells.every(e, "_a", 2.3, dt):
				var k := _n(e, "k")
				_horse(e, b, H * [0.3, 0.2, 0.38][k % 3], 1.0, k)
				_horse(e, b, H * [0.16, 0.34, 0.24][k % 3], -1.0, k + 3)
			if Spells.every(e, "b", 1.0, dt):
				Spells.ring(b, P, 11, 48.0, t * 0.7, 4, 1)
		"mgb4":  # 星符「天真烂漫之星」：小星星到处乱蹦，碰到墙还会弹回来
			if Spells.every(e, "a", 0.3, dt):
				var k := _n(e, "k")
				for i in 3:
					var bl = b.bullets.add(P, Vector2.from_angle(PI / 2.0 + randf_range(-1.35, 1.35)) * randf_range(48.0, 76.0), 4, RAIN[(k + i * 2) % 7])
					if bl != null:
						bl.bounce = 1
			if Spells.every(e, "b", 1.3, dt):
				SpellsKikei._form(b, P, 5, 4, 7.0, randf() * TAU, Vector2.from_angle(Spells.aim(b, P)) * 58.0, 15.0, 0, 7)
			if Spells.every(e, "c", 0.95, dt):
				Spells.ring(b, P, 20, 44.0, t * 0.5, 4, RAIN[_n(e, "k2") % 7])
		"mgb5":  # 风符「空空寂寂之风」：静一会儿，忽然刮过一阵大风；风来之前，天上会先亮线
			if Spells.every(e, "_a", 2.1, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var a := PI / 2.0 + s * 0.42
				var gap := randi() % 7
				for i in 9:
					if i == gap or i == gap + 1:
						continue
					var from := Vector2(W * (0.5 + (i - 4) * 0.155) - s * -W * 0.32, -4.0)
					b.bullets.laser(from, a, 620.0, 1.6, 0.85, 0.02, 5)
					_later(e, 0.9, func():
						for m in 7:
							b.bullets.raw(from + Vector2.from_angle(a) * (2.0 - m * 1.0), Vector2.from_angle(a) * (150.0 - m * 11.0), 2, [6, 5][m % 2]))
				_later(e, 0.9, func(): Au.sfx("eknife", -10.0))
			if Spells.every(e, "b", 0.7, dt):
				Spells.ring(b, P, 13, 40.0, _n(e, "k2") * 0.24, 0, 6)
		"lwmgb":  # 虹光「光风霁月」：雨停了，月亮在正中间，一道一道的虹从她身后升起来，往两边倒下去
			var hv := 0 if e.hp > e.max_hp * 0.5 else 1
			if Spells.every(e, "_a", 1.9 - hv * 0.25, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				for i in 7:
					for m in 26:
						var a := PI * (m + 0.5) / 26.0
						if (m + k * 6) % 13 < 4:   # 虹的缺口
							continue
						var bl = b.bullets.add(P + Vector2(cos(a), sin(a)) * (16.0 + i * 4.6), Vector2(cos(a), sin(a)) * (46.0 + i * 1.6), 0, RAIN[i])
						if bl != null:
							bl.w = s * 0.13
			if Spells.every(e, "b", 0.6, dt):
				b.bullets.add(Vector2(W * fposmod(_n(e, "k2") * 0.618, 1.0), -4.0), Vector2(0, 66.0), 4, 6)
			if Spells.every(e, "c", 2.3, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.42, 82.0, 1, 7)
