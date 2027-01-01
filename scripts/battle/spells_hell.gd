class_name SpellsHell
## 第二个 Extra 关「地狱的客人」（v0.60）：认真的克劳恩皮丝，和有三个身体的赫卡提亚·拉碧斯拉祖利。

const IDS := ["cex1", "cex2", "cex3", "hec1", "hec2", "hec3", "hec4", "hec5", "hec6", "hec7", "hec8"]
const BODY := [Color(1.0, 0.4, 0.4), Color(0.45, 0.6, 1.0), Color(1.0, 0.9, 0.5)]   # 异界、地球、月

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

## 一个空心的月亮：一圈弹朝同一个方向整个飘过去，中间是空的，站得进去
static func _moon(b, c: Vector2, r: float, vel: Vector2, col: int, wait: float) -> void:
	var n := int(r * TAU / 9.5)
	for i in n:
		Spells.hold(b.bullets.add(c + Vector2.from_angle(TAU * i / n) * r, vel, 0, col), wait)

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	match id:
		# ---------------------------------------------------------------- 认真的克劳恩皮丝
		"cex1":  # 地狱「条纹状的深渊」：一组斜的条纹光从上面照下来，左斜一次右斜一次；条纹之间宽得很，星星从缝里掉
			if Spells.every(e, "_a", 2.6, dt):
				var k: int = _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var off := randf_range(-14.0, 14.0)
				for i in 6:
					b.bullets.laser(Vector2(W / 2.0 + off - s * 60.0 + (i - 2.5) * 46.0, -6.0), PI / 2.0 - s * 0.3, 620.0, 5.0, 1.0, 0.8, [0, 6][i % 2])
			if Spells.every(e, "b", 0.42, dt):
				var k2: int = _n(e, "k2")
				Spells.ring(b, P, 10, 58.0, k2 * 0.27, 4, [0, 6, 1][k2 % 3])
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.7, 66.0, 0, 1)
		"cex2":  # 「伪阿波罗」：假的月亮一个接一个推过来，月亮是空心的，躲进去反而安全
			if Spells.every(e, "_a", 1.5, dt):
				var k: int = _n(e, "k")
				var c := Vector2(W * [0.25, 0.75, 0.5, 0.15, 0.85][k % 5] + randf_range(-10.0, 10.0), 36.0)
				_moon(b, c, 27.0, (pp - c).normalized().rotated(randf_range(-0.2, 0.2)) * 62.0, 7, 0.6)
				_moon(b, c, 34.0, (pp - c).normalized().rotated(randf_range(-0.2, 0.2)) * 50.0, 6, 0.6)
			if Spells.every(e, "b", 0.75, dt):
				var k2: int = _n(e, "k2")
				Spells.ring(b, P, 15, 52.0, k2 * 0.2, 4, 0 if k2 % 2 else 1)
		"cex3":  # 「阿波罗捏造说」：摄影棚里挂着的月亮，灯一打，影子就从布景后面一排排压过来
			if Spells.every(e, "rkt", 2.9, dt):   # 去月球的火箭
				Spells.stamp(b, Vector2(randf_range(38.0, W - 38.0), P.y + 4.0), ["6...6", "66066", ".666.", ".616.", ".666.", ".666.", "..0.."], Vector2(randf_range(-9.0, 9.0), 46.0), 6.0, 0.4)
			if Spells.every(e, "_a", 2.7, dt):
				var c := Vector2(randf_range(50.0, W - 50.0), H * 0.24)
				for i in 5:   # 五盏灯，照出五道光柱
					b.bullets.laser(c, Spells.aim(b, c) + PI / 5.0 + TAU * i / 5.0, 620.0, 6.0, 0.95, 1.5, 7, 0.16 if randf() < 0.5 else -0.16)
				for r in 3:
					for i in 20:
						Spells.hold(b.bullets.add(c + Vector2.from_angle(TAU * i / 20.0) * (10.0 + r * 9.0), Vector2.from_angle(TAU * i / 20.0 + r * 0.1) * (36.0 + r * 9.0), 0, [7, 7, 6][r]), 0.9)
			if Spells.every(e, "b", 0.15, dt):
				var k: int = _n(e, "k")
				for s in [-1.0, 1.0]:
					Spells.shot(b, P, PI / 2.0 + s * (0.2 + fmod(k * 0.21, 1.5)), 62.0, 4, [0, 6, 1][k % 3])
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 72.0, 1, 0)
		# ---------------------------------------------------------------- 赫卡提亚·拉碧斯拉祖利
		"hec1":  # 异界「逢魔之刻」：黄昏。红色的旋臂往一边转，紫色的往另一边转；两边交叉的地方有规律地开合
			if Spells.every(e, "a", 0.15, dt):
				var k: int = _n(e, "k")
				for i in 5:
					Spells.shot(b, P, k * 0.115 + TAU * i / 5.0, 60.0, 0, 0)
					Spells.shot(b, P, -k * 0.095 + TAU * i / 5.0, 50.0, 2, 4)
			if Spells.every(e, "_b", 2.8, dt):
				var off := randf() * TAU
				for s in [-1.0, 1.0]:
					for bl in Spells.ring(b, P, 12, 44.0, off, 1, 0 if s > 0 else 4):
						bl.w = s * 0.25
		"hec2":  # 地球「邪秽在身」：秽气在身边凝成一圈，再一齐收拢；圈上留了一道口子，从那里钻出去
			if Spells.every(e, "_a", 2.0, dt):
				var gap := -PI / 2.0 + randf_range(-1.3, 1.3)   # 口子大多朝上，出去还能继续打
				var c := Vector2(clampf(pp.x, 30.0, W - 30.0), pp.y)
				b.fx.burst(c + Vector2.from_angle(gap) * 52.0, Color(0.6, 0.8, 1.0), 10, 14.0)
				for i in 26:
					var a := TAU * i / 26.0
					if absf(wrapf(a - gap, -PI, PI)) < 0.72:
						continue
					Spells.hold(b.bullets.add(c + Vector2.from_angle(a) * 56.0, Vector2.from_angle(a + PI + 0.12) * 34.0, 0 if i % 2 else 1, 4 if i % 2 else 1), 0.95)
			if Spells.every(e, "b", 0.7, dt):
				var k2: int = _n(e, "k2")
				Spells.ring(b, P, 17, 54.0, k2 * 0.19, 2, 1 if k2 % 2 else 5)
		"hec3":  # 月「阿波罗反射镜」：左右的墙是镜子，光弹打上去会折回来；镜子亮起来的那一边先别靠近
			if Spells.every(e, "_a", 1.2, dt):
				var k: int = _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				b.fx.burst(Vector2(W / 2.0 + s * (W / 2.0 - 3.0), H * 0.4), Color(1.0, 0.95, 0.6), 10, 18.0)
				for i in 9:
					for j in 2:
						var bl = Spells.shot(b, P, PI / 2.0 - s * (0.45 + i * 0.12), 78.0 - j * 13.0, 2, 7 if j == 0 else 6)
						if bl != null:
							bl.bounce = 2
			if Spells.every(e, "b", 0.9, dt):
				var k2: int = _n(e, "k2")
				Spells.ring(b, P, 16, 48.0, k2 * 0.24, 0, 7)
			if Spells.every(e, "c", 2.1, dt):
				var bl2 = Spells.shot(b, P, Spells.aim(b, P), 62.0, 1, 7)
				if bl2 != null:
					bl2.split = 1.3
					bl2.split_n = 9
					bl2.split_spread = TAU * 8.0 / 9.0
		"hec4":  # 异界「地狱的非理想弹幕」：不守规矩的气体。分子乱飞，越飞越慢，挤成一团之后又散开
			if Spells.every(e, "a", 0.13, dt):
				var a := randf() * TAU
				var bl = Spells.shot(b, P, a, randf_range(72.0, 116.0), 1 if randf() < 0.3 else 0, [0, 3, 4][randi() % 3])
				if bl != null:
					bl.drag = 0.5
					bl.maxs = 0.0
					bl.life = 5.5
					bl.split = randf_range(1.6, 3.0)
					bl.split_n = 5
					bl.split_spread = TAU * 0.8
			if Spells.every(e, "b", 1.05, dt):
				var k: int = _n(e, "k")
				Spells.ring(b, P, 20, 52.0, k * 0.16, 2, 0)
		"hec5":  # 地球「落向地狱的雨」：整片的雨，风向一阵一阵地变；雨里有一小块地方不下，跟着它走
			var gx: float = W / 2.0 + sin(t * 0.55) * W * 0.32 + sin(t * 1.3) * 12.0
			var wind := sin(t * 0.7) * 16.0
			if Spells.every(e, "a", 0.085, dt):
				for i in 2:
					var x := randf_range(-16.0, W + 16.0)
					if absf(x - gx) > 27.0:
						b.bullets.add(Vector2(x, -6.0), Vector2(wind, randf_range(96.0, 108.0)), 2, 1 if i else 5)
			if Spells.every(e, "_f", 0.25, dt):   # 不下雨的地方，天上有一点光
				b.fx.burst(Vector2(gx, 8.0), Color(0.7, 0.85, 1.0), 2, 8.0)
			if Spells.every(e, "b", 1.5, dt):
				var off := randf() * TAU
				Spells.ring(b, P, 13, 44.0, off, 1, 1)
				Spells.ring(b, P, 13, 38.0, off + PI / 13.0, 10, 5)
			if Spells.every(e, "c", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.5, 62.0, 0, 6)
		"hec6":  # 月「月狂冲击」：把月亮整个砸下来。先看光柱落在哪里，砸到地上之后碎片往上溅
			if Spells.every(e, "_a", 2.3, dt):
				var k: int = _n(e, "k")
				var x := clampf(pp.x + (0.0 if k % 2 else randf_range(-50.0, 50.0)), 26.0, W - 26.0)
				b.bullets.laser(Vector2(x, -4.0), PI / 2.0, H + 10.0, 12.0, 0.95, 0.12, 7)
				for r in 3:
					var n := [1, 7, 14][r] as int
					for i in n:
						var bl = b.bullets.add(Vector2(-99, -99), Vector2(0, 210.0), 1, 7 if r < 2 else 6)
						Spells.hold(bl, 0.95)
						Spells2.lay(e, bl, Vector2(x, 22.0) + Vector2.from_angle(TAU * i / n) * r * 11.0, 0.25 + r * 0.12)
				var land := 0.95 + (H - 26.0) / 210.0
				for i in 15:   # 碎片
					var a := -PI * (0.1 + 0.8 * i / 14.0)
					var sh = b.bullets.add(Vector2(-99, -99), Vector2.from_angle(a) * randf_range(66.0, 98.0), 0, 7)
					if sh != null:
						sh.acc = Vector2(0, 34.0)
						sh.maxs = 98.0
					Spells.hold(sh, land)
					Spells2.lay(e, sh, Vector2(x, H - 4.0), land - 0.02)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 0.8, dt):
				var k2: int = _n(e, "k2")
				Spells.ring(b, P, 17, 50.0, k2 * 0.21, 4, 7 if k2 % 2 else 6)
		"hec7":  # 「三位一体论狂想曲」：三个身体围成三角形，各唱各的：红的放圈、蓝的放雨、黄的放星
			var c := Vector2(W / 2.0, H * 0.26)
			for i in 3:
				var q := c + Vector2.from_angle(t * 0.6 + TAU * i / 3.0) * Vector2(62.0, 34.0)
				if Spells.every(e, "_f%d" % i, 0.1, dt):
					b.fx.burst(q, BODY[i], 3, 9.0)
				match i:
					0:
						if Spells.every(e, "a", 1.0, dt):
							Spells.ring(b, q, 18, 54.0, t * 0.7, 0, 0)
					1:
						if Spells.every(e, "b", 0.3, dt):
							for s in [-1.0, 0.0, 1.0]:
								b.bullets.add(q, Vector2(s * 26.0 + sin(t * 2.0) * 10.0, 68.0), 2, 1)
					2:
						if Spells.every(e, "c", 1.4, dt):
							Spells.fan(b, q, Spells.aim(b, q), 5, 0.9, 70.0, 4, 7)
							Spells.ring(b, q, 10, 40.0, t, 4, 7)
		"hec8":  # 「最初与最后的无名弹幕」：和纯狐一起。纯粹的圈一层一层变密，三种颜色的大弹从三个方向穿过来；每 15 秒换一次气
			var lv := mini(3, int(t / 15.0))
			var ph := fmod(t, 15.0)
			if ph < 13.2:
				if Spells.every(e, "a", [0.52, 0.46, 0.42, 0.39][lv], dt):
					var k: int = _n(e, "k")
					Spells.ring(b, P, 18 + lv, 56.0, k * 0.13, 0, [0, 1, 7][k % 3])
				if Spells.every(e, "b", 1.7 - lv * 0.12, dt):
					var k2: int = _n(e, "k2")
					for bl in Spells.ring(b, P, 11, 42.0, -k2 * 0.31, 1, [0, 1, 7][k2 % 3]):
						bl.w = 0.22 if k2 % 2 else -0.22
				if lv >= 2 and Spells.every(e, "c", 1.9, dt):
					Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 80.0, 2, 3)
			elif Spells.every(e, "_b", 15.0, dt):
				for i in 3:
					b.fx.burst(P + Vector2.from_angle(TAU * i / 3.0) * 30.0, BODY[i], 16, 30.0)
