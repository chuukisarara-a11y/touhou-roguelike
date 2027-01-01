class_name SpellsElite3
## v0.82 的两位新精英：饕餮尤魔（旧地狱）、天弓千亦（命莲寺）。符卡名出自《刚欲异闻》《兽王园》《虹龙洞》。

const IDS := ["yma0", "yma1", "yma2", "yma3", "yma4", "chm0", "chm1", "chm2", "chm3", "chm4"]
const RAINBOW := [0, 7, 2, 5, 1, 4, 3]
## 叉勺：三根齿、勺面、长柄。朝 +x 方向
const SPORK := [Vector2(22, -6), Vector2(22, 0), Vector2(22, 6), Vector2(16, -6), Vector2(16, 0), Vector2(16, 6), Vector2(10, -5), Vector2(10, 5), Vector2(6, 0), Vector2(0, 0), Vector2(-6, 0), Vector2(-12, 0), Vector2(-18, 0)]
## 饕餮面：两只角、眉、眼、鼻
const FACE := [Vector2(-34, -14), Vector2(-38, -21), Vector2(-33, -28), Vector2(-26, -29), Vector2(-27, -8), Vector2(-19, -10), Vector2(-11, -6), Vector2(-20, 0), Vector2(-13, 1), Vector2(-4, 6), Vector2(-5, 13)]
## 摊子的布棚
const AWNING := [Vector2(-16, 0), Vector2(-10, -3), Vector2(-4, -4.5), Vector2(4, -4.5), Vector2(10, -3), Vector2(16, 0), Vector2(-16, 7), Vector2(16, 7)]

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

