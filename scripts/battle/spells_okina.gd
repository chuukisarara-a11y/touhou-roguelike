class_name SpellsOkina
## 终章的另一位 Boss：摩多罗隐岐奈（v0.50）。主题是「背后」和「门」：弹幕会从侧面、下面打开的门里出来，开门之前先亮一会儿。

const IDS := ["okn1", "okn2", "okn3", "okn4", "lwokn"]
const SEASON := [3, 2, 1, 0]   # 春粉、夏绿、冬蓝、秋红：和背后四道气的颜色对应

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	match id:
		"okn1":  # 后符「秘神的后光」：背后的光一道道张开，四种颜色轮着转；光和光之间是路，每次都会挪半格
			if Spells.every(e, "a", 1.5, dt):
				var k: int = _n(e, "k")
				var off: float = e.tm.get("off", 0.0) + PI / 14.0 + randf_range(-0.05, 0.05)
				e.tm["off"] = off
				var turn := 0.07 if k % 2 else -0.07
				for i in 14:
					var a := off + TAU * i / 14.0
					for j in 7:
						var bl = Spells.shot(b, P, a, 34.0 + j * 6.5, 2 if j < 6 else 4, SEASON[(i + k) % 4])
						bl.w = turn
			if Spells.every(e, "b", 2.4, dt):   # 光圈：一整圈大弹慢慢铺到下面
				Spells.ring(b, P, 14, 34.0, randf() * TAU, 1, 6)
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.8, 72.0, 6, 4)
		"okn2":  # 秘仪「弹幕的玉茧」：两根丝绕着她织成茧，织好以后一层层松开，丝线斜着甩出去
			if Spells.every(e, "_a", 2.5, dt):
				var k: int = _n(e, "k")
				for layer in 3:
					var n := 26 + layer * 8
					var s := 1.0 if (layer + k) % 2 else -1.0
					var hole := randi() % n
					for i in n:
						var d := posmod(i - hole, n)
						if d < 4:
							continue
						var a := s * TAU * i / n + k * 0.6
						var dir := Vector2.from_angle(a)
						var bl = b.bullets.add(Vector2(-99, -99), dir.rotated(s * 0.85) * (34.0 + layer * 7.0), 0 if layer % 2 else 2, [6, 5, 3][layer])
						Spells.hold(bl, 1.5 + layer * 0.35 - i * 0.015)
						bl.w = -s * 0.16
						Spells2.lay(e, bl, P + Vector2(dir.x * (24.0 + layer * 9.0), dir.y * (30.0 + layer * 9.0)), 0.02 + i * 0.015)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 0.17, dt):   # 漏出来的两根丝
				for m in 2:
					var th = Spells.shot(b, P, t * (1.15 if m else -1.15) + PI * m, 54.0, 0, 3 if m else 4)
					th.w = 0.1 if m else -0.1
			if Spells.every(e, "c", 2.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.75, 66.0, 5, 3)
				Spells.ring(b, P, 14, 36.0, randf() * TAU, 1, 4)
		"okn3":  # 「背面的暗黑猿乐」：鼓点一响，两侧和背后的门一扇扇打开，弹从门里排着队跳出来；体力过半后门更多
			var half: bool = e.hp < e.max_hp * 0.5
			if Spells.every(e, "_door", 0.8 if half else 1.1, dt):
				var k: int = _n(e, "k")
				var at := Vector2(4.0 if k % 2 else W - 4.0, H * randf_range(0.3, 0.82))
				var dir := 0.0 if k % 2 else PI
				if k % 3 == 2:   # 背后的门开在最下面，躲开自机正下方
					var x := randf_range(16.0, W - 16.0)
					if absf(x - b.player.position.x) < 34.0:
						x = fposmod(x + W / 2.0, W - 32.0) + 16.0
					at = Vector2(x, H - 4.0)
					dir = -PI / 2.0
				_door(e, b, at, dir + randf_range(-0.25, 0.25), 1.0, SEASON[k % 4])
			_doors(e, dt, b, func(d):
				for m in 2:
					var bl = Spells.shot(b, d.at, d.dir + (0.2 if m else -0.2), 50.0, 5, d.col)
					bl.w = 0.24 if m else -0.24)
			if Spells.every(e, "drum", 0.8, dt):   # 鼓：咚、咚、咚咚
				var k2: int = _n(e, "k2")
				var n := 26 if k2 % 4 == 3 else 20
				Spells.ring(b, P, n, 46.0, randf() * TAU, 1 if k2 % 4 == 3 else 0, 0 if k2 % 2 else 6)
			if Spells.every(e, "dance", 0.2, dt):   # 两个伴舞的影子
				for s in [-1.0, 1.0]:
					var q := P + Vector2(s * (34.0 + sin(t * 1.3) * 14.0), 8.0 + cos(t * 2.1) * 12.0)
					Spells.shot(b, q, PI / 2.0 + s * sin(t * 1.7) * 1.15, 62.0, 2, 2 if s > 0 else 3)
		"okn4":  # 秘仪「七星之剑」：天上摆出北斗七星，连成一把剑；剑锋的方向先亮线再砍下来，七颗星随后炸开
			if Spells.every(e, "_a", 3.3, dt):
				var k: int = _n(e, "k")
				var flip := -1.0 if k % 2 else 1.0
				var c := Vector2(W / 2.0 - flip * 26.0, 92.0 + randf_range(-14.0, 14.0))
				var rot := randf_range(-0.25, 0.25)
				var pts := []
				for p in [[-46, -22], [-26, -28], [-8, -20], [10, -10], [16, 12], [46, 16], [50, -10]]:   # 勺柄 3 颗、勺身 4 颗
					pts.append(c + Vector2(p[0] * flip, p[1]).rotated(rot) * 1.25)
				for i in 7:
					var star = b.bullets.add(Vector2(-99, -99), Vector2.from_angle(randf() * TAU) * 48.0, 1, 6)
					star.split = 2.1 + i * 0.12
					star.split_n = 14
					star.split_spread = TAU * 13.0 / 14.0
					Spells.hold(star, 2.0 + i * 0.12)
					Spells2.lay(e, star, pts[i], 0.05 + i * 0.1)
					b.fx.burst(pts[i], Color(1.0, 0.95, 0.7), 6, 12.0)
					if i < 6:
						for j in range(1, 4):
							var ln = b.bullets.add(Vector2(-99, -99), Vector2(0, 40.0 + j * 4.0), 4, 5 if i < 3 else 1)
							Spells.hold(ln, 1.7 + i * 0.1)
							Spells2.lay(e, ln, pts[i].lerp(pts[i + 1], j / 4.0), 0.1 + i * 0.1)
				var aim0: float = (b.player.position - pts[6]).angle()
				for m in 3:   # 三道剑光，中间那道对着自机放出时的位置
					b.bullets.laser(pts[6], aim0 + (m - 1) * 0.55, 700.0, 7.0, 1.4, 0.7, 6 if m == 1 else 5, 0.0)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 0.95, dt):
				Spells.ring(b, P, 18, 42.0, t * 0.6, 2, 4)
			if Spells.every(e, "c", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P) + randf_range(-0.2, 0.2), 4, 0.8, 62.0, 4, 1)
		"lwokn":  # 「Anarchy Bullet Hell」：四扇门绕着她转，四个季节一起倒出来，每个季节的弹各走各的路
			var half: bool = e.hp < e.max_hp * 0.5
			var c4 := []
			for i in 4:
				c4.append(P + Vector2.from_angle(t * 0.7 + TAU * i / 4.0) * Vector2(52.0, 30.0))
			if Spells.every(e, "sp", 0.2, dt):   # 春：花瓣打着旋飘下来
				var pt = Spells.shot(b, c4[0], t * 2.3, 44.0, 5, 3)
				pt.w = 0.5 * sin(t * 1.7)
				var pt2 = Spells.shot(b, c4[0], t * 2.3 + PI, 44.0, 5, 3)
				pt2.w = -0.5 * sin(t * 1.7)
			if Spells.every(e, "su", 1.25, dt):   # 夏：一排火从下面往上烧，留一道口子
				var gap := randf_range(24.0, W - 24.0)
				if randf() < 0.5:
					gap = clampf(b.player.position.x + randf_range(-46.0, 46.0), 20.0, W - 20.0)
				for i in 13:
					var x := 6.0 + i * (W - 12.0) / 12.0
					if absf(x - gap) < 27.0:
						continue
					var fl = b.bullets.add(c4[1], Vector2((x - c4[1].x) * 0.42, 46.0), 1 if i % 3 == 0 else 0, 2)
					fl.maxs = 70.0
			if Spells.every(e, "au", 0.4, dt):   # 秋：落叶一样左右晃着落
				var lf = b.bullets.add(Vector2(randf_range(8.0, W - 8.0), -4.0), Vector2(randf_range(-16.0, 16.0), randf_range(34.0, 48.0)), 6, 0)
				lf.w = randf_range(-0.22, 0.22)
			if Spells.every(e, "wi", 1.7 if half else 2.1, dt):   # 冬：雪停在半空，再一起落下
				for bl in Spells.ring(b, c4[2], 20 if half else 16, 40.0, randf() * TAU, 4, 5):
					bl.split = 1.9
					bl.split_n = 2
					bl.split_spread = 0.5
			if Spells.every(e, "_door", 2.3 if half else 3.0, dt):
				var k: int = _n(e, "k")
				_door(e, b, Vector2(4.0 if k % 2 else W - 4.0, H * randf_range(0.45, 0.8)), (0.0 if k % 2 else PI) + randf_range(-0.2, 0.2), 0.8, 4)
			_doors(e, dt, b, func(d): Spells.shot(b, d.at, d.dir + randf_range(-0.12, 0.12), 56.0, 2, d.col))

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

## 开一扇门：先亮 0.8 秒，再放 dur 秒的弹
static func _door(e, b, at: Vector2, dir: float, dur: float, col: int) -> void:
	if not e.tm.has("doors"):
		e.tm["doors"] = []
	e.tm["doors"].append({"at": at, "dir": dir, "t": 0.0, "dur": dur, "col": col, "s": 0.0})
	b.fx.burst(at, BulletLayer.COLORS[col], 14, 26.0)

static func _doors(e, dt: float, b, fire: Callable) -> void:
	if not e.tm.has("doors"):
		return
	for d in e.tm["doors"]:
		d.t += dt
		if d.t < 0.8:   # 门框亮起来
			if fmod(d.t, 0.05) < dt:
				var side := Vector2.from_angle(d.dir + PI / 2.0)
				b.fx.spark(d.at + side * randf_range(-12.0, 12.0), BulletLayer.COLORS[d.col])
		else:
			d.s -= dt
			if d.s <= 0.0:
				d.s = 0.2
				fire.call(d)
	e.tm["doors"] = e.tm["doors"].filter(func(d): return d.t < 0.8 + d.dur)
