class_name SpellsMid
## 道中乱入（v0.62，v0.86 扩充）：一场普通战斗打到最后，偶尔会有人路过，放一张符卡就走。名单和台词在 mids.gd。

const IDS := ["lily1", "shi1", "shi2", "min1", "min2", "kyo1", "kyo2", "yam1", "yam2", "par1", "par2",
	"kok1", "kok2", "seg1", "seg2", "rai1", "rai2", "ten1", "ten2",
	"shi3", "min3", "kyo3", "yam3", "par3", "kok3", "seg3", "rai3", "ten3",
	"sja1", "sja2", "shm1", "shm2", "mke1", "mke2", "sky1", "sky2", "mgm1", "mgm2"]   # 第二、三行在 spells_mid2.gd

static func _n(e, key: String) -> int:
	var k: int = e.tm.get(key, 0)
	e.tm[key] = k + 1
	return k

## 过一会儿再做：[还剩几秒, 要做的事]
static func _later(e, sec: float, f: Callable) -> void:
	e.tm.get_or_add("later", []).append([sec, f])

static func _tick_later(e, dt: float) -> void:
	var due := []
	for x in e.tm.get("later", []):
		x[0] -= dt
		if x[0] <= 0.0:
			due.append(x)
	for x in due:
		e.tm["later"].erase(x)
		x[1].call()

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	var H: float = b.field_h
	var pp: Vector2 = b.player.position
	_tick_later(e, dt)
	if SpellsMid2.IDS.has(id):
		SpellsMid2.run(e, id, dt, b)
		return
	match id:
		# ---------------------------------------------------------------- 莉莉霍瓦特
		"lily1":  # 春符「惊喜之春」：花瓣一直往外撒，每隔一会儿「惊喜」一下，炸开一大团，飞出去又慢下来
			if Spells.every(e, "a", 0.16, dt):
				for i in 4:
					var bl = Spells.shot(b, P, t * 1.1 + TAU * i / 4.0, 62.0, 2, [3, 6][i % 2])
					bl.w = 0.35
			if Spells.every(e, "_b", 2.4, dt):
				b.fx.burst(P, Color(1.0, 0.7, 0.85), 18, 40.0)
				for i in 34:
					var bl = Spells.shot(b, P, TAU * i / 34.0 + randf_range(-0.08, 0.08), randf_range(80.0, 150.0), 5 if i % 3 == 0 else 2, [0, 3, 6, 7][i % 4])
					bl.drag = 0.8
					bl.acc = Vector2(0, 14.0)
					bl.maxs = 150.0
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 68.0, 0, 0)
		# ---------------------------------------------------------------- 秋静叶
		"shi1":  # 叶符「纷乱的落叶」：落叶从上面飘下来，左一下右一下
			if Spells.every(e, "a", 0.17, dt):
				var s := 1.0 if randf() < 0.5 else -1.0
				var bl = b.bullets.add(Vector2(randf_range(4.0, W - 4.0), -4.0), Vector2(s * 26.0, 46.0), 2, [0, 7, 0, 3][_n(e, "k") % 4])
				bl.w = s * 0.55
				_sway(e, bl, s)
			if Spells.every(e, "leaf", 2.2, dt):   # 一整片大叶子，叶脉在中间，跟着一起左右飘
				var s := 1.0 if _n(e, "lf") % 2 else -1.0
				var c := Vector2(randf_range(26.0, W - 26.0), 20.0)
				for i in 17:
					var u := i / 16.0 * TAU
					var q := Vector2(sin(u) * 12.0 * (0.55 + 0.45 * absf(sin(u * 0.5))), -cos(u) * 17.0)
					var bl = b.bullets.add(c + q.rotated(s * 0.35), Vector2(s * 22.0, 40.0), 0, 0)
					bl.w = s * 0.55
					_sway(e, bl, s)
				for j in 4:
					var bl = b.bullets.add(c + Vector2(0, -8.0 + j * 10.0).rotated(s * 0.35), Vector2(s * 22.0, 40.0), 0, 7)
					bl.w = s * 0.55
					_sway(e, bl, s)
			if Spells.every(e, "b", 1.5, dt):
				for bl in Spells.ring(b, P, 20, 48.0, randf() * TAU, 8, 7):
					bl.w = 0.4 if _n(e, "r") % 2 else -0.4
			if Spells.every(e, "c", 2.0, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.6, 66.0, 0, 0)
			_tick_sway(e, dt)
		"shi2":  # 枯道「遗失的叶堆」：落叶在路上积成两堆，一阵风吹来，一起刮走；两堆之间留着一条路
			if Spells.every(e, "_a", 2.5, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				var gap := clampf(pp.x + randf_range(-46.0, 46.0), 40.0, W - 40.0)
				var y: float = H * [0.42, 0.34, 0.5][k % 3]
				for i in 30:
					var x := randf_range(4.0, W - 4.0)
					if absf(x - gap) < 24.0:
						continue
					var bl = b.bullets.add(Vector2(x, y + randf_range(-13.0, 13.0)), Vector2(s * randf_range(4.0, 20.0), randf_range(44.0, 64.0)), 2, [0, 7, 0, 3][i % 4])
					Spells.hold(bl, 1.1 + absf(x - gap) * 0.003)
			if Spells.every(e, "b", 0.85, dt):
				Spells.ring(b, P, 20, 50.0, t * 0.6, 8, 7)
		# ---------------------------------------------------------------- 秋穰子
		"min1":  # 秋符「无常秋日与少女的心」：一圈札弹走到半路改了主意，拐向另一边；下一圈又反过来
			if Spells.every(e, "a", 0.62, dt):
				var k := _n(e, "k")
				var s := 1.0 if k % 2 else -1.0
				for bl in Spells.ring(b, P, 20, 66.0, k * 0.11, 6, 0 if k % 2 else 1):
					_later(e, 0.9, func(): if not bl.dead: bl.vel = bl.vel.rotated(s * 1.5) * 0.85)
			if Spells.every(e, "c", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.4, 72.0, 1, 7)
		"min2":  # 丰收「谷物神的允诺」：金色的稻穗一根根垂下来，谷粒从穗上往两边掉
			if Spells.every(e, "_a", 1.9, dt):
				var k := _n(e, "k")
				var off := randf_range(0.0, 20.0)
				for i in 4:
					var x := 14.0 + off + i * 50.0 + (25.0 if k % 2 else 0.0)
					if x > W - 6.0:
						x -= W - 8.0
					b.bullets.laser(Vector2(x, 0), PI / 2.0, H + 20.0, 3.0, 0.9, 0.55, 2)
					for j in 7:   # 激光亮起来的同时，穗上的谷粒散开
						var bl = b.bullets.add(Vector2(x, 30.0 + j * 26.0), Vector2((1.0 if j % 2 else -1.0) * 15.0, 40.0), 2, 7)
						Spells.hold(bl, 1.0 + j * 0.04)
			if Spells.every(e, "b", 1.1, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 1.2, 60.0, 0, 7)
		# ---------------------------------------------------------------- 幽谷响子
		"kyo1":  # 响符「山谷回音」：声波碰到两边的山壁会弹回来
			if Spells.every(e, "a", 0.95, dt):
				var k := _n(e, "k")
				for bl in Spells.ring(b, P, 24, 58.0, k * 0.17, 0, [5, 2][k % 2]):
					bl.bounce = 1
			if Spells.every(e, "b", 1.7, dt):   # 大声的那一下
				for i in 3:
					for bl in Spells.fan(b, P, Spells.aim(b, P), 5, 0.9, 52.0 + i * 11.0, 1 if i == 2 else 0, 7):
						bl.bounce = 1
		"kyo2":  # 大声「激动呀呼」：朝你喊一嗓子，左右两边的山随后各还一声
			if Spells.every(e, "_a", 2.3, dt):
				var a := Spells.aim(b, P)
				for i in 5:
					Spells.fan(b, P, a, 5 + i, 0.5 + i * 0.16, 92.0 - i * 9.0, 0, [0, 7][i % 2])
				Au.sfx("bell", -14.0, 0.0, 2.4)
				for k in 2:
					var o := Vector2(-2.0 if k == 0 else W + 2.0, H * 0.3)
					_later(e, 0.8 + k * 0.45, func():
						for r in 2:
							for i in 13:
								b.bullets.add(o, Vector2.from_angle((0.0 if k == 0 else PI) - 1.3 + 2.6 * i / 12.0 + r * 0.1) * (56.0 - r * 12.0), 0, 5 if k == 0 else 2))
			if Spells.every(e, "b", 0.8, dt):
				Spells.ring(b, P, 12, 46.0, t * 0.9, 2, 3)
		# ---------------------------------------------------------------- 黑谷山女
		"yam1":  # 罠符「捕捉之网」：一张八角形的网越张越大，网眼跟着变大；一张正着、一张斜着
			if Spells.every(e, "spi", 2.9, dt):   # 一只吊着线的大蜘蛛
				Spells.stamp(b, Vector2(randf_range(38.0, W - 38.0), P.y + 4.0), ["...6...", "...6...", "4.444.4", ".44444.", "4440444", ".44444.", "4.444.4"], Vector2(randf_range(-9.0, 9.0), 38.0), 6.0, 0.4)
			if Spells.every(e, "a", 1.15, dt):
				var k := _n(e, "k")
				var off := k * PI / 8.0
				for s in 8:
					var p0 := Vector2.from_angle(off + TAU * s / 8.0)
					var p1 := Vector2.from_angle(off + TAU * (s + 1) / 8.0)
					for i in 4:
						b.bullets.add(P, p0.lerp(p1, i / 4.0) * 56.0, 0, [6, 7][k % 2])
					Spells.shot(b, P, off + TAU * s / 8.0, 45.0, 1, 7 if k % 2 else 0)   # 网结
			if Spells.every(e, "b", 0.24, dt):   # 蛛丝：从她两手垂下来，左右摆
				for m in [-1.0, 1.0]:
					Spells.shot(b, P + Vector2(m * 14.0, 4.0), PI / 2.0 - m * (0.55 + 0.45 * sin(t * 1.3)), 78.0, 2, 6)
			if Spells.every(e, "c", 2.2, dt):
				Spells.shot(b, P, Spells.aim(b, P), 74.0, 1, 0)
		"yam2":  # 瘴气「原因不明的热病」：瘴气的泡泡在各处冒出来，胀大、破掉，散成一圈
			if Spells.every(e, "a", 0.62, dt):
				var c := Vector2(randf_range(16.0, W - 16.0), randf_range(H * 0.12, H * 0.46))
				if c.distance_to(pp) > 70.0:
					b.fx.burst(c, Color(0.75, 0.4, 0.9), 6, 14.0)
					var bub = b.bullets.add(c, Vector2(0, 7.0), 1, 4)
					bub.life = 1.0
					_later(e, 0.98, func():
						if not bub.dead:
							for r in 2:
								for i in 9:
									b.bullets.add(bub.pos, Vector2.from_angle(TAU * (i + r * 0.5) / 9.0) * (34.0 + r * 16.0), 0, [4, 0][r]))
			if Spells.every(e, "b", 1.3, dt):
				Spells.ring(b, P, 16, 46.0, randf() * TAU, 0, 3)
			if Spells.every(e, "c", 1.8, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.4, 68.0, 6, 4)
		# ---------------------------------------------------------------- 水桥帕露西
		"par1":  # 妒符「绿眼怪兽」：绿色的怪物追着你走，走过的地方留下一条身子，过一会儿散掉。绕着走就不会被堵死
			var h: Vector2 = e.tm.get("head", P)
			var dir: Vector2 = e.tm.get("dir", Vector2.DOWN)
			var want := (pp - h).normalized()
			dir = dir.slerp(want, minf(1.0, dt * 1.5)) if dir.dot(want) > -0.95 else dir.rotated(dt * 1.6)
			h += dir * 62.0 * dt
			e.tm["head"] = h
			e.tm["dir"] = dir
			if Spells.every(e, "_a", 0.13, dt):
				if h.distance_to(pp) > 16.0:   # 不会直接长在你身上
					var k := _n(e, "k")
					var bl = b.bullets.add(h, Vector2.from_angle(randf() * TAU) * randf_range(16.0, 30.0), 1, 2)
					Spells.hold(bl, 1.7)
					bl.life = 5.0
					if k % 4 == 0:
						var sm = b.bullets.add(h + dir.orthogonal() * (7.0 if k % 8 == 0 else -7.0), dir * 34.0, 0, 7)
						Spells.hold(sm, 1.7)
			if Spells.every(e, "b", 1.25, dt):
				Spells.ring(b, P, 18, 46.0, t * 0.8, 0, 2)
				Spells.ring(b, P, 14, 36.0, -t * 0.5, 14, 4)
		"par2":  # 开花爷爷「小白的灰烬」：把灰一把把撒上枯树，撒到哪里哪里开花，花瓣往下落
			if Spells.every(e, "_a", 0.8, dt):
				var k := _n(e, "k")
				var c := Vector2(W * [0.2, 0.8, 0.5, 0.32, 0.68][k % 5] + randf_range(-12.0, 12.0), H * randf_range(0.1, 0.3))
				for i in 3:   # 灰
					var ash = b.bullets.add(P, (c - P).rotated((i - 1) * 0.12) / 0.55, 0, 6)
					ash.life = 0.55
				_later(e, 0.6, func():
					b.fx.burst(c, Color(1.0, 0.7, 0.85), 10, 26.0)
					for i in 20:
						var a := TAU * i / 20.0
						var bl = b.bullets.add(c, Vector2.from_angle(a) * (30.0 + 14.0 * absf(sin(a * 2.5))), 5 if i % 4 == 0 else 2, [3, 3, 6][k % 3])
						bl.acc = Vector2(0, 17.0)
						bl.maxs = 78.0)
			if Spells.every(e, "c", 1.6, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 66.0, 0, 2)
				Spells.ring(b, P, 18, 44.0, t * 0.7, 8, 6)
		# ---------------------------------------------------------------- 秦心
		"kok1":  # 忧面「杞人忧地」：总担心地面会塌——蓝色的光柱从脚下冲上来，正上方跟着下起雨
			if Spells.every(e, "_a", 1.7, dt):
				var k := _n(e, "k")
				for i in 3:
					var x := pp.x + (i - 1) * 62.0 + (0.0 if k % 2 else 31.0)
					if x < 4.0 or x > W - 4.0:
						continue
					b.bullets.laser(Vector2(x, H + 6.0), -PI / 2.0, H + 20.0, 7.0, 1.0, 0.5, 1)
					_later(e, 1.0, func():
						for j in 6:
							b.bullets.add(Vector2(x, H * 0.14), Vector2((j - 2.5) * 12.0, 42.0 + absf(j - 2.5) * -4.0), 0, 5))
			if Spells.every(e, "b", 0.75, dt):
				Spells.ring(b, P, 18, 50.0, t * 0.55, 2, 1)
			if Spells.every(e, "c", 1.9, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.6, 62.0, 1, 6)
		"kok2":  # 凭依「喜怒哀乐附体」：四张面具绕着她转，喜怒哀乐各有各的脾气，轮流发作
			var mood := int(t / 2.2) % 4
			for m in 4:
				var o: Vector2 = P + Vector2.from_angle(t * 0.7 + TAU * m / 4.0) * Vector2(44.0, 26.0)
				if Spells.every(e, "m%d" % m, 0.5, dt):   # 平时各自小声嘀咕
					b.bullets.add(o, Vector2.from_angle(t * 1.9 + m * PI / 2.0) * 46.0, 1, [7, 0, 1, 2][m])
				if m != mood:
					continue
				match m:
					0:   # 喜：到处撒星星
						if Spells.every(e, "joy", 0.16, dt):
							for i in 3:
								Spells.shot(b, o, t * 3.0 + TAU * i / 3.0, 60.0, 4, 7)
					1:   # 怒：冲着你来
						if Spells.every(e, "rage", 0.42, dt):
							Spells.fan(b, o, (pp - o).angle(), 5, 0.9, 92.0, 2, 0)
					2:   # 哀：眼泪
						if Spells.every(e, "sad", 0.1, dt):
							b.bullets.add(Vector2(randf_range(4.0, W - 4.0), -4.0), Vector2(0, randf_range(62.0, 84.0)), 2, 1)
					3:   # 乐：转圈圈
						if Spells.every(e, "fun", 0.55, dt):
							for bl in Spells.ring(b, o, 18, 56.0, t, 0, 2):
								bl.w = 0.5
		# ---------------------------------------------------------------- 霍青娥
		"seg1":  # 邪符「养小鬼」：放出一群小鬼，慢慢朝你飘，一路洒下鬼火
			if Spells.every(e, "_a", 1.9, dt):
				var k := _n(e, "k")
				for i in 5:
					var bl = b.bullets.add(P + Vector2((i - 2) * 16.0, 0), Vector2.from_angle(PI / 2.0 + (i - 2) * (0.42 if k % 2 else 0.3)) * 50.0, 1, 4)
					bl.emit = 0.42
					bl.emit_t = 0.2 + i * 0.05
			if Spells.every(e, "b", 0.7, dt):
				Spells.ring(b, P, 16, 48.0, -t * 0.7, 2, 5)
			if Spells.every(e, "c", 1.4, dt):
				for i in 3:
					Spells.shot(b, P, Spells.aim(b, P), 58.0 + i * 9.0, 0, 6)
		"seg2":  # 道符「道胎动」：一黑一白两股气从同一点转出来，越转越开，每转一圈换一次方向
			if Spells.every(e, "a", 0.09, dt):
				var turn := 1.0 if fmod(t, 6.0) < 3.0 else -1.0
				for m in 2:
					for i in 2:
						var bl = Spells.shot(b, P, turn * t * 1.5 + PI * m + i * 0.2, 60.0 + i * 8.0, 0, [6, 4][m])
						bl.w = turn * 0.3
			if Spells.every(e, "_b", 3.0, dt):   # 阴阳鱼的眼：一圈大的
				Spells.ring(b, P, 12, 40.0, randf() * TAU, 1, 5)
			if Spells.every(e, "c", 1.5, dt):
				Spells.fan(b, P, Spells.aim(b, P), 2, 0.35, 72.0, 1, 4)
		# ---------------------------------------------------------------- 堀川雷鼓
		"rai1":  # 一鼓「暴乱宫太鼓」：咚、咚、咔咔、咚——跟着鼓点出弹，咚是大圈，咔是细碎的小圈
			if Spells.every(e, "a", 0.3, dt):
				var k := _n(e, "k") % 8
				var hit := "x.xoo.x."[k]
				var o: Vector2 = P + Vector2.from_angle(PI + PI * k / 7.0) * Vector2(40.0, -26.0)
				if hit == "x":
					b.fx.burst(o, Color(1.0, 0.5, 0.4), 8, 22.0)
					Spells.ring(b, o, 16, 54.0, randf() * TAU, 1, 0)
				elif hit == "o":
					Spells.ring(b, o, 26, 78.0, randf() * TAU, 0, 7)
			if Spells.every(e, "c", 1.2, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.7, 70.0, 6, 4)
		"rai2":  # 五鼓「雷电拨浪鼓」：两股弹流像拨浪鼓一样左右甩，甩到头落下一道雷
			var sw := sin(t * 1.7)
			if Spells.every(e, "a", 0.085, dt):
				for m in [-1.0, 1.0]:
					Spells.shot(b, P + Vector2(m * 18.0, 0), PI / 2.0 + m * 0.75 + sw * 0.7, 84.0, 2, 7 if m > 0 else 5)
			if Spells.every(e, "_b", PI / 1.7, dt):
				var x := clampf(pp.x + randf_range(-20.0, 20.0), 10.0, W - 10.0)
				b.bullets.laser(Vector2(x, 0), PI / 2.0, H + 20.0, 8.0, 0.9, 0.35, 7)
				_later(e, 0.95, func():   # 落地的雷花
					for i in 9:
						b.bullets.add(Vector2(x, H - 2.0), Vector2.from_angle(-PI + PI * (i + 0.5) / 9.0) * 44.0, 0, 5))
			if Spells.every(e, "c", 1.1, dt):
				Spells.ring(b, P, 14, 44.0, t, 0, 4)
		# ---------------------------------------------------------------- 比那名居天子
		"ten1":  # 要石「天地开辟之挤压」：一块要石砸下来，落地时碎石从地面往两边崩
			if Spells.every(e, "_a", 2.1, dt):
				var x := clampf(pp.x, 24.0, W - 24.0)
				b.bullets.laser(Vector2(x, 0), PI / 2.0, H, 0.6, 1.0, 0.1, 0)   # 落点的预告
				b.bullets.laser(Vector2(x - 17.0, 0), PI / 2.0, H, 0.6, 1.0, 0.1, 7)
				b.bullets.laser(Vector2(x + 17.0, 0), PI / 2.0, H, 0.6, 1.0, 0.1, 7)
				_later(e, 1.0, func():
					for r in 5:   # 上宽下尖的石头
						for i in 5 - r:
							b.bullets.add(Vector2(x + (i - (4 - r) / 2.0) * 7.5, -40.0 + r * 8.0), Vector2(0, 190.0), 1, [7, 0][r % 2]))
				_later(e, 1.0 + H / 230.0, func():
					b.shake = 0.2
					for i in 16:
						b.bullets.add(Vector2(x, H - 4.0), Vector2.from_angle(-PI + PI * (i + 0.5) / 16.0) * (38.0 + (i % 3) * 14.0), 0, 7))
			if Spells.every(e, "b", 0.8, dt):
				Spells.ring(b, P, 18, 50.0, t * 0.6, 2, 1)
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 3, 0.7, 64.0, 0, 3)
		"ten2":  # 「全人类的绯想天」：绯色的气先往她身上聚，再化成一道粗光；光亮着的时候两边是碎弹
			if Spells.every(e, "_a", 3.4, dt):
				var a := Spells.aim(b, P)
				b.bullets.laser(P, a, 560.0, 30.0, 1.4, 1.1, 0, 0.0, e)
				Au.sfx("charge", -2.0, 0.0, 0.7)
				for i in 20:   # 聚过去的气（到她身上就消失）
					var q: Vector2 = P + Vector2.from_angle(TAU * i / 20.0) * 74.0
					var bl = b.bullets.add(q, (P - q) / 1.25, 0, 0)
					bl.life = 1.1
				_later(e, 1.5, func():
					for r in 3:
						for m in [-1.0, 1.0]:
							for i in 5:
								Spells.shot(b, e.pos, a + m * (0.42 + i * 0.26 + r * 0.08), 74.0 - r * 12.0, 2, [0, 3, 7][r]))
			if Spells.every(e, "b", 0.9, dt):
				Spells.ring(b, P, 20, 48.0, t * 0.5, 6, 0)

## 落叶：左右摆着往下掉
static func _sway(e, bl, s: float) -> void:
	e.tm.get_or_add("sway", []).append([bl, s, 0.0])

static func _tick_sway(e, dt: float) -> void:
	if not e.tm.has("sway"):
		return
	for x in e.tm["sway"]:
		x[2] += dt
		if x[2] > 1.9:
			x[2] = 0.0
			x[1] = -x[1]
			x[0].w = x[1] * 0.75
	e.tm["sway"] = e.tm["sway"].filter(func(x): return not x[0].dead)
