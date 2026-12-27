class_name SpellsBack
## 终章的另一条路「后户之国」（v0.69）：爱塔妮缇拉尔瓦、坂田合欢、高丽野阿吽、丁礼田舞和尔子田里乃，最后是换了一套弹幕的隐岐奈。
## 终章的手感：层数多，但每一层都有自己的形状和路。

const IDS := ["ete0", "ete1", "ete2", "ete3", "nem0", "nem1", "nem2", "nem3", "aun0", "aun1", "aun2", "aun3", "mst0", "mst1", "mst2", "mst3",
	"okb1", "okb2", "okb3", "okb4", "okb5", "okb6", "lwokb"]
const SEASON := [3, 2, 0, 5]   # 春粉、夏绿、秋红、冬青

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

## 菜刀：刀身是一块长方形，刀柄朝 -x
static func _cleaver_pts() -> Array:
	var pts := []
	for i in 6:
		for j in 3:
			if j == 1 and i > 0 and i < 5:
				continue
			pts.append(Vector2(-10.0 + i * 8.0, -9.0 + j * 9.0))
	for i in 3:
		pts.append(Vector2(-18.0 - i * 6.0, -6.0))
	return pts

## 脚印：一个大掌垫、四个脚趾，朝 +x
const PAW := [Vector2(-3, 0), Vector2(5, -8), Vector2(9, -3), Vector2(9, 3), Vector2(5, 8)]

