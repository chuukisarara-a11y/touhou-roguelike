class_name SpellsTrial
## 弹幕试炼的题目（v0.48，两个童子是 v0.51）。写法和 spells_ex.gd 一样。被弹不扣心，所以可以比同一章的精英再密一点。

const IDS := ["tr_aya", "tr_seija", "tr_mystia", "tr_youmu", "tr_nitori", "tr_suika", "tr_nazrin", "tr_tewi", "tr_mai", "tr_satono", "tr_eternity", "tr_murasa", "tr_kyouko", "tr_aunn", "tr_kisume", "tr_yuuka", "tr_futo", "tr_miko", "tr_yuuma", "tr_chimata"]

static func _n(e, key: String) -> int:
	var v: int = e.tm.get(key, -1) + 1
	e.tm[key] = v
	return v

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	match id:
		"tr_aya":  # 贴近取材：风向来回变，树叶成片地斜着刮过去，贴着叶子的边缘走
			var wind := sin(t * 0.9)
			if Spells.every(e, "a", 0.07, dt):
				var bl = b.bullets.add(Vector2(randf_range(-30, W + 30), -4.0), Vector2(wind * 46.0 + randf_range(-6, 6), randf_range(46, 62)), 2, [3, 0, 4][randi() % 3])
				bl.w = wind * 0.12
			if Spells.every(e, "b", 1.5, dt):   # 天狗的扇子：一把扇面，中间空一条缝
				var a := Spells.aim(b, P)
				for i in 13:
					if absi(i - 6) > 0:
						for j in 2:
							Spells.shot(b, P, a + (i - 6) * 0.17, 78.0 + j * 9.0, 6 if j else 2, 6)
			if Spells.every(e, "c", 0.13, dt):
				Spells.shot(b, P, t * 2.6, 54.0, 0, 3)
		"tr_seija":  # 里外颠倒：弹圈张开之后掉头往回收；下半场子弹从屏幕底下往上升
			if Spells.every(e, "a", 0.95, dt):
				var k: int = _n(e, "k")
				for bl in Spells.ring(b, P, 20, 74.0, randf() * TAU, 6 if k % 2 else 0, 0 if k % 2 else 5):
					if bl == null:
						continue
					e.tm.get_or_add("flip", []).append([bl, 1.7])
			for f in e.tm.get("flip", []):
				f[1] -= dt
				if f[1] <= 0.0 and not f[0].dead:
					f[0].vel = -f[0].vel.rotated(0.45) * 0.85
					f[0].col = 6
			e.tm["flip"] = e.tm.get("flip", []).filter(func(f): return f[1] > 0.0)
			if t > 5.0 and Spells.every(e, "b", 0.34, dt):   # 从底下升起来的，避开自机正下方
				var x := randf_range(6, W - 6)
				if absf(x - pp.x) > 20.0 or pp.y < H - 90.0:
					b.bullets.add(Vector2(x, H + 4.0), Vector2(randf_range(-6, 6), -randf_range(34, 46)), 1 if randf() < 0.3 else 2, 5)
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 80.0, 6, 0)
		"tr_mystia":  # 夜盲：只看得见身边一圈，慢慢飘下来的歌声要早点让开
			if Spells.every(e, "a", 1.15, dt):
				Spells.ring(b, P, 18, 42.0, randf() * TAU, 5, 0)
			if Spells.every(e, "b", 0.26, dt):
				var bl = b.bullets.add(Vector2(randf_range(4, W - 4), -4.0), Vector2(randf_range(-8, 8), randf_range(36, 48)), 1 if randf() < 0.25 else 0, 6 if randf() < 0.5 else 0)
				bl.w = randf_range(-0.12, 0.12)
			if Spells.every(e, "c", 2.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 1.0, 52.0, 5, 4)
		"tr_youmu":  # 六道的斩痕：先出现刀光，再沿着刀痕散开一排花瓣
			if Spells.every(e, "_a", 1.0, dt):
				var k: int = _n(e, "k")
				var a := (0.55 if k % 2 else -0.55) + randf_range(-0.2, 0.2)
				var u := Vector2.from_angle(a)
				var side := u.orthogonal()
				var c := pp + side * (26.0 if randf() < 0.5 else -26.0)
				b.bullets.laser(c - u * 260.0, a, 520.0, 4.0, 0.75, 0.16, 5)
				for i in 34:
					var q := c + u * (i - 16.5) * 12.0
					if q.x < 2.0 or q.x > W - 2.0 or q.y < 26.0 or q.y > H - 4.0:
						continue
					for s in [-1.0, 1.0]:
						var bl = b.bullets.add(Vector2(-9, -9), side * s * 34.0 + u * 8.0, 2, 1 if s > 0 else 6)
						Spells.hold(bl, 0.35)
						Spells2.lay(e, bl, q, 0.85)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "b", 0.12, dt):
				for s in [-1.0, 1.0]:
					for j in 2:
						Spells.shot(b, P, PI / 2.0 + s * (0.15 + fmod(t * 0.9 + j * 0.6, 1.2)), 66.0, 3, 1)
		"tr_nitori":  # 放水试验：几根水柱同时冲下来，水花四溅。看好预警线，挤进空的那一列
			if Spells.every(e, "_a", 2.5, dt):
				var free := clampi(int(pp.x / 25.0) + [-2, -1, 1, 2][randi() % 4], 0, 7)
				var free2 := (free + 4) % 8
				for i in 8:
					if i == free or i == free2:
						continue
					b.bullets.laser(Vector2(12.5 + i * 25.0, 0), PI / 2.0, 520.0, 12.0, 1.4, 0.4, 5)
			if Spells.every(e, "_b", 2.5, dt):
				for i in 7:
					var bl = b.bullets.add(Vector2(12 + i * 29.0, -4.0), Vector2(randf_range(-14, 14), randf_range(40, 66)), 0, 1)
					bl.w = randf_range(-0.2, 0.2)
			if Spells.every(e, "c", 1.35, dt):
				Spells.ring(b, P, 16, 58.0, randf() * TAU, 0, 5)
			if Spells.every(e, "d", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.3, 74.0, 1, 1)
		"tr_suika":  # 萃聚：大酒泡慢慢飘，小弹朝它们聚拢又散开
			if Spells.every(e, "a", 1.35, dt):
				Spells.ring(b, P, 11, 34.0, randf() * TAU, 1, 0)
			if Spells.every(e, "_b", 0.7, dt):
				var c := Vector2(randf_range(36, W - 36), H * randf_range(0.36, 0.8))
				var n := 14
				for i in n:
					var u := Vector2.from_angle(TAU * i / n)
					var q := c + u * 46.0
					if q.distance_to(pp) < 26.0 or q.x < 2.0 or q.x > W - 2.0 or q.y > H - 4.0:
						continue
					var bl = b.bullets.add(Vector2(-9, -9), -u.rotated(0.18) * 40.0, 0, 3)
					Spells.hold(bl, 0.8)
					Spells2.lay(e, bl, q, 0.02 + i * 0.015)
			Spells2.lay_tick(e, dt)
			if Spells.every(e, "c", 0.12, dt):
				for k in 3:
					Spells.shot(b, P, t * 1.1 + k * TAU / 3.0, 64.0, 2, 6)
		"tr_nazrin":  # 探宝摆：两根探宝棒左右摆动，金块从弹幕里漏下来
			if Spells.every(e, "a", 0.13, dt):
				for s in [-1.0, 1.0]:
					var a: float = PI / 2.0 + s * (0.28 + 0.5 * absf(sin(t * 0.8)))
					Spells.shot(b, P + Vector2(s * 12.0, 0), a, 92.0, 2, 4)
					Spells.shot(b, P + Vector2(s * 12.0, 0), a + s * 0.55, 74.0, 0, 3)
			if Spells.every(e, "b", 2.0, dt):
				Spells.ring(b, P, 13, 46.0, randf() * TAU, 6, 2)
			if Spells.every(e, "c", 1.8, dt):
				Spells.shot(b, P, Spells.aim(b, P), 82.0, 1, 4)
		"tr_mai":  # 踩着拍子：所有的弹一起停、一起走，停的时候找好下一步的位置
			var beat := fmod(t, 1.5)
			var go := beat < 0.85
			if go != e.tm.get("go", true):
				e.tm["go"] = go
				for bl: BulletLayer.Bullet in b.bullets.list:
					if go and bl.hold != Vector2.ZERO:
						bl.vel = bl.hold
						bl.hold = Vector2.ZERO
					elif not go and bl.hold == Vector2.ZERO:
						bl.hold = bl.vel
						bl.vel = Vector2.ZERO
				Au.sfx("select" if go else "click", -9.0)
			if go:
				if Spells.every(e, "a", 0.42, dt):
					var k: int = _n(e, "k")
					Spells.ring(b, P, 11, 84.0, k * 0.21 + t * 0.3, 2 if k % 2 else 0, 2 if k % 2 else 6)
				if Spells.every(e, "b", 0.16, dt):   # 竹叶从上面一片片落
					Spells.shot(b, Vector2(fposmod(t * 137.0, W), -4.0), PI / 2.0 + randf_range(-0.25, 0.25), 84.0, 2, 2)
				if Spells.every(e, "c", 1.7, dt):
					Spells.fan(b, P, Spells.aim(b, P), 4, 0.8, 96.0, 6, 3)
		"tr_satono":  # 背后的掌声：两侧和背后的门轮流打开，弹从身后擦过去；门框先亮再出弹
			if Spells.every(e, "_door", 0.95, dt):
				var k: int = _n(e, "k")
				var x := clampf(pp.x + (-1.0 if k % 2 else 1.0) * randf_range(30.0, 58.0), 14.0, W - 14.0)
				if k % 3 == 2:
					SpellsOkina._door(e, b, Vector2(4.0 if k % 2 else W - 4.0, clampf(pp.y + randf_range(-60.0, 40.0), H * 0.3, H - 20.0)), 0.0 if k % 2 else PI, 0.9, 5)
				else:
					SpellsOkina._door(e, b, Vector2(x, H - 4.0), -PI / 2.0, 0.9, 3 if k % 2 else 0)
			SpellsOkina._doors(e, dt, b, func(d):
				for m in 3:
					Spells.shot(b, d.at, d.dir + (m - 1) * 0.16, 58.0, 5 if m == 1 else 2, d.col))
			if Spells.every(e, "b", 0.16, dt):
				for m in 2:
					Spells.shot(b, P, t * (1.3 if m else -1.3) + PI * m, 54.0, 0, 3 if m else 6)
			if Spells.every(e, "c", 1.8, dt):
				Spells.ring(b, P, 14, 46.0, randf() * TAU, 1, 3)
		"tr_tewi":  # 兔子的运气：弹跳的兔子和四叶草一起撒下来
			if Spells.every(e, "a", 0.3, dt):
				var s := -1.0 if randf() < 0.5 else 1.0
				var bl = b.bullets.add(P, Vector2(s * randf_range(30, 70), randf_range(38, 60)), 1 if randf() < 0.3 else 0, [0, 6, 2][randi() % 3])
				bl.bounce = 2
			if Spells.every(e, "b", 1.25, dt):
				Spells.ring(b, P, 18, 52.0, randf() * TAU, 5, 2 if _n(e, "k") % 2 else 0)
			if Spells.every(e, "c", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 4, 0.8, 76.0, 0, 6)
		"tr_eternity":  # 追着蝴蝶：四色的蝴蝶一圈圈散开，鳞粉斜着飘下来
			if Spells.every(e, "a", 1.0, dt):
				var k: int = _n(e, "k")
				for bl in Spells.ring(b, P, 15, 50.0, randf() * TAU, 5, [2, 7, 0, 5][k % 4]):
					if bl != null:
						bl.w = 0.22 if k % 2 else -0.22
			if Spells.every(e, "b", 0.24, dt):
				var bl = b.bullets.add(Vector2(randf_range(-10, W + 10), -4.0), Vector2(sin(t * 0.8) * 26.0, randf_range(38, 54)), 2, [2, 7, 0, 5][randi() % 4])
				bl.w = randf_range(-0.12, 0.12)
			if Spells.every(e, "c", 2.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 66.0, 5, 6)
		"tr_murasa":  # 水底的气泡：水流从两边涌过来，中间的漩涡慢慢转，偶尔落一只锚
			if Spells.every(e, "a", 0.33, dt):
				var s := -1.0 if randf() < 0.5 else 1.0
				var bl = b.bullets.add(Vector2(-4.0 if s > 0.0 else W + 4.0, randf_range(H * 0.25, H * 0.95)), Vector2(s * randf_range(30, 44), randf_range(-10, 12)), 2, 1)
				bl.w = -s * 0.06
			if Spells.every(e, "b", 0.13, dt):
				for m in 2:
					Spells.shot(b, P, t * 0.9 + PI * m, 52.0, 0, 5)
			if Spells.every(e, "_c", 3.2, dt):   # 锚：先亮线，再砸下来
				var x := clampf(pp.x + randf_range(-34.0, 34.0), 14.0, W - 14.0)
				b.bullets.laser(Vector2(x, 0), PI / 2.0, 520.0, 15.0, 1.2, 0.35, 1)
				Au.sfx("water", -10.0)
		"tr_kyouko":  # 回声：喊出去的每一圈，过一会儿从山那边再传回来（从底下和两侧，慢一点、疏一点）
			if Spells.every(e, "a", 1.5, dt):
				Spells.ring(b, P, 20, 70.0, randf() * TAU, 6, 2)
				e.tm.get_or_add("echo", []).append(1.7)
				Au.sfx("bell", -14.0, 0.0, 2.4)
			var es: Array = e.tm.get("echo", [])
			for i in es.size():
				es[i] -= dt
				if es[i] <= 0.0:
					var c := Vector2([W * 0.12, W * 0.88, W * 0.5][_n(e, "ek") % 3], H - 6.0)
					if c.distance_to(pp) < 60.0:   # 自机就在旁边：换到上面去喊
						c.y = H * 0.3
					for bl in Spells.ring(b, c, 14, 50.0, randf() * TAU, 6, 5):
						Spells.hold(bl, 0.8)
					Au.sfx("bell", -20.0, 0.0, 2.8)
			e.tm["echo"] = es.filter(func(x): return x > 0.0)
			if Spells.every(e, "b", 0.4, dt):
				b.bullets.add(Vector2(randf_range(4, W - 4), -4.0), Vector2(randf_range(-6, 6), randf_range(44, 58)), 0, 7)
			if Spells.every(e, "c", 2.1, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.35, 84.0, 1, 2)
		"tr_aunn":  # 一呼一吸：弹往外走 1.5 秒，停一下，往回收 0.7 秒，再停一下。停的那一下就是换气的信号
			var c := fmod(t, 2.8)
			var ph := 0 if c < 1.5 else 1 if c < 1.8 else 2 if c < 2.5 else 3
			if ph != e.tm.get("ph", 0):
				e.tm["ph"] = ph
				for bl: BulletLayer.Bullet in b.bullets.list:
					if bl.dead:
						continue
					if ph % 2 == 1:   # 停：记下接下来要走的方向（反过来）
						bl.hold = -bl.vel
						bl.vel = Vector2.ZERO
					elif bl.hold != Vector2.ZERO:
						bl.vel = bl.hold
						bl.hold = Vector2.ZERO
				if ph % 2 == 0:
					Au.sfx("select" if ph == 0 else "click", -9.0)
			if ph == 0:
				if Spells.every(e, "a", 0.5, dt):
					var k: int = _n(e, "k")
					Spells.ring(b, P, 18, 62.0, k * 0.17, 6 if k % 2 else 0, 0 if k % 2 else 2)
				if Spells.every(e, "b", 0.12, dt):
					for m in 2:
						Spells.shot(b, P, PI / 2.0 + sin(t * 1.4 + PI * m) * 0.9, 68.0, 2, 3)
				if Spells.every(e, "c", 2.6, dt):
					Spells.fan(b, P, Spells.aim(b, P), 4, 1.0, 66.0, 1, 6)
		"tr_kisume":  # 钓瓶落：桶一只只砸下来，落到一半炸开；鬼火从缝里漏下来
			if Spells.every(e, "a", 0.8, dt):
				var bl = b.bullets.add(Vector2(clampf(pp.x + randf_range(-70, 70), 8, W - 8), -6.0), Vector2(0, 70.0), 1, 2)
				bl.split = randf_range(1.6, 2.3)
				bl.split_n = 8
				bl.split_spread = TAU
			if Spells.every(e, "b", 1.5, dt):
				Spells.ring(b, P, 15, 48.0, randf() * TAU, 0, 1)
			if Spells.every(e, "c", 0.3, dt):
				Spells.shot(b, P, PI / 2.0 + sin(t * 1.7) * 1.0, 62.0, 2, 5)
		"tr_yuuka":  # 花开：场上先冒出花苞（不会伤人），一朵一朵开成三层花瓣，贴着花瓣的缝擦过去
			for x in e.tm.get("bud", []):
				x[1] -= dt
				if x[1] <= 0.0:
					var o: float = randf() * TAU
					for j in 3:
						Spells.ring(b, x[0], 9, 30.0 + j * 11.0, o + j * TAU / 18.0, 5 if j == 1 else 2, x[2])
					Au.sfx("power", -14.0, 0.05, 0.8)
			e.tm["bud"] = e.tm.get("bud", []).filter(func(x): return x[1] > 0.0)
			if Spells.every(e, "a", 0.85, dt):
				var k: int = _n(e, "k")
				var q := Vector2(randf_range(24.0, W - 24.0), randf_range(H * 0.2, H * 0.52))
				if q.distance_to(pp) < 64.0:
					q.y = maxf(30.0, pp.y - 80.0)
				e.tm.get_or_add("bud", []).append([q, 0.8, [4, 7, 0, 5][k % 4]])
				for i in 6:   # 花苞：停在原地的一小圈，开花时一起消失
					var bl = b.bullets.add(q + Vector2.from_angle(TAU * i / 6.0) * 5.0, Vector2.ZERO, 0, 3)
					bl.life = 0.8
			if Spells.every(e, "b", 2.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 60.0, 1, 7)
		"tr_futo":  # 抛盘子：大盘子斜着抛下来，半路碎成一圈瓷片；要接的那些夹在里面
			if Spells.every(e, "a", 0.75, dt):
				var k: int = _n(e, "k")
				var fx := 10.0 if k % 2 == 0 else W - 10.0
				var bl = b.bullets.add(Vector2(fx, 16.0), Vector2((1.0 if k % 2 == 0 else -1.0) * randf_range(24, 64), randf_range(30, 50)), 1, 6)
				bl.acc = Vector2(0, 26.0)
				bl.split = randf_range(1.3, 2.2)
				bl.split_n = 9
				bl.split_spread = TAU
			if Spells.every(e, "b", 1.3, dt):
				Spells.ring(b, P, 16, 52.0, randf() * TAU, 3, 1)
			if Spells.every(e, "c", 0.28, dt):
				Spells.shot(b, P, PI / 2.0 + sin(t * 1.3) * 1.1, 60.0, 2, 0)
		"tr_miko":  # 十个人的话：战场分成十道，每一拍有几道先亮线再落光；空着的那几道就是没人说话的地方
			if Spells.every(e, "a", 1.55, dt):
				var lane := W / 10.0
				var me := clampi(int(pp.x / lane), 0, 9)
				var free := [me + (1 if randf() < 0.5 else -1) * (1 + randi() % 2)]   # 空的一定在附近，走一两步就到
				if free[0] < 1 or free[0] > 8:
					free[0] = 2 if me < 5 else 7
				free.append(free[0] + (1 if randf() < 0.5 else -1))
				free.append((free[0] + 4 + randi() % 3) % 10)
				for i in 10:
					if not free.has(i) and (i == me or randf() < 0.72):
						b.bullets.laser(Vector2(lane * (i + 0.5), 0), PI / 2.0, 520.0, lane * 0.62, 1.05, 0.3, 7 if i % 2 else 5)
				Au.sfx("bell", -16.0, 0.0, 1.7)
			if Spells.every(e, "b", 1.55, dt):
				Spells.ring(b, P, 14, 50.0, randf() * TAU, 6, 4)
			if Spells.every(e, "c", 0.5, dt):
				b.bullets.add(Vector2(randf_range(4, W - 4), -4.0), Vector2(0, randf_range(44, 56)), 0, 7)
		"tr_yuuma":  # 开饭：场边的弹全被吸向她的勺子，从你身后往上流；她打嗝的时候又吐出来一圈
			if Spells.every(e, "a", 0.13, dt):
				var q := Vector2(randf_range(2, W - 2), H + 4.0)
				var sd := randi() % 4
				if sd == 0:
					q = Vector2(-4.0, randf_range(H * 0.5, H - 20.0))
				elif sd == 1:
					q = Vector2(W + 4.0, randf_range(H * 0.5, H - 20.0))
				if q.distance_to(pp) > 42.0:
					var bl = b.bullets.add(q, (P - q).normalized() * randf_range(40, 54), [2, 0, 2][randi() % 3], [0, 4, 7][randi() % 3])
					bl.life = maxf(0.5, (q.distance_to(P) - 14.0) / bl.vel.length())
			if Spells.every(e, "b", 2.4, dt):
				for j in 2:
					Spells.ring(b, P, 16, 56.0 + j * 14.0, randf() * TAU, 1 if j else 0, 0)
				Au.sfx("smoke", -12.0, 0.0, 0.6)
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 74.0, 3, 5)
		"tr_chimata":  # 月虹的市场：七种颜色的牌，每种颜色一条弯弯的虹，虹和虹之间是走道
			if Spells.every(e, "a", 0.2, dt):
				var k: int = _n(e, "k")
				for i in 7:
					var a := PI / 2.0 + (i - 3) * 0.42 + sin(t * 0.8) * 0.5
					if (k / 7 + i) % 3 != 0:   # 轮流收摊：总有两条虹断开
						var bl = Spells.shot(b, P, a, 58.0, 6, [0, 7, 3, 6, 1, 5, 4][i])
						if bl != null:
							bl.w = 0.22 * cos(t * 0.5)
			if Spells.every(e, "b", 2.0, dt):
				Spells.ring(b, P, 18, 46.0, randf() * TAU, 0, 7)
			if Spells.every(e, "c", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.4, 76.0, 1, 5)
