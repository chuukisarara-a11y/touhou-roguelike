class_name Spells2
## 章末 Boss 的候补符卡（v0.27）：BOSSES 里 "alt": n 的符卡，每局有一半机会换掉第 n 张。
## 写法和 spells.gd 一样：每张一个躲法主题，弹幕铺到下半屏，留安全区，带一点随机。

static func run(e, id: String, dt: float, b) -> void:
	var t: float = e.pt
	var P: Vector2 = e.pos
	var W: float = G.FIELD_W
	match id:
		"cirno4":  # 雹符「冰雹暴风」：弯着飞的冰粒卷成暴风，大冰雹撞到两边会弹回来
			if Spells.every(e, "a", 0.13, dt):
				for k in 4:
					var bl = Spells.shot(b, P, t * 1.3 + k * TAU / 4.0, 62.0, 2, 5 if k % 2 else 1)
					bl.w = 0.42
			if Spells.every(e, "b", 0.62, dt):
				var hs := -1.0 if randf() < 0.5 else 1.0
				var hl = b.bullets.add(Vector2(randf_range(30, W - 30), -4), Vector2(hs * randf_range(26, 48), randf_range(40, 56)), 1, 6)
				hl.bounce = 3
			if Spells.every(e, "c", 1.7, dt):
				Spells.fan(b, P, Spells.aim(b, P), 5, 0.8, 76.0, 4, 5)
		"alice4":  # 苍符「博爱的法兰西人偶」：人偶弹散开后一分为三，再一分为三，像三色旗一样铺开
			if Spells.every(e, "a", 1.5, dt):
				var fo := randf() * TAU
				var fk: int = e.tm.get("fk", 0)
				e.tm["fk"] = fk + 1
				for bl in Spells.ring(b, P, 9, 50.0, fo, 7, [1, 6, 0][fk % 3]):
					bl.split = 0.95
					bl.split_n = 3
					bl.split_spread = 0.95
					bl.split_depth = 1
			if Spells.every(e, "b", 0.3, dt):
				for k in 2:
					Spells.shot(b, P, -t * 1.1 + k * PI, 52.0, 6, 1 if k else 0)
			if Spells.every(e, "c", 2.3, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 5, 0.7, 74.0, 2, 6))
		"patb4":  # 火水木金土符「贤者之石」：五颗贤者之石绕着帕秋莉转，各放各的颜色
			var rad := 34.0 + 10.0 * sin(t * 0.8)
			for k in 5:
				var sp: Vector2 = P + Vector2.from_angle(t * 0.7 + k * TAU / 5.0) * rad
				if Spells.every(e, "sp%d" % k, 0.07, dt):
					b.fx.spark(sp, BulletLayer.COLORS[[0, 1, 2, 6, 4][k]])
				var iv: float = [0.34, 0.95, 0.36, 1.15, 1.25][k]
				if Spells.every(e, "st%d" % k, iv, dt):
					match k:
						0: Spells.jitter([Spells.shot(b, sp, Spells.aim(b, sp) + randf_range(-0.7, 0.7), 78.0, 2, 0)])
						1:
							for bl in Spells.ring(b, sp, 13, 34.0, randf() * TAU, 1, 1):
								bl.maxs = 60.0
								bl.acc = bl.vel * 0.5
						2:
							for s in [-1.0, 1.0]:
								var lf = Spells.shot(b, sp, PI / 2.0 + s * (0.3 + randf() * 1.1), 60.0, 2, 2)
								lf.w = -s * 0.35
						3: Spells.ring(b, sp, 16, 66.0, t, 3, 6)
						4: Spells.ring(b, sp, 18, 42.0, -t, 4, 4)
		"fla4":  # 禁弹「星弧破碎」：七色的弧一条条亮起来，停一下就碎成流星往下坠
			if Spells.every(e, "a", 1.75, dt):
				var tilt := randf_range(-0.35, 0.35)
				b.fx.burst(P, Color(1, 0.7, 0.9), 16, 40.0)
				for layer in 5:
					var rr := 22.0 + layer * 9.0
					for i in 8:
						var an := PI / 2.0 + tilt + (i - 3.5) * 0.4
						var v := Vector2.from_angle(an) * randf_range(8.0, 22.0) + Vector2(randf_range(-26, 26), randf_range(16, 34))
						var bl = b.bullets.add(P + Vector2.from_angle(an) * rr, v, 0 if layer % 2 else 4, [0, 3, 4, 1, 5, 2][layer])
						Spells.hold(bl, 0.45 + layer * 0.07)
						bl.acc = Vector2(0, 20.0)
						bl.maxs = 88.0
			if Spells.every(e, "b", 1.7, dt):
				Spells.ring(b, P, 13, 46.0, t * 0.9, 1, 0)
		"kei4":  # 产灵「最初的金字塔」：三角形的光阵一座座张开，三个顶点再各放一圈
			if Spells.every(e, "a", 1.45, dt):
				var rot := randf() * TAU
				var tp := []
				for k in 3:
					tp.append(Vector2.from_angle(rot + k * TAU / 3.0) * 26.0)
				var kc: int = e.tm.get("kc", 0)
				e.tm["kc"] = kc + 1
				for size in [1.0, 0.62]:
					for k in 3:
						for i in 10:
							var off: Vector2 = tp[k].lerp(tp[(k + 1) % 3], i / 10.0) * size
							Spells.hold(b.bullets.add(P + off, off * 2.6, 2 if size == 1.0 else 0, [0, 1, 2][kc % 3] if size == 1.0 else 6), 0.4)
				for k in 3:
					for bl in Spells.ring(b, P + tp[k], 9, 48.0, rot, 1, [0, 1, 2][kc % 3]):
						Spells.hold(bl, 0.75)
			if Spells.every(e, "b", 0.24, dt):
				Spells.jitter([Spells.shot(b, P, Spells.aim(b, P) + randf_range(-0.6, 0.6), 66.0, 6, 3)])
		"yyk4":  # 死符「醉人之生、死之梦幻」：红蓝两群蝴蝶各自绕着大圈飞舞，灵魂从下方慢慢升起
			if Spells.every(e, "a", 0.5, dt):
				var yk: int = e.tm.get("yk", 0)
				e.tm["yk"] = yk + 1
				var ys := 1.0 if yk % 2 else -1.0
				for bl in Spells.ring(b, P, 15, 58.0, t * 0.6 * ys, 5, 3 if ys > 0 else 1):
					bl.w = ys * 0.3
			if Spells.every(e, "b", 0.85, dt):
				var sx := randf_range(8, W - 8)
				if absf(sx - b.player.position.x) > 26.0:   # 不从脚底下冒出来
					var so = b.bullets.add(Vector2(sx, b.field_h + 8.0), Vector2(randf_range(-6, 6), -30.0), 1, 6)
					so.w = randf_range(-0.12, 0.12)
			if Spells.every(e, "c", 2.4, dt):
				Spells.fan(b, P, Spells.aim(b, P), 7, 1.1, 70.0, 2, 4)
		"kagu4":  # 难题「龙颈之玉」：五色的宝玉一字排开，光柱落下之前宝玉先炸开
			if Spells.every(e, "a", 2.7, dt):
				var shift := randf_range(-16.0, 16.0)
				var order := range(5)
				order.shuffle()
				for k in 5:
					var jp := Vector2(20.0 + k * 40.0 + shift, 40.0 + 16.0 * sin(k * 1.3 + t))
					var jc: int = [0, 1, 2, 6, 4][k]
					var wt: float = 0.8 + order[k] * 0.2
					b.fx.burst(jp, BulletLayer.COLORS[jc], 12, 20.0)
					b.bullets.laser(jp, PI / 2.0 + randf_range(-0.1, 0.1), 520.0, 7.0, wt + 0.3, 0.7, jc)
					for bl in Spells.ring(b, jp, 13, 46.0, randf() * TAU, 2, jc):
						Spells.hold(bl, wt)
					Spells.hold(b.bullets.add(jp, Vector2.from_angle(Spells.aim(b, jp)) * 60.0, 1, jc), wt)
			if Spells.every(e, "b", 0.2, dt):
				for k in 2:
					Spells.shot(b, P, t * 1.5 + k * PI, 50.0, 4, int(t * 2.0) % 7)
		"smi4":  # 念力「瞬间移动」：人突然不见，留下一圈卡牌；卡牌停一会儿，再朝你飞来
			if Spells.every(e, "tp", 1.7, dt):
				var pc := Color(0.75, 0.55, 1.0)
				b.fx.burst(P, pc, 24, 40.0)
				for i in 14:
					var card = Spells.shot(b, P, TAU * i / 14.0 + t, 62.0, 6, 4 if i % 2 else 5)
					card.tag = "sa"
					card.spd = 66.0
					card.go_spread = randf_range(-0.75, 0.75)
				var nx := randf_range(34, W - 34)
				if absf(nx - P.x) < 36.0:
					nx = W - nx
				e.pos = Vector2(nx, randf_range(46, 100))
				e.target = e.pos
				P = e.pos
				b.fx.burst(P, pc, 24, 40.0)
				Au.sfx("select", -6.0)
				var o := randf() * TAU
				for layer in 3:
					for bl in Spells.ring(b, P, 14, 38.0 + layer * 12.0, o + layer * 0.15, [4, 0, 2][layer], [3, 6, 4][layer]):
						Spells.hold(bl, 0.35)
			if Spells.every(e, "b", 0.16, dt):
				b.bullets.add(Vector2(randf_range(4, W - 4), -4), Vector2(randf_range(-8, 8), randf_range(44, 62)), 0, 4)
		"san4":  # 开海「摩西的奇迹」：海水从两边落下，中间分开一条会移动的路；早苗跟着路走
			var c := W / 2.0 + 54.0 * sin(t * 0.5) * minf(1.0, t / 3.0)
			e.target = Vector2(c, 66.0)
			if Spells.every(e, "sea", 0.2, dt):
				var half := maxf(23.0, 60.0 - t * 14.0)
				var row: int = e.tm.get("row", 0)
				e.tm["row"] = row + 1
				var x := 3.0 + (row % 2) * 6.0
				while x < W:
					if absf(x - c) > half:
						b.bullets.add(Vector2(x, -4), Vector2(0, 66), 2, 5 if (row / 4) % 2 else 1)
					x += 12.0
				for s in [-1.0, 1.0]:   # 路的两边是翻起的白浪
					b.bullets.add(Vector2(c + s * half, -4), Vector2(0, 66), 0, 6)
			if Spells.every(e, "b", 1.5, dt):
				Spells.jitter(Spells.fan(b, P, Spells.aim(b, P), 3, 0.5, 58.0, 4, 2))
			if Spells.every(e, "c", 3.2, dt):
				Spells.ring(b, P, 16, 40.0, randf() * TAU, 1, 2)
		"yuk4":  # 幻巢「飞光虫之巢」：隙间一道道张开，飞光虫成群涌出，拐着弯扑过来
			if not e.tm.has("nests"):
				e.tm["nests"] = []
			var nests: Array = e.tm["nests"]
			if Spells.every(e, "n", 0.68, dt):
				var np := Vector2(randf_range(14, W - 14), randf_range(24, 130))
				nests.append([np, 0.0, 1.0 if randf() < 0.5 else -1.0, randi() % 2])
				b.fx.burst(np, Color(0.8, 0.5, 1.0), 16, 24.0)
			for n in nests:
				n[1] += dt
				if n[1] > 0.55 and fmod(n[1], 0.07) < dt:
					var na: float = Spells.aim(b, n[0]) - n[2] * 0.75 + randf_range(-0.08, 0.08)
					var bug = Spells.shot(b, n[0], na, 84.0, 2, 3 if n[3] else 1)
					bug.w = n[2] * 0.62
				elif n[1] <= 0.55 and fmod(n[1], 0.06) < dt:   # 出虫之前先亮一会儿
					b.fx.spark(n[0] + Vector2(randf_range(-8, 8), randf_range(-3, 3)), Color(0.85, 0.6, 1.0))
			e.tm["nests"] = nests.filter(func(n): return n[1] < 1.25)
			if Spells.every(e, "a", 0.85, dt):
				Spells.ring(b, P, 16, 44.0, t * 0.7, 5, 4)
			if Spells.every(e, "c", 2.6, dt):
				Spells.ring(b, P, 10, 30.0, randf() * TAU, 1, 6)
