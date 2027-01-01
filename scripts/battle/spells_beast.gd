class_name SpellsBeast
## 第三章的第三条路「畜生界」（v0.90）：戎璎花、牛崎润美、三头慧之子、杖刀偶磨弓（借用 spells_kikei 的 mym1～3）、吉吊八千慧、骊驹早鬼。
## 符卡名出自《鬼形兽》和《兽王园》。

const IDS := ["eka0", "eka1", "eka2", "eka3", "uru0", "uru1", "uru2", "uru3", "eno0", "eno1", "mym0", "yac1", "yac2", "yac3", "yac4", "lwyac", "skb1", "skb2", "skb3", "skb4", "skb5", "lwskb"]

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

static func _later(e, sec: float, f: Callable) -> void:
	e.tm.get_or_add("later", []).append([sec, f])

## 一堆石头：下面大、上面小，立在 at。立够 stand 秒以后倒下来，往 dir 那边散开
static func _pile(e, b, at: Vector2, n: int, stand: float, dir: float, col: int) -> void:
	for i in n:
		var p := at + Vector2(0, -i * 7.0)
		_later(e, 0.01 + i * 0.05, func():
			var bl = b.bullets.add(p, Vector2(dir * (10.0 + i * 9.0), 34.0 + 4.0 * i), 1 if i < 2 else 0, 6 if i < 2 else col)
			if bl != null:
				Spells.hold(bl, stand - i * 0.05)
				bl.acc = Vector2(0, 10.0))

## 龟甲的一格：六条边里空着第 gap 条和对面那条，能从那里钻过去
static func _cell(b, c: Vector2, r: float, vel: Vector2, gap: int, col: int) -> void:
	for s in 6:
		if s == gap or s == (gap + 3) % 6:
			continue
		var p0 := Vector2.from_angle(TAU * s / 6.0) * r
		var p1 := Vector2.from_angle(TAU * (s + 1) / 6.0) * r
		for i in 4:
			b.bullets.add(c + p0.lerp(p1, i / 4.0), vel, 1 if i == 0 else 0, 7 if i == 0 else col)
	for i in 12:   # 里面一层小龟甲
		var q0 := Vector2.from_angle(TAU * int(i / 2) / 6.0)
		var q1 := Vector2.from_angle(TAU * (int(i / 2) + 1) / 6.0)
		b.bullets.add(c + q0.lerp(q1, (i % 2) * 0.5) * r * 0.36, vel, 0, 7 if i % 2 else 2)