## 只是画出来看的点：不会打到人。没人接着摆就自己消失
static func _mark(e, b, key: String, pts: Array, shape: int, cols: Array) -> void:
	var a: Array = e.tm.get(key, [])
	if a.size() != pts.size() or a.any(func(bl): return bl == null or bl.dead):
		for bl in a:
			if bl != null:
				bl.dead = true
		a = []
		for i in pts.size():
			var bl = b.bullets.add(pts[i], Vector2(0, 0.1), shape, cols[i % cols.size()])
			Spells.hold(bl, 0.3)
			a.append(bl)
		e.tm[key] = a
	for i in a.size():
		if a[i] != null:
			a[i].pos = pts[i]
			a[i].delay = a[i].age + 0.25
			a[i].life = a[i].delay

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	SpellsMid._tick_later(e, dt)
	SpellsHeian._turns(e, dt)
	match id:
		# ---------------------------------------------------------------- 饕餮尤魔
		"yma0":  # 热身：先把一圈弹吸进肚子，再打个嗝吐出来
			if Spells.every(e, "_a", 1.5, dt):
				var off := randf() * TAU
				for i in 22:
					var d := Vector2.from_angle(off + TAU * i / 22.0)
					var bl = b.bullets.add(P + d * 52.0, d.rotated(0.5) * -58.0, 2, 4)
					if bl != null:
						bl.life = 0.85
				e.tm.get_or_add("later", []).append([0.85, func():
					Spells.ring(b, e.pos, 22, 54.0, off, 1, 0)
					Spells.ring(b, e.pos, 22, 40.0, off + PI / 22.0, 0, 4)])
			if Spells.every(e, "b", 1.15, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.7, 76.0, 2, 1)
		"yma1":  # 精炼「被诅咒之血的追忆」：血从上面流下来，五条血河弯弯曲曲；河与河之间就是路
			if Spells.every(e, "a", 0.115, dt):
				var k := _n(e, "k")
				for i in 5:
					var x := W * (0.1 + 0.2 * i) + sin(t * 0.62 + i * 0.35) * 24.0
					var bl = b.bullets.add(Vector2(x + (3.0 if k % 2 else -3.0), -4.0), Vector2(0, 66.0), 1 if k % 7 == i else 2, 0 if (k + i) % 4 else 4)
					if bl != null and k % 9 == i:   # 溅出来的血滴
						bl.shape = 0
						bl.r = 2.5
						bl.vel = bl.vel.rotated(randf_range(-0.1, 0.1))
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.7, 70.0, 1, 4)
		"yma2":  # 刚欲「不应存在于此世的暴食」：四面八方的弹都被吸进嘴里；吃饱了就一口气吐出来
			var c := Vector2(W / 2.0, H * 0.24)
			if Spells.every(e, "a", 0.1, dt):
				var k := _n(e, "k")
				for s in 2:
					var at := Vector2(-6.0 if s == 0 else W + 6.0, H * (0.06 + 0.86 * fposmod(k * 0.381 + s * 0.5, 1.0)))
					var bl = b.bullets.add(at, (c - at).normalized() * 58.0, 2 if k % 3 else 0, [4, 0, 3][k % 3])
					if bl != null:
						bl.life = bl.age + maxf(0.4, ((c - at).length() - 10.0) / bl.vel.length())
			if Spells.every(e, "c", 1.2, dt):   # 舌头
				Spells.fan(b, c, Spells.aim(b, c), 7, 1.1, 74.0, 2, 3)
			if Spells.every(e, "_b", 2.6, dt):
				var off := randf() * TAU
				Au.sfx("charge", -8.0, 0.0, 0.7)
				e.tm.get_or_add("later", []).append([0.6, func():
					b.shake = maxf(b.shake, 0.15)
					for m in 3:
						Spells.ring(b, c, 26, 44.0 + m * 13.0, off + m * 0.08, [1, 0, 2][m], [0, 4, 7][m])])
		"yma3":  # 宿怨「Gorge Riser」：三把大叉勺先瞄准，再一把一把捅下来，戳到哪里，哪里就喷
			if Spells.every(e, "_a", 2.4, dt):
				var k := _n(e, "k")
				for i in 3:
					var at := Vector2(W * (0.2 + 0.3 * ((i + k) % 3)), H * 0.12)
					var ang := clampf(Spells.aim(b, at), PI / 2.0 - 0.5, PI / 2.0 + 0.5)
					var wait := 0.8 + i * 0.35
					b.bullets.laser(at, ang, 520.0, 1.0, wait, 0.02, 7)
					for bl in SpellsTemple._shape(b, at, SPORK, ang, Vector2.from_angle(ang) * 150.0, wait, 1, 6):
						if bl != null and i % 2 == 0:
							bl.col = 5
					for m in 5:   # 捅过去的路上喷出来的血泉
						var q: Vector2 = at + Vector2.from_angle(ang) * (50.0 + m * 46.0)
						e.tm.get_or_add("later", []).append([wait + 0.32 + m * 0.25, func():
							for s in [-1.0, 1.0]:
								for j in 3:
									Spells.hold(Spells.shot(b, q + Vector2.from_angle(ang + s * PI / 2.0) * (5.0 + j * 5.0), ang + s * (PI / 2.0 - 0.3 + j * 0.3), 34.0 + j * 9.0, 0, [0, 4, 0][j]), 0.45)])
			if Spells.every(e, "b", 0.62, dt):
				Spells.ring(b, P, 11, 48.0, t * 0.7, 2, 4)
		"yma4":  # 「刚欲兽神饕餮的晚餐」：张开大嘴的饕餮面。左右两排牙合过来，缺了牙的地方能钻
			var c := Vector2(W / 2.0, H * 0.2)
			var pts := []
			for q: Vector2 in FACE:
				pts.append(c + q)
				pts.append(c + Vector2(-q.x, q.y))
			_mark(e, b, "face", pts, 1, [7, 7])
			if Spells.every(e, "_a", 2.5, dt):
				var k := _n(e, "k")
				var y0: float = H * [0.72, 0.58, 0.8, 0.66, 0.5, 0.76][k % 6] + randf_range(-8.0, 8.0)
				var n := int(H / 13.0)
				for i in n:
					var y := 4.0 + i * 13.0
					if absf(y - y0) < 25.0:
						continue
					b.bullets.add(Vector2(-6.0, y), Vector2(50.0, 0.0), 3, 6)
					b.bullets.add(Vector2(W + 6.0, y + 6.5), Vector2(-50.0, 0.0), 3, 6)
			if Spells.every(e, "b", 0.5, dt):   # 口水
				var k2 := _n(e, "k2")
				for s in [-1.0, 1.0]:
					Spells.fan(b, c + Vector2(s * 16.0, 0), PI / 2.0 + s * sin(k2 * 0.7) * 0.6, 3, 1.1, 50.0, 0, [0, 4][k2 % 2])
		# ---------------------------------------------------------------- 天弓千亦
		"chm0":  # 热身：七色的卡片一把一把撒出来
			if Spells.every(e, "a", 0.62, dt):
				var k := _n(e, "k")
				for i in 7:
					var bl = Spells.shot(b, P, PI / 2.0 + (i - 3) * 0.33 + sin(k * 0.8) * 0.25, 58.0, 6, RAINBOW[i])
					if bl != null:
						bl.w = 0.12 if k % 2 else -0.12
			if Spells.every(e, "b", 1.9, dt):   # 一圈虹：七种颜色各占一段
				var o := randf() * TAU
				for i in 35:
					Spells.shot(b, P, o + TAU * i / 35.0, 44.0, 0, RAINBOW[i / 5])
		"chm1":  # 「献给无主的供物」：弹飞到半路停下来，颜色褪掉，谁的都不是；过一会儿换了颜色再出发
			if Spells.every(e, "_a", 1.05, dt):
				var k := _n(e, "k")
				var off := randf() * TAU
				for i in 24:
					var bl = Spells.shot(b, P, off + TAU * i / 24.0, [118.0, 84.0][i % 2], 6 if i % 2 else 0, RAINBOW[k % 7])
					if bl == null:
						continue
					bl.drag = 1.5
					var a := off + TAU * i / 24.0
					SpellsHeian._turn(e, bl, 1.1, func(x):
						x.col = 6)
					SpellsHeian._turn(e, bl, 1.9 + 0.02 * i, func(x):
						x.col = RAINBOW[(k + 3) % 7]
						x.drag = 0.0
						x.vel = Vector2.from_angle(lerp_angle(a, PI / 2.0, 0.45)) * 44.0 * b.bullets.speed_mult())
			if Spells.every(e, "b", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 78.0, 4, 7)
				Spells.ring(b, P, 20, 40.0, t, 5, RAINBOW[int(t) % 7])
		"chm2":  # 「Bullet Market」：四个摊子，一家卖一种弹，轮着吆喝
			var k: int = e.tm.get("k", 0)
			for i in 4:
				var at := Vector2(W * (0.14 + 0.24 * i), H * (0.17 if i % 2 else 0.11) + sin(t * 1.2 + i) * 3.0)
				if not SpellsTemple._carry(e, b, "s%d" % i, AWNING, at, 0.0, 1, RAINBOW[(i * 2) % 7], dt, 3.0):
					continue
				if t < 0.7 + i * 0.45 or not Spells.every(e, "_a%d" % i, 1.9, dt):
					continue
				k += 1
				match i:
					0:  # 卖星星的
						Spells.ring(b, at, 18, 50.0, k * 0.27, 4, 7)
					1:  # 卖刀的
						Spells.fan(b, at, Spells.aim(b, at), 5, 0.7, 84.0, 3, 6)
						Spells.fan(b, at, Spells.aim(b, at), 4, 0.52, 66.0, 3, 5)
					2:  # 卖蝴蝶的
						for bl in Spells.ring(b, at, 18, 42.0, k * 0.31, 5, 3):
							if bl != null:
								bl.w = 0.25
					3:  # 卖水果的
						for j in 6:
							b.bullets.add(at + Vector2((j - 2.5) * 7.0, 6), Vector2((j - 2.5) * 15.0, 40.0 + 9.0 * (j % 2)), 1, [0, 2, 7][j % 3])
			e.tm["k"] = k
		"chm3":  # 「虹人环」：一道一道的彩虹向外张开，每道都留一个门，门慢慢转
			if Spells.every(e, "_a", 1.55, dt):
				var k := _n(e, "k")
				var gap := PI / 2.0 + sin(k * 0.9) * 0.55
				var from := P
				for m in 7:
					e.tm.get_or_add("later", []).append([0.01 + m * 0.1, func():
						for i in 40:
							var a := gap + 0.3 + (TAU - 0.6) * i / 39.0
							Spells.shot(b, from, a, 56.0, 2 if m % 2 else 0, RAINBOW[m])])
			if Spells.every(e, "b", 0.8, dt):
				var k2 := _n(e, "k2")
				for i in 5:
					Spells.shot(b, P, k2 * 0.5 + TAU * i / 5.0, 40.0, 4, 6)
		"chm4":  # 「弹幕的庇护所」：外面乱成一团，只有一个小圈里谁也不许动手。圈会慢慢搬家
			var c := Vector2(W * (0.5 + 0.3 * sin(t * 0.42)), H * (0.66 + 0.12 * sin(t * 0.63 + 0.8)))
			var R := 29.0
			var ring := []
			for i in 24:
				ring.append(c + Vector2.from_angle(t * 0.5 + TAU * i / 24.0) * R)
			_mark(e, b, "asyl", ring, 0, RAINBOW)
			for bl: BulletLayer.Bullet in b.bullets.list:   # 走到圈边的弹，当场消失
				if bl.delay <= 0.0 and bl.pos.distance_squared_to(c) < R * R:
					bl.dead = true
					b.bullets._van(bl)
			if t > 1.2 and Spells.every(e, "a", 0.12, dt):
				var k := _n(e, "k")
				for i in 7:
					var bl = Spells.shot(b, P, k * 0.13 + TAU * i / 7.0, 62.0, 6 if k % 2 else 2, RAINBOW[i])
					if bl != null:
						bl.w = 0.1 * sin(k * 0.05)
			if t > 1.2 and Spells.every(e, "b", 1.3, dt):
				Spells.ring(b, P, 28, 46.0, randf() * TAU, 4, 6)
