class_name SpellsMid2
## 道中乱入的后十九张符卡（v0.86）：原来九个人各多一张候补，加上正邪、针妙丸、三花、早鬼、龙各两张。
## 由 spells_mid.gd 转过来，_later 等小工具也用那边的。

const IDS := ["shi3", "min3", "kyo3", "yam3", "par3", "kok3", "seg3", "rai3", "ten3",
	"sja1", "sja2", "shm1", "shm2", "mke1", "mke2", "sky1", "sky2", "mgm1", "mgm2"]

static func _n(e, key: String) -> int:
	return SpellsMid._n(e, key)

static func _later(e, sec: float, f: Callable) -> void:
	SpellsMid._later(e, sec, f)

static func _tagged(b, tag: String) -> Array:
	return b.bullets.list.filter(func(x): return not x.dead and x.tag == tag)

## 立起来的小判：一圈小圆弹排成椭圆，中间一竖
static func _koban(b, c: Vector2, vel: Vector2, big := 1.0) -> void:
	for i in 14:
		b.bullets.add(c + Vector2(cos(TAU * i / 14.0) * 10.0, sin(TAU * i / 14.0) * 15.0) * big, vel, 0, 7)
	for i in 3:
		b.bullets.add(c + Vector2(0, (i - 1) * 7.0) * big, vel, 2, 0)

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	match id:
		# ---------------------------------------------------------------- 秋静叶
		"shi3":  # 秋符「Fall in Blast」：红叶被一口气吹开，开成五瓣，再被风往一边卷着落下来
			if Spells.every(e, "_a", 1.9, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				b.fx.burst(P, Color(1.0, 0.5, 0.25), 16, 40.0)
				for i in 50:
					var a := TAU * i / 50.0 + k * 0.3
					var bl = Spells.shot(b, P, a, 60.0 + 70.0 * absf(cos(a * 2.5)), 2, [0, 7, 3][i % 3])
					bl.drag = 0.9
					bl.acc = Vector2(s * 9.0, 17.0)
					bl.maxs = 135.0
			if Spells.every(e, "b", 0.22, dt):
				Spells.shot(b, P, t * 2.4, 54.0, 2, 7)
				Spells.shot(b, P, -t * 2.4 + PI, 54.0, 2, 0)
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 70.0, 6, 0)
		# ---------------------------------------------------------------- 秋穰子
		"min3":  # 秋符「五谷丰穰波」：一排排稻浪滚下来，浪头有高有低；每排都留着一条田埂
			if Spells.every(e, "grape", 3.6, dt):   # 头上那串葡萄也掉下来了
				Spells.stamp(b, Vector2(randf_range(36.0, W - 36.0), P.y + 4.0), ["..22.", "...2.", "44444", "44444", ".444.", ".444.", "..4.."], Vector2(randf_range(-6.0, 6.0), 40.0), 6.0, 0.4)
			if Spells.every(e, "_a", 1.05, dt):
				var k := _n(e, "k")
				var gx: float = clampf(e.tm.get("gx", W * 0.5) + randf_range(-46.0, 46.0), 28.0, W - 28.0)
				e.tm["gx"] = gx
				for i in 25:
					var x := 4.0 + i * 8.0
					if absf(x - gx) < 19.0:
						continue
					b.bullets.add(Vector2(x, -14.0 + 9.0 * sin(x * 0.055 + k * 1.3)), Vector2(0, 52.0), 2, [7, 7, 2][k % 3])
			if Spells.every(e, "b", 1.5, dt):
				Spells.ring(b, P, 14, 44.0, t * 0.7, 0, 0)
			if Spells.every(e, "c", 2.1, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.4, 68.0, 1, 7)
		# ---------------------------------------------------------------- 幽谷响子
		"kyo3":  # 山彦「山彦的本领发挥回音」：声音传到远处停一下，再原路弹回来，穿过她往另一边去
			if Spells.every(e, "_a", 1.25, dt):
				var k := _n(e, "k")
				Au.sfx("bell", -16.0, 0.0, 1.8)
				var wave := []
				for i in 40:   # 声波：一圈起伏的五瓣，弹回来的时候形状不变
					wave.append(Spells.shot(b, P, k * 0.12 + TAU * i / 40.0, 86.0 + 11.0 * cos(TAU * i / 8.0), 2, [2, 5][k % 2]))
				for bl in wave:
					_later(e, 1.15, func():
						if not bl.dead:
							var v: Vector2 = bl.vel
							bl.col = 7
							bl.vel = Vector2.ZERO
							if bl.pos.distance_to(pp) > 24.0:   # 回音的回音：原地落下一颗小的
								if randf() < 0.6:
									b.bullets.add(bl.pos, Vector2(randf_range(-10.0, 10.0), 46.0), 0, 6)
							_later(e, 0.35, func(): if not bl.dead: bl.vel = -v * 0.62))
			if Spells.every(e, "c", 1.7, dt):
				for i in 3:
					Spells.fan(b, P, Spells.aim(b, P), 3, 0.7, 54.0 + i * 9.0, 0, 3)
		# ---------------------------------------------------------------- 黑谷山女
		"yam3":  # 细索「犍陀多绳索」：蛛丝从天上垂下来，晃一会儿，然后断掉，散成一地
			if Spells.every(e, "_a", 0.8, dt):
				var k := _n(e, "k")
				var x := clampf(W * [0.2, 0.7, 0.45, 0.88, 0.1, 0.58, 0.32][k % 7] + randf_range(-9.0, 9.0), 8.0, W - 8.0)
				var n := 15
				var gap: float = 11.0 / (150.0 * b.bullets.speed_mult())
				for i in n:   # 从上往下一节节放出来，停成一根绳子
					_later(e, i * gap, func(): b.bullets.add(Vector2(x, -4.0), Vector2(0, 150.0), 0, 6, "rope%d" % k))
				_later(e, n * gap + 0.12, func():
					for bl in _tagged(b, "rope%d" % k):
						bl.vel = Vector2(sin(bl.pos.y * 0.03) * 7.0, 5.0)
					_later(e, 1.0, func():
						var i := 0
						for bl in _tagged(b, "rope%d" % k):
							bl.col = 4
							bl.vel = Vector2.from_angle(PI / 2.0 + (1.0 if i % 2 else -1.0) * randf_range(0.1, 1.2)) * randf_range(38.0, 66.0) * b.bullets.speed_mult()
							i += 1))
			if Spells.every(e, "b", 1.1, dt):
				Spells.ring(b, P, 16, 48.0, t * 0.8, 2, 7)
			if Spells.every(e, "c", 2.3, dt):
				Spells.shot(b, P, Spells.aim(b, P), 70.0, 1, 0)
		# ---------------------------------------------------------------- 水桥帕露西
		"par3":  # 剪舌麻雀「大葛笼与小葛笼」：左右各一只笼子，大的里面全是妖怪，小的只有几枚金币；隔一会儿互换。别贪心
			if Spells.every(e, "spa", 3.0, dt):   # 舌头被剪掉的小麻雀
				Spells.stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), ["..00...", ".0070..", "70000.0", ".000000", "..0000.", "...7.7."], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.55, 0.55)) * 46.0, 6.0, 0.4)
			var big := int(t / 4.0) % 2
			for m in 2:
				var o := Vector2(W * (0.2 if m == 0 else 0.8), H * 0.2)
				if Spells.every(e, "_f%d" % m, 0.12, dt):
					b.fx.spark(o + Vector2.from_angle(randf() * TAU) * (16.0 if m == big else 8.0), Color(0.5, 1.0, 0.5) if m == big else Color(1.0, 0.9, 0.4))
				if fmod(t, 4.0) < 0.7:   # 换笼子的空当
					continue
				if m == big:
					if Spells.every(e, "big", 0.13, dt):
						var k := _n(e, "k")
						var a := randf_range(0.1, PI - 0.1)
						b.bullets.add(o, Vector2.from_angle(a) * randf_range(38.0, 74.0), [1, 0, 5][k % 3], [2, 4, 2][k % 3])
				elif Spells.every(e, "small", 0.9, dt):
					for i in 3:
						b.bullets.add(o, Vector2.from_angle(PI / 2.0 + (i - 1) * 0.5) * 50.0, 0, 7)
			if Spells.every(e, "b", 1.35, dt):
				Spells.ring(b, P, 18, 46.0, t * 0.9, 2, 2)
				Spells.ring(b, P, 12, 36.0, -t * 0.7, 5, 7)
		# ---------------------------------------------------------------- 秦心
		"kok3":  # 喜符「昂扬的神乐狮子」：狮子头左右摇着喷火，每摇到头合一次嘴，咬出一圈
			var sw := sin(t * 1.25)
			var o: Vector2 = P + Vector2(sw * 34.0, 14.0)
			if Spells.every(e, "a", 0.1, dt):
				var a := PI / 2.0 - sw * 0.95
				for i in 3:
					var bl = b.bullets.add(o, Vector2.from_angle(a + (i - 1) * 0.16 + randf_range(-0.05, 0.05)) * randf_range(72.0, 92.0), 2, [7, 0, 7][i])
					bl.drag = 0.12
			if Spells.every(e, "_b", PI / 1.25, dt):
				b.fx.burst(o, Color(1.0, 0.7, 0.3), 14, 34.0)
				for r in 2:
					for bl in Spells.ring(b, o, 18, 48.0 + r * 16.0, r * TAU / 36.0 + t, r, [3, 7][r]):
						bl.w = 0.25 if r else -0.25
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.5, 60.0, 4, 6)
		# ---------------------------------------------------------------- 霍青娥
		"seg3":  # 仙术「穿墙虫洞」：她在墙上凿个洞，子弹从身边的洞进去，从另一面墙的洞里出来
			if Spells.every(e, "_a", 1.45, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var hole := Vector2(W - 3.0 if k % 2 else 3.0, clampf(pp.y - randf_range(30.0, 90.0), H * 0.24, H * 0.7))
				var near: Vector2 = P + Vector2(-s * 26.0, 4.0)
				for i in 8:   # 钻进去
					var a := TAU * i / 8.0
					var bl = b.bullets.add(near + Vector2.from_angle(a) * 24.0, Vector2.from_angle(a + PI) * 34.0, 0, 5)
					bl.life = 0.7 / b.bullets.speed_mult()
				for j in 5:   # 出口先亮起来
					_later(e, j * 0.18, func(): b.fx.spark(hole + Vector2(0, randf_range(-9.0, 9.0)), Color(0.5, 0.85, 1.0)))
				_later(e, 0.95, func():
					b.fx.burst(hole, Color(0.5, 0.8, 1.0), 10, 26.0)
					for r in 3:
						for i in 9:
							b.bullets.add(hole, Vector2.from_angle((PI if k % 2 else 0.0) + (i - 4) * 0.27 + (r % 2) * 0.13) * (66.0 - r * 12.0), [2, 0, 2][r], [5, 6, 1][r]))
			if Spells.every(e, "b", 0.85, dt):
				Spells.ring(b, P, 15, 46.0, -t * 0.6, 5, 5)
		# ---------------------------------------------------------------- 堀川雷鼓
		"rai3":  # 二鼓「怨灵绫鼓」：四面绫子做的鼓轮着敲，敲不出声音，敲出来的是一只只飘着的怨灵
			if Spells.every(e, "_a", 0.55, dt):
				var k := _n(e, "k")
				var o := Vector2(W * [0.14, 0.62, 0.38, 0.86][k % 4], H * [0.2, 0.1, 0.1, 0.2][k % 4])
				b.fx.burst(o, Color(0.7, 0.6, 1.0), 6, 18.0)
				Spells.ring(b, o, 17, 48.0, k * 0.23, 0, [4, 5][k % 2])
				var g = b.bullets.add(o, (pp - o).normalized() * 40.0, 5, 6)   # 怨灵：身后拖着鬼火
				g.emit = 0.55
				g.emit_t = 0.3
			if Spells.every(e, "c", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.8, 66.0, 1, 0)
				Spells.ring(b, P, 16, 40.0, t, 13, 6)
		# ---------------------------------------------------------------- 比那名居天子
		"ten3":  # 要石「要石浮游炮」：四块要石浮在她两边，轮流瞄准你射出细光，同时撒下碎石
			for m in 4:
				var o: Vector2 = P + Vector2.from_angle(t * 0.8 + TAU * m / 4.0) * Vector2(66.0, 24.0)
				if Spells.every(e, "_f%d" % m, 0.09, dt):
					b.fx.spark(o + Vector2(randf_range(-4.0, 4.0), randf_range(-6.0, 6.0)), Color(1.0, 0.75, 0.45))
				if Spells.every(e, "s%d" % m, 0.6, dt):
					b.bullets.add(o, Vector2.from_angle(t * 2.1 + m * PI / 2.0) * 50.0, 1, 7)
					b.bullets.add(o, Vector2.from_angle(t * 2.1 + m * PI / 2.0 + PI) * 50.0, 0, 7)
			if Spells.every(e, "_a", 0.62, dt):
				var m := _n(e, "k") % 4
				var o: Vector2 = P + Vector2.from_angle(t * 0.8 + TAU * m / 4.0) * Vector2(66.0, 24.0)
				var a := (pp - o).angle()
				b.bullets.laser(o, a, 520.0, 4.0, 0.85, 0.3, 0)
				_later(e, 0.9, func():
					for i in 4:
						b.bullets.add(o, Vector2.from_angle(a + (i - 1.5) * 0.5) * 62.0, 2, 1))
			if Spells.every(e, "c", 1.3, dt):   # 脚下震出来的一圈碎石
				var k2 := _n(e, "k2")
				Spells.ring(b, P, 20, 42.0, k2 * 0.21, 0, 7 if k2 % 2 else 1)
		# ---------------------------------------------------------------- 鬼人正邪
		"sja1":  # 逆符「天地有用」：弹雨落到一半，天地倒过来——停一下，全部掉头往上；再倒回来
			if Spells.every(e, "a", 0.15, dt):
				var up: bool = e.tm.get("up", false)
				var bl = b.bullets.add(Vector2(randf_range(4.0, W - 4.0), H + 4.0 if up else -4.0), Vector2(randf_range(-7.0, 7.0), -52.0 if up else 58.0), 2, 0 if up else 1, "sja")
				bl.r = 2.0
			if Spells.every(e, "arrow", 0.9, dt):   # 雨里夹着箭头：倒过来以后，箭头就倒着走
				var up: bool = e.tm.get("up", false)
				var c := Vector2(randf_range(20.0, W - 20.0), H + 14.0 if up else -14.0)
				var s := -1.0 if up else 1.0
				for p in [Vector2(0, 10), Vector2(-6, 4), Vector2(6, 4), Vector2(-12, -2), Vector2(12, -2), Vector2(0, 2), Vector2(0, -6), Vector2(0, -14)]:
					var bl = b.bullets.add(c + p * s, Vector2(0, 50.0 * s), 0, 7, "sja")
					bl.r = 2.0
			if Spells.every(e, "_b", 3.2, dt) and t > 1.0:
				var up: bool = not e.tm.get("up", false)
				e.tm["up"] = up
				Au.sfx("bell", -10.0, 0.0, 0.6)
				b.shake = 0.12
				for bl in _tagged(b, "sja"):
					var v: Vector2 = bl.vel
					bl.vel = v * 0.08
					bl.col = 6
					_later(e, 0.65, func():
						if not bl.dead:
							bl.vel = Vector2(v.x, -v.y * 0.9)
							bl.col = 0 if up else 1)
			if Spells.every(e, "c", 1.0, dt):
				Spells.ring(b, P, 15, 48.0, t * 0.7, 0, [0, 6][_n(e, "r") % 2])
		"sja2":  # 逆弓「天壤梦弓」：先从天上射下一排箭，再从地上射回去；箭道会先亮出来
			if Spells.every(e, "_a", 1.55, dt):
				var k := _n(e, "k")
				var up := k % 2 == 1
				var off := randf_range(0.0, 24.0)
				for i in 7:
					var x := 6.0 + off + i * 29.0
					if x > W - 3.0:
						continue
					b.bullets.laser(Vector2(x, H if up else 0.0), -PI / 2.0 if up else PI / 2.0, H, 0.6, 0.9, 0.05, 0 if up else 1)
					_later(e, 0.9 + (i % 2) * 0.16, func():
						for j in 2:
							b.bullets.add(Vector2(x, H + 4.0 + j * 9.0 if up else -4.0 - j * 9.0), Vector2(0, -98.0 if up else 122.0), 3, 0 if up else 1))
			if Spells.every(e, "b", 0.8, dt):
				Spells.ring(b, P, 14, 46.0, -t * 0.6, 2, 6)
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 64.0, 0, 0)
		# ---------------------------------------------------------------- 少名针妙丸
		"shm1":  # 小弹「小人的荆棘路」：两边长满荆棘，中间一条弯弯曲曲的小路；跟着路走
			if Spells.every(e, "_a", 0.15, dt):
				var cx: float = W * 0.5 + 58.0 * sin(t * 0.52) + 12.0 * sin(t * 1.35)
				var k := _n(e, "k")
				for m in [-1.0, 1.0]:
					var x: float = cx + m * 27.0
					b.bullets.add(Vector2(x, -4.0), Vector2(0, 58.0), 0, 2)
					if k % 3 == 0:   # 刺
						b.bullets.add(Vector2(x + m * 13.0, -4.0), Vector2(0, 58.0), 3, 3)
					if k % 4 == 1:
						b.bullets.add(Vector2(x + m * randf_range(28.0, 90.0), -4.0), Vector2(0, 58.0), 1, 2)
			if Spells.every(e, "c", 1.7, dt) and t > 2.5:
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.34, 56.0, 0, 0)
		"shm2":  # 小槌「变大吧」：撒一把针尖大的小弹，小槌一敲，全部变大
			if Spells.every(e, "mal", 2.9, dt):   # 打出来的小槌
				Spells.stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), ["77777", "70007", "77777", "..7..", "..7..", "..7.."], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.55, 0.55)) * 46.0, 6.0, 0.4)
			if Spells.every(e, "a", 0.5, dt):
				var k := _n(e, "k")
				for bl in Spells.ring(b, P, 16, 56.0, k * 0.21, 0, [0, 7, 3][k % 3]):
					bl.tag = "shm"
					bl.r = 1.6
			if Spells.every(e, "_b", 2.6, dt) and t > 1.0:
				Au.sfx("bell", -9.0, 0.0, 1.3)
				b.fx.burst(P, Color(1.0, 0.85, 0.4), 16, 40.0)
				for bl in _tagged(b, "shm"):
					if bl.pos.distance_to(pp) < 15.0:   # 贴着你的不变，免得躲不开
						continue
					bl.shape = 1
					bl.r = b.bullets.RADII[1]
					bl.vel *= 0.72
					bl.tag = ""
					b.fx.spark(bl.pos, Color(1.0, 0.9, 0.5))
			if Spells.every(e, "c", 1.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 74.0, 3, 6)
			if Spells.every(e, "z2", 0.26, dt):   # 金针一根根落下来
				var zb = b.bullets.add(Vector2(randf_range(4.0, G.FIELD_W - 4.0), -4.0), Vector2(randf_range(-9.0, 9.0), 42.0), 2, 7 if randf() < 0.6 else 3)
				zb.w = 0.0
		# ---------------------------------------------------------------- 豪德寺三花
		"mke1":  # 招符「弹幕万来」：左手招一招，左边的弹幕过来；右手招一招，右边的也过来
			if Spells.every(e, "neko", 3.6, dt):   # 一只招财猫，举着左手
				Spells.stamp(b, P + Vector2(randf_range(-30.0, 30.0), 10.0), ["6.6..6.", "666..66", "6666.66", "06060.6", "666666.", "007006.", "66666.."], Vector2.from_angle(Spells.aim(b, P) + randf_range(-0.5, 0.5)) * 44.0, 6.0, 0.4)
			if Spells.every(e, "_a", 0.95, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				b.fx.burst(P + Vector2(s * 12.0, -8.0), Color(1.0, 0.9, 0.5), 5, 14.0)
				var skip := randi_range(3, 9)   # 队伍里留一个空当
				for i in 13:
					if absi(i - skip) <= 1:
						continue
					var o := Vector2(W * 0.5 + s * (W * 0.5 + 3.0), H * 0.04 + i * H * 0.042)
					var bl = b.bullets.add(o, (Vector2(W * 0.5 - s * 40.0, H * (0.24 + i * 0.045)) - o).normalized() * 62.0, [0, 0, 1][i % 3], [7, 3, 6][i % 3])
					bl.acc = Vector2(-s * 4.0, 26.0)   # 招过来，再顺着往下掉
					bl.maxs = 92.0
			if Spells.every(e, "b", 1.3, dt):
				Spells.ring(b, P, 13, 48.0, t * 0.8, 4, 7)
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 66.0, 0, 0)
			if Spells.every(e, "z2", 0.3, dt):   # 小判从天上掉下来
				var zb = b.bullets.add(Vector2(randf_range(4.0, G.FIELD_W - 4.0), -4.0), Vector2(randf_range(-9.0, 9.0), 44.0), 12, 7)
				zb.w = 0.0
		"mke2":  # 金符「对三花猫谈小判」：一枚枚大小判朝你扔过来，落空的就碎成零钱
			if Spells.every(e, "_a", 1.0, dt):
				var k := _n(e, "k")
				var o: Vector2 = P + Vector2([-30.0, 30.0, 0.0][k % 3], 8.0)
				_koban(b, o, (pp + Vector2(randf_range(-26.0, 26.0), 0) - o).normalized() * 70.0)
			if Spells.every(e, "b", 0.95, dt):
				var a := randf() * TAU
				for i in 7:
					var bl = b.bullets.add(P, Vector2.from_angle(a + TAU * i / 7.0) * 56.0, 1, 7)
					bl.split = 1.5
					bl.split_n = 3
					bl.split_spread = 1.1
			if Spells.every(e, "c", 1.6, dt):
				for m in [-1.0, 1.0]:
					Spells.fan(b, P, PI / 2.0 + m * 0.9, 4, 0.5, 58.0, 0, 6)
		# ---------------------------------------------------------------- 骊驹早鬼
		"sky1":  # 劲疾技「三角追击」：以你为中心画出一个三角，边线亮起，三个角一起往里踢；中间最安全
			if Spells.every(e, "_a", 2.0, dt):
				var k := _n(e, "k")
				var c := Vector2(clampf(pp.x, 45.0, W - 45.0), clampf(pp.y, 90.0, H - 45.0))
				var v := []
				for i in 3:
					v.append(c + Vector2.from_angle((-PI / 2.0 if k % 2 else PI / 2.0) + TAU * i / 3.0) * 84.0)
				for i in 3:
					var a: Vector2 = v[i]
					var d: Vector2 = v[(i + 1) % 3] - a
					b.bullets.laser(a, d.angle(), d.length(), 6.0, 0.8, 0.4, [0, 4][k % 2])
					_later(e, 0.8 + i * 0.12, func():
						b.fx.burst(a, Color(0.6, 0.5, 0.9), 8, 24.0)
						for m in [-1.0, 1.0]:
							for j in 4:
								b.bullets.add(a, Vector2.from_angle((c - a).angle() + m * (0.2 + j * 0.15)) * (84.0 - j * 5.0), 3, [0, 4][k % 2]))
			if Spells.every(e, "b", 0.75, dt):
				Spells.ring(b, P, 22, 50.0, t * 0.6, 2, 5)
		"sky2":  # 劲疾技「黑色天马流星弹」：一口气打出一大串拳头，喘一口气，再来一串
			if fmod(t, 2.3) < 1.25:
				if Spells.every(e, "a", 0.055, dt):
					var k := _n(e, "k")
					if fmod(t, 2.3) < 0.08 or not e.tm.has("dir"):
						e.tm["dir"] = Spells.aim(b, P)
					var a: float = e.tm["dir"] + randf_range(-0.8, 0.8)
					Spells.shot(b, P + Vector2.from_angle(a + PI / 2.0) * randf_range(-14.0, 14.0), a, randf_range(92.0, 118.0), [4, 2, 4, 1][k % 4], [5, 1, 6, 4][k % 4])
			else:
				e.tm.erase("dir")
				if Spells.every(e, "h", 0.4, dt):   # 马蹄
					for m in [-1.0, 1.0]:
						Spells.ring(b, P + Vector2(m * 26.0, 0), 11, 46.0, t * 1.7 * m, 0, 0)
			if Spells.every(e, "z2", 0.2, dt):   # 马蹄踢起来的星尘
				var zb = b.bullets.add(Vector2(randf_range(4.0, G.FIELD_W - 4.0), -4.0), Vector2(randf_range(-9.0, 9.0), 44.0), 2, 4 if randf() < 0.5 else 1)
				zb.w = 0.0
		# ---------------------------------------------------------------- 饭纲丸龙
		"mgm1":  # 祸星「星火燎原之舞」：几颗星落在半空点起火，火烧开以后又在旁边点起一圈
			if Spells.every(e, "_a", 0.9, dt):
				var k := _n(e, "k")
				var c := Vector2(W * [0.25, 0.75, 0.5, 0.12, 0.88][k % 5] + randf_range(-10.0, 10.0), H * [0.16, 0.24, 0.34, 0.3, 0.12][k % 5])
				if c.distance_to(pp) < 62.0:
					c.y = maxf(20.0, pp.y - 90.0)
				var star = b.bullets.add(P, Vector2.ZERO, 4, 7)
				star.vel = (c - P) / 0.5
				star.life = 0.5
				_later(e, 0.5, func():
					b.fx.burst(c, Color(1.0, 0.55, 0.3), 12, 30.0)
					var a := randf() * TAU
					for i in 10:
						b.bullets.add(c, Vector2.from_angle(a + TAU * i / 10.0) * 52.0, 2, 0)
					_later(e, 0.6, func():
						for i in 5:
							var q := c + Vector2.from_angle(a + TAU * i / 5.0) * 30.0
							if q.distance_to(pp) < 30.0:
								continue
							for j in 6:
								b.bullets.add(q, Vector2.from_angle(a + TAU * (i + j) / 6.0) * 36.0, 0, 7)))
			if Spells.every(e, "c", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.6, 68.0, 4, 1)
		"mgm2":  # 光马「天马行空之舞」：一匹光做的马从天上跑过去，蹄印是彩虹色的，停一会儿才往下落
			var gal := fmod(t, 2.6) / 2.6
			var k := int(t / 2.6)
			var x := lerpf(-10.0, W + 10.0, gal if k % 2 == 0 else 1.0 - gal)
			var y: float = H * [0.3, 0.2, 0.4][k % 3] - absf(sin(gal * PI * 4.0)) * 34.0
			if Spells.every(e, "_a", 0.05, dt):
				var i := _n(e, "k")
				b.fx.spark(Vector2(x, y), Color.from_hsv(fmod(t * 0.4, 1.0), 0.5, 1.0))
				if Vector2(x, y).distance_to(pp) > 26.0:
					var bl = b.bullets.add(Vector2(x, y), Vector2(randf_range(-9.0, 9.0), 44.0 + (i % 5) * 7.0), 4 if i % 4 == 0 else 2, [0, 7, 2, 5, 1, 4][i / 3 % 6])
					Spells.hold(bl, 1.0)
			if Spells.every(e, "b", 0.9, dt):
				Spells.ring(b, P, 16, 48.0, t * 0.7, 0, 1)
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 64.0, 4, 7)