## 一条龙：头一路扭着往前游，身后留下鳞片；鳞片停一下，再往两边散
static func _dragon(e, b, from: Vector2, ang: float, n: int, bend: float, col: int) -> void:
	var p := from
	for i in n:
		var a := ang + sin(i * 0.36) * bend
		p += Vector2.from_angle(a) * 8.6
		var at := p
		_later(e, 0.01 + i * 0.045, func():
			if at.distance_to(b.player.position) < 28.0:
				return
			for s in [-1.0, 1.0]:
				var bl = b.bullets.add(at + Vector2.from_angle(a + PI / 2.0 * s) * 3.0, Vector2.from_angle(a + PI / 2.0 * s) * (24.0 + 8.0 * (i % 3)) + Vector2(0, 16.0), 2 if i % 2 else 5, col if s > 0.0 else 7)
				if bl != null:
					Spells.hold(bl, 0.95))

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	SpellsMid._tick_later(e, dt)
	SpellsSenkai._zigs(e)
	match id:
		# ---------------------------------------------------------------- 戎璎花
		"eka0":
			if Spells.every(e, "flw", 2.6, dt):   # 小石子围成的花，里外两层
				var fo := randf() * TAU
				Spells.flower(b, P, 5, 35, 48.0, fo, 0, 6)
				Spells.flower(b, P, 5, 17, 33.0, fo + PI / 5.0, 0, 3)
			if Spells.every(e, "a", 0.9, dt):
				Spells.ring(b, P, 16, 50.0, _n(e, "k") * 0.2, 0, 3)
			if Spells.every(e, "b", 1.5, dt):
				_pile(e, b, Vector2(clampf(pp.x + randf_range(-40.0, 40.0), 14.0, W - 14.0), H * 0.3), 4, 0.8, randf_range(-0.6, 0.6), 3)
		"eka1":  # 石符「Stone Woods」：石头堆成一片树林，一棵接一棵地往旁边倒
			if Spells.every(e, "_a", 1.7, dt):
				var k := _n(e, "k")
				for i in 5:
					var x := W * (0.1 + 0.2 * i) + (W * 0.1 if k % 2 else 0.0)
					if x < W - 6.0:
						_pile(e, b, Vector2(x, H * (0.34 + 0.05 * ((i + k) % 3))), 7, 0.9 + i * 0.12, 1.0 if (i + k) % 2 else -1.0, [3, 5, 2][(i + k) % 3])
			if Spells.every(e, "b", 1.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 66.0, 0, 6)
			if Spells.every(e, "z4", 0.9, dt):   # 滚下来的小石子
				Spells.ring(b, P, 18, 44.0, t * 0.6, 0, 3 if fmod(t, 1.8) < 0.9 else 5)
		"eka2":  # 石符「Stone Conifer」：三层三角形叠成一棵针叶树，整棵落下来，一层一层地散开
			if Spells.every(e, "_a", 1.25, dt):
				var k := _n(e, "k")
				var c := Vector2(W * [0.25, 0.75, 0.5, 0.15, 0.85][k % 5], H * 0.09)
				for m in 3:
					SpellsKikei._form(b, c + Vector2(0, m * 11.0), 3, 5, 9.0 + m * 5.0, -PI / 2.0, Vector2(0, 50.0 - m * 3.0), 3.0 + m * 5.0, 2 if m < 2 else 0, [2, 5, 6][m])
			if Spells.every(e, "b", 1.6, dt):
				Spells.ring(b, P, 20, 46.0, randf() * TAU, 0, 3)
		"eka3":  # 石符「Children's Limbo」：刚堆好，鬼就来推倒。一道光扫过去，石头跟着哗啦啦地塌
			if Spells.every(e, "_a", 2.6, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				b.bullets.laser(Vector2(W / 2.0 - s * (W / 2.0 + 2.0), H * 0.33), 0.0 if s > 0.0 else PI, W + 10.0, 7.0, 1.3, 0.3, 0)
				for i in 8:
					var x := W * (0.06 + 0.126 * i)
					_pile(e, b, Vector2(x, H * 0.33), 5, 1.35 + (i if s > 0.0 else 7 - i) * 0.05, s, [3, 7, 5, 2][i % 4])
			if Spells.every(e, "b", 0.24, dt):
				var k2 := _n(e, "k2")
				for m in 3:
					Spells.shot(b, P, k2 * 0.23 + TAU * m / 3.0, 50.0, 0, 3)
		# ---------------------------------------------------------------- 牛崎润美
		"uru0":
			if Spells.every(e, "flw", 2.6, dt):   # 四瓣的彼岸花，里外两层
				var fo := randf() * TAU
				Spells.flower(b, P, 4, 32, 52.0, fo, 2, 6)
				Spells.flower(b, P, 4, 16, 35.0, fo + PI / 4.0, 0, 0)
			if Spells.every(e, "a", 1.0, dt):
				var k := _n(e, "k")
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.7, 60.0, 1, 0)
				Spells.ring(b, P, 14, 46.0, k * 0.23, 2, 1)
		"uru1":  # 石符「Heavy Stone Baby」：石头先轻轻飘上去，忽然变重，直直砸下来，落到底再溅开
			if Spells.every(e, "_a", 1.25, dt):
				var k := _n(e, "k")
				for i in 5:
					var bl = b.bullets.add(P, Vector2((i - 2) * 24.0 + (12.0 if k % 2 else -12.0), -20.0 - 6.0 * (i % 2)), 1, [6, 0][i % 2])
					if bl != null:
						bl.life = 1.05
					var at := P + Vector2((i - 2) * 24.0 + (12.0 if k % 2 else -12.0), -20.0 - 6.0 * (i % 2)) * 1.05
					_later(e, 1.05, func():
						at.x = clampf(at.x, 6.0, W - 6.0)
						for m in 3:   # 变重：三颗连在一起往下砸
							var hv = b.bullets.add(at + Vector2(0, -m * 5.0), Vector2(0, 30.0), 1, [6, 0][i % 2])
							if hv != null:
								hv.acc = Vector2(0, 90.0)
								hv.maxs = 118.0)
			if Spells.every(e, "b", 0.95, dt):
				var k2 := _n(e, "k2")
				Spells.ring(b, P, 18, 44.0, k2 * 0.17, 0, 1)
		"uru2":  # 溺符「三途的沦溺」：河水一层一层漫下来，一层往左流，一层往右流，水面上的缺口跟着流走
			if Spells.every(e, "a", 0.95, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var gap := W * (0.5 + 0.36 * sin(k * 1.3))
				for i in 26:
					var x := -W * 0.25 + W * 1.5 * i / 25.0
					if absf(x - gap) < 17.0:
						continue
					var bl = b.bullets.raw(Vector2(clampf(x, -11.0, W + 11.0), -4.0 + 4.0 * sin(i * 0.8)), Vector2(s * 9.0, 36.0), 2, [1, 5][k % 2])
					if bl != null:
						bl.face = 0.0
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.6, 72.0, 1, 6)
		"uru3":  # 鬼符「Demon Siege」：一圈鬼火把你围住，慢慢收紧；总留着一个口子
			if Spells.every(e, "cow", 3.6, dt):   # 长着弯角的牛脸
				Spells.stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), ["7.....7", "7.666.7", ".66666.", ".60606.", ".66666.", "..333..", "..333.."], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.5, 0.5)) * 44.0, 6.0, 0.4)
			if Spells.every(e, "_a", 2.3, dt):
				var k := _n(e, "k")
				var c := pp
				var off := randf() * TAU
				for i in 26:
					if i < 5:   # 口子
						continue
					var a := off + TAU * i / 26.0
					var at := c + Vector2.from_angle(a) * 86.0
					if at.x < -8.0 or at.x > W + 8.0 or at.y > H + 8.0 or at.y < 0.0:
						continue
					var bl = b.bullets.add(at, Vector2.from_angle(a + PI) * 36.0, 5 if i % 2 else 0, [0, 4][k % 2])
					if bl != null:
						Spells.hold(bl, 0.8)
						bl.life = 4.2
			if Spells.every(e, "b", 0.85, dt):
				var k2 := _n(e, "k2")
				Spells.ring(b, P, 21, 48.0, k2 * 0.21, 9 if k2 % 2 else 2, 0 if k2 % 2 else 7)
		# ---------------------------------------------------------------- 三头慧之子
		"eno0":  # 捕兽夹：地上先亮出一圈牙，过一会儿合拢
			if Spells.every(e, "_a", 1.5, dt):
				var c := Vector2(clampf(pp.x + randf_range(-24.0, 24.0), 20.0, W - 20.0), clampf(pp.y + randf_range(-16.0, 16.0), H * 0.45, H - 16.0))
				for i in 14:
					var a := TAU * i / 14.0
					if absf(sin(a)) < 0.3:   # 左右两边是开口
						continue
					var bl = b.bullets.add(c + Vector2.from_angle(a) * Vector2(38.0, 30.0), Vector2(0, -44.0 * signf(sin(a))), 2, [7, 0][i % 2])
					if bl != null:
						Spells.hold(bl, 0.85)
						bl.life = 2.3
			if Spells.every(e, "b", 1.0, dt):
				Spells.ring(b, P, 16, 48.0, _n(e, "k") * 0.21, 0, 4)
			if Spells.every(e, "cl", 2.1, dt):   # 一爪子：三道并排的抓痕
				var ca := Spells.aim(b, P) + randf_range(-0.35, 0.35)
				for k in 3:
					for i in 6:
						b.bullets.add(P + Vector2(i * 7.0 - absf(k - 1.0) * 6.0, (k - 1) * 17.0).rotated(ca), Vector2.from_angle(ca) * 62.0, 2, 0 if i > 1 else 7)
		"eno1":  # 三头「Cerberus Fire」：三个头轮流喷火，火舌左右摆；三把火一齐喷的时候，火和火之间留着路
			var k := int(t / 1.3)
			var u := fmod(t, 1.3)
			if u < 0.85 and Spells.every(e, "a", 0.075, dt):
				var who := k % 4
				for h in 3:
					if who < 3 and h != who:
						continue
					var hp0 := P + Vector2((h - 1) * 20.0, 4.0 + (6.0 if h == 1 else 0.0))
					var base := PI / 2.0 + (h - 1) * -0.12 if who < 3 else PI / 2.0 + (h - 1) * -0.62
					var sw := sin(u / 0.85 * PI * 2.0 + h) * (0.62 if who < 3 else 0.16)
					for m in 3 if who < 3 else 2:
						var bl = b.bullets.add(hp0, Vector2.from_angle(base + sw + (m - 1) * 0.13 + randf_range(-0.04, 0.04)) * (96.0 + m * 7.0), 5 if m % 2 else 1, [0, 7, 4][h])
						if bl != null:
							bl.drag = 0.35
			if Spells.every(e, "b", 0.95, dt):
				Spells.ring(b, P, 14, 42.0, _n(e, "k2") * 0.17, 0, [7, 0, 4][_n(e, "k3") % 3])
		"mym0":
			if Spells.every(e, "a", 1.1, dt):
				var k := _n(e, "k")
				for i in 3:
					SpellsKikei._arrow(e, b, P + Vector2((i - 1) * 22.0, 4.0), Spells.aim(b, P) + (i - 1) * 0.3, 84.0, [7, 0][k % 2], 4)
			if Spells.every(e, "b", 1.5, dt):
				Spells.ring(b, P, 18, 44.0, randf() * TAU, 0, 7)
			if Spells.every(e, "sh", 2.8, dt):   # 六角的盾
				Spells.poly(b, P, 6, 36, 52.0, t, 6, 0)
		# ---------------------------------------------------------------- 吉吊八千慧
		"yac1":  # 龟符「龟甲地狱」：龟甲一排一排地压下来。每一格都有两条边是空的，从那里钻过去
			if Spells.every(e, "a", 1.5, dt):
				var k := _n(e, "k")
				var r := W / 6.0
				for i in 5:
					var c := Vector2(r * (0.0 if k % 2 else 1.5) + (i - 0) * r * 1.5 * 2.0 - (r * 1.5 if k % 2 else 0.0), -r * 0.4)
					if c.x < -r or c.x > W + r:
						continue
					_cell(b, c, r * 0.94, Vector2(0, 33.0), 1 if (k + i) % 3 else 0, [2, 5][k % 2])
			if Spells.every(e, "b", 1.3, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 70.0, 1, 2)
		"yac2":  # 鬼符「邪道之畜生」：说好了正面打，獭灵却从你两边的草丛里钻出来
			if Spells.every(e, "_a", 1.6, dt):
				var k := _n(e, "k")
				for s in [-1.0, 1.0]:
					var y: float = clampf(pp.y + [-26.0, 18.0, -4.0][k % 3] * s, H * 0.4, H - 12.0)
					var from := Vector2(W / 2.0 + s * (W / 2.0 - 2.0), y)
					b.bullets.laser(from, 0.0 if s < 0.0 else PI, W, 2.0, 0.85, 0.02, 2)   # 先亮一条线
					_later(e, 0.9, func():
						Au.sfx("eshot", -12.0)
						for m in 5:
							for u in [-1.0, 0.0, 1.0]:
								b.bullets.raw(from + Vector2(s * m * 1.5, 0), Vector2(-s * (62.0 + m * 9.0), u * 7.0), 2, 2 if u == 0.0 else 7))
			if Spells.every(e, "b", 0.62, dt):
				var k2 := _n(e, "k2")
				Spells.ring(b, P, 15, 50.0, k2 * 0.19 * (1.0 if k2 % 2 else -1.0), [0, 6][k2 % 2], [5, 2][k2 % 2])
		"yac3":  # 龙符「龙纹弹」：两条龙扭着身子游下来，身上的鳞片停一会儿，再往两边散开
			if Spells.every(e, "_a", 1.9, dt):
				var k := _n(e, "k")
				var x: float = W * [0.2, 0.42, 0.1][k % 3]
				_dragon(e, b, Vector2(x, H * 0.05), PI / 2.0 - 0.12, 32, 0.95, [2, 5, 1][k % 3])
				_dragon(e, b, Vector2(W - x, H * 0.05), PI / 2.0 + 0.12, 32, -0.95, [2, 5, 1][k % 3])
			if Spells.every(e, "b", 1.15, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 1.0, 74.0, 3, 6)
		"yac4":  # 鬼符「邪道之鬼畜生」：四面都有埋伏。上下左右轮流来，每一面都留着一道缝
			if Spells.every(e, "_a", 0.8, dt):
				var k := _n(e, "k")
				var side := k % 4
				var gap := 0.5 + 0.34 * sin(k * 2.1)
				for i in 19:
					var f := (i + 0.5) / 19.0
					if absf(f - gap) < 0.13:
						continue
					match side:
						0, 2:
							b.bullets.add(Vector2(W * f, -4.0), Vector2(0, 58.0), 2, 2)
						1:
							b.bullets.raw(Vector2(-6.0, H * (0.3 + 0.7 * f)), Vector2(50.0, 0), 2, 4)
						3:
							b.bullets.raw(Vector2(W + 6.0, H * (0.3 + 0.7 * f)), Vector2(-50.0, 0), 2, 3)
			if Spells.every(e, "b", 0.4, dt):
				var k2 := _n(e, "k2")
				for m in 4:
					Spells.shot(b, P, k2 * 0.31 + TAU * m / 4.0, 52.0, 5, 7)
		"lwyac":  # 龟符「吉吊大结界」：六道光拼成一个大龟甲，慢慢转；里面的小龟甲一圈一圈往外长
			var lv := 0 if e.hp > e.max_hp * 0.5 else 1
			if Spells.every(e, "_a", 3.6, dt):
				var k := _n(e, "k")
				var c := Vector2(W / 2.0, H * 0.5)
				for i in 6:
					var a0 := TAU * i / 6.0 + (PI / 6.0 if k % 2 else 0.0)
					var p0 := c + Vector2.from_angle(a0) * H * 0.3
					var p1 := c + Vector2.from_angle(a0 + TAU / 6.0) * H * 0.3
					b.bullets.laser(p0, (p1 - p0).angle(), p0.distance_to(p1), 6.0, 1.2, 0.9, [2, 7][i % 2])
			if Spells.every(e, "a", 0.72 - lv * 0.12, dt):
				var k2 := _n(e, "k2")
				SpellsKikei._form(b, P, 6, 6, 6.0, k2 * 0.18, Vector2.ZERO, 58.0, [2, 0][k2 % 2], [2, 5, 7][k2 % 3])
			if Spells.every(e, "b", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3 + lv * 2, 0.8, 80.0, 1, 7)
		# ---------------------------------------------------------------- 骊驹早鬼
		"skb1":  # 劲疾技「Thrilling Shot」：先画线，再一脚把一整串弹踢过去；擦着线站最刺激
			if Spells.every(e, "_a", 1.35, dt):
				var k := _n(e, "k")
				var base := Spells.aim(b, P)
				for i in 5:
					var a := base + (i - 2) * 0.32
					b.bullets.laser(P, a, 620.0, 2.0, 0.7, 0.02, 0)
					_later(e, 0.75, func():
						for m in 9:
							b.bullets.raw(P - Vector2.from_angle(a) * m * 2.0, Vector2.from_angle(a) * (150.0 - m * 9.0), 1 if m == 0 else 2, [0, 7][m % 2]))
				_later(e, 0.75, func(): Au.sfx("drum", -8.0))
			if Spells.every(e, "b", 0.8, dt):
				var k2 := _n(e, "k2")
				Spells.ring(b, P, 16, 44.0, k2 * 0.21, 4, 4)
		"skb2":  # 劲疾技「Lightning Neigh」：一声嘶鸣，闪电从她脚下往四面拐着弯劈出去
			if Spells.every(e, "_a", 1.45, dt):
				var k := _n(e, "k")
				Au.sfx("thunder", -13.0)
				for i in 9:
					SpellsSenkai._bolt(e, b, P, k * 0.29 + TAU * i / 9.0, 92.0, 8, [7, 4][k % 2], 1.0 if (k + i) % 2 else -1.0)
			if Spells.every(e, "b", 1.1, dt):
				Spells.fan(b, P, Spells.aim(b, P), 6, 1.4, 62.0, 4, 0)
				Spells.ring(b, P, 18, 44.0, t * 0.7, 2, 7)
		"skb3":  # 劲疾技「Beast Epidemicity」：一头狼带出两头，两头带出四头，越跑越多
			if Spells.every(e, "_a", 1.7, dt):
				var k := _n(e, "k")
				for i in 3:
					_pack(e, b, P, PI / 2.0 + (i - 1) * 0.75 + (0.2 if k % 2 else -0.2), 3)
			if Spells.every(e, "b", 1.4, dt):
				Spells.ring(b, P, 20, 45.0, randf() * TAU, 0, 0)
		"skb4":  # 劲疾技「Dense Cloud」：马蹄扬起一团一团的沙尘，云和云之间是空的
			if Spells.every(e, "_a", 0.8, dt):
				var k := _n(e, "k")
				var c := Vector2(W * [0.18, 0.62, 0.85, 0.36, 0.7, 0.1][k % 6], H * 0.06)
				for i in 16:
					var a := i * 2.4
					var r := 4.6 * sqrt(float(i))
					var bl = b.bullets.add(c + Vector2.from_angle(a) * r, Vector2(0, 44.0) + Vector2.from_angle(a) * r * 0.34, 0 if i % 4 else 1, [7, 6][i % 2])
					if bl != null:
						bl.w = 0.05 * (1.0 if k % 2 else -1.0)
			if Spells.every(e, "b", 1.2, dt):
				SpellsKikei._arrow(e, b, P, Spells.aim(b, P), 104.0, 4, 6)
		"skb5":  # 「Follow Me, Unafraid」：她在前面开路，路两边全是弹。跟着她跑过的地方走
			var x0 := W * (0.5 + 0.31 * sin(t * 0.8))
			if Spells.every(e, "a", 0.13, dt):
				var k := _n(e, "k")
				for i in 3:
					var x := W * fposmod(k * 0.618 + i * 0.333, 1.0)
					if absf(x - x0) < 26.0:
						continue
					b.bullets.add(Vector2(x, -4.0), Vector2(0, 64.0), [2, 4, 0][i], [0, 7, 4][i])
			if Spells.every(e, "b", 0.16, dt):   # 路的两边：两排星星
				for s in [-1.0, 1.0]:
					b.bullets.add(Vector2(x0 + s * 26.0, -4.0), Vector2(0, 64.0), 0, 6)
			if Spells.every(e, "_c", 2.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.4, 84.0, 1, 0)   # 两发从两边夹过来，站在路上不乱动就没事
		"lwskb":  # 「鬼形的乌合之众」：狼、马、鹰、獭，什么都有，乱糟糟地一起冲过来
			var hv := 0 if e.hp > e.max_hp * 0.5 else 1
			if Spells.every(e, "a", 0.9 - hv * 0.15, dt):
				var k := _n(e, "k")
				var x: float = W * [0.2, 0.8, 0.5, 0.35, 0.65][k % 5]
				match k % 4:
					0:
						_pack(e, b, Vector2(x, H * 0.1), PI / 2.0, 3)
					1:
						for i in 13:
							b.bullets.add(Vector2(x + (i - 6) * 7.0, H * 0.06 - absf(i - 6) * 3.0), Vector2((i - 6) * 3.0, 66.0), 5, 7)
					2:
						SpellsKikei._form(b, Vector2(x, H * 0.1), 6, 4, 8.0, 0.0, Vector2(0, 52.0), 16.0, 0, 2)
					3:
						for i in 5:
							SpellsSenkai._bolt(e, b, Vector2(x, H * 0.08), PI / 2.0 + (i - 2) * 0.45, 84.0, 7, 4, 1.0 if i % 2 else -1.0)
			if Spells.every(e, "b", 0.21, dt):
				var k2 := _n(e, "k2")
				for m in 2:
					Spells.shot(b, P, k2 * 0.27 + PI * m, 56.0, 4, 0)
			if Spells.every(e, "_c", 2.2, dt):
				for i in 3:
					b.bullets.laser(P, Spells.aim(b, P) + (i - 1) * 0.5, 620.0, 7.0, 0.95, 0.35, 7)

## 一头狼跑一会儿，变成两头；再跑一会儿，又各变成两头
static func _pack(e, b, from: Vector2, ang: float, gen: int) -> void:
	var v := Vector2.from_angle(ang) * 60.0
	for q in [Vector2(5, 0), Vector2(-3, -4), Vector2(-3, 4)]:
		var bl = b.bullets.add(from + q.rotated(ang), v, 1 if q.x > 0.0 else 0, [7, 0, 4, 0][gen])
		if bl != null and gen > 0:
			bl.life = 0.85
	if gen > 0:
		_later(e, 0.85, func():
			for s in [-1.0, 1.0]:
				_pack(e, b, from + v * 0.85, ang + s * 0.3, gen - 1))