## 蝴蝶形状：角度 → 半径（四片翅膀，上面的大）
static func _wing(a: float) -> float:
	var up := 1.0 if sin(a) < 0.0 else 0.68
	return (0.32 + absf(sin(2.0 * a)) * 0.9) * up

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	SpellsMid._tick_later(e, dt)
	match id:
		# ---------------------------------------------------------------- 爱塔妮缇拉尔瓦
		"ete0":  # 热身：左右翅膀各扇一下，蝴蝶成对飞出去
			if Spells.every(e, "a", 0.62, dt):
				var k := _n(e, "k")
				for s in [-1.0, 1.0]:
					for i in 5:
						var bl = Spells.shot(b, P + Vector2(s * 14.0, -2.0), PI / 2.0 - s * (0.25 + i * 0.3), 46.0 + i * 5.0, 5, 7 if k % 2 else 5)
						bl.w = s * 0.12
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.7, 72.0, 2, 6)
		"ete1":  # 蝶符「凤蝶的鳞粉」：一只大凤蝶的轮廓慢慢张开，翅膀之间就是路；洒下来的鳞粉从后面追上来
			if Spells.every(e, "a", 1.5, dt):
				var k := _n(e, "k")
				var rot := sin(k * 1.7) * 0.5
				for i in 44:
					var a := TAU * i / 44.0
					var r := _wing(a)
					b.bullets.add(P, Vector2.from_angle(a + rot) * (24.0 + 58.0 * r), 2 if r < 0.75 else 5, 7 if r < 0.75 else (5 if k % 2 else 1))
			if Spells.every(e, "b", 0.24, dt):   # 鳞粉
				for s in [-1.0, 1.0]:
					var bl = b.bullets.add(P + Vector2(s * randf_range(6.0, 40.0), randf_range(-8.0, 8.0)), Vector2(s * randf_range(2.0, 24.0), randf_range(26.0, 40.0)), 0, 7)
					bl.acc = Vector2(-s * 5.0, 9.0)
					bl.maxs = 62.0
			if Spells.every(e, "c", 2.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.36, 78.0, 1, 0)
		"ete2":  # 蝶符「盛夏振翅」：两扇翅膀一开一合，开的时候中间有路，合的时候两边有路
			var flap := sin(t * 1.5)
			if Spells.every(e, "a", 0.13, dt):
				for s in [-1.0, 1.0]:
					var base: float = PI / 2.0 - s * (0.62 + flap * 0.42)
					for i in 3:
						Spells.shot(b, P + Vector2(s * 8.0, 0), base - s * i * 0.42, 66.0 + i * 8.0, 2, [2, 7, 5][i])
			if Spells.every(e, "b", 2.0, dt):
				Spells.jitter(Spells.ring(b, P, 22, 40.0, randf() * TAU, 5, 2), 0.05, 0.05)
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.24, 80.0, 0, 6)
		"ete3":  # 蝶符「细碎鳞粉」：鳞粉一片一片从天上晃下来，亮的那几片会停一停再散开
			if Spells.every(e, "a", 0.3, dt):
				var k := _n(e, "k")
				var x := fposmod(k * 61.8, W - 16.0) + 8.0
				for i in 4:
					var bl = b.bullets.add(Vector2(fposmod(x + i * 9.0, W - 12.0) + 6.0, -4.0 - i * 5.0), Vector2(18.0 if k % 2 else -18.0, 46.0), 0, 5 if k % 2 else 7)
					bl.w = 0.3 if k % 2 else -0.3
			if Spells.every(e, "b", 1.35, dt):
				for i in 3:
					var bl = b.bullets.add(P, Vector2.from_angle(PI / 2.0 + randf_range(-1.1, 1.1)) * randf_range(50.0, 84.0), 5, 3)
					bl.split = randf_range(1.1, 1.6)
					bl.split_n = 9
					bl.split_spread = TAU * 8.0 / 9.0
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 66.0, 5, 5)
		# ---------------------------------------------------------------- 坂田合欢
		"nem0":  # 热身：菜刀左一下右一下
			if Spells.every(e, "a", 0.8, dt):
				var s := 1.0 if _n(e, "k") % 2 else -1.0
				for i in 11:
					var bl = Spells.shot(b, P, PI / 2.0 - s * (1.1 - i * 0.2), 64.0, 3, 6)
					Spells.hold(bl, i * 0.05)
			if Spells.every(e, "b", 1.6, dt):
				Spells.ring(b, P, 16, 42.0, randf() * TAU, 0, 0)
		"nem1":  # 雨符「被囚禁的秋雨」：雨先一排排关在天上，牢门轮流打开；没开的那一格下面可以躲
			if Spells.every(e, "_a", 2.3, dt):
				var k := _n(e, "k")
				var cols := 9
				var cw := W / cols
				var safe := randi() % cols
				var safe2 := (safe + 3 + randi() % 4) % cols
				for c in cols:
					for i in 5:
						var bl = b.bullets.add(Vector2(cw * (c + 0.5) + (3.0 if i % 2 else -3.0), 16.0 + i * 9.0), Vector2(0, 74.0 - i * 4.0), 2, 1 if c % 2 else 5)
						if c == safe or c == safe2:   # 这一格的门没开：原地散掉
							bl.vel = Vector2(0, 0.1)
							bl.col = 6
							bl.life = 1.9
						else:
							Spells.hold(bl, 0.9 + absf(c - cols / 2.0) * 0.1 if k % 2 else 1.4 - absf(c - cols / 2.0) * 0.1)
			if Spells.every(e, "b", 1.15, dt):
				Spells.fan(b, P, Spells.aim(b, P) + randf_range(-0.15, 0.15), 4, 1.0, 58.0, 3, 7)
			if Spells.every(e, "c", 1.9, dt):
				Spells.ring(b, P, 18, 38.0, t * 0.4, 0, 0)
		"nem2":  # 刃符「山姥的菜刀研磨」：一把大菜刀在磨刀石上来回磨，磨一下溅一片火星
			var x := W * 0.5 + sin(t * 1.15) * 62.0
			var y := P.y + 46.0 + absf(cos(t * 1.15)) * 8.0
			var dir := signf(cos(t * 1.15))
			if SpellsTemple._carry(e, b, "cv", _cleaver_pts(), Vector2(x, y), 0.12 * dir, 0, 6, dt) and t > 0.8 and Spells.every(e, "sp", 0.21, dt):
				for i in 3:
					var bl = b.bullets.add(Vector2(x + dir * 24.0, y + 12.0), Vector2(-dir * randf_range(10.0, 74.0), randf_range(-26.0, 30.0)), 0 if i else 2, [7, 0, 7][i])
					bl.acc = Vector2(0, 32.0)
					bl.maxs = 74.0
			if Spells.every(e, "b", 1.25, dt):
				var k := _n(e, "k")
				for i in 14:   # 磨好的小刀
					Spells.shot(b, P, TAU * i / 14.0 + k * 0.21, 56.0, 3, 5)
			if Spells.every(e, "c", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 82.0, 3, 0)
		"nem3":  # 尽符「深山谋杀」：林子里先亮一道刀痕，砍过之后，刀痕上的木屑往两边崩开
			if Spells.every(e, "_a", 1.25, dt):
				var k := _n(e, "k")
				var c := Vector2(clampf(pp.x + randf_range(-46.0, 46.0), 24.0, W - 24.0), clampf(pp.y - randf_range(20.0, 90.0), H * 0.3, H * 0.8))
				var a := (0.5 if k % 2 else -0.5) + randf_range(-0.25, 0.25)
				var d := Vector2.from_angle(a)
				b.bullets.laser(c - d * 90.0, a, 180.0, 5.0, 0.95, 0.22, 0)
				SpellsMid._later(e, 1.05, func():
					for i in 11:
						var q: Vector2 = c + d * (i - 5) * 16.0
						if q.x < 0.0 or q.x > W:
							continue
						for s in [-1.0, 1.0]:
							var bl = b.bullets.add(q, d.rotated(PI / 2.0 * s) * (30.0 + (i % 3) * 7.0), 2 if i % 2 else 0, 2 if i % 2 else 7)
							bl.life = 3.4)
			if Spells.every(e, "b", 0.9, dt):
				Spells.ring(b, P, 14, 50.0, t * 0.8, 3, 6)
		# ---------------------------------------------------------------- 高丽野阿吽
		"aun0":  # 热身：左右两只狛犬一人吼一声
			if Spells.every(e, "a", 0.85, dt):
				var s := 1.0 if _n(e, "k") % 2 else -1.0
				for j in 2:
					Spells.ring(b, P + Vector2(s * 18.0, 4.0), 13, 46.0 + j * 14.0, PI / 2.0 + j * 0.12, 0 if j else 1, 2 if s > 0 else 7)
			if Spells.every(e, "b", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 74.0, 2, 6)
		"aun1":  # 犬符「野犬的散步」：看不见的野犬一路踩过来，脚印先出现，过一会儿散开
			for i in 3:
				if not e.tm.has("dog%d" % i):
					e.tm["dog%d" % i] = {"p": Vector2(W * (0.2 + i * 0.3), 40.0), "a": PI / 2.0, "k": 0}
				var g: Dictionary = e.tm["dog%d" % i]
				if Spells.every(e, "st%d" % i, 0.42 + i * 0.05, dt):
					g.k += 1
					var want: float = (pp + Vector2((i - 1) * 40.0, 0) - g.p).angle() if g.k % 9 < 6 else PI / 2.0 + randf_range(-1.0, 1.0)
					g.a = lerp_angle(g.a, want, 0.4)
					g.p += Vector2.from_angle(g.a) * 21.0
					if g.p.y > H - 30.0 or g.p.x < 4.0 or g.p.x > W - 4.0:
						g.p = Vector2(randf_range(20.0, W - 20.0), 30.0)
						g.a = PI / 2.0
					var q: Vector2 = g.p + Vector2.from_angle(g.a + PI / 2.0) * (6.0 if g.k % 2 else -6.0)
					if q.distance_to(pp) > 26.0:
						for j in 5:
							var bl = b.bullets.add(q + PAW[j].rotated(g.a), Vector2.from_angle(g.a + (j - 2) * 0.9 + (PI if j == 0 else 0.0)) * 34.0, 1 if j == 0 else 0, [7, 2, 0][i])
							Spells.hold(bl, 1.1)
							bl.life = 4.6
			if Spells.every(e, "b", 1.35, dt):
				Spells.ring(b, P, 18, 46.0, randf() * TAU, 2, 6)
		"aun2":  # 陀螺「狛犬旋转」：缩成一团打转，越转越快，然后反过来转
			var ph := fmod(t, 4.4)
			var sgn := 1.0 if int(t / 4.4) % 2 else -1.0
			if ph < 3.6:
				if Spells.every(e, "a", 0.085, dt):
					var a: float = e.tm.get("ang", 0.0) + sgn * (0.16 + ph * 0.075)
					e.tm["ang"] = a
					for i in 3:
						Spells.shot(b, P + Vector2.from_angle(a + TAU * i / 3.0) * 10.0, a + TAU * i / 3.0, 60.0, 0 if i else 2, [7, 2, 6][i])
			elif Spells.every(e, "b", 0.7, dt):
				Spells.ring(b, P, 24, 36.0, randf() * TAU, 1, 2)
			if Spells.every(e, "c", 1.8, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 76.0, 4, 3)
		"aun3":  # 狛符「单人式阿吽的呼吸」：「阿」——弹往外吹；「吽」——又被吸回来，从她身边擦过去散到另一头
			if Spells.every(e, "_a", 2.6, dt):
				var k := _n(e, "k")
				for j in 3:
					var n := 18 + j * 3
					for i in n:
						var a := TAU * i / n + j * 0.17 + k * 0.4
						var bl = Spells.shot(b, P, a, 124.0 - j * 13.0, 1 if j == 0 else 0, [7, 2, 5][j])
						bl.acc = -Vector2.from_angle(a) * 35.0   # 约三秒半后停住往回走；远的能到最下面
						bl.maxs = 124.0
						bl.life = 9.0
			if Spells.every(e, "b", 0.95, dt):
				Spells.fan(b, P, Spells.aim(b, P) + sin(t) * 0.2, 7, 1.5, 64.0, 2, 3)
		# ---------------------------------------------------------------- 丁礼田舞、尔子田里乃
		"mst0":  # 热身：两个人轮流转圈，竹叶和茗荷交错着飞
			if Spells.every(e, "a", 0.46, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				for i in 9:
					var bl = Spells.shot(b, P + Vector2(s * 15.0, 0), TAU * i / 9.0 + s * k * 0.19, 54.0, 2 if s > 0 else 5, 2 if s > 0 else 3)
					bl.w = s * 0.14
			if Spells.every(e, "b", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.45, 76.0, 1, 7)
		"mst1":  # 竹符「Bamboo Spear Dance」：地上先冒出笋尖，竹枪再从下往上刺；上面跟着拍子洒竹叶
			if Spells.every(e, "_a", 1.45, dt):
				var k := _n(e, "k")
				var n := 5
				var off := fposmod(k * 0.38, 1.0)
				for i in n:
					var x := W * (i + off) / n
					var y := H + 4.0
					b.bullets.laser(Vector2(x, y), -PI / 2.0 + (0.1 if k % 2 else -0.1), H * 0.86, 5.0, 1.05, 0.35, 2)
				Spells.ring(b, P, 18, 44.0, k * 0.3, 2, 2)
				Spells.ring(b, P, 12, 34.0, -k * 0.23, 8, 7)
			if Spells.every(e, "b", 0.36, dt):
				var k2 := _n(e, "k2")
				for s in [-1.0, 1.0]:
					var bl = b.bullets.add(P + Vector2(s * 16.0, 0), Vector2.from_angle(PI / 2.0 + s * sin(k2 * 0.4) * 1.2) * 56.0, 5, 3 if s > 0 else 2)
					bl.w = s * 0.18
		"mst2":  # 舞符「Behind Festival」：背后一扇扇门轮着打开，两个人在门里门外跳
			if Spells.every(e, "_door", 0.95, dt):
				var k := _n(e, "k")
				var at := Vector2(4.0 if k % 2 else W - 4.0, H * [0.34, 0.5, 0.66, 0.8][k / 2 % 4])
				SpellsOkina._door(e, b, at, 0.0 if k % 2 else PI, 0.7, 3 if k % 2 else 2)
			SpellsOkina._doors(e, dt, b, func(d):
				var bl = Spells.shot(b, d.at, d.dir + randf_range(-0.34, 0.34), 48.0, 5, d.col)
				bl.life = 5.0)
			if Spells.every(e, "beat", 0.6, dt):
				var k3 := _n(e, "k3")
				if k3 % 4 != 3:   # 咚、咚、咚，停一拍
					for s in [-1.0, 1.0]:
						var q := P + Vector2(s * (22.0 + (k3 % 4) * 14.0), sin(t * 2.0) * 10.0)
						Spells.ring(b, q, 11, 50.0, k3 * 0.25 * s, 0, 3 if s > 0 else 2)
		"mst3":  # 狂舞「天狗怖吓」：天狗的红脸从上面压下来，长鼻子对着人；压到一半炸成碎片
			if Spells.every(e, "_a", 2.5, dt):
				var k := _n(e, "k")
				var c := Vector2(clampf(pp.x + (34.0 if k % 2 else -34.0), 34.0, W - 34.0), 34.0)
				var pts := []
				for i in 16:
					pts.append(Vector2.from_angle(TAU * i / 16.0) * Vector2(24.0, 26.0))
				var face := SpellsTemple._shape(b, c, pts, 0.0, Vector2(0, 66.0), 0.7, 0, 0)
				face += SpellsTemple._shape(b, c, [Vector2(-10, -7), Vector2(10, -7)], 0.0, Vector2(0, 66.0), 0.7, 1, 7)
				face += SpellsTemple._shape(b, c, [Vector2(0, 2), Vector2(0, 11), Vector2(0, 20), Vector2(0, 29), Vector2(0, 38)], 0.0, Vector2(0, 66.0), 0.7, 1, 0)
				for i in face.size():
					face[i].split = 2.3 + (i % 5) * 0.1
					face[i].split_n = 3
					face[i].split_spread = 2.6
			if Spells.every(e, "b", 0.3, dt):
				var k2 := _n(e, "k2")
				for s in [-1.0, 1.0]:
					Spells.shot(b, P + Vector2(s * 16.0, 0), PI / 2.0 + s * (fmod(k2 * 0.23, 1.5) - 0.1), 60.0, 2, 2 if s > 0 else 3)
			if Spells.every(e, "c", 1.2, dt):
				Spells.ring(b, P, 18, 44.0, randf() * TAU, 5, 7)
		# ---------------------------------------------------------------- 摩多罗隐岐奈（后户之国）
		"okb1":  # 「里·吹拂樱花」：樱花开一朵、谢一朵；风从背后吹过来，花瓣就跟着往上飘
			if Spells.every(e, "a", 1.15, dt):
				var k := _n(e, "k")
				var rot := randf() * TAU
				for i in 40:   # 五片花瓣，瓣尖有缺口
					var a := TAU * i / 40.0
					var r := absf(cos(2.5 * a))
					var sp := 26.0 + 40.0 * pow(r, 0.6) - (9.0 if r > 0.97 else 0.0)
					Spells.shot(b, P, a + rot, sp, 0 if r < 0.4 else 2, 3 if k % 2 else 6)
			if Spells.every(e, "wind", 0.27, dt):   # 背后的风：左右两边的风口交替
				var side := 1.0 if int(t / 3.0) % 2 else -1.0
				var bl = b.bullets.add(Vector2(W * 0.5 + side * (W * 0.5 - 4.0), H * randf_range(0.42, 0.95)), Vector2(-side * randf_range(26.0, 46.0), randf_range(-20.0, -6.0)), 5, 3)
				bl.acc = Vector2(0, -5.0)
				bl.maxs = 52.0
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.7, 74.0, 4, 6)
		"okb2":  # 「里·完美夏冰」：烟花一样炸开的弹全部冻住，变白，停一会儿，再朝别的方向化开
			if Spells.every(e, "_a", 3.1, dt):
				_n(e, "k")
				var all := []
				for w in 4:
					for i in 20:
						var bl = Spells.shot(b, P, TAU * i / 20.0 + w * 0.13 + randf_range(-0.08, 0.08), 52.0 + w * 26.0, 0 if w % 2 else 1, [2, 7, 0, 5][w])
						all.append(bl)
				SpellsMid._later(e, 1.05, func():
					for bl in all:
						if bl.dead:
							continue
						bl.vel = Vector2.from_angle(randf() * TAU) * randf_range(26.0, 44.0)
						bl.col = 6
						Spells.hold(bl, 0.95))
			if Spells.every(e, "sun", 0.55, dt):   # 冰化不掉的是太阳
				var k2 := _n(e, "k2")
				for i in 5:
					Spells.shot(b, P, TAU * i / 5.0 + k2 * 0.31, 62.0, 2, 0)
			if Spells.every(e, "c", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 82.0, 1, 5)
		"okb3":  # 「里·疯狂秋风」：一条条风带左右对着吹，落叶在风带里排成行，行和行之间错开
			if Spells.every(e, "a", 0.42, dt):
				var k := _n(e, "k")
				for r in 5:
					if (k + r * 2) % 6 >= 4:   # 每行隔一段就断开
						continue
					var s := 1.0 if r % 2 else -1.0
					var y := H * (0.34 + r * 0.14) + sin(t * 0.7 + r) * 8.0
					var bl = b.bullets.add(Vector2(W * 0.5 - s * (W * 0.5 + 4.0), y), Vector2(s * (44.0 + r * 3.0), 3.0), 5 if k % 2 else 2, [0, 7, 0, 7, 0][r])
					bl.w = 0.05 * s
			if Spells.every(e, "b", 0.95, dt):
				var k2 := _n(e, "k2")
				Spells.ring(b, P, 16, 50.0, k2 * 0.2, 5, 7 if k2 % 2 else 0)
			if Spells.every(e, "c", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.8, 70.0, 2, 6)
		"okb4":  # 「里·极端寒冬」：一片大雪花转着张开，六根枝之间是路；小雪从天上慢慢压下来
			if Spells.every(e, "_a", 1.9, dt):
				var k := _n(e, "k")
				var rot := k * 0.35 + randf_range(-0.1, 0.1)
				var turn := 0.09 if k % 2 else -0.09
				for i in 6:
					var a := rot + TAU * i / 6.0
					for j in 7:
						var bl = Spells.shot(b, P, a, 28.0 + j * 7.0, 2, 5)
						bl.w = turn
					for s in [-1.0, 1.0]:   # 枝杈
						for j in 3:
							var v: Vector2 = Vector2.from_angle(a) * 48.0 + Vector2.from_angle(a + s * PI / 3.0) * (6.0 + j * 6.0)
							var bl2 = b.bullets.add(P, v, 0, 6)
							bl2.w = turn
			if Spells.every(e, "snow", 0.21, dt):
				var bl = b.bullets.add(Vector2(randf_range(4.0, W - 4.0), -4.0), Vector2(randf_range(-10.0, 10.0), randf_range(28.0, 42.0)), 0, 6 if randf() < 0.6 else 1)
				bl.w = randf_range(-0.12, 0.12)
			if Spells.every(e, "c", 1.35, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 78.0, 1, 1)
		"okb5":  # 秘仪「背叛的后方射击」：打过去的弹钻进底下的门，过一会儿从背后射回来；回来之前门会先亮
			if Spells.every(e, "_a", 1.55, dt):
				var k := _n(e, "k")
				var cx := clampf(pp.x, 34.0, W - 34.0)
				for i in 7:   # 从两边绕过去的一排
					var s := 1.0 if i % 2 else -1.0
					var bl = b.bullets.add(P, (Vector2(cx + s * (28.0 + i * 8.0), H) - P).normalized() * 104.0, 3, 4)
					Spells.hold(bl, i * 0.05)
				for i in 3:
					var x := clampf(cx + (i - 1) * 62.0 + (31.0 if k % 2 else 0.0), 10.0, W - 10.0)
					if absf(x - pp.x) < 15.0:
						x = pp.x + (24.0 if x >= pp.x else -24.0)
					SpellsMid._later(e, 1.9, func(): SpellsOkina._door(e, b, Vector2(x, H - 4.0), -PI / 2.0, 0.45, 0))
			SpellsOkina._doors(e, dt, b, func(d): Spells.shot(b, d.at, d.dir + randf_range(-0.1, 0.1), 58.0, 3, d.col))
			if Spells.every(e, "b", 0.8, dt):
				Spells.ring(b, P, 18, 46.0, t * 0.5, 0, 7)
			if Spells.every(e, "c", 2.1, dt):
				Spells.ring(b, P, 12, 32.0, randf() * TAU, 1, 4)
		"okb6":  # 秘仪「无纽带的艺人」：几个看不见的艺人各跳各的，聚光灯照到谁，谁就把手里的东西抛出来
			var idx := int(t / 0.8) % 5
			for i in 5:
				var th := t * (0.6 + i * 0.07) + i * TAU / 5.0
				var c := Vector2(W * 0.5 + cos(th) * (74.0 - i * 5.0), H * 0.24 + sin(th * 2.0) * 34.0)
				var ring := []
				for j in 6:
					ring.append(Vector2.from_angle(TAU * j / 6.0 + t * 2.0) * 7.0)
				if SpellsTemple._carry(e, b, "p%d" % i, ring, c, 0.0, 0, SEASON[i % 4] if i < 4 else 4, dt) and i == idx and t > 1.0:
					if Spells.every(e, "th%d" % i, 0.8, dt):
						b.fx.burst(c, Color(1.0, 0.95, 0.7), 12, 30.0)
						Spells.jitter(Spells.ring(b, c, 18, 48.0, randf() * TAU, [5, 2, 4, 1, 3][i], SEASON[i % 4] if i < 4 else 4), 0.04, 0.06)
						Spells.fan(b, c, Spells.aim(b, c), 3, 0.3, 74.0, 0, 7)
			if Spells.every(e, "b", 1.5, dt):
				Spells.ring(b, P, 20, 38.0, t * 0.3, 1, 6)
		"lwokb":  # 秘仪「摩多罗苦谛」：生、老、病、死四重圈，一重比一重慢；圈上各有一道门，门的位置每次都转
			var half: bool = e.hp < e.max_hp * 0.5
			if Spells.every(e, "_a", 2.3 if half else 2.7, dt):
				var k := _n(e, "k")
				var gap := PI / 2.0 + sin(k * 1.9) * 0.8
				for layer in 4:
					var n := 34 + layer * 3
					var g := gap + (layer - 1.5) * (0.3 if k % 2 else -0.3)
					for i in n:
						var a := TAU * i / n
						if absf(angle_difference(a, g)) < 0.24:
							continue
						Spells.shot(b, P, a, 66.0 - layer * 9.0, [2, 0, 1, 5][layer], SEASON[layer])
			if Spells.every(e, "sp", 0.12, dt):   # 转不完的轮回
				var k2 := _n(e, "k2")
				for m in 2:
					var bl = Spells.shot(b, P, k2 * 0.37 + PI * m, 54.0, 0, 4 if m else 7)
					bl.w = 0.16 if m else -0.16
			if Spells.every(e, "_door", 2.6, dt):
				var k3 := _n(e, "k3")
				SpellsOkina._door(e, b, Vector2(4.0 if k3 % 2 else W - 4.0, H * randf_range(0.5, 0.8)), (0.0 if k3 % 2 else PI) + randf_range(-0.2, 0.2), 0.6, 3)
			SpellsOkina._doors(e, dt, b, func(d): Spells.shot(b, d.at, d.dir + randf_range(-0.15, 0.15), 54.0, 2, d.col))
